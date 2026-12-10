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
