#include "../platform.h"
#include "physfs.h"
#include "raylib.h"
#include <stdint.h>

#include <stdio.h>
#include <stdarg.h>
#include <string.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <errno.h>
#include <signal.h>
#include <unistd.h>
#include <fcntl.h>


/* Android-only services are safe no-ops on this platform. */
int SelenePlatformAndroidSetOrientation(int orientation) { (void)orientation; return 0; }
int SelenePlatformAndroidGetOrientation(void) { return -1; }
int SelenePlatformAndroidGetRequestedOrientation(void) { return -1; }
void SelenePlatformAndroidSensorsInitialize(void) {}
void SelenePlatformAndroidSensorEnable(int sensor) { (void)sensor; }
void SelenePlatformAndroidSensorDisable(int sensor) { (void)sensor; }
int SelenePlatformAndroidSensorIsAvailable(int sensor) { (void)sensor; return 0; }
void SelenePlatformAndroidGetAccelerometer(float *x, float *y, float *z) { if (x) *x=0; if (y) *y=0; if (z) *z=0; }
void SelenePlatformAndroidGetGyroscope(float *x, float *y, float *z) { if (x) *x=0; if (y) *y=0; if (z) *z=0; }

int SelenePlatformAndroidGetSafMountCount(void) { return 0; }
int SelenePlatformAndroidSetStartupGameAlias(const char *alias) { (void)alias; return 0; }
int SelenePlatformAndroidGetStartupGameAlias(char *out, size_t capacity) { if (out && capacity) out[0]='\0'; return 0; }
int SelenePlatformAndroidExitApplication(int clear_startup_game) { (void)clear_startup_game; return 0; }
int SelenePlatformAndroidShowSoftKeyboard(void) { return 0; }
int SelenePlatformAndroidHideSoftKeyboard(void) { return 0; }
int SelenePlatformAndroidGetLastSoftKeyCode(void) { return 0; }
int SelenePlatformAndroidGetLastSoftKeyLabel(void) { return 0; }
int SelenePlatformAndroidGetLastSoftKeyUnicode(void) { return 0; }
int SelenePlatformAndroidClearLastSoftKey(void) { return 0; }
static int SeleneLinuxJsonString(const char *json, const char *key, char *out, size_t capacity)
{
    char pattern[96];
    const char *p;
    size_t used = 0;
    if (out == NULL || capacity == 0) return 0;
    out[0] = '\0';
    if (json == NULL || key == NULL ||
        snprintf(pattern, sizeof(pattern), "\"%s\"", key) >= (int)sizeof(pattern)) return 0;
    p = strstr(json, pattern);
    if (p == NULL) return 0;
    p += strlen(pattern);
    while (*p == ' ' || *p == '\t' || *p == '\r' || *p == '\n') ++p;
    if (*p++ != ':') return 0;
    while (*p == ' ' || *p == '\t' || *p == '\r' || *p == '\n') ++p;
    if (*p++ != '"') return 0;
    while (*p && *p != '"')
    {
        unsigned char ch = (unsigned char)*p++;
        if (ch == '\\')
        {
            ch = (unsigned char)*p++;
            if (ch == '\0') return 0;
            if (ch == 'n') ch = '\n';
            else if (ch == 'r') ch = '\r';
            else if (ch == 't') ch = '\t';
            else if (ch == 'b' || ch == 'f') ch = ' ';
            else if (ch == 'u')
            {
                /* Keep JSON Unicode escapes literal rather than corrupting UTF-8. */
                if (*p) ++p;
                if (*p) ++p;
                if (*p) ++p;
                if (*p) ++p;
                ch = '?';
            }
        }
        if (used + 1 >= capacity) return 0;
        out[used++] = (char)ch;
    }
    if (*p != '"') return 0;
    out[used] = '\0';
    return 1;
}

