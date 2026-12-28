#include "physfs.h"

#include "lua.h"
#include "lauxlib.h"
#include "lualib.h"

#include "raylib.h"

#include "raylib-lua.h"
#include "selene.h"
#include "platform/platform.h"
#include "core.h"
#include "core_internal.h"
#include "platform/network/network_modules.h"

#ifndef _WIN32
#include <dlfcn.h>
#endif

#include <stdio.h>
#include <string.h>
#include <stddef.h>
#include <stdlib.h>
#include <stdint.h>
#include <limits.h>
#include <signal.h>
#include <setjmp.h>
#include <time.h>
#if defined(__linux__) && !defined(__ANDROID__)
#include <sys/stat.h>
#include <unistd.h>
#endif



/* ============================================================
 * Configuration
 * ============================================================ */

#define SELENE_LOG_TAG          "Selene"

#define SELENE_ERROR_BUFFER     16384
#define SELENE_LINE_BUFFER      1024

/*
 * Private loader status used to distinguish "file not found" from
 * every other Lua error.  Only this status may trigger the
 * "No Game" screen or the folder picker.
 */
#define SELENE_ERR_NOTFOUND     100

/*
 * Tag prepended by dofile() when the requested file is missing.
 * init.lua matches the exact "main.lua" form so a missing module
 * inside the game can never be mistaken for a missing main.lua.
 */
#define SELENE_NOT_FOUND_TAG    "[selene:not_found]"


/* ============================================================
 * Global Native Crash State
 * ============================================================ */

static jmp_buf g_crash_jump;
static char g_crash_error_buffer[SELENE_ERROR_BUFFER] = {0};

static volatile const char *g_current_step = "Inicialização não iniciada";
#define CHECKPOINT(step_description) g_current_step = step_description


/* ============================================================
 * Logging
 * ============================================================ */

static void SeleneLogError(const char *message)
{
    if (message == NULL)
    {
        message = "unknown error";
    }

    SelenePlatformLogError(message);
}


/* ============================================================
 * Signal Handler (Captura SIGSEGV, SIGABRT, etc.)
 * ============================================================ */

static void SeleneSignalHandler(int sig)
{
    const char *sig_name = "DESCONHECIDO";

    switch (sig)
    {
        case SIGSEGV: sig_name = "SIGSEGV (Acesso inválido à memória / Null Pointer)"; break;
        case SIGABRT: sig_name = "SIGABRT (Abortado pelo sistema)"; break;
        case SIGFPE:  sig_name = "SIGFPE (Erro de Ponto Flutuante)"; break;
        case SIGILL:  sig_name = "SIGILL (Instrução Inválida)"; break;
#ifdef SIGBUS
        case SIGBUS:  sig_name = "SIGBUS (Erro de Barramento)"; break;
#endif
        default: break;
    }

    snprintf(
        g_crash_error_buffer,
        sizeof(g_crash_error_buffer),
        "Crash Nativo C/C++ Interceptado!\n\n"
        "Sinal: %s (%d)\n\n"
        "Último ponto alcançado com sucesso:\n"
        "-> %s\n\n"
        "Causa: A execução falhou na instrução imediatamente posterior a este passo.",
        sig_name,
        sig,
        g_current_step
    );

    longjmp(g_crash_jump, 1);
}

static void SeleneInstallSignalHandlers(void)
{
    signal(SIGSEGV, SeleneSignalHandler);
    signal(SIGABRT, SeleneSignalHandler);
    signal(SIGFPE,  SeleneSignalHandler);
    signal(SIGILL,  SeleneSignalHandler);
#ifdef SIGBUS
    signal(SIGBUS,  SeleneSignalHandler);
#endif
}


/* ============================================================
 * Embedded Lua module structure
 * ============================================================ */




/* ============================================================
 * Lua runtime registry keys
 * ============================================================ */

static char selene_original_require_key;
static char selene_internal_context_key;
static char selene_loading_root_key;
static char selene_io_input_key;
static char selene_io_output_key;


/* ============================================================
 * Lua Registry Helpers & Context
 * ============================================================ */

static void SeleneRegistrySetBoolean(lua_State *L, void *key, int value)
{
    lua_pushlightuserdata(L, key);
    lua_pushboolean(L, value != 0);
    lua_rawset(L, LUA_REGISTRYINDEX);
}

static int SeleneRegistryGetBoolean(lua_State *L, void *key)
{
    lua_pushlightuserdata(L, key);
    lua_rawget(L, LUA_REGISTRYINDEX);
    int value = lua_toboolean(L, -1);
    lua_pop(L, 1);
    return value;
}

static void SeleneSetInternalContext(lua_State *L, int internal)
{
    SeleneRegistrySetBoolean(L, &selene_internal_context_key, internal);
}

static int SeleneIsInternalContext(lua_State *L)
{
    return SeleneRegistryGetBoolean(L, &selene_internal_context_key);
}

static void SeleneSetRootLoading(lua_State *L, int loading)
{
    SeleneRegistrySetBoolean(L, &selene_loading_root_key, loading);
}

static int SeleneIsRootLoading(lua_State *L)
{
    return SeleneRegistryGetBoolean(L, &selene_loading_root_key);
}



/* ============================================================
 * Lua VFS Loader & Searcher
 *
 * The Selene VFS is the single source of truth for normal
 * filesystem paths used by Lua.
 *
 * Unqualified paths:
 *
 *     internal -> external -> user -> assets
 *
 * Explicit paths:
 *
 *     internal:
 *     external:
 *     user:
 *     assets:
 *
 * Selene itself remains embedded and is handled separately by
 * the custom require()/dofile() implementation below.
 * ============================================================ */

static int SeleneLoadResolvedLuaFile(
    lua_State *L,
    const char *realPath
)
{
    if (
        L == NULL ||
        realPath == NULL ||
        realPath[0] == '\0'
    )
    {
        if (L != NULL)
        {
            lua_pushliteral(
                L,
                "invalid resolved Lua VFS path"
            );
        }

        return LUA_ERRFILE;
    }

    /*
     * The path has already been resolved by Selene VFS.  Passing
     * it back to SeleneVFSOpenFile() is therefore an explicit
     * namespace access and does not perform another priority scan.
     */
    SeleneVFSStream *file =
        SeleneVFSOpenFile(
            realPath,
            "r"
        );

    if (file == NULL)
    {
        lua_pushfstring(
            L,
            "cannot open %s through Selene VFS",
            realPath
        );

        return LUA_ERRFILE;
    }

    PHYSFS_sint64 file_length =
        SeleneVFSFileLength(
            file
        );

    if (file_length < 0)
    {
        SeleneVFSFileClose(file);

        lua_pushfstring(
            L,
            "cannot determine size of %s",
            realPath
        );

        return LUA_ERRFILE;
    }

    if (
        (uint64_t)file_length >
        (uint64_t)SIZE_MAX
    )
    {
        SeleneVFSFileClose(file);

        lua_pushfstring(
            L,
            "Lua file is too large: %s",
            realPath
        );

        return LUA_ERRFILE;
    }

    size_t file_size =
        (size_t)file_length;

    size_t allocation_size =
        file_size > 0
            ? file_size
            : 1;

    unsigned char *buffer =
        (unsigned char *)RL_MALLOC(
            allocation_size
        );

    if (buffer == NULL)
    {
        SeleneVFSFileClose(file);

        lua_pushfstring(
            L,
            "out of memory while loading %s",
            realPath
        );

        return LUA_ERRMEM;
    }

    size_t total_read = 0;

    while (
        total_read < file_size
    )
    {
        PHYSFS_sint64 amount =
            SeleneVFSFileRead(
                file,
                buffer + total_read,
                (PHYSFS_uint64)(
                    file_size - total_read
                )
            );

        if (amount <= 0)
        {
            RL_FREE(buffer);
            SeleneVFSFileClose(file);

            lua_pushfstring(
                L,
                "cannot read %s through Selene VFS",
                realPath
            );

            return LUA_ERRFILE;
        }

        total_read +=
            (size_t)amount;
    }

    SeleneVFSFileClose(file);

    char chunk_name[1024];

    snprintf(
        chunk_name,
        sizeof(chunk_name),
        "@%s",
        realPath
    );

    int status =
        luaL_loadbufferx(
            L,
            (const char *)buffer,
            file_size,
            chunk_name,
            NULL
        );

    RL_FREE(buffer);

    return status;
}


/* ============================================================
 * Read-path resolver (PhysicsFS + SAF)
 *
 * Resolution rules for unqualified paths:
 *
 *   1) the game root (storage/directory where main.lua lives)
 *   2) every other storage (internal, external, user, assets)
 *   3) the default SAF mount, then every other SAF mount
 *
 * Explicit aliases bypass the search order:
 *
 *   internal:file.lua
 *   assets:data/file.lua
 *   MyFolder:sub/file.lua
 *
 * External (game) code cannot read the API folder.  Internal
 * code (selene/init.lua) can.
 * ============================================================ */

#define SELENE_VFS_PATH_MAX 1024

typedef struct SeleneReadPath
{
    int backend;                            /* 1 = PhysicsFS, 2 = SAF */
    SeleneVFSStorage storage;               /* backend 1 */
    char virtualPath[SELENE_VFS_PATH_MAX];  /* backend 1 */
    char alias[64];                         /* backend 2 */
    char relative[SELENE_VFS_PATH_MAX];     /* both */
} SeleneReadPath;


static int SeleneHasExplicitVFSProtocol(
    const char *filename
);


static int SelenePathIsProtectedApi(
    const char *path
)
{
    if (path == NULL || path[0] == '\0')
    {
        return 0;
    }

    const char *cursor = path;

    /* Strip "internal:", "assets:" or a SAF alias ("MyFolder:"). */
    const char *colon = strchr(cursor, ':');

    if (colon != NULL)
    {
        cursor = colon + 1;
    }

    while (*cursor == '/' || *cursor == '\\')
    {
        ++cursor;
    }

    /* Compatibility "internal/path" syntax. */
    static const char *protocols[] = {
        "internal/",
        "external/",
        "user/",
        "assets/",
        NULL
    };

    for (int i = 0; protocols[i] != NULL; ++i)
    {
        size_t length = strlen(protocols[i]);

        if (strncmp(cursor, protocols[i], length) == 0)
        {
            cursor += length;
            break;
        }
    }

    if (strcmp(cursor, "api") == 0 ||
        strncmp(cursor, "api/", 4) == 0 ||
        strncmp(cursor, "api.", 4) == 0)
    {
        return 1;
    }

    if (strcmp(cursor, "deps/api") == 0 ||
        strncmp(cursor, "deps/api/", 9) == 0)
    {
        return 1;
    }

    if (strcmp(cursor, "selene") == 0 ||
        strncmp(cursor, "selene/", 7) == 0 ||
        strncmp(cursor, "selene.", 7) == 0)
    {
        return 1;
    }

    return 0;
}


static void SelenePathDirname(
    const char *path,
    char *outDirectory,
    size_t outSize
)
{
    if (outDirectory == NULL || outSize == 0)
    {
        return;
    }

    outDirectory[0] = '\0';

    if (path == NULL)
    {
        return;
    }

    const char *slash = strrchr(path, '/');

    if (slash == NULL)
    {
        return;
    }

    size_t length = (size_t)(slash - path);

    if (length >= outSize)
    {
        length = outSize - 1;
    }

    memcpy(outDirectory, path, length);
    outDirectory[length] = '\0';
}


static int SeleneJoinRelativePath(
    const char *directory,
    const char *path,
    char *outPath,
    size_t outSize
)
{
    if (path == NULL || outPath == NULL || outSize == 0)
    {
        return 0;
    }

    while (*path == '/')
    {
        ++path;
    }

    int written = 0;

    if (directory == NULL || directory[0] == '\0')
    {
        written = snprintf(outPath, outSize, "%s", path);
    }
    else
    {
        while (*directory == '/')
        {
            ++directory;
        }

        written = snprintf(outPath, outSize, "%s/%s", directory, path);
    }

    return written >= 0 && (size_t)written < outSize;
}


static void SeleneSetPhysfsReadPath(
    SeleneReadPath *out,
    SeleneVFSStorage storage,
    const char *virtualPath
)
{
    out->backend = 1;
    out->storage = storage;
    out->alias[0] = '\0';

    snprintf(
        out->virtualPath,
        sizeof(out->virtualPath),
        "%s",
        virtualPath
    );

    const char *relative = virtualPath;
    const char *storageName = SeleneVFSGetStorageName(storage);

    if (storageName != NULL)
    {
        size_t nameLength = strlen(storageName);

        if (strncmp(virtualPath, storageName, nameLength) == 0 &&
            virtualPath[nameLength] == '/')
        {
            relative = virtualPath + nameLength + 1;
        }
    }

    snprintf(
        out->relative,
        sizeof(out->relative),
        "%s",
        relative
    );
}


static void SeleneSetSafReadPath(
    SeleneReadPath *out,
    const char *alias,
    const char *relative
)
{
    out->backend = 2;
    out->storage = SELENE_VFS_STORAGE_USER;
    out->virtualPath[0] = '\0';

    snprintf(
        out->alias,
        sizeof(out->alias),
        "%s",
        alias != NULL ? alias : ""
    );

    snprintf(
        out->relative,
        sizeof(out->relative),
        "%s",
        relative != NULL ? relative : ""
    );
}

/*
 * SAF providers may report a directory as an existing document. A Lua
 * module candidate such as "effects.lua" must be a readable file, not a
 * directory; otherwise require() receives a terminal open error and never
 * reaches the "<module>/init.lua" candidate.
 */
static int SeleneSafPathIsDirectory(
    const char *alias,
    const char *relative
)
{
    if (alias == NULL || alias[0] == '\0' || relative == NULL)
    {
        return 0;
    }

    char path[SELENE_VFS_PATH_MAX];
    int written = snprintf(
        path,
        sizeof(path),
        "%s:/%s",
        alias,
        relative
    );

    if (written < 0 || (size_t)written >= sizeof(path))
    {
        return 0;
    }

    return SeleneVFSIsDirectory(path);
}


/* ============================================================
 * Resolve read path
 * ============================================================ */

/*
 * Returns:
 *
 *    1  -> PhysicsFS path in out->virtualPath
 *    2  -> SAF path in out->alias / out->relative
 *    0  -> not found
 *   -1  -> access denied (API folder)
 */
