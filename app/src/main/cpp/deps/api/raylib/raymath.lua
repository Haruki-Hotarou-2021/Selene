-- AUTO-GENERATED FILE.
-- Module: raymath
-- Raylib version: 6.5-dev
-- Binding generator: 3.2.0
-- DO NOT EDIT MANUALLY.

local ffi = require("ffi")

-- Depends on raylib for shared types
local _raylib = require("raylib")
require("ffi_types")

ffi.cdef[[



/* Structure forward declarations */

typedef struct float3 float3;
typedef struct float16 float16;

/* Struct definitions */

struct float3 {
    float v[3];
};

struct float16 {
    float v[16];
};

/* Type aliases */


/* API */

float Clamp(float value, float min, float max);
float Lerp(float start, float end, float amount);
float Normalize(float value, float start, float end);
float Remap(float value, float inputStart, float inputEnd, float outputStart, float outputEnd);
float Wrap(float value, float min, float max);
int FloatEquals(float x, float y);
Vector2 Vector2Zero(void);
Vector2 Vector2One(void);
Vector2 Vector2Add(Vector2 v1, Vector2 v2);
Vector2 Vector2AddValue(Vector2 v, float add);
Vector2 Vector2Subtract(Vector2 v1, Vector2 v2);
Vector2 Vector2SubtractValue(Vector2 v, float sub);
float Vector2Length(Vector2 v);
float Vector2LengthSqr(Vector2 v);
float Vector2DotProduct(Vector2 v1, Vector2 v2);
float Vector2CrossProduct(Vector2 v1, Vector2 v2);
float Vector2Distance(Vector2 v1, Vector2 v2);
float Vector2DistanceSqr(Vector2 v1, Vector2 v2);
float Vector2Angle(Vector2 v1, Vector2 v2);
float Vector2LineAngle(Vector2 start, Vector2 end);
Vector2 Vector2Scale(Vector2 v, float scale);
Vector2 Vector2Multiply(Vector2 v1, Vector2 v2);
Vector2 Vector2Negate(Vector2 v);
Vector2 Vector2Divide(Vector2 v1, Vector2 v2);
Vector2 Vector2Normalize(Vector2 v);
Vector2 Vector2Transform(Vector2 v, Matrix mat);
Vector2 Vector2Lerp(Vector2 v1, Vector2 v2, float amount);
Vector2 Vector2Reflect(Vector2 v, Vector2 normal);
Vector2 Vector2Min(Vector2 v1, Vector2 v2);
Vector2 Vector2Max(Vector2 v1, Vector2 v2);
Vector2 Vector2Rotate(Vector2 v, float angle);
Vector2 Vector2MoveTowards(Vector2 v, Vector2 target, float maxDistance);
Vector2 Vector2Invert(Vector2 v);
Vector2 Vector2Clamp(Vector2 v, Vector2 min, Vector2 max);
Vector2 Vector2ClampValue(Vector2 v, float min, float max);
int Vector2Equals(Vector2 p, Vector2 q);
Vector2 Vector2Refract(Vector2 v, Vector2 n, float r);
Vector3 Vector3Zero(void);
Vector3 Vector3One(void);
Vector3 Vector3Add(Vector3 v1, Vector3 v2);
Vector3 Vector3AddValue(Vector3 v, float add);
Vector3 Vector3Subtract(Vector3 v1, Vector3 v2);
Vector3 Vector3SubtractValue(Vector3 v, float sub);
Vector3 Vector3Scale(Vector3 v, float scalar);
Vector3 Vector3Multiply(Vector3 v1, Vector3 v2);
Vector3 Vector3CrossProduct(Vector3 v1, Vector3 v2);
Vector3 Vector3Perpendicular(Vector3 v);
float Vector3Length(const Vector3 v);
float Vector3LengthSqr(const Vector3 v);
float Vector3DotProduct(Vector3 v1, Vector3 v2);
float Vector3Distance(Vector3 v1, Vector3 v2);
float Vector3DistanceSqr(Vector3 v1, Vector3 v2);
float Vector3Angle(Vector3 v1, Vector3 v2);
Vector3 Vector3Negate(Vector3 v);
Vector3 Vector3Divide(Vector3 v1, Vector3 v2);
Vector3 Vector3Normalize(Vector3 v);
Vector3 Vector3Project(Vector3 v1, Vector3 v2);
Vector3 Vector3Reject(Vector3 v1, Vector3 v2);
void Vector3OrthoNormalize(Vector3* v1, Vector3* v2);
Vector3 Vector3Transform(Vector3 v, Matrix mat);
Vector3 Vector3RotateByQuaternion(Vector3 v, Vector4 q);
Vector3 Vector3RotateByAxisAngle(Vector3 v, Vector3 axis, float angle);
Vector3 Vector3MoveTowards(Vector3 v, Vector3 target, float maxDistance);
Vector3 Vector3Lerp(Vector3 v1, Vector3 v2, float amount);
Vector3 Vector3CubicHermite(Vector3 v1, Vector3 tangent1, Vector3 v2, Vector3 tangent2, float amount);
Vector3 Vector3Reflect(Vector3 v, Vector3 normal);
Vector3 Vector3Min(Vector3 v1, Vector3 v2);
Vector3 Vector3Max(Vector3 v1, Vector3 v2);
Vector3 Vector3Barycenter(Vector3 p, Vector3 a, Vector3 b, Vector3 c);
Vector3 Vector3Unproject(Vector3 source, Matrix projection, Matrix view);
float3 Vector3ToFloatV(Vector3 v);
Vector3 Vector3Invert(Vector3 v);
Vector3 Vector3Clamp(Vector3 v, Vector3 min, Vector3 max);
Vector3 Vector3ClampValue(Vector3 v, float min, float max);
int Vector3Equals(Vector3 p, Vector3 q);
Vector3 Vector3Refract(Vector3 v, Vector3 n, float r);
Vector4 Vector4Zero(void);
Vector4 Vector4One(void);
Vector4 Vector4Add(Vector4 v1, Vector4 v2);
Vector4 Vector4AddValue(Vector4 v, float add);
Vector4 Vector4Subtract(Vector4 v1, Vector4 v2);
Vector4 Vector4SubtractValue(Vector4 v, float add);
float Vector4Length(Vector4 v);
float Vector4LengthSqr(Vector4 v);
float Vector4DotProduct(Vector4 v1, Vector4 v2);
float Vector4Distance(Vector4 v1, Vector4 v2);
float Vector4DistanceSqr(Vector4 v1, Vector4 v2);
Vector4 Vector4Scale(Vector4 v, float scale);
Vector4 Vector4Multiply(Vector4 v1, Vector4 v2);
Vector4 Vector4Negate(Vector4 v);
Vector4 Vector4Divide(Vector4 v1, Vector4 v2);
Vector4 Vector4Normalize(Vector4 v);
Vector4 Vector4Min(Vector4 v1, Vector4 v2);
Vector4 Vector4Max(Vector4 v1, Vector4 v2);
Vector4 Vector4Lerp(Vector4 v1, Vector4 v2, float amount);
Vector4 Vector4MoveTowards(Vector4 v, Vector4 target, float maxDistance);
Vector4 Vector4Invert(Vector4 v);
int Vector4Equals(Vector4 p, Vector4 q);
float MatrixDeterminant(Matrix mat);
float MatrixTrace(Matrix mat);
Matrix MatrixTranspose(Matrix mat);
Matrix MatrixInvert(Matrix mat);
Matrix MatrixIdentity(void);
Matrix MatrixAdd(Matrix left, Matrix right);
Matrix MatrixSubtract(Matrix left, Matrix right);
Matrix MatrixMultiply(Matrix left, Matrix right);
Matrix MatrixMultiplyValue(Matrix left, float value);
Matrix MatrixTranslate(float x, float y, float z);
Matrix MatrixRotate(Vector3 axis, float angle);
Matrix MatrixRotateX(float angle);
Matrix MatrixRotateY(float angle);
Matrix MatrixRotateZ(float angle);
Matrix MatrixRotateXYZ(Vector3 angle);
Matrix MatrixRotateZYX(Vector3 angle);
Matrix MatrixScale(float x, float y, float z);
Matrix MatrixFrustum(float left, float right, float bottom, float top, float nearPlane, float farPlane);
Matrix MatrixPerspective(float fovY, float aspect, float nearPlane, float farPlane);
Matrix MatrixOrtho(float left, float right, float bottom, float top, float nearPlane, float farPlane);
Matrix MatrixLookAt(Vector3 eye, Vector3 target, Vector3 up);
float16 MatrixToFloatV(Matrix mat);
Vector4 QuaternionAdd(Vector4 q1, Vector4 q2);
Vector4 QuaternionAddValue(Vector4 q, float add);
Vector4 QuaternionSubtract(Vector4 q1, Vector4 q2);
Vector4 QuaternionSubtractValue(Vector4 q, float sub);
Vector4 QuaternionIdentity(void);
float QuaternionLength(Vector4 q);
Vector4 QuaternionNormalize(Vector4 q);
Vector4 QuaternionInvert(Vector4 q);
Vector4 QuaternionMultiply(Vector4 q1, Vector4 q2);
Vector4 QuaternionScale(Vector4 q, float mul);
Vector4 QuaternionDivide(Vector4 q1, Vector4 q2);
Vector4 QuaternionLerp(Vector4 q1, Vector4 q2, float amount);
Vector4 QuaternionNlerp(Vector4 q1, Vector4 q2, float amount);
Vector4 QuaternionSlerp(Vector4 q1, Vector4 q2, float amount);
Vector4 QuaternionCubicHermiteSpline(Vector4 q1, Vector4 outTangent1, Vector4 q2, Vector4 inTangent2, float t);
Vector4 QuaternionFromVector3ToVector3(Vector3 from, Vector3 to);
Vector4 QuaternionFromMatrix(Matrix mat);
Matrix QuaternionToMatrix(Vector4 q);
Vector4 QuaternionFromAxisAngle(Vector3 axis, float angle);
void QuaternionToAxisAngle(Vector4 q, Vector3* outAxis, float* outAngle);
Vector4 QuaternionFromEuler(float pitch, float yaw, float roll);
Vector3 QuaternionToEuler(Vector4 q);
Vector4 QuaternionTransform(Vector4 q, Matrix mat);
int QuaternionEquals(Vector4 p, Vector4 q);
Matrix MatrixCompose(Vector3 translation, Vector4 rotation, Vector3 scale);
void MatrixDecompose(Matrix mat, Vector3* translation, Vector4* rotation, Vector3* scale);

]]

