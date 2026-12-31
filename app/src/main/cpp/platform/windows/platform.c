#include "../platform.h"
#include "physfs.h"
#include "raylib.h"
#include <stdint.h>

#include <stdio.h>
#include <stdarg.h>
#include <string.h>


/* Android-only services are safe no-ops on this platform. */
int SelenePlatformAndroidSetOrientation(int orientation) { (void)orientation; return 0; }
int SelenePlatformAndroidGetOrientation(void) { return -1; }
int SelenePlatformAndroidGetRequestedOrientation(void) { return -1; }
void SelenePlatformAndroidSensorsInitialize(void) {}
void SelenePlatformAndroidSensorEnable(int sensor) { (void)sensor; }
void SelenePlatformAndroidSensorDisable(int sensor) { (void)sensor; }
int SelenePlatformAndroidSensorIsAvailable(int sensor) { (void)sensor; return 0; }
void SelenePlatformAndroidGetAccelerometer(float *x, float *y, float *z) { if (x) *x=0; if (y) *y=0; if (z) *z=0; }
void SelenePlatformAndroidGetGyroscope(float *x, float *y, float *z) { if (x) *x=0; if (y) *y=0; if (z) *z=0; }

int SelenePlatformAndroidGetSafMountCount(void) { return 0; }
int SelenePlatformAndroidSetStartupGameAlias(const char *alias) { (void)alias; return 0; }
int SelenePlatformAndroidGetStartupGameAlias(char *out, size_t capacity) { if (out && capacity) out[0]='\0'; return -1; }
int SelenePlatformAndroidExitApplication(int clear_startup_game) { (void)clear_startup_game; return 0; }
int SelenePlatformAndroidShowSoftKeyboard(void) { return 0; }
int SelenePlatformAndroidHideSoftKeyboard(void) { return 0; }
int SelenePlatformAndroidGetLastSoftKeyCode(void) { return 0; }
int SelenePlatformAndroidGetLastSoftKeyLabel(void) { return 0; }
int SelenePlatformAndroidGetLastSoftKeyUnicode(void) { return 0; }
int SelenePlatformAndroidClearLastSoftKey(void) { return 0; }
int SelenePlatformAndroidShowToast(const char *text, int duration, int gravity, int background, int foreground) { (void)text; (void)duration; (void)gravity; (void)background; (void)foreground; return 0; }
int SelenePlatformAndroidShowNotificationJson(const char *json) { (void)json; return 0; }
int SelenePlatformAndroidCancelNotification(int id) { (void)id; return 0; }
int SelenePlatformAndroidCancelAllNotifications(void) { return 0; }
int SelenePlatformAndroidRequestNotificationPermission(void) { return 0; }
int SelenePlatformAndroidHasNotificationPermission(void) { return 0; }
int SelenePlatformAndroidConsumeNotificationReply(char *out, size_t capacity) { if (out && capacity) out[0]='\0'; return 0; }
int SelenePlatformAndroidConsumeNotificationAction(char *out, size_t capacity) { if (out && capacity) out[0]='\0'; return 0; }
float SelenePlatformAndroidGetAccelerometerX(void) { return 0.0f; }
float SelenePlatformAndroidGetAccelerometerY(void) { return 0.0f; }
float SelenePlatformAndroidGetAccelerometerZ(void) { return 0.0f; }
float SelenePlatformAndroidGetGyroscopeX(void) { return 0.0f; }
float SelenePlatformAndroidGetGyroscopeY(void) { return 0.0f; }
float SelenePlatformAndroidGetGyroscopeZ(void) { return 0.0f; }
int SelenePlatformTakeDroppedFile(char *out, size_t capacity)
{
    FilePathList dropped;
    size_t length;
    int result = -1;
    if (out == NULL || capacity == 0) return 0;
    out[0] = '\0';
    if (!IsFileDropped()) return -1;
    result = 0;
    dropped = LoadDroppedFiles();
    if (dropped.count > 0 && dropped.paths != NULL && dropped.paths[0] != NULL)
    {
        length = strlen(dropped.paths[0]);
        if (length + 1 <= capacity)
        {
            memcpy(out, dropped.paths[0], length + 1);
            result = 1;
        }
    }
    UnloadDroppedFiles(dropped);
    return result;
}

const char *SelenePlatformGetName(void)
{
    return "windows";
}

int SelenePlatformHasCapability(const char *capability)
{
    (void)capability;
    return 0;
}

const char *const *SelenePlatformGetCapabilities(size_t *count)
{
    if (count != NULL) *count = 0;
    return NULL;
}


/* Desktop lifecycle events mirror the Android Core contract. */
static lua_State *s_desktop_lifecycle_L = NULL;
static int s_desktop_lifecycle_ready = 0;
static int s_desktop_last_width = 0;
static int s_desktop_last_height = 0;
static int s_desktop_last_focus = -1;
static int s_desktop_last_orientation = -1;