static int SeleneResolveReadPath(
    const char *filename,
    int allow_api,
    SeleneReadPath *out
)
{
    if (out == NULL)
    {
        return 0;
    }

    memset(out, 0, sizeof(*out));

    if (filename == NULL || filename[0] == '\0')
    {
        return 0;
    }

    if (!allow_api && SelenePathIsProtectedApi(filename))
    {
        return -1;
    }

    /*
     * The No Game picker passes the mount alias itself to the native loader.
     * Treat that token as the selected folder's entry point (main.lua), not
     * as a child path named after the folder. Without this case the resolver
     * searched for "<mount>/<alias>" and reported a false not-found.
     */
    {
        int mounts = SeleneVFSGetSafMountCount();
        for (int i = 0; i < mounts; ++i)
        {
            const char *mounted = SeleneVFSGetSafMountAlias(i);
            if (mounted != NULL && strcmp(filename, mounted) == 0)
            {
                if (SeleneVFSSafFileExists(mounted, "main.lua"))
                {
                    SeleneSetSafReadPath(out, mounted, "main.lua");
                    return 2;
                }
                break;
            }
        }
    }

    /*
     * 1) Explicit SAF alias: Alias:path or Alias/path
     */
    {
        char alias[64];
        const char *relative = NULL;

        if (SeleneVFSSafParsePath(
                filename,
                alias,
                sizeof(alias),
                &relative))
        {
            const char *saf_relative = relative != NULL ? relative : "";

            if (!allow_api && SelenePathIsProtectedApi(saf_relative))
            {
                return -1;
            }

            /*
             * An explicit SAF alias identifies a mount, not proof that the
             * requested file exists. require() relies on NOTFOUND to continue
             * from "<module>.lua" to "<module>/init.lua". Returning a SAF
             * result unconditionally made an absent first candidate become
             * a terminal open error and prevented the package searcher from
             * trying the directory entry point.
             */
            if (!SeleneVFSSafFileExists(alias, saf_relative) ||
                SeleneSafPathIsDirectory(alias, saf_relative))
            {
                return 0;
            }

            SeleneSetSafReadPath(
                out,
                alias,
                saf_relative
            );

            return 2;
        }
    }

    /*
     * 2) Explicit built-in protocol.
     *
     * Explicit aliases never fall back to another storage.
     */
    if (SeleneHasExplicitVFSProtocol(filename))
    {
        char realPath[SELENE_VFS_PATH_MAX];
        SeleneVFSStorage storage = SELENE_VFS_STORAGE_INTERNAL;

        if (!SeleneVFSResolvePathEx(
                filename,
                realPath,
                sizeof(realPath),
                &storage))
        {
            return 0;
        }

        SeleneSetPhysfsReadPath(out, storage, realPath);

        if (!allow_api && SelenePathIsProtectedApi(out->relative))
        {
            return -1;
        }

        return 1;
    }

    /*
     * 3) Game root SAF alias.
     */
    {
        const char *alias = SeleneVFSGetGameRootSAFAlias();
        const char *rootDir = SeleneVFSGetGameRootDir();

        if (alias != NULL && alias[0] != '\0')
        {
            char relative[SELENE_VFS_PATH_MAX];

            if (rootDir != NULL && rootDir[0] != '\0' &&
                SeleneJoinRelativePath(
                    rootDir,
                    filename,
                    relative,
                    sizeof(relative)) &&
                SeleneVFSSafFileExists(alias, relative) &&
                !SeleneSafPathIsDirectory(alias, relative))
            {
                if (!allow_api && SelenePathIsProtectedApi(relative))
                {
                    return -1;
                }

                SeleneSetSafReadPath(out, alias, relative);
                return 2;
            }

            if (SeleneVFSSafFileExists(alias, filename) &&
                !SeleneSafPathIsDirectory(alias, filename))
            {
                if (!allow_api && SelenePathIsProtectedApi(filename))
                {
                    return -1;
                }

                SeleneSetSafReadPath(out, alias, filename);
                return 2;
            }
        }
    }

    /*
     * 4) PhysicsFS priority search (game-root aware).
     */
    {
        char realPath[SELENE_VFS_PATH_MAX];
        SeleneVFSStorage storage = SELENE_VFS_STORAGE_INTERNAL;

        if (SeleneVFSResolvePathEx(
                filename,
                realPath,
                sizeof(realPath),
                &storage))
        {
            SeleneSetPhysfsReadPath(out, storage, realPath);

            if (!allow_api && SelenePathIsProtectedApi(out->relative))
            {
                return -1;
            }

            return 1;
        }
    }

    /*
     * 5) Only the explicitly selected startup SAF alias is eligible for
     * unqualified bootstrap reads. Other persisted mounts are permissions,
     * not launch targets. Explicit Alias:path access remains supported above.
     */
    {
        SeleneCorePump();

        const char *alias = SeleneVFSGetDefaultSAFAlias();
        const char *rootDir = SeleneVFSGetGameRootDir();

        if (alias != NULL && alias[0] != '\0')
        {
            char relative[SELENE_VFS_PATH_MAX];

            if (rootDir != NULL && rootDir[0] != '\0' &&
                SeleneJoinRelativePath(rootDir, filename, relative, sizeof(relative)) &&
                SeleneVFSSafFileExists(alias, relative) &&
                !SeleneSafPathIsDirectory(alias, relative))
            {
                if (!allow_api && SelenePathIsProtectedApi(relative))
                    return -1;

                SeleneSetSafReadPath(out, alias, relative);
                return 2;
            }

            if (SeleneVFSSafFileExists(alias, filename) &&
                !SeleneSafPathIsDirectory(alias, filename))
            {
                if (!allow_api && SelenePathIsProtectedApi(filename))
                    return -1;

                SeleneSetSafReadPath(out, alias, filename);
                return 2;
            }
        }
    }

    return 0;
}


static int SeleneLoadSafLuaFile(
    lua_State *L,
    const char *alias,
    const char *relative,
    const char *displayName
)
{
    int dataSize = 0;

    unsigned char *data = SeleneVFSSafLoadFileData(
        alias,
        relative,
        &dataSize
    );

    if (data == NULL)
    {
        lua_pushfstring(
            L,
            "cannot open %s through SAF '%s'",
            displayName,
            alias
        );

        return LUA_ERRFILE;
    }

    char chunkName[SELENE_VFS_PATH_MAX + 96];

    snprintf(
        chunkName,
        sizeof(chunkName),
        "@%s:%s",
        alias,
        relative
    );

    int status = luaL_loadbufferx(
        L,
        (const char *)data,
        (size_t)dataSize,
        chunkName,
        NULL
    );

    free(data);

    return status;
}


/* ============================================================
 * Resolve + compile one Lua file through the VFS
 *
 * found_storage / found_relative / found_alias describe where the
 * file was found.  They are used to configure the game root after
 * the root main.lua is loaded.
 * ============================================================ */

static int SeleneLoadLuaFileFromVFS(
    lua_State *L,
    const char *filename,
    int allow_api,
    SeleneVFSStorage *found_storage,
    char *found_relative,
    size_t found_relative_size,
    char *found_alias,
    size_t found_alias_size
)
{
    if (L == NULL || filename == NULL)
    {
        if (L != NULL)
        {
            lua_pushliteral(L, "invalid Lua VFS filename");
        }

        return LUA_ERRFILE;
    }

    if (found_storage != NULL)
    {
        *found_storage = SELENE_VFS_STORAGE_INTERNAL;
    }

    if (found_relative != NULL && found_relative_size > 0)
    {
        found_relative[0] = '\0';
    }

    if (found_alias != NULL && found_alias_size > 0)
    {
        found_alias[0] = '\0';
    }

    SeleneReadPath resolved;
    int result = SeleneResolveReadPath(filename, allow_api, &resolved);

    if (result < 0)
    {
        lua_pushfstring(
            L,
            "[Access Denied] '%s' belongs to the API folder",
            filename
        );

        return LUA_ERRRUN;
    }

    if (result == 0)
    {
        lua_pushfstring(
            L,
            "cannot open %s: not found in the game root, "
            "internal, external, user, assets or SAF",
            filename
        );

        return SELENE_ERR_NOTFOUND;
    }

    if (found_storage != NULL)
    {
        *found_storage = resolved.storage;
    }

    if (found_relative != NULL && found_relative_size > 0)
    {
        snprintf(
            found_relative,
            found_relative_size,
            "%s",
            resolved.relative
        );
    }

    if (found_alias != NULL && found_alias_size > 0)
    {
        snprintf(
            found_alias,
            found_alias_size,
            "%s",
            resolved.alias
        );
    }

    int status;

    if (result == 2)
    {
        status = SeleneLoadSafLuaFile(
            L,
            resolved.alias,
            resolved.relative,
            filename
        );
    }
    else
    {
        status = SeleneLoadResolvedLuaFile(
            L,
            resolved.virtualPath
        );
    }

    return status;
}


/* ============================================================
 * Lua VFS Searcher
 *
 * require("player") tries player.lua / player/init.lua
 *
 * Order: internal -> external -> user -> assets -> SAF
 * ============================================================ */

static int SeleneVFSLuaSearcher(lua_State *L)
{
    const char *name = luaL_checkstring(L, 1);

    /*
     * Use the context flag only.  The API bootstrap frame stays on
     * the Lua stack while main.lua runs, so walking the stack would
     * leak internal access into game code.
     */
    int allow_api =
        SeleneIsInternalContext(L);

    char modpath[512];
    strncpy(modpath, name, sizeof(modpath) - 1);
    modpath[sizeof(modpath) - 1] = '\0';

    /*
     * Convert Lua module separators ('.') to path separators ('/').
     * For an explicit SAF alias ("Alias:mod.sub") only the part after
     * the colon is a module path; dots in the alias itself are kept.
     */
    {
        char *colon = strchr(modpath, ':');
        char *p = colon != NULL ? colon + 1 : modpath;
        for (; *p; ++p) {
            if (*p == '.') *p = '/';
        }
    }

    const char *formats[] = { "%s.lua", "%s/init.lua" };
    char errors[4096];
    errors[0] = '\0';

    for (size_t i = 0; i < sizeof(formats) / sizeof(formats[0]); ++i) {
        char candidate[1024];
        int written = snprintf(candidate, sizeof(candidate), formats[i], modpath);
        if (written < 0 || (size_t)written >= sizeof(candidate))
            continue;

        int status = SeleneLoadLuaFileFromVFS(
            L,
            candidate,
            allow_api,
            NULL,
            NULL,
            0,
            NULL,
            0
        );

        if (status == LUA_OK)
            return 1;

        /*
         * Only a missing file lets require() try the next candidate.
         * Syntax errors, access denied and runtime failures propagate.
         */
        if (status != SELENE_ERR_NOTFOUND)
            return lua_error(L);

        const char *message = lua_tostring(L, -1);
        if (message != NULL) {
            size_t used = strlen(errors);
            if (used + 2 < sizeof(errors))
                strncat(errors, "\n\t", sizeof(errors) - used - 1);
            used = strlen(errors);
            if (used + 1 < sizeof(errors))
                strncat(errors, message, sizeof(errors) - used - 1);
        }
        lua_pop(L, 1);
    }

    {
        char saf_list[512];
        saf_list[0] = '\0';
        int n = SeleneVFSGetSafMountCount();
        for (int i = 0; i < n; ++i) {
            const char *a = SeleneVFSGetSafMountAlias(i);
            if (!a) continue;
            size_t used = strlen(saf_list);
            if (used > 0 && used + 2 < sizeof(saf_list))
                strncat(saf_list, ", ", sizeof(saf_list) - used - 1);
            used = strlen(saf_list);
            strncat(saf_list, a, sizeof(saf_list) - used - 1);
        }

        if (saf_list[0] != '\0') {
            lua_pushfstring(
                L,
                "\n\tno VFS file '%s' (searched game root, internal, external, user, assets, SAF[%s])%s",
                name, saf_list, errors);
        } else {
            lua_pushfstring(
                L,
                "\n\tno VFS file '%s' (searched game root, internal, external, user, assets; no SAF mounts)%s",
                name, errors);
        }
    }
    return 1;
}


/* ============================================================
 * Register Lua VFS searcher
 *
 * LuaJIT 2.1:
 *
 *     package.loaders
 *
 * Lua 5.2+:
 *
 *     package.searchers
 *
 * The VFS searcher is placed after package.preload whenever
 * possible, so embedded raylib/Raylib modules retain priority.
 * ============================================================ */

static void SeleneRegisterLuaVFS(
    lua_State *L
)
{
    if (L == NULL)
    {
        return;
    }

    lua_getglobal(
        L,
        "package"
    );

    if (!lua_istable(L, -1))
    {
        lua_pop(
            L,
            1
        );

        return;
    }

    const char *searcher_field =
        "loaders";

    lua_getfield(
        L,
        -1,
        searcher_field
    );

    if (!lua_istable(L, -1))
    {
        lua_pop(
            L,
            1
        );

        searcher_field =
            "searchers";

        lua_getfield(
            L,
            -1,
            searcher_field
        );
    }

    if (!lua_istable(L, -1))
    {
        lua_pop(
            L,
            2
        );

        return;
    }

    int length =
        (int)lua_objlen(
            L,
            -1
        );

    int insert_index =
        length > 0
            ? 2
            : 1;

    for (
        int i = length + 1;
        i > insert_index;
        --i
    )
    {
        lua_rawgeti(
            L,
            -1,
            i - 1
        );

        lua_rawseti(
            L,
            -2,
            i
        );
    }

    lua_pushcfunction(
        L,
        SeleneVFSLuaSearcher
    );

    lua_rawseti(
        L,
        -2,
        insert_index
    );

    lua_pop(
        L,
        2
    );
}


/* ============================================================
 * Selene Isolation & Access Control
 * ============================================================ */

static int IsCallerInternalSelene(lua_State *L)
{
    lua_Debug ar;
    int level = 1;

    while (lua_getstack(L, level, &ar))
    {
        if (lua_getinfo(L, "S", &ar))
        {
            if (ar.source)
            {
                const char *src = ar.source;
                if (*src == '@') src++;

                if (strncmp(src, "selene/", 7) == 0 ||
                    strncmp(src, "selene.", 7) == 0 ||
                    strcmp(src, "selene") == 0)
                {
                    return 1;
                }
            }
        }
        level++;
    }

    return 0;
}

