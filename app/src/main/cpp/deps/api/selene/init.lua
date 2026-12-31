--[[
  selene/init.lua — bootstrap (sem FFI nos jogos)

  1) Carrega os bindings (Raylib, Box2D e Box3D)
  2) Unifica todas as funções/constantes em `selene`
  3) Cria os aliases `sel` e `rl`
  4) Expõe tudo globalmente (sem sobrescrever globais existentes)
  5) Executa main.lua via VFS
  6) Se main.lua realmente não existir, mostra a tela "No Game"

  As tabelas de módulo (`raylib`, `raymath`, `rlgl`, `rcamera`, `box2d`, `box3d`,
  são sempre read-only.  As tabelas `selene`, `sel` e `rl`
  são graváveis por padrão e podem ser protegidas em runtime com
  `selene.set_readonly(...)`.
]]

if jit then
    jit.off()
end

local function try_require(name)
    local ok, mod = pcall(require, name)
    if ok and mod ~= nil then
        return mod
    end
    return nil
end

local function safe_get(mod, key)
    if mod == nil then
        return nil
    end
    local ok, val = pcall(function()
        return mod[key]
    end)
    if ok then
        return val
    end
    return nil
end

------------------------------------------------------------------------
-- 1) Bindings
------------------------------------------------------------------------

local raylib = try_require("raylib") or {}
local raymath = try_require("raymath")
local rlgl = try_require("rlgl")
local rcamera = try_require("rcamera")
local box2d = require("box2d")
local box3d = require("box3d")
local vfs = try_require("selene.vfs") or {}
local core = try_require("selene.core") or {}
local android = (function()
local M = {}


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
    return core.SeleneCoreIsAndroid() ~= 0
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
    local ok, alias = pcall(core.SeleneCoreAndroidGetStartupGameAlias)
    return ok and type(alias) == "string" and alias ~= "" and alias or nil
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
    return {
        x = core.SeleneCoreAndroidGetAccelerometerX(),
        y = core.SeleneCoreAndroidGetAccelerometerY(),
        z = core.SeleneCoreAndroidGetAccelerometerZ(),
    }
end
function M.getGyroscope()
    return {
        x = core.SeleneCoreAndroidGetGyroscopeX(),
        y = core.SeleneCoreAndroidGetGyroscopeY(),
        z = core.SeleneCoreAndroidGetGyroscopeZ(),
    }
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
    return core.SeleneCoreAndroidConsumeNotificationReply()
end
function M.getNotificationAction()
    return core.SeleneCoreAndroidConsumeNotificationAction()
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

end)()

-- Keep require("selene.android") compatible without a standalone module.
if package and type(package.loaded) == "table" then
    package.loaded["selene.android"] = android
