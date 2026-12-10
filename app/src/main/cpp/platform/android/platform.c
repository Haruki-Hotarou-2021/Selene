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

/* Core VFS native stream backend: Android retains RayMob's SAF-aware IO. */
void *SelenePlatformVFSOpenFile(const char *path, const char *mode) { return RaymobVFSOpenFile(path, mode); }
int64_t SelenePlatformVFSFileRead(void *f, void *b, uint64_t n) { return RaymobVFSFileRead((PHYSFS_File *)f,b,n); }
int64_t SelenePlatformVFSFileWrite(void *f, const void *b, uint64_t n) { return RaymobVFSFileWrite((PHYSFS_File *)f,b,n); }
int64_t SelenePlatformVFSFileTell(void *f) { return RaymobVFSFileTell((PHYSFS_File *)f); }
int64_t SelenePlatformVFSFileLength(void *f) { return RaymobVFSFileLength((PHYSFS_File *)f); }
int SelenePlatformVFSFileSeek(void *f, uint64_t p) { return RaymobVFSFileSeek((PHYSFS_File *)f,p); }
int SelenePlatformVFSFileEOF(void *f) { return RaymobVFSFileEOF((PHYSFS_File *)f); }
int SelenePlatformVFSFileFlush(void *f) { return RaymobVFSFileFlush((PHYSFS_File *)f); }
int SelenePlatformVFSFileClose(void *f) { return RaymobVFSFileClose((PHYSFS_File *)f); }


/* Core VFS control adapter. RayMob remains an untouched temporary backend. */
int SelenePlatformVFSInitialize(void) { return RaymobInitVFS() ? 1 : 0; }
void SelenePlatformVFSShutdown(void) { RaymobShutdownVFS(); }
int SelenePlatformVFSResolvePathEx(const char *p, char *o, size_t n, int *s)
{
    RaymobVFSStorage storage = RAYMOB_VFS_STORAGE_INTERNAL;
    int found = RaymobResolveVFSPathEx(p, o, n, &storage) ? 1 : 0;
    if (found && s) *s = (int)storage;
    return found;
}
const char *SelenePlatformVFSGetStorageName(int s) { return RaymobGetVFSStorageName((RaymobVFSStorage)s); }
void SelenePlatformVFSSetDefaultIOStorage(int s) { RaymobSetDefaultIOStorage((RaymobVFSStorage)s); }
int SelenePlatformVFSGetDefaultIOStorage(void) { return (int)RaymobGetDefaultIOStorage(); }
void SelenePlatformVFSSetGameRoot(int s, const char *d) { RaymobSetGameRoot((RaymobVFSStorage)s, d); }
void SelenePlatformVFSSetGameRootSAF(const char *a, const char *d) { RaymobSetGameRootSaf(a, d); }
void SelenePlatformVFSClearGameRoot(void) { RaymobClearGameRoot(); }
int SelenePlatformVFSHasGameRoot(void) { return RaymobHasGameRoot() ? 1 : 0; }
int SelenePlatformVFSGetGameRootStorage(int *s)
{
    RaymobVFSStorage storage = RAYMOB_VFS_STORAGE_INTERNAL;
    int found = RaymobGetGameRootStorage(&storage) ? 1 : 0;
    if (found && s) *s = (int)storage;
    return found;
}
const char *SelenePlatformVFSGetGameRootDir(void) { return RaymobGetGameRootDir(); }
const char *SelenePlatformVFSGetGameRootSAFAlias(void) { return RaymobGetGameRootSafAlias(); }
void SelenePlatformVFSSetDefaultSAFAlias(const char *a) { RaymobSetDefaultSafAlias(a); }
const char *SelenePlatformVFSGetDefaultSAFAlias(void) { return RaymobGetDefaultSafAlias(); }
