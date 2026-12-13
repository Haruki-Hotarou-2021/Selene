/*
 * Shared PhysicsFS VFS adapter for Windows, Linux and Web.
 * All public policy and storage semantics are surfaced through the Core API.
 */
#include "physfs.h"
#include "raylib.h"
#include "file_picker.h"
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <limits.h>
#include <stdint.h>
#include <sys/stat.h>
#ifdef _WIN32
#include <direct.h>
#define SELENE_MKDIR(p) _mkdir(p)
#else
#include <unistd.h>
#define SELENE_MKDIR(p) mkdir((p), 0775)
#endif

#define SVFS_PATH_MAX 4096
static int s_vfs_initialized = 0;
static int s_default_storage = 0;
static int s_default_storage_locked = 0;
static int s_game_root_valid = 0;
static int s_game_root_storage = 0;
static char s_game_root_dir[SVFS_PATH_MAX];
static char s_user_path[SVFS_PATH_MAX];
static const char *s_storage_names[] = {"internal", "external", "user", "assets"};
static char s_storage_paths[4][SVFS_PATH_MAX];
static int s_folder_picker_pending = 0;
static int s_folder_picker_cancelled = 0;
static char s_last_opened_folder[SVFS_PATH_MAX];

static int svfs_valid_storage(int s) { return s >= 0 && s < 4; }
static const char *svfs_storage_name(int s) { return svfs_valid_storage(s) ? s_storage_names[s] : "unknown"; }
static const char *svfs_strip(const char *p) { while (p && *p == '/') ++p; return p ? p : ""; }
static int svfs_safe(const char *p)
{
    if (!p || *p == '/' || strchr(p, '\\')) return 0;
    const char *q = p;
    while (*q) {
        const char *b = q;
        while (*q && *q != '/') ++q;
        if ((q-b)==2 && b[0]=='.' && b[1]=='.') return 0;
        if (*q=='/' && q[1]=='/') return 0;
        if (*q=='/') ++q;
    }
    return 1;
}
static int svfs_parse(const char *p, int *storage, const char **relative)
{
    if (!p || !storage || !relative) return 0;
    for (int i=0;i<4;i++) {
        size_t n=strlen(s_storage_names[i]);
        if (!strncmp(p,s_storage_names[i],n) && (p[n]==':' || p[n]=='/')) {
            *storage=i; *relative=p+n+1; return 1;
        }
    }
    return 0;
}
static int svfs_join(const char *a,const char *b,char *out,size_t n)
{
    int k;
    if (!a || !*a) k=snprintf(out,n,"%s",svfs_strip(b));
    else if (!b || !*b) k=snprintf(out,n,"%s",svfs_strip(a));
    else k=snprintf(out,n,"%s/%s",svfs_strip(a),svfs_strip(b));
    return k>=0 && (size_t)k<n;
}
static int svfs_virtual(int s,const char *rel,char *out,size_t n)
{
    int k=snprintf(out,n,"%s/%s",svfs_storage_name(s),svfs_strip(rel));
    return k>=0 && (size_t)k<n;
}
static int svfs_qualified(int s,const char *rel,char *out,size_t n)
{
    int k=snprintf(out,n,"%s:%s",svfs_storage_name(s),svfs_strip(rel));
    return k>=0 && (size_t)k<n;
}
static int svfs_make_dirs_physical(const char *path)
{
    char tmp[SVFS_PATH_MAX];
    if (!path || !*path || strlen(path)>=sizeof(tmp)) return 0;
    snprintf(tmp,sizeof(tmp),"%s",path);
    for (char *p=tmp+1; *p; ++p) if (*p=='/' || *p=='\\') {
        char c=*p; *p=0; SELENE_MKDIR(tmp); *p=c;
    }
    if (SELENE_MKDIR(tmp)==0) return 1;
    struct stat st; if (stat(tmp,&st)!=0) return 0;
#ifdef _WIN32
    return (st.st_mode & _S_IFDIR)!=0;
#else
    return S_ISDIR(st.st_mode);
#endif
}
static int svfs_write_target(const char *path,int *storage,char *relative,size_t n)
{
    int s; const char *r;
    if (svfs_parse(path,&s,&r)) { if(!svfs_valid_storage(s)||!svfs_safe(r)) return 0; }
    else { s=s_default_storage; r=svfs_strip(path); if(!svfs_safe(r)) return 0; }
    if (!svfs_valid_storage(s)||!s_storage_paths[s][0]) return 0;
    if (strlen(r)>=n) return 0;
    snprintf(relative,n,"%s",r); *storage=s; return 1;
}
static int svfs_resolve(const char *path,char *out,size_t n,int *storage)
{
    if(!path||!out||!n) return 0;
    int s; const char *r;
    if(svfs_parse(path,&s,&r)) {
        if(!svfs_safe(r)||!svfs_virtual(s,r,out,n)||!PHYSFS_exists(out)) return 0;
        if(storage)*storage=s; return 1;
    }
    r=svfs_strip(path);
    if(!svfs_safe(r)) return 0;
    if(s_game_root_valid && s_game_root_dir[0]) {
        char rooted[SVFS_PATH_MAX], candidate[SVFS_PATH_MAX];
        if(svfs_join(s_game_root_dir,r,rooted,sizeof(rooted)) &&
           svfs_virtual(s_game_root_storage,rooted,candidate,sizeof(candidate)) &&
           PHYSFS_exists(candidate)) {
            snprintf(out,n,"%s",candidate); if(storage)*storage=s_game_root_storage; return 1;
        }
    }
    for(int i=0;i<4;i++) {
        if(i==2 && !s_storage_paths[2][0]) continue;
        if(svfs_virtual(i,r,out,n) && PHYSFS_exists(out)) { if(storage)*storage=i; return 1; }
    }
    return 0;
}
static int svfs_set_write(int s)
{
    return svfs_valid_storage(s) && s_storage_paths[s][0] &&
           PHYSFS_setWriteDir(s_storage_paths[s]) ? 1:0;
}
static int svfs_mkdir_recursive(const char *rel)
{
    char tmp[SVFS_PATH_MAX];
    if(!rel||strlen(rel)>=sizeof(tmp)) return 0;
    snprintf(tmp,sizeof(tmp),"%s",svfs_strip(rel));
    for(char *p=tmp;*p;p++) if(*p=='/') {
        *p=0; if(*tmp && !PHYSFS_mkdir(tmp) && !PHYSFS_isDirectory(tmp)) return 0; *p='/';
    }
    return !*tmp || PHYSFS_mkdir(tmp) || PHYSFS_isDirectory(tmp);
}
static int svfs_mode_write(const char *mode) { return mode && (mode[0]=='w'||mode[0]=='a'); }
static int svfs_glob(const char *p,const char *s)
{
    if(!p||!s)return 0;
    if(*p=='\0')return *s=='\0';
    if(*p=='*'){while(*p=='*')p++;if(!*p)return 1;while(*s){if(svfs_glob(p,s))return 1;s++;}return svfs_glob(p,s);}
    if(*p=='?')return *s && svfs_glob(p+1,s+1);
    return *p==*s && svfs_glob(p+1,s+1);
}
static int svfs_token(const char *filter,const char *token)
{
    if(!filter)return 0; char buf[1024]; snprintf(buf,sizeof(buf),"%s",filter);
    char *p=buf; while(p){char *e=strchr(p,';');if(e)*e=0;if(!strcmp(p,token))return 1;if(!e)break;p=e+1;} return 0;
}
static int svfs_filter_file(const char *f,const char *name)
{
    if(!f||!*f||svfs_token(f,"*.*")||svfs_token(f,"FILES*"))return 1;
    char buf[1024];snprintf(buf,sizeof(buf),"%s",f);char *p=buf;
    while(p){char *e=strchr(p,';');if(e)*e=0;if(*p&&strcmp(p,"DIRS*")) {
        if(p[0]=='.'&&!strchr(p,'*')&&!strchr(p,'?')) { size_t a=strlen(name),b=strlen(p);if(a>=b&&!strcmp(name+a-b,p))return 1; }
        else if(svfs_glob(p,name))return 1;
    } if(!e)break;p=e+1;} return 0;
}
static int svfs_filter_dirs(const char *f) { return !f||!*f||svfs_token(f,"*.*")||svfs_token(f,"DIRS*"); }
static int svfs_filter_files(const char *f) { return !f||!*f||svfs_token(f,"*.*")||svfs_token(f,"FILES*")||strchr(f,'.')||strchr(f,'*')||strchr(f,'?'); }
typedef struct { char **v; int n,cap; } SVFSList;
static int svfs_list_add(SVFSList *l,const char *s)
{
    if(l->n==l->cap){int c=l->cap?l->cap*2:16;char **v=(char**)realloc(l->v,(size_t)c*sizeof(char*));if(!v)return 0;l->v=v;l->cap=c;}
    size_t z=strlen(s);l->v[l->n]=(char*)malloc(z+1);if(!l->v[l->n])return 0;memcpy(l->v[l->n],s,z+1);l->n++;return 1;
}
static int svfs_enumerate(const char *virt,const char *qual,const char *filter,int recursive,SVFSList *list)
{
    char **entries=PHYSFS_enumerateFiles(virt);if(!entries)return 0;int ok=1;
    for(int i=0;entries[i];i++){
        char cv[SVFS_PATH_MAX],qv[SVFS_PATH_MAX];PHYSFS_Stat st;
        if(snprintf(cv,sizeof(cv),"%s/%s",virt,entries[i])<0 ||
           snprintf(qv,sizeof(qv),"%s/%s",qual,entries[i])<0 ||
           !PHYSFS_stat(cv,&st)){ok=0;break;}
        if(st.filetype==PHYSFS_FILETYPE_DIRECTORY){
            if(svfs_filter_dirs(filter)&&!svfs_list_add(list,qv)){ok=0;break;}
            if(recursive&&!svfs_enumerate(cv,qv,filter,1,list)){ok=0;break;}
        } else if(st.filetype==PHYSFS_FILETYPE_REGULAR&&svfs_filter_files(filter)&&svfs_filter_file(filter,entries[i])) {
            if(!svfs_list_add(list,qv)){ok=0;break;}
        }
    }
    PHYSFS_freeList(entries);return ok;
}

