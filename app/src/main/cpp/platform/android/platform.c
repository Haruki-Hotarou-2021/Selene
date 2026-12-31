#include <string.h>
#include "../platform.h"
#include "raylib.h"
#include "saf.h"

/* Android service adapter implementation. */
extern void SeleneAndroidSensorsInitialize(void);
extern void SeleneAndroidSensorEnable(int sensor);
extern void SeleneAndroidSensorDisable(int sensor);
extern int SeleneAndroidSensorIsAvailable(int sensor);
extern Vector3 SeleneAndroidGetAccelerometerAxis(void);
extern Vector3 SeleneAndroidGetGyroscopeAxis(void);
int SelenePlatformAndroidSetOrientation(int orientation) { return SeleneAndroidSetScreenOrientation(orientation); }
int SelenePlatformAndroidGetOrientation(void) { return SeleneAndroidGetScreenOrientation(); }
int SelenePlatformAndroidGetRequestedOrientation(void) { return SeleneAndroidGetRequestedScreenOrientation(); }
int SelenePlatformTakeDroppedFile(char *out, size_t capacity) { if (out && capacity) out[0]='\0'; return -1; }

int SelenePlatformAndroidGetSafMountCount(void) { return SeleneSafMountCount(); }
int SelenePlatformAndroidSetStartupGameAlias(const char *alias) { return SeleneSafSetStartupGameAlias(alias); }
int SelenePlatformAndroidGetStartupGameAlias(char *out, size_t capacity) { return SeleneSafGetStartupGameAlias(out, capacity); }
int SelenePlatformAndroidExitApplication(int clear_startup_game) { return SeleneAndroidExitApplication(clear_startup_game); }
int SelenePlatformAndroidShowSoftKeyboard(void) { return SeleneAndroidShowSoftKeyboard(); }
int SelenePlatformAndroidHideSoftKeyboard(void) { return SeleneAndroidHideSoftKeyboard(); }
int SelenePlatformAndroidGetLastSoftKeyCode(void) { return SeleneAndroidGetLastSoftKeyCode(); }
int SelenePlatformAndroidGetLastSoftKeyLabel(void) { return SeleneAndroidGetLastSoftKeyLabel(); }
int SelenePlatformAndroidGetLastSoftKeyUnicode(void) { return SeleneAndroidGetLastSoftKeyUnicode(); }
int SelenePlatformAndroidClearLastSoftKey(void) { return SeleneAndroidClearLastSoftKey(); }
int SelenePlatformAndroidShowToast(const char *text, int duration, int gravity, int background, int foreground) { return SeleneAndroidShowToast(text, duration, gravity, background, foreground); }
int SelenePlatformAndroidShowNotificationJson(const char *json) { return SeleneAndroidShowNotificationJson(json); }
int SelenePlatformAndroidCancelNotification(int id) { return SeleneAndroidCancelNotification(id); }
int SelenePlatformAndroidCancelAllNotifications(void) { return SeleneAndroidCancelAllNotifications(); }
int SelenePlatformAndroidRequestNotificationPermission(void) { return SeleneAndroidRequestNotificationPermission(); }
int SelenePlatformAndroidHasNotificationPermission(void) { return SeleneAndroidHasNotificationPermission(); }
static int SelenePlatformAndroidCopyConsumedString(const char *value, char *out, size_t capacity)
{
    size_t length;
    if (out == NULL || capacity == 0) return 0;
    out[0] = '\0';
    if (value == NULL) return 0;
    length = strlen(value);
    if (length + 1 > capacity) return 0;
    memcpy(out, value, length + 1);
    return 1;
}
int SelenePlatformAndroidConsumeNotificationReply(char *out, size_t capacity)
{
    return SelenePlatformAndroidCopyConsumedString(SeleneAndroidConsumeNotificationReply(), out, capacity);
}
int SelenePlatformAndroidConsumeNotificationAction(char *out, size_t capacity)
{
    return SelenePlatformAndroidCopyConsumedString(SeleneAndroidConsumeNotificationAction(), out, capacity);
}
float SelenePlatformAndroidGetAccelerometerX(void) { return SeleneAndroidGetAccelerometerAxis().x; }
float SelenePlatformAndroidGetAccelerometerY(void) { return SeleneAndroidGetAccelerometerAxis().y; }
float SelenePlatformAndroidGetAccelerometerZ(void) { return SeleneAndroidGetAccelerometerAxis().z; }
float SelenePlatformAndroidGetGyroscopeX(void) { return SeleneAndroidGetGyroscopeAxis().x; }
float SelenePlatformAndroidGetGyroscopeY(void) { return SeleneAndroidGetGyroscopeAxis().y; }
float SelenePlatformAndroidGetGyroscopeZ(void) { return SeleneAndroidGetGyroscopeAxis().z; }
void SelenePlatformAndroidSensorsInitialize(void) { SeleneAndroidSensorsInitialize(); }
void SelenePlatformAndroidSensorEnable(int sensor) { SeleneAndroidSensorEnable(sensor); }
void SelenePlatformAndroidSensorDisable(int sensor) { SeleneAndroidSensorDisable(sensor); }
int SelenePlatformAndroidSensorIsAvailable(int sensor) { return SeleneAndroidSensorIsAvailable(sensor) ? 1 : 0; }
void SelenePlatformAndroidGetAccelerometer(float *x, float *y, float *z) { Vector3 v = SeleneAndroidGetAccelerometerAxis(); if (x) *x=v.x; if (y) *y=v.y; if (z) *z=v.z; }
void SelenePlatformAndroidGetGyroscope(float *x, float *y, float *z) { Vector3 v = SeleneAndroidGetGyroscopeAxis(); if (x) *x=v.x; if (y) *y=v.y; if (z) *z=v.z; }