static int IsSeleneSubmodule(const char *name)
{
    if (name == NULL) return 0;

    if (strncmp(name, "selene.", 7) == 0 || strncmp(name, "selene/", 7) == 0)
    {
        const char *sub = name + 7;
        if (strcmp(sub, "init") == 0 || strcmp(sub, "init.lua") == 0 || *sub == '\0')
        {
            return 0;
        }
        return 1;
    }

    return 0;
}


/* ============================================================
 * Embedded Selene module lookup
 * ============================================================ */

static const SeleneEmbeddedModule *FindEmbeddedSeleneModule(const char *name)
{
    if (name == NULL) return NULL;

    for (size_t i = 0; i < selene_module_count; ++i)
    {
        if (selene_modules[i].name != NULL && strcmp(selene_modules[i].name, name) == 0)
        {
            return &selene_modules[i];
        }
    }

    return NULL;
}


/* ============================================================
 * package.loaded helpers
 * ============================================================ */

static int SelenePushPackageLoaded(lua_State *L, const char *name)
{
    if (name == NULL) return 0;

    lua_getglobal(L, "package");
    if (!lua_istable(L, -1)) { lua_pop(L, 1); return 0; }

    lua_getfield(L, -1, "loaded");
    if (!lua_istable(L, -1)) { lua_pop(L, 2); return 0; }

    lua_getfield(L, -1, name);
    return 1;
}

static int SeleneGetCachedModule(lua_State *L, const char *name)
{
    if (!SelenePushPackageLoaded(L, name)) return 0;

    int type = lua_type(L, -1);
    if (type == LUA_TNIL || type == LUA_TNONE)
    {
        lua_pop(L, 3);
        return 0;
    }

    lua_remove(L, -2);
    lua_remove(L, -2);
    return 1;
}

static int SeleneSetCachedModule(lua_State *L, const char *name)
{
    if (name == NULL) return 0;

    lua_getglobal(L, "package");
    if (!lua_istable(L, -1)) { lua_pop(L, 1); return 0; }

    lua_getfield(L, -1, "loaded");
    if (!lua_istable(L, -1)) { lua_pop(L, 2); return 0; }

    lua_pushvalue(L, -3);
    lua_setfield(L, -2, name);
    lua_pop(L, 2);
    return 1;
}


/* ============================================================
 * Execute embedded Selene module
 * ============================================================ */

static int ExecuteEmbeddedSeleneModule(lua_State *L, const SeleneEmbeddedModule *module, int nresults)
{
    if (module == NULL || module->source == NULL || module->size == 0)
    {
        lua_pushliteral(L, "invalid or empty embedded Selene module");
        return LUA_ERRRUN;
    }

    int status = luaL_loadbufferx(
        L,
        module->source,
        module->size,
        module->name != NULL ? module->name : "@selene",
        NULL
    );

    if (status != LUA_OK) return status;

    return lua_pcall(L, 0, nresults, 0);
}


/* ============================================================
 * Call original Lua require()
 * ============================================================ */

static int CallOriginalRequire(lua_State *L, const char *name)
{
    lua_pushlightuserdata(L, &selene_original_require_key);
    lua_rawget(L, LUA_REGISTRYINDEX);

    if (!lua_isfunction(L, -1))
    {
        lua_pop(L, 1);
        lua_pushliteral(L, "original Lua require() is unavailable");
        return LUA_ERRRUN;
    }

    lua_pushstring(L, name);
    return lua_pcall(L, 1, 1, 0);
}


/* ============================================================
 * Custom require()
 *
 * Rules:
 *
 * External:
 *     require("selene")          -> allowed
 *     require("raylib")          -> allowed
 *      *     require("player")          -> VFS
 *     require("selene.graphics") -> blocked
 *
 * Internal Selene:
 *     require("selene")          -> allowed
 *     require("selene.*")        -> allowed
 *     require("raylib")          -> allowed
 *     require("Selene")          -> allowed
 *     require("player")          -> VFS
 * ============================================================ */

static int SeleneRequire(
    lua_State *L
)
{
    const char *name =
        luaL_checkstring(
            L,
            1
        );

    int internal =
        SeleneIsInternalContext(
            L
        );

    /* Native platform APIs exposed as a private Selene submodule. */
    if (strcmp(name, "selene.vfs") == 0)
    {
        lua_getglobal(L, "__selene_vfs");
        if (lua_istable(L, -1)) return 1;
        lua_pop(L, 1);
        return luaL_error(L, "Selene VFS module is not initialized");
    }

    /*
     * --------------------------------------------------------
     * Private embedded Selene submodules
     * --------------------------------------------------------
     */

    if (
        IsSeleneSubmodule(name)
    )
    {
        if (
            !internal &&
            !IsCallerInternalSelene(L)
        )
        {
            return luaL_error(
                L,
                "[Access Denied] "
                "Selene submodule '%s' is private. "
                "Use require(\"selene\")",
                name
            );
        }

        if (
            SeleneGetCachedModule(
                L,
                name
            )
        )
        {
            return 1;
        }

        const SeleneEmbeddedModule *module =
            FindEmbeddedSeleneModule(
                name
            );

        if (module == NULL)
        {
            return luaL_error(
                L,
                "no embedded Selene module '%s'",
                name
            );
        }

        int old_internal =
            internal;

        SeleneSetInternalContext(
            L,
            1
        );

        int status =
            ExecuteEmbeddedSeleneModule(
                L,
                module,
                1
            );

        SeleneSetInternalContext(
            L,
            old_internal
        );

        if (status != LUA_OK)
        {
            return lua_error(
                L
            );
        }

        if (lua_isnil(L, -1))
        {
            lua_pop(
                L,
                1
            );

            lua_pushboolean(
                L,
                1
            );
        }

        lua_pushvalue(
            L,
            -1
        );

        if (
            !SeleneSetCachedModule(
                L,
                name
            )
        )
        {
            lua_pop(
                L,
                1
            );

            return luaL_error(
                L,
                "unable to cache Selene module '%s'",
                name
            );
        }

        return 1;
    }


    /*
     * --------------------------------------------------------
     * Public embedded Selene root
     * --------------------------------------------------------
     */

    if (
        strcmp(
            name,
            "selene"
        ) == 0
    )
    {
        if (
            SeleneGetCachedModule(
                L,
                name
            )
        )
        {
            return 1;
        }

        /*
         * A require("selene") made while selene/init.lua is
         * already executing must return the root table instead
         * of recursively executing init.lua.
         */
        if (
            SeleneIsRootLoading(
                L
            )
        )
        {
            lua_getglobal(
                L,
                "selene"
            );

            if (
                lua_istable(
                    L,
                    -1
                )
            )
            {
                return 1;
            }

            lua_pop(
                L,
                1
            );

            return luaL_error(
                L,
                "selene is currently loading "
                "but its global table is unavailable"
            );
        }

        const SeleneEmbeddedModule *module =
            FindEmbeddedSeleneModule(
                "selene"
            );

        if (module == NULL)
        {
            module =
                FindEmbeddedSeleneModule(
                    "selene.init"
                );
        }

        if (module == NULL)
        {
            return luaL_error(
                L,
                "no embedded Selene root module"
            );
        }

        int old_internal =
            internal;

        SeleneSetRootLoading(
            L,
            1
        );

        SeleneSetInternalContext(
            L,
            1
        );

        int status =
            ExecuteEmbeddedSeleneModule(
                L,
                module,
                1
            );

        SeleneSetInternalContext(
            L,
            old_internal
        );

        SeleneSetRootLoading(
            L,
            0
        );

        if (status != LUA_OK)
        {
            return lua_error(
                L
            );
        }

        if (lua_isnil(L, -1))
        {
            lua_pop(
                L,
                1
            );

            lua_pushboolean(
                L,
                1
            );
        }

        lua_pushvalue(
            L,
            -1
        );

        if (
            !SeleneSetCachedModule(
                L,
                name
            )
        )
        {
            lua_pop(
                L,
                1
            );

            return luaL_error(
                L,
                "unable to cache Selene root module"
            );
        }

        return 1;
    }


    /*
     * --------------------------------------------------------
     * Public external modules
     *
     * The original require() now sees our VFS searcher before
     * the normal Lua filesystem searcher.
     *
     * raylib is already in package.preload and remains
     * available normally.
     * --------------------------------------------------------
     */

    int status =
        CallOriginalRequire(
            L,
            name
        );

    if (status != LUA_OK)
    {
        return lua_error(
            L
        );
    }

    return 1;
}


/* ============================================================
 * Custom dofile()
 *
 * External filesystem code cannot access embedded Selene
 * submodules.
 *
 * Embedded Selene code may access its private selene.* modules.
 *
 * Normal files always pass through Selene VFS.
 * ============================================================ */

static int SeleneDofile(
    lua_State *L
)
{
    const char *filename =
        luaL_checkstring(
            L,
            1
        );


    /*
     * --------------------------------------------------------
     * Private embedded Selene submodule
     * --------------------------------------------------------
     */

    if (
        IsSeleneSubmodule(
            filename
        )
    )
    {
        if (
            !SeleneIsInternalContext(L) &&
            !IsCallerInternalSelene(L)
        )
        {
            return luaL_error(
                L,
                "[Access Denied] "
                "Selene submodule '%s' is private. "
                "Use require(\"selene\")",
                filename
            );
        }

        const SeleneEmbeddedModule *module =
            FindEmbeddedSeleneModule(
                filename
            );

        if (module == NULL)
        {
            return luaL_error(
                L,
                "no embedded Selene module '%s'",
                filename
            );
        }

        int old_internal =
            SeleneIsInternalContext(
                L
            );

        SeleneSetInternalContext(
            L,
            1
        );

        int status =
            ExecuteEmbeddedSeleneModule(
                L,
                module,
                LUA_MULTRET
            );

        SeleneSetInternalContext(
            L,
            old_internal
        );

        if (status != LUA_OK)
        {
            return lua_error(
                L
            );
        }

        lua_remove(
            L,
            1
        );

        return lua_gettop(
            L
        );
    }


    /*
     * --------------------------------------------------------
     * Selene root is a module, not a filesystem file.
     * --------------------------------------------------------
     */

    if (
        strcmp(
            filename,
            "selene"
        ) == 0
    )
    {
        return luaL_error(
            L,
            "use require(\"selene\") for the Selene root module"
        );
    }


    /*
     * --------------------------------------------------------
     * Normal VFS file
     *
     * Filesystem code is always EXTERNAL.
     * --------------------------------------------------------
     */

    lua_settop(
        L,
        1
    );

    int old_internal =
        SeleneIsInternalContext(
            L
        );

    /*
     * Captured before the loaded chunk switches to external
     * context.  Stack walking is not used because the API
     * bootstrap frame remains below main.lua for the whole run.
     */
    int allow_api =
        old_internal;

    /*
     * The No Game picker can load the entry point through an explicit
     * SAF alias ("Folder:main.lua"). It is still the root game entry
     * and must establish the game root exactly like bare "main.lua".
     */
    const char *entry_name = strrchr(filename, ':');
    entry_name = entry_name != NULL ? entry_name + 1 : filename;
    entry_name = strrchr(entry_name, '/')
        ? strrchr(entry_name, '/') + 1
        : entry_name;
    bool is_root_main =
        SeleneIsRootLoading(L) &&
        strcmp(entry_name, "main.lua") == 0;

    SeleneVFSStorage found_storage =
        SELENE_VFS_STORAGE_INTERNAL;

    char found_relative[1024];
    char found_alias[64];

    found_relative[0] = '\0';
    found_alias[0] = '\0';

    SeleneSetInternalContext(
        L,
        0
    );

    int status =
        SeleneLoadLuaFileFromVFS(
            L,
            filename,
            allow_api,
            &found_storage,
            found_relative,
            sizeof(found_relative),
            found_alias,
            sizeof(found_alias)
        );

    /*
     * Missing file: tag the error with the exact requested name so
     * init.lua can tell a missing main.lua apart from any other
     * error (missing module, syntax error, runtime error...).
     */
    if (status == SELENE_ERR_NOTFOUND)
    {
        const char *detail = lua_tostring(L, -1);

        lua_pushfstring(
            L,
            SELENE_NOT_FOUND_TAG " %s\n  %s",
            filename,
            detail != NULL ? detail : "not found"
        );

        SeleneSetInternalContext(
            L,
            old_internal
        );

        return lua_error(L);
    }

    /*
     * main.lua defines the game root.
     *
     * Every unqualified read starts at the directory that contains
     * main.lua, then falls back to the other storages.
     */
    if (
        status == LUA_OK &&
        is_root_main
    )
    {
        char root_dir[1024];
        SelenePathDirname(
            found_relative,
            root_dir,
            sizeof(root_dir)
        );

        if (found_alias[0] != '\0')
        {
            SeleneVFSSetGameRootSAF(
                found_alias,
                root_dir
            );

            SeleneVFSSetDefaultSAFAlias(
                found_alias
            );

            LOGI(
                "main.lua from SAF '%s:%s' -> game root",
                found_alias,
                root_dir
            );
        }
        else
        {
            SeleneVFSSetGameRoot(
                found_storage,
                root_dir
            );

            SeleneVFSSetDefaultSAFAlias(
                NULL
            );

            SeleneVFSSetDefaultIOStorage(
                found_storage
            );

            LOGI(
                "main.lua from %s:%s -> game root",
                SeleneVFSGetStorageName(found_storage),
                root_dir
            );
        }
    }

    if (status == LUA_OK)
    {
        status =
            lua_pcall(
                L,
                0,
                LUA_MULTRET,
                0
            );
    }

    SeleneSetInternalContext(
        L,
        old_internal
    );

    if (status != LUA_OK)
    {
        return lua_error(
            L
        );
    }

    lua_remove(
        L,
        1
    );

    return lua_gettop(
        L
    );
}




/* ============================================================
 * Custom loadfile()
 *
 * Compiles a Lua chunk through the Selene VFS without executing it.
 * Supports the same storages and SAF aliases as dofile():
 *
 *     loadfile("main.lua")
 *     loadfile("internal:player.lua")
 *     loadfile("MyFolder:data/init.lua")
 * ============================================================ */