#if defined(__linux__) && !defined(__ANDROID__)
/* Remember the most recently opened game in the user's XDG config area. */
static int svfs_linux_last_game_file(char *out, size_t out_size, int create)
{
    char directory[SVFS_PATH_MAX];
    const char *xdg = getenv("XDG_CONFIG_HOME");
    const char *home = getenv("HOME");
    int length;

    if (xdg && xdg[0] == '/')
        length = snprintf(directory, sizeof(directory), "%s/selene", xdg);
    else if (home && home[0] == '/')
        length = snprintf(directory, sizeof(directory), "%s/.config/selene", home);
    else
        return 0;

    if (length < 0 || length >= (int)sizeof(directory))
        return 0;
    if (create && !svfs_make_dirs_physical(directory))
        return 0;

    length = snprintf(out, out_size, "%s/last_game", directory);
    return length >= 0 && (size_t)length < out_size;
}

static int svfs_linux_load_last_game(char *out, size_t out_size)
{
    char config_file[SVFS_PATH_MAX];
    char main_file[SVFS_PATH_MAX];
    struct stat info;
    FILE *file;

    if (!svfs_linux_last_game_file(config_file, sizeof(config_file), 0))
        return 0;
    file = fopen(config_file, "r");
    if (!file)
        return 0;

    if (!fgets(out, (int)out_size, file)) {
        fclose(file);
        return 0;
    }
    fclose(file);

    out[strcspn(out, "\r\n")] = '\0';
    if (out[0] != '/' ||
        snprintf(main_file, sizeof(main_file), "%s/main.lua", out) >= (int)sizeof(main_file) ||
        stat(out, &info) != 0 || !S_ISDIR(info.st_mode) ||
        stat(main_file, &info) != 0 || !S_ISREG(info.st_mode))
        return 0;

    return 1;
}

