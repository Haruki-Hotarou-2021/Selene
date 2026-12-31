#include "../platform.h"
#include "physfs.h"
#include <stdint.h>

#include <stdio.h>
#include <stdarg.h>
#include <string.h>
#include <emscripten.h>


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
EM_JS(int, SeleneWebShowToast, (const char *text, int duration, int gravity, int background, int foreground), {
    if (typeof document === "undefined" || !document.body || !text) return 0;
    const message = UTF8ToString(text);
    if (!message) return 0;
    try {
        const old = document.getElementById("selene-toast");
        if (old) old.remove();
        const toast = document.createElement("div");
        toast.id = "selene-toast";
        toast.textContent = message;
        toast.setAttribute("role", "status");
        toast.setAttribute("aria-live", "polite");
        const cssColor = value => "#" + (value >>> 0).toString(16).padStart(8, "0").slice(-6);
        const bg = background ? cssColor(background) : "#323232";
        const fg = foreground ? cssColor(foreground) : "#ffffff";
        const position = gravity === 2 ? "top:24px;" :
            gravity === 1 ? "top:50%;margin-top:-24px;" : "bottom:24px;";
        toast.style.cssText = "position:fixed;z-index:2147483647;left:50%;transform:translateX(-50%);" +
            "max-width:min(90vw,560px);padding:12px 18px;border-radius:8px;box-shadow:0 3px 18px #0006;" +
            "font:14px sans-serif;white-space:pre-wrap;overflow-wrap:anywhere;pointer-events:none;" +
            "background:" + bg + ";color:" + fg + ";" + position;
        document.body.appendChild(toast);
        setTimeout(() => { if (toast.parentNode) toast.remove(); }, duration === 1 ? 3500 : 2000);
        return 1;
    } catch (error) { return 0; }
});

int SelenePlatformAndroidShowToast(const char *text, int duration, int gravity, int background, int foreground)
{
    return text ? SeleneWebShowToast(text, duration, gravity, background, foreground) : 0;
}

EM_JS(int, SeleneWebShowNotificationJson, (const char *json), {
    if (typeof Notification === "undefined" || Notification.permission !== "granted") return 0;
    let data;
    try { data = JSON.parse(UTF8ToString(json)); } catch (error) { return 0; }
    const id = String(data.id === undefined ? 1 : data.id);
    const title = typeof data.title === "string" && data.title.length ? data.title : "Selene";
    if (!globalThis.__seleneNotifications) globalThis.__seleneNotifications = {};
    if (!globalThis.__seleneNotificationRegistrations) globalThis.__seleneNotificationRegistrations = {};
    if (!globalThis.__seleneNotificationActions) globalThis.__seleneNotificationActions = [];
    if ("serviceWorker" in navigator && !globalThis.__seleneNotificationSWMessageHandler) {
        navigator.serviceWorker.addEventListener("message", event => {
            const message = event.data;
            if (message && message.source === "selene-notification-action")
                globalThis.__seleneNotificationActions.push(String(message.action || "open"));
        });
        globalThis.__seleneNotificationSWMessageHandler = true;
    }
    const options = { body: typeof data.text === "string" ? data.text : "", tag: id };
    if (data.icon) options.icon = data.icon;
    if (data.image) options.image = data.image;
    if (data.badge) options.badge = data.badge;
    if (data.lang) options.lang = data.lang;
    if (data.dir) options.dir = data.dir;
    if (data.silent !== undefined) options.silent = !!data.silent;
    if (data.renotify !== undefined) options.renotify = !!data.renotify;
    if (data.require_interaction !== undefined) options.requireInteraction = !!data.require_interaction;
    if (Array.isArray(data.vibrate)) options.vibrate = data.vibrate;
    if (data.timestamp !== undefined) options.timestamp = Number(data.timestamp);
    const payload = data.data && typeof data.data === "object" ? Object.assign({}, data.data) : {};
    payload.seleneContentAction = String(data.content_action || "open");
    payload.seleneOpenApp = data.open_app !== false;
    if (data.url) payload.seleneUrl = String(data.url);
    options.data = payload;
    const actions = Array.isArray(data.buttons) ? data.buttons : (Array.isArray(data.actions) ? data.actions : []);
    if (actions.length) {
        options.actions = actions.slice(0, 8).map((item, index) => {
            const action = item && typeof item === "object" ? item : {};
            const actionTitle = String(action.title || action.text || ("Action " + (index + 1)));
            const key = String(action.action || action.id || actionTitle);
            const result = { action: key, title: actionTitle };
            if (action.icon) result.icon = String(action.icon);
            return result;
        });
    }
    const fallback = () => {
        try {
            const notification = new Notification(title, options);
            globalThis.__seleneNotifications[id] = notification;
            notification.onclick = event => {
                event.preventDefault();
                globalThis.__seleneNotificationActions.push(String(data.content_action || "open"));
                if (data.open_app !== false && typeof window !== "undefined") window.focus();
            };
            notification.onclose = () => { delete globalThis.__seleneNotifications[id]; };
            notification.onerror = () => { delete globalThis.__seleneNotifications[id]; };
            return 1;
        } catch (error) { return 0; }
    };
    if ("serviceWorker" in navigator) {
        const workerUrl = typeof data.service_worker_url === "string" && data.service_worker_url
            ? data.service_worker_url : "/selene-notifications-sw.js";
        try {
            navigator.serviceWorker.register(workerUrl).then(registration => {
                globalThis.__seleneNotificationRegistrations[id] = registration;
                return registration.showNotification(title, options);
            }).catch(() => { fallback(); });
            return 1;
        } catch (error) { return fallback(); }
    }
    return fallback();
});
EM_JS(int, SeleneWebCancelNotification, (int id), {
    const key = String(id);
    let found = false;
    const notifications = globalThis.__seleneNotifications;
    if (notifications && notifications[key]) {
        notifications[key].close();
        delete notifications[key];
        found = true;
    }
    const registrations = globalThis.__seleneNotificationRegistrations;
    const registration = registrations && registrations[key];
    if (registration) {
        registration.getNotifications({ tag: key }).then(items => items.forEach(item => item.close())).catch(() => {});
        delete registrations[key];
        found = true;
    }
    return found ? 1 : 0;
});