local raymath = {}

-- ========================================================
-- FFI helpers
-- ========================================================

function raymath.new(ctype, ...)
    return ffi.new(ctype, ...)
end

-- ========================================================
-- Constants / defines
-- ========================================================

raymath.PI = 3.141592653589793
raymath.EPSILON = 1e-06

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
local _sv_Matrix, _sp_Matrix, _cp_Matrix, _sb_Matrix
local _sv_Quaternion, _sp_Quaternion, _cp_Quaternion, _sb_Quaternion
local _sv_Vector2, _sp_Vector2, _cp_Vector2, _sb_Vector2
local _sv_Vector3, _sp_Vector3, _cp_Vector3, _sb_Vector3
local _sv_Vector4, _sp_Vector4, _cp_Vector4, _sb_Vector4
local _sv_float16, _sp_float16, _cp_float16, _sb_float16
local _sv_float3, _sp_float3, _cp_float3, _sb_float3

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

_sv_Quaternion = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Quaternion')
    o.x = _f(v, 'x', 1, 0)
    o.y = _f(v, 'y', 2, 0)
    o.z = _f(v, 'z', 3, 0)
    o.w = _f(v, 'w', 4, 0)
    return o
end

_sp_Quaternion = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Quaternion[?]', n)
        for i = 1, n do o[i-1] = _sv_Quaternion(v[i]) end
        return o
    end
    local o = ffi.new('Quaternion[1]')
    o[0] = _sv_Quaternion(v)
    return o