static void svfs_linux_save_last_game(const char *game_root)
{
    char config_file[SVFS_PATH_MAX];
    FILE *file;

    if (!game_root || game_root[0] != '/' ||
        strchr(game_root, '\n') || strchr(game_root, '\r') ||
        !svfs_linux_last_game_file(config_file, sizeof(config_file), 1))
        return;

    file = fopen(config_file, "w");
    if (!file)
        return;

    if (fprintf(file, "%s\n", game_root) < 0)
        (void)fclose(file);
    else
        (void)fclose(file);
}
#endif

int SelenePlatformVFSInitialize(void)
{
    if(s_vfs_initialized)return 1;
    if(!PHYSFS_init(NULL))return 0;
#if defined(__linux__) && !defined(__ANDROID__)
    /*
     * Linux storage follows XDG. Never create writable directories beside
     * the executable or in the caller's current working directory.
     */
    char data_root[SVFS_PATH_MAX];
    const char *xdg_data = getenv("XDG_DATA_HOME");
    const char *home = getenv("HOME");
    if (xdg_data && xdg_data[0] == '/')
        snprintf(data_root, sizeof(data_root), "%s/selene", xdg_data);
    else if (home && home[0] == '/')
        snprintf(data_root, sizeof(data_root), "%s/.local/share/selene", home);
    else {
        PHYSFS_deinit();
        return 0;
    }
    if (snprintf(s_storage_paths[0],sizeof(s_storage_paths[0]),"%s/internal",data_root) >= (int)sizeof(s_storage_paths[0]) ||
        snprintf(s_storage_paths[1],sizeof(s_storage_paths[1]),"%s/external",data_root) >= (int)sizeof(s_storage_paths[1]) ||
        snprintf(s_storage_paths[2],sizeof(s_storage_paths[2]),"%s/user",data_root) >= (int)sizeof(s_storage_paths[2])) {
        PHYSFS_deinit();
        return 0;
    }
    s_storage_paths[3][0] = '\0';
    for(int i=0;i<3;i++){
        if(!svfs_make_dirs_physical(s_storage_paths[i]) ||
           !PHYSFS_mount(s_storage_paths[i],s_storage_names[i],1)){
            PHYSFS_deinit();
            for(int j=0;j<4;j++)s_storage_paths[j][0]=0;
            return 0;
        }
    }
    /* Bundle assets are optional and read-only. Support both the flat
       developer distribution and the standard AppDir/AppImage layout. */
    char executable[SVFS_PATH_MAX];
    ssize_t executable_len = readlink("/proc/self/exe", executable, sizeof(executable)-1);
    if (executable_len > 0) {
        executable[executable_len] = '\0';
        char *slash = strrchr(executable, '/');
        if (slash) {
            *slash = '\0';
            int asset_len = snprintf(s_storage_paths[3],sizeof(s_storage_paths[3]),"%s/assets",executable);
            if (asset_len >= 0 && asset_len < (int)sizeof(s_storage_paths[3]) &&
                PHYSFS_mount(s_storage_paths[3],s_storage_names[3],1)) {
                /* Flat distribution found. */
            } else {
                asset_len = snprintf(s_storage_paths[3],sizeof(s_storage_paths[3]),"%s/../share/selene/assets",executable);
                if (asset_len >= 0 && asset_len < (int)sizeof(s_storage_paths[3])) {
                    (void)PHYSFS_mount(s_storage_paths[3],s_storage_names[3],1);
                }
            }
        }
    }
#else
    snprintf(s_storage_paths[0],sizeof(s_storage_paths[0]),"internal");
    snprintf(s_storage_paths[1],sizeof(s_storage_paths[1]),"external");
    snprintf(s_storage_paths[2],sizeof(s_storage_paths[2]),"user");
    snprintf(s_storage_paths[3],sizeof(s_storage_paths[3]),"assets");
    for(int i=0;i<4;i++){
        if(!svfs_make_dirs_physical(s_storage_paths[i]) ||
           !PHYSFS_mount(s_storage_paths[i],s_storage_names[i],1)){
            PHYSFS_deinit();
            for(int j=0;j<4;j++)s_storage_paths[j][0]=0;
            return 0;
        }
    }
#endif
    snprintf(s_user_path,sizeof(s_user_path),"%s",s_storage_paths[2]);
    s_default_storage=0;
    s_default_storage_locked=0;
    s_game_root_valid=0;
    s_game_root_dir[0]=0;
#if defined(__linux__) && !defined(__ANDROID__)
    char restored_game_root[SVFS_PATH_MAX];
    const char *launch_root = getenv("SELENE_GAME_ROOT");
    if ((!launch_root || !*launch_root) &&
        svfs_linux_load_last_game(restored_game_root, sizeof(restored_game_root)))
        launch_root = restored_game_root;
    if (launch_root && launch_root[0] == '/' &&
        PHYSFS_mount(launch_root,"external",0)) {
        snprintf(s_storage_paths[1],sizeof(s_storage_paths[1]),"%s",launch_root);
        s_game_root_storage=1;
        s_game_root_valid=1;
        s_game_root_dir[0]=0;
        svfs_linux_save_last_game(launch_root);
    }
#endif

    /* Do not publish an initialized VFS until its writable mount is usable. */
    if(!svfs_set_write(0)){
        PHYSFS_deinit();
        s_user_path[0]=0;
        for(int i=0;i<4;i++)s_storage_paths[i][0]=0;
        s_default_storage=0;
        s_default_storage_locked=0;
        s_game_root_valid=0;
        s_game_root_dir[0]=0;
        return 0;
    }

    s_vfs_initialized=1;
    return 1;
}
void SelenePlatformVFSShutdown(void)
{
    if(!s_vfs_initialized)return;

    /* A pending native/browser dialog must not outlive the VFS it targets. */
    SelenePlatformFilePickerCancel();
    s_folder_picker_pending = 0;
    s_folder_picker_cancelled = 0;
    s_last_opened_folder[0] = '\0';

    PHYSFS_deinit();
    s_vfs_initialized=0;
    s_default_storage=0;
    s_default_storage_locked=0;
    s_game_root_valid=0;
    s_game_root_dir[0]=0;
    s_user_path[0]=0;
    for(int i=0;i<4;i++)s_storage_paths[i][0]=0;
}
int SelenePlatformVFSResolvePathEx(const char *p,char *o,size_t n,int *s){return svfs_resolve(p,o,n,s);}
int SelenePlatformVFSResolveStoragePath(int s,const char *r,char *o,size_t n){return svfs_valid_storage(s)&&svfs_safe(r)&&svfs_virtual(s,r,o,n)&&PHYSFS_exists(o);}
const char *SelenePlatformVFSGetStorageName(int s){return svfs_storage_name(s);}
void SelenePlatformVFSSetDefaultIOStorage(int s)
{
    if(!svfs_valid_storage(s))return;if(s_default_storage_locked)return;
    if(s==2&&!s_storage_paths[2][0])return;
    s_default_storage=s;s_default_storage_locked=1;
}
int SelenePlatformVFSGetDefaultIOStorage(void){return s_default_storage;}
void SelenePlatformVFSSetGameRoot(int s,const char *d)
{
    if(!svfs_valid_storage(s))s=0;s_game_root_storage=s;s_game_root_valid=1;
    snprintf(s_game_root_dir,sizeof(s_game_root_dir),"%s",svfs_strip(d));
}
void SelenePlatformVFSSetGameRootSAF(const char *a,const char *d){(void)a;(void)d;}
void SelenePlatformVFSClearGameRoot(void){s_game_root_valid=0;s_game_root_dir[0]=0;}
int SelenePlatformVFSHasGameRoot(void){return s_game_root_valid;}
int SelenePlatformVFSGetGameRootStorage(int *s){if(!s_game_root_valid)return 0;if(s)*s=s_game_root_storage;return 1;}
const char *SelenePlatformVFSGetGameRootDir(void){return s_game_root_dir;}
const char *SelenePlatformVFSGetGameRootSAFAlias(void){return "";}
void SelenePlatformVFSSetDefaultSAFAlias(const char *a){(void)a;}
const char *SelenePlatformVFSGetDefaultSAFAlias(void){return NULL;}
int SelenePlatformVFSSetUserStoragePath(const char *p)
{
    if(!p||!*p||strlen(p)>=sizeof(s_user_path))return 0;
    if(s_user_path[0])PHYSFS_unmount(s_user_path);
    snprintf(s_user_path,sizeof(s_user_path),"%s",p);
    if(!PHYSFS_mount(s_user_path,"user",1)){s_user_path[0]=0;s_storage_paths[2][0]=0;return 0;}
    snprintf(s_storage_paths[2],sizeof(s_storage_paths[2]),"%s",p);return 1;
}
const char *SelenePlatformVFSGetUserStoragePath(void){return s_user_path[0]?s_user_path:NULL;}
const char *SelenePlatformVFSGetDefaultIOStorageName(void){return svfs_storage_name(s_default_storage);}

