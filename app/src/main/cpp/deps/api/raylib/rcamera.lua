-- AUTO-GENERATED FILE.
-- Module: rcamera
-- Raylib version: 6.5-dev
-- Binding generator: 3.0.0
-- DO NOT EDIT MANUALLY.

local ffi = require("ffi")

-- Depends on raylib for shared types
local _raylib = require("raylib")
require("ffi_types")

ffi.cdef[[

/* Type aliases */


/* API */

Vector3 GetCameraForward(Camera3D* camera);
Vector3 GetCameraUp(Camera3D* camera);
Vector3 GetCameraRight(Camera3D* camera);
void CameraMoveForward(Camera3D* camera, float distance, bool moveInWorldPlane);
void CameraMoveUp(Camera3D* camera, float distance);
void CameraMoveRight(Camera3D* camera, float distance, bool moveInWorldPlane);
void CameraMoveToTarget(Camera3D* camera, float delta);
void CameraYaw(Camera3D* camera, float angle, bool rotateAroundTarget);
void CameraPitch(Camera3D* camera, float angle, bool lockView, bool rotateAroundTarget, bool rotateUp);
void CameraRoll(Camera3D* camera, float angle);
Matrix GetCameraViewMatrix(Camera3D* camera);
Matrix GetCameraProjectionMatrix(Camera3D* camera, float aspect);

]]

local rcamera = {}

-- ========================================================
-- FFI helpers
-- ========================================================

function rcamera.new(ctype, ...)
    return ffi.new(ctype, ...)
end

-- ========================================================
-- Constants / defines
-- ========================================================

rcamera.CAMERA_CULL_DISTANCE_NEAR = 0.05
rcamera.CAMERA_CULL_DISTANCE_FAR = 4000.0
rcamera.CAMERA_MOVE_SPEED = 5.4
rcamera.CAMERA_ROTATION_SPEED = 0.03
rcamera.CAMERA_PAN_SPEED = 2.0
rcamera.CAMERA_MOUSE_MOVE_SENSITIVITY = 0.003
rcamera.CAMERA_ORBITAL_SPEED = 0.5

-- ========================================================
-- Automatic Lua <-> C conversion helpers
-- ========================================================

local function _isc(v) return type(v) == 'cdata' end

-- Keep Lua callback functions alive while C holds their
-- trampoline pointers.
local _cb_keep = {}

