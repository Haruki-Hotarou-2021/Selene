-- Android platform API exposed directly through selene/sel/rl and globals.
local M = {}
local ffi = require("ffi")
local core = require("selene.core")

ffi.cdef[[
    int SeleneAndroidSetScreenOrientation(int);
    int SeleneSafMountCount(void);
    int SeleneSafSetStartupGameAlias(const char*);
    int SeleneSafGetStartupGameAlias(char*, size_t);
    int SeleneAndroidExitApplication(int);
    void SeleneAndroidSensorsInitialize(void);
    void SeleneAndroidSensorEnable(int sensor);
    void SeleneAndroidSensorDisable(int sensor);
    bool SeleneAndroidSensorIsAvailable(int sensor);
    Vector3 SeleneAndroidGetAccelerometerAxis(void);
    Vector3 SeleneAndroidGetGyroscopeAxis(void);

    int SeleneAndroidGetScreenOrientation(void);
    int SeleneAndroidGetRequestedScreenOrientation(void);
    int SeleneAndroidShowSoftKeyboard(void);
    int SeleneAndroidHideSoftKeyboard(void);
    int SeleneAndroidGetLastSoftKeyCode(void);
    int SeleneAndroidGetLastSoftKeyLabel(void);
    int SeleneAndroidGetLastSoftKeyUnicode(void);
    int SeleneAndroidClearLastSoftKey(void);
    int SeleneAndroidShowToast(const char*, int, int, int, int);
    int SeleneAndroidShowNotificationJson(const char*);
    int SeleneAndroidCancelNotification(int);
    int SeleneAndroidCancelAllNotifications(void);
    int SeleneAndroidRequestNotificationPermission(void);
    int SeleneAndroidHasNotificationPermission(void);
    const char *SeleneAndroidConsumeNotificationAction(void);
    const char *SeleneAndroidConsumeNotificationReply(void);
]]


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

M.SENSOR_ACCELEROMETER = 0
M.SENSOR_GYROSCOPE = 1

function M.isAvailable()
    local ok = pcall(function() return core.SeleneCoreAndroidGetOrientation() end)
    return ok
end
M.isAndroid = M.isAvailable
function M.getSafMountCount()
    local ok, count = pcall(function() return core.SeleneCoreAndroidGetSafMountCount() end)
    return ok and tonumber(count) or 0
end

-- Defines the game to be opened on the next application launch.
-- This is independent from persisted SAF permissions/mounts.
function M.setStartupGameAlias(alias)
    assert(alias == nil or type(alias) == "string", "startup game alias must be a string or nil")
    return core.SeleneCoreAndroidSetStartupGameAlias(alias or "") ~= 0
end
M.set_startup_game_alias = M.setStartupGameAlias

-- Returns the SAF alias selected for automatic startup, or nil when none is
-- stored. A nil result is distinct from an empty selection and lets bootstrap
-- avoid clearing preferences when the Java bridge is temporarily unavailable.
function M.getStartupGameAlias()
    local buffer = ffi.new("char[256]")
    local ok, result = pcall(function()
        return core.SeleneCoreAndroidGetStartupGameAlias(buffer, 256)
    end)
    if not ok or result == 0 then return nil end
    local alias = ffi.string(buffer)
    return alias ~= "" and alias or nil
end
M.get_startup_game_alias = M.getStartupGameAlias

-- Finish the Android Activity cleanly. clearStartupGame is used only by
-- the NoGame screen; the in-game exit dialog preserves the selected game.
function M.exitApplication(clearStartupGame)
    return core.SeleneCoreAndroidExitApplication(clearStartupGame == true and 1 or 0) ~= 0
end
M.exit_application = M.exitApplication

function M.initializeSensors() core.SeleneCoreAndroidSensorsInitialize() end
function M.enableSensor(sensor) core.SeleneCoreAndroidSensorEnable(sensor) end
function M.disableSensor(sensor) core.SeleneCoreAndroidSensorDisable(sensor) end
function M.isSensorAvailable(sensor) return core.SeleneCoreAndroidSensorIsAvailable(sensor) ~= 0 end
function M.getAccelerometer()
    local x, y, z = ffi.new("float[1]"), ffi.new("float[1]"), ffi.new("float[1]")
    core.SeleneCoreAndroidGetAccelerometer(x, y, z)
    return { x = tonumber(x[0]), y = tonumber(y[0]), z = tonumber(z[0]) }
