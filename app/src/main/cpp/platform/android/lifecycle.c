/*
 * Selene Android lifecycle adapter.
 *
 * JNI callbacks run on Android's UI thread. They must never enter LuaJIT:
 * lifecycle notifications are queued here and dispatched by
 * SelenePlatformPump() on the native runtime thread.
 */
#include <jni.h>
#include <stdbool.h>
#include <pthread.h>
#include <string.h>

typedef void (*SeleneAndroidLife0Fn)(void);
typedef void (*SeleneAndroidLife1iFn)(int);
typedef void (*SeleneAndroidLife2iFn)(int, int);

typedef enum SeleneAndroidEventType {
    SELENE_ANDROID_EVENT_PAUSE = 1,
    SELENE_ANDROID_EVENT_RESUME,
    SELENE_ANDROID_EVENT_FOCUS,
    SELENE_ANDROID_EVENT_RESIZE
} SeleneAndroidEventType;

typedef struct SeleneAndroidEvent {
    SeleneAndroidEventType type;
    int a;
    int b;
} SeleneAndroidEvent;

#define SELENE_ANDROID_EVENT_CAPACITY 128

static pthread_mutex_t g_event_mutex = PTHREAD_MUTEX_INITIALIZER;
static SeleneAndroidEvent g_events[SELENE_ANDROID_EVENT_CAPACITY];
static unsigned int g_event_count;

static SeleneAndroidLife0Fn g_pause;
static SeleneAndroidLife0Fn g_resume;
static SeleneAndroidLife2iFn g_resize;
static SeleneAndroidLife1iFn g_focus;
static bool g_installed;
static int g_has_focus = 1;
static int g_width;
static int g_height;

static void SeleneAndroidQueueEventLocked(
    SeleneAndroidEventType type,
    int a,
    int b)
{
    /* Keep only the newest pending resize/focus state. */
    if (type == SELENE_ANDROID_EVENT_RESIZE ||
        type == SELENE_ANDROID_EVENT_FOCUS)
    {
        for (unsigned int i = g_event_count; i > 0; --i)
        {
            SeleneAndroidEvent *event = &g_events[i - 1];
            if (event->type == type)
            {
                event->a = a;
                event->b = b;
                return;
            }
        }
    }

    if (g_event_count == SELENE_ANDROID_EVENT_CAPACITY)
    {
        /* Prefer discarding an obsolete resize over lifecycle transitions. */
        unsigned int remove_at = g_event_count;
        for (unsigned int i = 0; i < g_event_count; ++i)
        {
            if (g_events[i].type == SELENE_ANDROID_EVENT_RESIZE)
            {
                remove_at = i;
                break;
            }
        }

        if (remove_at == g_event_count)
        {
            /* A full queue of lifecycle events is pathological; preserve the
             * newest state by dropping the oldest event. */
            remove_at = 0;
        }

        if (remove_at + 1 < g_event_count)
        {
            memmove(
                &g_events[remove_at],
                &g_events[remove_at + 1],
                (g_event_count - remove_at - 1) * sizeof(g_events[0]));
        }
        --g_event_count;
    }

    g_events[g_event_count].type = type;
    g_events[g_event_count].a = a;
    g_events[g_event_count].b = b;
    ++g_event_count;
}

void SeleneAndroidLifecycleSetHandlers(
    SeleneAndroidLife0Fn pause_fn,
    SeleneAndroidLife0Fn resume_fn,
    SeleneAndroidLife2iFn resize_fn,
    SeleneAndroidLife1iFn focus_fn)
{
    pthread_mutex_lock(&g_event_mutex);
    g_pause = pause_fn;
    g_resume = resume_fn;
    g_resize = resize_fn;
    g_focus = focus_fn;
    pthread_mutex_unlock(&g_event_mutex);
}

void SeleneAndroidInstallLifecycleHooks(void)
{
    pthread_mutex_lock(&g_event_mutex);
    g_installed = true;
    /* The Activity may have reported its first layout before Lua attached. */
    if (g_width > 0 && g_height > 0)
    {
        SeleneAndroidQueueEventLocked(
            SELENE_ANDROID_EVENT_RESIZE, g_width, g_height);
    }
    pthread_mutex_unlock(&g_event_mutex);
}

