/*
 *  raymob License (MIT)
 *
 *  Copyright (c) 2023-2024 Le Juez Victor
 *
 *  Permission is hereby granted, free of charge, to any person obtaining a copy
 *  of this software and associated documentation files (the "Software"), to deal
 *  in the Software without restriction, including without limitation the rights
 *  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 *  copies of the Software, and to permit persons to whom the Software is
 *  furnished to do so, subject to the following conditions:
 *
 *  The above copyright notice and this permission notice shall be included in all
 *  copies or substantial portions of the Software.
 *
 *  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 *  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 *  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 *  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 *  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 *  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 *  SOFTWARE.
 */

#ifndef RAYMOB_H
#define RAYMOB_H


#include "android_native_app_glue.h"
#include "raylib.h"
#include "jni.h"

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>


/* ============================================================
 * ENUMS
 * ============================================================ */

typedef enum
{
    SENSOR_ACCELEROMETER = 0,
    SENSOR_GYROSCOPE     = 1,

} Sensor;


typedef enum
{
    ORIENTATION_PORTRAIT           = 0,
    ORIENTATION_LANDSCAPE          = 1,
    ORIENTATION_PORTRAIT_REVERSED  = 2,
    ORIENTATION_LANDSCAPE_REVERSED = 3,
    ORIENTATION_OTHER              = -1,

} Orientation;


/* ============================================================
 * Callback define
 * ============================================================ */

typedef void (*Callback)();


/* ============================================================
 * C / C++ compatibility
 * ============================================================ */

#if defined(__cplusplus)