end

_cp_Quaternion = function(q, t)
    t.x = q.x
    if t[1] ~= nil then t[1] = q.x end
    t.y = q.y
    if t[2] ~= nil then t[2] = q.y end
    t.z = q.z
    if t[3] ~= nil then t[3] = q.z end
    t.w = q.w
    if t[4] ~= nil then t[4] = q.w end
end

_sb_Quaternion = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Quaternion(p[i-1], v[i])
        end
        return
    end
    _cp_Quaternion(p[0], v)
end

_sv_Vector2 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Vector2')
    o.x = _f(v, 'x', 1, 0)
    o.y = _f(v, 'y', 2, 0)
    return o
end

_sp_Vector2 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Vector2[?]', n)
        for i = 1, n do o[i-1] = _sv_Vector2(v[i]) end
        return o
    end
    local o = ffi.new('Vector2[1]')
    o[0] = _sv_Vector2(v)
    return o
end

_cp_Vector2 = function(q, t)
    t.x = q.x
    if t[1] ~= nil then t[1] = q.x end
    t.y = q.y
    if t[2] ~= nil then t[2] = q.y end
end

_sb_Vector2 = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Vector2(p[i-1], v[i])
        end
        return
    end
    _cp_Vector2(p[0], v)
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

_sv_Vector4 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('Vector4')
    o.x = _f(v, 'x', 1, 0)
    o.y = _f(v, 'y', 2, 0)
    o.z = _f(v, 'z', 3, 0)
    o.w = _f(v, 'w', 4, 0)
    return o
end

_sp_Vector4 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('Vector4[?]', n)
        for i = 1, n do o[i-1] = _sv_Vector4(v[i]) end
        return o
    end
    local o = ffi.new('Vector4[1]')
    o[0] = _sv_Vector4(v)
    return o
end

_cp_Vector4 = function(q, t)
    t.x = q.x
    if t[1] ~= nil then t[1] = q.x end
    t.y = q.y
    if t[2] ~= nil then t[2] = q.y end
    t.z = q.z
    if t[3] ~= nil then t[3] = q.z end
    t.w = q.w
    if t[4] ~= nil then t[4] = q.w end
end

