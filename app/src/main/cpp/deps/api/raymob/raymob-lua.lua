-- AUTO-GENERATED FILE.
-- Module: raymob
-- Raylib version: 5.6-dev
-- Binding generator: 1.4.0
-- DO NOT EDIT MANUALLY.

local ffi = require("ffi")

-- RayMob depends on Raylib types (Vector3, ...)
local _raylib = require("raylib")

local _cdef_ok, _cdef_err = pcall(ffi.cdef, [[

/* Base types + Raylib structs: provided by require("raylib") */

/* RayMob platform types */
typedef struct android_app android_app;
typedef struct JNIEnv JNIEnv;
typedef void *jobject;
/* PhysicsFS scalar types (PHYSFS_File is opaque above) */
typedef long long PHYSFS_sint64;
typedef unsigned long long PHYSFS_uint64;

/* Opaque internal types */

typedef struct PHYSFS_File PHYSFS_File;

/* Enums */

typedef enum {
    SENSOR_ACCELEROMETER = 0,
    SENSOR_GYROSCOPE = 1
} Sensor;

typedef enum {
    ORIENTATION_PORTRAIT = 0,
    ORIENTATION_LANDSCAPE = 1,
    ORIENTATION_PORTRAIT_REVERSED = 2,
    ORIENTATION_LANDSCAPE_REVERSED = 3,
    ORIENTATION_OTHER = -1
} Orientation;

typedef enum {
    RAYMOB_VFS_STORAGE_INTERNAL = 0,
    RAYMOB_VFS_STORAGE_EXTERNAL = 1,
    RAYMOB_VFS_STORAGE_USER = 2,
    RAYMOB_VFS_STORAGE_ASSETS = 3
} RaymobVFSStorage;

/* Callbacks */

typedef void (*Callback)(void);

typedef void (*RaymobLife0Fn)(void);
typedef void (*RaymobLife1iFn)(int);
typedef void (*RaymobLife2iFn)(int, int);

/* API */

struct android_app* GetAndroidApp(void);
JNIEnv* AttachCurrentThread(void);
void DetachCurrentThread(void);
jobject GetNativeLoaderInstance(void);
char* GetCacheDir(void);
void InitSensorManager(void);
Orientation GetScreenOrientation(void);
Vector3 GetAccelerotmerAxis(void);
Vector3 GetGyroscopeAxis(void);
void ShowSoftKeyboard(void);
void HideSoftKeyboard(void);
int GetLastSoftKeyCode(void);
unsigned short GetLastSoftKeyLabel(void);
int GetLastSoftKeyUnicode(void);
char GetLastSoftKeyChar(void);
void ClearLastSoftKey(void);
void InitCallBacks(void);
char* GetAppStoragePath(void);
bool RaymobInitVFS(void);
void RaymobShutdownVFS(void);
const char* RaymobGetUserStoragePath(void);
RaymobVFSStorage RaymobGetDefaultIOStorage(void);
const char* RaymobGetDefaultIOStorageName(void);
void RaymobClearGameRoot(void);
bool RaymobHasGameRoot(void);
const char* RaymobGetGameRootDir(void);
const char* RaymobGetGameRootSafAlias(void);
bool RaymobOpenFolder(void);
bool RaymobWaitOpenFolder(char* outAlias, size_t outAliasSize, int timeout_ms);
bool RaymobIsOpenFolderPending(void);
bool RaymobWasOpenFolderCancelled(void);
bool RaymobPollOpenFolder(char* outAlias, size_t outAliasSize);
void RaymobSafPump(void);
const char* RaymobGetLastOpenedFolder(void);
bool RaymobRestartApp(void);
int RaymobGetSafMountCount(void);
const char* RaymobGetSafMountAlias(int index);
const char* RaymobGetSafMountUri(const char* alias);
bool RaymobIsSafAlias(const char* alias);
bool RaymobUnmountSaf(const char* alias);
void RaymobSafInit(void);
void RaymobSafShutdown(void);
bool RaymobSafParsePath(const char* filename, char* outAlias, size_t aliasSize, const char** outRelative);
bool RaymobSafFileExists(const char* alias, const char* relativePath);
long long RaymobSafFileStamp(const char* alias, const char* relativePath);
unsigned char* RaymobSafLoadFileData(const char* alias, const char* relativePath, int* dataSize);
bool RaymobSafSaveFileData(const char* alias, const char* relativePath, const void* data, int dataSize);
char** RaymobSafListDirectory(const char* alias, const char* relativePath, int* count);
bool RaymobSafMakeDirectory(const char* alias, const char* relativePath);
bool RaymobSafDeleteFile(const char* alias, const char* relativePath);
void RaymobRegisterRaylibVFS(void);
PHYSFS_sint64 RaymobVFSFileRead(PHYSFS_File* file, void* buffer, PHYSFS_uint64 bytes);
PHYSFS_sint64 RaymobVFSFileWrite(PHYSFS_File* file, const void* buffer, PHYSFS_uint64 bytes);
bool RaymobVFSFileSeek(PHYSFS_File* file, PHYSFS_uint64 position);
PHYSFS_sint64 RaymobVFSFileTell(PHYSFS_File* file);
PHYSFS_sint64 RaymobVFSFileLength(PHYSFS_File* file);
bool RaymobVFSFileSetBuffer(PHYSFS_File* file, PHYSFS_uint64 bufferSize);
bool RaymobVFSFileFlush(PHYSFS_File* file);
bool RaymobVFSFileEOF(PHYSFS_File* file);
bool RaymobVFSFileClose(PHYSFS_File* file);
bool RaymobVFSFileIsOpen(PHYSFS_File* file);
int RaymobVFSGetFileLength(const char* filename);
long RaymobVFSGetFileModTime(const char* filename);
PHYSFS_sint64 RaymobVFSGetFileSize(const char* filename);
bool RaymobVFSRenameFile(const char* source, const char* destination);
bool RaymobVFSCopyFile(const char* source, const char* destination);
bool RaymobVFSMoveFile(const char* source, const char* destination);
char** RaymobVFSListDirectory(const char* directory, int* fileCount);
char** RaymobVFSListDirectoryEx(const char* directory, const char* filter, bool scanSubdirs, int* fileCount);
void RaymobVFSFreeDirectoryList(char** files, int fileCount);
int RaymobVFSGetDirectoryFileCount(const char* directory);
int RaymobVFSGetDirectoryFileCountEx(const char* directory, const char* filter, bool scanSubdirs);
char* RaymobVFSLoadFileText(const char* fileName);
bool RaymobVFSSaveFileText(const char* fileName, const char* text);
void RaymobSetDefaultSafAlias(const char* alias);
const char* RaymobGetDefaultSafAlias(void);
void RaymobSetScreenOrientation(int orientation);
void RaymobLockPortrait(void);
void RaymobLockLandscape(void);
void RaymobUnlockOrientation(void);
void RaymobLifecycleSetHandlers(RaymobLife0Fn pause_fn, RaymobLife0Fn resume_fn, RaymobLife2iFn resize_fn, RaymobLife1iFn focus_fn);
void RaymobInstallLifecycleHooks(void);


]])
if not _cdef_ok then
    -- main cdef failed; SAF minimal cdef is appended later
