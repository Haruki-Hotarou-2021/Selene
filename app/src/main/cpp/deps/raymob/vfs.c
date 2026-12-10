#include "raymob.h"
#include "physfs.h"
#include "raylib.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <errno.h>
#include <limits.h>
#include <sys/stat.h>

#ifdef __ANDROID__

#include <android/log.h>

#define RAYMOB_VFS_LOG_TAG "RaymobVFS"

#define LOGI(...) \
    __android_log_print( \
        ANDROID_LOG_INFO, \
        RAYMOB_VFS_LOG_TAG, \
        __VA_ARGS__ \
    )

#define LOGE(...) \
    __android_log_print( \
        ANDROID_LOG_ERROR, \
        RAYMOB_VFS_LOG_TAG, \
        __VA_ARGS__ \
    )

#else

#define LOGI(...) \
    do \
    { \
        fprintf(stdout, "[RaymobVFS] " __VA_ARGS__); \
        fflush(stdout); \
    } while (0)

#define LOGE(...) \
    do \
    { \
        fprintf(stderr, "[RaymobVFS] " __VA_ARGS__); \
        fflush(stderr); \
    } while (0)

#endif


/* ============================================================
 * Configuration
 * ============================================================ */

#define RAYMOB_VFS_MAX_PATH 1024


/* ============================================================
 * Global state
 * ============================================================ */

static bool g_vfs_initialized = false;


/*
 * Physical filesystem paths.
 *
 * Android:
 *
 * internal:
 *   activity->internalDataPath
 *
 * external:
 *   activity->externalDataPath
 *
 * user:
 *   user-selected directory
 *
 * assets:
 *   empty on Android because assets live inside the APK.
 *
 * Desktop:
 *
 * internal/ external/ user/ assets/
 */
static char g_internal_path[RAYMOB_VFS_MAX_PATH] = { 0 };
static char g_external_path[RAYMOB_VFS_MAX_PATH] = { 0 };
static char g_user_path[RAYMOB_VFS_MAX_PATH] = { 0 };
static char g_assets_path[RAYMOB_VFS_MAX_PATH] = { 0 };


/*
 * Storage used for unqualified WRITE operations.
 *
 * Example:
 *
 *     SaveFileData("save.dat", ...)
 *
 *     io.open("save.dat", "w")
 *
 * do NOT search all storages for writes.
 */
static RaymobVFSStorage g_default_io_storage =
    RAYMOB_VFS_STORAGE_INTERNAL;


/*
 * The default storage may be locked by main.lua.
 *
 * It should normally be selected when main.lua is resolved.
 *
 * Assets are never used as a default write storage on Android.
 */
static bool g_default_io_storage_locked = false;

/* When main.lua is loaded from a SAF mount, unqualified IO uses this alias */
static char g_default_saf_alias[64] = {0};


/*
 * Game root.
 *
 * Set when the API bootstrap (selene/init.lua) loads the root
 * main.lua.  Unqualified reads start at this storage/directory and
 * only then fall back to the other storages.
 *
 * When the game was loaded from a SAF mount, g_game_root_saf_alias
 * holds the mount alias and g_game_root_storage is ignored for the
 * first lookup.
 */
static bool g_game_root_valid = false;
static RaymobVFSStorage g_game_root_storage =
    RAYMOB_VFS_STORAGE_INTERNAL;
static char g_game_root_dir[RAYMOB_VFS_MAX_PATH] = { 0 };
static char g_game_root_saf_alias[64] = { 0 };



/* ============================================================
 * Internal helper forward declarations
 *
 * These helpers are defined later in this translation unit but
 * are used by earlier functions.  Keeping the declarations
 * static here prevents implicit C99 declarations and ensures the
 * later static definitions have exactly the same linkage/type.
 * ============================================================ */

static const char *RaymobVFSStripLeadingSlashes(
    const char *path
);

static bool RaymobVFSIsSafeRelativePath(
    const char *path
);

static bool RaymobVFSParseProtocol(
    const char *filename,
    RaymobVFSStorage *storage,
    const char **relativePath
);

static bool RaymobVFSBuildVirtualPath(
    RaymobVFSStorage storage,
    const char *relativePath,
    char *outPath,
    size_t outSize
);

static bool RaymobVFSResolveSourcePath(
    const char *filename,
    char *virtualPath,
    size_t virtualPathSize,
    RaymobVFSStorage *storage
);

static bool RaymobVFSBuildQualifiedPath(
    RaymobVFSStorage storage,
    const char *relativePath,
    char *outPath,
    size_t outSize
);

static bool RaymobVFSVirtualToRelativePath(
    RaymobVFSStorage storage,
    const char *virtualPath,
    const char **relativePath
);


/* ============================================================
 * Public forward declarations
 *
 * These can also be placed in raymob.h.
 * Keeping the implementation here allows the current project
 * to continue compiling even before the header is updated.
 * ============================================================ */

bool RaymobResolveVFSPathEx(
    const char *filename,
    char *outPath,
    size_t maxLen,
    RaymobVFSStorage *storage
);

bool RaymobSetUserStoragePath(
    const char *path
);

const char *RaymobGetUserStoragePath(void);

void RaymobSetDefaultIOStorage(
    RaymobVFSStorage storage
);


void RaymobSetDefaultSafAlias(const char *alias)
{
    if (alias == NULL || alias[0] == '\0') {
        g_default_saf_alias[0] = '\0';
        return;
    }
    snprintf(g_default_saf_alias, sizeof(g_default_saf_alias), "%s", alias);
    LOGI("Default SAF IO alias set to '%s'\n", g_default_saf_alias);
}

const char *RaymobGetDefaultSafAlias(void)
{
    if (g_default_saf_alias[0] == '\0')
        return NULL;
    return g_default_saf_alias;
}

RaymobVFSStorage RaymobGetDefaultIOStorage(void);

const char *RaymobGetDefaultIOStorageName(void);

PHYSFS_File *RaymobVFSOpenFile(
    const char *filename,
    const char *mode
);

bool RaymobVFSDeleteFile(
    const char *filename
);

bool RaymobVFSFileExists(
    const char *filename
);

bool RaymobVFSIsDirectory(
    const char *filename
);

bool RaymobVFSMakeDirectory(
    const char *directory
);

const char *RaymobVFSGetRealDir(
    const char *filename
);

unsigned char *RaymobVFSLoadFileData(
    const char *fileName,
    int *bytesRead
);

bool RaymobVFSSaveFileData(
    const char *fileName,
    const void *data,
    int dataSize
);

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
char *RaymobVFSFileReadLine(PHYSFS_File *file, size_t *lineLength, bool keepNewline);
int RaymobVFSGetFileLength(const char *filename);
long RaymobVFSGetFileModTime(const char *filename);
bool RaymobVFSDeleteFile(const char *filename);
bool RaymobVFSRenameFile(const char *source, const char *destination);
bool RaymobVFSCopyFile(const char *source, const char *destination);
bool RaymobVFSMoveFile(const char *source, const char *destination);
int RaymobVFSFileTextReplace(const char *fileName, const char *search, const char *replacement);
int RaymobVFSFileTextFindIndex(const char *fileName, const char *search);
char **RaymobVFSListDirectory(const char *directory, int *fileCount);
char **RaymobVFSListDirectoryEx(const char *directory, const char *filter, bool scanSubdirs, int *fileCount);
void RaymobVFSFreeDirectoryList(char **files, int fileCount);
int RaymobVFSGetDirectoryFileCount(const char *directory);
int RaymobVFSGetDirectoryFileCountEx(const char *directory, const char *filter, bool scanSubdirs);
char *RaymobVFSLoadFileText(const char *fileName);
bool RaymobVFSSaveFileText(const char *fileName, const char *text);


/* ============================================================
 * Error helper
 * ============================================================ */

static const char *RaymobVFSLastError(void)
{
    const char *error =
        PHYSFS_getErrorByCode(
            PHYSFS_getLastErrorCode()
        );

    return
        error != NULL
            ? error
            : "unknown PhysicsFS error";
}


/* ============================================================
 * Storage name
 * ============================================================ */

static const char *RaymobVFSStorageName(
    RaymobVFSStorage storage
)
{
    switch (storage)
    {
        case RAYMOB_VFS_STORAGE_INTERNAL:
            return "internal";

        case RAYMOB_VFS_STORAGE_EXTERNAL:
            return "external";

        case RAYMOB_VFS_STORAGE_USER:
            return "user";

        case RAYMOB_VFS_STORAGE_ASSETS:
            return "assets";

        default:
            return "unknown";
    }
}


/* ============================================================
 * Public storage-name API
 * ============================================================ */

const char *RaymobGetVFSStorageName(
    RaymobVFSStorage storage
)
{
    return RaymobVFSStorageName(storage);
}


/* ============================================================
 * Storage physical path
 * ============================================================ */

static const char *RaymobVFSStoragePhysicalPath(
    RaymobVFSStorage storage
)
{
    switch (storage)
    {
        case RAYMOB_VFS_STORAGE_INTERNAL:
            return g_internal_path;

        case RAYMOB_VFS_STORAGE_EXTERNAL:
            return g_external_path;

        case RAYMOB_VFS_STORAGE_USER:
            return g_user_path;

        case RAYMOB_VFS_STORAGE_ASSETS:
            return g_assets_path;

        default:
            return NULL;
    }
}


/* ============================================================
 * Path helpers
 * ============================================================ */

static const char *RaymobVFSStripLeadingSlashes(
    const char *path
)
{
    if (path == NULL)
    {
        return "";
    }

    while (*path == '/')
    {
        ++path;
    }

    return path;
}


/* ============================================================
 * Join a game-root directory with a relative path
 * ============================================================ */

static bool RaymobVFSJoinRelative(
    const char *directory,
    const char *relativePath,
    char *outPath,
    size_t outSize
)
{
    if (
        relativePath == NULL ||
        outPath == NULL ||
        outSize == 0
    )
    {
        return false;
    }

    relativePath =
        RaymobVFSStripLeadingSlashes(
            relativePath
        );

    int written = 0;

    if (
        directory == NULL ||
        directory[0] == '\0'
    )
    {
        written =
            snprintf(
                outPath,
                outSize,
                "%s",
                relativePath
            );
    }
    else
    {
        written =
            snprintf(
                outPath,
                outSize,
                "%s/%s",
                RaymobVFSStripLeadingSlashes(directory),
                relativePath
            );
    }

    return
        written >= 0 &&
        (size_t)written < outSize;
}


static bool RaymobVFSGameRootRelative(
    const char *relativePath,
    char *outPath,
    size_t outSize
)
{
    if (
        !g_game_root_valid ||
        g_game_root_dir[0] == '\0'
    )
    {
        return false;
    }

    return RaymobVFSJoinRelative(
        g_game_root_dir,
        relativePath,
        outPath,
        outSize
    );
}


/* ============================================================
 * Path validation
 *
 * Prevent:
 *
 *     ../
 *     ./../
 *     absolute paths
 *
 * from escaping the VFS namespace.
 * ============================================================ */

static bool RaymobVFSIsSafeRelativePath(
    const char *path
)
{
    if (path == NULL)
    {
        return false;
    }

    if (path[0] == '/')
    {
        return false;
    }

    const char *cursor = path;

    while (*cursor != '\0')
    {
        const char *component_begin =
            cursor;

        while (
            *cursor != '\0' &&
            *cursor != '/'
        )
        {
            ++cursor;
        }

        size_t length =
            (size_t)(cursor - component_begin);

        if (
            length == 2 &&
            component_begin[0] == '.' &&
            component_begin[1] == '.'
        )
        {
            return false;
        }

        if (
            cursor[0] == '/' &&
            cursor[1] == '/' 
        )
        {
            return false;
        }

        if (*cursor == '/')
        {
            ++cursor;
        }
    }

    return true;
}