end
function M.getGyroscope()
    local x, y, z = ffi.new("float[1]"), ffi.new("float[1]"), ffi.new("float[1]")
    core.SeleneCoreAndroidGetGyroscope(x, y, z)
    return { x = tonumber(x[0]), y = tonumber(y[0]), z = tonumber(z[0]) }
end
M.initialize_sensors = M.initializeSensors
M.enable_sensor = M.enableSensor
M.disable_sensor = M.disableSensor
M.is_sensor_available = M.isSensorAvailable
M.get_accelerometer = M.getAccelerometer
M.get_gyroscope = M.getGyroscope

local orientations = {
    portrait=0, portrait_reversed=1, reverse_portrait=1, portrait_reverse=1,
    landscape=2, landscape_reversed=3, reverse_landscape=3, landscape_reverse=3,
    sensor=4, full_sensor=5, user=6, locked=7,
    unspecified=8, behind=9, nosensor=10, no_sensor=10,
    sensor_landscape=11, sensor_portrait=12,
    user_landscape=13, user_portrait=14, full_user=15
}
function M.setOrientation(value)
    local kind = type(value)
    if kind == "string" then
        local numeric = tonumber(value)
        if numeric ~= nil then
            value = numeric
        else
            local name = value:gsub("(%l)(%u)", "%1_%2"):lower():gsub("[%s%-]+", "_")
            name = name:gsub("^screen_orientation_", "")
            value = orientations[name]
        end
    end
    assert(type(value) == "number" and value == math.floor(value)
        and value >= 0 and value <= 15, "invalid Android orientation: " .. tostring(value))
    core.SeleneCoreAndroidSetOrientation(value)
    -- O Launcher usa este hook para manter a orientação isolada por cena.
    -- O valor é registrado somente depois que a solicitação nativa foi feita.
    local on_changed = rawget(M, "_onOrientationChanged")
    if type(on_changed) == "function" then on_changed(value) end
end
M.set_orientation = M.setOrientation

-- Define a orientação padrão do contexto atual (main.lua ou jogo).
-- Diferente de getOrientation(), este valor representa o modo solicitado
-- à Activity, não a rotação física atual do dispositivo.
function M.setDefaultOrientation(value)
    M.setOrientation(value)
    local numeric = value
    if type(numeric) == "string" then
        local parsed = tonumber(numeric)
        if parsed ~= nil then
            numeric = parsed
        else
            local name = numeric:gsub("(%l)(%u)", "%1_%2"):lower():gsub("[%s%-]+", "_")
            name = name:gsub("^screen_orientation_", "")
            numeric = orientations[name]
        end
    end
    local on_default_changed = rawget(M, "_onDefaultOrientationChanged")
    if type(on_default_changed) == "function" then on_default_changed(numeric) end
    return numeric
end
M.set_default_orientation = M.setDefaultOrientation

function M.getDefaultOrientation()
    local on_default_get = rawget(M, "_onGetDefaultOrientation")
    if type(on_default_get) == "function" then return on_default_get() end
    return nil
end
M.get_default_orientation = M.getDefaultOrientation

function M.getOrientation() return tonumber(core.SeleneCoreAndroidGetOrientation()) end
M.get_orientation = M.getOrientation

-- Retorna o modo solicitado à Activity (enum Selene 0..15), distinto da
-- rotação física do display retornada por getOrientation().
function M.getRequestedOrientation()
    local ok, value = pcall(function()
        return tonumber(core.SeleneCoreAndroidGetRequestedOrientation())
    end)
    return ok and value or nil