#define SELENE_LINUX_NOTIFICATION_SLOTS 64
typedef struct SeleneLinuxNotificationSlot { int app_id; unsigned int daemon_id; int active; pid_t action_pid; int action_fd; char action_output[512]; size_t action_used; } SeleneLinuxNotificationSlot;
static char s_linux_consumed_action[512];
static SeleneLinuxNotificationSlot s_linux_notifications[SELENE_LINUX_NOTIFICATION_SLOTS];
static SeleneLinuxNotificationSlot *SeleneLinuxFindNotification(int id,int create) {
    int i,free_slot=-1;for(i=0;i<SELENE_LINUX_NOTIFICATION_SLOTS;i++){if(s_linux_notifications[i].active&&s_linux_notifications[i].app_id==id)return &s_linux_notifications[i];if(!s_linux_notifications[i].active&&free_slot<0)free_slot=i;}
    if(create&&free_slot>=0){s_linux_notifications[free_slot].action_fd=-1;return &s_linux_notifications[free_slot];}
    return NULL;
}
static int SeleneLinuxCloseNotification(unsigned int id) {
    pid_t child;int status;char arg[48];if(!id)return 0;snprintf(arg,sizeof(arg),"--close=%u",id);
    child=fork();if(child<0)return 0;if(child==0){execlp("notify-send","notify-send",arg,(char*)NULL);_exit(127);}
    while(waitpid(child,&status,0)<0)if(errno!=EINTR)return 0;return WIFEXITED(status)&&WEXITSTATUS(status)==0;
}
static int SeleneLinuxJsonStringAfter(const char *start,const char *key,char *out,size_t capacity) {
    char pattern[96];const char *p;size_t n=0;
    if(!start||!key||!out||!capacity||snprintf(pattern,sizeof(pattern),"\"%s\"",key)>=(int)sizeof(pattern))return 0;
    out[0]='\0';p=strstr(start,pattern);if(!p)return 0;p+=strlen(pattern);
    while(*p==' '||*p=='\t'||*p=='\r'||*p=='\n')++p;if(*p++!=':')return 0;
    while(*p==' '||*p=='\t'||*p=='\r'||*p=='\n')++p;if(*p++!='"')return 0;
    while(*p&&*p!='"'){char c=*p++;if(c=='\\'&&*p){c=*p++;if(c=='n')c='\n';else if(c=='t')c='\t';}if(n+1>=capacity)return 0;out[n++]=c;}
    if(*p!='"')return 0;out[n]='\0';return 1;
}
static void SeleneLinuxStopActionProcess(SeleneLinuxNotificationSlot *slot) {
    int status;
    if(!slot)return;
    if(slot->action_pid>0) {
        (void)kill(slot->action_pid,SIGTERM);
        while(waitpid(slot->action_pid,&status,0)<0&&errno==EINTR) {}
        slot->action_pid=0;
    }
    if(slot->action_fd>=0)close(slot->action_fd);
    slot->action_fd=-1;
    slot->action_used=0;
}
static void SeleneLinuxPumpNotificationActions(void) {
    int i;
    for(i=0;i<SELENE_LINUX_NOTIFICATION_SLOTS;i++){
        SeleneLinuxNotificationSlot *slot=&s_linux_notifications[i];
        if(slot->action_fd>=0&&slot->action_pid>0){
            char chunk[128];ssize_t n=read(slot->action_fd,chunk,sizeof(chunk));
            while(n>0){
                ssize_t j;
                for(j=0;j<n;j++){
                    char c=chunk[j];
                    if(c=='\n'||c=='\r'){
                        slot->action_output[slot->action_used]='\0';
                        if(slot->action_used>0){
                            char *end;unsigned long native=strtoul(slot->action_output,&end,10);
                            if(end!=slot->action_output&&(*end=='\0'))slot->daemon_id=(unsigned int)native;
                            else if(slot->action_used<sizeof(s_linux_consumed_action))
                                snprintf(s_linux_consumed_action,sizeof(s_linux_consumed_action),"%s",slot->action_output);
                        }
                        slot->action_used=0;
                    } else if(slot->action_used+1<sizeof(slot->action_output))
                        slot->action_output[slot->action_used++]=c;
                }
                n=read(slot->action_fd,chunk,sizeof(chunk));
            }
            if(n==0){
                if(slot->action_used>0){
                    slot->action_output[slot->action_used]='\0';
                    if(slot->action_used<sizeof(s_linux_consumed_action))
                        snprintf(s_linux_consumed_action,sizeof(s_linux_consumed_action),"%s",slot->action_output);
                    slot->action_used=0;
                }
                close(slot->action_fd);slot->action_fd=-1;
            }
        }
        if(slot->action_fd<0&&slot->action_pid>0) {
            pid_t reaped=waitpid(slot->action_pid,NULL,WNOHANG);
            if(reaped==slot->action_pid||(reaped<0&&errno==ECHILD))slot->action_pid=0;
        }
    }
}
static int SeleneLinuxSendNotification(int app_id,const char *title,const char *body,int timeout_ms,
    const char action_keys[][256],const char action_labels[][256],int action_count,int priority,const char *icon) {
    pid_t child;int status,fd[2],argc=0,i;char output[32]={0},replace[48],timeout[48],urgency[32];
    char action_args[8][600],icon_arg[520];char *argv[24];ssize_t n;SeleneLinuxNotificationSlot *slot;
    if(!title||!title[0])title="Selene";if(!body)body="";if(app_id<=0)app_id=1;
    if(action_count<0)action_count=0;if(action_count>8)action_count=8;
    slot=SeleneLinuxFindNotification(app_id,1);if(!slot)return 0;
    if(slot->action_pid>0||slot->action_fd>=0)SeleneLinuxStopActionProcess(slot);
    if(pipe(fd)!=0)return 0;
    snprintf(replace,sizeof(replace),"--replace-id=%u",slot->active?slot->daemon_id:0u);
    snprintf(timeout,sizeof(timeout),"--expire-time=%d",timeout_ms>0?timeout_ms:5000);
    snprintf(urgency,sizeof(urgency),"--urgency=%s",priority>=2?"critical":(priority<0?"low":"normal"));
    argv[argc++]="notify-send";argv[argc++]="--app-name=Selene";argv[argc++]="--print-id";
    if(action_count>0)argv[argc++]="--wait";
    argv[argc++]=replace;argv[argc++]=timeout;argv[argc++]=urgency;
    if(icon&&icon[0]){snprintf(icon_arg,sizeof(icon_arg),"--icon=%s",icon);argv[argc++]=icon_arg;}
    for(i=0;i<action_count;i++){
        snprintf(action_args[i],sizeof(action_args[i]),"--action=%s=%s",
            action_keys[i][0]?action_keys[i]:"action",action_labels[i][0]?action_labels[i]:"Open");
        argv[argc++]=action_args[i];
    }
    argv[argc++]=(char*)title;argv[argc++]=(char*)body;argv[argc]=NULL;
    child=fork();if(child<0){close(fd[0]);close(fd[1]);return 0;}
    if(child==0){
        close(fd[0]);if(dup2(fd[1],STDOUT_FILENO)<0)_exit(126);close(fd[1]);
        execvp("notify-send",argv);_exit(127);
    }
    close(fd[1]);
    if(action_count>0){
        int flags=fcntl(fd[0],F_GETFL,0);if(flags>=0)(void)fcntl(fd[0],F_SETFL,flags|O_NONBLOCK);
        slot->app_id=app_id;slot->active=1;slot->action_pid=child;slot->action_fd=fd[0];
        slot->action_used=0;slot->action_output[0]='\\0';slot->daemon_id=0;return 1;
    }
    n=read(fd[0],output,sizeof(output)-1);close(fd[0]);
    while(waitpid(child,&status,0)<0)if(errno!=EINTR)return 0;
    if(!WIFEXITED(status)||WEXITSTATUS(status)!=0||n<=0)return 0;output[n]='\\0';
    slot->app_id=app_id;slot->daemon_id=(unsigned int)strtoul(output,NULL,10);slot->active=slot->daemon_id!=0;return slot->active;
}
int SelenePlatformAndroidShowToast(const char *text,int duration,int gravity,int background,int foreground) {
    (void)gravity;(void)background;(void)foreground;if(!text||!text[0])return 0;
    return SeleneLinuxSendNotification(1,"Selene",text,duration==1?10000:5000,NULL,NULL,0,0,NULL);
}
int SelenePlatformAndroidShowNotificationJson(const char *json) {
    char title[512]="Selene",body[2048]="",content_action[256]="",icon[256]="";
    char action_keys[8][256]={{0}},action_labels[8][256]={{0}};
    int id=1,timeout=5000,priority=0,count=0;const char *p,*actions,*cursor;char *end;long v;
    if(!json)return 0;(void)SeleneLinuxJsonString(json,"title",title,sizeof(title));(void)SeleneLinuxJsonString(json,"text",body,sizeof(body));
    p=strstr(json,"\"id\"");if(p&&(p=strchr(p,':'))!=NULL){v=strtol(p+1,&end,10);if(end!=p+1&&v>0&&v<=2147483647L)id=(int)v;}
    p=strstr(json,"\"timeout_after\"");if(p&&(p=strchr(p,':'))!=NULL){v=strtol(p+1,&end,10);if(end!=p+1&&v>0&&v<=86400000L)timeout=(int)v;}
    p=strstr(json,"\"priority\"");if(p&&(p=strchr(p,':'))!=NULL){v=strtol(p+1,&end,10);if(end!=p+1)priority=(int)v;}
    (void)SeleneLinuxJsonString(json,"content_action",content_action,sizeof(content_action));
    (void)SeleneLinuxJsonString(json,"icon",icon,sizeof(icon));
    actions=strstr(json,"\"buttons\"");if(!actions)actions=strstr(json,"\"actions\"");
    if(actions&&(cursor=strchr(actions,'['))!=NULL){
        ++cursor;
        while(*cursor&&*cursor!=']'&&count<8){
            const char *begin=strchr(cursor,'{');const char *finish;
            char object[1024];size_t length;
            if(!begin)break;finish=strchr(begin,'}');if(!finish)break;
            length=(size_t)(finish-begin+1);if(length>=sizeof(object))length=sizeof(object)-1;
            memcpy(object,begin,length);object[length]='\\0';
            if(!SeleneLinuxJsonString(object,"action",action_keys[count],sizeof(action_keys[count])))
                (void)SeleneLinuxJsonString(object,"id",action_keys[count],sizeof(action_keys[count]));
            if(!SeleneLinuxJsonString(object,"title",action_labels[count],sizeof(action_labels[count])))
                (void)SeleneLinuxJsonString(object,"text",action_labels[count],sizeof(action_labels[count]));
            if(action_keys[count][0]&&action_labels[count][0])count++;
            cursor=finish+1;
        }
    }
    if(content_action[0]&&count<8){snprintf(action_keys[count],sizeof(action_keys[count]),"%s",content_action);snprintf(action_labels[count],sizeof(action_labels[count]),"Open");count++;}
    return SeleneLinuxSendNotification(id,title,body,timeout,action_keys,action_labels,count,priority,icon);
}
int SelenePlatformAndroidConsumeNotificationReply(char *out,size_t capacity){if(out&&capacity)out[0]='\0';return 0;}
int SelenePlatformAndroidConsumeNotificationAction(char *out,size_t capacity){
    size_t n;if(!out||!capacity)return 0;out[0]='\0';if(!s_linux_consumed_action[0])return 0;
    n=strlen(s_linux_consumed_action);if(n+1>capacity)return 0;memcpy(out,s_linux_consumed_action,n+1);s_linux_consumed_action[0]='\0';return 1;
}
int SelenePlatformAndroidCancelNotification(int id) {
    SeleneLinuxNotificationSlot *slot=SeleneLinuxFindNotification(id,0);int ok;if(!slot)return 0;
    if(slot->action_pid>0||slot->action_fd>=0)SeleneLinuxStopActionProcess(slot);
    ok=slot->daemon_id?SeleneLinuxCloseNotification(slot->daemon_id):1;
    if(ok)memset(slot,0,sizeof(*slot));return ok;
}
int SelenePlatformAndroidCancelAllNotifications(void) {
    int i,ok=1;for(i=0;i<SELENE_LINUX_NOTIFICATION_SLOTS;i++)if(s_linux_notifications[i].active){
        SeleneLinuxNotificationSlot *slot=&s_linux_notifications[i];
        if(slot->action_pid>0||slot->action_fd>=0)SeleneLinuxStopActionProcess(slot);
        if(slot->daemon_id&&!SeleneLinuxCloseNotification(slot->daemon_id))ok=0;
        memset(slot,0,sizeof(*slot));
    }return ok;
}
int SelenePlatformAndroidRequestNotificationPermission(void){return 1;}
int SelenePlatformAndroidHasNotificationPermission(void){return 1;}
float SelenePlatformAndroidGetAccelerometerX(void) { return 0.0f; }
float SelenePlatformAndroidGetAccelerometerY(void) { return 0.0f; }
float SelenePlatformAndroidGetAccelerometerZ(void) { return 0.0f; }
float SelenePlatformAndroidGetGyroscopeX(void) { return 0.0f; }
float SelenePlatformAndroidGetGyroscopeY(void) { return 0.0f; }
float SelenePlatformAndroidGetGyroscopeZ(void) { return 0.0f; }

