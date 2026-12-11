#include "vfs_physicsfs.h"
#include "saf.h"
#include "../platform.h"
#include "../../vfs/vfs.h"

#include <stdbool.h>
#include <stddef.h>

#if defined(__GNUC__)
#define SELENE_COMPAT_EXPORT __attribute__((visibility("default")))
#else
#define SELENE_COMPAT_EXPORT
#endif

typedef enum {
    RAYMOB_VFS_STORAGE_INTERNAL = 0,
    RAYMOB_VFS_STORAGE_EXTERNAL,
    RAYMOB_VFS_STORAGE_USER,
    RAYMOB_VFS_STORAGE_ASSETS
} RaymobVFSStorage;

/* Compatibility ABI for the embedded Lua module. Implementations are Selene-owned. */
SELENE_COMPAT_EXPORT struct android_app *GetAndroidApp(void) { return NULL; }
SELENE_COMPAT_EXPORT JNIEnv *AttachCurrentThread(void) { return NULL; }
SELENE_COMPAT_EXPORT void DetachCurrentThread(void) {}
SELENE_COMPAT_EXPORT jobject GetNativeLoaderInstance(void) { return NULL; }

SELENE_COMPAT_EXPORT bool RaymobInitVFS(void) { return SeleneVFSInitialize() != 0; }
SELENE_COMPAT_EXPORT void RaymobShutdownVFS(void) { SeleneVFSShutdown(); }
SELENE_COMPAT_EXPORT const char *RaymobGetUserStoragePath(void) { return SelenePlatformVFSGetUserStoragePath(); }
SELENE_COMPAT_EXPORT RaymobVFSStorage RaymobGetDefaultIOStorage(void) { return (RaymobVFSStorage)SeleneVFSGetDefaultIOStorage(); }
SELENE_COMPAT_EXPORT const char *RaymobGetDefaultIOStorageName(void) { return SelenePlatformVFSGetDefaultIOStorageName(); }
SELENE_COMPAT_EXPORT void RaymobClearGameRoot(void) { SeleneVFSClearGameRoot(); }
SELENE_COMPAT_EXPORT bool RaymobHasGameRoot(void) { return SeleneVFSHasGameRoot() != 0; }
SELENE_COMPAT_EXPORT const char *RaymobGetGameRootDir(void) { return SeleneVFSGetGameRootDir(); }
SELENE_COMPAT_EXPORT const char *RaymobGetGameRootSafAlias(void) { return SeleneVFSGetGameRootSAFAlias(); }

SELENE_COMPAT_EXPORT bool RaymobOpenFolder(void) { return SelenePlatformVFSOpenFolder() != 0; }
SELENE_COMPAT_EXPORT bool RaymobWaitOpenFolder(char *out, size_t cap, int timeout) { return SelenePlatformVFSWaitOpenFolder(out, cap, timeout) != 0; }
SELENE_COMPAT_EXPORT bool RaymobIsOpenFolderPending(void) { return SelenePlatformVFSIsOpenFolderPending() != 0; }
SELENE_COMPAT_EXPORT bool RaymobWasOpenFolderCancelled(void) { return SelenePlatformVFSWasOpenFolderCancelled() != 0; }
SELENE_COMPAT_EXPORT bool RaymobPollOpenFolder(char *out, size_t cap) { return SelenePlatformVFSPollOpenFolder(out, cap) != 0; }
SELENE_COMPAT_EXPORT void RaymobSafPump(void) { SelenePlatformVFSPump(); }
SELENE_COMPAT_EXPORT const char *RaymobGetLastOpenedFolder(void) { return SelenePlatformVFSGetLastOpenedFolder(); }
SELENE_COMPAT_EXPORT bool RaymobRestartApp(void) { return false; }

SELENE_COMPAT_EXPORT int RaymobGetSafMountCount(void) { return SelenePlatformVFSGetSafMountCount(); }
SELENE_COMPAT_EXPORT const char *RaymobGetSafMountAlias(int i) { return SelenePlatformVFSGetSafMountAlias(i); }
SELENE_COMPAT_EXPORT const char *RaymobGetSafMountUri(const char *a) { return SelenePlatformVFSGetSafMountURI(a); }
SELENE_COMPAT_EXPORT bool RaymobIsSafAlias(const char *a) { return SelenePlatformVFSIsSafAlias(a) != 0; }
SELENE_COMPAT_EXPORT bool RaymobUnmountSaf(const char *a) { return SelenePlatformVFSUnmountSaf(a) != 0; }
SELENE_COMPAT_EXPORT void RaymobSafInit(void) {}
SELENE_COMPAT_EXPORT void RaymobSafShutdown(void) {}
SELENE_COMPAT_EXPORT bool RaymobSafParsePath(const char *p, char *a, size_t n, const char **r) { return SelenePlatformVFSSafParsePath(p, a, n, r) != 0; }
SELENE_COMPAT_EXPORT bool RaymobSafFileExists(const char *a, const char *p) { return SeleneSafFileExists(a, p) != 0; }
SELENE_COMPAT_EXPORT long long RaymobSafFileStamp(const char *a, const char *p) { return (long long)SeleneSafGetFileModTime(a, p); }
SELENE_COMPAT_EXPORT unsigned char *RaymobSafLoadFileData(const char *a, const char *p, int *n) { return SeleneSafLoadFileData(a, p, n); }
SELENE_COMPAT_EXPORT bool RaymobSafSaveFileData(const char *a, const char *p, const void *d, int n) { return SeleneSafSaveFileData(a, p, d, n) != 0; }
SELENE_COMPAT_EXPORT char **RaymobSafListDirectory(const char *a, const char *p, int *n) { return SeleneSafListDirectory(a, p, n); }
SELENE_COMPAT_EXPORT bool RaymobSafMakeDirectory(const char *a, const char *p) { return SeleneSafMakeDirectory(a, p) != 0; }
SELENE_COMPAT_EXPORT bool RaymobSafDeleteFile(const char *a, const char *p) { return SeleneSafDeleteFile(a, p) != 0; }