#include "physfs.h"
#include "raylib.h"

#include <android/log.h>
#include <stdio.h>
#include <stdarg.h>
#include <string.h>

/* Lifecycle hooks are implemented by the Selene Android adapter. */
extern void SeleneAndroidLifecycleSetHandlers(void (*resize_fn)(int, int), void (*focus_fn)(int));
extern void SeleneAndroidInstallLifecycleHooks(void);
extern void SeleneAndroidUninstallLifecycleHooks(void);
extern void SeleneAndroidLifecyclePump(void);


/* -------------------------------------------------------------------------
 * Platform identity and native capability registry
 * ------------------------------------------------------------------------- */

static const char *const s_platform_capabilities[] = {
    "android.orientation",
    "android.sensors",
    "android.soft_keyboard",
    "android.vibration",
    "android.notifications",
    "android.toast",
    "android.saf",
    "android.app.exit"
};

const char *SelenePlatformGetName(void)
{
    return "android";
}

int SelenePlatformHasCapability(const char *capability)
{
    if (capability == NULL) return 0;
    for (size_t i = 0; i < sizeof(s_platform_capabilities) / sizeof(s_platform_capabilities[0]); ++i)
    {
        if (strcmp(capability, s_platform_capabilities[i]) == 0) return 1;
    }
    return 0;
}

const char *const *SelenePlatformGetCapabilities(size_t *count)
{
    if (count != NULL)
        *count = sizeof(s_platform_capabilities) / sizeof(s_platform_capabilities[0]);
    return s_platform_capabilities;
}

/* -------------------------------------------------------------------------
 * Platform logging
 * ------------------------------------------------------------------------- */

void SelenePlatformLogInfo(const char *format, ...)
{
    va_list args;
    va_start(args, format);
    __android_log_vprint(ANDROID_LOG_INFO, "selene", format, args);
    va_end(args);
}

void SelenePlatformLogError(const char *message)
{
    if (message == NULL)
    {
        message = "unknown error";
    }

    __android_log_print(ANDROID_LOG_ERROR, "Selene", "%s", message);
    fprintf(stderr, "[Selene] ERROR: %s\n", message);
    fflush(stderr);
}

/* -------------------------------------------------------------------------
 * Android lifecycle bridge
 * ------------------------------------------------------------------------- */

static lua_State *s_lifecycle_L = NULL;

static void SeleneEmitLifecycleEvent(const char *name)
{
    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "emit_event");
    if (!lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pop(s_lifecycle_L, 1);
        return;
    }

    lua_pushstring(s_lifecycle_L, name);
    if (lua_pcall(s_lifecycle_L, 1, 0, 0) != LUA_OK)
    {
        TraceLog(
            LOG_WARNING,
            "event '%s': %s",
            name,
            lua_tostring(s_lifecycle_L, -1)
        );
        lua_pop(s_lifecycle_L, 1);
    }
}