static int SeleneLoadfile(
    lua_State *L
)
{
    const char *filename =
        luaL_checkstring(
            L,
            1
        );

    /*
     * Use the context flag only.  The API bootstrap frame stays on
     * the Lua stack while main.lua runs, so walking the stack would
     * leak internal access into game code.
     */
    int allow_api =
        SeleneIsInternalContext(L);

    int status =
        SeleneLoadLuaFileFromVFS(
            L,
            filename,
            allow_api,
            NULL,
            NULL,
            0,
            NULL,
            0
        );

    if (status == LUA_OK)
    {
        return 1;
    }

    if (
        lua_gettop(L) < 1 ||
        !lua_isstring(L, -1)
    )
    {
        lua_pushfstring(
            L,
            "cannot load '%s' through Selene VFS",
            filename
        );
    }

    lua_pushnil(
        L
    );

    lua_insert(
        L,
        -2
    );

    return 2;
}


/* ============================================================
 * Capture Lua Error
 * ============================================================ */

static void CaptureLuaError(lua_State *L, char *buffer, size_t buffer_size)
{
    if (buffer == NULL || buffer_size == 0) return;

    buffer[0] = '\0';

    if (L == NULL)
    {
        snprintf(buffer, buffer_size, "Lua state is NULL.");
        return;
    }

    const char *message = lua_tostring(L, -1);
    if (message == NULL) message = "Lua error object is not a string.";

    snprintf(buffer, buffer_size, "%s", message);
    luaL_traceback(L, L, message, 1);

    const char *traceback = lua_tostring(L, -1);
    if (traceback != NULL && traceback[0] != '\0')
    {
        size_t used = strlen(buffer);
        if (used + 2 < buffer_size) strncat(buffer, "\n\n", buffer_size - used - 1);

        used = strlen(buffer);
        if (used + 1 < buffer_size) strncat(buffer, traceback, buffer_size - used - 1);
    }

    lua_pop(L, 1);
}


/* ============================================================
 * Embedded Core Modules Registration
 * ============================================================ */

/* Selene VFS entry points are registered below. */

static int SeleneLuaVFSOpenFolder(lua_State *L)
{
    lua_pushboolean(L, SeleneVFSOpenFolder());
    return 1;
}

static int SeleneLuaVFSWaitOpenFolder(lua_State *L)
{
    int timeout = luaL_optint(L, 1, -1);
    char alias[256] = {0};
    if (!SeleneVFSWaitOpenFolder(alias, sizeof(alias), timeout))
        lua_pushnil(L);
    else
        lua_pushstring(L, alias);
    return 1;
}

static int SeleneLuaVFSPollOpenFolder(lua_State *L)
{
    char alias[256] = {0};
    if (SeleneVFSPollOpenFolder(alias, sizeof(alias)))
        lua_pushstring(L, alias);
    else
        lua_pushnil(L);
    return 1;
}

static int SeleneLuaVFSIsOpenFolderPending(lua_State *L)
{
    lua_pushboolean(L, SeleneVFSIsOpenFolderPending());
    return 1;
}

static int SeleneLuaVFSWasOpenFolderCancelled(lua_State *L)
{
    lua_pushboolean(L, SeleneVFSWasOpenFolderCancelled());
    return 1;
}

/* Raylib filesystem compatibility: directory and metadata operations must
 * observe the same mounted namespace as LoadFileData/LoadFileText. */
static int SeleneLuaVFSFileExists(lua_State *L)
{
    const char *path = luaL_checkstring(L, 1);
    lua_pushboolean(L, SeleneVFSFileExists(path));
    return 1;
}

static int SeleneLuaVFSDirectoryExists(lua_State *L)
{
    const char *path = luaL_checkstring(L, 1);
    lua_pushboolean(L, SeleneVFSIsDirectory(path));
    return 1;
}

static int SeleneLuaVFSListDirectory(lua_State *L)
{
    const char *path = luaL_optstring(L, 1, ".");
    const char *filter = lua_isnoneornil(L, 2) ? NULL : luaL_checkstring(L, 2);
    int recursive = lua_toboolean(L, 3);
    int count = 0;
    char **files = SeleneVFSListDirectoryEx(path, filter, recursive, &count);

    lua_createtable(L, count > 0 ? count : 0, 0);
    for (int i = 0; i < count; ++i)
    {
        lua_pushstring(L, files[i] ? files[i] : "");
        lua_rawseti(L, -2, i + 1);
    }
    SeleneVFSFreeDirectoryList(files, count);
    return 1;
}

static int SeleneLuaVFSGetDirectoryFileCount(lua_State *L)
{
    const char *path = luaL_optstring(L, 1, ".");
    const char *filter = lua_isnoneornil(L, 2) ? NULL : luaL_checkstring(L, 2);
    int recursive = lua_toboolean(L, 3);
    lua_pushinteger(L, SeleneVFSGetDirectoryFileCountEx(path, filter, recursive));
    return 1;
}

static int SeleneLuaVFSMakeDirectory(lua_State *L)
{ lua_pushboolean(L, SeleneVFSMakeDirectory(luaL_checkstring(L, 1))); return 1; }
static int SeleneLuaVFSDeleteFile(lua_State *L)
{ lua_pushboolean(L, SeleneVFSDeleteFile(luaL_checkstring(L, 1))); return 1; }
static int SeleneLuaVFSRenameFile(lua_State *L)
{ lua_pushboolean(L, SeleneVFSRenameFile(luaL_checkstring(L, 1), luaL_checkstring(L, 2))); return 1; }
static int SeleneLuaVFSCopyFile(lua_State *L)
{ lua_pushboolean(L, SeleneVFSCopyFile(luaL_checkstring(L, 1), luaL_checkstring(L, 2))); return 1; }
static int SeleneLuaVFSMoveFile(lua_State *L)
{ lua_pushboolean(L, SeleneVFSMoveFile(luaL_checkstring(L, 1), luaL_checkstring(L, 2))); return 1; }
static int SeleneLuaVFSGetFileLength(lua_State *L)
{ lua_pushinteger(L, SeleneVFSGetFileLength(luaL_checkstring(L, 1))); return 1; }
static int SeleneLuaVFSGetFileModTime(lua_State *L)
{ lua_pushnumber(L, (lua_Number)SeleneVFSGetFileModTime(luaL_checkstring(L, 1))); return 1; }
static int SeleneLuaVFSFileTextFindIndex(lua_State *L)
{ lua_pushinteger(L, SeleneVFSFileTextFindIndex(luaL_checkstring(L, 1), luaL_checkstring(L, 2))); return 1; }
static int SeleneLuaVFSFileTextReplace(lua_State *L)
{ lua_pushinteger(L, SeleneVFSFileTextReplace(luaL_checkstring(L, 1), luaL_checkstring(L, 2), luaL_checkstring(L, 3))); return 1; }

static int SeleneLuaOpenVFSModule(lua_State *L)
{
    lua_newtable(L);
    lua_pushcfunction(L, SeleneLuaVFSOpenFolder);
    lua_setfield(L, -2, "OpenFolder");
    lua_pushcfunction(L, SeleneLuaVFSWaitOpenFolder);
    lua_setfield(L, -2, "WaitOpenFolder");
    lua_pushcfunction(L, SeleneLuaVFSPollOpenFolder);
    lua_setfield(L, -2, "PollOpenFolder");
    lua_pushcfunction(L, SeleneLuaVFSIsOpenFolderPending);
    lua_setfield(L, -2, "IsOpenFolderPending");
    lua_pushcfunction(L, SeleneLuaVFSWasOpenFolderCancelled);
    lua_setfield(L, -2, "WasOpenFolderCancelled");
    lua_pushcfunction(L, SeleneLuaVFSFileExists);
    lua_setfield(L, -2, "FileExists");
    lua_pushcfunction(L, SeleneLuaVFSDirectoryExists);
    lua_setfield(L, -2, "DirectoryExists");
    lua_pushcfunction(L, SeleneLuaVFSListDirectory);
    lua_setfield(L, -2, "ListDirectory");
    lua_pushcfunction(L, SeleneLuaVFSGetDirectoryFileCount);
    lua_setfield(L, -2, "GetDirectoryFileCount");
    lua_pushcfunction(L, SeleneLuaVFSMakeDirectory);
    lua_setfield(L, -2, "MakeDirectory");
    lua_pushcfunction(L, SeleneLuaVFSDeleteFile);
    lua_setfield(L, -2, "DeleteFile");
    lua_pushcfunction(L, SeleneLuaVFSRenameFile);
    lua_setfield(L, -2, "RenameFile");
    lua_pushcfunction(L, SeleneLuaVFSCopyFile);
    lua_setfield(L, -2, "CopyFile");
    lua_pushcfunction(L, SeleneLuaVFSMoveFile);
    lua_setfield(L, -2, "MoveFile");
    lua_pushcfunction(L, SeleneLuaVFSGetFileLength);
    lua_setfield(L, -2, "GetFileLength");
    lua_pushcfunction(L, SeleneLuaVFSGetFileModTime);
    lua_setfield(L, -2, "GetFileModTime");
    lua_pushcfunction(L, SeleneLuaVFSFileTextFindIndex);
    lua_setfield(L, -2, "FileTextFindIndex");
    lua_pushcfunction(L, SeleneLuaVFSFileTextReplace);
    lua_setfield(L, -2, "FileTextReplace");
    return 1;
}

static int RegisterSeleneVFSLuaModule(lua_State *L)
{
    /* SeleneRequire resolves private selene.* modules from its embedded
     * registry, so package.preload is intentionally not used here. */
    SeleneLuaOpenVFSModule(L);
    lua_setglobal(L, "__selene_vfs");
    return 1;
}

static int ProtectedRegisterCoreModules(lua_State *L)
{
    if (!RegisterRaylibEmbeddedModules(L))
    {
        return lua_error(L);
    }

    if (!RegisterSeleneVFSLuaModule(L))
    {
        return luaL_error(L, "unable to register selene.vfs module");
    }

    if (!SeleneRegisterNetworkModules(L))
    {
        return luaL_error(L, "unable to register LuaSocket/ENet modules");
    }

    return 0;
}



/* ============================================================
 * Lua IO bridge backed by Selene VFS + PhysicsFS
 *
 * Unqualified Lua IO paths use the application's default IO
 * storage selected when main.lua is resolved:
 *
 *     internal / external / user
 *     assets -> internal on Android
 *
 * Explicit protocol paths bypass the default:
 *
 *     internal:file.dat
 *     external:file.dat
 *     user:file.dat
 *     assets:file.dat
 * ============================================================ */

#define SELENE_VFS_FILE_METATABLE "Selene.VFSFile"

/*
 * A Lua file handle may be backed either by PhysicsFS (internal,
 * external, user, assets) or by a SAF document (content:// tree).
 *
 * PhysicsFS handles stream directly.  SAF handles are buffered in
 * memory because the SAF bridge is document based; writes are flushed
 * back through SeleneVFSSafSaveFileData() on flush()/close().
 */
typedef enum SeleneVFSBackend
{
    SELENE_VFS_BACKEND_PHYSFS = 0,
    SELENE_VFS_BACKEND_SAF = 1
} SeleneVFSBackend;

typedef struct SeleneVFSFile
{
    SeleneVFSBackend backend;

    SeleneVFSStream *file;

    unsigned char *buffer;
    size_t size;
    size_t position;
    size_t capacity;

    int open;
    int writable;
    int dirty;

    char saf_alias[64];
    char *saf_path;
} SeleneVFSFile;


/* ============================================================
 * Explicit protocol detection
 * ============================================================ */

static int SeleneHasExplicitVFSProtocol(
    const char *filename
)
{
    if (filename == NULL)
    {
        return 0;
    }

    if (
        strncmp(filename, "internal:", 9) == 0 ||
        strncmp(filename, "external:", 9) == 0 ||
        strncmp(filename, "user:", 5) == 0 ||
        strncmp(filename, "assets:", 7) == 0
    )
    {
        return 1;
    }

    if (
        strncmp(filename, "internal/", 9) == 0 ||
        strncmp(filename, "external/", 9) == 0 ||
        strncmp(filename, "user/", 5) == 0 ||
        strncmp(filename, "assets/", 7) == 0
    )
    {
        return 1;
    }

    return 0;
}


/* ============================================================
 * IO path resolution (PhysicsFS vs SAF)
 * ============================================================ */

/*
 * Resolve an io.open()/io.lines() path.
 *
 * Returns:
 *    1 -> PhysicsFS path written to outPath
 *    2 -> SAF alias/path written to outAlias/outSafPath
 *    0 -> generic failure
 *   -1 -> access denied (API folder)
 *
 * Reads use the same resolver as require()/dofile()/loadfile(), so
 * unqualified names start at the game root and then fall back to
 * every other storage and SAF mount.
 *
 * Writes always target the game root when it is a SAF mount,
 * otherwise they are handed to the VFS unqualified and the VFS
 * applies the game root directory itself.
 */
