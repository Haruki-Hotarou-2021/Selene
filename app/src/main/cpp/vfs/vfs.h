#ifndef SELENE_VFS_H
#define SELENE_VFS_H
#include <stdint.h>
#include <stddef.h>
#ifdef __cplusplus
extern "C" {
#endif
/*
 * Core-owned VFS API. Storage identifiers and paths are platform-neutral;
 * native handles and storage implementations remain behind platform/.
 */
typedef enum SeleneVFSStorage {
    SELENE_VFS_STORAGE_INTERNAL = 0,
    SELENE_VFS_STORAGE_EXTERNAL = 1,
    SELENE_VFS_STORAGE_USER = 2,
    SELENE_VFS_STORAGE_ASSETS = 3
} SeleneVFSStorage;

int SeleneVFSInitialize(void);
void SeleneVFSShutdown(void);
int SeleneVFSResolvePath(const char *path, char *out_path, size_t out_size);
int SeleneVFSResolvePathEx(const char *path, char *out_path, size_t out_size, SeleneVFSStorage *storage);
const char *SeleneVFSGetStorageName(SeleneVFSStorage storage);
void SeleneVFSSetDefaultIOStorage(SeleneVFSStorage storage);
SeleneVFSStorage SeleneVFSGetDefaultIOStorage(void);
void SeleneVFSSetGameRoot(SeleneVFSStorage storage, const char *relative_dir);
void SeleneVFSSetGameRootSAF(const char *alias, const char *relative_dir);
void SeleneVFSClearGameRoot(void);
int SeleneVFSHasGameRoot(void);
int SeleneVFSGetGameRootStorage(SeleneVFSStorage *storage);
const char *SeleneVFSGetGameRootDir(void);
const char *SeleneVFSGetGameRootSAFAlias(void);
void SeleneVFSSetDefaultSAFAlias(const char *alias);
const char *SeleneVFSGetDefaultSAFAlias(void);
typedef struct SeleneVFSStream SeleneVFSStream;
SeleneVFSStream *SeleneVFSOpenFile(const char *path, const char *mode);
int64_t SeleneVFSFileRead(SeleneVFSStream *stream, void *buffer, uint64_t bytes);
int64_t SeleneVFSFileWrite(SeleneVFSStream *stream, const void *buffer, uint64_t bytes);
int64_t SeleneVFSFileTell(SeleneVFSStream *stream);
int64_t SeleneVFSFileLength(SeleneVFSStream *stream);
int SeleneVFSFileSeek(SeleneVFSStream *stream, uint64_t position);
int SeleneVFSFileEOF(SeleneVFSStream *stream);
int SeleneVFSFileFlush(SeleneVFSStream *stream);
int SeleneVFSFileClose(SeleneVFSStream *stream);
#ifdef __cplusplus
}
#endif
#endif
