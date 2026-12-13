/*
 * Selene Android lifecycle adapter.
 *
 * Lifecycle and window callbacks are delivered by NativeLoader through
 * SeleneSafBridge JNI entry points. No android_app or legacy platform glue is used.
 */

#include <jni.h>
#include <stdbool.h>

typedef void (*SeleneAndroidLife0Fn)(void);
typedef void (*SeleneAndroidLife1iFn)(int);
typedef void (*SeleneAndroidLife2iFn)(int, int);

static SeleneAndroidLife0Fn g_pause;
static SeleneAndroidLife0Fn g_resume;
static SeleneAndroidLife2iFn g_resize;
static SeleneAndroidLife1iFn g_focus;
static bool g_installed;
static int g_has_focus = 1;
static int g_width;
static int g_height;

void SeleneAndroidLifecycleSetHandlers(SeleneAndroidLife0Fn pause_fn,
                                SeleneAndroidLife0Fn resume_fn,
                                SeleneAndroidLife2iFn resize_fn,
                                SeleneAndroidLife1iFn focus_fn)
{
    g_pause = pause_fn;
    g_resume = resume_fn;
    g_resize = resize_fn;
    g_focus = focus_fn;
}

void SeleneAndroidInstallLifecycleHooks(void)
{
    g_installed = true;
}

void SeleneAndroidLifecycleOnPause(void)
{
    if (g_installed && g_pause != NULL) g_pause();
    if (g_installed && g_has_focus) {
        g_has_focus = 0;
        if (g_focus != NULL) g_focus(0);
    }
}

void SeleneAndroidLifecycleOnResume(void)
{
    if (!g_installed) return;
    if (g_resume != NULL) g_resume();
    if (!g_has_focus) {
        g_has_focus = 1;
        if (g_focus != NULL) g_focus(1);
    }
}

JNIEXPORT void JNICALL
Java_com_selene_framework_SeleneSafBridge_nativeOnAppFocus(
    JNIEnv *env, jclass type, jboolean focused)
{
    (void)env;
    (void)type;
    int value = focused == JNI_TRUE ? 1 : 0;
    if (!g_installed || value == g_has_focus) return;
    g_has_focus = value;
    if (g_focus != NULL) g_focus(value);
}

JNIEXPORT void JNICALL
Java_com_selene_framework_SeleneSafBridge_nativeOnAppResize(
    JNIEnv *env, jclass type, jint width, jint height)
{
    (void)env;
    (void)type;
    if (!g_installed || width <= 0 || height <= 0) return;
    if (width == g_width && height == g_height) return;
    g_width = width;
    g_height = height;
    if (g_resize != NULL) g_resize((int)width, (int)height);
}

void SeleneAndroidUninstallLifecycleHooks(void)
{
    g_installed = false;
    g_pause = NULL;
    g_resume = NULL;
    g_resize = NULL;
    g_focus = NULL;
    g_has_focus = 1;
    g_width = 0;
    g_height = 0;
}
