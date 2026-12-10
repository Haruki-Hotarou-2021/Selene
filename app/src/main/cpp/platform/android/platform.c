#include "../platform.h"

#include "raymob.h"
#include "physfs.h"
#include "raylib.h"

#include <android/log.h>
#include <stdio.h>
#include <stdarg.h>

/* -------------------------------------------------------------------------
 * Platform logging
 * ------------------------------------------------------------------------- */

void SelenePlatformLogInfo(const char *format, ...)
{
    va_list args;
    va_start(args, format);
    __android_log_vprint(ANDROID_LOG_INFO, "selene", format, args);
    va_end(args);
}

void SelenePlatformLogError(const char *message)
{
    if (message == NULL)
    {
        message = "unknown error";
    }

    __android_log_print(ANDROID_LOG_ERROR, "Selene", "%s", message);
    fprintf(stderr, "[Selene] ERROR: %s\n", message);
    fflush(stderr);
}

/* -------------------------------------------------------------------------
 * Android lifecycle bridge
 * ------------------------------------------------------------------------- */

static lua_State *s_lifecycle_L = NULL;

static void SeleneEmitLifecycleEvent(const char *name)
{
    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "emit_event");
    if (!lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pop(s_lifecycle_L, 1);
        return;
    }

    lua_pushstring(s_lifecycle_L, name);
    if (lua_pcall(s_lifecycle_L, 1, 0, 0) != LUA_OK)
    {
        TraceLog(
            LOG_WARNING,
            "event '%s': %s",
            name,
            lua_tostring(s_lifecycle_L, -1)
        );
        lua_pop(s_lifecycle_L, 1);
    }
}

static void SeleneLifePause(void)
{
    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "pause");
    if (lua_isfunction(s_lifecycle_L, -1))
    {
        if (lua_pcall(s_lifecycle_L, 0, 0, 0) != LUA_OK)
        {
            TraceLog(LOG_WARNING, "pause(): %s", lua_tostring(s_lifecycle_L, -1));
            lua_pop(s_lifecycle_L, 1);
        }
    }
    else
    {
        lua_pop(s_lifecycle_L, 1);
    }

    SeleneEmitLifecycleEvent("pause");
}

static void SeleneLifeResume(void)
{
    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "resume");
    if (lua_isfunction(s_lifecycle_L, -1))
    {
        if (lua_pcall(s_lifecycle_L, 0, 0, 0) != LUA_OK)
        {
            TraceLog(LOG_WARNING, "resume(): %s", lua_tostring(s_lifecycle_L, -1));
            lua_pop(s_lifecycle_L, 1);
        }
    }
    else
    {
        lua_pop(s_lifecycle_L, 1);
    }

    SeleneEmitLifecycleEvent("resume");
}

static void SeleneLifeFocus(int focused)
{
    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "emit_event");
    if (!lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pop(s_lifecycle_L, 1);
        return;
    }

    lua_pushliteral(s_lifecycle_L, "focus");
    lua_pushboolean(s_lifecycle_L, focused != 0);

    if (lua_pcall(s_lifecycle_L, 2, 0, 0) != LUA_OK)
    {
        TraceLog(LOG_WARNING, "event 'focus': %s", lua_tostring(s_lifecycle_L, -1));
        lua_pop(s_lifecycle_L, 1);
    }

    if (!focused)
    {
        SeleneEmitLifecycleEvent("blur");
    }
}

static int s_last_lifecycle_orientation = -1;