static void SeleneLifeFocus(int focused)
{
    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "focus");
    if (lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pushboolean(s_lifecycle_L, focused != 0);
        if (lua_pcall(s_lifecycle_L, 1, 0, 0) != LUA_OK)
        {
            TraceLog(LOG_WARNING, "focus(): %s", lua_tostring(s_lifecycle_L, -1));
            lua_pop(s_lifecycle_L, 1);
        }
    }
    else
    {
        lua_pop(s_lifecycle_L, 1);
    }

    lua_getglobal(s_lifecycle_L, "emit_event");
    if (!lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pop(s_lifecycle_L, 1);
        return;
    }

    lua_pushliteral(s_lifecycle_L, "focus");
    lua_pushboolean(s_lifecycle_L, focused != 0);

    if (lua_pcall(s_lifecycle_L, 2, 0, 0) != LUA_OK)
    {
        TraceLog(LOG_WARNING, "event 'focus': %s", lua_tostring(s_lifecycle_L, -1));
        lua_pop(s_lifecycle_L, 1);
    }

    if (!focused)
    {
        SeleneEmitLifecycleEvent("blur");
    }
}

static int s_last_lifecycle_orientation = -1;

static void SeleneLifeResize(int width, int height)
{
    if (width <= 0 || height <= 0) return;

    /*
     * A single resize path is shared with desktop:
     * - Android has already received its new native surface from the OS.
     * - SetWindowSize synchronizes Raylib's logical framebuffer, render
     *   target, projection and viewport against that surface.
     * - Only after the graphics state is coherent do we notify Lua.
     *
     * Do not refresh the framebuffer from Android APP_CMD_* callbacks:
     * those callbacks are independent of this lifecycle notification and
     * can race with the EGL surface/context transition.
     */
    if (IsWindowReady()) SetWindowSize(width, height);

    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "resize");
    if (lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pushinteger(s_lifecycle_L, width);
        lua_pushinteger(s_lifecycle_L, height);

        if (lua_pcall(s_lifecycle_L, 2, 0, 0) != LUA_OK)
        {
            TraceLog(LOG_WARNING, "resize(): %s", lua_tostring(s_lifecycle_L, -1));
            lua_pop(s_lifecycle_L, 1);
        }
    }
    else
    {
        lua_pop(s_lifecycle_L, 1);
    }

    lua_getglobal(s_lifecycle_L, "emit_event");
    if (lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pushliteral(s_lifecycle_L, "resize");
        lua_pushinteger(s_lifecycle_L, width);
        lua_pushinteger(s_lifecycle_L, height);

        if (lua_pcall(s_lifecycle_L, 3, 0, 0) != LUA_OK)
        {
            TraceLog(LOG_WARNING, "event 'resize': %s", lua_tostring(s_lifecycle_L, -1));
            lua_pop(s_lifecycle_L, 1);
        }
    }
    else
    {
        lua_pop(s_lifecycle_L, 1);
    }

    if (width > 0 && height > 0)
    {
        int orientation = width >= height;

        if (
            s_last_lifecycle_orientation >= 0 &&
            orientation != s_last_lifecycle_orientation
        )
        {
            lua_getglobal(s_lifecycle_L, "emit_event");
            if (lua_isfunction(s_lifecycle_L, -1))
            {
                lua_pushliteral(s_lifecycle_L, "orientation");
                lua_pushstring(
                    s_lifecycle_L,
                    orientation ? "landscape" : "portrait"
                );
                lua_pushinteger(s_lifecycle_L, width);
                lua_pushinteger(s_lifecycle_L, height);

                if (lua_pcall(s_lifecycle_L, 4, 0, 0) != LUA_OK)
                {
                    TraceLog(
                        LOG_WARNING,
                        "event 'orientation': %s",
                        lua_tostring(s_lifecycle_L, -1)
                    );
                    lua_pop(s_lifecycle_L, 1);
                }
            }
            else
            {
                lua_pop(s_lifecycle_L, 1);
            }
        }

        s_last_lifecycle_orientation = orientation;
    }
}

void SelenePlatformInitialize(lua_State *L)
{
    s_lifecycle_L = L;

    if (L != NULL)
    {
        lua_pushboolean(L, 1);
        lua_setglobal(L, "__selene_android");

        lua_pushliteral(L, "android");
        lua_setglobal(L, "__selene_platform");
    }

    SeleneAndroidLifecycleSetHandlers(
        SeleneLifeResize,
        SeleneLifeFocus
    );

    SeleneAndroidInstallLifecycleHooks();
}

void SelenePlatformShutdown(void)
{
    SeleneAndroidUninstallLifecycleHooks();
    s_lifecycle_L = NULL;
    s_last_lifecycle_orientation = -1;
}

void SelenePlatformPump(void)
{
    /* Drain JNI notifications on the Lua/runtime thread, never on the UI thread. */
    SeleneAndroidLifecyclePump();
}