void *SelenePlatformVFSOpenFile(const char *p,const char *mode)
{
    if(!p||!mode||!*mode)return NULL;
    if(mode[0]=='r'){char resolved[SVFS_PATH_MAX];if(!svfs_resolve(p,resolved,sizeof(resolved),NULL))return NULL;return PHYSFS_openRead(resolved);}
    int s;char rel[SVFS_PATH_MAX];if(!svfs_write_target(p,&s,rel,sizeof(rel))||!svfs_set_write(s))return NULL;
    char parent[SVFS_PATH_MAX];snprintf(parent,sizeof(parent),"%s",rel);char *slash=strrchr(parent,'/');if(slash){*slash=0;if(!svfs_mkdir_recursive(parent))return NULL;}
    return mode[0]=='a'?PHYSFS_openAppend(rel):mode[0]=='w'?PHYSFS_openWrite(rel):NULL;
}
int64_t SelenePlatformVFSFileRead(void *f,void *b,uint64_t n){return f&&(b||!n)?(int64_t)PHYSFS_readBytes((PHYSFS_File*)f,b,n):-1;}
int64_t SelenePlatformVFSFileWrite(void *f,const void *b,uint64_t n){return f&&(b||!n)?(int64_t)PHYSFS_writeBytes((PHYSFS_File*)f,b,n):-1;}
int64_t SelenePlatformVFSFileTell(void *f){return f?(int64_t)PHYSFS_tell((PHYSFS_File*)f):-1;}
int SelenePlatformVFSFileSetBuffer(void *f,uint64_t n){return f&&PHYSFS_setBuffer((PHYSFS_File*)f,n);}
int64_t SelenePlatformVFSFileLength(void *f){return f?(int64_t)PHYSFS_fileLength((PHYSFS_File*)f):-1;}
int SelenePlatformVFSFileSeek(void *f,uint64_t p){return f&&PHYSFS_seek((PHYSFS_File*)f,p);}
int SelenePlatformVFSFileEOF(void *f){return !f||PHYSFS_eof((PHYSFS_File*)f);}
int SelenePlatformVFSFileFlush(void *f){return f&&PHYSFS_flush((PHYSFS_File*)f);}
int SelenePlatformVFSFileClose(void *f){return !f||PHYSFS_close((PHYSFS_File*)f);}

