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

/* Platform identity and capability metadata, implemented by each adapter. */
const char *SelenePlatformGetName(void);
int SelenePlatformHasCapability(const char *capability);
const char *const *SelenePlatformGetCapabilities(size_t *count);
void SelenePlatformLogInfo(const char *format, ...);
void SelenePlatformLogError(const char *message);
#if defined(__linux__) && !defined(__ANDROID__)
int SelenePlatformVFSSetDesktopGamePath(const char *path);
#endif


#ifdef __cplusplus
}
#endif

#ifndef LOGI
#define LOGI(...) SelenePlatformLogInfo(__VA_ARGS__)
#endif

#endif /* SELENE_PLATFORM_H */
