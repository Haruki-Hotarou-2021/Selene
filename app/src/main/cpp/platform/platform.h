#ifndef SELENE_PLATFORM_H
#define SELENE_PLATFORM_H

#include "lua.h"
#include "vfs_backend.h"
#include <stdint.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/*
 * Platform boundary used by the shared Selene runtime.
 *
 * Each target platform must provide these functions in its own
 * cpp/platform/<platform>/ implementation.
 */
void SelenePlatformInitialize(lua_State *L);
void SelenePlatformShutdown(void);
void SelenePlatformPump(void);

/* Private Android-service adapter contract; desktop/web adapters provide safe fallbacks. */
int SelenePlatformAndroidSetOrientation(int orientation);
int SelenePlatformAndroidGetOrientation(void);
int SelenePlatformAndroidGetRequestedOrientation(void);
void SelenePlatformAndroidSensorsInitialize(void);
void SelenePlatformAndroidSensorEnable(int sensor);
void SelenePlatformAndroidSensorDisable(int sensor);
int SelenePlatformAndroidSensorIsAvailable(int sensor);
void SelenePlatformAndroidGetAccelerometer(float *x, float *y, float *z);
void SelenePlatformAndroidGetGyroscope(float *x, float *y, float *z);

/* Android services routed through Core; string results are copied into caller buffers. */
int SelenePlatformAndroidGetSafMountCount(void);
int SelenePlatformAndroidSetStartupGameAlias(const char *alias);
int SelenePlatformAndroidGetStartupGameAlias(char *out, size_t capacity);
int SelenePlatformAndroidExitApplication(int clear_startup_game);
int SelenePlatformAndroidShowSoftKeyboard(void);
int SelenePlatformAndroidHideSoftKeyboard(void);
int SelenePlatformAndroidGetLastSoftKeyCode(void);
int SelenePlatformAndroidGetLastSoftKeyLabel(void);
int SelenePlatformAndroidGetLastSoftKeyUnicode(void);
int SelenePlatformAndroidClearLastSoftKey(void);
int SelenePlatformAndroidShowToast(const char *text, int duration, int gravity, int background, int foreground);
int SelenePlatformAndroidShowNotificationJson(const char *json);
int SelenePlatformAndroidCancelNotification(int id);
int SelenePlatformAndroidCancelAllNotifications(void);
int SelenePlatformAndroidRequestNotificationPermission(void);
int SelenePlatformAndroidHasNotificationPermission(void);
int SelenePlatformAndroidConsumeNotificationReply(char *out, size_t capacity);
int SelenePlatformAndroidConsumeNotificationAction(char *out, size_t capacity);
float SelenePlatformAndroidGetAccelerometerX(void);
float SelenePlatformAndroidGetAccelerometerY(void);
float SelenePlatformAndroidGetAccelerometerZ(void);
float SelenePlatformAndroidGetGyroscopeX(void);
float SelenePlatformAndroidGetGyroscopeY(void);
float SelenePlatformAndroidGetGyroscopeZ(void);
int SelenePlatformTakeDroppedFile(char *out, size_t capacity);

/* Platform identity and capability metadata, implemented by each adapter. */
const char *SelenePlatformGetName(void);
int SelenePlatformHasCapability(const char *capability);
const char *const *SelenePlatformGetCapabilities(size_t *count);
void SelenePlatformLogInfo(const char *format, ...);
void SelenePlatformLogError(const char *message);
#if defined(__linux__) && !defined(__ANDROID__)
int SelenePlatformVFSSetDesktopGamePath(const char *path);
int SelenePlatformSetClipboardText(const char *text, size_t length);
#endif


#ifdef __cplusplus
}
#endif

#ifndef LOGI
#define LOGI(...) SelenePlatformLogInfo(__VA_ARGS__)
#endif

#endif /* SELENE_PLATFORM_H */
