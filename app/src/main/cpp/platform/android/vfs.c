#include "../platform.h"
#include "../../vfs/vfs.h"

#include "vfs_physicsfs.h"
#include "physfs.h"
#include "saf.h"

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <unistd.h>

static char s_saf_game_root_alias[256];
static char s_saf_game_root_dir[4096];
static char s_default_saf_alias[256];
static char s_last_opened_saf_alias[256];

static int saf_path(const char *p,char *alias,size_t cap,const char **relative);
static int saf_resolve_document_path(const char *path,char *alias,size_t alias_cap,char *relative,size_t relative_cap);
static int saf_resolve_document_target(const char *path,char *alias,size_t alias_cap,char *relative,size_t relative_cap);


/*
 * Android VFS adapter.
 *
 * This adapter connects the shared Core VFS to Selene-owned
 * Android storage and SAF implementations.
 */
int SeleneAndroidVFSFileTextFindIndex(const char *fileName, const char *search);
int SeleneAndroidVFSFileTextReplace(const char *fileName, const char *search, const char *replacement);

/* SAF streams are buffered because the Storage Access Framework exposes
 * document streams rather than seekable file descriptors. Local storage keeps
 * the existing PhysicsFS-backed compatibility path for now. */
typedef struct SeleneAndroidVFSFile {
    int saf;
    PHYSFS_File *native;
    char alias[256], path[4096], mode[8];
    unsigned char *data;
    size_t length, position;
    int dirty, readable, writable, append;
} SeleneAndroidVFSFile;

static int saf_path(const char *p,char *alias,size_t cap,const char **relative)
{ return SelenePlatformVFSSafParsePath(p,alias,cap,relative); }

/* SAF documents do not expose filesystem paths. Copy across backends via data APIs. */
static int saf_copy_between(const char *source, const char *destination)
{
    int size = 0;
    unsigned char *data = SelenePlatformVFSLoadFileData(source, &size);
    if (!data || size < 0) { free(data); return 0; }
    int ok = SelenePlatformVFSSaveFileData(destination, data, size);
    free(data);
    return ok;
}
static int saf_delete_path(const char *path)
{
    char alias[256], relative[4096];
    return saf_resolve_document_path(path,alias,sizeof(alias),relative,sizeof(relative))
        ? SeleneSafDeleteFile(alias,relative)
        : (SeleneAndroidVFSDeleteFile(path) ? 1 : 0);
}
static int saf_flush(SeleneAndroidVFSFile *f)
{
    if(!f||!f->saf||!f->dirty)return 1;
    if(f->length>INT32_MAX)return 0;
    if(!SeleneSafSaveFileData(f->alias,f->path,f->data,(int)f->length))return 0;
    f->dirty=0;return 1;
}