end


local raymob = {}

-- ========================================================
-- FFI helpers
-- ========================================================

function raymob.new(ctype, ...)
    return ffi.new(ctype, ...)
end

-- ========================================================
-- Enum constants
-- ========================================================

raymob.SENSOR_ACCELEROMETER = ffi.C.SENSOR_ACCELEROMETER
raymob.SENSOR_GYROSCOPE = ffi.C.SENSOR_GYROSCOPE
raymob.ORIENTATION_PORTRAIT = ffi.C.ORIENTATION_PORTRAIT
raymob.ORIENTATION_LANDSCAPE = ffi.C.ORIENTATION_LANDSCAPE
raymob.ORIENTATION_PORTRAIT_REVERSED = ffi.C.ORIENTATION_PORTRAIT_REVERSED
raymob.ORIENTATION_LANDSCAPE_REVERSED = ffi.C.ORIENTATION_LANDSCAPE_REVERSED
raymob.ORIENTATION_OTHER = ffi.C.ORIENTATION_OTHER
raymob.RAYMOB_VFS_STORAGE_INTERNAL = ffi.C.RAYMOB_VFS_STORAGE_INTERNAL
raymob.RAYMOB_VFS_STORAGE_EXTERNAL = ffi.C.RAYMOB_VFS_STORAGE_EXTERNAL
raymob.RAYMOB_VFS_STORAGE_USER = ffi.C.RAYMOB_VFS_STORAGE_USER
raymob.RAYMOB_VFS_STORAGE_ASSETS = ffi.C.RAYMOB_VFS_STORAGE_ASSETS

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
local _sv_Vector3, _sp_Vector3, _cp_Vector3, _sb_Vector3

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