/* ============================================================
 * Protocol parsing
 *
 * Supported:
 *
 *     internal:file.txt
 *     external:file.txt
 *     user:file.txt
 *     assets:file.txt
 *
 * Compatibility:
 *
 *     internal/file.txt
 *     external/file.txt
 *     user/file.txt
 *     assets/file.txt
 *
 * The selene: protocol is NOT handled here because Selene is
 * an embedded Lua module system, not a PhysicsFS storage.
 * ============================================================ */

static bool RaymobVFSParseProtocol(
    const char *filename,
    RaymobVFSStorage *storage,
    const char **relativePath
)
{
    if (
        filename == NULL ||
        storage == NULL ||
        relativePath == NULL
    )
    {
        return false;
    }


    if (
        strncmp(
            filename,
            "internal:",
            9
        ) == 0
    )
    {
        *storage =
            RAYMOB_VFS_STORAGE_INTERNAL;

        *relativePath =
            filename + 9;

        return true;
    }


    if (
        strncmp(
            filename,
            "external:",
            9
        ) == 0
    )
    {
        *storage =
            RAYMOB_VFS_STORAGE_EXTERNAL;

        *relativePath =
            filename + 9;

        return true;
    }


    if (
        strncmp(
            filename,
            "user:",
            5
        ) == 0
    )
    {
        *storage =
            RAYMOB_VFS_STORAGE_USER;

        *relativePath =
            filename + 5;

        return true;
    }


    if (
        strncmp(
            filename,
            "assets:",
            7
        ) == 0
    )
    {
        *storage =
            RAYMOB_VFS_STORAGE_ASSETS;

        *relativePath =
            filename + 7;

        return true;
    }


    /*
     * Compatibility with explicit namespace/path syntax.
     */

    if (
        strncmp(
            filename,
            "internal/",
            9
        ) == 0
    )
    {
        *storage =
            RAYMOB_VFS_STORAGE_INTERNAL;

        *relativePath =
            filename + 9;

        return true;
    }


    if (
        strncmp(
            filename,
            "external/",
            9
        ) == 0
    )
    {
        *storage =
            RAYMOB_VFS_STORAGE_EXTERNAL;

        *relativePath =
            filename + 9;

        return true;
    }


    if (
        strncmp(
            filename,
            "user/",
            5
        ) == 0
    )
    {
        *storage =
            RAYMOB_VFS_STORAGE_USER;

        *relativePath =
            filename + 5;

        return true;
    }


    if (
        strncmp(
            filename,
            "assets/",
            7
        ) == 0
    )
    {
        *storage =
            RAYMOB_VFS_STORAGE_ASSETS;

        *relativePath =
            filename + 7;

        return true;
    }


    return false;
}


/* ============================================================
 * Build PhysicsFS virtual path
 *
 * Example:
 *
 *     storage = INTERNAL
 *     file    = "player.lua"
 *
 * returns:
 *
 *     internal/player.lua
 * ============================================================ */

static bool RaymobVFSBuildVirtualPath(
    RaymobVFSStorage storage,
    const char *relativePath,
    char *outPath,
    size_t outSize
)
{
    if (
        relativePath == NULL ||
        outPath == NULL ||
        outSize == 0
    )
    {
        return false;
    }


    relativePath =
        RaymobVFSStripLeadingSlashes(
            relativePath
        );


    if (!RaymobVFSIsSafeRelativePath(relativePath))
    {
        return false;
    }


    const char *storageName =
        RaymobVFSStorageName(
            storage
        );


    int written =
        snprintf(
            outPath,
            outSize,
            "%s/%s",
            storageName,
            relativePath
        );


    if (
        written < 0 ||
        (size_t)written >= outSize
    )
    {
        return false;
    }


    return true;
}


/* ============================================================
 * Check file in one storage
 * ============================================================ */

static bool RaymobVFSExistsInStorage(
    RaymobVFSStorage storage,
    const char *relativePath,
    char *outPath,
    size_t outSize
)
{
    char virtualPath[
        RAYMOB_VFS_MAX_PATH
    ];


    if (
        !RaymobVFSBuildVirtualPath(
            storage,
            relativePath,
            virtualPath,
            sizeof(virtualPath)
        )
    )
    {
        return false;
    }


    if (!PHYSFS_exists(virtualPath))
    {
        return false;
    }


    if (outPath != NULL)
    {
        if (
            outSize == 0 ||
            strlen(virtualPath) + 1 > outSize
        )
        {
            return false;
        }

        memcpy(
            outPath,
            virtualPath,
            strlen(virtualPath) + 1
        );
    }


    return true;
}


/* ============================================================
 * Resolve explicit storage
 * ============================================================ */

static bool RaymobVFSResolveExplicit(
    RaymobVFSStorage storage,
    const char *relativePath,
    char *outPath,
    size_t outSize
)
{
    if (
        storage == RAYMOB_VFS_STORAGE_USER &&
        g_user_path[0] == '\0'
    )
    {
        LOGE(
            "User storage is not configured.\n"
        );

        return false;
    }


#ifdef __ANDROID__

    if (
        storage == RAYMOB_VFS_STORAGE_ASSETS &&
        (relativePath == NULL ||
         relativePath[0] == '\0')
    )
    {
        return false;
    }

#endif


    return RaymobVFSExistsInStorage(
        storage,
        relativePath,
        outPath,
        outSize
    );
}


/* ============================================================
 * Resolve by priority
 *
 * ORDER:
 *
 *     1. internal   (writable app storage)
 *     2. external   (writable app external storage)
 *     3. user       (optional writable user storage)
 *     4. assets     (read-only bundled fallback)
 *
 * User-accessible storage takes precedence so an external game can
 * override the bundled demo.  When the game is found in assets the
 * default IO storage becomes internal (assets are read-only).
 *
 * SAF mounts are handled by the Lua loader before this resolver and
 * by the explicit-alias path parsing in the IO helpers.
 * ============================================================ */

static bool RaymobVFSResolvePriority(
    const char *relativePath,
    char *outPath,
    size_t outSize,
    RaymobVFSStorage *storage
)
{
    static const RaymobVFSStorage priority[] =
    {
        RAYMOB_VFS_STORAGE_INTERNAL,
        RAYMOB_VFS_STORAGE_EXTERNAL,
        RAYMOB_VFS_STORAGE_USER,
        RAYMOB_VFS_STORAGE_ASSETS
    };

    const char *cleanPath =
        RaymobVFSStripLeadingSlashes(
            relativePath
        );

    char rootedPath[RAYMOB_VFS_MAX_PATH];

    bool hasRootedPath =
        RaymobVFSGameRootRelative(
            cleanPath,
            rootedPath,
            sizeof(rootedPath)
        );

    bool rootIsSaf =
        g_game_root_valid &&
        g_game_root_saf_alias[0] != '\0';

    /*
     * 1. The storage that contains main.lua.
     *
     * The directory of main.lua is tried first, then the storage
     * root so shared resources keep working.
     */
    if (
        g_game_root_valid &&
        !rootIsSaf &&
        !(
            g_game_root_storage == RAYMOB_VFS_STORAGE_USER &&
            g_user_path[0] == '\0'
        )
    )
    {
        if (
            hasRootedPath &&
            RaymobVFSResolveExplicit(
                g_game_root_storage,
                rootedPath,
                outPath,
                outSize
            )
        )
        {
            if (storage != NULL)
            {
                *storage = g_game_root_storage;
            }

            return true;
        }

        if (
            RaymobVFSResolveExplicit(
                g_game_root_storage,
                cleanPath,
                outPath,
                outSize
            )
        )
        {
            if (storage != NULL)
            {
                *storage = g_game_root_storage;
            }

            return true;
        }
    }

    /*
     * 2. Every other storage, in the classic priority order.
     *
     * If the game root has a subdirectory, the same subdirectory is
     * tried in each storage before its root.
     */
    for (
        size_t i = 0;
        i <
        sizeof(priority) /
        sizeof(priority[0]);
        ++i
    )
    {
        RaymobVFSStorage current =
            priority[i];

        if (
            current == RAYMOB_VFS_STORAGE_USER &&
            g_user_path[0] == '\0'
        )
        {
            continue;
        }

        if (
            g_game_root_valid &&
            !rootIsSaf &&
            current == g_game_root_storage
        )
        {
            continue;
        }

        if (
            hasRootedPath &&
            RaymobVFSResolveExplicit(
                current,
                rootedPath,
                outPath,
                outSize
            )
        )
        {
            if (storage != NULL)
            {
                *storage = current;
            }

            return true;
        }

        if (
            RaymobVFSResolveExplicit(
                current,
                cleanPath,
                outPath,
                outSize
            )
        )
        {
            if (storage != NULL)
            {
                *storage = current;
            }

            return true;
        }
    }

    return false;
}


/* ============================================================
 * Public resolver with storage information
 * ============================================================ */

bool RaymobResolveVFSPathEx(
    const char *filename,
    char *outPath,
    size_t maxLen,
    RaymobVFSStorage *storage
)
{
    if (
        filename == NULL ||
        outPath == NULL ||
        maxLen == 0
    )
    {
        return false;
    }


    outPath[0] = '\0';


    /*
     * Explicit protocol.
     */

    RaymobVFSStorage explicitStorage;
    const char *relativePath = NULL;


    if (
        RaymobVFSParseProtocol(
            filename,
            &explicitStorage,
            &relativePath
        )
    )
    {
        bool found =
            RaymobVFSResolveExplicit(
                explicitStorage,
                relativePath,
                outPath,
                maxLen
            );


        if (found && storage != NULL)
        {
            *storage =
                explicitStorage;
        }


        return found;
    }


    /*
     * Normal unqualified path.
     *
     * Priority:
     *
     *     internal
     *     external
     *     user
     *     assets
     */

    return RaymobVFSResolvePriority(
        RaymobVFSStripLeadingSlashes(filename),
        outPath,
        maxLen,
        storage
    );
}


/* ============================================================
 * Backwards-compatible resolver
 * ============================================================ */

bool RaymobResolveVFSPath(
    const char *filename,
    char *outPath,
    size_t maxLen
)
{
    return RaymobResolveVFSPathEx(
        filename,
        outPath,
        maxLen,
        NULL
    );
}


/* ============================================================
 * Default Lua/application IO storage
 * ============================================================ */

void RaymobSetDefaultIOStorage(
    RaymobVFSStorage storage
)
{
    if (storage < RAYMOB_VFS_STORAGE_INTERNAL ||
        storage > RAYMOB_VFS_STORAGE_ASSETS)
    {
        return;
    }


    /*
     * Once selected by main.lua, do not automatically change
     * it because another Lua file was loaded from another
     * storage.
     */

    if (g_default_io_storage_locked)
    {
        LOGI(
            "Default IO storage is locked to %s.\n",
            RaymobVFSStorageName(
                g_default_io_storage
            )
        );

        return;
    }


#ifdef __ANDROID__

    /*
     * Assets are read-only on Android.
     *
     * Therefore:
     *
     *     main.lua in assets
     *
     * becomes:
     *
     *     default IO = internal
     */

    if (
        storage == RAYMOB_VFS_STORAGE_ASSETS
    )
    {
        storage =
            RAYMOB_VFS_STORAGE_INTERNAL;
    }

#endif


    /*
     * Never select user if it has not been configured.
     */

    if (
        storage == RAYMOB_VFS_STORAGE_USER &&
        g_user_path[0] == '\0'
    )
    {
        LOGE(
            "Cannot select user as default IO storage: "
            "user storage is not configured.\n"
        );

        return;
    }


    g_default_io_storage =
        storage;

    g_default_io_storage_locked =
        true;


    LOGI(
        "Default IO storage selected: %s\n",
        RaymobVFSStorageName(
            g_default_io_storage
        )
    );
}