EM_JS(int, SeleneWebCancelAllNotifications, (), {
    const notifications = globalThis.__seleneNotifications;
    if (notifications) {
        for (const key of Object.keys(notifications)) notifications[key].close();
        globalThis.__seleneNotifications = {};
    }
    const registrations = globalThis.__seleneNotificationRegistrations;
    if (registrations) {
        for (const key of Object.keys(registrations)) {
            const registration = registrations[key];
            if (registration) registration.getNotifications().then(items => items.forEach(item => item.close())).catch(() => {});
        }
        globalThis.__seleneNotificationRegistrations = {};
    }
    return 1;
});

EM_JS(int, SeleneWebRequestNotificationPermission, (), {
    if (typeof Notification === "undefined" || !Notification.requestPermission) return 0;
    if (Notification.permission === "granted") return 1;
    if (Notification.permission === "denied") return 0;
    try {
        Notification.requestPermission().then(permission => {
            globalThis.__seleneNotificationPermission = permission;
        }).catch(() => {});
        return 1;
    } catch (error) { return 0; }
});

EM_JS(int, SeleneWebHasNotificationPermission, (), {
    return typeof Notification !== "undefined" && Notification.permission === "granted" ? 1 : 0;
});

int SelenePlatformAndroidShowNotificationJson(const char *json)
{
    if (json == NULL) return 0;
    return SeleneWebShowNotificationJson(json);
}
int SelenePlatformAndroidCancelNotification(int id) { return SeleneWebCancelNotification(id); }
int SelenePlatformAndroidCancelAllNotifications(void) { return SeleneWebCancelAllNotifications(); }
int SelenePlatformAndroidRequestNotificationPermission(void) { return SeleneWebRequestNotificationPermission(); }
int SelenePlatformAndroidHasNotificationPermission(void) { return SeleneWebHasNotificationPermission(); }
int SelenePlatformAndroidConsumeNotificationReply(char *out, size_t capacity) { if (out && capacity) out[0]='\0'; return 0; }
EM_JS(int, SeleneWebConsumeNotificationAction, (char *out, int capacity), {
    if (!out || capacity <= 0) return 0;
    const queue = globalThis.__seleneNotificationActions || (globalThis.__seleneNotificationActions = []);
    if (queue.length === 0 && typeof window !== "undefined" && window.location) {
        try {
            const url = new URL(window.location.href);
            const pending = url.searchParams.get("selene_notification_action");
            if (pending !== null) {
                queue.push(pending);
                url.searchParams.delete("selene_notification_action");
                url.searchParams.delete("selene_notification_id");
                window.history.replaceState(window.history.state, "", url.toString());
            }
        } catch (error) {}
    }
    if (queue.length === 0) { stringToUTF8("", out, capacity); return 0; }
    const value = String(queue.shift());
    if (lengthBytesUTF8(value) + 1 > capacity) { queue.unshift(value); return 0; }
    stringToUTF8(value, out, capacity);
    return 1;
});
int SelenePlatformAndroidConsumeNotificationAction(char *out, size_t capacity) {
    return out && capacity ? SeleneWebConsumeNotificationAction(out, (int)capacity) : 0;
}
float SelenePlatformAndroidGetAccelerometerX(void) { return 0.0f; }
float SelenePlatformAndroidGetAccelerometerY(void) { return 0.0f; }
float SelenePlatformAndroidGetAccelerometerZ(void) { return 0.0f; }
float SelenePlatformAndroidGetGyroscopeX(void) { return 0.0f; }
float SelenePlatformAndroidGetGyroscopeY(void) { return 0.0f; }
float SelenePlatformAndroidGetGyroscopeZ(void) { return 0.0f; }
int SelenePlatformTakeDroppedFile(char *out, size_t capacity) { if (out && capacity) out[0]='\0'; return 0; }

const char *SelenePlatformGetName(void)
{
    return "web";
}

static const char *const s_platform_capabilities[] = {
    "android.notifications",
    "android.toast"
};

int SelenePlatformHasCapability(const char *capability)
{
    if (capability == NULL) return 0;
    return strcmp(capability, s_platform_capabilities[0]) == 0 ||
        strcmp(capability, s_platform_capabilities[1]) == 0;
}

const char *const *SelenePlatformGetCapabilities(size_t *count)
{
    if (count != NULL) *count = sizeof(s_platform_capabilities) / sizeof(s_platform_capabilities[0]);
    return s_platform_capabilities;
}

static void SelenePlatformSetLuaIdentity(lua_State *L)
{
    if (L == NULL) return;

    lua_pushboolean(L, 0);
    lua_setglobal(L, "__selene_android");

    lua_pushliteral(L, "web");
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

#include "../physfs_vfs.inc"

void SelenePlatformShutdown(void)
{
    /* This adapter has no persistent native lifecycle hooks to release. */
}

void SelenePlatformPump(void)
{
    /* Reserved for platform work that must run on the Core thread. */
}