local function _p_int(v, out)
    if v == nil then
        if out then return ffi.new('int[1]') end
        return nil
    end
    if _isc(v) then return v end
    if type(v) ~= 'table' then return v end
    local n = #v
    if n > 1 then
        local o = ffi.new('int[?]', n)
        for i = 1, n do o[i-1] = v[i] end
        return o
    end
    local o = ffi.new('int[1]')
    o[0] = v[1] or 0
    return o
end

local function _b_int(p, v)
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

rawset(raymob, 'GetAndroidApp', function()
    return ffi.C.GetAndroidApp()
end)

rawset(raymob, 'AttachCurrentThread', function()
    return ffi.C.AttachCurrentThread()
end)

rawset(raymob, 'DetachCurrentThread', function()
    ffi.C.DetachCurrentThread()
end)

rawset(raymob, 'GetNativeLoaderInstance', function()
    return ffi.C.GetNativeLoaderInstance()
end)

rawset(raymob, 'GetCacheDir', function()
    return _cstr(ffi.C.GetCacheDir())
end)

rawset(raymob, 'InitSensorManager', function()
    ffi.C.InitSensorManager()
end)

rawset(raymob, 'GetScreenOrientation', function()
    return ffi.C.GetScreenOrientation()
end)

rawset(raymob, 'GetAccelerotmerAxis', function()
    return ffi.C.GetAccelerotmerAxis()
end)

rawset(raymob, 'GetGyroscopeAxis', function()
    return ffi.C.GetGyroscopeAxis()
end)

rawset(raymob, 'ShowSoftKeyboard', function()
    ffi.C.ShowSoftKeyboard()
end)

rawset(raymob, 'HideSoftKeyboard', function()
    ffi.C.HideSoftKeyboard()
end)

rawset(raymob, 'GetLastSoftKeyCode', function()
    return ffi.C.GetLastSoftKeyCode()
end)

rawset(raymob, 'GetLastSoftKeyLabel', function()
    return ffi.C.GetLastSoftKeyLabel()
end)

rawset(raymob, 'GetLastSoftKeyUnicode', function()
    return ffi.C.GetLastSoftKeyUnicode()
end)

rawset(raymob, 'GetLastSoftKeyChar', function()
    return ffi.C.GetLastSoftKeyChar()
end)

rawset(raymob, 'ClearLastSoftKey', function()
    ffi.C.ClearLastSoftKey()
end)

rawset(raymob, 'InitCallBacks', function()
    ffi.C.InitCallBacks()
end)

rawset(raymob, 'GetAppStoragePath', function()
    return _cstr(ffi.C.GetAppStoragePath())
end)

rawset(raymob, 'RaymobInitVFS', function()
    return ffi.C.RaymobInitVFS()
end)

rawset(raymob, 'RaymobShutdownVFS', function()
    ffi.C.RaymobShutdownVFS()
end)

rawset(raymob, 'RaymobGetUserStoragePath', function()
    return _cstr(ffi.C.RaymobGetUserStoragePath())
end)

rawset(raymob, 'RaymobGetDefaultIOStorage', function()
    return ffi.C.RaymobGetDefaultIOStorage()
end)

rawset(raymob, 'RaymobGetDefaultIOStorageName', function()
    return _cstr(ffi.C.RaymobGetDefaultIOStorageName())
end)

rawset(raymob, 'RaymobClearGameRoot', function()
    ffi.C.RaymobClearGameRoot()
end)