end
local platform = {
    getOS = function() return core.SeleneCoreGetPlatformName() end,
    isAndroid = function() return core.SeleneCoreIsAndroid() ~= 0 end,
    isLinux = function() return core.SeleneCoreIsLinux() ~= 0 end,
    isWindows = function() return core.SeleneCoreIsWindows() ~= 0 end,
    has = function(capability)
        return core.SeleneCoreHasPlatformCapability(tostring(capability)) ~= 0
    end,
    capabilities = function()
        local result = {}
        local count = tonumber(core.SeleneCoreGetPlatformCapabilityCount())
        for i = 0, count - 1 do
            local value = core.SeleneCoreGetPlatformCapability(i)
            if value ~= nil then result[#result + 1] = value end
        end
        return result
    end,
}
local vfs_native = core

-- Networking modules are registered natively in package.preload before
-- this bootstrap runs. Keep their canonical module tables available through
-- require(), globals, and the public Selene aliases.
local socket = try_require("socket") or {}
local enet = try_require("enet") or {}
local mime = try_require("mime") or {}

------------------------------------------------------------------------
-- Raylib filesystem bridge: expose VFS directory entries as Lua strings.
--
-- FilePathList is represented here as a Lua table because these wrappers
-- are consumed by Lua code, not by native Raylib functions. This avoids
-- leaking char* pointers/FFI cdata into games and keeps the API portable.
-- paths uses zero-based keys to remain compatible with Raylib's FilePathList.
-----------------------------------------------------------------------
do
    if type(vfs) == "table" then
        local function make_file_path_list(entries)
            entries = type(entries) == "table" and entries or {}

            local count = #entries
            local paths = {}

            for i = 1, count do
                paths[i - 1] = tostring(entries[i] or "")
            end

            return {
                capacity = count,
                count = count,
                paths = paths,
            }
        end

        rawset(raylib, "FileExists", function(path)
            return vfs.FileExists(tostring(path))
        end)
        rawset(raylib, "DirectoryExists", function(path)
            return vfs.DirectoryExists(tostring(path))
        end)
        rawset(raylib, "MakeDirectory", function(path)
            return vfs.MakeDirectory(tostring(path))
        end)
        rawset(raylib, "FileRemove", function(path)
            return vfs.DeleteFile(tostring(path))
        end)
        rawset(raylib, "FileRename", function(source, destination)
            return vfs.RenameFile(tostring(source), tostring(destination))
        end)
        rawset(raylib, "FileCopy", function(source, destination)
            return vfs.CopyFile(tostring(source), tostring(destination))
        end)
        rawset(raylib, "FileMove", function(source, destination)
            return vfs.MoveFile(tostring(source), tostring(destination))
        end)
        rawset(raylib, "GetFileLength", function(path)
            return vfs.GetFileLength(tostring(path))
        end)
        rawset(raylib, "GetFileModTime", function(path)
            return vfs.GetFileModTime(tostring(path))
        end)
        rawset(raylib, "FileTextFindIndex", function(path, search)
            return vfs.FileTextFindIndex(tostring(path), tostring(search))
        end)
        rawset(raylib, "FileTextReplace", function(path, search, replacement)
            return vfs.FileTextReplace(tostring(path), tostring(search), tostring(replacement))
        end)
        rawset(raylib, "IsPathFile", function(path)
            path = tostring(path)
            return vfs.FileExists(path) and not vfs.DirectoryExists(path)
        end)

        -- There is no process-wide current directory in the virtual namespace.
        rawset(raylib, "ChangeDirectory", function()
            return false
        end)
        rawset(raylib, "GetWorkingDirectory", function()
            return "."
        end)
        rawset(raylib, "GetApplicationDirectory", function()
            return "assets"
        end)

        rawset(raylib, "LoadDirectoryFiles", function(path)
            return make_file_path_list(vfs.ListDirectory(tostring(path or ".")))
        end)
        rawset(raylib, "LoadDirectoryFilesEx", function(path, filter, scan_subdirs)
            return make_file_path_list(vfs.ListDirectory(
                tostring(path or "."),
                filter,
                not not scan_subdirs
            ))
        end)
        -- Lua-owned FilePathList: no native allocation needs releasing.
        rawset(raylib, "UnloadDirectoryFiles", function()
            return nil
        end)

        -- Compatibility aliases used by older Raylib releases and scripts.
        rawset(raylib, "GetDirectoryFiles", raylib.LoadDirectoryFiles)
        rawset(raylib, "GetDirectoryFilesEx", raylib.LoadDirectoryFilesEx)
        rawset(raylib, "GetDirectoryFileCount", function(path)
            return vfs.GetDirectoryFileCount(tostring(path or "."))
        end)
        rawset(raylib, "GetDirectoryFileCountEx", function(path, filter, scan_subdirs)
            return vfs.GetDirectoryFileCount(
                tostring(path or "."),
                filter,
                not not scan_subdirs
            )
        end)
    end
end

------------------------------------------------------------------------
-- 2) Tabela unificada `selene`
------------------------------------------------------------------------