/* ============================================================
 * Unlock default IO storage
 *
 * Mainly useful when restarting/reloading a game.
 * ============================================================ */

static void RaymobUnlockDefaultIOStorage(void)
{
    g_default_io_storage_locked =
        false;
}


/* ============================================================
 * Get default IO storage
 * ============================================================ */

RaymobVFSStorage RaymobGetDefaultIOStorage(void)
{
    return g_default_io_storage;
}


/* ============================================================
 * Get default IO storage name
 * ============================================================ */

const char *RaymobGetDefaultIOStorageName(void)
{
    return RaymobVFSStorageName(
        g_default_io_storage
    );
}


/* ============================================================
 * Game root
 *
 * The API bootstrap calls these functions after resolving the
 * root main.lua.  The directory passed here is the directory that
 * contains main.lua, relative to the storage (or SAF alias).
 * ============================================================ */

void RaymobSetGameRoot(
    RaymobVFSStorage storage,
    const char *relativeDir
)
{
    if (
        storage < RAYMOB_VFS_STORAGE_INTERNAL ||
        storage > RAYMOB_VFS_STORAGE_ASSETS
    )
    {
        storage =
            RAYMOB_VFS_STORAGE_INTERNAL;
    }

    g_game_root_valid = true;
    g_game_root_storage = storage;
    g_game_root_saf_alias[0] = '\0';

    snprintf(
        g_game_root_dir,
        sizeof(g_game_root_dir),
        "%s",
        relativeDir != NULL
            ? RaymobVFSStripLeadingSlashes(relativeDir)
            : ""
    );

    LOGI(
        "Game root set to %s:%s\n",
        RaymobVFSStorageName(storage),
        g_game_root_dir
    );
}


void RaymobSetGameRootSaf(
    const char *alias,
    const char *relativeDir
)
{
    if (
        alias == NULL ||
        alias[0] == '\0'
    )
    {
        RaymobClearGameRoot();
        return;
    }

    g_game_root_valid = true;
    g_game_root_storage =
        RAYMOB_VFS_STORAGE_USER;

    snprintf(
        g_game_root_saf_alias,
        sizeof(g_game_root_saf_alias),
        "%s",
        alias
    );

    snprintf(
        g_game_root_dir,
        sizeof(g_game_root_dir),
        "%s",
        relativeDir != NULL
            ? RaymobVFSStripLeadingSlashes(relativeDir)
            : ""
    );

    LOGI(
        "Game root set to SAF '%s':%s\n",
        g_game_root_saf_alias,
        g_game_root_dir
    );
}


void RaymobClearGameRoot(void)
{
    g_game_root_valid = false;
    g_game_root_storage =
        RAYMOB_VFS_STORAGE_INTERNAL;
    g_game_root_dir[0] = '\0';
    g_game_root_saf_alias[0] = '\0';
}


bool RaymobHasGameRoot(void)
{
    return g_game_root_valid;
}


bool RaymobGetGameRootStorage(
    RaymobVFSStorage *storage
)
{
    if (!g_game_root_valid)
    {
        return false;
    }

    if (storage != NULL)
    {
        *storage = g_game_root_storage;
    }

    return true;
}


const char *RaymobGetGameRootDir(void)
{
    return g_game_root_dir;
}


const char *RaymobGetGameRootSafAlias(void)
{
    return g_game_root_saf_alias;
}


/* ============================================================
 * Configure user storage
 *
 * IMPORTANT:
 *
 * This version receives an actual filesystem path.
 *
 * Example:
 *
 *     /storage/emulated/0/MyGame
 *
 * A SAF content:// URI cannot be mounted directly by this
 * function. For SAF we will need a PHYSFS_Io backend later.
 * ============================================================ */

bool RaymobSetUserStoragePath(
    const char *path
)
{
    if (
        path == NULL ||
        path[0] == '\0'
    )
    {
        return false;
    }


    /*
     * Remove previous user mount.
     */

    if (g_user_path[0] != '\0')
    {
        PHYSFS_unmount(
            g_user_path
        );
    }


    snprintf(
        g_user_path,
        sizeof(g_user_path),
        "%s",
        path
    );


    /*
     * A user-selected path must already exist.
     */

    if (
        !PHYSFS_mount(
            g_user_path,
            "user",
            1
        )
    )
    {
        LOGE(
            "Failed to mount user storage '%s': %s\n",
            g_user_path,
            RaymobVFSLastError()
        );


        g_user_path[0] = '\0';

        return false;
    }


    LOGI(
        "User storage mounted: %s\n",
        g_user_path
    );


    return true;
}


/* ============================================================
 * Get user storage path
 * ============================================================ */

const char *RaymobGetUserStoragePath(void)
{
    if (g_user_path[0] == '\0')
    {
        return NULL;
    }

    return g_user_path;
}


/* ============================================================
 * Make directory recursively in current write directory
 *
 * Example:
 *
 *     saves/slot1
 *
 * creates:
 *
 *     saves/
 *     saves/slot1/
 * ============================================================ */

static bool RaymobVFSMakeDirectoryRecursive(
    const char *directory
)
{
    if (
        directory == NULL ||
        directory[0] == '\0'
    )
    {
        return true;
    }


    char path[
        RAYMOB_VFS_MAX_PATH
    ];


    snprintf(
        path,
        sizeof(path),
        "%s",
        RaymobVFSStripLeadingSlashes(
            directory
        )
    );


    if (!RaymobVFSIsSafeRelativePath(path))
    {
        return false;
    }


    char *cursor =
        path;


    while (*cursor != '\0')
    {
        if (*cursor == '/')
        {
            *cursor = '\0';


            if (
                path[0] != '\0' &&
                !PHYSFS_exists(path)
            )
            {
                if (
                    !PHYSFS_mkdir(path)
                )
                {
                    /*
                     * It may already have been created
                     * by another operation.
                     */
                    if (!PHYSFS_exists(path))
                    {
                        LOGE(
                            "PHYSFS_mkdir('%s') failed: %s\n",
                            path,
                            RaymobVFSLastError()
                        );

                        return false;
                    }
                }
            }


            *cursor = '/';
        }


        ++cursor;
    }


    if (
        path[0] != '\0' &&
        !PHYSFS_exists(path)
    )
    {
        if (!PHYSFS_mkdir(path))
        {
            if (!PHYSFS_exists(path))
            {
                LOGE(
                    "PHYSFS_mkdir('%s') failed: %s\n",
                    path,
                    RaymobVFSLastError()
                );

                return false;
            }
        }
    }


    return true;
}


/* ============================================================
 * Select write directory
 * ============================================================ */

static bool RaymobVFSSelectWriteStorage(
    RaymobVFSStorage storage
)
{
#ifdef __ANDROID__

    if (
        storage == RAYMOB_VFS_STORAGE_ASSETS
    )
    {
        LOGE(
            "Assets are read-only on Android.\n"
        );

        return false;
    }

#endif


    const char *physicalPath =
        RaymobVFSStoragePhysicalPath(
            storage
        );


#ifdef __ANDROID__

    /*
     * Assets have no writable physical directory.
     */

    if (
        storage == RAYMOB_VFS_STORAGE_ASSETS
    )
    {
        return false;
    }

#endif


    if (
        physicalPath == NULL ||
        physicalPath[0] == '\0'
    )
    {
        LOGE(
            "No physical write directory is configured "
            "for storage '%s'.\n",
            RaymobVFSStorageName(
                storage
            )
        );

        return false;
    }


    if (
        !PHYSFS_setWriteDir(
            physicalPath
        )
    )
    {
        LOGE(
            "PHYSFS_setWriteDir('%s') failed: %s\n",
            physicalPath,
            RaymobVFSLastError()
        );

        return false;
    }


    return true;
}


/* ============================================================
 * Get parent directory from relative file path
 * ============================================================ */

static bool RaymobVFSGetParentDirectory(
    const char *relativePath,
    char *parent,
    size_t parentSize
)
{
    if (
        relativePath == NULL ||
        parent == NULL ||
        parentSize == 0
    )
    {
        return false;
    }


    parent[0] = '\0';


    const char *slash =
        strrchr(
            relativePath,
            '/'
        );


    if (slash == NULL)
    {
        return true;
    }


    size_t length =
        (size_t)(slash - relativePath);


    if (
        length + 1 >
        parentSize
    )
    {
        return false;
    }


    memcpy(
        parent,
        relativePath,
        length
    );


    parent[length] = '\0';


    return true;
}


/* ============================================================
 * Open file through VFS
 *
 * Supported modes:
 *
 *     r
 *     rb
 *     w
 *     wb
 *     a
 *     ab
 *     w+
 *     wb+
 *     a+
 *     ab+
 *
 * r+ is intentionally not supported because PhysicsFS does
 * not expose a generic read/write update handle matching
 * standard fopen semantics.
 * ============================================================ */

PHYSFS_File *RaymobVFSOpenFile(
    const char *filename,
    const char *mode
)
{
    if (
        filename == NULL ||
        mode == NULL
    )
    {
        return NULL;
    }


    RaymobVFSStorage storage;
    const char *relativePath = NULL;
    char rootedPath[RAYMOB_VFS_MAX_PATH];


    bool explicitStorage =
        RaymobVFSParseProtocol(
            filename,
            &storage,
            &relativePath
        );


    if (!explicitStorage)
    {
        storage =
            g_default_io_storage;

        relativePath =
            RaymobVFSStripLeadingSlashes(
                filename
            );

        if (
            RaymobVFSGameRootRelative(
                relativePath,
                rootedPath,
                sizeof(rootedPath)
            )
        )
        {
            relativePath = rootedPath;
        }
    }


    if (
        relativePath == NULL ||
        relativePath[0] == '\0'
    )
    {
        LOGE(
            "Cannot open empty filename.\n"
        );

        return NULL;
    }


    if (
        !RaymobVFSIsSafeRelativePath(
            relativePath
        )
    )
    {
        LOGE(
            "Unsafe path rejected: %s\n",
            filename
        );

        return NULL;
    }


    bool readMode =
        mode[0] == 'r';

    bool writeMode =
        mode[0] == 'w';

    bool appendMode =
        mode[0] == 'a';


    /*
     * --------------------------------------------------------
     * READ
     * --------------------------------------------------------
     */

    if (readMode)
    {
        char resolved[
            RAYMOB_VFS_MAX_PATH
        ];


        if (
            explicitStorage
        )
        {
            if (
                !RaymobVFSResolveExplicit(
                    storage,
                    relativePath,
                    resolved,
                    sizeof(resolved)
                )
            )
            {
                return NULL;
            }
        }
        else
        {
            if (
                !RaymobResolveVFSPathEx(
                    filename,
                    resolved,
                    sizeof(resolved),
                    &storage
                )
            )
            {
                return NULL;
            }
        }


        return PHYSFS_openRead(
            resolved
        );
    }


    /*
     * --------------------------------------------------------
     * WRITE / APPEND
     * --------------------------------------------------------
     */

    if (
        !writeMode &&
        !appendMode
    )
    {
        LOGE(
            "Unsupported file mode '%s' for '%s'.\n",
            mode,
            filename
        );

        return NULL;
    }


#ifdef __ANDROID__

    if (
        storage == RAYMOB_VFS_STORAGE_ASSETS
    )
    {
        LOGE(
            "Write rejected: Android assets are read-only: %s\n",
            filename
        );

        return NULL;
    }

#endif


    if (
        !RaymobVFSSelectWriteStorage(
            storage
        )
    )
    {
        return NULL;
    }


    /*
     * Create parent directories before opening.
     */

    char parent[
        RAYMOB_VFS_MAX_PATH
    ];


    if (
        !RaymobVFSGetParentDirectory(
            relativePath,
            parent,
            sizeof(parent)
        )
    )
    {
        return NULL;
    }


    if (
        parent[0] != '\0'
    )
    {
        if (
            !RaymobVFSMakeDirectoryRecursive(
                parent
            )
        )
        {
            return NULL;
        }
    }


    if (writeMode)
    {
        return PHYSFS_openWrite(
            relativePath
        );
    }


    return PHYSFS_openAppend(
        relativePath
    );
}