static void SeleneLifeResize(int width, int height)
{
    if (!s_lifecycle_L) return;

    lua_getglobal(s_lifecycle_L, "resize");
    if (lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pushinteger(s_lifecycle_L, width);
        lua_pushinteger(s_lifecycle_L, height);

        if (lua_pcall(s_lifecycle_L, 2, 0, 0) != LUA_OK)
        {
            TraceLog(LOG_WARNING, "resize(): %s", lua_tostring(s_lifecycle_L, -1));
            lua_pop(s_lifecycle_L, 1);
        }
    }
    else
    {
        lua_pop(s_lifecycle_L, 1);
    }

    lua_getglobal(s_lifecycle_L, "emit_event");
    if (lua_isfunction(s_lifecycle_L, -1))
    {
        lua_pushliteral(s_lifecycle_L, "resize");
        lua_pushinteger(s_lifecycle_L, width);
        lua_pushinteger(s_lifecycle_L, height);

        if (lua_pcall(s_lifecycle_L, 3, 0, 0) != LUA_OK)
        {
            TraceLog(LOG_WARNING, "event 'resize': %s", lua_tostring(s_lifecycle_L, -1));
            lua_pop(s_lifecycle_L, 1);
        }
    }
    else
    {
        lua_pop(s_lifecycle_L, 1);
    }

    if (width > 0 && height > 0)
    {
        int orientation = width >= height;

        if (
            s_last_lifecycle_orientation >= 0 &&
            orientation != s_last_lifecycle_orientation
        )
        {
            lua_getglobal(s_lifecycle_L, "emit_event");
            if (lua_isfunction(s_lifecycle_L, -1))
            {
                lua_pushliteral(s_lifecycle_L, "orientation");
                lua_pushstring(
                    s_lifecycle_L,
                    orientation ? "landscape" : "portrait"
                );
                lua_pushinteger(s_lifecycle_L, width);
                lua_pushinteger(s_lifecycle_L, height);

                if (lua_pcall(s_lifecycle_L, 4, 0, 0) != LUA_OK)
                {
                    TraceLog(
                        LOG_WARNING,
                        "event 'orientation': %s",
                        lua_tostring(s_lifecycle_L, -1)
                    );
                    lua_pop(s_lifecycle_L, 1);
                }
            }
            else
            {
                lua_pop(s_lifecycle_L, 1);
            }
        }

        s_last_lifecycle_orientation = orientation;
    }
}

void SelenePlatformInitialize(lua_State *L)
{
    s_lifecycle_L = L;

    if (L != NULL)
    {
        lua_pushboolean(L, 1);
        lua_setglobal(L, "__selene_android");

        lua_pushliteral(L, "android");
        lua_setglobal(L, "__selene_platform");
    }

    RaymobLifecycleSetHandlers(
        SeleneLifePause,
        SeleneLifeResume,
        SeleneLifeResize,
        SeleneLifeFocus
    );

    RaymobInstallLifecycleHooks();
}


int RaymobVFSFileTextFindIndex(const char *fileName, const char *search);
int RaymobVFSFileTextReplace(const char *fileName, const char *search, const char *replacement);

/* Android VFS backend. RayMob remains the compatibility implementation
 * until the Android-native backend is independently rewritten. */