rawset(raymob, 'RaymobHasGameRoot', function()
    return ffi.C.RaymobHasGameRoot()
end)

rawset(raymob, 'RaymobGetGameRootDir', function()
    return _cstr(ffi.C.RaymobGetGameRootDir())
end)

rawset(raymob, 'RaymobGetGameRootSafAlias', function()
    return _cstr(ffi.C.RaymobGetGameRootSafAlias())
end)

rawset(raymob, 'RaymobOpenFolder', function()
    return ffi.C.RaymobOpenFolder()
end)

rawset(raymob, 'RaymobWaitOpenFolder', function(a1, a2, a3)
    local _a1 = _pchar(a1, a2)
    local _o1 = (type(a1) ~= 'cdata')
    local _r = ffi.C.RaymobWaitOpenFolder(_a1, a2, a3)
    local _x_a1 = _o1 and _cstr(_a1) or nil
    return _r, _x_a1
end)

rawset(raymob, 'RaymobIsOpenFolderPending', function()
    return ffi.C.RaymobIsOpenFolderPending()
end)

rawset(raymob, 'RaymobWasOpenFolderCancelled', function()
    return ffi.C.RaymobWasOpenFolderCancelled()
end)

rawset(raymob, 'RaymobPollOpenFolder', function(a1, a2)
    local _a1 = _pchar(a1, a2)
    local _o1 = (type(a1) ~= 'cdata')
    local _r = ffi.C.RaymobPollOpenFolder(_a1, a2)
    local _x_a1 = _o1 and _cstr(_a1) or nil
    return _r, _x_a1
end)

rawset(raymob, 'RaymobSafPump', function()
    ffi.C.RaymobSafPump()
end)

rawset(raymob, 'RaymobGetLastOpenedFolder', function()
    return _cstr(ffi.C.RaymobGetLastOpenedFolder())
end)

rawset(raymob, 'RaymobRestartApp', function()
    return ffi.C.RaymobRestartApp()
end)

rawset(raymob, 'RaymobGetSafMountCount', function()
    return ffi.C.RaymobGetSafMountCount()
end)

rawset(raymob, 'RaymobGetSafMountAlias', function(a1)
    return _cstr(ffi.C.RaymobGetSafMountAlias(a1))
end)

rawset(raymob, 'RaymobGetSafMountUri', function(a1)
    return _cstr(ffi.C.RaymobGetSafMountUri(a1))
end)

rawset(raymob, 'RaymobIsSafAlias', function(a1)
    return ffi.C.RaymobIsSafAlias(a1)
end)

rawset(raymob, 'RaymobUnmountSaf', function(a1)
    return ffi.C.RaymobUnmountSaf(a1)
end)

rawset(raymob, 'RaymobSafInit', function()
    ffi.C.RaymobSafInit()
end)

rawset(raymob, 'RaymobSafShutdown', function()
    ffi.C.RaymobSafShutdown()
end)

rawset(raymob, 'RaymobSafParsePath', function(a1, a2, a3, a4)
    local _a2 = _pchar(a2, a3)
    local _o2 = (type(a2) ~= 'cdata')
    local _a4 = _pstrv(a4)
    local _r = ffi.C.RaymobSafParsePath(a1, _a2, a3, _a4)
    local _x_a2 = _o2 and _cstr(_a2) or nil
    return _r, _x_a2
end)

rawset(raymob, 'RaymobSafFileExists', function(a1, a2)
    return ffi.C.RaymobSafFileExists(a1, a2)
end)

rawset(raymob, 'RaymobSafFileStamp', function(a1, a2)
    return tonumber(ffi.C.RaymobSafFileStamp(a1, a2))
end)

rawset(raymob, 'RaymobSafLoadFileData', function(a1, a2, a3)
    local _a3 = _p_int(a3, true)
    local _r = ffi.C.RaymobSafLoadFileData(a1, a2, _a3)
    _b_int(_a3, a3)
    return _r
end)

rawset(raymob, 'RaymobSafSaveFileData', function(a1, a2, a3, a4)
    local _a3 = _pvoid(a3)
    return ffi.C.RaymobSafSaveFileData(a1, a2, _a3, a4)
end)

