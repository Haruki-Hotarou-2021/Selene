#include "../platform.h"
#include "physfs.h"
#include "raylib.h"
#include <stdint.h>

#include <stdio.h>
#include <stdarg.h>
#include <string.h>
#define NOGDI
#define CloseWindow SeleneWin32CloseWindow
#define ShowCursor SeleneWin32ShowCursor
#include <windows.h>
#undef ShowCursor
#undef CloseWindow
#undef NOGDI
#include <shellapi.h>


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
int SelenePlatformAndroidGetStartupGameAlias(char *out, size_t capacity) { if (out && capacity) out[0]='\0'; return -1; }
int SelenePlatformAndroidExitApplication(int clear_startup_game) { (void)clear_startup_game; return 0; }
int SelenePlatformAndroidShowSoftKeyboard(void) { return 0; }
int SelenePlatformAndroidHideSoftKeyboard(void) { return 0; }
int SelenePlatformAndroidGetLastSoftKeyCode(void) { return 0; }
int SelenePlatformAndroidGetLastSoftKeyLabel(void) { return 0; }
int SelenePlatformAndroidGetLastSoftKeyUnicode(void) { return 0; }
int SelenePlatformAndroidClearLastSoftKey(void) { return 0; }
#define SELENE_WIN_NOTIFICATION_SLOTS 64
typedef struct SeleneWinNotificationSlot { int id; NOTIFYICONDATAW data; int active; int action_count; char actions[8][256]; WCHAR labels[8][128]; } SeleneWinNotificationSlot;
static char s_win_consumed_action[256];
static HWND s_win_hook_hwnd = NULL;
static WNDPROC s_win_original_proc = NULL;
#define SELENE_WIN_NOTIFY_MESSAGE (WM_APP + 0x531)
static SeleneWinNotificationSlot s_win_notifications[SELENE_WIN_NOTIFICATION_SLOTS];
static int SeleneWinUtf8(const char *src, WCHAR *dst, int cap) {
    if (!dst || cap <= 0) return 0; dst[0] = L'\0';
    if (!src || !src[0]) return 1;
    return MultiByteToWideChar(CP_UTF8, 0, src, -1, dst, cap) > 0;
}
static int SeleneWinJsonString(const char *json, const char *key, char *out, size_t cap) {
    char pattern[96]; const char *p; size_t n = 0;
    if (!json || !key || !out || !cap || snprintf(pattern,sizeof(pattern),"\"%s\"",key)>=(int)sizeof(pattern)) return 0;
    out[0]='\0'; p=strstr(json,pattern); if(!p)return 0; p+=strlen(pattern);
    while(*p==' '||*p=='\t'||*p=='\r'||*p=='\n')++p; if(*p++!=':')return 0;
    while(*p==' '||*p=='\t'||*p=='\r'||*p=='\n')++p; if(*p++!='"')return 0;
    while(*p&&*p!='"') { unsigned char c=(unsigned char)*p++; if(c=='\\') { c=(unsigned char)*p++; if(!c)return 0; if(c=='n')c='\n';else if(c=='r')c='\r';else if(c=='t')c='\t';else if(c=='u'){int i;for(i=0;i<4&&*p;i++)++p;c='?';} } if(n+1>=cap)return 0; out[n++]=(char)c; }
    if(*p!='"')return 0; out[n]='\0'; return 1;
}
static int SeleneWinJsonInt(const char *json,const char *key,int fallback) {
    char pattern[96]; const char *p; char *end; long v;
    if(!json||snprintf(pattern,sizeof(pattern),"\"%s\"",key)>=(int)sizeof(pattern))return fallback;
    p=strstr(json,pattern);if(!p)return fallback;p+=strlen(pattern);
    while(*p==' '||*p=='\t'||*p=='\r'||*p=='\n')++p;if(*p++!=':')return fallback;
    while(*p==' '||*p=='\t'||*p=='\r'||*p=='\n')++p;v=strtol(p,&end,10);
    return end==p||v<=0||v>2147483647L?fallback:(int)v;
}
static SeleneWinNotificationSlot *SeleneWinFindSlot(int id,int create);
static LRESULT CALLBACK SeleneWinNotificationProc(HWND hwnd,UINT message,WPARAM wparam,LPARAM lparam) {
    if(message==SELENE_WIN_NOTIFY_MESSAGE &&
       (LOWORD(lparam)==NIN_BALLOONUSERCLICK || HIWORD(wparam)==NIN_BALLOONUSERCLICK)) {
        /* NOTIFYICON_VERSION_4 stores the event in LOWORD(lParam); legacy shells use lParam directly. */
        SeleneWinNotificationSlot *slot=SeleneWinFindSlot((int)LOWORD(wparam),0);
        if(slot && slot->action_count>0) {
            int selected=1;
            if(slot->action_count>1) {
                HMENU menu=CreatePopupMenu();POINT point;
                if(menu) {
                    int i;
                    for(i=0;i<slot->action_count;i++)AppendMenuW(menu,MF_STRING,(UINT_PTR)(i+1),slot->labels[i]);
                    if(GetCursorPos(&point)) {
                        SetForegroundWindow(hwnd);
                        selected=(int)TrackPopupMenu(menu,TPM_RETURNCMD|TPM_NONOTIFY|TPM_RIGHTBUTTON,point.x,point.y,0,hwnd,NULL);
                    } else selected=0;
                    PostMessageW(hwnd,WM_NULL,0,0);
                    DestroyMenu(menu);
                } else selected=0;
            }
            if(selected>0&&selected<=slot->action_count)
                lstrcpynA(s_win_consumed_action,slot->actions[selected-1],sizeof(s_win_consumed_action));
        }
    }
    return s_win_original_proc ? CallWindowProcW(s_win_original_proc,hwnd,message,wparam,lparam) : DefWindowProcW(hwnd,message,wparam,lparam);
}
static void SeleneWinInstallNotificationHook(void) {
    HWND hwnd=(HWND)GetWindowHandle();
    if(!hwnd || !IsWindow(hwnd) || hwnd==s_win_hook_hwnd) return;
    if(s_win_hook_hwnd && s_win_original_proc) SetWindowLongPtrW(s_win_hook_hwnd,GWLP_WNDPROC,(LONG_PTR)s_win_original_proc);
    SetLastError(0);
    s_win_original_proc=(WNDPROC)SetWindowLongPtrW(hwnd,GWLP_WNDPROC,(LONG_PTR)SeleneWinNotificationProc);
    if(s_win_original_proc || GetLastError()==0) s_win_hook_hwnd=hwnd;
}
static SeleneWinNotificationSlot *SeleneWinFindSlot(int id,int create) {
    int i,free_slot=-1;
    for(i=0;i<SELENE_WIN_NOTIFICATION_SLOTS;i++){if(s_win_notifications[i].active&&s_win_notifications[i].id==id)return &s_win_notifications[i];if(!s_win_notifications[i].active&&free_slot<0)free_slot=i;}
    return create&&free_slot>=0?&s_win_notifications[free_slot]:NULL;
}
static int SeleneWinShowBalloon(int id,const char *title,const char *body,DWORD flags,UINT timeout_ms) {
    HWND hwnd=(HWND)GetWindowHandle(); SeleneWinNotificationSlot *slot; NOTIFYICONDATAW data;
    if(!hwnd||!IsWindow(hwnd))return 0;
    if(id<=0)id=1;
    slot=SeleneWinFindSlot(id,1);
    if(!slot)return 0;
    ZeroMemory(&data,sizeof(data));
    data.cbSize=sizeof(data);
    data.hWnd=hwnd;
    data.uID=(UINT)id;
    data.hIcon=LoadIconW(NULL,MAKEINTRESOURCEW(32512));
    if(!SeleneWinUtf8(title&&title[0]?title:"Selene",data.szInfoTitle,ARRAYSIZE(data.szInfoTitle))||
       !SeleneWinUtf8(body?body:"",data.szInfo,ARRAYSIZE(data.szInfo)))return 0;
    data.dwInfoFlags=flags;
    data.uTimeout=timeout_ms;
    if(!slot->active) {
        data.uFlags=NIF_ICON|NIF_TIP|NIF_MESSAGE;
        data.uCallbackMessage=SELENE_WIN_NOTIFY_MESSAGE;
        lstrcpynW(data.szTip,L"Selene",ARRAYSIZE(data.szTip));
        if(!Shell_NotifyIconW(NIM_ADD,&data))return 0;
        data.uVersion=NOTIFYICON_VERSION_4;
        (void)Shell_NotifyIconW(NIM_SETVERSION,&data);
    }
    data.uFlags=NIF_INFO;
    if(!Shell_NotifyIconW(NIM_MODIFY,&data)) {
        if(!slot->active)(void)Shell_NotifyIconW(NIM_DELETE,&data);
        return 0;
    }
    slot->id=id;
    slot->data=data;
    slot->active=1;
    return 1;
}
int SelenePlatformAndroidShowToast(const char *text,int duration,int gravity,int background,int foreground) {
    (void)duration;(void)gravity;(void)background;(void)foreground;
    return text&&text[0]?SeleneWinShowBalloon(1,"Selene",text,NIIF_INFO,duration==1?10000u:5000u):0;
}
int SelenePlatformAndroidShowNotificationJson(const char *json) {
    char title[512]="Selene",body[2048]="",content_action[256]="";int id,count=0;
    const char *actions,*cursor;
    if(!json)return 0;(void)SeleneWinJsonString(json,"title",title,sizeof(title));(void)SeleneWinJsonString(json,"text",body,sizeof(body));
    id=SeleneWinJsonInt(json,"id",1);
    { int priority=SeleneWinJsonInt(json,"priority",0); DWORD flags=priority>=2?NIIF_ERROR:(priority>=1?NIIF_WARNING:NIIF_INFO);
      if(!SeleneWinShowBalloon(id,title,body,flags,(UINT)SeleneWinJsonInt(json,"timeout_after",5000)))return 0; }
    { SeleneWinNotificationSlot *slot=SeleneWinFindSlot(id,0);
      if(slot) {
        slot->action_count=0;
        actions=strstr(json,"\"buttons\"");if(!actions)actions=strstr(json,"\"actions\"");
        if(actions&&(cursor=strchr(actions,'['))!=NULL) {
            ++cursor;
            while(*cursor&&*cursor!=']'&&count<8) {
                const char *begin=strchr(cursor,'{'),*finish;char object[1024];size_t length;
                if(!begin)break;finish=strchr(begin,'}');if(!finish)break;
                length=(size_t)(finish-begin+1);if(length>=sizeof(object))length=sizeof(object)-1;
                memcpy(object,begin,length);object[length]='\0';
                if(!SeleneWinJsonString(object,"action",slot->actions[count],sizeof(slot->actions[count])))
                    (void)SeleneWinJsonString(object,"id",slot->actions[count],sizeof(slot->actions[count]));
                { char label[256]="";WCHAR wide[128];
                  if(!SeleneWinJsonString(object,"title",label,sizeof(label)))
                      (void)SeleneWinJsonString(object,"text",label,sizeof(label));
                  if(slot->actions[count][0]&&label[0]&&SeleneWinUtf8(label,wide,ARRAYSIZE(wide))) {
                      lstrcpynW(slot->labels[count],wide,ARRAYSIZE(slot->labels[count]));count++;
                  }
                }
                cursor=finish+1;
            }
        }
        if(count<8&&SeleneWinJsonString(json,"content_action",content_action,sizeof(content_action))&&content_action[0]) {
            lstrcpynA(slot->actions[count],content_action,sizeof(slot->actions[count]));
            lstrcpynW(slot->labels[count],L"Open",ARRAYSIZE(slot->labels[count]));
            count++;
        }
        slot->action_count=count;
      }
    }
    return 1;
}
int SelenePlatformAndroidCancelNotification(int id) {
    SeleneWinNotificationSlot *slot=SeleneWinFindSlot(id,0);if(!slot)return 0;
    if(!Shell_NotifyIconW(NIM_DELETE,&slot->data))return 0;ZeroMemory(slot,sizeof(*slot));return 1;
}
int SelenePlatformAndroidCancelAllNotifications(void) {
    int i,ok=1;for(i=0;i<SELENE_WIN_NOTIFICATION_SLOTS;i++)if(s_win_notifications[i].active){if(!Shell_NotifyIconW(NIM_DELETE,&s_win_notifications[i].data))ok=0;ZeroMemory(&s_win_notifications[i],sizeof(s_win_notifications[i]));}return ok;
}
int SelenePlatformAndroidRequestNotificationPermission(void){return 1;}
int SelenePlatformAndroidHasNotificationPermission(void){return 1;}
int SelenePlatformAndroidConsumeNotificationReply(char *out,size_t cap){if(out&&cap)out[0]='\0';return 0;}
int SelenePlatformAndroidConsumeNotificationAction(char *out,size_t cap){
    size_t n;if(!out||!cap)return 0;out[0]='\0';if(!s_win_consumed_action[0])return 0;
    n=strlen(s_win_consumed_action);if(n+1>cap)return 0;memcpy(out,s_win_consumed_action,n+1);s_win_consumed_action[0]='\0';return 1;
}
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
    return "windows";
}