static int SeleneResolveIOPath(
    const char *filename,
    int forWrite,
    int allow_api,
    char *outPath,
    size_t outPathSize,
    char *outAlias,
    size_t outAliasSize,
    char **outSafPath
)
{
    if (filename == NULL || outPath == NULL || outPathSize == 0)
        return 0;

    outPath[0] = '\0';
    if (outAlias != NULL && outAliasSize > 0)
        outAlias[0] = '\0';
    if (outSafPath != NULL)
        *outSafPath = NULL;

    /*
     * Explicit SAF alias: Alias:path or Alias/path
     */
    {
        char alias[64];
        const char *relative = NULL;

        if (SeleneVFSSafParsePath(filename, alias, sizeof(alias), &relative)) {
            if (!allow_api &&
                SelenePathIsProtectedApi(
                    relative != NULL ? relative : ""))
                return -1;

            if (outSafPath == NULL || outAlias == NULL || outAliasSize == 0)
                return 0;

            snprintf(outAlias, outAliasSize, "%s", alias);
            *outSafPath = strdup(relative != NULL ? relative : "");
            return *outSafPath != NULL ? 2 : 0;
        }
    }

    /*
     * The API folder is off-limits for game code, for reads and
     * writes, including explicit protocols such as
     * "internal:api/foo.lua".
     */
    if (!allow_api && SelenePathIsProtectedApi(filename))
        return -1;

    /*
     * Explicit built-in protocol always uses PhysicsFS.
     */
    if (SeleneHasExplicitVFSProtocol(filename)) {
        int written = snprintf(outPath, outPathSize, "%s", filename);
        return (written >= 0 && (size_t)written < outPathSize) ? 1 : 0;
    }

    /*
     * Reads: use the shared VFS resolver.
     */
    if (!forWrite) {
        SeleneReadPath resolved;
        int result = SeleneResolveReadPath(filename, allow_api, &resolved);

        if (result < 0)
            return -1;

        if (result == 0)
            return 0;

        if (result == 2) {
            if (outSafPath == NULL || outAlias == NULL || outAliasSize == 0)
                return 0;

            snprintf(outAlias, outAliasSize, "%s", resolved.alias);
            *outSafPath = strdup(resolved.relative);
            return *outSafPath != NULL ? 2 : 0;
        }

        {
            int written = snprintf(
                outPath, outPathSize, "%s", resolved.virtualPath);
            return (written >= 0 && (size_t)written < outPathSize) ? 1 : 0;
        }
    }

    /*
     * Writes: the SAF game root owns unqualified paths.
     */
    {
        const char *saf = SeleneVFSGetDefaultSAFAlias();

        if (saf != NULL && saf[0] != '\0') {
            if (outSafPath == NULL || outAlias == NULL || outAliasSize == 0)
                return 0;

            snprintf(outAlias, outAliasSize, "%s", saf);

            char rooted[1024];
            const char *rootDir = SeleneVFSGetGameRootDir();

            if (!SeleneJoinRelativePath(
                    rootDir,
                    filename,
                    rooted,
                    sizeof(rooted)))
            {
                snprintf(rooted, sizeof(rooted), "%s", filename);
            }

            *outSafPath = strdup(rooted);
            return *outSafPath != NULL ? 2 : 0;
        }

        /*
         * PhysicsFS write: pass the unqualified name through so the
         * VFS applies the game root directory and the default IO
         * storage.
         */
        {
            int written = snprintf(outPath, outPathSize, "%s", filename);
            return (written >= 0 && (size_t)written < outPathSize) ? 1 : 0;
        }
    }
}


/* ============================================================
 * File backend helpers
 * ============================================================ */

static int SeleneFileBufferReserve(SeleneVFSFile *handle, size_t needed)
{
    if (handle == NULL)
        return 0;

    if (needed <= handle->capacity)
        return 1;

    size_t previous = handle->capacity;
    size_t capacity = previous > 0 ? previous : 256;
    while (capacity < needed) {
        if (capacity > SIZE_MAX / 2)
            return 0;
        capacity *= 2;
    }

    unsigned char *expanded =
        (unsigned char *)RL_REALLOC(handle->buffer, capacity);
    if (expanded == NULL)
        return 0;

    /*
     * A seek past EOF followed by a write leaves a gap; keep it
     * deterministic instead of exposing uninitialized bytes.
     */
    if (capacity > previous)
        memset(expanded + previous, 0, capacity - previous);

    handle->buffer = expanded;
    handle->capacity = capacity;
    return 1;
}

static PHYSFS_sint64 SeleneFileBackendRead(
    SeleneVFSFile *handle,
    void *buffer,
    size_t bytes
)
{
    if (handle == NULL || !handle->open)
        return -1;

    if (handle->backend == SELENE_VFS_BACKEND_PHYSFS)
        return SeleneVFSFileRead(handle->file, buffer, (PHYSFS_uint64)bytes);

    if (buffer == NULL && bytes != 0)
        return -1;
    if (handle->position >= handle->size)
        return 0;

    size_t available = handle->size - handle->position;
    if (bytes > available)
        bytes = available;

    if (bytes > 0) {
        memcpy(buffer, handle->buffer + handle->position, bytes);
        handle->position += bytes;
    }

    return (PHYSFS_sint64)bytes;
}

static PHYSFS_sint64 SeleneFileBackendWrite(
    SeleneVFSFile *handle,
    const void *buffer,
    size_t bytes
)
{
    if (handle == NULL || !handle->open || !handle->writable)
        return -1;

    if (handle->backend == SELENE_VFS_BACKEND_PHYSFS)
        return SeleneVFSFileWrite(handle->file, buffer, (PHYSFS_uint64)bytes);

    if (buffer == NULL && bytes != 0)
        return -1;

    if (bytes == 0)
        return 0;

    if (handle->position > SIZE_MAX - bytes)
        return -1;

    size_t needed = handle->position + bytes;
    if (!SeleneFileBufferReserve(handle, needed))
        return -1;

    memcpy(handle->buffer + handle->position, buffer, bytes);
    handle->position += bytes;

    if (handle->position > handle->size)
        handle->size = handle->position;

    handle->dirty = 1;
    return (PHYSFS_sint64)bytes;
}

static PHYSFS_sint64 SeleneFileBackendTell(SeleneVFSFile *handle)
{
    if (handle == NULL || !handle->open)
        return -1;

    if (handle->backend == SELENE_VFS_BACKEND_PHYSFS)
        return SeleneVFSFileTell(handle->file);

    return (PHYSFS_sint64)handle->position;
}

static PHYSFS_sint64 SeleneFileBackendLength(SeleneVFSFile *handle)
{
    if (handle == NULL || !handle->open)
        return -1;

    if (handle->backend == SELENE_VFS_BACKEND_PHYSFS)
        return SeleneVFSFileLength(handle->file);

    return (PHYSFS_sint64)handle->size;
}

static int SeleneFileBackendSeek(SeleneVFSFile *handle, size_t position)
{
    if (handle == NULL || !handle->open)
        return 0;

    if (handle->backend == SELENE_VFS_BACKEND_PHYSFS)
        return SeleneVFSFileSeek(handle->file, (PHYSFS_uint64)position);

    if (!handle->writable && position > handle->size)
        return 0;

    handle->position = position;
    return 1;
}

static int SeleneFileBackendEOF(SeleneVFSFile *handle)
{
    if (handle == NULL || !handle->open)
        return 1;

    if (handle->backend == SELENE_VFS_BACKEND_PHYSFS)
        return SeleneVFSFileEOF(handle->file);

    return handle->position >= handle->size;
}

static int SeleneFileBackendFlush(SeleneVFSFile *handle)
{
    if (handle == NULL || !handle->open)
        return 0;

    if (handle->backend == SELENE_VFS_BACKEND_PHYSFS)
        return SeleneVFSFileFlush(handle->file);

    if (!handle->writable || !handle->dirty)
        return 1;

    if (handle->size > (size_t)INT_MAX)
        return 0;

    if (handle->size > 0 && handle->buffer == NULL)
        return 0;

    const void *data =
        handle->buffer != NULL ? (const void *)handle->buffer : (const void *)"";

    if (!SeleneVFSSafSaveFileData(
            handle->saf_alias,
            handle->saf_path != NULL ? handle->saf_path : "",
            data,
            (int)handle->size))
    {
        return 0;
    }

    handle->dirty = 0;
    return 1;
}

static int SeleneFileBackendClose(SeleneVFSFile *handle)
{
    if (handle == NULL || !handle->open)
        return 1;

    int ok = 1;

    if (handle->writable && !SeleneFileBackendFlush(handle))
        ok = 0;

    if (handle->backend == SELENE_VFS_BACKEND_PHYSFS) {
        if (handle->file != NULL && !SeleneVFSFileClose(handle->file))
            ok = 0;
        handle->file = NULL;
    }

    RL_FREE(handle->buffer);
    handle->buffer = NULL;
    free(handle->saf_path);
    handle->saf_path = NULL;
    handle->size = 0;
    handle->position = 0;
    handle->capacity = 0;
    handle->writable = 0;
    handle->dirty = 0;
    handle->open = 0;

    return ok;
}


/* ============================================================
 * File userdata helper
 * ============================================================ */

static SeleneVFSFile *SeleneCheckFile(
    lua_State *L,
    int index
)
{
    SeleneVFSFile *handle =
        (SeleneVFSFile *)luaL_checkudata(
            L,
            index,
            SELENE_VFS_FILE_METATABLE
        );

    if (
        handle == NULL ||
        !handle->open
    )
    {
        luaL_error(
            L,
            "attempt to use a closed Selene VFS file"
        );

        return NULL;
    }

    return handle;
}


/* ============================================================
 * Exact byte read helper
 * ============================================================ */

static int SeleneFileReadBytes(
    SeleneVFSFile *handle,
    unsigned char *buffer,
    size_t size
)
{
    size_t total = 0;

    while (total < size)
    {
        PHYSFS_sint64 read =
            SeleneFileBackendRead(
                handle,
                buffer + total,
                size - total
            );

        if (read <= 0)
        {
            return 0;
        }

        total += (size_t)read;
    }

    return 1;
}


/* ============================================================
 * Line reader
 * ============================================================ */

static char *SeleneFileReadLine(
    SeleneVFSFile *handle,
    size_t *outLength,
    int keepNewline
)
{
    if (outLength != NULL)
    {
        *outLength = 0;
    }

    size_t capacity = 256;
    size_t length = 0;

    char *buffer =
        (char *)RL_MALLOC(
            capacity
        );

    if (buffer == NULL)
    {
        return NULL;
    }

    while (1)
    {
        unsigned char c;

        PHYSFS_sint64 read =
            SeleneFileBackendRead(
                handle,
                &c,
                1
            );

        if (read != 1)
        {
            if (length == 0)
            {
                RL_FREE(buffer);
                return NULL;
            }

            break;
        }

        if (c == '\n')
        {
            if (keepNewline)
            {
                if (length + 1 >= capacity)
                {
                    capacity *= 2;

                    char *expanded =
                        (char *)RL_REALLOC(
                            buffer,
                            capacity
                        );

                    if (expanded == NULL)
                    {
                        RL_FREE(buffer);
                        return NULL;
                    }

                    buffer = expanded;
                }

                buffer[length++] = '\n';
            }

            break;
        }

        if (length + 1 >= capacity)
        {
            capacity *= 2;

            char *expanded =
                (char *)RL_REALLOC(
                    buffer,
                    capacity
                );

            if (expanded == NULL)
            {
                RL_FREE(buffer);
                return NULL;
            }

            buffer = expanded;
        }

        buffer[length++] =
            (char)c;
    }

    buffer[length] =
        '\0';

    if (outLength != NULL)
    {
        *outLength =
            length;
    }

    return buffer;
}


/* ============================================================
 * file:close()
 * ============================================================ */

static int SeleneFileClose(
    lua_State *L
)
{
    SeleneVFSFile *handle =
        (SeleneVFSFile *)luaL_checkudata(
            L,
            1,
            SELENE_VFS_FILE_METATABLE
        );

    if (
        handle == NULL ||
        !handle->open
    )
    {
        lua_pushboolean(
            L,
            1
        );

        return 1;
    }

    if (
        SeleneFileBackendClose(
            handle
        )
    )
    {
        lua_pushboolean(
            L,
            1
        );

        return 1;
    }

    lua_pushnil(L);

    lua_pushliteral(
        L,
        "Selene VFS close failed"
    );

    return 2;
}


/* ============================================================
 * __gc
 * ============================================================ */

static int SeleneFileGC(
    lua_State *L
)
{
    SeleneVFSFile *handle =
        (SeleneVFSFile *)luaL_checkudata(
            L,
            1,
            SELENE_VFS_FILE_METATABLE
        );

    if (
        handle != NULL &&
        handle->open
    )
    {
        SeleneFileBackendClose(
            handle
        );
    }

    return 0;
}


/* ============================================================
 * file:flush()
 * ============================================================ */

static int SeleneFileFlush(
    lua_State *L
)
{
    SeleneVFSFile *handle =
        SeleneCheckFile(
            L,
            1
        );

    if (
        !SeleneFileBackendFlush(
            handle
        )
    )
    {
        lua_pushnil(L);

        lua_pushfstring(
            L,
            "flush failed: %s",
            PHYSFS_getErrorByCode(
                PHYSFS_getLastErrorCode()
            )
        );

        return 2;
    }

    lua_pushboolean(
        L,
        1
    );

    return 1;
}


/* ============================================================
 * file:write(...)
 * ============================================================ */

static int SeleneFileWrite(
    lua_State *L
)
{
    SeleneVFSFile *handle =
        SeleneCheckFile(
            L,
            1
        );

    int top =
        lua_gettop(L);

    if (top <= 1)
    {
        lua_pushvalue(
            L,
            1
        );

        return 1;
    }

    for (
        int i = 2;
        i <= top;
        ++i
    )
    {
        size_t length = 0;

        const char *data =
            luaL_checklstring(
                L,
                i,
                &length
            );

        size_t total = 0;

        while (
            total < length
        )
        {
            PHYSFS_sint64 written =
                SeleneFileBackendWrite(
                    handle,
                    data + total,
                    length - total
                );

            if (written <= 0)
            {
                lua_pushnil(L);

                lua_pushfstring(
                    L,
                    "write failed: %s",
                    PHYSFS_getErrorByCode(
                        PHYSFS_getLastErrorCode()
                    )
                );

                return 2;
            }

            total +=
                (size_t)written;
        }
    }

    lua_pushvalue(
        L,
        1
    );

    return 1;
}


/* ============================================================
 * file:seek([whence [, offset]])
 * ============================================================ */

static int SeleneFileSeek(
    lua_State *L
)
{
    SeleneVFSFile *handle =
        SeleneCheckFile(
            L,
            1
        );

    const char *whence =
        luaL_optstring(
            L,
            2,
            "cur"
        );

    lua_Integer offset =
        luaL_optinteger(
            L,
            3,
            0
        );

    PHYSFS_sint64 base;

    if (
        strcmp(
            whence,
            "set"
        ) == 0
    )
    {
        base = 0;
    }
    else if (
        strcmp(
            whence,
            "cur"
        ) == 0
    )
    {
        base =
            SeleneFileBackendTell(
                handle
            );
    }
    else if (
        strcmp(
            whence,
            "end"
        ) == 0
    )
    {
        base =
            SeleneFileBackendLength(
                handle
            );
    }
    else
    {
        return luaL_error(
            L,
            "invalid seek mode '%s'",
            whence
        );
    }

    if (base < 0)
    {
        return luaL_error(
            L,
            "unable to determine seek base"
        );
    }

    lua_Integer destination =
        (lua_Integer)base +
        offset;

    if (destination < 0)
    {
        return luaL_error(
            L,
            "negative seek position"
        );
    }

    if (
        !SeleneFileBackendSeek(
            handle,
            (size_t)destination
        )
    )
    {
        lua_pushnil(L);

        lua_pushfstring(
            L,
            "seek failed: %s",
            PHYSFS_getErrorByCode(
                PHYSFS_getLastErrorCode()
            )
        );

        return 2;
    }

    lua_pushnumber(
        L,
        (lua_Number)destination
    );

    return 1;
}