void *SelenePlatformVFSOpenFile(const char *p,const char *m) { return RaymobVFSOpenFile(p,m); }
int64_t SelenePlatformVFSFileRead(void *f,void *b,uint64_t n) { return RaymobVFSFileRead((PHYSFS_File*)f,b,n); }
int64_t SelenePlatformVFSFileWrite(void *f,const void *b,uint64_t n) { return RaymobVFSFileWrite((PHYSFS_File*)f,b,n); }
int64_t SelenePlatformVFSFileTell(void *f) { return RaymobVFSFileTell((PHYSFS_File*)f); }
int SelenePlatformVFSFileSetBuffer(void *f,uint64_t n) { return RaymobVFSFileSetBuffer((PHYSFS_File*)f,n)?1:0; }
int64_t SelenePlatformVFSFileLength(void *f) { return RaymobVFSFileLength((PHYSFS_File*)f); }
int SelenePlatformVFSFileSeek(void *f,uint64_t p) { return RaymobVFSFileSeek((PHYSFS_File*)f,p); }
int SelenePlatformVFSFileEOF(void *f) { return RaymobVFSFileEOF((PHYSFS_File*)f); }
int SelenePlatformVFSFileFlush(void *f) { return RaymobVFSFileFlush((PHYSFS_File*)f); }
int SelenePlatformVFSFileClose(void *f) { return RaymobVFSFileClose((PHYSFS_File*)f); }
int SelenePlatformVFSInitialize(void) { return RaymobInitVFS() ? 1 : 0; }
void SelenePlatformVFSShutdown(void) { RaymobShutdownVFS(); }
int SelenePlatformVFSResolvePathEx(const char *p,char *o,size_t n,int *s) { RaymobVFSStorage x=RAYMOB_VFS_STORAGE_INTERNAL; int ok=RaymobResolveVFSPathEx(p,o,n,&x)?1:0; if(ok&&s)*s=(int)x; return ok; }
int SelenePlatformVFSResolveStoragePath(int s,const char *r,char *o,size_t n) { char p[4096]; const char *name=RaymobGetVFSStorageName((RaymobVFSStorage)s); if(!name||!r)return 0; int k=snprintf(p,sizeof(p),"%s:%s",name,r); if(k<0||(size_t)k>=sizeof(p))return 0; RaymobVFSStorage x; return RaymobResolveVFSPathEx(p,o,n,&x)?1:0; }
const char *SelenePlatformVFSGetStorageName(int s) { return RaymobGetVFSStorageName((RaymobVFSStorage)s); }
void SelenePlatformVFSSetDefaultIOStorage(int s) { RaymobSetDefaultIOStorage((RaymobVFSStorage)s); }
int SelenePlatformVFSGetDefaultIOStorage(void) { return (int)RaymobGetDefaultIOStorage(); }
void SelenePlatformVFSSetGameRoot(int s,const char *d) { RaymobSetGameRoot((RaymobVFSStorage)s,d); }
void SelenePlatformVFSSetGameRootSAF(const char *a,const char *d) { RaymobSetGameRootSaf(a,d); }
void SelenePlatformVFSClearGameRoot(void) { RaymobClearGameRoot(); }
int SelenePlatformVFSHasGameRoot(void) { return RaymobHasGameRoot()?1:0; }
int SelenePlatformVFSGetGameRootStorage(int *s) { RaymobVFSStorage x=RAYMOB_VFS_STORAGE_INTERNAL; int ok=RaymobGetGameRootStorage(&x)?1:0; if(ok&&s)*s=(int)x; return ok; }
const char *SelenePlatformVFSGetGameRootDir(void) { return RaymobGetGameRootDir(); }
const char *SelenePlatformVFSGetGameRootSAFAlias(void) { return RaymobGetGameRootSafAlias(); }
void SelenePlatformVFSSetDefaultSAFAlias(const char *a) { RaymobSetDefaultSafAlias(a); }
const char *SelenePlatformVFSGetDefaultSAFAlias(void) { return RaymobGetDefaultSafAlias(); }
int SelenePlatformVFSSetUserStoragePath(const char *p) { return RaymobSetUserStoragePath(p)?1:0; }
const char *SelenePlatformVFSGetUserStoragePath(void) { return RaymobGetUserStoragePath(); }
const char *SelenePlatformVFSGetDefaultIOStorageName(void) { return RaymobGetDefaultIOStorageName(); }
unsigned char *SelenePlatformVFSLoadFileData(const char *p,int *n) { return RaymobVFSLoadFileData(p,n); }
int SelenePlatformVFSSaveFileData(const char *p,const void *d,int n) { return RaymobVFSSaveFileData(p,d,n)?1:0; }
int SelenePlatformVFSFileExists(const char *p) { return RaymobVFSFileExists(p)?1:0; }
int SelenePlatformVFSIsDirectory(const char *p) { return RaymobVFSIsDirectory(p)?1:0; }
int SelenePlatformVFSMakeDirectory(const char *p) { return RaymobVFSMakeDirectory(p)?1:0; }
int SelenePlatformVFSDeleteFile(const char *p) { return RaymobVFSDeleteFile(p)?1:0; }
const char *SelenePlatformVFSGetRealDir(const char *p) { return RaymobVFSGetRealDir(p); }
int SelenePlatformVFSRenameFile(const char *a,const char *b) { return RaymobVFSRenameFile(a,b)?1:0; }
int SelenePlatformVFSCopyFile(const char *a,const char *b) { return RaymobVFSCopyFile(a,b)?1:0; }
int SelenePlatformVFSMoveFile(const char *a,const char *b) { return RaymobVFSMoveFile(a,b)?1:0; }
int SelenePlatformVFSGetFileLength(const char *p) { return RaymobVFSGetFileLength(p); }
long SelenePlatformVFSGetFileModTime(const char *p) { return RaymobVFSGetFileModTime(p); }
int64_t SelenePlatformVFSGetFileSize(const char *p) { return (int64_t)RaymobVFSGetFileSize(p); }
int SelenePlatformVFSFileTextFindIndex(const char *p,const char *s) { return RaymobVFSFileTextFindIndex(p,s); }
int SelenePlatformVFSFileTextReplace(const char *p,const char *s,const char *r) { return RaymobVFSFileTextReplace(p,s,r); }
char **SelenePlatformVFSListDirectoryEx(const char *p,const char *f,int recursive,int *n) { return RaymobVFSListDirectoryEx(p,f,recursive?true:false,n); }
void SelenePlatformVFSFreeDirectoryList(char **p,int n) { RaymobVFSFreeDirectoryList(p,n); }
int SelenePlatformVFSGetDirectoryFileCountEx(const char *p,const char *f,int recursive) { return RaymobVFSGetDirectoryFileCountEx(p,f,recursive?true:false); }
char *SelenePlatformVFSLoadFileText(const char *p) { return RaymobVFSLoadFileText(p); }
int SelenePlatformVFSSaveFileText(const char *p,const char *t) { return RaymobVFSSaveFileText(p,t)?1:0; }
int SelenePlatformVFSOpenFolder(void) { return RaymobOpenFolder()?1:0; }
int SelenePlatformVFSWaitOpenFolder(char *a,size_t n,int t) { return RaymobWaitOpenFolder(a,n,t)?1:0; }
int SelenePlatformVFSIsOpenFolderPending(void) { return RaymobIsOpenFolderPending()?1:0; }
int SelenePlatformVFSWasOpenFolderCancelled(void) { return RaymobWasOpenFolderCancelled()?1:0; }
int SelenePlatformVFSPollOpenFolder(char *a,size_t n) { return RaymobPollOpenFolder(a,n)?1:0; }
void SelenePlatformVFSPump(void) { RaymobSafPump(); }
const char *SelenePlatformVFSGetLastOpenedFolder(void) { return RaymobGetLastOpenedFolder(); }
int SelenePlatformVFSGetSafMountCount(void) { return RaymobGetSafMountCount(); }
const char *SelenePlatformVFSGetSafMountAlias(int i) { return RaymobGetSafMountAlias(i); }
const char *SelenePlatformVFSGetSafMountURI(const char *a) { return RaymobGetSafMountUri(a); }
int SelenePlatformVFSIsSafAlias(const char *a) { return RaymobIsSafAlias(a)?1:0; }
int SelenePlatformVFSSafParsePath(const char *p,char *a,size_t n,const char **r) { return RaymobSafParsePath(p,a,n,r)?1:0; }
int SelenePlatformVFSUnmountSaf(const char *a) { return RaymobUnmountSaf(a)?1:0; }
int SelenePlatformVFSSafFileExists(const char *a,const char *p) { return RaymobSafFileExists(a,p)?1:0; }
unsigned char *SelenePlatformVFSSafLoadFileData(const char *a,const char *p,int *n) { return RaymobSafLoadFileData(a,p,n); }
int SelenePlatformVFSSafSaveFileData(const char *a,const char *p,const void *d,int n) { return RaymobSafSaveFileData(a,p,d,n)?1:0; }
char **SelenePlatformVFSSafListDirectory(const char *a,const char *p,int *n) { return RaymobSafListDirectory(a,p,n); }
int SelenePlatformVFSSafMakeDirectory(const char *a,const char *p) { return RaymobSafMakeDirectory(a,p)?1:0; }
int SelenePlatformVFSSafDeleteFile(const char *a,const char *p) { return RaymobSafDeleteFile(a,p)?1:0; }
