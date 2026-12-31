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
int SelenePlatformAndroidGetStartupGameAlias(char *out, size_t capacity) { if (out && capacity) out[0]='\0'; return 0; }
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
    return "linux";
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

static void SelenePlatformSetLuaIdentity(lua_State *L)
{
    if (L == NULL) return;

    lua_pushboolean(L, 0);
    lua_setglobal(L, "__selene_android");

    lua_pushliteral(L, "linux");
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
}

#include "../physfs_vfs.inc"

void SelenePlatformShutdown(void)
{
    /* This adapter has no persistent native lifecycle hooks to release. */
}

void SelenePlatformPump(void)
{
    /* Reserved for platform work that must run on the Core thread. */
}


#if defined(__linux__) && !defined(__ANDROID__)
#include <limits.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>
#include <signal.h>

/* Use the desktop session clipboard tools as a fallback to GLFW. */
static int SeleneLinuxTryClipboardCommand(
    const char *command,
    const char *text,
    size_t length
)
{
    FILE *pipe = popen(command, "w");
    if (pipe == NULL) return 0;

    /* A missing or unavailable clipboard utility must not terminate Selene. */
    void (*previous_sigpipe)(int) = signal(SIGPIPE, SIG_IGN);
    size_t written = fwrite(text, 1, length, pipe);
    int flushed = fflush(pipe);
    int status = pclose(pipe);
    signal(SIGPIPE, previous_sigpipe);

    return written == length &&
           flushed == 0 &&
           status != -1 &&
           WIFEXITED(status) &&
           WEXITSTATUS(status) == 0;
}

int SelenePlatformSetClipboardText(const char *text, size_t length)
{
    if (text == NULL) return 0;

    /* Prefer the clipboard provider matching the current desktop session. */
    if (getenv("WAYLAND_DISPLAY") != NULL &&
        SeleneLinuxTryClipboardCommand("wl-copy 2>/dev/null", text, length))
        return 1;

    if (SeleneLinuxTryClipboardCommand(
            "xclip -selection clipboard -i 2>/dev/null", text, length))
        return 1;

    if (SeleneLinuxTryClipboardCommand(
            "xsel --clipboard --input 2>/dev/null", text, length))
        return 1;

    if (getenv("WAYLAND_DISPLAY") == NULL &&
        SeleneLinuxTryClipboardCommand("wl-copy 2>/dev/null", text, length))
        return 1;

    return 0;
}

/* Switch the active desktop game without restarting the runtime. */
int SelenePlatformVFSSetDesktopGamePath(const char *path)
{
    char resolved[PATH_MAX];
    struct stat info;
    char *root;

    if (path == NULL || path[0] == '\0' ||
        realpath(path, resolved) == NULL ||
        stat(resolved, &info) != 0)
        return 0;

    root = resolved;
    if (S_ISREG(info.st_mode)) {
        char *slash = strrchr(resolved, '/');
        if (slash == NULL) return 0;
        *slash = '\0';
        root = resolved;
    } else if (!S_ISDIR(info.st_mode)) {
        return 0;
    }

    char main_file[PATH_MAX];
    if (snprintf(main_file, sizeof(main_file), "%s/main.lua", root) >= (int)sizeof(main_file) ||
        stat(main_file, &info) != 0 || !S_ISREG(info.st_mode))
        return 0;

    if (!PHYSFS_mount(root, "external", 0) &&
        strcmp(s_storage_paths[1], root) != 0)
        return 0;

    snprintf(s_storage_paths[1], sizeof(s_storage_paths[1]), "%s", root);
    s_game_root_storage = 1;
    s_game_root_valid = 1;
    s_game_root_dir[0] = '\0';
    svfs_linux_save_last_game(root);
    return 1;
}
#endif
