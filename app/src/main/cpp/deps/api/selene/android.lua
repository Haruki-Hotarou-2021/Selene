-- Selene Android API: orientation, notifications, toasts and keyboard.
local M = {}
local rm = require("raymob")
local ffi = require("ffi")

-- ActivityInfo orientation constants accepted by set_orientation().
M.ORIENTATION_PORTRAIT = 0
M.ORIENTATION_PORTRAIT_REVERSED = 1
M.ORIENTATION_LANDSCAPE = 2
M.ORIENTATION_LANDSCAPE_REVERSED = 3
M.ORIENTATION_SENSOR = 4
M.ORIENTATION_FULL_SENSOR = 5
M.ORIENTATION_USER = 6
M.ORIENTATION_LOCKED = 7
M.ORIENTATION_UNSPECIFIED = 8
M.ORIENTATION_BEHIND = 9
M.ORIENTATION_NOSENSOR = 10
M.ORIENTATION_SENSOR_LANDSCAPE = 11
M.ORIENTATION_SENSOR_PORTRAIT = 12
M.ORIENTATION_USER_LANDSCAPE = 13
M.ORIENTATION_USER_PORTRAIT = 14
M.ORIENTATION_FULL_USER = 15

function M.set_orientation(value)
    assert(type(value) == "number" and value % 1 == 0 and value >= 0 and value <= 15,
        "unsupported Android orientation")
    rm.RaymobSetScreenOrientation(value)
end
function M.get_orientation() return tonumber(rm.GetScreenOrientation()) end
function M.portrait() M.set_orientation(M.ORIENTATION_PORTRAIT) end
function M.portrait_reversed() M.set_orientation(M.ORIENTATION_PORTRAIT_REVERSED) end
function M.landscape() M.set_orientation(M.ORIENTATION_LANDSCAPE) end
function M.landscape_reversed() M.set_orientation(M.ORIENTATION_LANDSCAPE_REVERSED) end
function M.sensor() M.set_orientation(M.ORIENTATION_SENSOR) end
function M.full_sensor() M.set_orientation(M.ORIENTATION_FULL_SENSOR) end
function M.user_orientation() M.set_orientation(M.ORIENTATION_USER) end
function M.full_user() M.set_orientation(M.ORIENTATION_FULL_USER) end
function M.lock_orientation() M.set_orientation(M.ORIENTATION_LOCKED) end
function M.unlock_orientation() rm.RaymobUnlockOrientation() end

M.keyboard = {
    show = function() rm.ShowSoftKeyboard() end,
    hide = function() rm.HideSoftKeyboard() end,
    last_key_code = function() return tonumber(rm.GetLastSoftKeyCode()) end,
    last_key_label = function() return tonumber(rm.GetLastSoftKeyLabel()) end,
    last_unicode = function() return tonumber(rm.GetLastSoftKeyUnicode()) end,
    last_char = function() return rm.GetLastSoftKeyChar() end,
    clear = function() rm.ClearLastSoftKey() end
}

M.TOAST_SHORT, M.TOAST_LONG = 0, 1
M.TOAST_BOTTOM, M.TOAST_CENTER, M.TOAST_TOP = 0, 1, 2
M.NOTIFICATION_DEFAULT, M.NOTIFICATION_BIG_TEXT, M.NOTIFICATION_PROGRESS, M.NOTIFICATION_INBOX = 0, 1, 2, 3
M.NOTIFICATION_PRIORITY_MIN, M.NOTIFICATION_PRIORITY_LOW = -2, -1
M.NOTIFICATION_PRIORITY_DEFAULT, M.NOTIFICATION_PRIORITY_HIGH, M.NOTIFICATION_PRIORITY_MAX = 0, 1, 2
M.NOTIFICATION_IMPORTANCE_NONE, M.NOTIFICATION_IMPORTANCE_MIN = 0, 1
M.NOTIFICATION_IMPORTANCE_LOW, M.NOTIFICATION_IMPORTANCE_DEFAULT = 2, 3
M.NOTIFICATION_IMPORTANCE_HIGH, M.NOTIFICATION_IMPORTANCE_MAX = 4, 5

ffi.cdef[[
    void RaymobShowToast(const char*, int, int, int, int);
    void RaymobShowNotification(int, const char*, const char*, const char*, const char*,
        const char*, int, int, int, int, int, int);
    void RaymobCancelNotification(int);
    void RaymobCancelAllNotifications(void);
    bool RaymobRequestNotificationPermission(void);
    bool RaymobHasNotificationPermission(void);
]]

local function str(v) return v == nil and "" or tostring(v) end

function M.toast(text, options)
    options = options or {}
    assert(type(text) == "string", "toast text must be a string")
    ffi.C.RaymobShowToast(text, options.duration or M.TOAST_SHORT,
        options.gravity or M.TOAST_BOTTOM,
        options.background_color or 0xDD222222,
        options.text_color or 0xFFFFFFFF)
    return true
end

function M.notify(options)
    options = options or {}
    local flags = 0
    if options.ongoing then flags = flags + 1 end
    if options.auto_cancel ~= false then flags = flags + 2 end
    if options.sound then flags = flags + 4 end
    if options.vibrate then flags = flags + 8 end
    ffi.C.RaymobShowNotification(options.id or 1, str(options.channel_id or "selene_default"),
        str(options.channel_name or "Selene"), str(options.title), str(options.text),
        str(options.big_text or options.text), options.style or M.NOTIFICATION_DEFAULT,
        options.priority or M.NOTIFICATION_PRIORITY_DEFAULT,
        options.importance or M.NOTIFICATION_IMPORTANCE_DEFAULT, flags,
        options.progress or 0, options.max_progress or 0)
    return true
end
function M.notify_big_text(options)
    options = options or {}; options.style = M.NOTIFICATION_BIG_TEXT
    return M.notify(options)
end
function M.notify_inbox(options)
    options = options or {}; options.style = M.NOTIFICATION_INBOX
    return M.notify(options)
end
function M.notify_progress(options)
    options = options or {}; options.style = M.NOTIFICATION_PROGRESS
    return M.notify(options)
end
function M.cancel_notification(id) ffi.C.RaymobCancelNotification(id or 1); return true end
function M.cancel_all_notifications() ffi.C.RaymobCancelAllNotifications(); return true end
function M.request_notification_permission() return ffi.C.RaymobRequestNotificationPermission() end
function M.has_notification_permission() return ffi.C.RaymobHasNotificationPermission() end

return M