unsigned char *SelenePlatformVFSLoadFileData(const char *p,int *size)
{
    if(size)*size=0;char resolved[SVFS_PATH_MAX];if(!svfs_resolve(p,resolved,sizeof(resolved),NULL))return NULL;
    PHYSFS_File *f=PHYSFS_openRead(resolved);if(!f)return NULL;PHYSFS_sint64 len=PHYSFS_fileLength(f);
    if(len<0||len>INT_MAX){PHYSFS_close(f);return NULL;}unsigned char *d=(unsigned char*)malloc((size_t)len+1);
    if(!d){PHYSFS_close(f);return NULL;}PHYSFS_sint64 got=PHYSFS_readBytes(f,d,(PHYSFS_uint64)len);PHYSFS_close(f);
    if(got!=len){free(d);return NULL;}d[len]=0;if(size)*size=(int)len;return d;
}
int SelenePlatformVFSSaveFileData(const char *p,const void *d,int n)
{
    if(!p||(!d&&n)||n<0)return 0;void *f=SelenePlatformVFSOpenFile(p,"wb");if(!f)return 0;
    PHYSFS_sint64 w=PHYSFS_writeBytes((PHYSFS_File*)f,d,(PHYSFS_uint64)n);int ok=w==n&&PHYSFS_flush((PHYSFS_File*)f);if(!PHYSFS_close((PHYSFS_File*)f))ok=0;return ok;
}
int SelenePlatformVFSFileExists(const char *p){char r[SVFS_PATH_MAX];return svfs_resolve(p,r,sizeof(r),NULL);}
int SelenePlatformVFSIsDirectory(const char *p){char r[SVFS_PATH_MAX];return svfs_resolve(p,r,sizeof(r),NULL)&&PHYSFS_isDirectory(r);}
int SelenePlatformVFSMakeDirectory(const char *p)
{
    int s;char rel[SVFS_PATH_MAX];if(!svfs_write_target(p,&s,rel,sizeof(rel))||!svfs_set_write(s))return 0;
    return svfs_mkdir_recursive(rel);
}
int SelenePlatformVFSDeleteFile(const char *p)
{
    int s;char rel[SVFS_PATH_MAX],virt[SVFS_PATH_MAX];
    const char *r=NULL;if(svfs_parse(p,&s,&r)){if(!svfs_safe(r)||!svfs_set_write(s))return 0;snprintf(rel,sizeof(rel),"%s",r);}
    else {s=s_default_storage;r=svfs_strip(p);if(!svfs_safe(r)||!svfs_set_write(s))return 0;snprintf(rel,sizeof(rel),"%s",r);}
    if(!svfs_virtual(s,rel,virt,sizeof(virt))||!PHYSFS_exists(virt))return 0;
    return PHYSFS_delete(rel);
}
const char *SelenePlatformVFSGetRealDir(const char *p){char r[SVFS_PATH_MAX];if(!svfs_resolve(p,r,sizeof(r),NULL))return NULL;return PHYSFS_getRealDir(r);}
int SelenePlatformVFSCopyFile(const char *src,const char *dst)
{
    int n=0;unsigned char *d=SelenePlatformVFSLoadFileData(src,&n);if(!d)return 0;
    int ok=SelenePlatformVFSSaveFileData(dst,d,n);free(d);return ok;
}
int SelenePlatformVFSMoveFile(const char *a,const char *b)
{
    char resolved[SVFS_PATH_MAX]; int storage=0;
    if(!svfs_resolve(a,resolved,sizeof(resolved),&storage))return 0;
    const char *relative=strchr(resolved,'/');relative=relative?relative+1:"";
    char qualified[SVFS_PATH_MAX];if(!svfs_qualified(storage,relative,qualified,sizeof(qualified)))return 0;
    return SelenePlatformVFSCopyFile(a,b)&&SelenePlatformVFSDeleteFile(qualified);
}
int SelenePlatformVFSRenameFile(const char *a,const char *b){return SelenePlatformVFSMoveFile(a,b);}
int SelenePlatformVFSGetFileLength(const char *p){char r[SVFS_PATH_MAX];if(!svfs_resolve(p,r,sizeof(r),NULL))return -1;PHYSFS_File *f=PHYSFS_openRead(r);if(!f)return -1;PHYSFS_sint64 n=PHYSFS_fileLength(f);PHYSFS_close(f);return n>INT_MAX?-1:(int)n;}
long SelenePlatformVFSGetFileModTime(const char *p){char r[SVFS_PATH_MAX];return svfs_resolve(p,r,sizeof(r),NULL)?(long)PHYSFS_getLastModTime(r):-1;}
int64_t SelenePlatformVFSGetFileSize(const char *p){return (int64_t)SelenePlatformVFSGetFileLength(p);}
int SelenePlatformVFSFileTextFindIndex(const char *p,const char *q)
{
    if(!q||!*q)return -1;int n=0;char *d=(char*)SelenePlatformVFSLoadFileData(p,&n);if(!d)return -1;
    char *x=strstr(d,q);int i=x?(int)(x-d):-1;free(d);return i;
}
int SelenePlatformVFSFileTextReplace(const char *p,const char *q,const char *rep)
{
    if(!p||!q||!*q||!rep)return 0;int n=0;char *d=(char*)SelenePlatformVFSLoadFileData(p,&n);if(!d)return -1;
    size_t qn=strlen(q),rn=strlen(rep);int count=0;char *cur=d;
    while((cur=strstr(cur,q))!=NULL){count++;cur+=qn;}
    if(!count){free(d);return 0;}
    size_t newn = rn >= qn ? (size_t)n + (rn-qn)*(size_t)count : (size_t)n - (qn-rn)*(size_t)count;
    char *out=(char*)malloc(newn+1);if(!out){free(d);return -1;}
    char *src=d,*dst=out,*hit;
    while((hit=strstr(src,q))!=NULL){size_t z=(size_t)(hit-src);memcpy(dst,src,z);dst+=z;memcpy(dst,rep,rn);dst+=rn;src=hit+qn;}
    strcpy(dst,src);
    char resolved[SVFS_PATH_MAX]; int storage=0; int ok=0;
    if(svfs_resolve(p,resolved,sizeof(resolved),&storage)) {
        const char *rel=strchr(resolved,'/'); rel=rel?rel+1:"";
        char target[SVFS_PATH_MAX];
        if(svfs_qualified(storage,rel,target,sizeof(target)))
            ok=SelenePlatformVFSSaveFileData(target,out,(int)newn);
    }
    free(out);free(d);return ok?count:-1;
}
static int svfs_resolve_dir(const char *p,char *virt,size_t vs,char *qual,size_t qs)
{
    int s;const char *r=NULL;
    if(svfs_parse(p,&s,&r)){if(!svfs_safe(r))return 0;if(!svfs_virtual(s,r,virt,vs)||!PHYSFS_isDirectory(virt))return 0;return svfs_qualified(s,r,qual,qs);}
    if(!svfs_resolve(p,virt,vs,&s)||!PHYSFS_isDirectory(virt))return 0;
    const char *rel=strchr(virt,'/');rel=rel?rel+1:"";return svfs_qualified(s,rel,qual,qs);
}
char **SelenePlatformVFSListDirectoryEx(const char *p,const char *filter,int recursive,int *count)
{
    if(count)*count=0;char virt[SVFS_PATH_MAX],qual[SVFS_PATH_MAX];
    if(!svfs_resolve_dir(p,virt,sizeof(virt),qual,sizeof(qual)))return NULL;
    SVFSList l={0};if(!svfs_enumerate(virt,qual,filter,recursive,&l)){for(int i=0;i<l.n;i++)free(l.v[i]);free(l.v);return NULL;}
    if(count)*count=l.n;return l.v;
}
void SelenePlatformVFSFreeDirectoryList(char **p,int n){if(!p)return;for(int i=0;i<n;i++)free(p[i]);free(p);}
int SelenePlatformVFSGetDirectoryFileCountEx(const char *p,const char *f,int r){int n=0;char **v=SelenePlatformVFSListDirectoryEx(p,f,r,&n);SelenePlatformVFSFreeDirectoryList(v,n);return n;}
char *SelenePlatformVFSLoadFileText(const char *p){int n=0;unsigned char *d=SelenePlatformVFSLoadFileData(p,&n);return (char*)d;}
int SelenePlatformVFSSaveFileText(const char *p,const char *t){return t?SelenePlatformVFSSaveFileData(p,t,(int)strlen(t)):0;}