SELENE_COMPAT_EXPORT void RaymobRegisterRaylibVFS(void) { SeleneVFSRegisterRaylibCallbacks(); }
SELENE_COMPAT_EXPORT PHYSFS_sint64 RaymobVFSFileRead(PHYSFS_File *f, void *b, PHYSFS_uint64 n) { return SeleneAndroidVFSFileRead(f, b, n); }
SELENE_COMPAT_EXPORT PHYSFS_sint64 RaymobVFSFileWrite(PHYSFS_File *f, const void *b, PHYSFS_uint64 n) { return SeleneAndroidVFSFileWrite(f, b, n); }
SELENE_COMPAT_EXPORT bool RaymobVFSFileSeek(PHYSFS_File *f, PHYSFS_uint64 p) { return SeleneAndroidVFSFileSeek(f, p); }
SELENE_COMPAT_EXPORT PHYSFS_sint64 RaymobVFSFileTell(PHYSFS_File *f) { return SeleneAndroidVFSFileTell(f); }
SELENE_COMPAT_EXPORT PHYSFS_sint64 RaymobVFSFileLength(PHYSFS_File *f) { return SeleneAndroidVFSFileLength(f); }
SELENE_COMPAT_EXPORT bool RaymobVFSFileSetBuffer(PHYSFS_File *f, PHYSFS_uint64 n) { return SeleneAndroidVFSFileSetBuffer(f, n); }
SELENE_COMPAT_EXPORT bool RaymobVFSFileFlush(PHYSFS_File *f) { return SeleneAndroidVFSFileFlush(f); }
SELENE_COMPAT_EXPORT bool RaymobVFSFileEOF(PHYSFS_File *f) { return SeleneAndroidVFSFileEOF(f); }
SELENE_COMPAT_EXPORT bool RaymobVFSFileClose(PHYSFS_File *f) { return SeleneAndroidVFSFileClose(f); }
SELENE_COMPAT_EXPORT bool RaymobVFSFileIsOpen(PHYSFS_File *f) { return SeleneAndroidVFSFileIsOpen(f); }
SELENE_COMPAT_EXPORT int RaymobVFSGetFileLength(const char *p) { return SeleneAndroidVFSGetFileLength(p); }
SELENE_COMPAT_EXPORT long RaymobVFSGetFileModTime(const char *p) { return SeleneAndroidVFSGetFileModTime(p); }
SELENE_COMPAT_EXPORT PHYSFS_sint64 RaymobVFSGetFileSize(const char *p) { return SeleneAndroidVFSGetFileSize(p); }
SELENE_COMPAT_EXPORT bool RaymobVFSRenameFile(const char *a, const char *b) { return SeleneAndroidVFSRenameFile(a, b); }
SELENE_COMPAT_EXPORT bool RaymobVFSCopyFile(const char *a, const char *b) { return SeleneAndroidVFSCopyFile(a, b); }
SELENE_COMPAT_EXPORT bool RaymobVFSMoveFile(const char *a, const char *b) { return SeleneAndroidVFSMoveFile(a, b); }
SELENE_COMPAT_EXPORT char **RaymobVFSListDirectory(const char *p, int *n) { return SeleneAndroidVFSListDirectory(p, n); }
SELENE_COMPAT_EXPORT char **RaymobVFSListDirectoryEx(const char *p, const char *f, bool recursive, int *n) { return SeleneAndroidVFSListDirectoryEx(p, f, recursive, n); }
SELENE_COMPAT_EXPORT void RaymobVFSFreeDirectoryList(char **p, int n) { SeleneAndroidVFSFreeDirectoryList(p, n); }
SELENE_COMPAT_EXPORT int RaymobVFSGetDirectoryFileCount(const char *p) { return SeleneAndroidVFSGetDirectoryFileCount(p); }
SELENE_COMPAT_EXPORT int RaymobVFSGetDirectoryFileCountEx(const char *p, const char *f, bool recursive) { return SeleneAndroidVFSGetDirectoryFileCountEx(p, f, recursive); }
SELENE_COMPAT_EXPORT char *RaymobVFSLoadFileText(const char *p) { return SeleneAndroidVFSLoadFileText(p); }
SELENE_COMPAT_EXPORT bool RaymobVFSSaveFileText(const char *p, const char *t) { return SeleneAndroidVFSSaveFileText(p, t); }

SELENE_COMPAT_EXPORT void RaymobSetDefaultSafAlias(const char *a) { SelenePlatformVFSSetDefaultSAFAlias(a); }
SELENE_COMPAT_EXPORT const char *RaymobGetDefaultSafAlias(void) { return SelenePlatformVFSGetDefaultSAFAlias(); }
