-- AUTO-GENERATED FILE. Do not edit manually.
-- Parsed by rlparser from core.h and its quoted includes.
local ffi = require("ffi")
require("ffi_types")

ffi.cdef[[
/* Opaque internal types */

typedef struct user_data user_data;

/* Enums */

typedef enum {
    SELENE_VFS_STORAGE_INTERNAL = 0,
    SELENE_VFS_STORAGE_EXTERNAL = 1,
    SELENE_VFS_STORAGE_USER = 2,
    SELENE_VFS_STORAGE_ASSETS = 3
} SeleneVFSStorage;

/* Callbacks */

typedef void (*SeleneEventCallback)(const char* event_name, const void* payload, size_t payload_size, void* user_data);

/* Type aliases */

typedef uint64_t SeleneEventListenerId;
typedef void SeleneVFSStream;

/* API */

int SeleneEventsInitialize(void);
void SeleneEventsShutdown(void);
void SeleneEventsPump(void);
uint64_t SeleneEventsSubscribe(const char* event_name, SeleneEventCallback callback, void*user_data);
int SeleneEventsUnsubscribe(uint64_t listener_id);
int SeleneEventsEmit(const char* event_name, const void* payload, size_t payload_size);
int SeleneVFSInitialize(void);
void SeleneVFSShutdown(void);
int SeleneVFSResolvePath(const char* path, char* out_path, size_t out_size);
int SeleneVFSResolvePathEx(const char* path, char* out_path, size_t out_size, SeleneVFSStorage* storage);
const char* SeleneVFSGetStorageName(SeleneVFSStorage storage);
void SeleneVFSSetDefaultIOStorage(SeleneVFSStorage storage);
SeleneVFSStorage SeleneVFSGetDefaultIOStorage(void);
void SeleneVFSSetGameRoot(SeleneVFSStorage storage, const char* relative_dir);
void SeleneVFSSetGameRootSAF(const char* alias, const char* relative_dir);
void SeleneVFSClearGameRoot(void);
int SeleneVFSHasGameRoot(void);
int SeleneVFSGetGameRootStorage(SeleneVFSStorage* storage);
const char* SeleneVFSGetGameRootDir(void);
const char* SeleneVFSGetGameRootSAFAlias(void);
void SeleneVFSSetDefaultSAFAlias(const char* alias);
const char* SeleneVFSGetDefaultSAFAlias(void);
int SeleneVFSSetUserStoragePath(const char* path);
const char* SeleneVFSGetUserStoragePath(void);
const char* SeleneVFSGetDefaultIOStorageName(void);
unsigned char* SeleneVFSLoadFileData(const char* path, int* bytes_read);
int SeleneVFSSaveFileData(const char* path, const void* data, int data_size);
int SeleneVFSFileExists(const char* path);
int SeleneVFSIsDirectory(const char* path);
int SeleneVFSMakeDirectory(const char* path);
int SeleneVFSDeleteFile(const char* path);
const char* SeleneVFSGetRealDir(const char* path);
int SeleneVFSRenameFile(const char* source, const char* destination);
int SeleneVFSCopyFile(const char* source, const char* destination);
int SeleneVFSMoveFile(const char* source, const char* destination);
int SeleneVFSGetFileLength(const char* path);
long SeleneVFSGetFileModTime(const char* path);
int64_t SeleneVFSGetFileSize(const char* path);
int SeleneVFSFileTextFindIndex(const char* path, const char* search);
int SeleneVFSFileTextReplace(const char* path, const char* search, const char* replacement);
char** SeleneVFSListDirectory(const char* directory, int* file_count);
char** SeleneVFSListDirectoryEx(const char* directory, const char* filter, int scan_subdirs, int* file_count);
void SeleneVFSFreeDirectoryList(char** files, int file_count);
int SeleneVFSGetDirectoryFileCount(const char* directory);
int SeleneVFSGetDirectoryFileCountEx(const char* directory, const char* filter, int scan_subdirs);
char* SeleneVFSLoadFileText(const char* path);
int SeleneVFSSaveFileText(const char* path, const char* text);
int SeleneVFSOpenFolder(void);
int SeleneVFSWaitOpenFolder(char* out_alias, size_t out_alias_size, int timeout_ms);
int SeleneVFSIsOpenFolderPending(void);
int SeleneVFSWasOpenFolderCancelled(void);
int SeleneVFSPollOpenFolder(char* out_alias, size_t out_alias_size);
void SeleneVFSPump(void);
const char* SeleneVFSGetLastOpenedFolder(void);
int SeleneVFSGetSafMountCount(void);
const char* SeleneVFSGetSafMountAlias(int index);
const char* SeleneVFSGetSafMountURI(const char* alias);
int SeleneVFSIsSafAlias(const char* alias);
int SeleneVFSSafParsePath(const char* path, char* out_alias, size_t alias_size, const char** out_relative);
int SeleneVFSUnmountSaf(const char* alias);
int SeleneVFSSafFileExists(const char* alias, const char* relative_path);
unsigned char* SeleneVFSSafLoadFileData(const char* alias, const char* relative_path, int* data_size);
int SeleneVFSSafSaveFileData(const char* alias, const char* relative_path, const void* data, int data_size);
char** SeleneVFSSafListDirectory(const char* alias, const char* relative_path, int* count);
int SeleneVFSSafMakeDirectory(const char* alias, const char* relative_path);
int SeleneVFSSafDeleteFile(const char* alias, const char* relative_path);
void* SeleneVFSOpenFile(const char* path, const char* mode);
int64_t SeleneVFSFileRead(void* stream, void* buffer, uint64_t bytes);
int64_t SeleneVFSFileWrite(void* stream, const void* buffer, uint64_t bytes);
int64_t SeleneVFSFileTell(void* stream);
int SeleneVFSFileSetBuffer(void* stream, uint64_t buffer_size);
int SeleneVFSFileIsOpen(void* stream);
int64_t SeleneVFSFileLength(void* stream);
int SeleneVFSFileSeek(void* stream, uint64_t position);
int SeleneVFSFileEOF(void* stream);
int SeleneVFSFileFlush(void* stream);
int SeleneVFSFileClose(void* stream);
int SeleneCoreInitialize(void);
void SeleneCoreShutdown(void);
void SeleneCorePump(void);
int SeleneCoreAndroidSetOrientation(int orientation);
int SeleneCoreAndroidGetOrientation(void);
int SeleneCoreAndroidGetRequestedOrientation(void);
void SeleneCoreAndroidSensorsInitialize(void);
void SeleneCoreAndroidSensorEnable(int sensor);
void SeleneCoreAndroidSensorDisable(int sensor);
int SeleneCoreAndroidSensorIsAvailable(int sensor);
void SeleneCoreAndroidGetAccelerometer(float* x, float* y, float* z);
void SeleneCoreAndroidGetGyroscope(float* x, float* y, float* z);
int SeleneCoreAndroidGetSafMountCount(void);
int SeleneCoreAndroidSetStartupGameAlias(const char* alias);
int SeleneCoreAndroidGetStartupGameAlias(char* out, size_t capacity);
int SeleneCoreAndroidExitApplication(int clear_startup_game);
int SeleneCoreAndroidShowSoftKeyboard(void);
int SeleneCoreAndroidHideSoftKeyboard(void);
int SeleneCoreAndroidGetLastSoftKeyCode(void);
int SeleneCoreAndroidGetLastSoftKeyLabel(void);
int SeleneCoreAndroidGetLastSoftKeyUnicode(void);
int SeleneCoreAndroidClearLastSoftKey(void);
int SeleneCoreAndroidShowToast(const char* text, int duration, int gravity, int background, int foreground);
int SeleneCoreAndroidShowNotificationJson(const char* json);
int SeleneCoreAndroidCancelNotification(int id);
int SeleneCoreAndroidCancelAllNotifications(void);
int SeleneCoreAndroidRequestNotificationPermission(void);
int SeleneCoreAndroidHasNotificationPermission(void);
int SeleneCoreAndroidConsumeNotificationReply(char* out, size_t capacity);
int SeleneCoreAndroidConsumeNotificationAction(char* out, size_t capacity);
float SeleneCoreAndroidGetAccelerometerX(void);
float SeleneCoreAndroidGetAccelerometerY(void);
float SeleneCoreAndroidGetAccelerometerZ(void);
float SeleneCoreAndroidGetGyroscopeX(void);
float SeleneCoreAndroidGetGyroscopeY(void);
float SeleneCoreAndroidGetGyroscopeZ(void);
int SeleneCoreTakeDroppedFile(char* out, size_t capacity);
const char* SeleneCoreGetPlatformName(void);
int SeleneCoreIsAndroid(void);
int SeleneCoreIsLinux(void);
int SeleneCoreIsWindows(void);
int SeleneCoreHasPlatformCapability(const char* capability);
size_t SeleneCoreGetPlatformCapabilityCount(void);
const char* SeleneCoreGetPlatformCapability(size_t index);
]]

