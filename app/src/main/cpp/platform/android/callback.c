#include <jni.h>

typedef void (*SeleneLifecycleCallback)(void);

static SeleneLifecycleCallback g_on_start;
static SeleneLifecycleCallback g_on_resume;
static SeleneLifecycleCallback g_on_pause;
static SeleneLifecycleCallback g_on_stop;
static int g_callbacks_enabled;

extern void SeleneAndroidLifecycleOnPause(void);
extern void SeleneAndroidLifecycleOnResume(void);

void SetOnStartCallBack(SeleneLifecycleCallback callback) { g_on_start = callback; }
void SetOnResumeCallBack(SeleneLifecycleCallback callback) { g_on_resume = callback; }
void SetOnPauseCallBack(SeleneLifecycleCallback callback) { g_on_pause = callback; }
void SetOnStopCallBack(SeleneLifecycleCallback callback) { g_on_stop = callback; }

void InitCallBacks(void)
{
    /* JNI entry points are statically exported by this adapter. */
    g_callbacks_enabled = 1;
}

JNIEXPORT void JNICALL
Java_com_selene_framework_SeleneSafBridge_nativeOnAppStart(JNIEnv *env, jclass type)
{
    (void)env; (void)type;
    if (g_callbacks_enabled && g_on_start) g_on_start();
}

JNIEXPORT void JNICALL
Java_com_selene_framework_SeleneSafBridge_nativeOnAppResume(JNIEnv *env, jclass type)
{
    (void)env; (void)type;
    if (g_callbacks_enabled && g_on_resume) g_on_resume();
    SeleneAndroidLifecycleOnResume();
}

JNIEXPORT void JNICALL
Java_com_selene_framework_SeleneSafBridge_nativeOnAppPause(JNIEnv *env, jclass type)
{
    (void)env; (void)type;
    if (g_callbacks_enabled && g_on_pause) g_on_pause();
    SeleneAndroidLifecycleOnPause();
}

JNIEXPORT void JNICALL
Java_com_selene_framework_SeleneSafBridge_nativeOnAppStop(JNIEnv *env, jclass type)
{
    (void)env; (void)type;
    if (g_callbacks_enabled && g_on_stop) g_on_stop();
}