rawset(raymob, 'RaymobSafListDirectory', function(a1, a2, a3)
    local _a3 = _p_int(a3, true)
    local _r = ffi.C.RaymobSafListDirectory(a1, a2, _a3)
    _b_int(_a3, a3)
    if _r == nil or _r == ffi.NULL then return nil end
    local _n = tonumber(_a3[0]) or 0
    local _t = {}
    for i = 1, _n do
        local _s = _r[i-1]
        if _s ~= nil and _s ~= ffi.NULL then
            _t[i] = ffi.string(_s)
        end
    end
    ffi.C.RaymobVFSFreeDirectoryList(_r, _n)
    return _t
end)

rawset(raymob, 'RaymobSafMakeDirectory', function(a1, a2)
    return ffi.C.RaymobSafMakeDirectory(a1, a2)
end)

rawset(raymob, 'RaymobSafDeleteFile', function(a1, a2)
    return ffi.C.RaymobSafDeleteFile(a1, a2)
end)

rawset(raymob, 'RaymobRegisterRaylibVFS', function()
    ffi.C.RaymobRegisterRaylibVFS()
end)

rawset(raymob, 'RaymobVFSFileRead', function(a1, a2, a3)
    local _a2 = _pvoid(a2)
    local _r = tonumber(ffi.C.RaymobVFSFileRead(a1, _a2, a3))
    _bvoid(_a2, a2)
    return _r
end)

rawset(raymob, 'RaymobVFSFileWrite', function(a1, a2, a3)
    local _a2 = _pvoid(a2)
    return tonumber(ffi.C.RaymobVFSFileWrite(a1, _a2, a3))
end)

rawset(raymob, 'RaymobVFSFileSeek', function(a1, a2)
    return ffi.C.RaymobVFSFileSeek(a1, a2)
end)

rawset(raymob, 'RaymobVFSFileTell', function(a1)
    return tonumber(ffi.C.RaymobVFSFileTell(a1))
end)

rawset(raymob, 'RaymobVFSFileLength', function(a1)
    return tonumber(ffi.C.RaymobVFSFileLength(a1))
end)

rawset(raymob, 'RaymobVFSFileSetBuffer', function(a1, a2)
    return ffi.C.RaymobVFSFileSetBuffer(a1, a2)
end)

rawset(raymob, 'RaymobVFSFileFlush', function(a1)
    return ffi.C.RaymobVFSFileFlush(a1)
end)

rawset(raymob, 'RaymobVFSFileEOF', function(a1)
    return ffi.C.RaymobVFSFileEOF(a1)
end)

rawset(raymob, 'RaymobVFSFileClose', function(a1)
    return ffi.C.RaymobVFSFileClose(a1)
end)

rawset(raymob, 'RaymobVFSFileIsOpen', function(a1)
    return ffi.C.RaymobVFSFileIsOpen(a1)
end)

rawset(raymob, 'RaymobVFSGetFileLength', function(a1)
    return ffi.C.RaymobVFSGetFileLength(a1)
end)

rawset(raymob, 'RaymobVFSGetFileModTime', function(a1)
    return tonumber(ffi.C.RaymobVFSGetFileModTime(a1))
end)

rawset(raymob, 'RaymobVFSGetFileSize', function(a1)
    return tonumber(ffi.C.RaymobVFSGetFileSize(a1))
end)

rawset(raymob, 'RaymobVFSRenameFile', function(a1, a2)
    return ffi.C.RaymobVFSRenameFile(a1, a2)
end)

rawset(raymob, 'RaymobVFSCopyFile', function(a1, a2)
    return ffi.C.RaymobVFSCopyFile(a1, a2)
end)

rawset(raymob, 'RaymobVFSMoveFile', function(a1, a2)
    return ffi.C.RaymobVFSMoveFile(a1, a2)
end)