int SelenePlatformTakeDroppedFile(char *out, size_t capacity)
{
    FilePathList dropped;
    size_t length;
    int result = -1;
    if (out == NULL || capacity == 0) return 0;
    out[0] = '\0';
    if (!IsFileDropped()) return -1;
    result = 0;
    dropped = LoadDroppedFiles();
    if (dropped.count > 0 && dropped.paths != NULL && dropped.paths[0] != NULL)
    {
        length = strlen(dropped.paths[0]);
        if (length + 1 <= capacity)
        {
            memcpy(out, dropped.paths[0], length + 1);
            result = 1;
        }
    }
    UnloadDroppedFiles(dropped);
    return result;
}

const char *SelenePlatformGetName(void)
{
    return "linux";
}

static const char *const s_platform_capabilities[] = {
    "android.notifications",
    "android.toast"
};

int SelenePlatformHasCapability(const char *capability)
{
    size_t i;
    if (capability == NULL) return 0;
    for (i = 0; i < sizeof(s_platform_capabilities) / sizeof(s_platform_capabilities[0]); ++i)
        if (strcmp(capability, s_platform_capabilities[i]) == 0) return 1;
    return 0;
}

const char *const *SelenePlatformGetCapabilities(size_t *count)
{
    if (count != NULL) *count = sizeof(s_platform_capabilities) / sizeof(s_platform_capabilities[0]);
    return s_platform_capabilities;
}


