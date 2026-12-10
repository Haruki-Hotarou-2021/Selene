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

/* Complete VFS surface. Boolean results are represented as int for ABI stability. */
int SeleneVFSSetUserStoragePath(const char *path);
const char *SeleneVFSGetUserStoragePath(void);
const char *SeleneVFSGetDefaultIOStorageName(void);
unsigned char *SeleneVFSLoadFileData(const char *path, int *bytes_read);
int SeleneVFSSaveFileData(const char *path, const void *data, int data_size);
int SeleneVFSFileExists(const char *path);
int SeleneVFSIsDirectory(const char *path);
int SeleneVFSMakeDirectory(const char *path);
int SeleneVFSDeleteFile(const char *path);
const char *SeleneVFSGetRealDir(const char *path);
int SeleneVFSRenameFile(const char *source, const char *destination);
int SeleneVFSCopyFile(const char *source, const char *destination);
int SeleneVFSMoveFile(const char *source, const char *destination);
int SeleneVFSGetFileLength(const char *path);
long SeleneVFSGetFileModTime(const char *path);
int64_t SeleneVFSGetFileSize(const char *path);
int SeleneVFSFileTextFindIndex(const char *path, const char *search);
int SeleneVFSFileTextReplace(const char *path, const char *search, const char *replacement);
char **SeleneVFSListDirectory(const char *directory, int *file_count);
char **SeleneVFSListDirectoryEx(const char *directory, const char *filter, int scan_subdirs, int *file_count);
void SeleneVFSFreeDirectoryList(char **files, int file_count);
int SeleneVFSGetDirectoryFileCount(const char *directory);
int SeleneVFSGetDirectoryFileCountEx(const char *directory, const char *filter, int scan_subdirs);
char *SeleneVFSLoadFileText(const char *path);
int SeleneVFSSaveFileText(const char *path, const char *text);
void SeleneVFSRegisterRaylibCallbacks(void);

/* SAF folder picker and mounted-document API. Unsupported platforms return failure/no mounts. */
int SeleneVFSOpenFolder(void);
int SeleneVFSWaitOpenFolder(char *out_alias, size_t out_alias_size, int timeout_ms);
int SeleneVFSIsOpenFolderPending(void);
int SeleneVFSWasOpenFolderCancelled(void);
int SeleneVFSPollOpenFolder(char *out_alias, size_t out_alias_size);
void SeleneVFSPump(void);
const char *SeleneVFSGetLastOpenedFolder(void);
int SeleneVFSGetSafMountCount(void);
const char *SeleneVFSGetSafMountAlias(int index);
const char *SeleneVFSGetSafMountURI(const char *alias);
int SeleneVFSIsSafAlias(const char *alias);
int SeleneVFSSafParsePath(const char *path, char *out_alias, size_t alias_size, const char **out_relative);
int SeleneVFSUnmountSaf(const char *alias);
int SeleneVFSSafFileExists(const char *alias, const char *relative_path);
unsigned char *SeleneVFSSafLoadFileData(const char *alias, const char *relative_path, int *data_size);
int SeleneVFSSafSaveFileData(const char *alias, const char *relative_path, const void *data, int data_size);
char **SeleneVFSSafListDirectory(const char *alias, const char *relative_path, int *count);
int SeleneVFSSafMakeDirectory(const char *alias, const char *relative_path);
int SeleneVFSSafDeleteFile(const char *alias, const char *relative_path);

typedef struct SeleneVFSStream SeleneVFSStream;
SeleneVFSStream *SeleneVFSOpenFile(const char *path, const char *mode);
int64_t SeleneVFSFileRead(SeleneVFSStream *stream, void *buffer, uint64_t bytes);
int64_t SeleneVFSFileWrite(SeleneVFSStream *stream, const void *buffer, uint64_t bytes);
int64_t SeleneVFSFileTell(SeleneVFSStream *stream);
int SeleneVFSFileSetBuffer(SeleneVFSStream *stream, uint64_t buffer_size);
int SeleneVFSFileIsOpen(SeleneVFSStream *stream);
int64_t SeleneVFSFileLength(SeleneVFSStream *stream);
int SeleneVFSFileSeek(SeleneVFSStream *stream, uint64_t position);
int SeleneVFSFileEOF(SeleneVFSStream *stream);
int SeleneVFSFileFlush(SeleneVFSStream *stream);
int SeleneVFSFileClose(SeleneVFSStream *stream);
#ifdef __cplusplus
}
#endif
#endif