local modules = { raylib, box2d, box3d, socket, enet, mime }
if raymath then modules[#modules + 1] = raymath end
if rlgl then modules[#modules + 1] = rlgl end
if rcamera then modules[#modules + 1] = rcamera end
modules[#modules + 1] = android
modules[#modules + 1] = vfs
modules[#modules + 1] = core
modules[#modules + 1] = platform
modules[#modules + 1] = vfs_native

local selene = {
    raylib = raylib,
    raymath = raymath,
    rlgl = rlgl,
    rcamera = rcamera,
    box2d = box2d,
    box3d = box3d,
    android = android,
    vfs = vfs,
    vfs_native = vfs_native,
    platform = platform,
    socket = socket,
    enet = enet,
    mime = mime,
}

-- Ordem de precedência: o primeiro nome encontrado vence.
for i = 1, #modules do
    local mod = modules[i]
    if type(mod) == "table" then
        for key, value in pairs(mod) do
            if type(key) == "string" and key ~= "get_constant" and key:sub(1, 1) ~= "_" then
                if selene[key] == nil then
                    rawset(selene, key, value)
                end
            end
        end
    end
end


------------------------------------------------------------------------
-- Event Manager
------------------------------------------------------------------------
local event_handlers, event_next_id = {}, 0
local function event_name(name)
    if type(name) ~= "string" or name == "" then error("event name must be a non-empty string", 3) end
    return name:lower()
end
local function add_event(name, callback, once)
    name = event_name(name)
    if type(callback) ~= "function" then error("event callback must be a function", 3) end
    event_next_id = event_next_id + 1
    local e = { id = event_next_id, callback = callback, active = true, once = once }
    local list = event_handlers[name] or {}; event_handlers[name] = list; list[#list + 1] = e
    return e.id
end
local function on_event(name, callback) return add_event(name, callback, false) end
local function once_event(name, callback) return add_event(name, callback, true) end
local function off_event(name, callback_or_id)
    name = event_name(name)
    local list, removed = event_handlers[name], 0
    if not list then return 0 end
    for i = #list, 1, -1 do
        local e = list[i]
        if callback_or_id == nil or callback_or_id == e.id or callback_or_id == e.callback then
            e.active = false; table.remove(list, i); removed = removed + 1
        end
    end
    if #list == 0 then event_handlers[name] = nil end
    return removed
end
local function emit_event(name, ...)
    name = event_name(name)
    local list = event_handlers[name]; if not list then return 0 end
    local snapshot, called = {}, 0
    for i = 1, #list do snapshot[i] = list[i] end
    for i = 1, #snapshot do
        local e = snapshot[i]
        if e.active then
            if e.once then e.active = false; off_event(name, e.id) end
            called = called + 1
            local ok, err = pcall(e.callback, ...)
            if not ok then
                polling_events = false
                error("[Selene event:" .. name .. "] " .. tostring(err), 0)
            end
        end
    end
    return called
end
rawset(selene, "on_event", on_event)
rawset(selene, "off_event", off_event)
rawset(selene, "once_event", once_event)
rawset(selene, "emit_event", emit_event)

-- Desktop polling adapter; the Launcher calls this once per frame.
local last_focus, last_orientation = nil, nil
local polling_events = false
local function poll_events()
    if polling_events then return end
    polling_events = true

    -- Drain Core/platform queues on the runtime thread before checking the
    -- desktop window state. Android JNI callbacks only enqueue notifications;
    -- this is the safe point where they are delivered into Lua.
    local core_pump = rawget(_G, "__selene_core_pump")
    if type(core_pump) == "function" then
        local ok, err = pcall(core_pump)
        if not ok then
            polling_events = false
            error("[Selene core pump] " .. tostring(err), 0)
        end
    end

    -- Android lifecycle and resize state comes from the queued native bridge.
    -- Do not poll desktop window state there or events would be duplicated.
    if rawget(_G, "__selene_android") then
        polling_events = false
        return
    end
    if type(IsWindowReady) ~= "function" or not IsWindowReady() then
        polling_events = false
        return
    end
    if type(IsWindowResized) == "function" and IsWindowResized() then
        local w = type(GetScreenWidth) == "function" and GetScreenWidth() or 0
        local h = type(GetScreenHeight) == "function" and GetScreenHeight() or 0
        local callback = rawget(_G, "resize")
        if type(callback) == "function" then
            local ok, err = pcall(callback, w, h)
            if not ok then
                polling_events = false
                error("[Selene resize] " .. tostring(err), 0)
            end
        end
        emit_event("resize", w, h)
        local o = w >= h and "landscape" or "portrait"
        if last_orientation and o ~= last_orientation then emit_event("orientation", o, w, h) end
        last_orientation = o
    end
    if type(IsWindowFocused) == "function" then
        local focused = not not IsWindowFocused()
        if last_focus ~= nil and focused ~= last_focus then
            local callback = rawget(_G, "focus")
            if type(callback) == "function" then
                local ok, err = pcall(callback, focused)
                if not ok then
                    polling_events = false
                    error("[Selene focus] " .. tostring(err), 0)
                end
            end
            emit_event("focus", focused)
            if not focused then emit_event("blur") end
        end
        last_focus = focused
    end
    polling_events = false
end
rawset(selene, "poll_events", poll_events)

-- All application loops eventually ask Raylib whether the window should
-- close. Wrap that query so Core/platform queues are pumped even when a game
-- does not use the optional Launcher guards.
do
    local native_window_should_close = rawget(selene, "WindowShouldClose")
    if type(native_window_should_close) == "function" then
        local function pumped_window_should_close(...)
            poll_events()
            return native_window_should_close(...)
        end
        rawset(selene, "WindowShouldClose", pumped_window_should_close)
        if type(raylib) == "table" then
            rawset(raylib, "WindowShouldClose", pumped_window_should_close)
        end
        rawset(_G, "WindowShouldClose", pumped_window_should_close)
    end
end

-----------------------------------------------------------------------
-- 2c) Read-only configurável de `selene`, `sel` e `rl`
-----------------------------------------------------------------------

--[[
  `raylib`, `raymath`, `rlgl` e `rcamera` continuam sempre
  read-only (metatables geradas pelos bindings).

  Já `selene`, `sel` e `rl` são graváveis por padrão.  O jogo pode
  protegê-las quando quiser:

      selene.set_readonly(true)                  -- todas read-only
      selene.set_readonly(false)                 -- todas graváveis
      selene.set_readonly({ all = true })        -- todas read-only
      selene.set_readonly({ rl = true })         -- só `rl` read-only
      selene.set_readonly({ all = true, sel = false }) -- todas, menos `sel`

  Em uma tabela, nomes não listados ficam graváveis (configuração
  completa).  `get_readonly()` devolve uma cópia da configuração atual.

  Observação (Lua 5.1/LuaJIT): `__newindex` só dispara para chaves
  inexistentes.  Por isso `selene` é a tabela canônica (as chaves já
  existentes podem ser sobrescritas diretamente) e os aliases são
  proxies, que bloqueiam qualquer escrita quando read-only.  Use os
  aliases quando precisar de proteção total.
]]

local READONLY_NAMES = { "selene", "sel", "rl" }

local readonly = {
    selene = false,
    sel = false,
    rl = false,
}

local function is_readonly_name(name)
    return type(name) == "string" and readonly[name] ~= nil
end

local function set_readonly(spec)
    if spec == nil then
        spec = true
    end

    if type(spec) == "boolean" then
        for i = 1, #READONLY_NAMES do
            readonly[READONLY_NAMES[i]] = spec
        end
    elseif type(spec) == "table" then
        local base = spec.all
        if base == nil then
            base = false
        end

        if type(base) ~= "boolean" then
            error("set_readonly: 'all' deve ser boolean", 2)
        end

        for i = 1, #READONLY_NAMES do
            readonly[READONLY_NAMES[i]] = base
        end

        for key, value in pairs(spec) do
            if key ~= "all" then
                if not is_readonly_name(key) then
                    error(
                        "set_readonly: chave desconhecida '"
                            .. tostring(key)
                            .. "' (use selene, sel, rl ou all)",
                        2
                    )
                end

                if type(value) ~= "boolean" then
                    error(
                        "set_readonly: '" .. tostring(key) .. "' deve ser boolean",
                        2
                    )
                end

                readonly[key] = value
            end
        end
    else
        error("set_readonly: esperado boolean ou tabela", 2)
    end

    return readonly
end

local function get_readonly()
    return {
        selene = readonly.selene,
        sel = readonly.sel,
        rl = readonly.rl,
    }
end

rawset(selene, "set_readonly", set_readonly)
rawset(selene, "get_readonly", get_readonly)

------------------------------------------------------------------------
-- 3) Aliases `sel` e `rl`
------------------------------------------------------------------------

--[[
  Os aliases apontam para a tabela canônica `selene`.  Uma escrita via
  alias só é aceita quando o alias E a tabela `selene` estão graváveis;
  o valor é gravado diretamente em `selene`.
]]
local function make_alias(name)
    local alias = {}

    return setmetatable(alias, {
        __index = selene,
        __newindex = function(_, key, value)
            if readonly[name] or readonly.selene then
                error(name .. " table is readonly", 2)
            end

            rawset(selene, key, value)
        end,
        __metatable = name .. " (alias de selene)",
    })
end

local sel = make_alias("sel")
local rl = make_alias("rl")

rawset(selene, "sel", sel)
rawset(selene, "rl", rl)
rawset(selene, "selene", selene)

-- Protege apenas chaves novas na tabela canônica.  Para proteção
-- total use os aliases (veja a observação acima).
setmetatable(selene, {
    __newindex = function(t, key, value)
        if readonly.selene then
            error("selene table is readonly", 2)
        end

        rawset(t, key, value)
    end,
    __metatable = "selene",
})

------------------------------------------------------------------------
-- 4) Exposição global (não sobrescreve globais existentes)
------------------------------------------------------------------------

for key, value in pairs(selene) do
    if type(key) == "string" and key:sub(1, 1) ~= "_" then
        if rawget(_G, key) == nil then
            rawset(_G, key, value)
        end
    end
end

-- `rl` e `sel` são os nomes curtos oficiais.
_G.selene = selene
_G.sel = sel
_G.rl = rl

package.loaded["selene"] = selene
package.loaded["sel"] = sel
package.loaded["rl"] = rl

------------------------------------------------------------------------
-- 4a) Pré-carregamento das telas internas
------------------------------------------------------------------------

-- Carrega a UI compartilhada e a tela NoGame antes da primeira execução
-- de qualquer jogo. Assim erros de dependências internas aparecem durante
-- o bootstrap e não no meio do primeiro frame.
local internal_ui = require("selene.ui")
local no_game = require("selene.no_game")
local error_screen = require("selene.error_screen")

if type(internal_ui) ~= "table"
    or type(no_game) ~= "table" or type(no_game.show) ~= "function"
    or type(error_screen) ~= "table" or type(error_screen.show) ~= "function" then
    error("Selene API: falha ao inicializar os módulos internos de interface.", 0)
end

------------------------------------------------------------------------
-- 4b) Launcher: gerenciador de cenas e proteção do ciclo de vida Raylib
------------------------------------------------------------------------

-- O bootstrap é dono da janela principal. Todas as telas iniciais
-- (jogo, NoGame e Error) compartilham esta janela.
-- Desktop: resolução fixa 1280x720.
-- Android: 0x0 para a Raylib usar a superfície nativa do dispositivo.
-- Web: tela cheia para ocupar o viewport do navegador.
local selene_platform = rawget(_G, "__selene_platform") or ""
local window_width, window_height = 1280, 720

if selene_platform == "android" or selene_platform == "web" then
    window_width, window_height = 0, 0
end

if selene_platform == "web" then
    local fullscreen_flag = rawget(_G, "FLAG_FULLSCREEN_MODE")
    if type(fullscreen_flag) == "number" and type(SetConfigFlags) == "function" then
        SetConfigFlags(fullscreen_flag)
    end
elseif selene_platform ~= "android" then
    -- Desktop windows should be resizable from the first frame.
    local resizable_flag = rawget(_G, "FLAG_WINDOW_RESIZABLE")
    if type(resizable_flag) == "number" and type(SetConfigFlags) == "function" then
        SetConfigFlags(resizable_flag)
    end
end

-- Carrega/instala o Launcher ANTES de criar a janela. Assim ele passa a
-- controlar a única chamada nativa a InitWindow desde o bootstrap.
local launcher = require("selene.launcher")
local scenes = require("selene.graphics.scenes")
local graphics = rawget(selene, "graphics")
if type(graphics) ~= "table" then graphics = {} end
rawset(graphics, "scenes", scenes)
rawset(selene, "graphics", graphics)
rawset(selene, "scenes", scenes)
-- A biblioteca de cenas possui três formas equivalentes de acesso:
-- scenes.* global, selene.scenes.* e sel.scenes.*.
rawset(sel, "scenes", scenes)
rawset(_G, "scenes", scenes)

if type(launcher.init) ~= "function" then
    error("selene.launcher não oferece launcher.init()", 0)
end

local window_ready = launcher.init(window_width, window_height, "Selene")
if not window_ready or type(launcher.is_ready) ~= "function" or not launcher.is_ready() then
    error("Selene: Launcher/janela nativa não ficou pronta; main.lua não será executado", 0)
end
rawset(selene, "launcher", launcher)
-- A mesma função fica disponível por todos os aliases públicos:
-- selene.run(), rl.run(), sel.run() e run().
rawset(selene, "run", launcher.run)
_G.launcher = launcher
_G.run = launcher.run
package.loaded["launcher"] = launcher
package.loaded["selene.launcher"] = launcher

------------------------------------------------------------------------
-- 5) main.lua (VFS)
------------------------------------------------------------------------

--[[
  O VFS resolve "main.lua" assim:

    1) raiz do jogo (armazenamento + pasta onde main.lua foi achado)
    2) internal -> external -> user -> assets
    3) mounts SAF

  Na primeira execução ainda não existe raiz de jogo, então a busca
  cobre todos os armazenamentos e todos os mounts SAF persistidos.
  Quando main.lua é encontrado, o C configura a raiz do jogo a partir
  da pasta que o contém.
]]