/* ============================================================
 * Generic VFS file-handle operations
 * ============================================================ */

PHYSFS_sint64 RaymobVFSFileRead(
    PHYSFS_File *file,
    void *buffer,
    PHYSFS_uint64 bytes
)
{
    if (file == NULL || (buffer == NULL && bytes != 0)) return -1;
    return PHYSFS_readBytes(file, buffer, bytes);
}

PHYSFS_sint64 RaymobVFSFileWrite(
    PHYSFS_File *file,
    const void *buffer,
    PHYSFS_uint64 bytes
)
{
    if (file == NULL || (buffer == NULL && bytes != 0)) return -1;
    return PHYSFS_writeBytes(file, buffer, bytes);
}

bool RaymobVFSFileSeek(
    PHYSFS_File *file,
    PHYSFS_uint64 position
)
{
    return file != NULL && PHYSFS_seek(file, position) != 0;
}

PHYSFS_sint64 RaymobVFSFileTell(
    PHYSFS_File *file
)
{
    return file != NULL ? PHYSFS_tell(file) : -1;
}

PHYSFS_sint64 RaymobVFSFileLength(
    PHYSFS_File *file
)
{
    return file != NULL ? PHYSFS_fileLength(file) : -1;
}

bool RaymobVFSFileSetBuffer(
    PHYSFS_File *file,
    PHYSFS_uint64 bufferSize
)
{
    return file != NULL && PHYSFS_setBuffer(file, bufferSize) != 0;
}

bool RaymobVFSFileFlush(
    PHYSFS_File *file
)
{
    return file != NULL && PHYSFS_flush(file) != 0;
}

bool RaymobVFSFileEOF(
    PHYSFS_File *file
)
{
    return file == NULL || PHYSFS_eof(file) != 0;
}

bool RaymobVFSFileClose(
    PHYSFS_File *file
)
{
    return file == NULL || PHYSFS_close(file) != 0;
}

bool RaymobVFSFileIsOpen(
    PHYSFS_File *file
)
{
    return file != NULL;
}

char *RaymobVFSFileReadLine(
    PHYSFS_File *file,
    size_t *lineLength,
    bool keepNewline
)
{
    if (lineLength != NULL) *lineLength = 0;
    if (file == NULL) return NULL;

    size_t capacity = 128;
    size_t length = 0;
    char *line = (char *)RL_MALLOC(capacity);
    if (line == NULL) return NULL;

    for (;;)
    {
        unsigned char ch = 0;
        PHYSFS_sint64 count = PHYSFS_readBytes(file, &ch, 1);

        if (count < 0)
        {
            RL_FREE(line);
            return NULL;
        }

        if (count == 0) break;

        if (length + 1 >= capacity)
        {
            size_t newCapacity = capacity * 2;
            if (newCapacity <= capacity)
            {
                RL_FREE(line);
                return NULL;
            }

            char *grown = (char *)RL_REALLOC(line, newCapacity);
            if (grown == NULL)
            {
                RL_FREE(line);
                return NULL;
            }

            line = grown;
            capacity = newCapacity;
        }

        line[length++] = (char)ch;

        if (ch == '\n') break;
    }

    if (length == 0)
    {
        RL_FREE(line);
        return NULL;
    }

    if (!keepNewline && line[length - 1] == '\n')
    {
        --length;
        if (length > 0 && line[length - 1] == '\r') --length;
    }

    line[length] = '\0';
    if (lineLength != NULL) *lineLength = length;
    return line;
}

/* ============================================================
 * Load entire file
 *
 * Used by Raylib.
 *
 * This function accepts:
 *
 *     foo.png
 *     internal:foo.png
 *     external:foo.png
 *     user:foo.png
 *     assets:foo.png
 *
 * Unqualified reads use:
 *
 *     internal
 *     external
 *     user
 *     assets
 * ============================================================ */

unsigned char *RaymobVFSLoadFileData(
    const char *fileName,
    int *bytesRead
)
{
    if (bytesRead != NULL)
    {
        *bytesRead = 0;
    }


    if (fileName == NULL)
    {
        return NULL;
    }


    /* SAF alias paths: FolderName:rel or FolderName/rel */
    {
        char safAlias[64];
        const char *safRel = NULL;

        if (
            RaymobSafParsePath(
                fileName,
                safAlias,
                sizeof(safAlias),
                &safRel
            )
        )
        {
            return RaymobSafLoadFileData(
                safAlias,
                safRel,
                bytesRead
            );
        }
    }

    /* Default SAF alias (main.lua loaded from SAF folder) */
    if (g_default_saf_alias[0] != '\0')
    {
        const char *rel = RaymobVFSStripLeadingSlashes(fileName);
        char rootedRel[RAYMOB_VFS_MAX_PATH];

        if (RaymobVFSGameRootRelative(rel, rootedRel, sizeof(rootedRel)))
        {
            unsigned char *data = RaymobSafLoadFileData(
                g_default_saf_alias,
                rootedRel,
                bytesRead
            );
            if (data != NULL)
                return data;
        }

        unsigned char *data = RaymobSafLoadFileData(
            g_default_saf_alias,
            rel,
            bytesRead
        );
        if (data != NULL)
            return data;
        /* fall through to other storages for reads */
    }

    char realPath[
        RAYMOB_VFS_MAX_PATH
    ];


    RaymobVFSStorage storage;


    if (
        !RaymobResolveVFSPathEx(
            fileName,
            realPath,
            sizeof(realPath),
            &storage
        )
    )
    {
        LOGE(
            "File not found: '%s'.\n",
            fileName
        );

        return NULL;
    }


    PHYSFS_File *file =
        PHYSFS_openRead(
            realPath
        );


    if (file == NULL)
    {
        LOGE(
            "PHYSFS_openRead('%s') failed: %s\n",
            realPath,
            RaymobVFSLastError()
        );

        return NULL;
    }


    PHYSFS_sint64 length =
        PHYSFS_fileLength(
            file
        );


    if (length < 0)
    {
        LOGE(
            "PHYSFS_fileLength('%s') failed: %s\n",
            realPath,
            RaymobVFSLastError()
        );

        PHYSFS_close(file);

        return NULL;
    }


    /*
     * Always allocate at least one byte.
     */
    size_t allocationSize =
        length > 0
            ? (size_t)length
            : 1;


    unsigned char *buffer =
        (unsigned char *)RL_MALLOC(
            allocationSize
        );


    if (buffer == NULL)
    {
        LOGE(
            "Failed to allocate %zu bytes for '%s'.\n",
            allocationSize,
            realPath
        );

        PHYSFS_close(file);

        return NULL;
    }


    if (length > 0)
    {
        PHYSFS_sint64 totalRead =
            0;


        unsigned char *cursor =
            buffer;


        while (
            totalRead < length
        )
        {
            PHYSFS_sint64 chunk =
                PHYSFS_readBytes(
                    file,
                    cursor + totalRead,
                    (PHYSFS_uint64)(
                        length - totalRead
                    )
                );


            if (chunk <= 0)
            {
                LOGE(
                    "PHYSFS_readBytes('%s') failed: %s\n",
                    realPath,
                    RaymobVFSLastError()
                );

                RL_FREE(buffer);
                PHYSFS_close(file);

                return NULL;
            }


            totalRead += chunk;
        }


        if (bytesRead != NULL)
        {
            *bytesRead =
                (int)totalRead;
        }
    }


    PHYSFS_close(file);


    LOGI(
        "Loaded '%s' from %s (%lld bytes).\n",
        fileName,
        RaymobVFSStorageName(storage),
        (long long)length
    );


    return buffer;
}


/* ============================================================
 * Save entire file
 *
 * Used by Raylib.
 *
 * Unqualified writes:
 *
 *     default IO storage
 *
 * Explicit:
 *
 *     internal:
 *     external:
 *     user:
 *     assets:
 * ============================================================ */

bool RaymobVFSSaveFileData(
    const char *fileName,
    const void *data,
    int dataSize
)
{
    if (
        fileName == NULL ||
        data == NULL ||
        dataSize < 0
    )
    {
        return false;
    }


    {
        char safAlias[64];
        const char *safRel = NULL;

        if (
            RaymobSafParsePath(
                fileName,
                safAlias,
                sizeof(safAlias),
                &safRel
            )
        )
        {
            return RaymobSafSaveFileData(
                safAlias,
                safRel,
                data,
                dataSize
            );
        }
    }


    RaymobVFSStorage storage;
    const char *relativePath = NULL;
    char rootedPath[RAYMOB_VFS_MAX_PATH];


    bool explicitStorage =
        RaymobVFSParseProtocol(
            fileName,
            &storage,
            &relativePath
        );


    if (!explicitStorage)
    {
        const char *cleanPath =
            RaymobVFSStripLeadingSlashes(
                fileName
            );

        if (g_default_saf_alias[0] != '\0')
        {
            if (
                RaymobVFSGameRootRelative(
                    cleanPath,
                    rootedPath,
                    sizeof(rootedPath)
                )
            )
            {
                return RaymobSafSaveFileData(
                    g_default_saf_alias,
                    rootedPath,
                    data,
                    dataSize
                );
            }

            return RaymobSafSaveFileData(
                g_default_saf_alias,
                cleanPath,
                data,
                dataSize
            );
        }

        storage =
            g_default_io_storage;

        if (
            RaymobVFSGameRootRelative(
                cleanPath,
                rootedPath,
                sizeof(rootedPath)
            )
        )
        {
            relativePath = rootedPath;
        }
        else
        {
            relativePath = cleanPath;
        }
    }


    if (
        relativePath == NULL ||
        relativePath[0] == '\0'
    )
    {
        return false;
    }


    if (
        !RaymobVFSIsSafeRelativePath(
            relativePath
        )
    )
    {
        LOGE(
            "Unsafe write path rejected: '%s'.\n",
            fileName
        );

        return false;
    }


#ifdef __ANDROID__

    if (
        storage == RAYMOB_VFS_STORAGE_ASSETS
    )
    {
        LOGE(
            "Cannot write to Android assets: '%s'.\n",
            fileName
        );

        return false;
    }

#endif


    if (
        !RaymobVFSSelectWriteStorage(
            storage
        )
    )
    {
        return false;
    }


    /*
     * Create parent directories.
     */

    char parent[
        RAYMOB_VFS_MAX_PATH
    ];


    if (
        !RaymobVFSGetParentDirectory(
            relativePath,
            parent,
            sizeof(parent)
        )
    )
    {
        return false;
    }


    if (
        parent[0] != '\0'
    )
    {
        if (
            !RaymobVFSMakeDirectoryRecursive(
                parent
            )
        )
        {
            return false;
        }
    }


    PHYSFS_File *file =
        PHYSFS_openWrite(
            relativePath
        );


    if (file == NULL)
    {
        LOGE(
            "PHYSFS_openWrite('%s') failed: %s\n",
            relativePath,
            RaymobVFSLastError()
        );

        return false;
    }


    PHYSFS_sint64 written =
        0;


    while (
        written < dataSize
    )
    {
        PHYSFS_sint64 chunk =
            PHYSFS_writeBytes(
                file,
                (const unsigned char *)data + written,
                (PHYSFS_uint64)(
                    dataSize - written
                )
            );


        if (chunk <= 0)
        {
            LOGE(
                "PHYSFS_writeBytes('%s') failed: %s\n",
                relativePath,
                RaymobVFSLastError()
            );

            PHYSFS_close(file);

            return false;
        }


        written += chunk;
    }


    if (
        !PHYSFS_flush(
            file
        )
    )
    {
        LOGE(
            "PHYSFS_flush('%s') failed: %s\n",
            relativePath,
            RaymobVFSLastError()
        );
    }


    PHYSFS_close(file);


    LOGI(
        "Saved '%s' to %s (%d bytes).\n",
        fileName,
        RaymobVFSStorageName(storage),
        dataSize
    );


    return written == dataSize;
}



