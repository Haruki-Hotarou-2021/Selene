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
