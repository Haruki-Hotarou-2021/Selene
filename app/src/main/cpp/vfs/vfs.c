#include "vfs.h"
#include "../platform/platform.h"
#include "raylib.h"
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <limits.h>
struct SeleneVFSStream { void *native; int open; };

static int s_core_game_root_valid = 0;
static SeleneVFSStorage s_core_game_root_storage = SELENE_VFS_STORAGE_INTERNAL;
static char s_core_game_root_dir[4096] = {0};
static char s_core_game_root_saf[128] = {0};
static SeleneVFSStorage s_core_default_io = SELENE_VFS_STORAGE_INTERNAL;
static int s_core_vfs_initialized = 0;

static const char *SeleneVFSStorageLabel(SeleneVFSStorage s)
{
    static const char *names[] = {"internal","external","user","assets"};
    return s >= SELENE_VFS_STORAGE_INTERNAL && s <= SELENE_VFS_STORAGE_ASSETS ? names[(int)s] : NULL;
}
static int SeleneVFSParseStoragePath(const char *p, SeleneVFSStorage *s, const char **rel)
{
    if (!p || !s || !rel) return 0;
    for (int i=0;i<4;i++) {
        const char *name=SeleneVFSStorageLabel((SeleneVFSStorage)i);
        size_t n=strlen(name);
        if (!strncmp(p,name,n) && (p[n]==':' || p[n]=='/')) {
            *s=(SeleneVFSStorage)i; *rel=p+n+1; return 1;
        }
    }
    return 0;
}
static int SeleneVFSPathIsSafe(const char *p)
{
    if (!p || p[0]=='/' || strchr(p, '\\') != NULL) return 0;
    const char *q=p;
    while (*q) {
        const char *b=q; while (*q && *q!='/') ++q;
        if ((q-b)==2 && b[0]=='.' && b[1]=='.') return 0;
        if (*q=='/' && q[1]=='/') return 0;
        if (*q=='/') ++q;
    }
    return 1;
}
static int SeleneVFSJoinPath(const char *a,const char *b,char *o,size_t n)
{
    int k=(!a||!*a)?snprintf(o,n,"%s",b?b:""):
        (!b||!*b)?snprintf(o,n,"%s",a):snprintf(o,n,"%s/%s",a,b);
    return k>=0 && (size_t)k<n;
}
int SeleneVFSInitialize(void)
{
    if (s_core_vfs_initialized) return 1;
    if (!SelenePlatformVFSInitialize()) return 0;

    s_core_game_root_valid = 0;
    s_core_game_root_storage = SELENE_VFS_STORAGE_INTERNAL;
    s_core_game_root_dir[0] = 0;
    s_core_game_root_saf[0] = 0;
    s_core_default_io = SELENE_VFS_STORAGE_INTERNAL;
    s_core_vfs_initialized = 1;
    return 1;
}
void SeleneVFSShutdown(void)
{
    if (!s_core_vfs_initialized) return;

    SelenePlatformVFSShutdown();
    s_core_game_root_valid = 0;
    s_core_game_root_dir[0] = 0;
    s_core_game_root_saf[0] = 0;
    s_core_game_root_storage = SELENE_VFS_STORAGE_INTERNAL;
    s_core_default_io = SELENE_VFS_STORAGE_INTERNAL;
    s_core_vfs_initialized = 0;
}
int SeleneVFSResolvePathEx(const char *p,char *o,size_t n,SeleneVFSStorage *storage)
{
    if(!p||!o||!n)return 0;
    SeleneVFSStorage explicit_storage; const char *relative=NULL;
    if(SeleneVFSParseStoragePath(p,&explicit_storage,&relative)) {
        if(!SeleneVFSPathIsSafe(relative))return 0;
        int found=SelenePlatformVFSResolveStoragePath((int)explicit_storage,relative,o,n);
        if(found&&storage)*storage=explicit_storage;
        return found;
    }
    if(!SeleneVFSPathIsSafe(p))return 0;
    if(s_core_game_root_valid&&s_core_game_root_saf[0]) {
        char rooted[4096],qualified[4352]; int k;
        if(SeleneVFSJoinPath(s_core_game_root_dir,p,rooted,sizeof(rooted))) {
            k=snprintf(qualified,sizeof(qualified),"%s:/%s",s_core_game_root_saf,rooted);
            int found_storage=SELENE_VFS_STORAGE_USER;
            if(k>=0&&(size_t)k<sizeof(qualified)&&SelenePlatformVFSResolvePathEx(qualified,o,n,&found_storage)) {
                if(storage)*storage=(SeleneVFSStorage)found_storage;
                return 1;
            }
        }
    }
    if(s_core_game_root_valid&&s_core_game_root_dir[0]) {
        char rooted[4096];
        if(SeleneVFSJoinPath(s_core_game_root_dir,p,rooted,sizeof(rooted))&&
           SelenePlatformVFSResolveStoragePath((int)s_core_game_root_storage,rooted,o,n)) {
            if(storage)*storage=s_core_game_root_storage;
            return 1;
        }
    }
    static const SeleneVFSStorage order[]={SELENE_VFS_STORAGE_INTERNAL,SELENE_VFS_STORAGE_EXTERNAL,SELENE_VFS_STORAGE_USER,SELENE_VFS_STORAGE_ASSETS};
    for(size_t i=0;i<sizeof(order)/sizeof(order[0]);i++) {
        SeleneVFSStorage current=order[i];
        if(s_core_game_root_valid&&s_core_game_root_saf[0]&&current==SELENE_VFS_STORAGE_USER)continue;
        if(SelenePlatformVFSResolveStoragePath((int)current,p,o,n)) {
            if(storage)*storage=current;
            return 1;
        }
    }
    int found_storage=SELENE_VFS_STORAGE_INTERNAL;
    int found=SelenePlatformVFSResolvePathEx(p,o,n,&found_storage);
    if(found&&storage)*storage=(SeleneVFSStorage)found_storage;
    return found;
}
int SeleneVFSResolvePath(const char *p,char *o,size_t n){return SeleneVFSResolvePathEx(p,o,n,NULL);}
const char *SeleneVFSGetStorageName(SeleneVFSStorage s){return SeleneVFSStorageLabel(s);}
void SeleneVFSSetDefaultIOStorage(SeleneVFSStorage s)
{
    if(s<SELENE_VFS_STORAGE_INTERNAL||s>SELENE_VFS_STORAGE_ASSETS)return;
    SelenePlatformVFSSetDefaultIOStorage((int)s);
    s_core_default_io=(SeleneVFSStorage)SelenePlatformVFSGetDefaultIOStorage();
}
SeleneVFSStorage SeleneVFSGetDefaultIOStorage(void){return s_core_default_io;}
void SeleneVFSSetGameRoot(SeleneVFSStorage s,const char *d)
{
    if(s<SELENE_VFS_STORAGE_INTERNAL||s>SELENE_VFS_STORAGE_ASSETS)s=SELENE_VFS_STORAGE_INTERNAL;
    if(d && (!SeleneVFSPathIsSafe(d) || strlen(d) >= sizeof(s_core_game_root_dir))) return;
    s_core_game_root_valid=1;s_core_game_root_storage=s;s_core_game_root_saf[0]=0;
    snprintf(s_core_game_root_dir,sizeof(s_core_game_root_dir),"%s",d?d:"");
    SelenePlatformVFSSetGameRoot((int)s,d);
}
void SeleneVFSSetGameRootSAF(const char *a,const char *d)
{
    if(!a||!*a){SeleneVFSClearGameRoot();return;}
    if(strlen(a) >= sizeof(s_core_game_root_saf) ||
       (d && (!SeleneVFSPathIsSafe(d) || strlen(d) >= sizeof(s_core_game_root_dir))) ||
       !SelenePlatformVFSIsSafAlias(a)) return;
    s_core_game_root_valid=1;s_core_game_root_storage=SELENE_VFS_STORAGE_USER;
    snprintf(s_core_game_root_saf,sizeof(s_core_game_root_saf),"%s",a);
    snprintf(s_core_game_root_dir,sizeof(s_core_game_root_dir),"%s",d?d:"");
    SelenePlatformVFSSetGameRootSAF(a,d);
}
void SeleneVFSClearGameRoot(void)
{
    s_core_game_root_valid=0;s_core_game_root_storage=SELENE_VFS_STORAGE_INTERNAL;
    s_core_game_root_dir[0]=0;s_core_game_root_saf[0]=0;SelenePlatformVFSClearGameRoot();
}
int SeleneVFSHasGameRoot(void){return s_core_game_root_valid;}
int SeleneVFSGetGameRootStorage(SeleneVFSStorage *s){if(!s_core_game_root_valid)return 0;if(s)*s=s_core_game_root_storage;return 1;}
const char *SeleneVFSGetGameRootDir(void){return s_core_game_root_dir;}
const char *SeleneVFSGetGameRootSAFAlias(void){return s_core_game_root_saf;}
void SeleneVFSSetDefaultSAFAlias(const char *alias)
{
    SelenePlatformVFSSetDefaultSAFAlias(alias);
}
const char *SeleneVFSGetDefaultSAFAlias(void)
{
    return SelenePlatformVFSGetDefaultSAFAlias();
}
SeleneVFSStream *SeleneVFSOpenFile(const char *path, const char *mode)
{
    if (!path || !mode || !mode[0]) return NULL;
    char resolved[4096];
    const char *open_path=path;
    if(mode[0]=='r' && SeleneVFSResolvePath(path,resolved,sizeof(resolved))) open_path=resolved;
    void *native = SelenePlatformVFSOpenFile(open_path, mode);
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
int SeleneVFSFileExists(const char *p) { return p != NULL && SelenePlatformVFSFileExists(p); }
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
static bool SeleneVFSRaylibSaveData(const char *p,const void *d,int n) { return SeleneVFSSaveFileData(p,d,n)!=0; }
static char *SeleneVFSRaylibLoadText(const char *p) { return SeleneVFSLoadFileText(p); }
static bool SeleneVFSRaylibSaveText(const char *p,const char *t) { return SeleneVFSSaveFileText(p,t)!=0; }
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