void *SelenePlatformVFSOpenFile(const char *p,const char *m)
{
    if(!p||!m||!m[0])return NULL;
    char alias[256], resolved[4096];
    if(!saf_resolve_document_target(p,alias,sizeof(alias),resolved,sizeof(resolved))){ PHYSFS_File *native=SeleneAndroidVFSOpenFile(p,m); if(!native)return NULL; SeleneAndroidVFSFile *wrapped=calloc(1,sizeof(*wrapped)); if(!wrapped){SeleneAndroidVFSFileClose(native);return NULL;} wrapped->native=native; return wrapped; }
    const char *rel=resolved;
    if(!*rel)return NULL;
    char base=m[0];
    if(base!='r'&&base!='w'&&base!='a')return NULL;
    int plus=strchr(m,'+')!=NULL;
    for(const char *q=m+1;*q;q++)if(*q!='+'&&*q!='b'&&*q!='t')return NULL;
    SeleneAndroidVFSFile *f=calloc(1,sizeof(*f));if(!f)return NULL;
    f->saf=1;snprintf(f->alias,sizeof(f->alias),"%s",alias);
    snprintf(f->path,sizeof(f->path),"%s",rel);snprintf(f->mode,sizeof(f->mode),"%s",m);
    f->readable=(base=='r'||plus);f->writable=(base!='r'||plus);f->append=(base=='a');
    int size=0;
    if(base=='r'||base=='a'){
        f->data=SeleneSafLoadFileData(alias,rel,&size);
        if(!f->data&&base=='r'){free(f);return NULL;}
        if(size<0){free(f->data);free(f);return NULL;}f->length=(size_t)size;
    }
    if(base=='w'){free(f->data);f->data=NULL;f->length=0;f->dirty=1;}
    if(f->append)f->position=f->length;
    if(!f->data){f->data=calloc(1,1);if(!f->data){free(f);return NULL;}}
    return f;
}
int64_t SelenePlatformVFSFileRead(void *v,void *b,uint64_t n)
{
    SeleneAndroidVFSFile*f=v;if(!f)return -1;if(!f->saf)return SeleneAndroidVFSFileRead(f->native,b,n);
    if(!f->readable||(!b&&n))return -1;size_t left=f->length-f->position;
    size_t take=n<left?(size_t)n:left;if(take)memcpy(b,f->data+f->position,take);f->position+=take;return (int64_t)take;
}
int64_t SelenePlatformVFSFileWrite(void *v,const void *b,uint64_t n)
{
    SeleneAndroidVFSFile*f=v;if(!f)return -1;if(!f->saf)return SeleneAndroidVFSFileWrite(f->native,b,n);
    if(!f->writable||(!b&&n))return -1;
    if(f->append)f->position=f->length;
    if(n>SIZE_MAX-f->position)return -1;
    size_t end=f->position+(size_t)n;if(end>f->length){unsigned char*x=realloc(f->data,end?end:1);if(!x)return -1;memset(x+f->length,0,end-f->length);f->data=x;f->length=end;}
    if(n)memcpy(f->data+f->position,b,(size_t)n);f->position=end;f->dirty=1;return (int64_t)n;
}
int64_t SelenePlatformVFSFileTell(void*v){SeleneAndroidVFSFile*f=v;if(!f)return -1;return f->saf?(int64_t)f->position:SeleneAndroidVFSFileTell(f->native);}
int SelenePlatformVFSFileSetBuffer(void*v,uint64_t n){SeleneAndroidVFSFile*f=v;return f?(f->saf?1:SeleneAndroidVFSFileSetBuffer(f->native,n)):0;}
int64_t SelenePlatformVFSFileLength(void*v){SeleneAndroidVFSFile*f=v;if(!f)return -1;return f->saf?(int64_t)f->length:SeleneAndroidVFSFileLength(f->native);}
int SelenePlatformVFSFileSeek(void*v,uint64_t p){SeleneAndroidVFSFile*f=v;if(!f)return 0; if(!f->saf)return SeleneAndroidVFSFileSeek(f->native,p);if(p>f->length||p>INT64_MAX)return 0;f->position=(size_t)p;return 1;}
int SelenePlatformVFSFileEOF(void*v){SeleneAndroidVFSFile*f=v;if(!f)return 1;return f->saf?f->position>=f->length:SeleneAndroidVFSFileEOF(f->native);}
int SelenePlatformVFSFileFlush(void*v){SeleneAndroidVFSFile*f=v;if(!f)return 0;return f->saf?saf_flush(f):SeleneAndroidVFSFileFlush(f->native);}
int SelenePlatformVFSFileClose(void*v){SeleneAndroidVFSFile*f=v;if(!f)return 1;int ok;if(!f->saf)ok=SeleneAndroidVFSFileClose(f->native);else{ok=saf_flush(f);free(f->data);}free(f);return ok;}
int SelenePlatformVFSInitialize(void) { return SeleneAndroidInitVFS() ? 1 : 0; }
void SelenePlatformVFSShutdown(void) { SeleneAndroidShutdownVFS(); }
int SelenePlatformVFSResolvePathEx(const char *p,char *o,size_t n,int *s) {
 char alias[256],relative[4096];const char *rel=NULL;
 if(saf_path(p,alias,sizeof(alias),&rel)){
   if(!rel||strstr(rel,"../")||!strcmp(rel,"..")||rel[0]=='/')return 0;
   /* A resolved read path must identify an existing regular document.
    * Returning success for a missing SAF path makes require() stop at
    * module.lua instead of trying module/init.lua. */
   if(!SeleneSafFileExists(alias,rel)||SeleneSafIsDirectory(alias,rel))return 0;
   int k=snprintf(o,n,"%s:/%s",alias,rel);if(k<0||(size_t)k>=n)return 0;if(s)*s=2;return 1;
 }
 if(saf_resolve_document_path(p,alias,sizeof(alias),relative,sizeof(relative))){
   int k=snprintf(o,n,"%s:/%s",alias,relative);if(k<0||(size_t)k>=n)return 0;
   if(s)*s=(int)SELENE_VFS_STORAGE_USER;return 1;
 }
 SeleneAndroidVFSStorage x=SELENE_ANDROID_VFS_STORAGE_INTERNAL;int ok=SeleneAndroidResolveVFSPathEx(p,o,n,&x)?1:0;if(ok&&s)*s=(int)x;return ok;
}
int SelenePlatformVFSResolveStoragePath(int s,const char *r,char *o,size_t n) {
 if(!r||!o||!n)return 0;
 if(s==2&&s_default_saf_alias[0]){
   char rooted[4096];int k;
   if(s_saf_game_root_dir[0])k=snprintf(rooted,sizeof(rooted),"%s/%s",s_saf_game_root_dir,r);
   else k=snprintf(rooted,sizeof(rooted),"%s",r);
   if(k<0||(size_t)k>=sizeof(rooted))return 0;
   /* The default SAF mount participates in normal storage priority only
    * when the requested document actually exists. */
   if(!SeleneSafFileExists(s_default_saf_alias,rooted)||
      SeleneSafIsDirectory(s_default_saf_alias,rooted))return 0;
   k=snprintf(o,n,"%s:/%s",s_default_saf_alias,rooted);return k>=0&&(size_t)k<n;
 }
 char p[4096];const char *name=SeleneAndroidGetVFSStorageName((SeleneAndroidVFSStorage)s);if(!name)return 0;
 int k=snprintf(p,sizeof(p),"%s:%s",name,r);if(k<0||(size_t)k>=sizeof(p))return 0;SeleneAndroidVFSStorage x;return SeleneAndroidResolveVFSPathEx(p,o,n,&x)?1:0;
}
const char *SelenePlatformVFSGetStorageName(int s) { return SeleneAndroidGetVFSStorageName((SeleneAndroidVFSStorage)s); }
void SelenePlatformVFSSetDefaultIOStorage(int s) { SeleneAndroidSetDefaultIOStorage((SeleneAndroidVFSStorage)s); }
int SelenePlatformVFSGetDefaultIOStorage(void) { return (int)SeleneAndroidGetDefaultIOStorage(); }
void SelenePlatformVFSSetGameRoot(int s,const char *d) { s_saf_game_root_alias[0]=0; s_saf_game_root_dir[0]=0; SeleneAndroidSetGameRoot((SeleneAndroidVFSStorage)s,d); }
void SelenePlatformVFSSetGameRootSAF(const char *a,const char *d) { SeleneAndroidClearGameRoot(); snprintf(s_saf_game_root_alias,sizeof(s_saf_game_root_alias),"%s",a?a:""); snprintf(s_saf_game_root_dir,sizeof(s_saf_game_root_dir),"%s",d?d:""); }
void SelenePlatformVFSClearGameRoot(void) { s_saf_game_root_alias[0]=0; s_saf_game_root_dir[0]=0; SeleneAndroidClearGameRoot(); }
int SelenePlatformVFSHasGameRoot(void) { return s_saf_game_root_alias[0]?1:(SeleneAndroidHasGameRoot()?1:0); }
int SelenePlatformVFSGetGameRootStorage(int *s) { if(s_saf_game_root_alias[0]){if(s)*s=(int)SELENE_VFS_STORAGE_USER;return 1;} SeleneAndroidVFSStorage x=SELENE_ANDROID_VFS_STORAGE_INTERNAL; int ok=SeleneAndroidGetGameRootStorage(&x)?1:0; if(ok&&s)*s=(int)x; return ok; }
const char *SelenePlatformVFSGetGameRootDir(void) { return s_saf_game_root_alias[0]?s_saf_game_root_dir:SeleneAndroidGetGameRootDir(); }
const char *SelenePlatformVFSGetGameRootSAFAlias(void) { return s_saf_game_root_alias; }
void SelenePlatformVFSSetDefaultSAFAlias(const char *a) { snprintf(s_default_saf_alias,sizeof(s_default_saf_alias),"%s",a?a:""); SeleneAndroidSetDefaultSafAlias(a); }
const char *SelenePlatformVFSGetDefaultSAFAlias(void) { return s_default_saf_alias[0]?s_default_saf_alias:NULL; }
int SelenePlatformVFSSetUserStoragePath(const char *p) { return SeleneAndroidSetUserStoragePath(p)?1:0; }
const char *SelenePlatformVFSGetUserStoragePath(void) { return SeleneAndroidGetUserStoragePath(); }
const char *SelenePlatformVFSGetDefaultIOStorageName(void) { return SeleneAndroidGetDefaultIOStorageName(); }
unsigned char *SelenePlatformVFSLoadFileData(const char *p,int *n) { char a[256],r[4096];return saf_resolve_document_path(p,a,sizeof(a),r,sizeof(r))?SeleneSafLoadFileData(a,r,n):SeleneAndroidVFSLoadFileData(p,n); }
int SelenePlatformVFSSaveFileData(const char *p,const void *d,int n) { char a[256],r[4096];return saf_resolve_document_target(p,a,sizeof(a),r,sizeof(r))?SeleneSafSaveFileData(a,r,d,n):(SeleneAndroidVFSSaveFileData(p,d,n)?1:0); }
int SelenePlatformVFSFileExists(const char *p) { char a[256],r[4096];return saf_resolve_document_path(p,a,sizeof(a),r,sizeof(r))?SeleneSafFileExists(a,r):(SeleneAndroidVFSFileExists(p)?1:0); }
int SelenePlatformVFSIsDirectory(const char *p) { char a[256],r[4096];return saf_resolve_document_path(p,a,sizeof(a),r,sizeof(r))?SeleneSafIsDirectory(a,r):(SeleneAndroidVFSIsDirectory(p)?1:0); }
int SelenePlatformVFSMakeDirectory(const char *p) { char a[256],r[4096];return saf_resolve_document_target(p,a,sizeof(a),r,sizeof(r))?SeleneSafMakeDirectory(a,r):(SeleneAndroidVFSMakeDirectory(p)?1:0); }
int SelenePlatformVFSDeleteFile(const char *p) { char a[256],r[4096];return saf_resolve_document_path(p,a,sizeof(a),r,sizeof(r))?SeleneSafDeleteFile(a,r):(SeleneAndroidVFSDeleteFile(p)?1:0); }
const char *SelenePlatformVFSGetRealDir(const char *p) {
 static char alias[256],relative[4096];
 if(saf_resolve_document_path(p,alias,sizeof(alias),relative,sizeof(relative)) ||
    saf_resolve_document_target(p,alias,sizeof(alias),relative,sizeof(relative))) {
   const char *uri=SeleneSafMountURI(alias);if(uri)return uri;
 }
 return SeleneAndroidVFSGetRealDir(p);
}
static int saf_is_document_path(const char *p) {
 char a[256],r[4096];
 return saf_resolve_document_path(p,a,sizeof(a),r,sizeof(r)) ||
        saf_resolve_document_target(p,a,sizeof(a),r,sizeof(r));
}
int SelenePlatformVFSRenameFile(const char *a,const char *b) {
 if(!saf_is_document_path(a)&&!saf_is_document_path(b))return SeleneAndroidVFSRenameFile(a,b)?1:0;
 if(!saf_copy_between(a,b))return 0; return saf_delete_path(a);
}
int SelenePlatformVFSCopyFile(const char *a,const char *b) {
 if(!saf_is_document_path(a)&&!saf_is_document_path(b))return SeleneAndroidVFSCopyFile(a,b)?1:0;
 return saf_copy_between(a,b);
}
int SelenePlatformVFSMoveFile(const char *a,const char *b) {
 if(!saf_is_document_path(a)&&!saf_is_document_path(b))return SeleneAndroidVFSMoveFile(a,b)?1:0;
 if(!saf_copy_between(a,b))return 0; return saf_delete_path(a);
}
int SelenePlatformVFSGetFileLength(const char *p) {
 char a[256],r[4096];
 if(saf_resolve_document_path(p,a,sizeof(a),r,sizeof(r))){int n=0;unsigned char*d=SeleneSafLoadFileData(a,r,&n);int ok=d!=NULL;free(d);return ok&&n>=0?n:-1;}
 return SeleneAndroidVFSGetFileLength(p);
}
long SelenePlatformVFSGetFileModTime(const char *p) {
 char a[256],r[4096];
 if(saf_resolve_document_path(p,a,sizeof(a),r,sizeof(r)))return SeleneSafGetFileModTime(a,r);
 return SeleneAndroidVFSGetFileModTime(p);
}
int64_t SelenePlatformVFSGetFileSize(const char *p) {
 char a[256],r[4096];
 if(saf_resolve_document_path(p,a,sizeof(a),r,sizeof(r))){int n=0;unsigned char*d=SeleneSafLoadFileData(a,r,&n);int ok=d!=NULL;free(d);return ok&&n>=0?(int64_t)n:-1;}
 return (int64_t)SeleneAndroidVFSGetFileSize(p);
}
static int saf_resolve_document_path(const char *path,char *alias,size_t alias_cap,char *relative,size_t relative_cap)
{
    const char *rel=NULL;
    if (saf_path(path,alias,alias_cap,&rel)) {
        int k=snprintf(relative,relative_cap,"%s",rel?rel:"");
        return k>=0&&(size_t)k<relative_cap;
    }
    if (!path || !s_default_saf_alias[0] ||
        !strncmp(path,"internal:",9) || !strncmp(path,"external:",9) ||
        !strncmp(path,"user:",5) || !strncmp(path,"assets:",7)) return 0;
    const char *clean=path;while(*clean=='/')++clean;
    if(s_saf_game_root_dir[0]) {
        int k=snprintf(relative,relative_cap,"%s/%s",s_saf_game_root_dir,clean);
        if(k>=0&&(size_t)k<relative_cap&&SeleneSafFileExists(s_default_saf_alias,relative)) {
            snprintf(alias,alias_cap,"%s",s_default_saf_alias);return 1;
        }
    }
    int k=snprintf(relative,relative_cap,"%s",clean);
    if(k<0||(size_t)k>=relative_cap||!SeleneSafFileExists(s_default_saf_alias,relative))return 0;
    snprintf(alias,alias_cap,"%s",s_default_saf_alias);return 1;
}
static int saf_resolve_document_target(const char *path,char *alias,size_t alias_cap,char *relative,size_t relative_cap)
{
    const char *rel=NULL;
    if(saf_path(path,alias,alias_cap,&rel)) {
        int k=snprintf(relative,relative_cap,"%s",rel?rel:"");
        return k>0&&(size_t)k<relative_cap;
    }
    if(!path||!s_default_saf_alias[0]||
       !strncmp(path,"internal:",9)||!strncmp(path,"external:",9)||
       !strncmp(path,"user:",5)||!strncmp(path,"assets:",7))return 0;
    const char *clean=path;while(*clean=='/')++clean;
    int k;
    if(s_saf_game_root_dir[0])
        k=snprintf(relative,relative_cap,"%s/%s",s_saf_game_root_dir,clean);
    else
        k=snprintf(relative,relative_cap,"%s",clean);
    if(k<0||(size_t)k>=relative_cap)return 0;
    snprintf(alias,alias_cap,"%s",s_default_saf_alias);
    return 1;
}
int SelenePlatformVFSFileTextFindIndex(const char *p,const char *needle) {
    char a[256],r[4096];
    if(!saf_resolve_document_path(p,a,sizeof(a),r,sizeof(r)))return SeleneAndroidVFSFileTextFindIndex(p,needle);
    if(!needle)return -1;
    int n=0;unsigned char*d=SeleneSafLoadFileData(a,r,&n);if(!d||n<0){free(d);return -1;}
    char*t=malloc((size_t)n+1);if(!t){free(d);return -1;}
    if(n)memcpy(t,d,(size_t)n);t[n]=0;char*f=strstr(t,needle);int index=f?(int)(f-t):-1;
    free(t);free(d);return index;
}
int SelenePlatformVFSFileTextReplace(const char *p,const char *needle,const char *replacement) {
    char a[256],r[4096];
    if(!saf_resolve_document_path(p,a,sizeof(a),r,sizeof(r)))return SeleneAndroidVFSFileTextReplace(p,needle,replacement);
    if(!needle||!replacement||!needle[0])return 0;
    int n=0;unsigned char*d=SeleneSafLoadFileData(a,r,&n);if(!d||n<0){free(d);return 0;}
    char*t=malloc((size_t)n+1);if(!t){free(d);return 0;}if(n)memcpy(t,d,(size_t)n);t[n]=0;
    size_t sl=strlen(needle),rl=strlen(replacement),count=0;
    for(const char*q=t;(q=strstr(q,needle))!=NULL;q+=sl)count++;
    if(!count){free(t);free(d);return 0;}
    size_t new_size=(size_t)n;
    if(rl>sl){size_t delta=rl-sl;if(count>(SIZE_MAX-new_size)/delta){free(t);free(d);return 0;}new_size+=count*delta;}
    else new_size-=count*(sl-rl);
    if(new_size>INT32_MAX){free(t);free(d);return 0;}
    char*out=malloc(new_size+1);if(!out){free(t);free(d);return 0;}
    const char*src=t;char*dst=out;
    while(*src){const char*match=strstr(src,needle);if(!match){size_t left=strlen(src);memcpy(dst,src,left);dst+=left;break;}
        size_t before=(size_t)(match-src);memcpy(dst,src,before);dst+=before;memcpy(dst,replacement,rl);dst+=rl;src=match+sl;}
    *dst=0;int ok=SeleneSafSaveFileData(a,r,out,(int)new_size);
    free(out);free(t);free(d);return ok?(int)count:0;
}
/* SAF listing uses the Selene-owned JNI bridge. Entries are returned as
 * document display names, matching the Selene SAF listing contract. */
