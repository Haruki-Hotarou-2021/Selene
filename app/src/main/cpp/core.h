#ifndef SELENE_CORE_H
#define SELENE_CORE_H

/*
 * Selene Core public umbrella header.
 *
 * This is the single public entry point for Core consumers and for the
 * Lua binding generator. Add every new platform-neutral Core subsystem
 * here; never include platform adapter headers from this file.
 */

#include "events/events.h"
#include "vfs/vfs.h"

#ifdef __cplusplus
extern "C" {
#endif

/* Initializes Core subsystems in dependency order. */
int SeleneCoreInitialize(void);

/* Shuts down initialized Core subsystems in reverse dependency order. */
void SeleneCoreShutdown(void);

/* Advances Core and platform subsystems that require main-thread pumping. */
void SeleneCorePump(void);

/* Platform-neutral public API; platform adapter details remain private. */
/* Platform-neutral Android service facade; unsupported platforms return zero. */
int SeleneCoreAndroidSetOrientation(int orientation);
int SeleneCoreAndroidGetOrientation(void);
int SeleneCoreAndroidGetRequestedOrientation(void);
void SeleneCoreAndroidSensorsInitialize(void);
void SeleneCoreAndroidSensorEnable(int sensor);
void SeleneCoreAndroidSensorDisable(int sensor);
int SeleneCoreAndroidSensorIsAvailable(int sensor);
void SeleneCoreAndroidGetAccelerometer(float *x, float *y, float *z);
void SeleneCoreAndroidGetGyroscope(float *x, float *y, float *z);

/* Android services routed through Core; string results are copied into caller buffers. */
int SeleneCoreAndroidGetSafMountCount(void);
int SeleneCoreAndroidSetStartupGameAlias(const char *alias);
int SeleneCoreAndroidGetStartupGameAlias(char *out, size_t capacity);
int SeleneCoreAndroidExitApplication(int clear_startup_game);
int SeleneCoreAndroidShowSoftKeyboard(void);
int SeleneCoreAndroidHideSoftKeyboard(void);
int SeleneCoreAndroidGetLastSoftKeyCode(void);
int SeleneCoreAndroidGetLastSoftKeyLabel(void);
int SeleneCoreAndroidGetLastSoftKeyUnicode(void);
int SeleneCoreAndroidClearLastSoftKey(void);
int SeleneCoreAndroidShowToast(const char *text, int duration, int gravity, int background, int foreground);
int SeleneCoreAndroidShowNotificationJson(const char *json);
int SeleneCoreAndroidCancelNotification(int id);
int SeleneCoreAndroidCancelAllNotifications(void);
int SeleneCoreAndroidRequestNotificationPermission(void);
int SeleneCoreAndroidHasNotificationPermission(void);
int SeleneCoreAndroidConsumeNotificationReply(char *out, size_t capacity);
int SeleneCoreAndroidConsumeNotificationAction(char *out, size_t capacity);
float SeleneCoreAndroidGetAccelerometerX(void);
float SeleneCoreAndroidGetAccelerometerY(void);
float SeleneCoreAndroidGetAccelerometerZ(void);
float SeleneCoreAndroidGetGyroscopeX(void);
float SeleneCoreAndroidGetGyroscopeY(void);
float SeleneCoreAndroidGetGyroscopeZ(void);
int SeleneCoreTakeDroppedFile(char *out, size_t capacity);

const char *SeleneCoreGetPlatformName(void);
int SeleneCoreIsAndroid(void);
int SeleneCoreIsLinux(void);
int SeleneCoreIsWindows(void);
int SeleneCoreHasPlatformCapability(const char *capability);
size_t SeleneCoreGetPlatformCapabilityCount(void);
const char *SeleneCoreGetPlatformCapability(size_t index);

#ifdef __cplusplus
}
#endif

#endif /* SELENE_CORE_H */