/* Desktop lifecycle events mirror the Android Core contract. */
static lua_State *s_desktop_lifecycle_L = NULL;
static int s_desktop_lifecycle_ready = 0;
static int s_desktop_last_width = 0;
static int s_desktop_last_height = 0;
static int s_desktop_last_focus = -1;

static void SeleneDesktopEmitEvent(const char *name, int has_size, int width, int height)
{
    lua_State *L = s_desktop_lifecycle_L;
    if (L == NULL) return;
    lua_getglobal(L, "emit_event");
    if (!lua_isfunction(L, -1)) { lua_pop(L, 1); return; }
    lua_pushstring(L, name);
    int nargs = 1;
    if (has_size) {
        lua_pushinteger(L, width);
        lua_pushinteger(L, height);
        nargs = 3;
    }
    if (lua_pcall(L, nargs, 0, 0) != LUA_OK) {
        TraceLog(LOG_WARNING, "event '%s': %s", name, lua_tostring(L, -1));
        lua_pop(L, 1);
    }
}

static void SeleneDesktopNotifyFocus(int focused)
{
    lua_State *L = s_desktop_lifecycle_L;
    if (L == NULL) return;
    lua_getglobal(L, "focus");
    if (lua_isfunction(L, -1)) {
        lua_pushboolean(L, focused != 0);
        if (lua_pcall(L, 1, 0, 0) != LUA_OK) {
            TraceLog(LOG_WARNING, "focus(): %s", lua_tostring(L, -1));
            lua_pop(L, 1);
        }
    } else lua_pop(L, 1);
    lua_getglobal(L, "emit_event");
    if (lua_isfunction(L, -1)) {
        lua_pushliteral(L, "focus");
        lua_pushboolean(L, focused != 0);
        if (lua_pcall(L, 2, 0, 0) != LUA_OK) {
            TraceLog(LOG_WARNING, "event 'focus': %s", lua_tostring(L, -1));
            lua_pop(L, 1);
        }
    } else lua_pop(L, 1);
    if (!focused) SeleneDesktopEmitEvent("blur", 0, 0, 0);
}