_sb_Vector4 = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_Vector4(p[i-1], v[i])
        end
        return
    end
    _cp_Vector4(p[0], v)
end

_sv_float16 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('float16')
    do local a = v.v; if type(a) == 'table' then for i = 1, 16 do o.v[i-1] = a[i] or 0 end end end
    return o
end

_sp_float16 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('float16[?]', n)
        for i = 1, n do o[i-1] = _sv_float16(v[i]) end
        return o
    end
    local o = ffi.new('float16[1]')
    o[0] = _sv_float16(v)
    return o
end

_cp_float16 = function(q, t)
    if type(t.v) == 'table' then for i = 1, 16 do t.v[i] = q.v[i-1] end end
end

_sb_float16 = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_float16(p[i-1], v[i])
        end
        return
    end
    _cp_float16(p[0], v)
end

_sv_float3 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local o = ffi.new('float3')
    do local a = v.v; if type(a) == 'table' then for i = 1, 3 do o.v[i-1] = a[i] or 0 end end end
    return o
end

_sp_float3 = function(v)
    if v == nil or _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    if type(v[1]) == 'table' then
        local n = #v
        local o = ffi.new('float3[?]', n)
        for i = 1, n do o[i-1] = _sv_float3(v[i]) end
        return o
    end
    local o = ffi.new('float3[1]')
    o[0] = _sv_float3(v)
    return o
end

_cp_float3 = function(q, t)
    if type(t.v) == 'table' then for i = 1, 3 do t.v[i] = q.v[i-1] end end
end

_sb_float3 = function(p, v)
    if p == nil or type(v) ~= 'table' then return end
    if type(v[1]) == 'table' then
        for i = 1, #v do
            _cp_float3(p[i-1], v[i])
        end
        return
    end
    _cp_float3(p[0], v)
end

local function _p_float(v, out)
    if v == nil then
        if out then return ffi.new('float[1]') end
        return nil
    end
    if _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local n = #v
    if n > 1 then
        local o = ffi.new('float[?]', n)
        for i = 1, n do o[i-1] = v[i] end
        return o
    end
    local o = ffi.new('float[1]')
    o[0] = v[1] or 0
    return o
end

local function _b_float(p, v)
    if p == nil or type(v) ~= 'table' then return end
    local n = #v
    if n > 1 then
        for i = 1, n do v[i] = tonumber(p[i-1]) end
    else
        v[1] = tonumber(p[0])
    end
end

-- ========================================================
-- Binding functions (explicit table fields)
-- ========================================================

rawset(raymath, 'Clamp', function(a1, a2, a3)
    return ffi.C.Clamp(a1, a2, a3)
end)

rawset(raymath, 'Lerp', function(a1, a2, a3)
    return ffi.C.Lerp(a1, a2, a3)
end)

rawset(raymath, 'Normalize', function(a1, a2, a3)
    return ffi.C.Normalize(a1, a2, a3)
end)

rawset(raymath, 'Remap', function(a1, a2, a3, a4, a5)
    return ffi.C.Remap(a1, a2, a3, a4, a5)
end)

rawset(raymath, 'Wrap', function(a1, a2, a3)
    return ffi.C.Wrap(a1, a2, a3)
end)

rawset(raymath, 'FloatEquals', function(a1, a2)
    return ffi.C.FloatEquals(a1, a2)
end)

rawset(raymath, 'Vector2Zero', function()
    return ffi.C.Vector2Zero()
end)

rawset(raymath, 'Vector2One', function()
    return ffi.C.Vector2One()
end)

rawset(raymath, 'Vector2Add', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Add(_a1, _a2)
end)

rawset(raymath, 'Vector2AddValue', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    return ffi.C.Vector2AddValue(_a1, a2)
end)

rawset(raymath, 'Vector2Subtract', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Subtract(_a1, _a2)
end)

rawset(raymath, 'Vector2SubtractValue', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    return ffi.C.Vector2SubtractValue(_a1, a2)
end)

rawset(raymath, 'Vector2Length', function(a1)
    local _a1 = _sv_Vector2(a1)
    return ffi.C.Vector2Length(_a1)
end)

rawset(raymath, 'Vector2LengthSqr', function(a1)
    local _a1 = _sv_Vector2(a1)
    return ffi.C.Vector2LengthSqr(_a1)
end)

rawset(raymath, 'Vector2DotProduct', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2DotProduct(_a1, _a2)
end)

rawset(raymath, 'Vector2CrossProduct', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2CrossProduct(_a1, _a2)
end)

rawset(raymath, 'Vector2Distance', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Distance(_a1, _a2)
end)

rawset(raymath, 'Vector2DistanceSqr', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2DistanceSqr(_a1, _a2)
end)

rawset(raymath, 'Vector2Angle', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Angle(_a1, _a2)
end)

