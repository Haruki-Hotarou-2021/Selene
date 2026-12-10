#ifndef SELENE_PLATFORM_H
#define SELENE_PLATFORM_H

#include "lua.h"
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
void SelenePlatformLogInfo(const char *format, ...);
void SelenePlatformLogError(const char *message);

/*
 * VFS control primitives. The Core owns the public API and storage enum;
 * adapters translate these neutral integer identifiers to native backends.
 */
int SelenePlatformVFSInitialize(void);
void SelenePlatformVFSShutdown(void);
int SelenePlatformVFSResolvePathEx(const char *path, char *out_path, size_t out_size, int *storage);
int SelenePlatformVFSResolveStoragePath(int storage, const char *relative_path, char *out_path, size_t out_size);
const char *SelenePlatformVFSGetStorageName(int storage);
void SelenePlatformVFSSetDefaultIOStorage(int storage);
int SelenePlatformVFSGetDefaultIOStorage(void);
void SelenePlatformVFSSetGameRoot(int storage, const char *relative_dir);
void SelenePlatformVFSSetGameRootSAF(const char *alias, const char *relative_dir);
void SelenePlatformVFSClearGameRoot(void);
int SelenePlatformVFSHasGameRoot(void);
int SelenePlatformVFSGetGameRootStorage(int *storage);
const char *SelenePlatformVFSGetGameRootDir(void);
const char *SelenePlatformVFSGetGameRootSAFAlias(void);
void SelenePlatformVFSSetDefaultSAFAlias(const char *alias);
const char *SelenePlatformVFSGetDefaultSAFAlias(void);


/* Full native VFS backend contract. */
int SelenePlatformVFSSetUserStoragePath(const char *path);
const char *SelenePlatformVFSGetUserStoragePath(void);
const char *SelenePlatformVFSGetDefaultIOStorageName(void);
unsigned char *SelenePlatformVFSLoadFileData(const char *path, int *bytes_read);
int SelenePlatformVFSSaveFileData(const char *path, const void *data, int data_size);
int SelenePlatformVFSFileExists(const char *path);
int SelenePlatformVFSIsDirectory(const char *path);
int SelenePlatformVFSMakeDirectory(const char *path);
int SelenePlatformVFSDeleteFile(const char *path);
const char *SelenePlatformVFSGetRealDir(const char *path);
int SelenePlatformVFSRenameFile(const char *source, const char *destination);
int SelenePlatformVFSCopyFile(const char *source, const char *destination);
int SelenePlatformVFSMoveFile(const char *source, const char *destination);
int SelenePlatformVFSGetFileLength(const char *path);
long SelenePlatformVFSGetFileModTime(const char *path);
int64_t SelenePlatformVFSGetFileSize(const char *path);
int SelenePlatformVFSFileTextFindIndex(const char *path, const char *search);
int SelenePlatformVFSFileTextReplace(const char *path, const char *search, const char *replacement);
char **SelenePlatformVFSListDirectoryEx(const char *directory, const char *filter, int scan_subdirs, int *file_count);
void SelenePlatformVFSFreeDirectoryList(char **files, int file_count);
int SelenePlatformVFSGetDirectoryFileCountEx(const char *directory, const char *filter, int scan_subdirs);
char *SelenePlatformVFSLoadFileText(const char *path);
int SelenePlatformVFSSaveFileText(const char *path, const char *text);

int SelenePlatformVFSOpenFolder(void);
int SelenePlatformVFSWaitOpenFolder(char *out_alias, size_t out_alias_size, int timeout_ms);
int SelenePlatformVFSIsOpenFolderPending(void);
int SelenePlatformVFSWasOpenFolderCancelled(void);
int SelenePlatformVFSPollOpenFolder(char *out_alias, size_t out_alias_size);
void SelenePlatformVFSPump(void);
const char *SelenePlatformVFSGetLastOpenedFolder(void);
int SelenePlatformVFSGetSafMountCount(void);
const char *SelenePlatformVFSGetSafMountAlias(int index);
const char *SelenePlatformVFSGetSafMountURI(const char *alias);
int SelenePlatformVFSIsSafAlias(const char *alias);
int SelenePlatformVFSSafParsePath(const char *path, char *out_alias, size_t alias_size, const char **out_relative);
int SelenePlatformVFSUnmountSaf(const char *alias);
int SelenePlatformVFSSafFileExists(const char *alias, const char *relative_path);
unsigned char *SelenePlatformVFSSafLoadFileData(const char *alias, const char *relative_path, int *data_size);
int SelenePlatformVFSSafSaveFileData(const char *alias, const char *relative_path, const void *data, int data_size);
char **SelenePlatformVFSSafListDirectory(const char *alias, const char *relative_path, int *count);
int SelenePlatformVFSSafMakeDirectory(const char *alias, const char *relative_path);
int SelenePlatformVFSSafDeleteFile(const char *alias, const char *relative_path);

/* Native stream primitives consumed only by the Core VFS. */
void *SelenePlatformVFSOpenFile(const char *path, const char *mode);
int64_t SelenePlatformVFSFileRead(void *file, void *buffer, uint64_t bytes);
int64_t SelenePlatformVFSFileWrite(void *file, const void *buffer, uint64_t bytes);
int64_t SelenePlatformVFSFileTell(void *file);
int SelenePlatformVFSFileSetBuffer(void *file, uint64_t buffer_size);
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
