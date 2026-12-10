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
static RaymobLife0Fn s_pause = NULL, s_resume = NULL;
static RaymobLife2iFn s_resize = NULL;
static RaymobLife1iFn s_focus = NULL;
static int s_installed = 0, s_has_focus = 1, s_last_width = 0, s_last_height = 0;
void RaymobLifecycleSetHandlers(RaymobLife0Fn pause_fn, RaymobLife0Fn resume_fn, RaymobLife2iFn resize_fn, RaymobLife1iFn focus_fn)
{ s_pause = pause_fn; s_resume = resume_fn; s_resize = resize_fn; s_focus = focus_fn; }
static void RaymobLifecycleDispatchFocus(int focused)
{
    focused = focused ? 1 : 0;
    if (s_has_focus == focused) return;
    s_has_focus = focused;
    if (s_focus) s_focus(focused);
}
#ifdef __ANDROID__
static void RaymobLifecycleOnAppCmd(struct android_app *app, int32_t cmd)
{
    if (s_prev_onAppCmd) s_prev_onAppCmd(app, cmd);
    switch (cmd) {
    case APP_CMD_PAUSE: if (s_pause) s_pause(); RaymobLifecycleDispatchFocus(0); break;
    case APP_CMD_LOST_FOCUS: RaymobLifecycleDispatchFocus(0); break;
    case APP_CMD_RESUME: if (s_resume) s_resume(); RaymobLifecycleDispatchFocus(1); break;
    case APP_CMD_GAINED_FOCUS: RaymobLifecycleDispatchFocus(1); break;
    case APP_CMD_WINDOW_RESIZED:
    case APP_CMD_CONFIG_CHANGED:
        if (app && app->window) {
            int w = ANativeWindow_getWidth(app->window), h = ANativeWindow_getHeight(app->window);
            if ((w != s_last_width || h != s_last_height) && s_resize) { s_last_width = w; s_last_height = h; s_resize(w, h); }
        }
        break;
    default: break;
    }
}
#endif
void RaymobInstallLifecycleHooks(void)
{
#ifdef __ANDROID__
    struct android_app *app = GetAndroidApp();
    if (!app) return;
    if (s_installed && app->onAppCmd == RaymobLifecycleOnAppCmd) return;
    if (app->onAppCmd != RaymobLifecycleOnAppCmd) {
        s_prev_onAppCmd = app->onAppCmd; app->onAppCmd = RaymobLifecycleOnAppCmd; s_installed = 1;
        LIFE_LOGI("Lifecycle hooks installed");
    }
#endif
}