/* ============================================================
 * file:tell()
 * ============================================================ */

static int SeleneFileTell(
    lua_State *L
)
{
    SeleneVFSFile *handle =
        SeleneCheckFile(
            L,
            1
        );

    PHYSFS_sint64 position =
        SeleneFileBackendTell(
            handle
        );

    if (position < 0)
    {
        return luaL_error(
            L,
            "tell failed: %s",
            PHYSFS_getErrorByCode(
                PHYSFS_getLastErrorCode()
            )
        );
    }

    lua_pushnumber(
        L,
        (lua_Number)position
    );

    return 1;
}


/* ============================================================
 * file:read(...)
 *
 * Supported:
 *
 *     "*a"
 *     "*all"
 *     "*l"
 *     "*line"
 *     "*L"
 *     number
 * ============================================================ */

static int SeleneFileRead(
    lua_State *L
)
{
    SeleneVFSFile *handle =
        SeleneCheckFile(
            L,
            1
        );

    int top =
        lua_gettop(L);

    if (top <= 1)
    {
        lua_pushliteral(L, "*l");
        top = 2;
    }

    int results = 0;

    for (
        int i = 2;
        i <= top;
        ++i
    )
    {
        if (lua_type(L, i) == LUA_TNUMBER)
        {
            lua_Integer requested =
                luaL_checkinteger(
                    L,
                    i
                );

            if (requested < 0)
            {
                return luaL_error(
                    L,
                    "invalid read size"
                );
            }

            if (
                (uint64_t)requested >
                (uint64_t)SIZE_MAX
            )
            {
                return luaL_error(
                    L,
                    "requested read size is too large"
                );
            }

            if (requested == 0)
            {
                lua_pushliteral(
                    L,
                    ""
                );

                ++results;
                continue;
            }

            size_t size =
                (size_t)requested;

            unsigned char *buffer =
                (unsigned char *)RL_MALLOC(
                    size
                );

            if (buffer == NULL)
            {
                return luaL_error(
                    L,
                    "out of memory while reading"
                );
            }

            PHYSFS_sint64 read =
                SeleneFileBackendRead(
                    handle,
                    buffer,
                    size
                );

            if (read < 0)
            {
                RL_FREE(buffer);

                return luaL_error(
                    L,
                    "read failed: %s",
                    PHYSFS_getErrorByCode(
                        PHYSFS_getLastErrorCode()
                    )
                );
            }

            if (read == 0)
            {
                RL_FREE(buffer);

                lua_pushnil(L);
                ++results;
                continue;
            }

            lua_pushlstring(
                L,
                (const char *)buffer,
                (size_t)read
            );

            RL_FREE(buffer);

            ++results;
            continue;
        }

        const char *format =
            luaL_checkstring(
                L,
                i
            );

        if (
            strcmp(format, "*a") == 0 ||
            strcmp(format, "*all") == 0
        )
        {
            PHYSFS_sint64 current =
                SeleneFileBackendTell(
                    handle
                );

            PHYSFS_sint64 length =
                SeleneFileBackendLength(
                    handle
                );

            if (
                current < 0 ||
                length < 0 ||
                current > length
            )
            {
                return luaL_error(
                    L,
                    "unable to determine file length"
                );
            }

            PHYSFS_sint64 remaining =
                length - current;

            if (remaining == 0)
            {
                lua_pushliteral(
                    L,
                    ""
                );

                ++results;
                continue;
            }

            if (
                (uint64_t)remaining >
                (uint64_t)SIZE_MAX
            )
            {
                return luaL_error(
                    L,
                    "file is too large to read into Lua"
                );
            }

            size_t size =
                (size_t)remaining;

            unsigned char *buffer =
                (unsigned char *)RL_MALLOC(
                    size
                );

            if (buffer == NULL)
            {
                return luaL_error(
                    L,
                    "out of memory while reading"
                );
            }

            if (
                !SeleneFileReadBytes(
                    handle,
                    buffer,
                    size
                )
            )
            {
                RL_FREE(buffer);

                return luaL_error(
                    L,
                    "read failed: %s",
                    PHYSFS_getErrorByCode(
                        PHYSFS_getLastErrorCode()
                    )
                );
            }

            lua_pushlstring(
                L,
                (const char *)buffer,
                size
            );

            RL_FREE(buffer);

            ++results;
            continue;
        }

        if (
            strcmp(format, "*l") == 0 ||
            strcmp(format, "*line") == 0 ||
            strcmp(format, "*L") == 0
        )
        {
            size_t length = 0;

            char *line =
                SeleneFileReadLine(
                    handle,
                    &length,
                    strcmp(format, "*L") == 0
                );

            if (line == NULL)
            {
                lua_pushnil(L);
            }
            else
            {
                lua_pushlstring(
                    L,
                    line,
                    length
                );

                RL_FREE(line);
            }

            ++results;
            continue;
        }

        return luaL_error(
            L,
            "unsupported io.read format '%s'",
            format
        );
    }

    return results;
}


/* ============================================================
 * file:lines()
 * ============================================================ */

static int SeleneFileLinesIterator(
    lua_State *L
)
{
    SeleneVFSFile *handle =
        (SeleneVFSFile *)luaL_checkudata(
            L,
            lua_upvalueindex(1),
            SELENE_VFS_FILE_METATABLE
        );

    if (
        handle == NULL ||
        !handle->open
    )
    {
        return luaL_error(
            L,
            "attempt to iterate a closed Selene VFS file"
        );
    }

    size_t length = 0;

    char *line =
        SeleneFileReadLine(
            handle,
            &length,
            0
        );

    if (line == NULL)
    {
        return 0;
    }

    lua_pushlstring(
        L,
        line,
        length
    );

    RL_FREE(line);

    return 1;
}


static int SeleneFileLines(
    lua_State *L
)
{
    SeleneCheckFile(
        L,
        1
    );

    lua_pushvalue(
        L,
        1
    );

    lua_pushcclosure(
        L,
        SeleneFileLinesIterator,
        1
    );

    return 1;
}


/* ============================================================
 * file:isEOF()
 * ============================================================ */

static int SeleneFileIsEOF(
    lua_State *L
)
{
    SeleneVFSFile *handle =
        SeleneCheckFile(
            L,
            1
        );

    lua_pushboolean(
        L,
        SeleneFileBackendEOF(
            handle
        )
    );

    return 1;
}


/* ============================================================
 * file:__tostring()
 * ============================================================ */

static int SeleneFileToString(
    lua_State *L
)
{
    SeleneVFSFile *handle =
        (SeleneVFSFile *)luaL_checkudata(
            L,
            1,
            SELENE_VFS_FILE_METATABLE
        );

    if (
        handle == NULL ||
        !handle->open
    )
    {
        lua_pushliteral(
            L,
            "file (closed)"
        );
    }
    else
    {
        lua_pushliteral(
            L,
            "file (Selene VFS)"
        );
    }

    return 1;
}


/* ============================================================
 * Create VFS file metatable
 * ============================================================ */

static void SeleneCreateFileMetatable(
    lua_State *L
)
{
    if (
        luaL_newmetatable(
            L,
            SELENE_VFS_FILE_METATABLE
        )
    )
    {
        lua_pushcfunction(
            L,
            SeleneFileGC
        );

        lua_setfield(
            L,
            -2,
            "__gc"
        );

        lua_pushcfunction(
            L,
            SeleneFileToString
        );

        lua_setfield(
            L,
            -2,
            "__tostring"
        );

        lua_newtable(L);

        lua_pushcfunction(
            L,
            SeleneFileClose
        );

        lua_setfield(
            L,
            -2,
            "close"
        );

        lua_pushcfunction(
            L,
            SeleneFileFlush
        );

        lua_setfield(
            L,
            -2,
            "flush"
        );

        lua_pushcfunction(
            L,
            SeleneFileWrite
        );

        lua_setfield(
            L,
            -2,
            "write"
        );

        lua_pushcfunction(
            L,
            SeleneFileRead
        );

        lua_setfield(
            L,
            -2,
            "read"
        );

        lua_pushcfunction(
            L,
            SeleneFileSeek
        );

        lua_setfield(
            L,
            -2,
            "seek"
        );

        lua_pushcfunction(
            L,
            SeleneFileTell
        );

        lua_setfield(
            L,
            -2,
            "tell"
        );

        lua_pushcfunction(
            L,
            SeleneFileLines
        );

        lua_setfield(
            L,
            -2,
            "lines"
        );

        lua_pushcfunction(
            L,
            SeleneFileIsEOF
        );

        lua_setfield(
            L,
            -2,
            "isEOF"
        );

        lua_setfield(
            L,
            -2,
            "__index"
        );
    }

    lua_pop(
        L,
        1
    );
}


/* ============================================================
 * io.open()
 * ============================================================ */

static int SeleneIOOpen(
    lua_State *L
)
{
    const char *filename =
        luaL_checkstring(
            L,
            1
        );

    const char *mode =
        luaL_optstring(
            L,
            2,
            "r"
        );

    int readMode =
        mode[0] == 'r';

    char vfsPath[1024];
    char safAlias[64];
    char *safPath = NULL;

    /*
     * Use the context flag only.  The API bootstrap frame stays on
     * the Lua stack while main.lua runs, so walking the stack would
     * leak internal access into game code.
     */
    int allow_api =
        SeleneIsInternalContext(L);

    int backend =
        SeleneResolveIOPath(
            filename,
            !readMode,
            allow_api,
            vfsPath,
            sizeof(vfsPath),
            safAlias,
            sizeof(safAlias),
            &safPath
        );

    if (backend < 0)
    {
        free(safPath);

        lua_pushnil(L);

        lua_pushfstring(
            L,
            "[Access Denied] '%s' belongs to the API folder",
            filename
        );

        return 2;
    }

    if (backend == 0)
    {
        free(safPath);

        lua_pushnil(L);

        lua_pushfstring(
            L,
            "cannot open '%s': not found in the game root, "
            "internal, external, user, assets or SAF",
            filename
        );

        return 2;
    }

    SeleneVFSFile *handle =
        (SeleneVFSFile *)lua_newuserdata(
            L,
            sizeof(SeleneVFSFile)
        );

    memset(handle, 0, sizeof(*handle));

    if (backend == 2)
    {
        int writable =
            mode[0] != 'r' || strchr(mode, '+') != NULL;

        int needExisting =
            mode[0] == 'r' || mode[0] == 'a';

        int dataSize = 0;
        unsigned char *data = NULL;

        if (needExisting)
            data = SeleneVFSSafLoadFileData(safAlias, safPath, &dataSize);

        if (mode[0] == 'r' && data == NULL)
        {
            /*
             * The game lives in SAF, but assets/internal may still
             * contain read-only resources.  Fall back to the normal
             * VFS search for reads.
             */
            char resolved[1024];

            if (SeleneVFSResolvePath(filename, resolved, sizeof(resolved)))
            {
                SeleneVFSStream *file = SeleneVFSOpenFile(resolved, "r");
                if (file != NULL)
                {
                    handle->backend = SELENE_VFS_BACKEND_PHYSFS;
                    handle->file = file;
                    handle->open = 1;
                    free(safPath);

                    luaL_getmetatable(L, SELENE_VFS_FILE_METATABLE);
                    lua_setmetatable(L, -2);
                    return 1;
                }
            }

            free(safPath);

            lua_pushnil(L);
            lua_pushfstring(
                L,
                "cannot open '%s': not found in SAF '%s' or VFS",
                filename,
                safAlias
            );
            return 2;
        }

        handle->backend = SELENE_VFS_BACKEND_SAF;
        handle->saf_path = safPath;
        snprintf(handle->saf_alias, sizeof(handle->saf_alias), "%s", safAlias);

        if (mode[0] == 'w')
        {
            free(data);
            data = NULL;
            dataSize = 0;
        }

        handle->buffer = data;
        handle->size = data != NULL ? (size_t)dataSize : 0;
        handle->capacity = data != NULL ? (size_t)dataSize + 1 : 0;
        handle->position = mode[0] == 'a' ? handle->size : 0;
        handle->writable = writable;
        handle->dirty = 0;
        handle->open = 1;

        luaL_getmetatable(L, SELENE_VFS_FILE_METATABLE);
        lua_setmetatable(L, -2);
        return 1;
    }

    SeleneVFSStream *file =
        SeleneVFSOpenFile(
            vfsPath,
            mode
        );

    if (file == NULL)
    {
        const char *error =
            PHYSFS_getErrorByCode(
                PHYSFS_getLastErrorCode()
            );

        lua_pushnil(L);

        lua_pushfstring(
            L,
            "cannot open '%s': %s",
            filename,
            error != NULL
                ? error
                : "VFS open failed"
        );

        return 2;
    }

    handle->backend = SELENE_VFS_BACKEND_PHYSFS;
    handle->file = file;
    handle->open = 1;

    luaL_getmetatable(
        L,
        SELENE_VFS_FILE_METATABLE
    );

    lua_setmetatable(
        L,
        -2
    );

    return 1;
}


/* ============================================================
 * io.lines(filename)
 * ============================================================ */