/* ============================================================
 * Text file operations
 * ============================================================ */

int RaymobVFSFileTextFindIndex(
    const char *fileName,
    const char *search
)
{
    if (!fileName || !search) return -1;

    int dataSize = 0;
    unsigned char *data = RaymobVFSLoadFileData(fileName, &dataSize);
    if (!data) return -1;

    char *text = (char *)RL_MALLOC((size_t)dataSize + 1);
    if (!text)
    {
        RL_FREE(data);
        return -1;
    }

    if (dataSize > 0) memcpy(text, data, (size_t)dataSize);
    text[dataSize] = '\0';

    const char *found = strstr(text, search);
    int index = found ? (int)(found - text) : -1;

    RL_FREE(text);
    RL_FREE(data);
    return index;
}

int RaymobVFSFileTextReplace(
    const char *fileName,
    const char *search,
    const char *replacement
)
{
    if (!fileName || !search || !replacement || search[0] == '\0') return 0;

    int dataSize = 0;
    unsigned char *data = RaymobVFSLoadFileData(fileName, &dataSize);
    if (!data) return 0;

    char *text = (char *)RL_MALLOC((size_t)dataSize + 1);
    if (!text)
    {
        RL_FREE(data);
        return 0;
    }

    if (dataSize > 0) memcpy(text, data, (size_t)dataSize);
    text[dataSize] = '\0';

    const size_t searchLen = strlen(search);
    const size_t replacementLen = strlen(replacement);

    size_t count = 0;
    const char *scan = text;
    while ((scan = strstr(scan, search)) != NULL)
    {
        ++count;
        scan += searchLen;
    }

    if (count == 0)
    {
        RL_FREE(text);
        RL_FREE(data);
        return 0;
    }

    size_t newSize = (size_t)dataSize;

    if (replacementLen > searchLen)
    {
        size_t delta = replacementLen - searchLen;
        if (count > (SIZE_MAX - newSize) / delta)
        {
            RL_FREE(text);
            RL_FREE(data);
            return 0;
        }
        newSize += count * delta;
    }
    else
    {
        newSize -= count * (searchLen - replacementLen);
    }

    if (newSize > (size_t)INT_MAX)
    {
        RL_FREE(text);
        RL_FREE(data);
        return 0;
    }

    char *result = (char *)RL_MALLOC(newSize + 1);
    if (!result)
    {
        RL_FREE(text);
        RL_FREE(data);
        return 0;
    }

    const char *src = text;
    char *dst = result;

    while (*src != '\0')
    {
        const char *match = strstr(src, search);
        if (!match)
        {
            size_t remaining = strlen(src);
            memcpy(dst, src, remaining);
            dst += remaining;
            break;
        }

        size_t before = (size_t)(match - src);
        memcpy(dst, src, before);
        dst += before;
        memcpy(dst, replacement, replacementLen);
        dst += replacementLen;
        src = match + searchLen;
    }

    *dst = '\0';

    char sourceVirtual[RAYMOB_VFS_MAX_PATH];
    RaymobVFSStorage storage;
    bool resolved = RaymobVFSResolveSourcePath(
        fileName,
        sourceVirtual,
        sizeof(sourceVirtual),
        &storage
    );

    bool saved = false;

    if (resolved)
    {
        const char *relative = NULL;
        if (RaymobVFSVirtualToRelativePath(storage, sourceVirtual, &relative))
        {
            char qualified[RAYMOB_VFS_MAX_PATH];
            if (RaymobVFSBuildQualifiedPath(storage, relative, qualified, sizeof(qualified)))
            {
                saved = RaymobVFSSaveFileData(
                    qualified,
                    result,
                    (int)newSize
                );
            }
        }
    }

    RL_FREE(result);
    RL_FREE(text);
    RL_FREE(data);

    return saved ? (int)count : 0;
}



/* ============================================================
 * File exists
 *
 * Unqualified:
 *
 *     priority search
 *
 * Explicit:
 *
 *     direct storage
 * ============================================================ */

bool RaymobVFSFileExists(
    const char *filename
)
{
    if (filename == NULL)
    {
        return false;
    }


    {
        char safAlias[64];
        const char *safRel = NULL;

        if (
            RaymobSafParsePath(
                filename,
                safAlias,
                sizeof(safAlias),
                &safRel
            )
        )
        {
            return RaymobSafFileExists(
                safAlias,
                safRel
            );
        }
    }

    if (g_default_saf_alias[0] != '\0')
    {
        const char *rel = RaymobVFSStripLeadingSlashes(filename);
        char rootedRel[RAYMOB_VFS_MAX_PATH];

        if (RaymobVFSGameRootRelative(rel, rootedRel, sizeof(rootedRel)) &&
            RaymobSafFileExists(g_default_saf_alias, rootedRel))
            return true;

        if (RaymobSafFileExists(g_default_saf_alias, rel))
            return true;
    }

    char path[
        RAYMOB_VFS_MAX_PATH
    ];


    return RaymobResolveVFSPath(
        filename,
        path,
        sizeof(path)
    );
}


/* ============================================================
 * Is directory
 * ============================================================ */

bool RaymobVFSIsDirectory(
    const char *filename
)
{
    char path[
        RAYMOB_VFS_MAX_PATH
    ];


    if (
        !RaymobResolveVFSPath(
            filename,
            path,
            sizeof(path)
        )
    )
    {
        return false;
    }


    PHYSFS_Stat stat;


    if (
        !PHYSFS_stat(
            path,
            &stat
        )
    )
    {
        return false;
    }


    return
        stat.filetype ==
        PHYSFS_FILETYPE_DIRECTORY;
}


/* ============================================================
 * Make directory
 *
 * Unqualified:
 *
 *     default IO storage
 *
 * Explicit:
 *
 *     internal:
 *     external:
 *     user:
 *
 * Assets:
 *
 *     rejected on Android
 * ============================================================ */

bool RaymobVFSMakeDirectory(
    const char *directory
)
{
    if (
        directory == NULL ||
        directory[0] == '\0'
    )
    {
        return false;
    }


    RaymobVFSStorage storage;
    const char *relativePath = NULL;
    char rootedPath[RAYMOB_VFS_MAX_PATH];


    bool explicitStorage =
        RaymobVFSParseProtocol(
            directory,
            &storage,
            &relativePath
        );


    if (!explicitStorage)
    {
        const char *cleanPath =
            RaymobVFSStripLeadingSlashes(
                directory
            );

        if (g_default_saf_alias[0] != '\0')
        {
            if (
                RaymobVFSGameRootRelative(
                    cleanPath,
                    rootedPath,
                    sizeof(rootedPath)
                )
            )
            {
                return RaymobSafMakeDirectory(
                    g_default_saf_alias,
                    rootedPath
                );
            }

            return RaymobSafMakeDirectory(
                g_default_saf_alias,
                cleanPath
            );
        }

        storage =
            g_default_io_storage;

        if (
            RaymobVFSGameRootRelative(
                cleanPath,
                rootedPath,
                sizeof(rootedPath)
            )
        )
        {
            relativePath = rootedPath;
        }
        else
        {
            relativePath = cleanPath;
        }
    }


#ifdef __ANDROID__

    if (
        storage == RAYMOB_VFS_STORAGE_ASSETS
    )
    {
        LOGE(
            "Cannot create directory in Android assets: '%s'.\n",
            directory
        );

        return false;
    }

#endif


    if (
        !RaymobVFSSelectWriteStorage(
            storage
        )
    )
    {
        return false;
    }


    return RaymobVFSMakeDirectoryRecursive(
        relativePath
    );
}



/* ============================================================
 * Operation path helpers
 * ============================================================ */

static bool RaymobVFSResolveSourcePath(
    const char *filename,
    char *virtualPath,
    size_t virtualPathSize,
    RaymobVFSStorage *storage
)
{
    if (!filename || !virtualPath || virtualPathSize == 0) return false;

    RaymobVFSStorage parsedStorage;
    const char *relative = NULL;

    if (RaymobVFSParseProtocol(filename, &parsedStorage, &relative))
    {
        if (!RaymobVFSResolveExplicit(parsedStorage, relative, virtualPath, virtualPathSize)) return false;
        if (storage) *storage = parsedStorage;
        return true;
    }

    return RaymobResolveVFSPathEx(filename, virtualPath, virtualPathSize, storage);
}

static bool RaymobVFSResolveDestinationPath(
    const char *filename,
    RaymobVFSStorage *storage,
    const char **relativePath,
    char *relativeBuffer,
    size_t relativeBufferSize
)
{
    if (!filename || !storage || !relativePath || !relativeBuffer || relativeBufferSize == 0) return false;

    if (!RaymobVFSParseProtocol(filename, storage, relativePath))
    {
        *storage = g_default_io_storage;

        const char *cleanPath =
            RaymobVFSStripLeadingSlashes(filename);

        if (RaymobVFSGameRootRelative(cleanPath, relativeBuffer, relativeBufferSize))
        {
            *relativePath = relativeBuffer;
        }
        else
        {
            *relativePath = cleanPath;
        }
    }

    if (!*relativePath || (*relativePath)[0] == '\0' || !RaymobVFSIsSafeRelativePath(*relativePath)) return false;

#ifdef __ANDROID__
    if (*storage == RAYMOB_VFS_STORAGE_ASSETS) return false;
#endif

    if (*storage == RAYMOB_VFS_STORAGE_USER && g_user_path[0] == '\0') return false;
    return true;
}

static bool RaymobVFSBuildQualifiedPath(
    RaymobVFSStorage storage,
    const char *relativePath,
    char *outPath,
    size_t outSize
)
{
    if (!relativePath || !outPath || outSize == 0) return false;

    int written = snprintf(
        outPath,
        outSize,
        "%s:%s",
        RaymobVFSStorageName(storage),
        RaymobVFSStripLeadingSlashes(relativePath)
    );

    return written >= 0 && (size_t)written < outSize;
}

static bool RaymobVFSVirtualToRelativePath(
    RaymobVFSStorage storage,
    const char *virtualPath,
    const char **relativePath
)
{
    if (!virtualPath || !relativePath) return false;

    const char *name = RaymobVFSStorageName(storage);
    size_t nameLength = strlen(name);

    if (
        strncmp(virtualPath, name, nameLength) != 0 ||
        virtualPath[nameLength] != '/'
    ) return false;

    *relativePath = virtualPath + nameLength + 1;
    return **relativePath != '\0';
}

static bool RaymobVFSDeleteResolved(
    RaymobVFSStorage storage,
    const char *relativePath
)
{
    if (!relativePath || !RaymobVFSIsSafeRelativePath(relativePath)) return false;

#ifdef __ANDROID__
    if (storage == RAYMOB_VFS_STORAGE_ASSETS) return false;
#endif

    if (storage == RAYMOB_VFS_STORAGE_USER && g_user_path[0] == '\0') return false;

    char virtualPath[RAYMOB_VFS_MAX_PATH];
    if (!RaymobVFSBuildVirtualPath(storage, relativePath, virtualPath, sizeof(virtualPath))) return false;
    if (!PHYSFS_exists(virtualPath)) return false;
    if (!RaymobVFSSelectWriteStorage(storage)) return false;

    return PHYSFS_delete(relativePath) != 0;
}


/* ============================================================
 * File metadata
 * ============================================================ */