static const char *const s_platform_capabilities[] = { "android.notifications", "android.toast" };
int SelenePlatformHasCapability(const char *capability)
{
    size_t i; if (capability == NULL) return 0;
    for (i=0;i<sizeof(s_platform_capabilities)/sizeof(s_platform_capabilities[0]);++i)
        if (strcmp(capability,s_platform_capabilities[i])==0) return 1;
    return 0;
}
const char *const *SelenePlatformGetCapabilities(size_t *count)
{
    if (count) *count=sizeof(s_platform_capabilities)/sizeof(s_platform_capabilities[0]);
    return s_platform_capabilities;
}


/* Desktop lifecycle events mirror the Android Core contract. */
static lua_State *s_desktop_lifecycle_L = NULL;
static int s_desktop_lifecycle_ready = 0;
static int s_desktop_last_width = 0;
static int s_desktop_last_height = 0;
static int s_desktop_last_focus = -1;
static int s_desktop_last_orientation = -1;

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
    s_desktop_lifecycle_L = L;
    s_desktop_lifecycle_ready = 0;
    s_desktop_last_focus = -1;
    s_desktop_last_orientation = -1;
}

#include "../physfs_vfs.inc"

void SelenePlatformShutdown(void)
{
    (void)SelenePlatformAndroidCancelAllNotifications();
    if(s_win_hook_hwnd&&s_win_original_proc)SetWindowLongPtrW(s_win_hook_hwnd,GWLP_WNDPROC,(LONG_PTR)s_win_original_proc);
    s_win_hook_hwnd=NULL;s_win_original_proc=NULL;s_win_consumed_action[0]='\0';
    s_desktop_lifecycle_L = NULL;
    s_desktop_lifecycle_ready = 0;
    s_desktop_last_focus = -1;
    s_desktop_last_orientation = -1;
}

