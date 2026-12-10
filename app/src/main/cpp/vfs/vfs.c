#include "vfs.h"
#include "../platform/platform.h"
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