rawset(raymath, 'Vector2LineAngle', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2LineAngle(_a1, _a2)
end)

rawset(raymath, 'Vector2Scale', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    return ffi.C.Vector2Scale(_a1, a2)
end)

rawset(raymath, 'Vector2Multiply', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Multiply(_a1, _a2)
end)

rawset(raymath, 'Vector2Negate', function(a1)
    local _a1 = _sv_Vector2(a1)
    return ffi.C.Vector2Negate(_a1)
end)

rawset(raymath, 'Vector2Divide', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Divide(_a1, _a2)
end)

rawset(raymath, 'Vector2Normalize', function(a1)
    local _a1 = _sv_Vector2(a1)
    return ffi.C.Vector2Normalize(_a1)
end)

rawset(raymath, 'Vector2Transform', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Matrix(a2)
    return ffi.C.Vector2Transform(_a1, _a2)
end)

rawset(raymath, 'Vector2Lerp', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Lerp(_a1, _a2, a3)
end)

rawset(raymath, 'Vector2Reflect', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Reflect(_a1, _a2)
end)

rawset(raymath, 'Vector2Min', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Min(_a1, _a2)
end)

rawset(raymath, 'Vector2Max', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Max(_a1, _a2)
end)

rawset(raymath, 'Vector2Rotate', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    return ffi.C.Vector2Rotate(_a1, a2)
end)

rawset(raymath, 'Vector2MoveTowards', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2MoveTowards(_a1, _a2, a3)
end)

rawset(raymath, 'Vector2Invert', function(a1)
    local _a1 = _sv_Vector2(a1)
    return ffi.C.Vector2Invert(_a1)
end)

rawset(raymath, 'Vector2Clamp', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    local _a3 = _sv_Vector2(a3)
    return ffi.C.Vector2Clamp(_a1, _a2, _a3)
end)

rawset(raymath, 'Vector2ClampValue', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    return ffi.C.Vector2ClampValue(_a1, a2, a3)
end)

rawset(raymath, 'Vector2Equals', function(a1, a2)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Equals(_a1, _a2)
end)

rawset(raymath, 'Vector2Refract', function(a1, a2, a3)
    local _a1 = _sv_Vector2(a1)
    local _a2 = _sv_Vector2(a2)
    return ffi.C.Vector2Refract(_a1, _a2, a3)
end)

rawset(raymath, 'Vector3Zero', function()
    return ffi.C.Vector3Zero()
end)

rawset(raymath, 'Vector3One', function()
    return ffi.C.Vector3One()
end)

rawset(raymath, 'Vector3Add', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Add(_a1, _a2)
end)

rawset(raymath, 'Vector3AddValue', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3AddValue(_a1, a2)
end)

rawset(raymath, 'Vector3Subtract', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Subtract(_a1, _a2)
end)

rawset(raymath, 'Vector3SubtractValue', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3SubtractValue(_a1, a2)
end)

rawset(raymath, 'Vector3Scale', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3Scale(_a1, a2)
end)

rawset(raymath, 'Vector3Multiply', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Multiply(_a1, _a2)
end)

rawset(raymath, 'Vector3CrossProduct', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3CrossProduct(_a1, _a2)
end)

rawset(raymath, 'Vector3Perpendicular', function(a1)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3Perpendicular(_a1)
end)

rawset(raymath, 'Vector3Length', function(a1)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3Length(_a1)
end)

rawset(raymath, 'Vector3LengthSqr', function(a1)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3LengthSqr(_a1)
end)

rawset(raymath, 'Vector3DotProduct', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3DotProduct(_a1, _a2)
end)

rawset(raymath, 'Vector3Distance', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Distance(_a1, _a2)
end)

rawset(raymath, 'Vector3DistanceSqr', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3DistanceSqr(_a1, _a2)
end)

rawset(raymath, 'Vector3Angle', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Angle(_a1, _a2)
end)

rawset(raymath, 'Vector3Negate', function(a1)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3Negate(_a1)
end)

rawset(raymath, 'Vector3Divide', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Divide(_a1, _a2)
end)

rawset(raymath, 'Vector3Normalize', function(a1)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3Normalize(_a1)
end)

rawset(raymath, 'Vector3Project', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Project(_a1, _a2)
end)

rawset(raymath, 'Vector3Reject', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Reject(_a1, _a2)
end)

rawset(raymath, 'Vector3OrthoNormalize', function(a1, a2)
    local _a1 = _sp_Vector3(a1)
    local _a2 = _sp_Vector3(a2)
    ffi.C.Vector3OrthoNormalize(_a1, _a2)
    _sb_Vector3(_a1, a1)
    _sb_Vector3(_a2, a2)
end)

rawset(raymath, 'Vector3Transform', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Matrix(a2)
    return ffi.C.Vector3Transform(_a1, _a2)
end)