extern "C"
{

#endif


/* ============================================================
 * Android application
 * ============================================================ */

/**
 * @brief Retrieves the Android application object.
 */
struct android_app *GetAndroidApp(void);


/* ============================================================
 * Helper functions
 * ============================================================ */

/**
 * @brief Attaches the current native thread to the Java VM
 *        environment.
 */
JNIEnv *AttachCurrentThread(void);


/**
 * @brief Detaches the current native thread from the Java VM.
 */
void DetachCurrentThread(void);


/**
 * @brief Returns a pointer to the class that initiated the
 *        native activity.
 */
jobject GetNativeLoaderInstance(void);


/**
 * @brief Gets the cache directory path of the Android
 *        application.
 */
char *GetCacheDir(void);


/**
 * @brief Reads a file from the cache directory.
 */
char *LoadCacheFile(
    const char *fileName
);


/**
 * @brief Gets a localized string resource by name L10N.
 */
char *GetL10NString(
    const char *value
);


/* ============================================================
 * Vibrator functions
 * ============================================================ */

void Vibrate(
    float seconds
);

void VibrateMS(
    uint64_t ms
);

void VibrateEx(
    float seconds,
    float intensity
);

void VibrateExMS(
    uint64_t ms,
    float intensity
);


/* ============================================================
 * Sensor functions
 * ============================================================ */

void InitSensorManager(void);

void EnableSensor(
    Sensor sensor
);

void DisableSensor(
    Sensor sensor
);

Orientation GetScreenOrientation(void);

Vector3 GetAccelerotmerAxis(void);

Vector3 GetGyroscopeAxis(void);


/* ============================================================
 * Soft Keyboard functions
 * ============================================================ */

void ShowSoftKeyboard(void);

void HideSoftKeyboard(void);

int GetLastSoftKeyCode(void);

unsigned short GetLastSoftKeyLabel(void);

int GetLastSoftKeyUnicode(void);

char GetLastSoftKeyChar(void);

void ClearLastSoftKey(void);

void SoftKeyboardEditText(
    char *text,
    unsigned int size
);

void KeepScreenOn(
    bool keepOn
);


/* ============================================================
 * Callback functions
 * ============================================================ */

void InitCallBacks(void);

void SetOnStartCallBack(
    Callback callback
);

void SetOnResumeCallBack(
    Callback callback
);

void SetOnPauseCallBack(
    Callback callback
);

void SetOnStopCallBack(
    Callback callback
);


/* ============================================================
 * App Storage functions
 * ============================================================ */

char *GetAppStoragePath(void);

void *ReadFromAppStorage(
    const char *filepath,
    int *size
);

bool WriteToAppStorage(
    const char *filepath,
    void *data,
    unsigned int size
);

bool IsFileExistsInAppStorage(
    const char *filepath
);

void RemoveFileInAppStorage(
    const char *filepath
);


/* ============================================================
 * VFS / PhysicsFS
 *
 * The Raymob VFS exposes four logical storage namespaces:
 *
 *     internal
 *     external
 *     user
 *     assets
 *
 * Read priority for unqualified paths:
 *
 *     internal
 *         ↓
 *     external
 *         ↓
 *     user
 *         ↓
 *     assets
 *
 * Explicit paths:
 *
 *     internal:file
 *     external:file
 *     user:file
 *     assets:file
 *
 * The VFS itself is implemented by vfs.c.
 * These declarations intentionally contain no Lua dependency.
 * ============================================================ */


/* ============================================================
 * PhysicsFS opaque file type
 *
 * We intentionally do not include physfs.h here.
 *
 * This keeps raymob.h lightweight and prevents the public
 * RayMob API from unnecessarily exposing all PhysicsFS
 * declarations.
 *
 * vfs.c includes the real physfs.h definition.
 * ============================================================ */

/*
 * Opaque PhysicsFS handle.
 * If physfs.h is already included, use its typedef.
 * Types must match physfs.h exactly (signed/unsigned long long).
 */
#ifndef _INCLUDE_PHYSFS_H_
typedef struct PHYSFS_File PHYSFS_File;
#endif


/* ============================================================
 * Storage identifiers
 * ============================================================ */

typedef enum
{
    RAYMOB_VFS_STORAGE_INTERNAL = 0,

    RAYMOB_VFS_STORAGE_EXTERNAL,

    RAYMOB_VFS_STORAGE_USER,

    RAYMOB_VFS_STORAGE_ASSETS

} RaymobVFSStorage;


/* ============================================================
 * VFS initialization / shutdown
 * ============================================================ */

/**
 * @brief Initializes the Raymob PhysicsFS virtual filesystem.
 *
 * Android:
 *
 *     internal -> application private storage
 *     external -> Android/data/<package>/files
 *     assets   -> APK
 *     user     -> configured later
 *
 * Desktop:
 *
 *     internal -> ./internal
 *     external -> ./external
 *     user     -> ./user
 *     assets   -> ./assets
 *
 * @return true on success.
 */
bool RaymobInitVFS(void);


/**
 * @brief Shuts down the Raymob PhysicsFS virtual filesystem.
 */
void RaymobShutdownVFS(void);


/* ============================================================
 * VFS path resolution
 * ============================================================ */

/**
 * @brief Resolves a file through the VFS.
 *
 * Unqualified paths use priority:
 *
 *     internal
 *     external
 *     user
 *     assets
 *
 * Explicit protocol paths access only the requested storage:
 *
 *     internal:file.txt
 *     external:file.txt
 *     user:file.txt
 *     assets:file.txt
 *
 * Compatible namespace/path syntax is also accepted:
 *
 *     internal/file.txt
 *     external/file.txt
 *     user/file.txt
 *     assets/file.txt
 *
 * @param filename Input VFS path.
 * @param outPath Buffer receiving the resolved PhysicsFS path.
 * @param maxLen Size of outPath.
 *
 * @return true if the file exists.
 */
bool RaymobResolveVFSPath(
    const char *filename,
    char *outPath,
    size_t maxLen
);


/**
 * @brief Resolves a file and reports which storage contains it.
 *
 * This is the preferred function when the caller needs to know
 * where the file was actually found.
 *
 * @param filename Input VFS path.
 * @param outPath Buffer receiving the resolved PhysicsFS path.
 * @param maxLen Size of outPath.
 * @param storage Receives the selected storage.
 *
 * @return true if the file exists.
 */
bool RaymobResolveVFSPathEx(
    const char *filename,
    char *outPath,
    size_t maxLen,
    RaymobVFSStorage *storage
);


/* ============================================================
 * Storage information
 * ============================================================ */

/**
 * @brief Returns the textual name of a VFS storage.
 *
 * Example:
 *
 *     "internal"
 *     "external"
 *     "user"
 *     "assets"
 */
const char *RaymobGetVFSStorageName(
    RaymobVFSStorage storage
);


/**
 * @brief Returns the currently configured physical user
 *        storage path, or NULL if user storage is unavailable.
 */
const char *RaymobGetUserStoragePath(void);


/**
 * @brief Configures the physical user storage path.
 *
 * On desktop this may be a normal filesystem directory.
 *
 * On Android this function is intended for a real filesystem
 * path. A SAF content:// URI requires a dedicated PHYSFS_Io
 * backend and should not be passed as a POSIX path.
 *
 * @param path Physical directory path.
 *
 * @return true if the storage was successfully mounted.
 */
bool RaymobSetUserStoragePath(
    const char *path
);


/* ============================================================
 * Default IO storage
 * ============================================================ */

/**
 * @brief Selects the default storage for unqualified writes.
 *
 * Example:
 *
 *     RaymobSetDefaultIOStorage(
 *         RAYMOB_VFS_STORAGE_EXTERNAL
 *     );
 *
 * Then:
 *
 *     SaveFileData("save.dat", ...)
 *
 * writes to:
 *
 *     external/save.dat
 */
void RaymobSetDefaultIOStorage(
    RaymobVFSStorage storage
);


/**
 * @brief Gets the current default IO storage.
 */
RaymobVFSStorage RaymobGetDefaultIOStorage(void);


/**
 * @brief Gets the textual name of the current default IO
 *        storage.
 */
const char *RaymobGetDefaultIOStorageName(void);


/* ============================================================
 * Game root
 *
 * The API bootstrap (selene/init.lua) calls these functions after
 * the root main.lua is resolved.  Unqualified reads start at the
 * game root and fall back to every other storage.
 * ============================================================ */

/**
 * @brief Sets the game root to a PhysicsFS storage + directory.
 *
 * @param storage Storage that contains main.lua.
 * @param relativeDir Directory of main.lua inside the storage
 *                    ("" when main.lua is at the storage root).
 */
void RaymobSetGameRoot(
    RaymobVFSStorage storage,
    const char *relativeDir
);


/**
 * @brief Sets the game root to a SAF mount alias + directory.
 */
void RaymobSetGameRootSaf(
    const char *alias,
    const char *relativeDir
);


/**
 * @brief Clears the game root.
 */
void RaymobClearGameRoot(void);


/**
 * @brief Returns true when a game root has been configured.
 */
bool RaymobHasGameRoot(void);


/**
 * @brief Gets the game root storage.
 *
 * @return false when no game root is configured.
 */
bool RaymobGetGameRootStorage(
    RaymobVFSStorage *storage
);


/**
 * @brief Gets the game root directory (never NULL).
 */
const char *RaymobGetGameRootDir(void);


/**
 * @brief Gets the game root SAF alias, or "" for PhysicsFS roots.
 */
const char *RaymobGetGameRootSafAlias(void);


/* ============================================================
 * VFS file access
 * ============================================================ */

/**
 * @brief Opens a file through the Raymob VFS.
 *
 * Supported basic modes:
 *
 *     r
 *     rb
 *     w
 *     wb
 *     a
 *     ab
 *
 * The path may be:
 *
 *     file.txt
 *     internal:file.txt
 *     external:file.txt
 *     user:file.txt
 *     assets:file.txt
 *
 * Unqualified writes use the default IO storage.
 *
 * @return PhysicsFS file handle, or NULL on failure.
 */
PHYSFS_File *RaymobVFSOpenFile(
    const char *filename,
    const char *mode
);


/* ============================================================
 * Raylib file callbacks
 * ============================================================ */

/**
 * @brief LoadFileData callback implementation using the Raymob
 *        VFS and PhysicsFS.
 */
unsigned char *RaymobVFSLoadFileData(
    const char *fileName,
    int *bytesRead
);


/**
 * @brief SaveFileData callback implementation using the Raymob
 *        VFS and PhysicsFS.
 */
bool RaymobVFSSaveFileData(
    const char *fileName,
    void *data,
    int dataSize
);


/* ============================================================
 * VFS filesystem operations
 * ============================================================ */

/**
 * @brief Checks whether a file exists through the VFS.
 *
 * Unqualified paths use the normal read priority.
 *
 * Explicit protocol paths access only the selected storage.
 */
bool RaymobVFSFileExists(
    const char *filename
);


/**
 * @brief Checks whether a VFS path represents a directory.
 */
bool RaymobVFSIsDirectory(
    const char *filename
);


/**
 * @brief Creates a directory through the VFS.
 *
 * Unqualified paths use the default IO storage.
 *
 * Explicit:
 *
 *     internal:
 *     external:
 *     user:
 *
 * select the storage directly.
 */
bool RaymobVFSMakeDirectory(
    const char *directory
);


/**
 * @brief Deletes a file through the VFS.
 *
 * Unqualified paths operate on the default IO storage.
 *
 * Explicit protocol paths select the storage directly.
 *
 * Assets are read-only on Android and therefore cannot be
 * deleted there.
 */
bool RaymobVFSDeleteFile(
    const char *filename
);


/**
 * @brief Returns the physical directory that provided a
 *        resolved VFS file.
 *
 * Returns NULL when the file cannot be resolved.
 */
const char *RaymobVFSGetRealDir(
    const char *filename
);


/* ============================================================
 * Raylib integration
 * ============================================================ */

/**
 * @brief Registers the Raymob VFS callbacks into Raylib.
 *
 * This redirects Raylib functions such as:
 *
 *     LoadFileData()
 *     SaveFileData()
 *     LoadImage()
 *     LoadTexture()
 *     LoadModel()
 *     etc.
 *
 * through the Raymob VFS.
 */

/* ============================================================
 * SAF (Storage Access Framework) – user-selected folders
 *
 * Each successful OpenFolder() registers a VFS alias equal to
 * the selected folder display name, e.g.:
 *
 *     Documents:save.dat
 *     Documents/save.dat
 *
 * Mirrors the built-in protocols:
 *
 *     assets:file
 *     internal:file
 * ============================================================ */

/**
 * @brief Launch the system folder picker (non-blocking).
 *
 * When the user selects a folder, SafFolder.onActivityResult calls into
 * native code and the VFS alias is registered automatically — no need to
 * poll from the game loop.
 *
 * Usage from Lua:
 *
 *     rm.OpenFolder()
 *     -- continue InitWindow / game loop as usual
 *
 * Optional: RaymobGetLastOpenedFolder() returns the last alias mounted.
 *
 * @return true if the picker was launched.
 */
bool RaymobOpenFolder(void);

/**
 * @brief Blocks until the user selects a folder (or cancels / times out).
 * Safe to call before InitWindow.
 * @param outAlias Optional buffer for the mounted alias name.
 * @param outAliasSize Size of outAlias.
 * @param timeout_ms Timeout in milliseconds; < 0 waits forever.
 */
bool RaymobWaitOpenFolder(char *outAlias, size_t outAliasSize, int timeout_ms);

/** @brief True while the system folder picker is still open. */
bool RaymobIsOpenFolderPending(void);

/** @brief True if the last picker session was cancelled by the user. */
bool RaymobWasOpenFolderCancelled(void);

/**
 * @brief Optional: complete a pending pick if the JNI callback did not run.
 * Prefer the automatic path from SafFolder.onActivityResult.
 */
bool RaymobPollOpenFolder(char *outAlias, size_t outAliasSize);

/** @brief Drain a pending picker result (also called from VFS path parse). */
void RaymobSafPump(void);

/** @brief Alias of the last folder mounted via OpenFolder, or NULL. */
const char *RaymobGetLastOpenedFolder(void);

/**
 * @brief Restarts the whole application process.
 *
 * Schedules a relaunch of the main activity and then terminates the
 * current process.  Useful for error screens and for reloading a game
 * after the Lua state was torn down.
 *
 * @return true if the restart request was delivered to Java.
 *         The process usually dies before this returns.
 */
bool RaymobRestartApp(void);

int RaymobGetSafMountCount(void);
const char *RaymobGetSafMountAlias(int index);
const char *RaymobGetSafMountUri(const char *alias);
bool RaymobIsSafAlias(const char *alias);
bool RaymobUnmountSaf(const char *alias);

void RaymobSafInit(void);
void RaymobSafShutdown(void);

bool RaymobSafParsePath(const char *filename, char *outAlias, size_t aliasSize, const char **outRelative);

bool RaymobSafFileExists(const char *alias, const char *relativePath);

/* Cheap change stamp (mtime + size) used by hot reload. -1 on failure. */
long long RaymobSafFileStamp(const char *alias, const char *relativePath);

unsigned char *RaymobSafLoadFileData(const char *alias, const char *relativePath, int *dataSize);

bool RaymobSafSaveFileData(const char *alias, const char *relativePath, const void *data, int dataSize);

char **RaymobSafListDirectory(const char *alias, const char *relativePath, int *count);

bool RaymobSafMakeDirectory(const char *alias, const char *relativePath);

bool RaymobSafDeleteFile(const char *alias, const char *relativePath);


void RaymobRegisterRaylibVFS(void);

/* ============================================================
 * VFS file handle I/O (PhysicsFS)
 * ============================================================ */

/* Match physfs.h exactly (not int64_t — on LP64 those differ from long long). */
#ifndef _INCLUDE_PHYSFS_H_
typedef unsigned long long PHYSFS_uint64;
typedef signed long long   PHYSFS_sint64;
#endif

PHYSFS_sint64 RaymobVFSFileRead(PHYSFS_File *file, void *buffer, PHYSFS_uint64 bytes);
PHYSFS_sint64 RaymobVFSFileWrite(PHYSFS_File *file, const void *buffer, PHYSFS_uint64 bytes);
bool RaymobVFSFileSeek(PHYSFS_File *file, PHYSFS_uint64 position);
PHYSFS_sint64 RaymobVFSFileTell(PHYSFS_File *file);
PHYSFS_sint64 RaymobVFSFileLength(PHYSFS_File *file);
bool RaymobVFSFileSetBuffer(PHYSFS_File *file, PHYSFS_uint64 bufferSize);
bool RaymobVFSFileFlush(PHYSFS_File *file);
bool RaymobVFSFileEOF(PHYSFS_File *file);
bool RaymobVFSFileClose(PHYSFS_File *file);
bool RaymobVFSFileIsOpen(PHYSFS_File *file);

int RaymobVFSGetFileLength(const char *filename);
long RaymobVFSGetFileModTime(const char *filename);
/* Alias used by main.c Lua VFS layer */
PHYSFS_sint64 RaymobVFSGetFileSize(const char *filename);

bool RaymobVFSRenameFile(const char *source, const char *destination);
bool RaymobVFSCopyFile(const char *source, const char *destination);
bool RaymobVFSMoveFile(const char *source, const char *destination);

char **RaymobVFSListDirectory(const char *directory, int *fileCount);
char **RaymobVFSListDirectoryEx(const char *directory, const char *filter, bool scanSubdirs, int *fileCount);
void RaymobVFSFreeDirectoryList(char **files, int fileCount);
int RaymobVFSGetDirectoryFileCount(const char *directory);
int RaymobVFSGetDirectoryFileCountEx(const char *directory, const char *filter, bool scanSubdirs);

char *RaymobVFSLoadFileText(const char *fileName);
bool RaymobVFSSaveFileText(const char *fileName, const char *text);

/* ============================================================
 * Default SAF IO alias (when main.lua loaded from SAF)
 * ============================================================ */

void RaymobSetDefaultSafAlias(const char *alias);
const char *RaymobGetDefaultSafAlias(void);

/* ============================================================
 * Screen orientation (Android DisplayManager)
 * ============================================================ */

void RaymobSetScreenOrientation(int orientation);
void RaymobLockPortrait(void);
void RaymobLockLandscape(void);
void RaymobUnlockOrientation(void);

/* ============================================================
 * Lifecycle hooks (pause / resume / resize)
 * ============================================================ */

typedef void (*RaymobLife0Fn)(void);
typedef void (*RaymobLife2iFn)(int, int);
void RaymobLifecycleSetHandlers(RaymobLife0Fn pause_fn, RaymobLife0Fn resume_fn, RaymobLife2iFn resize_fn);
void RaymobInstallLifecycleHooks(void);

/* ============================================================
 * C / C++ compatibility
 * ============================================================ */

#if defined(__cplusplus)
}
#endif

#endif /* RAYMOB_H */
