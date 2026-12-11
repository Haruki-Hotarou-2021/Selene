#ifndef SELENE_ANDROID_VFS_PHYSFS_H
#define SELENE_ANDROID_VFS_PHYSFS_H
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include "physfs.h"
typedef enum {
    SELENE_ANDROID_VFS_STORAGE_INTERNAL = 0,
    SELENE_ANDROID_VFS_STORAGE_EXTERNAL,
    SELENE_ANDROID_VFS_STORAGE_USER,
    SELENE_ANDROID_VFS_STORAGE_ASSETS
} SeleneAndroidVFSStorage;
bool SeleneAndroidInitVFS(void);
void SeleneAndroidShutdownVFS(void);
bool SeleneAndroidResolveVFSPathEx(const char *, char *, size_t, SeleneAndroidVFSStorage *);
const char *SeleneAndroidGetVFSStorageName(SeleneAndroidVFSStorage);
bool SeleneAndroidSetUserStoragePath(const char *);
const char *SeleneAndroidGetUserStoragePath(void);
void SeleneAndroidSetDefaultIOStorage(SeleneAndroidVFSStorage);
SeleneAndroidVFSStorage SeleneAndroidGetDefaultIOStorage(void);
const char *SeleneAndroidGetDefaultIOStorageName(void);
void SeleneAndroidSetDefaultSafAlias(const char *);
const char *SeleneAndroidGetDefaultSafAlias(void);
void SeleneAndroidSetGameRoot(SeleneAndroidVFSStorage, const char *);
void SeleneAndroidSetGameRootSaf(const char *, const char *);
void SeleneAndroidClearGameRoot(void);
bool SeleneAndroidHasGameRoot(void);
bool SeleneAndroidGetGameRootStorage(SeleneAndroidVFSStorage *);
const char *SeleneAndroidGetGameRootDir(void);
const char *SeleneAndroidGetGameRootSafAlias(void);
PHYSFS_File *SeleneAndroidVFSOpenFile(const char *, const char *);
PHYSFS_sint64 SeleneAndroidVFSFileRead(PHYSFS_File *, void *, PHYSFS_uint64);
PHYSFS_sint64 SeleneAndroidVFSFileWrite(PHYSFS_File *, const void *, PHYSFS_uint64);
PHYSFS_sint64 SeleneAndroidVFSFileTell(PHYSFS_File *);
bool SeleneAndroidVFSFileSetBuffer(PHYSFS_File *, PHYSFS_uint64);
PHYSFS_sint64 SeleneAndroidVFSFileLength(PHYSFS_File *);
bool SeleneAndroidVFSFileSeek(PHYSFS_File *, PHYSFS_uint64);
bool SeleneAndroidVFSFileEOF(PHYSFS_File *);
bool SeleneAndroidVFSFileFlush(PHYSFS_File *);
bool SeleneAndroidVFSFileClose(PHYSFS_File *);
bool SeleneAndroidVFSFileIsOpen(PHYSFS_File *);
unsigned char *SeleneAndroidVFSLoadFileData(const char *, int *);
bool SeleneAndroidVFSSaveFileData(const char *, const void *, int);
bool SeleneAndroidVFSFileExists(const char *);
bool SeleneAndroidVFSIsDirectory(const char *);
bool SeleneAndroidVFSMakeDirectory(const char *);
const char *SeleneAndroidVFSGetRealDir(const char *);
int SeleneAndroidVFSGetFileLength(const char *);
long SeleneAndroidVFSGetFileModTime(const char *);
bool SeleneAndroidVFSDeleteFile(const char *);
bool SeleneAndroidVFSRenameFile(const char *, const char *);
bool SeleneAndroidVFSCopyFile(const char *, const char *);
bool SeleneAndroidVFSMoveFile(const char *, const char *);
int SeleneAndroidVFSFileTextReplace(const char *, const char *, const char *);
int SeleneAndroidVFSFileTextFindIndex(const char *, const char *);
PHYSFS_sint64 SeleneAndroidVFSGetFileSize(const char *);
char **SeleneAndroidVFSListDirectory(const char *, int *);
char **SeleneAndroidVFSListDirectoryEx(const char *, const char *, bool, int *);
void SeleneAndroidVFSFreeDirectoryList(char **, int);
int SeleneAndroidVFSGetDirectoryFileCount(const char *);
int SeleneAndroidVFSGetDirectoryFileCountEx(const char *, const char *, bool);
char *SeleneAndroidVFSLoadFileText(const char *);
bool SeleneAndroidVFSSaveFileText(const char *, const char *);
void SeleneAndroidRegisterRaylibVFS(void);
#endif