/* Native and browser-backed folder pickers share the Core VFS mount flow. */
/*
 * Platform folder picker.
 *
 * Desktop adapters return native directory paths. The Web adapter first
 * imports selected browser files into Emscripten's virtual filesystem and
 * returns that virtual directory. All are mounted as the VFS "external"
 * storage and expose the same "external/main.lua" loader path.
 */

int SelenePlatformVFSOpenFolder(void)
{
    if (s_folder_picker_pending) return 0;
    if (!SelenePlatformFilePickerOpen(SELENE_PICKER_OPEN_FOLDER, NULL, NULL))
        return 0;
    s_folder_picker_pending = 1;
    s_folder_picker_cancelled = 0;
    return 1;
}

int SelenePlatformVFSPollOpenFolder(char *alias, size_t alias_size)
{
    if (!s_folder_picker_pending) return 0;
    if (alias == NULL || alias_size < sizeof("external/main.lua")) return 0;

    char selected[SVFS_PATH_MAX];
    int result = SelenePlatformFilePickerPoll(selected, sizeof(selected));
    if (result == 0) return 0;

    s_folder_picker_pending = 0;
    if (result < 0 || selected[0] == '\0')
    {
        s_folder_picker_cancelled = 1;
        return 0;
    }

    /*
     * Mount the selected game at "external". The dedicated "user" storage
     * remains independent and continues to hold application/user data.
     */
    char previous_external[SVFS_PATH_MAX];
    snprintf(previous_external, sizeof(previous_external), "%s", s_storage_paths[1]);
    if (previous_external[0]) (void)PHYSFS_unmount(previous_external);

    if (!PHYSFS_mount(selected, "external", 1))
    {
        if (previous_external[0])
            (void)PHYSFS_mount(previous_external, "external", 1);
        fprintf(stderr, "[Selene] Unable to mount selected game folder: %s\n", selected);
        s_folder_picker_cancelled = 0;
        return 0;
    }

    snprintf(s_storage_paths[1], sizeof(s_storage_paths[1]), "%s", selected);
    if (!PHYSFS_exists("external/main.lua") ||
        PHYSFS_isDirectory("external/main.lua"))
    {
        (void)PHYSFS_unmount(selected);
        if (previous_external[0])
        {
            (void)PHYSFS_mount(previous_external, "external", 1);
            snprintf(s_storage_paths[1], sizeof(s_storage_paths[1]), "%s", previous_external);
        }
        fprintf(stderr,
                "[Selene] Selected directory does not contain main.lua: %s\n",
                selected);
        s_folder_picker_cancelled = 0;
        return 0;
    }

    snprintf(s_last_opened_folder, sizeof(s_last_opened_folder), "%s", selected);
#if defined(__linux__) && !defined(__ANDROID__)
    svfs_linux_save_last_game(selected);
#endif
    s_folder_picker_cancelled = 0;

    memcpy(alias, "external/main.lua", sizeof("external/main.lua"));
    return 1;
}

