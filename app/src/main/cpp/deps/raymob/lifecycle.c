#include "raymob.h"

#ifdef __ANDROID__
#include <android_native_app_glue.h>
#include <android/native_window.h>
#include <android/log.h>
#define LIFE_LOGI(...) __android_log_print(ANDROID_LOG_INFO, "RaymobLife", __VA_ARGS__)
#else
#define LIFE_LOGI(...)
#endif

static void (*s_prev_onAppCmd)(struct android_app *, int32_t) = NULL;
static RaymobLife0Fn s_pause = NULL;
static RaymobLife0Fn s_resume = NULL;
static RaymobLife2iFn s_resize = NULL;
static int s_installed = 0;

void RaymobLifecycleSetHandlers(RaymobLife0Fn pause_fn, RaymobLife0Fn resume_fn, RaymobLife2iFn resize_fn)
{
    s_pause = pause_fn;
    s_resume = resume_fn;
    s_resize = resize_fn;
}

#ifdef __ANDROID__
static void RaymobLifecycleOnAppCmd(struct android_app *app, int32_t cmd)
{
    if (s_prev_onAppCmd)
        s_prev_onAppCmd(app, cmd);

    switch (cmd) {
    case APP_CMD_PAUSE:
    case APP_CMD_LOST_FOCUS:
        if (s_pause) s_pause();
        break;
    case APP_CMD_RESUME:
    case APP_CMD_GAINED_FOCUS:
        if (s_resume) s_resume();
        break;
    case APP_CMD_WINDOW_RESIZED:
    case APP_CMD_CONFIG_CHANGED:
        if (s_resize && app != NULL && app->window != NULL) {
            int w = ANativeWindow_getWidth(app->window);
            int h = ANativeWindow_getHeight(app->window);
            s_resize(w, h);
        }
        break;
    default:
        break;
    }
}
#endif

void RaymobInstallLifecycleHooks(void)
{
#ifdef __ANDROID__
    struct android_app *app = GetAndroidApp();
    if (app == NULL)
        return;

    if (s_installed && app->onAppCmd == RaymobLifecycleOnAppCmd)
        return;

    if (app->onAppCmd != RaymobLifecycleOnAppCmd) {
        s_prev_onAppCmd = app->onAppCmd;
        app->onAppCmd = RaymobLifecycleOnAppCmd;
        s_installed = 1;
        LIFE_LOGI("Lifecycle hooks installed");
    }
#endif
}