static void SeleneDesktopNotifyResize(int width, int height)
{
    lua_State *L = s_desktop_lifecycle_L;
    if (L == NULL || width <= 0 || height <= 0) return;
    lua_getglobal(L, "resize");
    if (lua_isfunction(L, -1)) {
        lua_pushinteger(L, width);
        lua_pushinteger(L, height);
        if (lua_pcall(L, 2, 0, 0) != LUA_OK) {
            TraceLog(LOG_WARNING, "resize(): %s", lua_tostring(L, -1));
            lua_pop(L, 1);
        }
    } else lua_pop(L, 1);
    SeleneDesktopEmitEvent("resize", 1, width, height);
}

static void SelenePlatformSetLuaIdentity(lua_State *L)
{
    if (L == NULL) return;

    lua_pushboolean(L, 0);
    lua_setglobal(L, "__selene_android");

    lua_pushliteral(L, "linux");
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
    s_desktop_lifecycle_L = L;
    s_desktop_lifecycle_ready = 0;
    s_desktop_last_focus = -1;
}

#include "../physfs_vfs.inc"

void SelenePlatformShutdown(void)
{
    (void)SelenePlatformAndroidCancelAllNotifications();
    s_desktop_lifecycle_L = NULL;
    s_desktop_lifecycle_ready = 0;
    s_desktop_last_focus = -1;
}