local function _cb(ct, v)
    if type(v) == 'function' then
        local p = ffi.cast(ct, v)
        _cb_keep[#_cb_keep + 1] = v
        return p
    end
    return v
end

local function _f(t, k, i, d)
    local v = t[k]
    if v == nil then v = t[i] end
    if v == nil then v = d end
    return v
end

local function _cstr(p)
    if p == nil or p == ffi.NULL then return nil end
    if type(p) == 'string' then return p end
    return ffi.string(p)
end

-- Writable char* buffer (string/number/cdata -> char[])
local function _pchar(v, hint)
    if _isc(v) then return v end
    local n = hint
    if type(n) ~= 'number' or n <= 0 then n = 256 end
    if type(v) == 'string' and #v + 1 > n then n = #v + 1 end
    if type(v) == 'number' and v > 0 then n = v end
    local o = ffi.new('char[?]', n)
    if type(v) == 'string' and #v > 0 then
        ffi.copy(o, v, #v)
    end
    return o
end

-- char** input (Lua array of strings -> const char*[])
local function _pstrv(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local n = #v
    local o = ffi.new('const char *[?]', n)
    for i = 1, n do o[i-1] = v[i] end
    return o
end

-- unsigned char* / byte buffers (Lua string or number array)
local function _pbytes(v)
    if v == nil or _isc(v) then return v end
    if type(v) == 'string' then
        local o = ffi.new('unsigned char[?]', #v)
        if #v > 0 then ffi.copy(o, v, #v) end
        return o
    end
    if type(v) == 'table' then
        local n = #v
        local o = ffi.new('unsigned char[?]', n)
        for i = 1, n do o[i-1] = v[i] end
        return o
    end
    return v
end

local function _bbytes(p, v)
    if p == nil or type(v) ~= 'table' then return end
    for i = 1, #v do v[i] = tonumber(p[i-1]) end
end

-- void* input (Lua string or number array)
local function _pvoid(v)
    if v == nil or _isc(v) then return v end
    if type(v) == 'string' then
        local o = ffi.new('char[?]', #v + 1)
        if #v > 0 then ffi.copy(o, v, #v) end
        return o
    end
    if type(v) == 'table' then
        local n = #v
        local o = ffi.new('unsigned char[?]', n)
        for i = 1, n do o[i-1] = v[i] end
        return o
    end
    return v
end

local function _bvoid(p, v)
    if p == nil or type(v) ~= 'table' then return end
    for i = 1, #v do v[i] = tonumber(p[i-1]) end
end

-- Varargs: Lua numbers are passed as double by the FFI, but
-- printf-style formats such as %d expect int.  Parse the
-- format string and cast each argument to the right C type.
local function _varargs(fmt, ...)
    local n = select('#', ...)
    if n == 0 then return end
    if type(fmt) ~= 'string' then return ... end
    local args = {...}
    local out = {}
    local ai = 1
    local i = 1
    local len = #fmt
    while i <= len do
        if fmt:sub(i, i) == '%' then
            i = i + 1
            if fmt:sub(i, i) == '%' then
                i = i + 1
            else
                while i <= len do
                    local f = fmt:sub(i, i)
                    if f:match('[%-%+% #0-9%.%*]') then
                        i = i + 1
                    else
                        break
                    end
                end
                local lm = ''
                local lc = fmt:sub(i, i)
                if lc == 'h' or lc == 'l' then
                    lm = lc
                    i = i + 1
                    if fmt:sub(i, i) == lc then
                        lm = lm .. lc
                        i = i + 1
                    end
                elseif lc == 'z' or lc == 'j' or lc == 't'
                    or lc == 'L' then
                    lm = lc
                    i = i + 1
                end
                local spec = fmt:sub(i, i)
                i = i + 1
                local v = args[ai]
                ai = ai + 1
                if spec == 'd' or spec == 'i' or spec == 'o'
                    or spec == 'u' or spec == 'x'
                    or spec == 'X' or spec == 'c' then
                    if type(v) == 'number' then
                        if lm == 'll' then
                            v = ffi.new('long long', v)
                        elseif lm == 'l' then
                            v = ffi.new('long', v)
                        elseif lm == 'z' then
                            v = ffi.new('size_t', v)
                        elseif lm == 'h' then
                            v = ffi.new('short', v)
                        else
                            v = ffi.new('int', v)
                        end
                    end
                elseif spec == 'f' or spec == 'F'
                    or spec == 'e' or spec == 'E'
                    or spec == 'g' or spec == 'G'
                    or spec == 'a' or spec == 'A' then
                    if type(v) == 'number' then v = v + 0.0 end
                elseif spec == 's' then
                    if type(v) == 'number' then
                        v = tostring(v)
                    end
                end
                out[#out + 1] = v
            end
        else
            i = i + 1
        end
    end
    while ai <= n do
        out[#out + 1] = args[ai]
        ai = ai + 1
    end
    return unpack(out, 1, #out)
end

-- Struct conversion helpers (table <-> cdata, by value and by pointer)
local _sv_Camera, _sp_Camera, _cp_Camera, _sb_Camera
local _sv_Matrix, _sp_Matrix, _cp_Matrix, _sb_Matrix
local _sv_Vector3, _sp_Vector3, _cp_Vector3, _sb_Vector3

_sv_Camera = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Camera')
    if v.position ~= nil then o.position = _sv_Vector3(v.position) end
    if v.target ~= nil then o.target = _sv_Vector3(v.target) end
    if v.up ~= nil then o.up = _sv_Vector3(v.up) end
    o.fovy = _f(v, 'fovy', 4, 0)
    o.projection = _f(v, 'projection', 5, 0)
    return o
end

_sp_Camera = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Camera[?]', n)
        for i = 1, n do o[i-1] = _sv_Camera(v[i]) end
        return o
    end
    local o = ffi.new('Camera[1]')
    o[0] = _sv_Camera(v)
    return o
end

_cp_Camera = function(q, t)
    if type(t.position) == 'table' then _cp_Vector3(q.position, t.position) end
    if type(t.target) == 'table' then _cp_Vector3(q.target, t.target) end
    if type(t.up) == 'table' then _cp_Vector3(q.up, t.up) end
    t.fovy = q.fovy
    if t[4] ~= nil then t[4] = q.fovy end
    t.projection = q.projection
    if t[5] ~= nil then t[5] = q.projection end
end

_sb_Camera = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Camera(p[i-1], v[i])
        end
        return
    end
    _cp_Camera(p[0], v)
end

_sv_Matrix = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Matrix')
    o.m0 = _f(v, 'm0', 1, 0)
    o.m4 = _f(v, 'm4', 2, 0)
    o.m8 = _f(v, 'm8', 3, 0)
    o.m12 = _f(v, 'm12', 4, 0)
    o.m1 = _f(v, 'm1', 5, 0)
    o.m5 = _f(v, 'm5', 6, 0)
    o.m9 = _f(v, 'm9', 7, 0)
    o.m13 = _f(v, 'm13', 8, 0)
    o.m2 = _f(v, 'm2', 9, 0)
    o.m6 = _f(v, 'm6', 10, 0)
    o.m10 = _f(v, 'm10', 11, 0)
    o.m14 = _f(v, 'm14', 12, 0)
    o.m3 = _f(v, 'm3', 13, 0)
    o.m7 = _f(v, 'm7', 14, 0)
    o.m11 = _f(v, 'm11', 15, 0)
    o.m15 = _f(v, 'm15', 16, 0)
    return o
end

_sp_Matrix = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Matrix[?]', n)
        for i = 1, n do o[i-1] = _sv_Matrix(v[i]) end
        return o
    end
    local o = ffi.new('Matrix[1]')
    o[0] = _sv_Matrix(v)
    return o
end

_cp_Matrix = function(q, t)
    t.m0 = q.m0
    if t[1] ~= nil then t[1] = q.m0 end
    t.m4 = q.m4
    if t[2] ~= nil then t[2] = q.m4 end
    t.m8 = q.m8
    if t[3] ~= nil then t[3] = q.m8 end
    t.m12 = q.m12
    if t[4] ~= nil then t[4] = q.m12 end
    t.m1 = q.m1
    if t[5] ~= nil then t[5] = q.m1 end
    t.m5 = q.m5
    if t[6] ~= nil then t[6] = q.m5 end
    t.m9 = q.m9
    if t[7] ~= nil then t[7] = q.m9 end
    t.m13 = q.m13
    if t[8] ~= nil then t[8] = q.m13 end
    t.m2 = q.m2
    if t[9] ~= nil then t[9] = q.m2 end
    t.m6 = q.m6
    if t[10] ~= nil then t[10] = q.m6 end
    t.m10 = q.m10
    if t[11] ~= nil then t[11] = q.m10 end
    t.m14 = q.m14
    if t[12] ~= nil then t[12] = q.m14 end
    t.m3 = q.m3
    if t[13] ~= nil then t[13] = q.m3 end
    t.m7 = q.m7
    if t[14] ~= nil then t[14] = q.m7 end
    t.m11 = q.m11
    if t[15] ~= nil then t[15] = q.m11 end
    t.m15 = q.m15
    if t[16] ~= nil then t[16] = q.m15 end
end

_sb_Matrix = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Matrix(p[i-1], v[i])
        end
        return
    end
    _cp_Matrix(p[0], v)
end

_sv_Vector3 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Vector3')
    o.x = _f(v, 'x', 1, 0)
    o.y = _f(v, 'y', 2, 0)
    o.z = _f(v, 'z', 3, 0)
    return o
end

_sp_Vector3 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Vector3[?]', n)
        for i = 1, n do o[i-1] = _sv_Vector3(v[i]) end
        return o
    end
    local o = ffi.new('Vector3[1]')
    o[0] = _sv_Vector3(v)
    return o
end

_cp_Vector3 = function(q, t)
    t.x = q.x
    if t[1] ~= nil then t[1] = q.x end
    t.y = q.y
    if t[2] ~= nil then t[2] = q.y end
    t.z = q.z
    if t[3] ~= nil then t[3] = q.z end
end

_sb_Vector3 = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Vector3(p[i-1], v[i])
        end
        return
    end
    _cp_Vector3(p[0], v)
end

-- ========================================================
-- Binding functions (explicit table fields)
-- ========================================================

rawset(rcamera, 'GetCameraForward', function(a1)
    local _a1 = _sp_Camera(a1)
    local _r = ffi.C.GetCameraForward(_a1)
    _sb_Camera(_a1, a1)
    return _r
end)

rawset(rcamera, 'GetCameraUp', function(a1)
    local _a1 = _sp_Camera(a1)
    local _r = ffi.C.GetCameraUp(_a1)
    _sb_Camera(_a1, a1)
    return _r
end)

rawset(rcamera, 'GetCameraRight', function(a1)
    local _a1 = _sp_Camera(a1)
    local _r = ffi.C.GetCameraRight(_a1)
    _sb_Camera(_a1, a1)
    return _r
end)

rawset(rcamera, 'CameraMoveForward', function(a1, a2, a3)
    local _a1 = _sp_Camera(a1)
    ffi.C.CameraMoveForward(_a1, a2, a3)
    _sb_Camera(_a1, a1)
end)

rawset(rcamera, 'CameraMoveUp', function(a1, a2)
    local _a1 = _sp_Camera(a1)
    ffi.C.CameraMoveUp(_a1, a2)
    _sb_Camera(_a1, a1)
end)

rawset(rcamera, 'CameraMoveRight', function(a1, a2, a3)
    local _a1 = _sp_Camera(a1)
    ffi.C.CameraMoveRight(_a1, a2, a3)
    _sb_Camera(_a1, a1)
end)

rawset(rcamera, 'CameraMoveToTarget', function(a1, a2)
    local _a1 = _sp_Camera(a1)
    ffi.C.CameraMoveToTarget(_a1, a2)
    _sb_Camera(_a1, a1)
end)

rawset(rcamera, 'CameraYaw', function(a1, a2, a3)
    local _a1 = _sp_Camera(a1)
    ffi.C.CameraYaw(_a1, a2, a3)
    _sb_Camera(_a1, a1)
end)

rawset(rcamera, 'CameraPitch', function(a1, a2, a3, a4, a5)
    local _a1 = _sp_Camera(a1)
    ffi.C.CameraPitch(_a1, a2, a3, a4, a5)
    _sb_Camera(_a1, a1)
end)

rawset(rcamera, 'CameraRoll', function(a1, a2)
    local _a1 = _sp_Camera(a1)
    ffi.C.CameraRoll(_a1, a2)
    _sb_Camera(_a1, a1)
end)

rawset(rcamera, 'GetCameraViewMatrix', function(a1)
    local _a1 = _sp_Camera(a1)
    local _r = ffi.C.GetCameraViewMatrix(_a1)
    _sb_Camera(_a1, a1)
    return _r
end)

rawset(rcamera, 'GetCameraProjectionMatrix', function(a1, a2)
    local _a1 = _sp_Camera(a1)
    local _r = ffi.C.GetCameraProjectionMatrix(_a1, a2)
    _sb_Camera(_a1, a1)
    return _r
end)

-- ========================================================
-- Readonly module table
-- ========================================================

setmetatable(rcamera, {
    __newindex = function()
        error("rcamera table is readonly", 2)
    end
})

return rcamera