int RaymobVFSGetFileLength(const char *filename)
{
    char virtualPath[RAYMOB_VFS_MAX_PATH];
    if (!RaymobVFSResolveSourcePath(filename, virtualPath, sizeof(virtualPath), NULL)) return -1;

    PHYSFS_Stat stat;
    if (!PHYSFS_stat(virtualPath, &stat)) return -1;
    if (stat.filetype != PHYSFS_FILETYPE_REGULAR) return -1;
    if (stat.filesize < 0 || (uint64_t)stat.filesize > (uint64_t)INT_MAX) return -1;
    return (int)stat.filesize;
}

long RaymobVFSGetFileModTime(const char *filename)
{
    char virtualPath[RAYMOB_VFS_MAX_PATH];
    if (!RaymobVFSResolveSourcePath(filename, virtualPath, sizeof(virtualPath), NULL)) return -1;

    PHYSFS_Stat stat;
    if (!PHYSFS_stat(virtualPath, &stat)) return -1;
    if (stat.modtime < 0 || stat.modtime > LONG_MAX) return -1;
    return (long)stat.modtime;
}


/* ============================================================
 * Copy / move / rename
 * ============================================================ */

/* ============================================================
 * SAF path detection (explicit alias or active default mount)
 * ============================================================ */

static bool RaymobVFSIsSafPath(const char *filename)
{
    if (filename == NULL || filename[0] == '\0')
        return false;

    {
        char alias[64];
        const char *relative = NULL;

        if (RaymobSafParsePath(
                filename,
                alias,
                sizeof(alias),
                &relative))
        {
            return true;
        }
    }

    if (g_default_saf_alias[0] != '\0')
    {
        const char *relative =
            RaymobVFSStripLeadingSlashes(filename);

        char rooted[RAYMOB_VFS_MAX_PATH];

        if (RaymobVFSGameRootRelative(
                relative,
                rooted,
                sizeof(rooted)) &&
            RaymobSafFileExists(g_default_saf_alias, rooted))
        {
            return true;
        }

        if (RaymobSafFileExists(g_default_saf_alias, relative))
            return true;
    }

    return false;
}


bool RaymobVFSCopyFile(
    const char *source,
    const char *destination
)
{
    if (!source || !destination) return false;

    /*
     * SAF documents are not part of PhysicsFS.  Copy them through the
     * generic load/save helpers, which already understand SAF aliases.
     */
    if (RaymobVFSIsSafPath(source) || RaymobVFSIsSafPath(destination))
    {
        int size = 0;
        unsigned char *data =
            RaymobVFSLoadFileData(source, &size);

        if (data == NULL)
            return false;

        bool ok =
            RaymobVFSSaveFileData(destination, data, size);

        free(data);
        return ok;
    }

    char sourceVirtual[RAYMOB_VFS_MAX_PATH];
    RaymobVFSStorage sourceStorage;
    if (!RaymobVFSResolveSourcePath(source, sourceVirtual, sizeof(sourceVirtual), &sourceStorage)) return false;

    RaymobVFSStorage destinationStorage;
    const char *destinationRelative = NULL;
    char destinationRelativeBuffer[RAYMOB_VFS_MAX_PATH];
    if (!RaymobVFSResolveDestinationPath(
            destination,
            &destinationStorage,
            &destinationRelative,
            destinationRelativeBuffer,
            sizeof(destinationRelativeBuffer))) return false;

    char destinationVirtual[RAYMOB_VFS_MAX_PATH];
    if (!RaymobVFSBuildVirtualPath(destinationStorage, destinationRelative, destinationVirtual, sizeof(destinationVirtual))) return false;

    if (strcmp(sourceVirtual, destinationVirtual) == 0) return false;

    char parent[RAYMOB_VFS_MAX_PATH];
    if (!RaymobVFSGetParentDirectory(destinationRelative, parent, sizeof(parent))) return false;

    if (!RaymobVFSSelectWriteStorage(destinationStorage)) return false;
    if (parent[0] != '\0' && !RaymobVFSMakeDirectoryRecursive(parent)) return false;

    PHYSFS_File *input = PHYSFS_openRead(sourceVirtual);
    if (!input)
    {
        LOGE("Copy open source failed '%s': %s\n", sourceVirtual, RaymobVFSLastError());
        return false;
    }

    PHYSFS_File *output = PHYSFS_openWrite(destinationRelative);
    if (!output)
    {
        LOGE("Copy open destination failed '%s': %s\n", destinationRelative, RaymobVFSLastError());
        PHYSFS_close(input);
        return false;
    }

    unsigned char *buffer = (unsigned char *)RL_MALLOC(64 * 1024);
    if (!buffer)
    {
        PHYSFS_close(output);
        PHYSFS_close(input);
        return false;
    }

    bool success = true;

    for (;;)
    {
        PHYSFS_sint64 read = PHYSFS_readBytes(input, buffer, 64 * 1024);
        if (read < 0)
        {
            success = false;
            break;
        }
        if (read == 0) break;

        PHYSFS_sint64 written = 0;
        while (written < read)
        {
            PHYSFS_sint64 n = PHYSFS_writeBytes(
                output,
                buffer + written,
                (PHYSFS_uint64)(read - written)
            );

            if (n <= 0)
            {
                success = false;
                break;
            }

            written += n;
        }

        if (!success) break;
    }

    if (success && !PHYSFS_flush(output)) success = false;
    RL_FREE(buffer);

    if (!PHYSFS_close(output)) success = false;
    if (!PHYSFS_close(input)) success = false;

    if (!success)
    {
        PHYSFS_delete(destinationRelative);
        LOGE("Copy failed '%s' -> '%s'.\n", source, destination);
        return false;
    }

    LOGI("Copied '%s' -> '%s'.\n", source, destination);
    return true;
}

bool RaymobVFSMoveFile(
    const char *source,
    const char *destination
)
{
    if (!source || !destination) return false;

    if (RaymobVFSIsSafPath(source) || RaymobVFSIsSafPath(destination))
    {
        if (!RaymobVFSCopyFile(source, destination))
            return false;

        if (!RaymobVFSDeleteFile(source))
        {
            LOGE("Move copied but could not delete SAF source '%s'.\n", source);
            return false;
        }

        return true;
    }

    char sourceVirtual[RAYMOB_VFS_MAX_PATH];
    RaymobVFSStorage sourceStorage;
    if (!RaymobVFSResolveSourcePath(source, sourceVirtual, sizeof(sourceVirtual), &sourceStorage)) return false;

    const char *sourceRelative = NULL;
    if (!RaymobVFSVirtualToRelativePath(sourceStorage, sourceVirtual, &sourceRelative)) return false;

    if (!RaymobVFSCopyFile(source, destination)) return false;

    if (!RaymobVFSDeleteResolved(sourceStorage, sourceRelative))
    {
        LOGE("Move copied but could not delete source '%s'.\n", source);
        return false;
    }

    LOGI("Moved '%s' -> '%s'.\n", source, destination);
    return true;
}

bool RaymobVFSRenameFile(
    const char *source,
    const char *destination
)
{
    return RaymobVFSMoveFile(source, destination);
}


/* ============================================================
 * Delete file
 * ============================================================ */

bool RaymobVFSDeleteFile(
    const char *filename
)
{
    if (!filename || filename[0] == '\0') return false;

    /* Explicit SAF alias: Alias:path or Alias/path */
    {
        char safAlias[64];
        const char *safRelative = NULL;

        if (RaymobSafParsePath(
                filename,
                safAlias,
                sizeof(safAlias),
                &safRelative))
        {
            return RaymobSafDeleteFile(
                safAlias,
                safRelative != NULL ? safRelative : "");
        }
    }

    /* Unqualified path under the active SAF game root */
    if (g_default_saf_alias[0] != '\0')
    {
        const char *safRelative =
            RaymobVFSStripLeadingSlashes(filename);
        char rootedRelative[RAYMOB_VFS_MAX_PATH];

        if (RaymobVFSGameRootRelative(
                safRelative,
                rootedRelative,
                sizeof(rootedRelative)) &&
            RaymobSafFileExists(g_default_saf_alias, rootedRelative))
        {
            return RaymobSafDeleteFile(
                g_default_saf_alias,
                rootedRelative);
        }

        if (RaymobSafFileExists(g_default_saf_alias, safRelative))
        {
            return RaymobSafDeleteFile(
                g_default_saf_alias,
                safRelative);
        }
    }

    RaymobVFSStorage storage;
    const char *relativePath = NULL;
    char rootedPath[RAYMOB_VFS_MAX_PATH];

    if (!RaymobVFSParseProtocol(filename, &storage, &relativePath))
    {
        storage = g_default_io_storage;

        const char *cleanPath =
            RaymobVFSStripLeadingSlashes(filename);

        if (RaymobVFSGameRootRelative(cleanPath, rootedPath, sizeof(rootedPath)))
        {
            relativePath = rootedPath;
        }
        else
        {
            relativePath = cleanPath;
        }
    }

    bool result = RaymobVFSDeleteResolved(storage, relativePath);

    if (result)
    {
        LOGI("Deleted '%s' from %s.\n", filename, RaymobVFSStorageName(storage));
    }
    else
    {
        LOGE("Failed to delete '%s' from %s: %s\n", filename, RaymobVFSStorageName(storage), RaymobVFSLastError());
    }

    return result;
}


/* ============================================================
 * Get physical directory for a resolved VFS path
 *
 * This is useful for diagnostics.
 *
 * Example:
 *
 *     internal/foo.txt
 *
 * may return:
 *
 *     /data/user/0/com.example/files
 * ============================================================ */

const char *RaymobVFSGetRealDir(
    const char *filename
)
{
    static char realDir[
        RAYMOB_VFS_MAX_PATH
    ];


    realDir[0] = '\0';


    char virtualPath[
        RAYMOB_VFS_MAX_PATH
    ];


    if (
        !RaymobResolveVFSPath(
            filename,
            virtualPath,
            sizeof(virtualPath)
        )
    )
    {
        return NULL;
    }


    const char *resolved =
        PHYSFS_getRealDir(
            virtualPath
        );


    if (resolved == NULL)
    {
        return NULL;
    }


    snprintf(
        realDir,
        sizeof(realDir),
        "%s",
        resolved
    );


    return realDir;
}


/* ============================================================
 * Directory listing
 * ============================================================ */

typedef struct RaymobVFSStringList
{
    char **items;
    int count;
    int capacity;
} RaymobVFSStringList;

static void RaymobVFSStringListFree(RaymobVFSStringList *list)
{
    if (!list) return;
    for (int i = 0; i < list->count; ++i) RL_FREE(list->items[i]);
    RL_FREE(list->items);
    list->items = NULL;
    list->count = 0;
    list->capacity = 0;
}

static bool RaymobVFSStringListAppend(
    RaymobVFSStringList *list,
    const char *value
)
{
    if (!list || !value) return false;

    if (list->count >= list->capacity)
    {
        int newCapacity = list->capacity == 0 ? 16 : list->capacity * 2;
        if (newCapacity <= list->capacity) return false;

        char **items = (char **)RL_REALLOC(
            list->items,
            (size_t)newCapacity * sizeof(char *)
        );
        if (!items) return false;

        list->items = items;
        list->capacity = newCapacity;
    }

    size_t length = strlen(value);
    char *copy = (char *)RL_MALLOC(length + 1);
    if (!copy) return false;

    memcpy(copy, value, length + 1);
    list->items[list->count++] = copy;
    return true;
}

