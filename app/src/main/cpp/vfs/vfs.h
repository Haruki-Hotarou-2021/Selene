#ifndef SELENE_VFS_H
#define SELENE_VFS_H
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
/* Core-owned stream abstraction; platform-native handles remain opaque. */
typedef struct SeleneVFSStream SeleneVFSStream;
SeleneVFSStream *SeleneVFSOpenFile(const char *path, const char *mode);
int64_t SeleneVFSFileRead(SeleneVFSStream *stream, void *buffer, uint64_t bytes);
int64_t SeleneVFSFileWrite(SeleneVFSStream *stream, const void *buffer, uint64_t bytes);
int64_t SeleneVFSFileTell(SeleneVFSStream *stream);
int64_t SeleneVFSFileLength(SeleneVFSStream *stream);
int SeleneVFSFileSeek(SeleneVFSStream *stream, uint64_t position);
int SeleneVFSFileEOF(SeleneVFSStream *stream);
int SeleneVFSFileFlush(SeleneVFSStream *stream);
int SeleneVFSFileClose(SeleneVFSStream *stream);
#ifdef __cplusplus
}
#endif
#endif