static char **saf_list_path(const char *path, int *count)
{
    char alias[256]; const char *relative = NULL;
    if (count) *count = 0;
    if (saf_path(path, alias, sizeof(alias), &relative))
        return SeleneSafListDirectory(alias, relative ? relative : "", count);

    if (!path || !s_default_saf_alias[0] ||
        !strncmp(path,"internal:",9) || !strncmp(path,"external:",9) ||
        !strncmp(path,"user:",5) || !strncmp(path,"assets:",7))
        return NULL;

    char rooted[4096];
    const char *clean = path;
    while (*clean == '/') ++clean;
    if (s_saf_game_root_dir[0]) {
        int k = snprintf(rooted,sizeof(rooted),"%s/%s",s_saf_game_root_dir,clean);
        if (k >= 0 && (size_t)k < sizeof(rooted)) {
            char **items = SeleneSafListDirectory(s_default_saf_alias,rooted,count);
            if (items) return items;
        }
    }
    return SeleneSafListDirectory(s_default_saf_alias,clean,count);
}
char **SelenePlatformVFSListDirectoryEx(const char *p,const char *f,int recursive,int *n) {
    int count = 0;
    char **items = saf_list_path(p,&count);
    if (items) {
        /* SAF's current document contract lists immediate children. Filter and
         * recursive traversal are handled in a later parity pass. */
        (void)f; (void)recursive;
        if (n) *n = count;
        return items;
    }
    return SeleneAndroidVFSListDirectoryEx(p,f,recursive?true:false,n);
}
void SelenePlatformVFSFreeDirectoryList(char **p,int n) {
    if (!p) return;
    /* Both the JNI bridge and PhysicsFS adapter allocate list entries with
     * malloc-compatible ownership; avoid cross-allocator calls for SAF lists. */
    for (int i=0;i<n;i++) free(p[i]);
    free(p);
}
int SelenePlatformVFSGetDirectoryFileCountEx(const char *p,const char *f,int recursive) {
    int n=0; char **items=SelenePlatformVFSListDirectoryEx(p,f,recursive,&n);
    SelenePlatformVFSFreeDirectoryList(items,n); return n;
}
char *SelenePlatformVFSLoadFileText(const char *p) { int n=0;unsigned char*d=SelenePlatformVFSLoadFileData(p,&n);if(!d)return NULL;char*t=malloc((size_t)n+1);if(t){memcpy(t,d,(size_t)n);t[n]=0;}free(d);return t; }
int SelenePlatformVFSSaveFileText(const char *p,const char *t) { return t?SelenePlatformVFSSaveFileData(p,t,(int)strlen(t)):0; }
int SelenePlatformVFSOpenFolder(void) { s_last_opened_saf_alias[0]=0; return SeleneSafOpenFolder(); }
int SelenePlatformVFSWaitOpenFolder(char *a,size_t n,int t) { int elapsed=0; while(t<0||elapsed<=t){if(SelenePlatformVFSPollOpenFolder(a,n))return 1;if(!SeleneSafIsOpenFolderPending())return 0; struct timespec ts={0,10000000}; nanosleep(&ts,NULL); elapsed+=10;}return 0; }
int SelenePlatformVFSIsOpenFolderPending(void) { return SeleneSafIsOpenFolderPending(); }
int SelenePlatformVFSWasOpenFolderCancelled(void) { return SeleneSafWasOpenFolderCancelled(); }
int SelenePlatformVFSPollOpenFolder(char *a,size_t n) { int ok=SeleneSafPollOpenFolder(a,n); if(ok&&a&&n)snprintf(s_last_opened_saf_alias,sizeof(s_last_opened_saf_alias),"%s",a); return ok; }
void SelenePlatformVFSPump(void) {}
const char *SelenePlatformVFSGetLastOpenedFolder(void) { return s_last_opened_saf_alias; }
int SelenePlatformVFSGetSafMountCount(void) { return SeleneSafMountCount(); }
const char *SelenePlatformVFSGetSafMountAlias(int i) { return SeleneSafMountAlias(i); }
const char *SelenePlatformVFSGetSafMountURI(const char *a) { return SeleneSafMountURI(a); }
int SelenePlatformVFSIsSafAlias(const char *a) { return SeleneSafIsAlias(a); }
int SelenePlatformVFSSafParsePath(const char *p,char *a,size_t n,const char **r) {
 if(!p||!a||!n||!r)return 0; const char *c=strchr(p,':'); if(!c||c==p||c[1]!='/')return 0;
 size_t z=(size_t)(c-p);if(z>=n)return 0;memcpy(a,p,z);a[z]=0;if(!SeleneSafIsAlias(a))return 0;
 *r=c+2;return 1;
}
int SelenePlatformVFSUnmountSaf(const char *a) { return SeleneSafUnmount(a); }
int SelenePlatformVFSSafFileExists(const char *a,const char *p) { return SeleneSafFileExists(a,p); }
unsigned char *SelenePlatformVFSSafLoadFileData(const char *a,const char *p,int *n) { return SeleneSafLoadFileData(a,p,n); }
int SelenePlatformVFSSafSaveFileData(const char *a,const char *p,const void *d,int n) { return SeleneSafSaveFileData(a,p,d,n); }
char **SelenePlatformVFSSafListDirectory(const char *a,const char *p,int *n) { return SeleneSafListDirectory(a,p,n); }
int SelenePlatformVFSSafMakeDirectory(const char *a,const char *p) { return SeleneSafMakeDirectory(a,p); }
int SelenePlatformVFSSafDeleteFile(const char *a,const char *p) { return SeleneSafDeleteFile(a,p); }