end
M.get_requested_orientation = M.getRequestedOrientation
function M.unlockOrientation() return M.setOrientation(M.ORIENTATION_FULL_SENSOR) end
M.unlock_orientation = M.unlockOrientation
function M.portrait() M.setOrientation("portrait") end
function M.portraitReversed() M.setOrientation("portrait_reversed") end
function M.landscape() M.setOrientation("landscape") end
function M.landscapeReversed() M.setOrientation("landscape_reversed") end
function M.sensorOrientation() M.setOrientation("sensor") end
function M.fullSensor() M.setOrientation("full_sensor") end
function M.userOrientation() M.setOrientation("user") end
function M.fullUser() M.setOrientation("full_user") end
function M.lockOrientation() M.setOrientation("locked") end

-- Keyboard helpers are flat functions; no keyboard subtable is exported.
function M.showSoftKeyboard() core.SeleneCoreAndroidShowSoftKeyboard() end
function M.hideSoftKeyboard() core.SeleneCoreAndroidHideSoftKeyboard() end
function M.getLastSoftKeyCode() return tonumber(core.SeleneCoreAndroidGetLastSoftKeyCode()) end
function M.getLastSoftKeyLabel() return tonumber(core.SeleneCoreAndroidGetLastSoftKeyLabel()) end
function M.getLastSoftKeyUnicode() return tonumber(core.SeleneCoreAndroidGetLastSoftKeyUnicode()) end
function M.getLastSoftKeyChar()
    local code = M.getLastSoftKeyCode()
    if code == 66 then return "\n" end
    if code == 67 then return "\b" end
    if not code or code == 0 then return "" end
    local unicode = M.getLastSoftKeyUnicode()
    if not unicode or unicode <= 0 or unicode > 0x10FFFF
        or (unicode >= 0xD800 and unicode <= 0xDFFF) then return "" end
    -- Android soft-key events provide Unicode code points, not necessarily
    -- single-byte characters. Return valid UTF-8 for names and chat messages.
    if unicode <= 0x7F then
        return string.char(unicode)
    elseif unicode <= 0x7FF then
        return string.char(
            0xC0 + math.floor(unicode / 0x40),
            0x80 + (unicode % 0x40)
        )
    elseif unicode <= 0xFFFF then
        return string.char(
            0xE0 + math.floor(unicode / 0x1000),
            0x80 + (math.floor(unicode / 0x40) % 0x40),
            0x80 + (unicode % 0x40)
        )
    end
    return string.char(
        0xF0 + math.floor(unicode / 0x40000),
        0x80 + (math.floor(unicode / 0x1000) % 0x40),
        0x80 + (math.floor(unicode / 0x40) % 0x40),
        0x80 + (unicode % 0x40)
    )
end
function M.clearLastSoftKey() core.SeleneCoreAndroidClearLastSoftKey() end

M.TOAST_SHORT, M.TOAST_LONG = 0, 1
M.TOAST_BOTTOM, M.TOAST_CENTER, M.TOAST_TOP = 0, 1, 2
M.NOTIFICATION_DEFAULT, M.NOTIFICATION_BIG_TEXT = 0, 1
M.NOTIFICATION_PROGRESS, M.NOTIFICATION_INBOX = 2, 3
M.NOTIFICATION_BIG_PICTURE, M.NOTIFICATION_MESSAGING = 4, 5
M.NOTIFICATION_PRIORITY_MIN, M.NOTIFICATION_PRIORITY_LOW = -2, -1
M.NOTIFICATION_PRIORITY_DEFAULT, M.NOTIFICATION_PRIORITY_HIGH, M.NOTIFICATION_PRIORITY_MAX = 0, 1, 2
M.NOTIFICATION_IMPORTANCE_NONE, M.NOTIFICATION_IMPORTANCE_MIN = 0, 1
M.NOTIFICATION_IMPORTANCE_LOW, M.NOTIFICATION_IMPORTANCE_DEFAULT = 2, 3
M.NOTIFICATION_IMPORTANCE_HIGH, M.NOTIFICATION_IMPORTANCE_MAX = 4, 5

local function json_string(s)
    return '"' .. tostring(s):gsub('[%z\1-\31\\"]', function(c)
        local map = {['"']='\\"', ['\\']='\\\\', ['\b']='\\b',
            ['\f']='\\f', ['\n']='\\n', ['\r']='\\r', ['\t']='\\t'}
        return map[c] or string.format("\\u%04x", c:byte())
    end) .. '"'
