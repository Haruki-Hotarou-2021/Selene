#include "vfs.h"
#include "../platform/platform.h"
#include "raylib.h"
#include <stdlib.h>
#include <limits.h>
struct SeleneVFSStream { void *native; int open; };

int SeleneVFSInitialize(void) { return SelenePlatformVFSInitialize(); }
void SeleneVFSShutdown(void) { SelenePlatformVFSShutdown(); }
int SeleneVFSResolvePathEx(const char *p, char *o, size_t n, SeleneVFSStorage *s)
{
    if (!p || !o || n == 0) return 0;
    int storage = (int)SELENE_VFS_STORAGE_INTERNAL;
    int found = SelenePlatformVFSResolvePathEx(p, o, n, &storage);
    if (found && s) *s = (SeleneVFSStorage)storage;
    return found;
}
int SeleneVFSResolvePath(const char *p, char *o, size_t n)
{ return SeleneVFSResolvePathEx(p, o, n, NULL); }
const char *SeleneVFSGetStorageName(SeleneVFSStorage s)
{ return SelenePlatformVFSGetStorageName((int)s); }
void SeleneVFSSetDefaultIOStorage(SeleneVFSStorage s)
{ SelenePlatformVFSSetDefaultIOStorage((int)s); }
SeleneVFSStorage SeleneVFSGetDefaultIOStorage(void)
{ return (SeleneVFSStorage)SelenePlatformVFSGetDefaultIOStorage(); }
void SeleneVFSSetGameRoot(SeleneVFSStorage s, const char *d)
{ SelenePlatformVFSSetGameRoot((int)s, d); }
void SeleneVFSSetGameRootSAF(const char *a, const char *d)
{ SelenePlatformVFSSetGameRootSAF(a, d); }
void SeleneVFSClearGameRoot(void) { SelenePlatformVFSClearGameRoot(); }
int SeleneVFSHasGameRoot(void) { return SelenePlatformVFSHasGameRoot(); }
int SeleneVFSGetGameRootStorage(SeleneVFSStorage *s)
{
    int storage = (int)SELENE_VFS_STORAGE_INTERNAL;
    int found = SelenePlatformVFSGetGameRootStorage(&storage);
    if (found && s) *s = (SeleneVFSStorage)storage;
    return found;
}
const char *SeleneVFSGetGameRootDir(void) { return SelenePlatformVFSGetGameRootDir(); }
const char *SeleneVFSGetGameRootSAFAlias(void) { return SelenePlatformVFSGetGameRootSAFAlias(); }
void SeleneVFSSetDefaultSAFAlias(const char *a) { SelenePlatformVFSSetDefaultSAFAlias(a); }
const char *SeleneVFSGetDefaultSAFAlias(void) { return SelenePlatformVFSGetDefaultSAFAlias(); }
SeleneVFSStream *SeleneVFSOpenFile(const char *path, const char *mode)
{
    if (!path || !mode || !mode[0]) return NULL;
    void *native = SelenePlatformVFSOpenFile(path, mode);
    if (!native) return NULL;
    SeleneVFSStream *stream = (SeleneVFSStream *)calloc(1, sizeof(*stream));
    if (!stream) { SelenePlatformVFSFileClose(native); return NULL; }
    stream->native = native; stream->open = 1; return stream;
}
int64_t SeleneVFSFileRead(SeleneVFSStream *s, void *b, uint64_t n)
{ return s && s->open && (b || !n) ? SelenePlatformVFSFileRead(s->native,b,n) : -1; }
int64_t SeleneVFSFileWrite(SeleneVFSStream *s, const void *b, uint64_t n)
{ return s && s->open && (b || !n) ? SelenePlatformVFSFileWrite(s->native,b,n) : -1; }
int SeleneVFSFileSetBuffer(SeleneVFSStream *s,uint64_t n)
{ return s && s->open && SelenePlatformVFSFileSetBuffer(s->native,n); }
int SeleneVFSFileIsOpen(SeleneVFSStream *s) { return s && s->open; }
int64_t SeleneVFSFileTell(SeleneVFSStream *s)
{ return s && s->open ? SelenePlatformVFSFileTell(s->native) : -1; }
int64_t SeleneVFSFileLength(SeleneVFSStream *s)
{ return s && s->open ? SelenePlatformVFSFileLength(s->native) : -1; }
int SeleneVFSFileSeek(SeleneVFSStream *s, uint64_t p)
{ return s && s->open && SelenePlatformVFSFileSeek(s->native,p); }
int SeleneVFSFileEOF(SeleneVFSStream *s)
{ return !s || !s->open || SelenePlatformVFSFileEOF(s->native); }
int SeleneVFSFileFlush(SeleneVFSStream *s)
{ return s && s->open && SelenePlatformVFSFileFlush(s->native); }
int SeleneVFSFileClose(SeleneVFSStream *s)
{
    if (!s) return 1;
    int ok = 1;
    if (s->open) ok = SelenePlatformVFSFileClose(s->native);
    s->native = NULL; s->open = 0; free(s); return ok;
}