static void SeleneDesktopEmitEvent(const char *name, int has_size, int width, int height)
{
    lua_State *L = s_desktop_lifecycle_L;
    if (L == NULL) return;
    lua_getglobal(L, "emit_event");
    if (!lua_isfunction(L, -1)) { lua_pop(L, 1); return; }
    lua_pushstring(L, name);
    int nargs = 1;
    if (has_size) {
        lua_pushinteger(L, width);
        lua_pushinteger(L, height);
        nargs = 3;
    }
    if (lua_pcall(L, nargs, 0, 0) != LUA_OK) {
        TraceLog(LOG_WARNING, "event '%s': %s", name, lua_tostring(L, -1));
        lua_pop(L, 1);
    }
}

static void SeleneDesktopNotifyFocus(int focused)
{
    lua_State *L = s_desktop_lifecycle_L;
    if (L == NULL) return;
    lua_getglobal(L, "focus");
    if (lua_isfunction(L, -1)) {
        lua_pushboolean(L, focused != 0);
        if (lua_pcall(L, 1, 0, 0) != LUA_OK) {
            TraceLog(LOG_WARNING, "focus(): %s", lua_tostring(L, -1));
            lua_pop(L, 1);
        }
    } else lua_pop(L, 1);
    lua_getglobal(L, "emit_event");
    if (lua_isfunction(L, -1)) {
        lua_pushliteral(L, "focus");
        lua_pushboolean(L, focused != 0);
        if (lua_pcall(L, 2, 0, 0) != LUA_OK) {
            TraceLog(LOG_WARNING, "event 'focus': %s", lua_tostring(L, -1));
            lua_pop(L, 1);
        }
    } else lua_pop(L, 1);
    if (!focused) SeleneDesktopEmitEvent("blur", 0, 0, 0);
}

static void SeleneDesktopNotifyResize(int width, int height)
{
    lua_State *L = s_desktop_lifecycle_L;
    if (L == NULL || width <= 0 || height <= 0) return;
    lua_getglobal(L, "resize");
    if (lua_isfunction(L, -1)) {
        lua_pushinteger(L, width);
        lua_pushinteger(L, height);
        if (lua_pcall(L, 2, 0, 0) != LUA_OK) {
            TraceLog(LOG_WARNING, "resize(): %s", lua_tostring(L, -1));
            lua_pop(L, 1);
        }
    } else lua_pop(L, 1);
    SeleneDesktopEmitEvent("resize", 1, width, height);
}

static void SelenePlatformSetLuaIdentity(lua_State *L)
{
    if (L == NULL) return;

    lua_pushboolean(L, 0);
    lua_setglobal(L, "__selene_android");

    lua_pushliteral(L, "windows");
    lua_setglobal(L, "__selene_platform");
}

void SelenePlatformLogInfo(const char *format, ...)
{
    va_list args;
    va_start(args, format);
    fprintf(stderr, "[Selene] ");
    vfprintf(stderr, format, args);
    fputc('\n', stderr);
    va_end(args);
}

void SelenePlatformLogError(const char *message)
{
    if (message == NULL) message = "unknown error";
    fprintf(stderr, "[Selene] ERROR: %s\n", message);
    fflush(stderr);
}

void SelenePlatformInitialize(lua_State *L)
{
    SelenePlatformSetLuaIdentity(L);
    s_desktop_lifecycle_L = L;
    s_desktop_lifecycle_ready = 0;
    s_desktop_last_focus = -1;
    s_desktop_last_orientation = -1;
}

#include "../physfs_vfs.inc"

void SelenePlatformShutdown(void)
{
    s_desktop_lifecycle_L = NULL;
    s_desktop_lifecycle_ready = 0;
    s_desktop_last_focus = -1;
    s_desktop_last_orientation = -1;
}

void SelenePlatformPump(void)
{
    int width, height, focused;
    if (s_desktop_lifecycle_L == NULL || !IsWindowReady()) return;
    width = GetScreenWidth();
    height = GetScreenHeight();
    focused = IsWindowFocused() ? 1 : 0;
    if (!s_desktop_lifecycle_ready) {
        s_desktop_last_width = width;
        s_desktop_last_height = height;
        s_desktop_last_focus = focused;
        s_desktop_last_orientation = width >= height ? 1 : 0;
        s_desktop_lifecycle_ready = 1;
        return;
    }
    if (width > 0 && height > 0 &&
        (width != s_desktop_last_width || height != s_desktop_last_height)) {
        s_desktop_last_width = width;
        s_desktop_last_height = height;
        SeleneDesktopNotifyResize(width, height);
        int orientation = width >= height ? 1 : 0;
        if (s_desktop_last_orientation >= 0 && orientation != s_desktop_last_orientation) {
            lua_State *L = s_desktop_lifecycle_L;
            lua_getglobal(L, "emit_event");
            if (lua_isfunction(L, -1)) {
                lua_pushliteral(L, "orientation");
                lua_pushstring(L, orientation ? "landscape" : "portrait");
                lua_pushinteger(L, width);
                lua_pushinteger(L, height);
                if (lua_pcall(L, 4, 0, 0) != LUA_OK) {
                    TraceLog(LOG_WARNING, "event 'orientation': %s", lua_tostring(L, -1));
                    lua_pop(L, 1);
                }
            } else lua_pop(L, 1);
        }
        s_desktop_last_orientation = orientation;
    }
    if (focused != s_desktop_last_focus) {
        s_desktop_last_focus = focused;
        SeleneDesktopNotifyFocus(focused);
    }
}