rawset(raymob, 'RaymobVFSListDirectory', function(a1, a2)
    local _a2 = _p_int(a2, true)
    local _r = ffi.C.RaymobVFSListDirectory(a1, _a2)
    _b_int(_a2, a2)
    if _r == nil or _r == ffi.NULL then return nil end
    local _n = tonumber(_a2[0]) or 0
    local _t = {}
    for i = 1, _n do
        local _s = _r[i-1]
        if _s ~= nil and _s ~= ffi.NULL then
            _t[i] = ffi.string(_s)
        end
    end
    ffi.C.RaymobVFSFreeDirectoryList(_r, _n)
    return _t
end)

rawset(raymob, 'RaymobVFSListDirectoryEx', function(a1, a2, a3, a4)
    local _a4 = _p_int(a4, true)
    local _r = ffi.C.RaymobVFSListDirectoryEx(a1, a2, a3, _a4)
    _b_int(_a4, a4)
    if _r == nil or _r == ffi.NULL then return nil end
    local _n = tonumber(_a4[0]) or 0
    local _t = {}
    for i = 1, _n do
        local _s = _r[i-1]
        if _s ~= nil and _s ~= ffi.NULL then
            _t[i] = ffi.string(_s)
        end
    end
    ffi.C.RaymobVFSFreeDirectoryList(_r, _n)
    return _t
end)

rawset(raymob, 'RaymobVFSFreeDirectoryList', function(a1, a2)
    local _a1 = _pstrv(a1)
    ffi.C.RaymobVFSFreeDirectoryList(_a1, a2)
end)

rawset(raymob, 'RaymobVFSGetDirectoryFileCount', function(a1)
    return ffi.C.RaymobVFSGetDirectoryFileCount(a1)
end)

rawset(raymob, 'RaymobVFSGetDirectoryFileCountEx', function(a1, a2, a3)
    return ffi.C.RaymobVFSGetDirectoryFileCountEx(a1, a2, a3)
end)

rawset(raymob, 'RaymobVFSLoadFileText', function(a1)
    return _cstr(ffi.C.RaymobVFSLoadFileText(a1))
end)

rawset(raymob, 'RaymobVFSSaveFileText', function(a1, a2)
    return ffi.C.RaymobVFSSaveFileText(a1, a2)
end)

rawset(raymob, 'RaymobSetDefaultSafAlias', function(a1)
    ffi.C.RaymobSetDefaultSafAlias(a1)
end)

rawset(raymob, 'RaymobGetDefaultSafAlias', function()
    return _cstr(ffi.C.RaymobGetDefaultSafAlias())
end)

rawset(raymob, 'RaymobSetScreenOrientation', function(a1)
    ffi.C.RaymobSetScreenOrientation(a1)
end)

rawset(raymob, 'RaymobLockPortrait', function()
    ffi.C.RaymobLockPortrait()
end)

rawset(raymob, 'RaymobLockLandscape', function()
    ffi.C.RaymobLockLandscape()
end)

rawset(raymob, 'RaymobUnlockOrientation', function()
    ffi.C.RaymobUnlockOrientation()
end)

rawset(raymob, 'RaymobLifecycleSetHandlers', function(a1, a2, a3, a4)
    local _a1 = _cb('RaymobLife0Fn', a1)
    local _a2 = _cb('RaymobLife0Fn', a2)
    local _a3 = _cb('RaymobLife2iFn', a3)
    local _a4 = _cb('RaymobLife1iFn', a4)
    ffi.C.RaymobLifecycleSetHandlers(_a1, _a2, _a3, _a4)
end)

rawset(raymob, 'RaymobInstallLifecycleHooks', function()
    ffi.C.RaymobInstallLifecycleHooks()
end)

-- ========================================================
-- Readonly module table
-- ========================================================

setmetatable(raymob, {
    __newindex = function()
        error("raymob table is readonly", 2)
    end
})


-- ========================================================
-- SAF FFI + short names (always; survives main cdef failure)
-- ========================================================
pcall(ffi.cdef, [[
  bool RaymobOpenFolder(void);
  bool RaymobWaitOpenFolder(char *outAlias, size_t outAliasSize, int timeout_ms);
  bool RaymobIsOpenFolderPending(void);
  bool RaymobWasOpenFolderCancelled(void);
  bool RaymobPollOpenFolder(char *outAlias, size_t outAliasSize);
  const char *RaymobGetLastOpenedFolder(void);
  int RaymobGetSafMountCount(void);
  const char *RaymobGetSafMountAlias(int index);
  const char *RaymobGetSafMountUri(const char *alias);
  bool RaymobIsSafAlias(const char *alias);
  bool RaymobUnmountSaf(const char *alias);
]])