void SelenePlatformPump(void)
{
    int width, height, focused;
    if(IsWindowReady())SeleneWinInstallNotificationHook();
    if (s_desktop_lifecycle_L == NULL || !IsWindowReady()) return;
    width = GetScreenWidth();
    height = GetScreenHeight();
    focused = IsWindowFocused() ? 1 : 0;
    if (!s_desktop_lifecycle_ready) {
        s_desktop_last_width = width;
        s_desktop_last_height = height;
        s_desktop_last_focus = focused;
        s_desktop_last_orientation = width >= height ? 1 : 0;
        s_desktop_lifecycle_ready = 1;
        return;
    }
    if (width > 0 && height > 0 &&
        (width != s_desktop_last_width || height != s_desktop_last_height)) {
        s_desktop_last_width = width;
        s_desktop_last_height = height;
        SeleneDesktopNotifyResize(width, height);
        int orientation = width >= height ? 1 : 0;
        if (s_desktop_last_orientation >= 0 && orientation != s_desktop_last_orientation) {
            lua_State *L = s_desktop_lifecycle_L;
            lua_getglobal(L, "emit_event");
            if (lua_isfunction(L, -1)) {
                lua_pushliteral(L, "orientation");
                lua_pushstring(L, orientation ? "landscape" : "portrait");
                lua_pushinteger(L, width);
                lua_pushinteger(L, height);
                if (lua_pcall(L, 4, 0, 0) != LUA_OK) {
                    TraceLog(LOG_WARNING, "event 'orientation': %s", lua_tostring(L, -1));
                    lua_pop(L, 1);
                }
            } else lua_pop(L, 1);
        }
        s_desktop_last_orientation = orientation;
    }
    if (focused != s_desktop_last_focus) {
        s_desktop_last_focus = focused;
        SeleneDesktopNotifyFocus(focused);
    }
}