--[[
  O dofile() do C marca "arquivo inexistente" com uma tag privada:

      [selene:not_found] main.lua
        cannot open main.lua: ...

  Somente essa tag exata (com o nome "main.lua") pode abrir a tela
  "No Game".  Erros de sintaxe, de runtime, de permissão na pasta da
  API e módulos ausentes dentro do jogo seguem como erro normal.
]]
local NOT_FOUND_TAG = "[selene:not_found]"

local function is_missing_main(err)
    local msg = tostring(err or "")

    -- Lua may prefix errors raised through nested pcall/dofile frames
    -- with a source location. Search for the private marker instead of
    -- assuming it is byte 1, then parse only the filename after it.
    local marker_start = msg:find(NOT_FOUND_TAG, 1, true)
    if marker_start == nil then
        return false
    end

    local name = msg:sub(marker_start + #NOT_FOUND_TAG):match("^%s*(%S+)")

    return name == "main.lua"
end

local last_game_target = nil

local function load_main(alias, managed)
    -- Nunca execute/reexecute um projeto enquanto o bootstrap gráfico não
    -- estiver pronto. Isso também protege a seleção de projetos via SAF.
    if not launcher.is_ready() then
        return false, "Selene: Launcher ainda não está pronto"
    end

    -- Toda execução de jogo, inclusive a primeira inicialização, ocorre
    -- em um contexto gerenciado. O histórico de navegação é inicializado
    -- separadamente pela biblioteca selene.graphics.scenes.
    local target = type(alias) == "string" and alias ~= "" and alias or "main.lua"
    last_game_target = target

    -- Registra a raiz real, inclusive quando o projeto veio de um mount SAF.
    scenes.set_root(target)

    local ok, result, run_err = pcall(launcher.run, target)
    if not ok then return false, result end
    if result ~= true then return false, run_err or "Launcher não iniciou o jogo" end
    return true
end

-- The error screen retries through the exact same managed loader used by
-- NoGame's "Tentar novamente", without recreating the application/runtime.
local startup_alias = nil
_G.__selene_retry_game = function()
    -- Retry the exact game that most recently entered the managed loader,
    -- including a game selected later through the NoGame folder picker.
    local loaded, load_err = load_main(last_game_target, true)
    if not loaded then
        return false, load_err
    end

    local should_quit = type(launcher.should_quit) == "function"
        and launcher.should_quit()
    if not should_quit then
        no_game.show(function(alias)
            return load_main(alias, true)
        end, startup_alias)
    end

    return true
end

-- Android restores the last explicitly selected SAF game before
-- falling back to the generic main.lua search / NoGame screen. The Java
-- bridge persists the alias separately from the persisted document grant.
if selene_platform == "android" and type(android.getStartupGameAlias) == "function" then
    local alias_ok, alias = pcall(android.getStartupGameAlias)
    if alias_ok and type(alias) == "string" and alias ~= "" then
        local configured, valid = pcall(function()
            vfs_native.SeleneVFSSetDefaultSAFAlias(alias)
            vfs_native.SeleneVFSSetGameRootSAF(alias, "")
            return vfs_native.SeleneVFSFileExists(alias .. ":/main.lua")
        end)

        if configured and valid then
            startup_alias = alias
            _G.SAF_ALIAS = alias
        else
            -- A revoked SAF grant or removed main.lua invalidates only the
            -- startup selection. Keep other SAF mounts and their grants.
            pcall(function()
                vfs_native.SeleneVFSClearGameRoot()
                vfs_native.SeleneVFSSetDefaultSAFAlias(nil)
            end)
            pcall(android.setStartupGameAlias, "")
        end
    end
end

local ok, err
if startup_alias then
    ok, err = load_main(startup_alias .. ":/main.lua", true)
else
    ok, err = load_main()
end

if not ok and not is_missing_main(err) then
    -- Erro real do jogo/API: propaga sem abrir o seletor.
    error(err, 0)
end

-- NoGame é também a tela-pai do fluxo de navegação, não apenas o fallback
-- quando falta main.lua. Se o primeiro jogo terminar ou escolher
-- "Voltar ao início", o bootstrap continua aqui e apresenta NoGame.
-- Se o usuário escolheu Sair no popup, o Launcher marca should_quit e a
-- Activity está sendo encerrada: nesse caso não reabrimos a interface.
local should_quit = type(launcher.should_quit) == "function"
    and launcher.should_quit()

if is_missing_main(err) or (ok and not should_quit) then
    no_game.show(function(alias)
        return load_main(alias, true)
    end, startup_alias)
end

-- O encerramento solicitado pelo usuário ou a saída normal do NoGame
-- terminam o bootstrap sem gerar um segundo erro.
return selene
