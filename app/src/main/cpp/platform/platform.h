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
void SelenePlatformLogInfo(const char *format, ...);
void SelenePlatformLogError(const char *message);


#ifdef __cplusplus
}
#endif

#ifndef LOGI
#define LOGI(...) SelenePlatformLogInfo(__VA_ARGS__)
#endif

#endif /* SELENE_PLATFORM_H */
