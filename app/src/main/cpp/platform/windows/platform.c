#include "../platform.h"
#include "physfs.h"
#include <stdint.h>

#include <stdio.h>
#include <stdarg.h>

static void SelenePlatformSetLuaIdentity(lua_State *L)
{
    if (L == NULL) return;

    lua_pushboolean(L, 0);
    lua_setglobal(L, "__selene_android");

    lua_pushliteral(L, "windows");
    lua_setglobal(L, "__selene_platform");
}

void SelenePlatformLogInfo(const char *format, ...)
{
    va_list args;
    va_start(args, format);
    fprintf(stderr, "[Selene] ");
    vfprintf(stderr, format, args);
    fputc('\n', stderr);
    va_end(args);
}

void SelenePlatformLogError(const char *message)
{
    if (message == NULL) message = "unknown error";
    fprintf(stderr, "[Selene] ERROR: %s\n", message);
    fflush(stderr);
}

void SelenePlatformInitialize(lua_State *L)
{
    SelenePlatformSetLuaIdentity(L);
}

/* Native PhysicsFS stream backend for non-Android targets. */
void *SelenePlatformVFSOpenFile(const char *p,const char *m)
{ if(!p||!m||!m[0]) return NULL; if(m[0]=='r') return PHYSFS_openRead(p); if(m[0]=='w') return PHYSFS_openWrite(p); if(m[0]=='a') return PHYSFS_openAppend(p); return NULL; }
int64_t SelenePlatformVFSFileRead(void *f,void *b,uint64_t n)
{ return f&&(b||!n)?PHYSFS_readBytes((PHYSFS_File*)f,b,n):-1; }
int64_t SelenePlatformVFSFileWrite(void *f,const void *b,uint64_t n)
{ return f&&(b||!n)?PHYSFS_writeBytes((PHYSFS_File*)f,b,n):-1; }
int64_t SelenePlatformVFSFileTell(void *f)
{ return f?(int64_t)PHYSFS_tell((PHYSFS_File*)f):-1; }
int64_t SelenePlatformVFSFileLength(void *f)
{ return f?(int64_t)PHYSFS_fileLength((PHYSFS_File*)f):-1; }
int SelenePlatformVFSFileSeek(void *f,uint64_t p)
{ return f&&PHYSFS_seek((PHYSFS_File*)f,p)!=0; }
int SelenePlatformVFSFileEOF(void *f)
{ return !f||PHYSFS_eof((PHYSFS_File*)f)!=0; }
int SelenePlatformVFSFileFlush(void *f)
{ return f&&PHYSFS_flush((PHYSFS_File*)f)!=0; }
int SelenePlatformVFSFileClose(void *f)
{ return !f||PHYSFS_close((PHYSFS_File*)f)!=0; }


/* Platform-neutral VFS control contract. Desktop/Web mount policy is
 * intentionally kept in this adapter and will replace the bootstrap
 * compatibility behavior as those targets are brought online. */
static int s_vfs_default_io_storage = 0;
static int s_vfs_game_root_valid = 0;
static int s_vfs_game_root_storage = 0;
static char s_vfs_game_root_dir[1024] = {0};
int SelenePlatformVFSInitialize(void) { return PHYSFS_init(NULL) ? 1 : 0; }
void SelenePlatformVFSShutdown(void) { PHYSFS_deinit(); s_vfs_game_root_valid = 0; }
int SelenePlatformVFSResolvePathEx(const char *p, char *o, size_t n, int *storage)
{
    if (!p || !o || n == 0) return 0;
    const char *names[] = {"internal", "external", "user", "assets"};
    for (int i = 0; i < 4; ++i) {
        char candidate[2048];
        int k = snprintf(candidate, sizeof(candidate), "%s/%s", names[i], p);
        if (k < 0 || (size_t)k >= sizeof(candidate) || !PHYSFS_exists(candidate)) continue;
        k = snprintf(o, n, "%s", candidate);
        if (k < 0 || (size_t)k >= n) return 0;
        if (storage) *storage = i;
        return 1;
    }
    return 0;
}
const char *SelenePlatformVFSGetStorageName(int s)
{
    static const char *names[] = {"internal", "external", "user", "assets"};
    return s >= 0 && s < 4 ? names[s] : "unknown";
}
void SelenePlatformVFSSetDefaultIOStorage(int s) { if (s >= 0 && s < 3) s_vfs_default_io_storage = s; }
int SelenePlatformVFSGetDefaultIOStorage(void) { return s_vfs_default_io_storage; }
void SelenePlatformVFSSetGameRoot(int s, const char *d)
{
    if (s < 0 || s > 3) return;
    s_vfs_game_root_storage = s; s_vfs_game_root_valid = 1;
    snprintf(s_vfs_game_root_dir, sizeof(s_vfs_game_root_dir), "%s", d ? d : "");
}
void SelenePlatformVFSSetGameRootSAF(const char *a, const char *d) { (void)a; (void)d; }
void SelenePlatformVFSClearGameRoot(void) { s_vfs_game_root_valid = 0; s_vfs_game_root_dir[0] = '\0'; }
int SelenePlatformVFSHasGameRoot(void) { return s_vfs_game_root_valid; }
int SelenePlatformVFSGetGameRootStorage(int *s)
{ if (!s_vfs_game_root_valid) return 0; if (s) *s = s_vfs_game_root_storage; return 1; }
const char *SelenePlatformVFSGetGameRootDir(void) { return s_vfs_game_root_dir; }
const char *SelenePlatformVFSGetGameRootSAFAlias(void) { return ""; }
void SelenePlatformVFSSetDefaultSAFAlias(const char *a) { (void)a; }
const char *SelenePlatformVFSGetDefaultSAFAlias(void) { return NULL; }