rawset(raymath, 'Vector3RotateByQuaternion', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Quaternion(a2)
    return ffi.C.Vector3RotateByQuaternion(_a1, _a2)
end)

rawset(raymath, 'Vector3RotateByAxisAngle', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3RotateByAxisAngle(_a1, _a2, a3)
end)

rawset(raymath, 'Vector3MoveTowards', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3MoveTowards(_a1, _a2, a3)
end)

rawset(raymath, 'Vector3Lerp', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Lerp(_a1, _a2, a3)
end)

rawset(raymath, 'Vector3CubicHermite', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Vector3(a3)
    local _a4 = _sv_Vector3(a4)
    return ffi.C.Vector3CubicHermite(_a1, _a2, _a3, _a4, a5)
end)

rawset(raymath, 'Vector3Reflect', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Reflect(_a1, _a2)
end)

rawset(raymath, 'Vector3Min', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Min(_a1, _a2)
end)

rawset(raymath, 'Vector3Max', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Max(_a1, _a2)
end)

rawset(raymath, 'Vector3Barycenter', function(a1, a2, a3, a4)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Vector3(a3)
    local _a4 = _sv_Vector3(a4)
    return ffi.C.Vector3Barycenter(_a1, _a2, _a3, _a4)
end)

rawset(raymath, 'Vector3Unproject', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Matrix(a2)
    local _a3 = _sv_Matrix(a3)
    return ffi.C.Vector3Unproject(_a1, _a2, _a3)
end)

rawset(raymath, 'Vector3ToFloatV', function(a1)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3ToFloatV(_a1)
end)

rawset(raymath, 'Vector3Invert', function(a1)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3Invert(_a1)
end)

rawset(raymath, 'Vector3Clamp', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Vector3(a3)
    return ffi.C.Vector3Clamp(_a1, _a2, _a3)
end)

rawset(raymath, 'Vector3ClampValue', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.Vector3ClampValue(_a1, a2, a3)
end)

rawset(raymath, 'Vector3Equals', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Equals(_a1, _a2)
end)

rawset(raymath, 'Vector3Refract', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.Vector3Refract(_a1, _a2, a3)
end)

rawset(raymath, 'Vector4Zero', function()
    return ffi.C.Vector4Zero()
end)

rawset(raymath, 'Vector4One', function()
    return ffi.C.Vector4One()
end)

rawset(raymath, 'Vector4Add', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4Add(_a1, _a2)
end)

rawset(raymath, 'Vector4AddValue', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    return ffi.C.Vector4AddValue(_a1, a2)
end)

rawset(raymath, 'Vector4Subtract', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4Subtract(_a1, _a2)
end)

rawset(raymath, 'Vector4SubtractValue', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    return ffi.C.Vector4SubtractValue(_a1, a2)
end)

rawset(raymath, 'Vector4Length', function(a1)
    local _a1 = _sv_Vector4(a1)
    return ffi.C.Vector4Length(_a1)
end)

rawset(raymath, 'Vector4LengthSqr', function(a1)
    local _a1 = _sv_Vector4(a1)
    return ffi.C.Vector4LengthSqr(_a1)
end)

rawset(raymath, 'Vector4DotProduct', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4DotProduct(_a1, _a2)
end)

rawset(raymath, 'Vector4Distance', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4Distance(_a1, _a2)
end)

rawset(raymath, 'Vector4DistanceSqr', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4DistanceSqr(_a1, _a2)
end)

rawset(raymath, 'Vector4Scale', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    return ffi.C.Vector4Scale(_a1, a2)
end)

rawset(raymath, 'Vector4Multiply', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4Multiply(_a1, _a2)
end)

rawset(raymath, 'Vector4Negate', function(a1)
    local _a1 = _sv_Vector4(a1)
    return ffi.C.Vector4Negate(_a1)
end)

rawset(raymath, 'Vector4Divide', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4Divide(_a1, _a2)
end)

rawset(raymath, 'Vector4Normalize', function(a1)
    local _a1 = _sv_Vector4(a1)
    return ffi.C.Vector4Normalize(_a1)
end)

rawset(raymath, 'Vector4Min', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4Min(_a1, _a2)
end)

rawset(raymath, 'Vector4Max', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4Max(_a1, _a2)
end)

rawset(raymath, 'Vector4Lerp', function(a1, a2, a3)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4Lerp(_a1, _a2, a3)
end)

rawset(raymath, 'Vector4MoveTowards', function(a1, a2, a3)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4MoveTowards(_a1, _a2, a3)
end)

rawset(raymath, 'Vector4Invert', function(a1)
    local _a1 = _sv_Vector4(a1)
    return ffi.C.Vector4Invert(_a1)
end)

rawset(raymath, 'Vector4Equals', function(a1, a2)
    local _a1 = _sv_Vector4(a1)
    local _a2 = _sv_Vector4(a2)
    return ffi.C.Vector4Equals(_a1, _a2)
end)