int SelenePlatformVFSWaitOpenFolder(char *alias, size_t alias_size, int timeout_ms)
{
    int elapsed = 0;
    while (s_folder_picker_pending)
    {
        int result = SelenePlatformVFSPollOpenFolder(alias, alias_size);
        if (result) return 1;
        if (!s_folder_picker_pending) return 0;
        if (timeout_ms >= 0 && elapsed >= timeout_ms) return 0;
        /* Raylib provides a portable wait implementation on all targets. */
        WaitTime(0.01);
        elapsed += 10;
    }
    return 0;
}

int SelenePlatformVFSIsOpenFolderPending(void)
{
    return s_folder_picker_pending || SelenePlatformFilePickerIsPending();
}

int SelenePlatformVFSWasOpenFolderCancelled(void)
{
    return s_folder_picker_cancelled;
}

void SelenePlatformVFSPump(void) {}

const char *SelenePlatformVFSGetLastOpenedFolder(void)
{
    return s_last_opened_folder[0] ? s_last_opened_folder : NULL;
}

int SelenePlatformVFSGetSafMountCount(void){return 0;}
const char *SelenePlatformVFSGetSafMountAlias(int i){(void)i;return NULL;}
const char *SelenePlatformVFSGetSafMountURI(const char *a){(void)a;return NULL;}
int SelenePlatformVFSIsSafAlias(const char *a){(void)a;return 0;}
int SelenePlatformVFSSafParsePath(const char *p,char *a,size_t n,const char **r){(void)p;(void)a;(void)n;(void)r;return 0;}
int SelenePlatformVFSUnmountSaf(const char *a){(void)a;return 0;}
int SelenePlatformVFSSafFileExists(const char *a,const char *p){(void)a;(void)p;return 0;}
unsigned char *SelenePlatformVFSSafLoadFileData(const char *a,const char *p,int *n){(void)a;(void)p;if(n)*n=0;return NULL;}
int SelenePlatformVFSSafSaveFileData(const char *a,const char *p,const void *d,int n){(void)a;(void)p;(void)d;(void)n;return 0;}
char **SelenePlatformVFSSafListDirectory(const char *a,const char *p,int *n){(void)a;(void)p;if(n)*n=0;return NULL;}
int SelenePlatformVFSSafMakeDirectory(const char *a,const char *p){(void)a;(void)p;return 0;}
int SelenePlatformVFSSafDeleteFile(const char *a,const char *p){(void)a;(void)p;return 0;}