static int SeleneIOLines(
    lua_State *L
)
{
    if (lua_gettop(L) == 0)
    {
        lua_pushlightuserdata(L, &selene_io_input_key);
        lua_rawget(L, LUA_REGISTRYINDEX);
        if (!lua_isuserdata(L, -1))
            return luaL_error(L, "no default input file; call io.input(filename) first");
        SeleneCheckFile(L, -1);
        lua_pushvalue(L, -1);
        lua_pushcclosure(L, SeleneFileLinesIterator, 1);
        lua_remove(L, -2);
        return 1;
    }

    const char *filename =
        luaL_checkstring(
            L,
            1
        );

    char vfsPath[1024];
    char safAlias[64];
    char *safPath = NULL;

    /*
     * Use the context flag only.  The API bootstrap frame stays on
     * the Lua stack while main.lua runs, so walking the stack would
     * leak internal access into game code.
     */
    int allow_api =
        SeleneIsInternalContext(L);

    int backend =
        SeleneResolveIOPath(
            filename,
            0,
            allow_api,
            vfsPath,
            sizeof(vfsPath),
            safAlias,
            sizeof(safAlias),
            &safPath
        );

    if (backend < 0)
    {
        free(safPath);

        return luaL_error(
            L,
            "[Access Denied] '%s' belongs to the API folder",
            filename
        );
    }

    if (backend == 0)
    {
        free(safPath);

        return luaL_error(
            L,
            "cannot open '%s' for io.lines()",
            filename
        );
    }

    SeleneVFSFile *handle =
        (SeleneVFSFile *)lua_newuserdata(
            L,
            sizeof(SeleneVFSFile)
        );

    memset(handle, 0, sizeof(*handle));

    if (backend == 2)
    {
        int dataSize = 0;
        unsigned char *data =
            SeleneVFSSafLoadFileData(safAlias, safPath, &dataSize);

        if (data == NULL)
        {
            char resolved[1024];
            SeleneVFSStream *fallback = NULL;

            if (SeleneVFSResolvePath(filename, resolved, sizeof(resolved)))
                fallback = SeleneVFSOpenFile(resolved, "r");

            if (fallback != NULL)
            {
                free(safPath);
                handle->backend = SELENE_VFS_BACKEND_PHYSFS;
                handle->file = fallback;
                handle->open = 1;
            }
            else
            {
                free(safPath);
                return luaL_error(
                    L,
                    "cannot open '%s' for io.lines()",
                    filename
                );
            }
        }
        else
        {
            handle->backend = SELENE_VFS_BACKEND_SAF;
            handle->saf_path = safPath;
            snprintf(handle->saf_alias, sizeof(handle->saf_alias), "%s", safAlias);
            handle->buffer = data;
            handle->size = (size_t)dataSize;
            handle->capacity = (size_t)dataSize + 1;
            handle->position = 0;
            handle->writable = 0;
            handle->open = 1;
        }
    }
    else
    {
        SeleneVFSStream *file =
            SeleneVFSOpenFile(
                vfsPath,
                "r"
            );

        if (file == NULL)
        {
            return luaL_error(
                L,
                "cannot open '%s' for io.lines(): %s",
                filename,
                PHYSFS_getErrorByCode(
                    PHYSFS_getLastErrorCode()
                )
            );
        }

        handle->backend = SELENE_VFS_BACKEND_PHYSFS;
        handle->file = file;
        handle->open = 1;
    }

    luaL_getmetatable(
        L,
        SELENE_VFS_FILE_METATABLE
    );

    lua_setmetatable(
        L,
        -2
    );

    lua_pushvalue(
        L,
        -1
    );

    lua_pushcclosure(
        L,
        SeleneFileLinesIterator,
        1
    );

    /*
     * Remove filename and the userdata, leaving only the
     * iterator closure. The closure keeps the userdata alive.
     */
    lua_remove(
        L,
        1
    );

    lua_remove(
        L,
        1
    );

    return 1;
}


/* ============================================================
 * os.remove()
 *
 * Preserve the standard Lua API while routing filesystem deletes
 * through the Selene VFS.
 * ============================================================ */

static int SeleneOSRemove(
    lua_State *L
)
{
    const char *filename =
        luaL_checkstring(
            L,
            1
        );

    /*
     * Use the context flag only.  The API bootstrap frame stays on
     * the Lua stack while main.lua runs, so walking the stack would
     * leak internal access into game code.
     */
    int allow_api =
        SeleneIsInternalContext(L);

    if (!allow_api && SelenePathIsProtectedApi(filename))
    {
        lua_pushnil(L);

        lua_pushfstring(
            L,
            "cannot remove '%s': access to the API folder is denied",
            filename
        );

        return 2;
    }

    if (
        SeleneVFSDeleteFile(
            filename
        )
    )
    {
        lua_pushboolean(
            L,
            1
        );

        return 1;
    }

    const char *error =
        PHYSFS_getErrorByCode(
            PHYSFS_getLastErrorCode()
        );

    lua_pushnil(L);

    lua_pushfstring(
        L,
        "cannot remove '%s': %s",
        filename,
        error != NULL
            ? error
            : "VFS remove failed"
    );

    return 2;
}


/* ============================================================
 * os.rename()
 *
 * SeleneVFSRenameFile() handles both same-storage renames and
 * cross-storage moves.  The latter are implemented internally as
 * copy + verification + delete because PhysicsFS 3.2.0 does not
 * expose a generic PHYSFS_rename() API.
 * ============================================================ */

static int SeleneOSRename(
    lua_State *L
)
{
    const char *source =
        luaL_checkstring(
            L,
            1
        );

    const char *destination =
        luaL_checkstring(
            L,
            2
        );

    /*
     * Use the context flag only.  The API bootstrap frame stays on
     * the Lua stack while main.lua runs, so walking the stack would
     * leak internal access into game code.
     */
    int allow_api =
        SeleneIsInternalContext(L);

    if (!allow_api &&
        (SelenePathIsProtectedApi(source) ||
         SelenePathIsProtectedApi(destination)))
    {
        lua_pushnil(L);

        lua_pushliteral(
            L,
            "cannot rename: access to the API folder is denied"
        );

        return 2;
    }

    if (
        SeleneVFSRenameFile(
            source,
            destination
        )
    )
    {
        lua_pushboolean(
            L,
            1
        );

        return 1;
    }

    const char *error =
        PHYSFS_getErrorByCode(
            PHYSFS_getLastErrorCode()
        );

    lua_pushnil(L);

    lua_pushfstring(
        L,
        "cannot rename '%s' to '%s': %s",
        source,
        destination,
        error != NULL
            ? error
            : "VFS rename failed"
    );

    return 2;
}


/* ============================================================
 * Lua standard IO stream selection and convenience functions
 * ============================================================ */

static SeleneVFSFile *SeleneTestFile(lua_State *L, int index)
{
    if (!lua_isuserdata(L, index) || !lua_getmetatable(L, index))
        return NULL;
    luaL_getmetatable(L, SELENE_VFS_FILE_METATABLE);
    int matches = lua_rawequal(L, -1, -2);
    lua_pop(L, 2);
    return matches ? (SeleneVFSFile *)lua_touserdata(L, index) : NULL;
}

static SeleneVFSFile *SeleneGetDefaultIOFile(lua_State *L, void *key)
{
    lua_pushlightuserdata(L, key);
    lua_rawget(L, LUA_REGISTRYINDEX);
    SeleneVFSFile *file = SeleneTestFile(L, -1);
    if (file == NULL || !file->open)
    {
        lua_pop(L, 1);
        return NULL;
    }
    return file; /* The selected userdata remains on the Lua stack. */
}

static int SeleneIOSelect(lua_State *L, void *key, const char *mode)
{
    if (lua_gettop(L) == 0)
    {
        lua_pushlightuserdata(L, key);
        lua_rawget(L, LUA_REGISTRYINDEX);
        SeleneVFSFile *current = SeleneTestFile(L, -1);
        if (current == NULL || !current->open)
            return luaL_error(L, "no default IO file selected; call io.input(filename) or io.output(filename) first");
        return 1;
    }

    if (lua_type(L, 1) == LUA_TSTRING)
    {
        lua_pushcfunction(L, SeleneIOOpen);
        lua_pushvalue(L, 1);
        lua_pushstring(L, mode);
        lua_call(L, 2, LUA_MULTRET);
        if (lua_isnil(L, -2))
        {
            lua_remove(L, 1);
            return 2;
        }
        lua_replace(L, 1);
        lua_settop(L, 1);
    }

    SeleneVFSFile *file = SeleneTestFile(L, 1);
    if (file == NULL)
        return luaL_argerror(L, 1, "expected a Selene VFS file or filename");
    if (!file->open)
        return luaL_error(L, "attempt to select a closed Selene VFS file");

    lua_pushlightuserdata(L, key);
    lua_pushvalue(L, 1);
    lua_rawset(L, LUA_REGISTRYINDEX);
    lua_pushvalue(L, 1);
    return 1;
}

static int SeleneIOInput(lua_State *L)
{
    return SeleneIOSelect(L, &selene_io_input_key, "r");
}

static int SeleneIOOutput(lua_State *L)
{
    return SeleneIOSelect(L, &selene_io_output_key, "w");
}

static int SeleneIORead(lua_State *L)
{
    int nargs = lua_gettop(L);
    if (SeleneGetDefaultIOFile(L, &selene_io_input_key) == NULL)
        return luaL_error(L, "no default input file; call io.input(filename) first");

    lua_pushcfunction(L, SeleneFileRead);
    lua_pushlightuserdata(L, &selene_io_input_key);
    lua_rawget(L, LUA_REGISTRYINDEX);
    for (int i = 1; i <= nargs; ++i) lua_pushvalue(L, i);
    for (int i = 0; i < nargs + 1; ++i) lua_remove(L, 1);
    lua_call(L, nargs + 1, LUA_MULTRET);
    return lua_gettop(L);
}

static int SeleneIOWrite(lua_State *L)
{
    int nargs = lua_gettop(L);
    if (SeleneGetDefaultIOFile(L, &selene_io_output_key) == NULL)
        return luaL_error(L, "no default output file; call io.output(filename) first");

    lua_pushcfunction(L, SeleneFileWrite);
    lua_pushlightuserdata(L, &selene_io_output_key);
    lua_rawget(L, LUA_REGISTRYINDEX);
    for (int i = 1; i <= nargs; ++i) lua_pushvalue(L, i);
    for (int i = 0; i < nargs + 1; ++i) lua_remove(L, 1);
    lua_call(L, nargs + 1, 1);
    return 1;
}

static int SeleneIOFlush(lua_State *L)
{
    lua_pushlightuserdata(L, &selene_io_output_key);
    lua_rawget(L, LUA_REGISTRYINDEX);
    SeleneVFSFile *file = SeleneTestFile(L, -1);
    if (file == NULL || !file->open)
        return luaL_error(L, "no default output file; call io.output(filename) first");
    lua_pushcfunction(L, SeleneFileFlush);
    lua_insert(L, -2);
    lua_call(L, 1, LUA_MULTRET);
    return lua_gettop(L);
}

static int SeleneIOClose(lua_State *L)
{
    int explicit_file = lua_gettop(L) > 0;
    if (explicit_file)
        lua_pushvalue(L, 1);
    else
        lua_pushlightuserdata(L, &selene_io_output_key), lua_rawget(L, LUA_REGISTRYINDEX);

    SeleneVFSFile *file = SeleneTestFile(L, -1);
    if (file == NULL)
        return luaL_error(L, "io.close expects a Selene VFS file");
    int was_open = file->open;

    lua_pushcfunction(L, SeleneFileClose);
    lua_insert(L, -2);
    lua_call(L, 1, LUA_MULTRET);

    if (was_open)
    {
        int is_default_output = !explicit_file;
        if (explicit_file)
        {
            lua_pushlightuserdata(L, &selene_io_output_key);
            lua_rawget(L, LUA_REGISTRYINDEX);
            is_default_output = lua_rawequal(L, -1, 1);
            lua_pop(L, 1);
        }
        if (is_default_output)
        {
            lua_pushlightuserdata(L, &selene_io_output_key);
            lua_pushnil(L);
            lua_rawset(L, LUA_REGISTRYINDEX);
        }

        if (explicit_file)
        {
            lua_pushlightuserdata(L, &selene_io_input_key);
            lua_rawget(L, LUA_REGISTRYINDEX);
            int is_default_input = lua_rawequal(L, -1, 1);
            lua_pop(L, 1);
            if (is_default_input)
            {
                lua_pushlightuserdata(L, &selene_io_input_key);
                lua_pushnil(L);
                lua_rawset(L, LUA_REGISTRYINDEX);
            }
        }
    }

    if (explicit_file) lua_remove(L, 1);
    return lua_gettop(L);
}

static int SeleneIOType(lua_State *L)
{
    SeleneVFSFile *file = SeleneTestFile(L, 1);
    if (file == NULL)
        lua_pushnil(L);
    else
        lua_pushstring(L, file->open ? "file" : "closed file");
    return 1;
}

/* ============================================================
 * Install Lua IO VFS bridge
 * ============================================================ */

static int SeleneInstallLuaIO(
    lua_State *L
)
{
    if (L == NULL)
    {
        return 0;
    }

    SeleneCreateFileMetatable(
        L
    );

    lua_getglobal(
        L,
        "io"
    );

    if (!lua_istable(L, -1))
    {
        lua_pop(
            L,
            1
        );

        return 0;
    }

    lua_pushcfunction(
        L,
        SeleneIOOpen
    );

    lua_setfield(
        L,
        -2,
        "open"
    );

    lua_pushcfunction(L, SeleneIOLines);
    lua_setfield(L, -2, "lines");

    lua_pushcfunction(L, SeleneIOInput);
    lua_setfield(L, -2, "input");

    lua_pushcfunction(L, SeleneIOOutput);
    lua_setfield(L, -2, "output");

    lua_pushcfunction(L, SeleneIORead);
    lua_setfield(L, -2, "read");

    lua_pushcfunction(L, SeleneIOWrite);
    lua_setfield(L, -2, "write");

    lua_pushcfunction(L, SeleneIOFlush);
    lua_setfield(L, -2, "flush");

    lua_pushcfunction(L, SeleneIOClose);
    lua_setfield(L, -2, "close");

    lua_pushcfunction(L, SeleneIOType);
    lua_setfield(L, -2, "type");

    /*
     * Do not leave Lua's native FILE* streams or host-process file
     * helpers reachable: they bypass the Selene VFS entirely.
     * Applications select VFS-backed streams with io.input/output.
     */
    lua_pushnil(L);
    lua_setfield(L, -2, "stdin");
    lua_pushnil(L);
    lua_setfield(L, -2, "stdout");
    lua_pushnil(L);
    lua_setfield(L, -2, "stderr");
    lua_pushnil(L);
    lua_setfield(L, -2, "tmpfile");
    lua_pushnil(L);
    lua_setfield(L, -2, "popen");

    lua_pop(
        L,
        1
    );

    return 1;
}