local C = ffi.C
local M = {}
M["SELENE_VFS_STORAGE_INTERNAL"] = C["SELENE_VFS_STORAGE_INTERNAL"]
M["SELENE_VFS_STORAGE_EXTERNAL"] = C["SELENE_VFS_STORAGE_EXTERNAL"]
M["SELENE_VFS_STORAGE_USER"] = C["SELENE_VFS_STORAGE_USER"]
M["SELENE_VFS_STORAGE_ASSETS"] = C["SELENE_VFS_STORAGE_ASSETS"]
do local ok, value = pcall(function() return C["SeleneCoreAndroidCancelAllNotifications"] end); if ok then rawset(M, "SeleneCoreAndroidCancelAllNotifications", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidCancelNotification"] end); if ok then rawset(M, "SeleneCoreAndroidCancelNotification", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidClearLastSoftKey"] end); if ok then rawset(M, "SeleneCoreAndroidClearLastSoftKey", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidConsumeNotificationAction"] end); if ok then rawset(M, "SeleneCoreAndroidConsumeNotificationAction", function() local buffer = ffi.new('char[4096]'); if value(buffer, 4096) ~= 0 then return ffi.string(buffer) end; return nil end) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidConsumeNotificationReply"] end); if ok then rawset(M, "SeleneCoreAndroidConsumeNotificationReply", function() local buffer = ffi.new('char[4096]'); if value(buffer, 4096) ~= 0 then return ffi.string(buffer) end; return nil end) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidExitApplication"] end); if ok then rawset(M, "SeleneCoreAndroidExitApplication", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetAccelerometer"] end); if ok then rawset(M, "SeleneCoreAndroidGetAccelerometer", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetAccelerometerX"] end); if ok then rawset(M, "SeleneCoreAndroidGetAccelerometerX", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetAccelerometerY"] end); if ok then rawset(M, "SeleneCoreAndroidGetAccelerometerY", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetAccelerometerZ"] end); if ok then rawset(M, "SeleneCoreAndroidGetAccelerometerZ", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetGyroscope"] end); if ok then rawset(M, "SeleneCoreAndroidGetGyroscope", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetGyroscopeX"] end); if ok then rawset(M, "SeleneCoreAndroidGetGyroscopeX", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetGyroscopeY"] end); if ok then rawset(M, "SeleneCoreAndroidGetGyroscopeY", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetGyroscopeZ"] end); if ok then rawset(M, "SeleneCoreAndroidGetGyroscopeZ", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetLastSoftKeyCode"] end); if ok then rawset(M, "SeleneCoreAndroidGetLastSoftKeyCode", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetLastSoftKeyLabel"] end); if ok then rawset(M, "SeleneCoreAndroidGetLastSoftKeyLabel", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetLastSoftKeyUnicode"] end); if ok then rawset(M, "SeleneCoreAndroidGetLastSoftKeyUnicode", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetOrientation"] end); if ok then rawset(M, "SeleneCoreAndroidGetOrientation", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetRequestedOrientation"] end); if ok then rawset(M, "SeleneCoreAndroidGetRequestedOrientation", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetSafMountCount"] end); if ok then rawset(M, "SeleneCoreAndroidGetSafMountCount", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidGetStartupGameAlias"] end); if ok then rawset(M, "SeleneCoreAndroidGetStartupGameAlias", function() local buffer = ffi.new('char[256]'); if value(buffer, 256) ~= 0 then return ffi.string(buffer) end; return nil end) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidHasNotificationPermission"] end); if ok then rawset(M, "SeleneCoreAndroidHasNotificationPermission", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidHideSoftKeyboard"] end); if ok then rawset(M, "SeleneCoreAndroidHideSoftKeyboard", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidRequestNotificationPermission"] end); if ok then rawset(M, "SeleneCoreAndroidRequestNotificationPermission", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidSensorDisable"] end); if ok then rawset(M, "SeleneCoreAndroidSensorDisable", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidSensorEnable"] end); if ok then rawset(M, "SeleneCoreAndroidSensorEnable", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidSensorIsAvailable"] end); if ok then rawset(M, "SeleneCoreAndroidSensorIsAvailable", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidSensorsInitialize"] end); if ok then rawset(M, "SeleneCoreAndroidSensorsInitialize", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidSetOrientation"] end); if ok then rawset(M, "SeleneCoreAndroidSetOrientation", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidSetStartupGameAlias"] end); if ok then rawset(M, "SeleneCoreAndroidSetStartupGameAlias", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidShowNotificationJson"] end); if ok then rawset(M, "SeleneCoreAndroidShowNotificationJson", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidShowSoftKeyboard"] end); if ok then rawset(M, "SeleneCoreAndroidShowSoftKeyboard", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreAndroidShowToast"] end); if ok then rawset(M, "SeleneCoreAndroidShowToast", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreGetPlatformCapability"] end); if ok then rawset(M, "SeleneCoreGetPlatformCapability", function(...) local result = value(...); return result ~= nil and ffi.string(result) or nil end) end end\ndo local ok, value = pcall(function() return C["SeleneCoreGetPlatformCapabilityCount"] end); if ok then rawset(M, "SeleneCoreGetPlatformCapabilityCount", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreGetPlatformName"] end); if ok then rawset(M, "SeleneCoreGetPlatformName", function(...) local result = value(...); return result ~= nil and ffi.string(result) or nil end) end end\ndo local ok, value = pcall(function() return C["SeleneCoreHasPlatformCapability"] end); if ok then rawset(M, "SeleneCoreHasPlatformCapability", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreInitialize"] end); if ok then rawset(M, "SeleneCoreInitialize", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreIsAndroid"] end); if ok then rawset(M, "SeleneCoreIsAndroid", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreIsLinux"] end); if ok then rawset(M, "SeleneCoreIsLinux", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreIsWindows"] end); if ok then rawset(M, "SeleneCoreIsWindows", value) end end\ndo local ok, value = pcall(function() return C["SeleneCorePump"] end); if ok then rawset(M, "SeleneCorePump", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreShutdown"] end); if ok then rawset(M, "SeleneCoreShutdown", value) end end\ndo local ok, value = pcall(function() return C["SeleneCoreTakeDroppedFile"] end); if ok then rawset(M, "SeleneCoreTakeDroppedFile", function() local buffer = ffi.new('char[4096]'); local status = value(buffer, 4096); if status == -1 then return nil elseif status == 0 then return '' else return ffi.string(buffer) end end) end end\ndo local ok, value = pcall(function() return C["SeleneEventsEmit"] end); if ok then rawset(M, "SeleneEventsEmit", value) end end\ndo local ok, value = pcall(function() return C["SeleneEventsInitialize"] end); if ok then rawset(M, "SeleneEventsInitialize", value) end end\ndo local ok, value = pcall(function() return C["SeleneEventsPump"] end); if ok then rawset(M, "SeleneEventsPump", value) end end\ndo local ok, value = pcall(function() return C["SeleneEventsShutdown"] end); if ok then rawset(M, "SeleneEventsShutdown", value) end end\ndo local ok, value = pcall(function() return C["SeleneEventsSubscribe"] end); if ok then rawset(M, "SeleneEventsSubscribe", value) end end\ndo local ok, value = pcall(function() return C["SeleneEventsUnsubscribe"] end); if ok then rawset(M, "SeleneEventsUnsubscribe", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSClearGameRoot"] end); if ok then rawset(M, "SeleneVFSClearGameRoot", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSCopyFile"] end); if ok then rawset(M, "SeleneVFSCopyFile", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSDeleteFile"] end); if ok then rawset(M, "SeleneVFSDeleteFile", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileClose"] end); if ok then rawset(M, "SeleneVFSFileClose", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileEOF"] end); if ok then rawset(M, "SeleneVFSFileEOF", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileExists"] end); if ok then rawset(M, "SeleneVFSFileExists", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileFlush"] end); if ok then rawset(M, "SeleneVFSFileFlush", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileIsOpen"] end); if ok then rawset(M, "SeleneVFSFileIsOpen", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileLength"] end); if ok then rawset(M, "SeleneVFSFileLength", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileRead"] end); if ok then rawset(M, "SeleneVFSFileRead", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileSeek"] end); if ok then rawset(M, "SeleneVFSFileSeek", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileSetBuffer"] end); if ok then rawset(M, "SeleneVFSFileSetBuffer", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileTell"] end); if ok then rawset(M, "SeleneVFSFileTell", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileTextFindIndex"] end); if ok then rawset(M, "SeleneVFSFileTextFindIndex", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileTextReplace"] end); if ok then rawset(M, "SeleneVFSFileTextReplace", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFileWrite"] end); if ok then rawset(M, "SeleneVFSFileWrite", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSFreeDirectoryList"] end); if ok then rawset(M, "SeleneVFSFreeDirectoryList", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetDefaultIOStorage"] end); if ok then rawset(M, "SeleneVFSGetDefaultIOStorage", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetDefaultIOStorageName"] end); if ok then rawset(M, "SeleneVFSGetDefaultIOStorageName", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetDefaultSAFAlias"] end); if ok then rawset(M, "SeleneVFSGetDefaultSAFAlias", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetDirectoryFileCount"] end); if ok then rawset(M, "SeleneVFSGetDirectoryFileCount", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetDirectoryFileCountEx"] end); if ok then rawset(M, "SeleneVFSGetDirectoryFileCountEx", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetFileLength"] end); if ok then rawset(M, "SeleneVFSGetFileLength", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetFileModTime"] end); if ok then rawset(M, "SeleneVFSGetFileModTime", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetFileSize"] end); if ok then rawset(M, "SeleneVFSGetFileSize", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetGameRootDir"] end); if ok then rawset(M, "SeleneVFSGetGameRootDir", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetGameRootSAFAlias"] end); if ok then rawset(M, "SeleneVFSGetGameRootSAFAlias", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetGameRootStorage"] end); if ok then rawset(M, "SeleneVFSGetGameRootStorage", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetLastOpenedFolder"] end); if ok then rawset(M, "SeleneVFSGetLastOpenedFolder", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetRealDir"] end); if ok then rawset(M, "SeleneVFSGetRealDir", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetSafMountAlias"] end); if ok then rawset(M, "SeleneVFSGetSafMountAlias", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetSafMountCount"] end); if ok then rawset(M, "SeleneVFSGetSafMountCount", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetSafMountURI"] end); if ok then rawset(M, "SeleneVFSGetSafMountURI", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetStorageName"] end); if ok then rawset(M, "SeleneVFSGetStorageName", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSGetUserStoragePath"] end); if ok then rawset(M, "SeleneVFSGetUserStoragePath", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSHasGameRoot"] end); if ok then rawset(M, "SeleneVFSHasGameRoot", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSInitialize"] end); if ok then rawset(M, "SeleneVFSInitialize", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSIsDirectory"] end); if ok then rawset(M, "SeleneVFSIsDirectory", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSIsOpenFolderPending"] end); if ok then rawset(M, "SeleneVFSIsOpenFolderPending", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSIsSafAlias"] end); if ok then rawset(M, "SeleneVFSIsSafAlias", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSListDirectory"] end); if ok then rawset(M, "SeleneVFSListDirectory", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSListDirectoryEx"] end); if ok then rawset(M, "SeleneVFSListDirectoryEx", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSLoadFileData"] end); if ok then rawset(M, "SeleneVFSLoadFileData", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSLoadFileText"] end); if ok then rawset(M, "SeleneVFSLoadFileText", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSMakeDirectory"] end); if ok then rawset(M, "SeleneVFSMakeDirectory", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSMoveFile"] end); if ok then rawset(M, "SeleneVFSMoveFile", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSOpenFile"] end); if ok then rawset(M, "SeleneVFSOpenFile", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSOpenFolder"] end); if ok then rawset(M, "SeleneVFSOpenFolder", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSPollOpenFolder"] end); if ok then rawset(M, "SeleneVFSPollOpenFolder", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSPump"] end); if ok then rawset(M, "SeleneVFSPump", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSRenameFile"] end); if ok then rawset(M, "SeleneVFSRenameFile", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSResolvePath"] end); if ok then rawset(M, "SeleneVFSResolvePath", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSResolvePathEx"] end); if ok then rawset(M, "SeleneVFSResolvePathEx", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSafDeleteFile"] end); if ok then rawset(M, "SeleneVFSSafDeleteFile", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSafFileExists"] end); if ok then rawset(M, "SeleneVFSSafFileExists", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSafListDirectory"] end); if ok then rawset(M, "SeleneVFSSafListDirectory", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSafLoadFileData"] end); if ok then rawset(M, "SeleneVFSSafLoadFileData", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSafMakeDirectory"] end); if ok then rawset(M, "SeleneVFSSafMakeDirectory", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSafParsePath"] end); if ok then rawset(M, "SeleneVFSSafParsePath", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSafSaveFileData"] end); if ok then rawset(M, "SeleneVFSSafSaveFileData", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSaveFileData"] end); if ok then rawset(M, "SeleneVFSSaveFileData", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSaveFileText"] end); if ok then rawset(M, "SeleneVFSSaveFileText", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSetDefaultIOStorage"] end); if ok then rawset(M, "SeleneVFSSetDefaultIOStorage", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSetDefaultSAFAlias"] end); if ok then rawset(M, "SeleneVFSSetDefaultSAFAlias", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSetGameRoot"] end); if ok then rawset(M, "SeleneVFSSetGameRoot", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSetGameRootSAF"] end); if ok then rawset(M, "SeleneVFSSetGameRootSAF", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSSetUserStoragePath"] end); if ok then rawset(M, "SeleneVFSSetUserStoragePath", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSShutdown"] end); if ok then rawset(M, "SeleneVFSShutdown", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSUnmountSaf"] end); if ok then rawset(M, "SeleneVFSUnmountSaf", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSWaitOpenFolder"] end); if ok then rawset(M, "SeleneVFSWaitOpenFolder", value) end end\ndo local ok, value = pcall(function() return C["SeleneVFSWasOpenFolderCancelled"] end); if ok then rawset(M, "SeleneVFSWasOpenFolderCancelled", value) end end\nsetmetatable(M, {
    __index = function(_, name)
        error('Unknown Selene Core binding: ' .. tostring(name), 2)
    end,
    __newindex = function() error('Selene Core API is read-only', 2) end,
})
return M