void SeleneAndroidLifecycleOnPause(void)
{
    pthread_mutex_lock(&g_event_mutex);
    if (g_installed)
    {
        SeleneAndroidQueueEventLocked(SELENE_ANDROID_EVENT_PAUSE, 0, 0);
        if (g_has_focus)
        {
            g_has_focus = 0;
            SeleneAndroidQueueEventLocked(SELENE_ANDROID_EVENT_FOCUS, 0, 0);
        }
    }
    pthread_mutex_unlock(&g_event_mutex);
}

void SeleneAndroidLifecycleOnResume(void)
{
    pthread_mutex_lock(&g_event_mutex);
    if (g_installed)
    {
        SeleneAndroidQueueEventLocked(SELENE_ANDROID_EVENT_RESUME, 0, 0);
        if (!g_has_focus)
        {
            g_has_focus = 1;
            SeleneAndroidQueueEventLocked(SELENE_ANDROID_EVENT_FOCUS, 1, 0);
        }
    }
    pthread_mutex_unlock(&g_event_mutex);
}

JNIEXPORT void JNICALL
Java_com_selene_framework_SeleneSafBridge_nativeOnAppFocus(
    JNIEnv *env, jclass type, jboolean focused)
{
    (void)env;
    (void)type;
    int value = focused == JNI_TRUE ? 1 : 0;

    pthread_mutex_lock(&g_event_mutex);
    if (g_installed && value != g_has_focus)
    {
        g_has_focus = value;
        SeleneAndroidQueueEventLocked(SELENE_ANDROID_EVENT_FOCUS, value, 0);
    }
    pthread_mutex_unlock(&g_event_mutex);
}

JNIEXPORT void JNICALL
Java_com_selene_framework_SeleneSafBridge_nativeOnAppResize(
    JNIEnv *env, jclass type, jint width, jint height)
{
    (void)env;
    (void)type;
    if (width <= 0 || height <= 0) return;

    pthread_mutex_lock(&g_event_mutex);
    if (width != g_width || height != g_height)
    {
        g_width = width;
        g_height = height;
        if (g_installed)
        {
            SeleneAndroidQueueEventLocked(
                SELENE_ANDROID_EVENT_RESIZE, (int)width, (int)height);
        }
    }
    pthread_mutex_unlock(&g_event_mutex);
}

/* Called only from the runtime thread through SelenePlatformPump(). */
void SeleneAndroidLifecyclePump(void)
{
    for (;;)
    {
        SeleneAndroidEvent event;
        SeleneAndroidLife0Fn pause_fn = NULL;
        SeleneAndroidLife0Fn resume_fn = NULL;
        SeleneAndroidLife2iFn resize_fn = NULL;
        SeleneAndroidLife1iFn focus_fn = NULL;

        pthread_mutex_lock(&g_event_mutex);
        if (!g_installed || g_event_count == 0)
        {
            pthread_mutex_unlock(&g_event_mutex);
            break;
        }

        event = g_events[0];
        if (g_event_count > 1)
        {
            memmove(
                &g_events[0],
                &g_events[1],
                (g_event_count - 1) * sizeof(g_events[0]));
        }
        --g_event_count;

        pause_fn = g_pause;
        resume_fn = g_resume;
        resize_fn = g_resize;
        focus_fn = g_focus;
        pthread_mutex_unlock(&g_event_mutex);

        switch (event.type)
        {
            case SELENE_ANDROID_EVENT_PAUSE:
                if (pause_fn != NULL) pause_fn();
                break;
            case SELENE_ANDROID_EVENT_RESUME:
                if (resume_fn != NULL) resume_fn();
                break;
            case SELENE_ANDROID_EVENT_FOCUS:
                if (focus_fn != NULL) focus_fn(event.a);
                break;
            case SELENE_ANDROID_EVENT_RESIZE:
                if (resize_fn != NULL) resize_fn(event.a, event.b);
                break;
            default:
                break;
        }
    }
}

void SeleneAndroidUninstallLifecycleHooks(void)
{
    pthread_mutex_lock(&g_event_mutex);
    g_installed = false;
    g_event_count = 0;
    g_pause = NULL;
    g_resume = NULL;
    g_resize = NULL;
    g_focus = NULL;
    g_has_focus = 1;
    g_width = 0;
    g_height = 0;
    pthread_mutex_unlock(&g_event_mutex);
}