/* ============================================================
 * Install Selene Overrides
 * ============================================================ */

static int InstallSeleneLuaRuntime(lua_State *L)
{
    if (L == NULL) return 0;

    lua_pushlightuserdata(
        L,
        &selene_original_require_key
    );

    lua_getglobal(
        L,
        "require"
    );

    if (!lua_isfunction(L, -1))
    {
        lua_pop(
            L,
            1
        );

        return 0;
    }

    lua_rawset(
        L,
        LUA_REGISTRYINDEX
    );

    SeleneSetInternalContext(
        L,
        0
    );

    SeleneSetRootLoading(
        L,
        0
    );

    lua_pushcfunction(
        L,
        SeleneRequire
    );

    lua_setglobal(
        L,
        "require"
    );

    lua_pushcfunction(
        L,
        SeleneDofile
    );

    lua_setglobal(
        L,
        "dofile"
    );

    lua_pushcfunction(
        L,
        SeleneLoadfile
    );

    lua_setglobal(
        L,
        "loadfile"
    );

    /*
     * Redirect Lua's normal file-object API to the Selene VFS.
     */
    if (
        !SeleneInstallLuaIO(L)
    )
    {
        return 0;
    }

    /*
     * Redirect filesystem operations from os.* as well.
     */
    lua_getglobal(
        L,
        "os"
    );

    if (!lua_istable(L, -1))
    {
        lua_pop(L, 1);
        return 0;
    }

    lua_pushcfunction(
        L,
        SeleneOSRemove
    );

    lua_setfield(
        L,
        -2,
        "remove"
    );

    lua_pushcfunction(
        L,
        SeleneOSRename
    );

    lua_setfield(
        L,
        -2,
        "rename"
    );

    lua_pop(
        L,
        1
    );

    return 1;
}


/* ============================================================
 * Raylib filesystem bridge
 *
 * Raylib integration belongs to the application/runtime layer,
 * not to the platform-neutral Core VFS implementation.
 * ============================================================ */

static unsigned char *SeleneRaylibLoadFileData(const char *path, int *bytes_read)
{
    return SeleneVFSLoadFileData(path, bytes_read);
}

static bool SeleneRaylibSaveFileData(const char *path, const void *data, int data_size)
{
    return SeleneVFSSaveFileData(path, data, data_size) != 0;
}

static char *SeleneRaylibLoadFileText(const char *path)
{
    return SeleneVFSLoadFileText(path);
}

static bool SeleneRaylibSaveFileText(const char *path, const char *text)
{
    return SeleneVFSSaveFileText(path, text) != 0;
}

static void SeleneRegisterRaylibFilesystem(void)
{
    SetLoadFileDataCallback(SeleneRaylibLoadFileData);
    SetSaveFileDataCallback(SeleneRaylibSaveFileData);
    SetLoadFileTextCallback(SeleneRaylibLoadFileText);
    SetSaveFileTextCallback(SeleneRaylibSaveFileText);
}

/* ============================================================
 * Start Selene
 * ============================================================ */

/* Called by the Lua frame poller; Core then drains platform events on this
 * same thread, which is the only thread allowed to access the Lua state. */
#if defined(__linux__) && !defined(__ANDROID__)
static int SeleneLuaSetDesktopGamePath(lua_State *L)
{
    const char *path = luaL_checkstring(L, 1);
    lua_pushboolean(L, SelenePlatformVFSSetDesktopGamePath(path));
    return 1;
}
#endif

static int SeleneLuaCorePump(lua_State *L)
{
    (void)L;
    SeleneCorePump();
    return 0;
}

static int StartSelene(lua_State *L)
{
    if (!SeleneCoreAttachRuntime(L))
    {
        SeleneLogError("Unable to attach the platform adapter to Selene Core.");
        return 0;
    }

    lua_pushcfunction(L, SeleneLuaCorePump);
    lua_setglobal(L, "__selene_core_pump");
#if defined(__linux__) && !defined(__ANDROID__)
    lua_pushcfunction(L, SeleneLuaSetDesktopGamePath);
    lua_setglobal(L, "__selene_set_desktop_game_path");
#endif

    lua_getglobal(L, "require");

    if (!lua_isfunction(L, -1))
    {
        lua_pushliteral(L, "global require() is unavailable");
        return 0;
    }

    lua_pushliteral(L, "selene");
    int status = lua_pcall(L, 1, 0, 0);

    if (status != LUA_OK)
    {
        return 0;
    }

    return 1;
}


/* ============================================================
 * Lua Error Screen
 *
 * The error UI lives in deps/api/selene/error_screen.lua and is
 * rendered with the normal raylib bindings.  C only locates the
 * embedded module and calls its show(phase, message) entry point.
 * ============================================================ */

static int SeleneErrorComesFromApi(const char *message)
{
    if (message == NULL) return 0;

    return strstr(message, "selene/") != NULL ||
           strstr(message, "selene\\") != NULL ||
           strstr(message, "deps/api/") != NULL ||
           strstr(message, "selene.") != NULL ||
           strstr(message, "@raylib") != NULL ||
           strstr(message, "raylib.lua") != NULL ||
           strstr(message, "@raymath") != NULL ||
           strstr(message, "raymath.lua") != NULL ||
           strstr(message, "@rlgl") != NULL ||
           strstr(message, "rlgl.lua") != NULL ||
           strstr(message, "@rcamera") != NULL ||
           strstr(message, "rcamera.lua") != NULL ||
           strstr(message, "@box2d") != NULL ||
           strstr(message, "box2d.lua") != NULL ||
           strstr(message, "@box3d") != NULL ||
           strstr(message, "box3d.lua") != NULL ||
           strstr(message, "ffi_types.lua") != NULL ||
           strstr(message, "Selene API") != NULL ||
           strstr(message, "Selene VFS") != NULL;
}

static const char *SeleneClassifyLuaErrorPhase(const char *message)
{
    return SeleneErrorComesFromApi(message)
        ? "Erro na API Selene"
        : "Erro no jogo";
}

static int SeleneShowLuaErrorScreen(
    lua_State *L,
    const char *phase,
    const char *message
)
{
    if (phase == NULL) phase = "Unknown phase";
    if (message == NULL) message = "Unknown error.";

    SeleneLogError(phase);
    SeleneLogError(message);

    if (L == NULL)
    {
        return 0;
    }

    const SeleneEmbeddedModule *module =
        FindEmbeddedSeleneModule("selene.error_screen");

    if (module == NULL || module->source == NULL || module->size == 0)
    {
        SeleneLogError("Embedded selene.error_screen module is unavailable.");
        return 0;
    }

    int old_internal = SeleneIsInternalContext(L);
    int old_root = SeleneIsRootLoading(L);

    SeleneSetInternalContext(L, 1);
    SeleneSetRootLoading(L, 0);

    lua_settop(L, 0);

    int shown = 0;

    if (luaL_loadbufferx(
            L,
            module->source,
            module->size,
            module->name != NULL ? module->name : "selene.error_screen",
            NULL) != LUA_OK)
    {
        SeleneLogError("Unable to load selene.error_screen.");
    }
    else if (lua_pcall(L, 0, 1, 0) != LUA_OK || !lua_istable(L, -1))
    {
        const char *error = lua_tostring(L, -1);
        SeleneLogError("selene.error_screen failed to initialize.");
        if (error != NULL) SeleneLogError(error);
    }
    else
    {
        lua_getfield(L, -1, "show");

        if (!lua_isfunction(L, -1))
        {
            SeleneLogError("selene.error_screen has no show() function.");
        }
        else
        {
            lua_pushstring(L, phase);
            lua_pushstring(L, message);

            if (lua_pcall(L, 2, 0, 0) != LUA_OK)
            {
                const char *error = lua_tostring(L, -1);
                SeleneLogError("selene.error_screen.show() failed.");
                if (error != NULL) SeleneLogError(error);
            }
            else
            {
                shown = 1;
            }
        }
    }

    lua_settop(L, 0);

    SeleneSetInternalContext(L, old_internal);
    SeleneSetRootLoading(L, old_root);

    return shown;
}


/* ============================================================
 * Main Entry Point Diagnóstico
 * ============================================================ */

#if defined(__linux__) && !defined(__ANDROID__)
static void SeleneLinuxConfigureLaunchArgument(int argc, char **argv)
{
    if (argc < 2 || argv == NULL) return;

    for (int i = 1; i < argc; ++i)
    {
        const char *argument = argv[i];
        if (argument == NULL || argument[0] == '\0') continue;

        if (strncmp(argument, "--game=", 7) == 0)
            argument += 7;
        else if (argument[0] == '-')
        {
            if (strcmp(argument, "--game") == 0 && i + 1 < argc)
                argument = argv[++i];
            else
                continue;
        }

        char resolved[PATH_MAX];
        struct stat info;
        if (realpath(argument, resolved) == NULL || stat(resolved, &info) != 0)
            continue;

        char *root = resolved;
        if (S_ISREG(info.st_mode))
        {
            /* A file argument is supported when it is the game's main.lua. */
            if (strcmp(strrchr(resolved, '/') ? strrchr(resolved, '/') + 1 : resolved,
                       "main.lua") != 0)
                continue;

            char *slash = strrchr(resolved, '/');
            if (slash == NULL) continue;
            *slash = '\0';
            root = resolved;
        }
        else if (!S_ISDIR(info.st_mode))
        {
            continue;
        }

        char main_file[PATH_MAX];
        if (snprintf(main_file, sizeof(main_file), "%s/main.lua", root) >= (int)sizeof(main_file) ||
            stat(main_file, &info) != 0 || !S_ISREG(info.st_mode))
        {
            fprintf(stderr, "[Selene] Ignoring game path without main.lua: %s\n", argument);
            continue;
        }

        if (setenv("SELENE_GAME_ROOT", root, 1) != 0)
            fprintf(stderr, "[Selene] Unable to configure game path: %s\n", root);
        else
            fprintf(stderr, "[Selene] Opening game: %s\n", root);
        return;
    }
}
#endif

int main(int argc, char *argv[])
{
#if defined(__linux__) && !defined(__ANDROID__)
    SeleneLinuxConfigureLaunchArgument(argc, argv);
#else
    (void)argc;
    (void)argv;
#endif

    lua_State *L = NULL;
    char error_buffer[SELENE_ERROR_BUFFER];
    error_buffer[0] = '\0';

    /* Passo 1 */
    CHECKPOINT("Passo 1: Instalando Signal Handlers");
    SeleneInstallSignalHandlers();

    if (setjmp(g_crash_jump) != 0)
    {
        /*
         * A native crash leaves the Lua state in an unknown state, so
         * only log here.  The Lua error screen is used for Lua errors.
         */
        SeleneLogError("CRASH NATIVO (C/C++)");
        SeleneLogError(g_crash_error_buffer);
        if (L != NULL)
        {
            SeleneCoreDetachRuntime();
            lua_close(L);
        }
        SeleneCoreShutdown();
        return 1;
    }

    /* Passo 2 */
    CHECKPOINT("Passo 2: Executando SeleneCoreInitialize()");
    if (!SeleneCoreInitialize())
    {
        SeleneLogError("VFS initialization failed.");
        return 1;
    }

    /* Passo 3 */
    CHECKPOINT("Passo 3: Registrando callbacks de filesystem da Raylib");
    SeleneRegisterRaylibFilesystem();

    /* Lua runtime: one state per application execution. */

    int exit_code = 0;

    for (;;)
    {
        /* Passo 4 */
        CHECKPOINT("Passo 4: Executando luaL_newstate()");
        L = luaL_newstate();
        if (L == NULL)
        {
            SeleneLogError("Lua initialization: luaL_newstate() failed.");
            exit_code = 1;
            break;
        }

        /* Passo 5 */
#ifndef _WIN32
        CHECKPOINT("Passo 5: Executando dlopen(NULL)");
        (void)dlopen(NULL, RTLD_NOW | RTLD_GLOBAL);
#else
        CHECKPOINT("Passo 5: Preparando símbolos nativos do Windows");
#endif

        /* Passo 6 */
        CHECKPOINT("Passo 6: Executando luaL_openlibs()");
        luaL_openlibs(L);

        /* Passo 7 */
        CHECKPOINT("Passo 7: Executando jit.off()");
        luaL_dostring(L, "if jit then jit.off() end");

        /* Passo 8 */
        CHECKPOINT("Passo 8: Executando ProtectedRegisterCoreModules()");
        lua_pushcfunction(L, ProtectedRegisterCoreModules);
        if (lua_pcall(L, 0, 0, 0) != LUA_OK)
        {
            CaptureLuaError(L, error_buffer, sizeof(error_buffer));
            SeleneLogError("Registering Raylib Lua modules failed.");
            SeleneLogError(error_buffer);
            SeleneCoreDetachRuntime();
            lua_close(L);
            L = NULL;
            exit_code = 1;
            break;
        }

        /* Passo 9 */
        CHECKPOINT("Passo 9: Executando SeleneRegisterLuaVFS()");
        SeleneRegisterLuaVFS(L);

        /* Passo 10 */
        CHECKPOINT("Passo 10: Executando InstallSeleneLuaRuntime()");
        if (!InstallSeleneLuaRuntime(L))
        {
            SeleneLogError("Installing Selene Lua runtime: unable to install custom require()/dofile() handlers.");
            SeleneCoreDetachRuntime();
            lua_close(L);
            L = NULL;
            exit_code = 1;
            break;
        }

        lua_settop(L, 0);

        /* Passo 11 */
        CHECKPOINT("Passo 11: Executando StartSelene()");

        int failed = 0;

        if (!StartSelene(L))
        {
            CaptureLuaError(L, error_buffer, sizeof(error_buffer));
            if (error_buffer[0] == '\0')
            {
                snprintf(error_buffer, sizeof(error_buffer), "Selene application failed without a Lua error object.");
            }

            SeleneShowLuaErrorScreen(
                L,
                SeleneClassifyLuaErrorPhase(error_buffer),
                error_buffer
            );
            failed = 1;
        }

        exit_code = failed ? 1 : 0;
        SeleneCoreDetachRuntime();
            lua_close(L);
        L = NULL;
        break;
    }

    /* Passo 13 */
    CHECKPOINT("Passo 13: Encerrando execução");
    SeleneCoreShutdown();

    return exit_code;
}