end
local function encode(v, seen)
    local t = type(v)
    if v == nil then return "null"
    elseif t == "string" then return json_string(v)
    elseif t == "boolean" then return v and "true" or "false"
    elseif t == "number" then
        assert(v == v and v ~= math.huge and v ~= -math.huge, "JSON cannot encode NaN/Infinity")
        return tostring(v)
    elseif t == "table" then
        assert(not seen[v], "cyclic notification options")
        seen[v] = true
        local array, count, max = true, 0, 0
        for k in pairs(v) do
            if type(k) ~= "number" or k < 1 or k ~= math.floor(k) then array = false
            else count = count + 1; if k > max then max = k end end
        end
        if array and count == max then
            local out = {}; for i=1,max do out[i] = encode(v[i], seen) end
            seen[v] = nil; return "[" .. table.concat(out, ",") .. "]"
        end
        local out = {}
        for k,val in pairs(v) do
            assert(type(k) == "string", "JSON object keys must be strings")
            out[#out+1] = json_string(k) .. ":" .. encode(val, seen)
        end
        seen[v] = nil
        return "{" .. table.concat(out, ",") .. "}"
    end
    error("unsupported JSON value: " .. t)
end

function M.toast(text, options)
    options = options or {}
    assert(type(text) == "string", "toast text must be a string")
    core.SeleneCoreAndroidShowToast(text, options.duration or M.TOAST_SHORT,
        options.gravity or M.TOAST_BOTTOM, options.background_color or 0xDD222222,
        options.text_color or 0xFFFFFFFF)
    return true
end
function M.notify(options)
    assert(type(options) == "table", "notify expects an options table")
    core.SeleneCoreAndroidShowNotificationJson(encode(options, {}))
    return true
end
function M.notifyBigText(options) options=options or {}; options.style=M.NOTIFICATION_BIG_TEXT; return M.notify(options) end
function M.notifyBigPicture(options) options=options or {}; options.style=M.NOTIFICATION_BIG_PICTURE; return M.notify(options) end
function M.notifyInbox(options) options=options or {}; options.style=M.NOTIFICATION_INBOX; return M.notify(options) end
function M.notifyProgress(options) options=options or {}; options.style=M.NOTIFICATION_PROGRESS; return M.notify(options) end
function M.cancelNotification(id) core.SeleneCoreAndroidCancelNotification(id or 1); return true end
function M.cancelAllNotifications() core.SeleneCoreAndroidCancelAllNotifications(); return true end
function M.requestNotificationPermission() return core.SeleneCoreAndroidRequestNotificationPermission() end
function M.hasNotificationPermission() return core.SeleneCoreAndroidHasNotificationPermission() end
function M.getNotificationReply()
    local buffer = ffi.new("char[4096]")
    local ok = core.SeleneCoreAndroidConsumeNotificationReply(buffer, 4096)
    return ok ~= 0 and ffi.string(buffer) or nil
end
function M.getNotificationAction()
    local buffer = ffi.new("char[4096]")
    local ok = core.SeleneCoreAndroidConsumeNotificationAction(buffer, 4096)
    return ok ~= 0 and ffi.string(buffer) or nil
end

-- snake_case aliases remain available, without nested namespaces.
M.notify_big_text=M.notifyBigText
M.notify_big_picture=M.notifyBigPicture
M.notify_inbox=M.notifyInbox
M.notify_progress=M.notifyProgress
M.cancel_notification=M.cancelNotification
M.cancel_all_notifications=M.cancelAllNotifications
M.request_notification_permission=M.requestNotificationPermission
M.has_notification_permission=M.hasNotificationPermission
M.get_notification_action=M.getNotificationAction
M.get_notification_reply=M.getNotificationReply
M.show_soft_keyboard=M.showSoftKeyboard
M.hide_soft_keyboard=M.hideSoftKeyboard
M.get_last_soft_key_code=M.getLastSoftKeyCode
M.get_last_soft_key_label=M.getLastSoftKeyLabel
M.get_last_soft_key_unicode=M.getLastSoftKeyUnicode
M.get_last_soft_key_char=M.getLastSoftKeyChar
M.clear_last_soft_key=M.clearLastSoftKey
return M