static bool RaymobVFSGlobMatch(const char *pattern, const char *text)
{
    if (!pattern || !text) return false;

    if (*pattern == '\0') return *text == '\0';

    if (*pattern == '*')
    {
        while (*pattern == '*') ++pattern;
        if (*pattern == '\0') return true;

        while (*text != '\0')
        {
            if (RaymobVFSGlobMatch(pattern, text)) return true;
            ++text;
        }

        return RaymobVFSGlobMatch(pattern, text);
    }

    if (*pattern == '?')
        return *text != '\0' && RaymobVFSGlobMatch(pattern + 1, text + 1);

    return *pattern == *text && RaymobVFSGlobMatch(pattern + 1, text + 1);
}

static bool RaymobVFSFilterHasToken(const char *filter, const char *token)
{
    if (!filter || !token) return false;

    char copy[1024];
    snprintf(copy, sizeof(copy), "%s", filter);

    char *cursor = copy;
    while (cursor)
    {
        char *separator = strchr(cursor, ';');
        if (separator) *separator = '\0';

        if (strcmp(cursor, token) == 0) return true;
        if (!separator) break;
        cursor = separator + 1;
    }

    return false;
}

static bool RaymobVFSFilterMatchFile(const char *filter, const char *name)
{
    if (!filter || filter[0] == '\0') return true;
    if (RaymobVFSFilterHasToken(filter, "*.*")) return true;
    if (RaymobVFSFilterHasToken(filter, "FILES*")) return true;

    char copy[1024];
    snprintf(copy, sizeof(copy), "%s", filter);

    char *cursor = copy;
    while (cursor)
    {
        char *separator = strchr(cursor, ';');
        if (separator) *separator = '\0';

        if (
            cursor[0] != '\0' &&
            strcmp(cursor, "DIRS*") != 0
        )
        {
            if (
                cursor[0] == '.' &&
                strchr(cursor, '*') == NULL &&
                strchr(cursor, '?') == NULL
            )
            {
                size_t nameLen = strlen(name);
                size_t extLen = strlen(cursor);
                if (nameLen >= extLen && strcmp(name + nameLen - extLen, cursor) == 0) return true;
            }
            else if (RaymobVFSGlobMatch(cursor, name))
            {
                return true;
            }
        }

        if (!separator) break;
        cursor = separator + 1;
    }

    return false;
}

static bool RaymobVFSFilterIncludesDirectories(const char *filter)
{
    if (!filter || filter[0] == '\0') return true;
    return
        RaymobVFSFilterHasToken(filter, "*.*") ||
        RaymobVFSFilterHasToken(filter, "DIRS*");
}

static bool RaymobVFSFilterIncludesFiles(const char *filter)
{
    if (!filter || filter[0] == '\0') return true;
    if (RaymobVFSFilterHasToken(filter, "*.*")) return true;
    if (RaymobVFSFilterHasToken(filter, "FILES*")) return true;
    return strchr(filter, '.') != NULL || strchr(filter, '*') != NULL || strchr(filter, '?') != NULL;
}

static bool RaymobVFSEnumerateDirectoryRecursive(
    const char *virtualDirectory,
    const char *qualifiedDirectory,
    const char *filter,
    bool scanSubdirs,
    RaymobVFSStringList *list
)
{
    char **entries = PHYSFS_enumerateFiles(virtualDirectory);
    if (!entries) return false;

    bool success = true;

    for (int i = 0; entries[i] != NULL; ++i)
    {
        const char *entry = entries[i];
        char childVirtual[RAYMOB_VFS_MAX_PATH];
        char result[RAYMOB_VFS_MAX_PATH];

        int written = snprintf(
            childVirtual,
            sizeof(childVirtual),
            "%s/%s",
            virtualDirectory,
            entry
        );

        if (written < 0 || (size_t)written >= sizeof(childVirtual))
        {
            success = false;
            break;
        }

        PHYSFS_Stat stat;
        if (!PHYSFS_stat(childVirtual, &stat))
        {
            success = false;
            break;
        }

        written = snprintf(
            result,
            sizeof(result),
            "%s/%s",
            qualifiedDirectory,
            entry
        );

        if (written < 0 || (size_t)written >= sizeof(result))
        {
            success = false;
            break;
        }

        if (stat.filetype == PHYSFS_FILETYPE_DIRECTORY)
        {
            if (RaymobVFSFilterIncludesDirectories(filter) && !RaymobVFSStringListAppend(list, result))
            {
                success = false;
                break;
            }

            if (
                scanSubdirs &&
                !RaymobVFSEnumerateDirectoryRecursive(
                    childVirtual,
                    result,
                    filter,
                    true,
                    list
                )
            )
            {
                success = false;
                break;
            }

            continue;
        }

        if (
            stat.filetype == PHYSFS_FILETYPE_REGULAR &&
            RaymobVFSFilterIncludesFiles(filter) &&
            RaymobVFSFilterMatchFile(filter, entry)
        )
        {
            if (!RaymobVFSStringListAppend(list, result))
            {
                success = false;
                break;
            }
        }
    }

    PHYSFS_freeList(entries);
    return success;
}

static bool RaymobVFSResolveDirectory(
    const char *directory,
    char *virtualDirectory,
    size_t virtualDirectorySize,
    char *qualifiedDirectory,
    size_t qualifiedDirectorySize
)
{
    if (!directory || !virtualDirectory || virtualDirectorySize == 0 || !qualifiedDirectory || qualifiedDirectorySize == 0) return false;

    RaymobVFSStorage storage;
    const char *relative = NULL;

    if (RaymobVFSParseProtocol(directory, &storage, &relative))
    {
        if (!relative || !RaymobVFSIsSafeRelativePath(relative)) return false;
        if (relative[0] == '\0')
        {
            snprintf(virtualDirectory, virtualDirectorySize, "%s", RaymobVFSStorageName(storage));
            snprintf(qualifiedDirectory, qualifiedDirectorySize, "%s:", RaymobVFSStorageName(storage));
        }
        else
        {
            if (!RaymobVFSBuildVirtualPath(storage, relative, virtualDirectory, virtualDirectorySize)) return false;
            if (!RaymobVFSBuildQualifiedPath(storage, relative, qualifiedDirectory, qualifiedDirectorySize)) return false;
        }

        if (!PHYSFS_exists(virtualDirectory) || !PHYSFS_isDirectory(virtualDirectory)) return false;
        return true;
    }

    if (!RaymobResolveVFSPathEx(directory, virtualDirectory, virtualDirectorySize, &storage)) return false;
    if (!PHYSFS_isDirectory(virtualDirectory)) return false;

    const char *relativeResolved = NULL;
    if (!RaymobVFSVirtualToRelativePath(storage, virtualDirectory, &relativeResolved)) return false;
    return RaymobVFSBuildQualifiedPath(storage, relativeResolved, qualifiedDirectory, qualifiedDirectorySize);
}

char **RaymobVFSListDirectoryEx(
    const char *directory,
    const char *filter,
    bool scanSubdirs,
    int *fileCount
)
{
    if (fileCount) *fileCount = 0;

    /* SAF directory listing */
    {
        char safAlias[64];
        const char *safRel = NULL;
        if (directory && RaymobSafParsePath(directory, safAlias, sizeof(safAlias), &safRel)) {
            int count = 0;
            char **items = RaymobSafListDirectory(safAlias, safRel ? safRel : "", &count);
            if (fileCount) *fileCount = count;
            (void)filter;
            (void)scanSubdirs;
            return items; /* may be NULL if empty/error */
        }
        /* unqualified relative path under default SAF alias */
        if (directory != NULL &&
            RaymobGetDefaultSafAlias() != NULL &&
            RaymobGetDefaultSafAlias()[0] != '\0' &&
            strncmp(directory, "internal:", 9) != 0 &&
            strncmp(directory, "external:", 9) != 0 &&
            strncmp(directory, "user:", 5) != 0 &&
            strncmp(directory, "assets:", 7) != 0)
        {
            const char *cleanDirectory =
                RaymobVFSStripLeadingSlashes(directory);

            char rootedDirectory[RAYMOB_VFS_MAX_PATH];

            if (
                RaymobVFSGameRootRelative(
                    cleanDirectory,
                    rootedDirectory,
                    sizeof(rootedDirectory)
                )
            )
            {
                int count = 0;
                char **items = RaymobSafListDirectory(
                    RaymobGetDefaultSafAlias(), rootedDirectory, &count);
                if (items != NULL) {
                    if (fileCount) *fileCount = count;
                    return items;
                }
            }

            int count = 0;
            char **items = RaymobSafListDirectory(
                RaymobGetDefaultSafAlias(), cleanDirectory, &count);
            if (items != NULL) {
                if (fileCount) *fileCount = count;
                return items;
            }
        }
    }

    char virtualDirectory[RAYMOB_VFS_MAX_PATH];
    char qualifiedDirectory[RAYMOB_VFS_MAX_PATH];

    if (!RaymobVFSResolveDirectory(
            directory,
            virtualDirectory,
            sizeof(virtualDirectory),
            qualifiedDirectory,
            sizeof(qualifiedDirectory)
        )) return NULL;

    RaymobVFSStringList list = { 0 };

    if (!RaymobVFSEnumerateDirectoryRecursive(
            virtualDirectory,
            qualifiedDirectory,
            filter,
            scanSubdirs,
            &list
        ))
    {
        RaymobVFSStringListFree(&list);
        return NULL;
    }

    if (fileCount) *fileCount = list.count;
    return list.items;
}

char **RaymobVFSListDirectory(
    const char *directory,
    int *fileCount
)
{
    return RaymobVFSListDirectoryEx(directory, NULL, false, fileCount);
}

void RaymobVFSFreeDirectoryList(
    char **files,
    int fileCount
)
{
    if (!files) return;
    for (int i = 0; i < fileCount; ++i) RL_FREE(files[i]);
    RL_FREE(files);
}

int RaymobVFSGetDirectoryFileCount(const char *directory)
{
    int count = 0;
    char **files = RaymobVFSListDirectory(directory, &count);
    if (files) RaymobVFSFreeDirectoryList(files, count);
    return count;
}

int RaymobVFSGetDirectoryFileCountEx(
    const char *directory,
    const char *filter,
    bool scanSubdirs
)
{
    int count = 0;
    char **files = RaymobVFSListDirectoryEx(directory, filter, scanSubdirs, &count);
    if (files) RaymobVFSFreeDirectoryList(files, count);
    return count;
}


/* ============================================================
 * Raylib text callbacks
 * ============================================================ */

char *RaymobVFSLoadFileText(const char *fileName)
{
    int dataSize = 0;
    unsigned char *data = RaymobVFSLoadFileData(fileName, &dataSize);
    if (!data) return NULL;

    char *text = (char *)RL_MALLOC((size_t)dataSize + 1);
    if (!text)
    {
        RL_FREE(data);
        return NULL;
    }

    if (dataSize > 0) memcpy(text, data, (size_t)dataSize);
    text[dataSize] = '\0';
    RL_FREE(data);
    return text;
}

bool RaymobVFSSaveFileText(const char *fileName, const char *text)
{
    if (!fileName || !text) return false;
    size_t length = strlen(text);
    if (length > (size_t)INT_MAX) return false;
    return RaymobVFSSaveFileData(fileName, text, (int)length);
}


/* ============================================================
 * Initialize PhysicsFS VFS
 * ============================================================ */