void SelenePlatformPump(void)
{
    int width, height, focused;
    SeleneLinuxPumpNotificationActions();
    if (s_desktop_lifecycle_L == NULL || !IsWindowReady()) return;
    width = GetScreenWidth();
    height = GetScreenHeight();
    focused = IsWindowFocused() ? 1 : 0;
    if (!s_desktop_lifecycle_ready) {
        s_desktop_last_width = width;
        s_desktop_last_height = height;
        s_desktop_last_focus = focused;
        s_desktop_lifecycle_ready = 1;
        return;
    }
    if (width > 0 && height > 0 &&
        (width != s_desktop_last_width || height != s_desktop_last_height)) {
        s_desktop_last_width = width;
        s_desktop_last_height = height;
        SeleneDesktopNotifyResize(width, height);
    }
    if (focused != s_desktop_last_focus) {
        s_desktop_last_focus = focused;
        SeleneDesktopNotifyFocus(focused);
    }
}


#if defined(__linux__) && !defined(__ANDROID__)
#include <limits.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
/* Switch the active desktop game without restarting the runtime. */
int SelenePlatformVFSSetDesktopGamePath(const char *path)
{
    char resolved[PATH_MAX];
    struct stat info;
    char *root;

    if (path == NULL || path[0] == '\0' ||
        realpath(path, resolved) == NULL ||
        stat(resolved, &info) != 0)
        return 0;

    root = resolved;
    if (S_ISREG(info.st_mode)) {
        char *slash = strrchr(resolved, '/');
        if (slash == NULL) return 0;
        *slash = '\0';
        root = resolved;
    } else if (!S_ISDIR(info.st_mode)) {
        return 0;
    }

    char main_file[PATH_MAX];
    if (snprintf(main_file, sizeof(main_file), "%s/main.lua", root) >= (int)sizeof(main_file) ||
        stat(main_file, &info) != 0 || !S_ISREG(info.st_mode))
        return 0;

    if (!PHYSFS_mount(root, "external", 0) &&
        strcmp(s_storage_paths[1], root) != 0)
        return 0;

    snprintf(s_storage_paths[1], sizeof(s_storage_paths[1]), "%s", root);
    s_game_root_storage = 1;
    s_game_root_valid = 1;
    s_game_root_dir[0] = '\0';
    svfs_linux_save_last_game(root);
    return 1;
}
#endif