rawset(raymath, 'MatrixDeterminant', function(a1)
    local _a1 = _sv_Matrix(a1)
    return ffi.C.MatrixDeterminant(_a1)
end)

rawset(raymath, 'MatrixTrace', function(a1)
    local _a1 = _sv_Matrix(a1)
    return ffi.C.MatrixTrace(_a1)
end)

rawset(raymath, 'MatrixTranspose', function(a1)
    local _a1 = _sv_Matrix(a1)
    return ffi.C.MatrixTranspose(_a1)
end)

rawset(raymath, 'MatrixInvert', function(a1)
    local _a1 = _sv_Matrix(a1)
    return ffi.C.MatrixInvert(_a1)
end)

rawset(raymath, 'MatrixIdentity', function()
    return ffi.C.MatrixIdentity()
end)

rawset(raymath, 'MatrixAdd', function(a1, a2)
    local _a1 = _sv_Matrix(a1)
    local _a2 = _sv_Matrix(a2)
    return ffi.C.MatrixAdd(_a1, _a2)
end)

rawset(raymath, 'MatrixSubtract', function(a1, a2)
    local _a1 = _sv_Matrix(a1)
    local _a2 = _sv_Matrix(a2)
    return ffi.C.MatrixSubtract(_a1, _a2)
end)

rawset(raymath, 'MatrixMultiply', function(a1, a2)
    local _a1 = _sv_Matrix(a1)
    local _a2 = _sv_Matrix(a2)
    return ffi.C.MatrixMultiply(_a1, _a2)
end)

rawset(raymath, 'MatrixMultiplyValue', function(a1, a2)
    local _a1 = _sv_Matrix(a1)
    return ffi.C.MatrixMultiplyValue(_a1, a2)
end)

rawset(raymath, 'MatrixTranslate', function(a1, a2, a3)
    return ffi.C.MatrixTranslate(a1, a2, a3)
end)

rawset(raymath, 'MatrixRotate', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.MatrixRotate(_a1, a2)
end)

rawset(raymath, 'MatrixRotateX', function(a1)
    return ffi.C.MatrixRotateX(a1)
end)

rawset(raymath, 'MatrixRotateY', function(a1)
    return ffi.C.MatrixRotateY(a1)
end)

rawset(raymath, 'MatrixRotateZ', function(a1)
    return ffi.C.MatrixRotateZ(a1)
end)

rawset(raymath, 'MatrixRotateXYZ', function(a1)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.MatrixRotateXYZ(_a1)
end)

rawset(raymath, 'MatrixRotateZYX', function(a1)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.MatrixRotateZYX(_a1)
end)

rawset(raymath, 'MatrixScale', function(a1, a2, a3)
    return ffi.C.MatrixScale(a1, a2, a3)
end)

rawset(raymath, 'MatrixFrustum', function(a1, a2, a3, a4, a5, a6)
    return ffi.C.MatrixFrustum(a1, a2, a3, a4, a5, a6)
end)

rawset(raymath, 'MatrixPerspective', function(a1, a2, a3, a4)
    return ffi.C.MatrixPerspective(a1, a2, a3, a4)
end)

rawset(raymath, 'MatrixOrtho', function(a1, a2, a3, a4, a5, a6)
    return ffi.C.MatrixOrtho(a1, a2, a3, a4, a5, a6)
end)

rawset(raymath, 'MatrixLookAt', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    local _a3 = _sv_Vector3(a3)
    return ffi.C.MatrixLookAt(_a1, _a2, _a3)
end)

rawset(raymath, 'MatrixToFloatV', function(a1)
    local _a1 = _sv_Matrix(a1)
    return ffi.C.MatrixToFloatV(_a1)
end)

rawset(raymath, 'QuaternionAdd', function(a1, a2)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sv_Quaternion(a2)
    return ffi.C.QuaternionAdd(_a1, _a2)
end)

rawset(raymath, 'QuaternionAddValue', function(a1, a2)
    local _a1 = _sv_Quaternion(a1)
    return ffi.C.QuaternionAddValue(_a1, a2)
end)

rawset(raymath, 'QuaternionSubtract', function(a1, a2)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sv_Quaternion(a2)
    return ffi.C.QuaternionSubtract(_a1, _a2)
end)

rawset(raymath, 'QuaternionSubtractValue', function(a1, a2)
    local _a1 = _sv_Quaternion(a1)
    return ffi.C.QuaternionSubtractValue(_a1, a2)
end)

rawset(raymath, 'QuaternionIdentity', function()
    return ffi.C.QuaternionIdentity()
end)

rawset(raymath, 'QuaternionLength', function(a1)
    local _a1 = _sv_Quaternion(a1)
    return ffi.C.QuaternionLength(_a1)
end)

