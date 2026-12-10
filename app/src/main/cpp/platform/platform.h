#ifndef SELENE_PLATFORM_H
#define SELENE_PLATFORM_H

#include "lua.h"
#include <stdint.h>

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
void SelenePlatformLogInfo(const char *format, ...);
void SelenePlatformLogError(const char *message);

/* Native stream primitives consumed only by the Core VFS. */
void *SelenePlatformVFSOpenFile(const char *path, const char *mode);
int64_t SelenePlatformVFSFileRead(void *file, void *buffer, uint64_t bytes);
int64_t SelenePlatformVFSFileWrite(void *file, const void *buffer, uint64_t bytes);
int64_t SelenePlatformVFSFileTell(void *file);
int64_t SelenePlatformVFSFileLength(void *file);
int SelenePlatformVFSFileSeek(void *file, uint64_t position);
int SelenePlatformVFSFileEOF(void *file);
int SelenePlatformVFSFileFlush(void *file);
int SelenePlatformVFSFileClose(void *file);

#ifdef __cplusplus
}
#endif

#ifndef LOGI
#define LOGI(...) SelenePlatformLogInfo(__VA_ARGS__)
#endif

#endif /* SELENE_PLATFORM_H */