bool RaymobInitVFS(void)
{
    if (g_vfs_initialized)
    {
        return true;
    }


#ifdef __ANDROID__

    /*
     * --------------------------------------------------------
     * Android application structure
     * --------------------------------------------------------
     */

    struct android_app *app =
        GetAndroidApp();


    if (
        app == NULL ||
        app->activity == NULL ||
        app->activity->vm == NULL ||
        app->activity->clazz == NULL
    )
    {
        LOGE(
            "Invalid Android application structure.\n"
        );

        return false;
    }


    /*
     * --------------------------------------------------------
     * JNI
     * --------------------------------------------------------
     */

    JNIEnv *env = NULL;

    JavaVM *vm =
        app->activity->vm;


    jint envStatus =
        (*vm)->GetEnv(
            vm,
            (void **)&env,
            JNI_VERSION_1_6
        );


    bool attachedHere = false;


    if (
        envStatus == JNI_EDETACHED
    )
    {
        if (
            (*vm)->AttachCurrentThread(
                vm,
                &env,
                NULL
            ) != 0
        )
        {
            LOGE(
                "Failed to attach current thread to JavaVM.\n"
            );

            return false;
        }


        attachedHere = true;
    }
    else if (
        envStatus != JNI_OK ||
        env == NULL
    )
    {
        LOGE(
            "Failed to acquire JNIEnv.\n"
        );

        return false;
    }


    /*
     * --------------------------------------------------------
     * PhysicsFS Android initialization
     * --------------------------------------------------------
     */

    PHYSFS_AndroidInit androidInit;

    memset(
        &androidInit,
        0,
        sizeof(androidInit)
    );


    androidInit.jnienv =
        env;

    androidInit.context =
        app->activity->clazz;


    if (
        !PHYSFS_init(
            (const char *)&androidInit
        )
    )
    {
        LOGE(
            "PHYSFS_init failed: %s\n",
            RaymobVFSLastError()
        );


        if (attachedHere)
        {
            (*vm)->DetachCurrentThread(
                vm
            );
        }


        return false;
    }


    /*
     * --------------------------------------------------------
     * INTERNAL
     *
     * Android private app storage.
     *
     * Typical modern path:
     *
     *     /data/user/0/<package>/files
     *
     * This is the correct Android application-private path
     * exposed by ANativeActivity.
     * --------------------------------------------------------
     */

    if (
        app->activity->internalDataPath == NULL ||
        app->activity->internalDataPath[0] == '\0'
    )
    {
        LOGE(
            "Android internalDataPath is unavailable.\n"
        );

        PHYSFS_deinit();


        if (attachedHere)
        {
            (*vm)->DetachCurrentThread(
                vm
            );
        }


        return false;
    }


    snprintf(
        g_internal_path,
        sizeof(g_internal_path),
        "%s",
        app->activity->internalDataPath
    );


    if (
        !PHYSFS_mount(
            g_internal_path,
            "internal",
            1
        )
    )
    {
        LOGE(
            "Failed to mount internal storage '%s': %s\n",
            g_internal_path,
            RaymobVFSLastError()
        );

        PHYSFS_deinit();


        if (attachedHere)
        {
            (*vm)->DetachCurrentThread(
                vm
            );
        }


        return false;
    }


    LOGI(
        "Mounted internal: %s\n",
        g_internal_path
    );


    /*
     * --------------------------------------------------------
     * EXTERNAL
     *
     * Android app-specific external storage.
     *
     * Typical path:
     *
     *     /storage/emulated/0/Android/data/<package>/files
     * --------------------------------------------------------
     */

    if (
        app->activity->externalDataPath != NULL &&
        app->activity->externalDataPath[0] != '\0'
    )
    {
        snprintf(
            g_external_path,
            sizeof(g_external_path),
            "%s",
            app->activity->externalDataPath
        );


        if (
            !PHYSFS_mount(
                g_external_path,
                "external",
                1
            )
        )
        {
            LOGE(
                "Failed to mount external storage '%s': %s\n",
                g_external_path,
                RaymobVFSLastError()
            );

            PHYSFS_deinit();


            if (attachedHere)
            {
                (*vm)->DetachCurrentThread(
                    vm
                );
            }


            return false;
        }


        LOGI(
            "Mounted external: %s\n",
            g_external_path
        );
    }
    else
    {
        LOGE(
            "Android externalDataPath is unavailable. "
            "External storage will be unavailable.\n"
        );

        g_external_path[0] = '\0';
    }


    /*
     * --------------------------------------------------------
     * USER
     *
     * Initially not mounted.
     *
     * It is configured later using:
     *
     *     RaymobSetUserStoragePath()
     *
     * or a future SAF PHYSFS_Io backend.
     * --------------------------------------------------------
     */

    g_user_path[0] = '\0';


    /*
     * --------------------------------------------------------
     * ASSETS
     *
     * The APK itself is mounted at the root of PhysicsFS.
     *
     * We intentionally DO NOT mount it as an additional
     * storage root.
     *
     * Files inside APK assets are accessed as:
     *
     *     assets/main.lua
     *     assets/textures/player.png
     * --------------------------------------------------------
     */

    jclass activityClass =
        (*env)->GetObjectClass(
            env,
            app->activity->clazz
        );


    if (activityClass == NULL)
    {
        LOGE(
            "Failed to obtain Activity class.\n"
        );

        PHYSFS_deinit();


        if (attachedHere)
        {
            (*vm)->DetachCurrentThread(
                vm
            );
        }


        return false;
    }


    jmethodID getPackageCodePath =
        (*env)->GetMethodID(
            env,
            activityClass,
            "getPackageCodePath",
            "()Ljava/lang/String;"
        );


    if (getPackageCodePath == NULL)
    {
        LOGE(
            "Activity.getPackageCodePath() is unavailable.\n"
        );


        (*env)->DeleteLocalRef(
            env,
            activityClass
        );


        PHYSFS_deinit();


        if (attachedHere)
        {
            (*vm)->DetachCurrentThread(
                vm
            );
        }


        return false;
    }


    jstring apkPathString =
        (jstring)(*env)->CallObjectMethod(
            env,
            app->activity->clazz,
            getPackageCodePath
        );


    if (apkPathString == NULL)
    {
        LOGE(
            "Unable to obtain APK path.\n"
        );


        (*env)->DeleteLocalRef(
            env,
            activityClass
        );


        PHYSFS_deinit();


        if (attachedHere)
        {
            (*vm)->DetachCurrentThread(
                vm
            );
        }


        return false;
    }


    const char *apkPath =
        (*env)->GetStringUTFChars(
            env,
            apkPathString,
            NULL
        );


    if (apkPath == NULL)
    {
        LOGE(
            "Unable to convert APK path to UTF-8.\n"
        );


        (*env)->DeleteLocalRef(
            env,
            apkPathString
        );


        (*env)->DeleteLocalRef(
            env,
            activityClass
        );


        PHYSFS_deinit();


        if (attachedHere)
        {
            (*vm)->DetachCurrentThread(
                vm
            );
        }


        return false;
    }


    /*
     * Mount APK root.
     *
     * This makes:
     *
     *     assets/main.lua
     *
     * accessible through PhysicsFS.
     */

    if (
        !PHYSFS_mount(
            apkPath,
            "/",
            1
        )
    )
    {
        LOGE(
            "Failed to mount APK '%s': %s\n",
            apkPath,
            RaymobVFSLastError()
        );


        (*env)->ReleaseStringUTFChars(
            env,
            apkPathString,
            apkPath
        );


        (*env)->DeleteLocalRef(
            env,
            apkPathString
        );


        (*env)->DeleteLocalRef(
            env,
            activityClass
        );


        PHYSFS_deinit();


        if (attachedHere)
        {
            (*vm)->DetachCurrentThread(
                vm
            );
        }


        return false;
    }


    /*
     * There is intentionally no physical assets path on
     * Android.
     */

    g_assets_path[0] = '\0';


    (*env)->ReleaseStringUTFChars(
        env,
        apkPathString,
        apkPath
    );


    (*env)->DeleteLocalRef(
        env,
        apkPathString
    );


    (*env)->DeleteLocalRef(
        env,
        activityClass
    );


    if (attachedHere)
    {
        (*vm)->DetachCurrentThread(
            vm
        );
    }


#else

    /*
     * --------------------------------------------------------
     * DESKTOP
     * --------------------------------------------------------
     */

    if (
        !PHYSFS_init(NULL)
    )
    {
        LOGE(
            "PHYSFS_init failed: %s\n",
            RaymobVFSLastError()
        );

        return false;
    }


    /*
     * Application internal storage.
     *
     * ./internal/
     */

    snprintf(
        g_internal_path,
        sizeof(g_internal_path),
        "internal"
    );


    mkdir(
        g_internal_path,
        0770
    );


    if (
        !PHYSFS_mount(
            g_internal_path,
            "internal",
            1
        )
    )
    {
        LOGE(
            "Failed to mount desktop internal storage: %s\n",
            RaymobVFSLastError()
        );

        PHYSFS_deinit();

        return false;
    }


    /*
     * Application external storage.
     *
     * ./external/
     */

    snprintf(
        g_external_path,
        sizeof(g_external_path),
        "external"
    );


    mkdir(
        g_external_path,
        0770
    );


    if (
        !PHYSFS_mount(
            g_external_path,
            "external",
            1
        )
    )
    {
        LOGE(
            "Failed to mount desktop external storage: %s\n",
            RaymobVFSLastError()
        );

        PHYSFS_deinit();

        return false;
    }


    /*
     * User storage.
     *
     * ./user/
     */

    snprintf(
        g_user_path,
        sizeof(g_user_path),
        "user"
    );


    mkdir(
        g_user_path,
        0770
    );


    if (
        !PHYSFS_mount(
            g_user_path,
            "user",
            1
        )
    )
    {
        LOGE(
            "Failed to mount desktop user storage: %s\n",
            RaymobVFSLastError()
        );

        PHYSFS_deinit();

        return false;
    }


    /*
     * Assets.
     *
     * ./assets/
     */

    snprintf(
        g_assets_path,
        sizeof(g_assets_path),
        "assets"
    );


    mkdir(
        g_assets_path,
        0770
    );


    if (
        !PHYSFS_mount(
            g_assets_path,
            "assets",
            1
        )
    )
    {
        LOGE(
            "Failed to mount desktop assets: %s\n",
            RaymobVFSLastError()
        );

        PHYSFS_deinit();

        return false;
    }


#endif


    /*
     * Default state.
     */

    g_default_io_storage =
        RAYMOB_VFS_STORAGE_INTERNAL;

    RaymobUnlockDefaultIOStorage();


    g_vfs_initialized =
        true;


    LOGI(
        "PhysicsFS VFS initialized successfully.\n"
    );


    LOGI(
        "Read priority: "
        "internal -> external -> user -> assets\n"
    );


    LOGI(
        "Default IO storage: internal\n"
    );


    /*
     * Restore persisted SAF folder mounts (if any).
     */
    RaymobSafInit();


    return true;
}


/* ============================================================
 * Shutdown
 * ============================================================ */

void RaymobShutdownVFS(void)
{
    if (!g_vfs_initialized)
    {
        return;
    }


    RaymobSafShutdown();


    if (
        g_user_path[0] != '\0'
    )
    {
        PHYSFS_unmount(
            g_user_path
        );
    }


    PHYSFS_deinit();


    g_vfs_initialized =
        false;


    g_internal_path[0] = '\0';
    g_external_path[0] = '\0';
    g_user_path[0] = '\0';
    g_assets_path[0] = '\0';


    g_default_io_storage =
        RAYMOB_VFS_STORAGE_INTERNAL;


    RaymobUnlockDefaultIOStorage();


    LOGI(
        "PhysicsFS VFS shutdown successfully.\n"
    );
}


/* ============================================================
 * Register Raylib callbacks
 * ============================================================ */

void RaymobRegisterRaylibVFS(void)
{
    SetLoadFileDataCallback(RaymobVFSLoadFileData);
    SetSaveFileDataCallback(RaymobVFSSaveFileData);
    SetLoadFileTextCallback(RaymobVFSLoadFileText);
    SetSaveFileTextCallback(RaymobVFSSaveFileText);

    LOGI("Raylib VFS callbacks registered.\n");
}






PHYSFS_sint64 RaymobVFSGetFileSize(const char *filename)
{
    return (PHYSFS_sint64)RaymobVFSGetFileLength(filename);
}