do
    rawset(raymob, 'OpenFolder', function()
        return ffi.C.RaymobOpenFolder()
    end)
    rawset(raymob, 'WaitOpenFolder', function(timeout_ms)
        timeout_ms = timeout_ms or -1
        local buf = ffi.new('char[64]')
        local ok = ffi.C.RaymobWaitOpenFolder(buf, 64, timeout_ms)
        if ok == false or ok == 0 then
            return nil
        end
        return ffi.string(buf)
    end)
    rawset(raymob, 'IsOpenFolderPending', function()
        return ffi.C.RaymobIsOpenFolderPending()
    end)
    rawset(raymob, 'WasOpenFolderCancelled', function()
        return ffi.C.RaymobWasOpenFolderCancelled()
    end)
    rawset(raymob, 'GetLastOpenedFolder', function()
        local p = ffi.C.RaymobGetLastOpenedFolder()
        if p == nil or p == ffi.NULL then return nil end
        return ffi.string(p)
    end)
    rawset(raymob, 'GetSafMountCount', function()
        return tonumber(ffi.C.RaymobGetSafMountCount()) or 0
    end)
    rawset(raymob, 'GetSafMountAlias', function(index)
        local p = ffi.C.RaymobGetSafMountAlias(index)
        if p == nil or p == ffi.NULL then return nil end
        return ffi.string(p)
    end)
    rawset(raymob, 'IsSafAlias', function(alias)
        return ffi.C.RaymobIsSafAlias(alias)
    end)
    rawset(raymob, 'UnmountSaf', function(alias)
        return ffi.C.RaymobUnmountSaf(alias)
    end)
end


-- ========================================================
-- SAF FFI (forced post-process — must run after require("raylib"))
-- ========================================================
pcall(ffi.cdef, [[
  bool RaymobOpenFolder(void);
  bool RaymobWaitOpenFolder(char *outAlias, size_t outAliasSize, int timeout_ms);
  bool RaymobIsOpenFolderPending(void);
  bool RaymobWasOpenFolderCancelled(void);
  bool RaymobPollOpenFolder(char *outAlias, size_t outAliasSize);
  const char *RaymobGetLastOpenedFolder(void);
  int RaymobGetSafMountCount(void);
  const char *RaymobGetSafMountAlias(int index);
  const char *RaymobGetSafMountUri(const char *alias);
  bool RaymobIsSafAlias(const char *alias);
  bool RaymobUnmountSaf(const char *alias);
]])

if type(raymob) == "table" then
  rawset(raymob, "OpenFolder", function()
    return ffi.C.RaymobOpenFolder()
  end)
  rawset(raymob, "WaitOpenFolder", function(timeout_ms)
    timeout_ms = timeout_ms or -1
    local buf = ffi.new("char[64]")
    local ok = ffi.C.RaymobWaitOpenFolder(buf, 64, timeout_ms)
    if ok == false or ok == 0 then return nil end
    return ffi.string(buf)
  end)
  rawset(raymob, "IsOpenFolderPending", function()
    return ffi.C.RaymobIsOpenFolderPending()
  end)
  rawset(raymob, "WasOpenFolderCancelled", function()
    return ffi.C.RaymobWasOpenFolderCancelled()
  end)
  rawset(raymob, "GetLastOpenedFolder", function()
    local p = ffi.C.RaymobGetLastOpenedFolder()
    if p == nil or p == ffi.NULL then return nil end
    return ffi.string(p)
  end)
  rawset(raymob, "GetSafMountCount", function()
    return tonumber(ffi.C.RaymobGetSafMountCount()) or 0
  end)
  rawset(raymob, "GetSafMountAlias", function(index)
    local p = ffi.C.RaymobGetSafMountAlias(index)
    if p == nil or p == ffi.NULL then return nil end
    return ffi.string(p)
  end)
end

return raymob