/* Complete Core VFS facade: platform adapters own native filesystem details. */

int SeleneVFSSetUserStoragePath(const char *p) { return SelenePlatformVFSSetUserStoragePath(p); }
const char *SeleneVFSGetUserStoragePath(void) { return SelenePlatformVFSGetUserStoragePath(); }
const char *SeleneVFSGetDefaultIOStorageName(void) { return SelenePlatformVFSGetDefaultIOStorageName(); }
unsigned char *SeleneVFSLoadFileData(const char *p, int *n) { return SelenePlatformVFSLoadFileData(p,n); }
int SeleneVFSSaveFileData(const char *p,const void *d,int n) { return SelenePlatformVFSSaveFileData(p,d,n); }
int SeleneVFSFileExists(const char *p) { return SelenePlatformVFSFileExists(p); }
int SeleneVFSIsDirectory(const char *p) { return SelenePlatformVFSIsDirectory(p); }
int SeleneVFSMakeDirectory(const char *p) { return SelenePlatformVFSMakeDirectory(p); }
int SeleneVFSDeleteFile(const char *p) { return SelenePlatformVFSDeleteFile(p); }
const char *SeleneVFSGetRealDir(const char *p) { return SelenePlatformVFSGetRealDir(p); }
int SeleneVFSRenameFile(const char *a,const char *b) { return SelenePlatformVFSRenameFile(a,b); }
int SeleneVFSCopyFile(const char *a,const char *b) { return SelenePlatformVFSCopyFile(a,b); }
int SeleneVFSMoveFile(const char *a,const char *b) { return SelenePlatformVFSMoveFile(a,b); }
int SeleneVFSGetFileLength(const char *p) { return SelenePlatformVFSGetFileLength(p); }
long SeleneVFSGetFileModTime(const char *p) { return SelenePlatformVFSGetFileModTime(p); }
int64_t SeleneVFSGetFileSize(const char *p) { return SelenePlatformVFSGetFileSize(p); }
int SeleneVFSFileTextFindIndex(const char *p,const char *s) { return SelenePlatformVFSFileTextFindIndex(p,s); }
int SeleneVFSFileTextReplace(const char *p,const char *s,const char *r) { return SelenePlatformVFSFileTextReplace(p,s,r); }
char **SeleneVFSListDirectoryEx(const char *p,const char *f,int recursive,int *n) { return SelenePlatformVFSListDirectoryEx(p,f,recursive,n); }
char **SeleneVFSListDirectory(const char *p,int *n) { return SeleneVFSListDirectoryEx(p,NULL,0,n); }
void SeleneVFSFreeDirectoryList(char **p,int n) { SelenePlatformVFSFreeDirectoryList(p,n); }
int SeleneVFSGetDirectoryFileCountEx(const char *p,const char *f,int recursive) { return SelenePlatformVFSGetDirectoryFileCountEx(p,f,recursive); }
int SeleneVFSGetDirectoryFileCount(const char *p) { return SeleneVFSGetDirectoryFileCountEx(p,NULL,0); }
char *SeleneVFSLoadFileText(const char *p) { return SelenePlatformVFSLoadFileText(p); }
int SeleneVFSSaveFileText(const char *p,const char *t) { return SelenePlatformVFSSaveFileText(p,t); }
static unsigned char *SeleneVFSRaylibLoadData(const char *p,int *n) { return SeleneVFSLoadFileData(p,n); }
static void SeleneVFSRaylibSaveData(const char *p,void *d,int n) { (void)SeleneVFSSaveFileData(p,d,n); }
static char *SeleneVFSRaylibLoadText(const char *p) { return SeleneVFSLoadFileText(p); }
static void SeleneVFSRaylibSaveText(const char *p,char *t) { (void)SeleneVFSSaveFileText(p,t); }
void SeleneVFSRegisterRaylibCallbacks(void)
{
    SetLoadFileDataCallback(SeleneVFSRaylibLoadData);
    SetSaveFileDataCallback(SeleneVFSRaylibSaveData);
    SetLoadFileTextCallback(SeleneVFSRaylibLoadText);
    SetSaveFileTextCallback(SeleneVFSRaylibSaveText);
}
int SeleneVFSOpenFolder(void) { return SelenePlatformVFSOpenFolder(); }
int SeleneVFSWaitOpenFolder(char *a,size_t n,int t) { return SelenePlatformVFSWaitOpenFolder(a,n,t); }
int SeleneVFSIsOpenFolderPending(void) { return SelenePlatformVFSIsOpenFolderPending(); }
int SeleneVFSWasOpenFolderCancelled(void) { return SelenePlatformVFSWasOpenFolderCancelled(); }
int SeleneVFSPollOpenFolder(char *a,size_t n) { return SelenePlatformVFSPollOpenFolder(a,n); }
void SeleneVFSPump(void) { SelenePlatformVFSPump(); }
const char *SeleneVFSGetLastOpenedFolder(void) { return SelenePlatformVFSGetLastOpenedFolder(); }
int SeleneVFSGetSafMountCount(void) { return SelenePlatformVFSGetSafMountCount(); }
const char *SeleneVFSGetSafMountAlias(int i) { return SelenePlatformVFSGetSafMountAlias(i); }
const char *SeleneVFSGetSafMountURI(const char *a) { return SelenePlatformVFSGetSafMountURI(a); }
int SeleneVFSIsSafAlias(const char *a) { return SelenePlatformVFSIsSafAlias(a); }
int SeleneVFSSafParsePath(const char *p,char *a,size_t n,const char **r) { return SelenePlatformVFSSafParsePath(p,a,n,r); }
int SeleneVFSUnmountSaf(const char *a) { return SelenePlatformVFSUnmountSaf(a); }
int SeleneVFSSafFileExists(const char *a,const char *p) { return SelenePlatformVFSSafFileExists(a,p); }
unsigned char *SeleneVFSSafLoadFileData(const char *a,const char *p,int *n) { return SelenePlatformVFSSafLoadFileData(a,p,n); }
int SeleneVFSSafSaveFileData(const char *a,const char *p,const void *d,int n) { return SelenePlatformVFSSafSaveFileData(a,p,d,n); }
char **SeleneVFSSafListDirectory(const char *a,const char *p,int *n) { return SelenePlatformVFSSafListDirectory(a,p,n); }
int SeleneVFSSafMakeDirectory(const char *a,const char *p) { return SelenePlatformVFSSafMakeDirectory(a,p); }
int SeleneVFSSafDeleteFile(const char *a,const char *p) { return SelenePlatformVFSSafDeleteFile(a,p); }