rawset(raymath, 'QuaternionNormalize', function(a1)
    local _a1 = _sv_Quaternion(a1)
    return ffi.C.QuaternionNormalize(_a1)
end)

rawset(raymath, 'QuaternionInvert', function(a1)
    local _a1 = _sv_Quaternion(a1)
    return ffi.C.QuaternionInvert(_a1)
end)

rawset(raymath, 'QuaternionMultiply', function(a1, a2)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sv_Quaternion(a2)
    return ffi.C.QuaternionMultiply(_a1, _a2)
end)

rawset(raymath, 'QuaternionScale', function(a1, a2)
    local _a1 = _sv_Quaternion(a1)
    return ffi.C.QuaternionScale(_a1, a2)
end)

rawset(raymath, 'QuaternionDivide', function(a1, a2)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sv_Quaternion(a2)
    return ffi.C.QuaternionDivide(_a1, _a2)
end)

rawset(raymath, 'QuaternionLerp', function(a1, a2, a3)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sv_Quaternion(a2)
    return ffi.C.QuaternionLerp(_a1, _a2, a3)
end)

rawset(raymath, 'QuaternionNlerp', function(a1, a2, a3)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sv_Quaternion(a2)
    return ffi.C.QuaternionNlerp(_a1, _a2, a3)
end)

rawset(raymath, 'QuaternionSlerp', function(a1, a2, a3)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sv_Quaternion(a2)
    return ffi.C.QuaternionSlerp(_a1, _a2, a3)
end)

rawset(raymath, 'QuaternionCubicHermiteSpline', function(a1, a2, a3, a4, a5)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sv_Quaternion(a2)
    local _a3 = _sv_Quaternion(a3)
    local _a4 = _sv_Quaternion(a4)
    return ffi.C.QuaternionCubicHermiteSpline(_a1, _a2, _a3, _a4, a5)
end)

rawset(raymath, 'QuaternionFromVector3ToVector3', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Vector3(a2)
    return ffi.C.QuaternionFromVector3ToVector3(_a1, _a2)
end)

rawset(raymath, 'QuaternionFromMatrix', function(a1)
    local _a1 = _sv_Matrix(a1)
    return ffi.C.QuaternionFromMatrix(_a1)
end)

rawset(raymath, 'QuaternionToMatrix', function(a1)
    local _a1 = _sv_Quaternion(a1)
    return ffi.C.QuaternionToMatrix(_a1)
end)

rawset(raymath, 'QuaternionFromAxisAngle', function(a1, a2)
    local _a1 = _sv_Vector3(a1)
    return ffi.C.QuaternionFromAxisAngle(_a1, a2)
end)

rawset(raymath, 'QuaternionToAxisAngle', function(a1, a2, a3)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sp_Vector3(a2)
    local _a3 = _p_float(a3, true)
    ffi.C.QuaternionToAxisAngle(_a1, _a2, _a3)
    _sb_Vector3(_a2, a2)
    _b_float(_a3, a3)
end)

rawset(raymath, 'QuaternionFromEuler', function(a1, a2, a3)
    return ffi.C.QuaternionFromEuler(a1, a2, a3)
end)

rawset(raymath, 'QuaternionToEuler', function(a1)
    local _a1 = _sv_Quaternion(a1)
    return ffi.C.QuaternionToEuler(_a1)
end)

rawset(raymath, 'QuaternionTransform', function(a1, a2)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sv_Matrix(a2)
    return ffi.C.QuaternionTransform(_a1, _a2)
end)

rawset(raymath, 'QuaternionEquals', function(a1, a2)
    local _a1 = _sv_Quaternion(a1)
    local _a2 = _sv_Quaternion(a2)
    return ffi.C.QuaternionEquals(_a1, _a2)
end)

rawset(raymath, 'MatrixCompose', function(a1, a2, a3)
    local _a1 = _sv_Vector3(a1)
    local _a2 = _sv_Quaternion(a2)
    local _a3 = _sv_Vector3(a3)
    return ffi.C.MatrixCompose(_a1, _a2, _a3)
end)

rawset(raymath, 'MatrixDecompose', function(a1, a2, a3, a4)
    local _a1 = _sv_Matrix(a1)
    local _a2 = _sp_Vector3(a2)
    local _a3 = _sp_Quaternion(a3)
    local _a4 = _sp_Vector3(a4)
    ffi.C.MatrixDecompose(_a1, _a2, _a3, _a4)
    _sb_Vector3(_a2, a2)
    _sb_Quaternion(_a3, a3)
    _sb_Vector3(_a4, a4)
end)

-- ========================================================
-- Readonly module table
-- ========================================================

setmetatable(raymath, {
    __newindex = function()
        error("raymath table is readonly", 2)
    end
})

return raymath
