#include "core.h"
#include "core_internal.h"
#include "lauxlib.h"
#include <string.h>
#include "platform/platform.h"

static int s_core_initialized = 0;
static int s_runtime_attached = 0;
static struct lua_State *s_runtime = NULL;
static int s_core_pumping = 0;

int SeleneCoreInitialize(void)
{
    if (s_core_initialized) return 1;

    if (!SeleneVFSInitialize()) return 0;

    if (!SeleneEventsInitialize())
    {
        SeleneVFSShutdown();
        return 0;
    }

    s_core_initialized = 1;
    return 1;
}

void SeleneCoreDetachRuntime(void)
{
    if (!s_runtime_attached) return;

    SelenePlatformShutdown();
    s_runtime = NULL;
    s_runtime_attached = 0;
}


/* -------------------------------------------------------------------------
 * Native Lua platform module.
 *
 * Platform identity and capability discovery cross the native boundary here.
 * Lua modules consume this registered binding and never inspect platform
 * symbols through ffi.C.
 * ------------------------------------------------------------------------- */


/* Native VFS operations used by Lua bootstrap code. These wrappers keep
 * platform/VFS symbols behind the Core binding boundary. */
static int SeleneLuaVFSSetDefaultSAFAlias(lua_State *L)
{
    const char *alias = lua_isnoneornil(L, 1) ? NULL : luaL_checkstring(L, 1);
    SeleneVFSSetDefaultSAFAlias(alias);
    return 0;
}

static int SeleneLuaVFSSetGameRootSAF(lua_State *L)
{
    const char *alias = luaL_checkstring(L, 1);
    const char *relative = luaL_optstring(L, 2, "");
    SeleneVFSSetGameRootSAF(alias, relative);
    return 0;
}

static int SeleneLuaVFSClearGameRoot(lua_State *L)
{
    (void)L;
    SeleneVFSClearGameRoot();
    return 0;
}

static int SeleneLuaVFSFileExists(lua_State *L)
{
    const char *path = luaL_checkstring(L, 1);
    lua_pushboolean(L, SeleneVFSFileExists(path) != 0);
    return 1;
}

static int SeleneLuaOpenVFSNative(lua_State *L)
{
    lua_newtable(L);
    lua_pushcfunction(L, SeleneLuaVFSSetDefaultSAFAlias);
    lua_setfield(L, -2, "setDefaultSAFAlias");
    lua_pushcfunction(L, SeleneLuaVFSSetGameRootSAF);
    lua_setfield(L, -2, "setGameRootSAF");
    lua_pushcfunction(L, SeleneLuaVFSClearGameRoot);
    lua_setfield(L, -2, "clearGameRoot");
    lua_pushcfunction(L, SeleneLuaVFSFileExists);
    lua_setfield(L, -2, "fileExists");
    return 1;
}

static void SeleneCoreRegisterVFSNativeLuaModule(lua_State *L)
{
    lua_getglobal(L, "package");
    if (!lua_istable(L, -1)) { lua_pop(L, 1); return; }
    lua_getfield(L, -1, "preload");
    if (!lua_istable(L, -1)) { lua_pop(L, 2); return; }
    lua_pushcfunction(L, SeleneLuaOpenVFSNative);
    lua_setfield(L, -2, "selene.vfs_native");
    lua_pop(L, 2);
}

static int SeleneLuaPlatformGetOS(lua_State *L)
{
    lua_pushstring(L, SelenePlatformGetName());
    return 1;
}

static int SeleneLuaPlatformIsAndroid(lua_State *L)
{
    lua_pushboolean(L, strcmp(SelenePlatformGetName(), "android") == 0);
    return 1;
}

static int SeleneLuaPlatformIsLinux(lua_State *L)
{
    lua_pushboolean(L, strcmp(SelenePlatformGetName(), "linux") == 0);
    return 1;
}

static int SeleneLuaPlatformIsWindows(lua_State *L)
{
    lua_pushboolean(L, strcmp(SelenePlatformGetName(), "windows") == 0);
    return 1;
}

static int SeleneLuaPlatformHas(lua_State *L)
{
    const char *capability = luaL_checkstring(L, 1);
    lua_pushboolean(L, SelenePlatformHasCapability(capability));
    return 1;
}

static int SeleneLuaPlatformCapabilities(lua_State *L)
{
    size_t count = 0;
    const char *const *capabilities = SelenePlatformGetCapabilities(&count);

    lua_createtable(L, (int)count, 0);
    for (size_t i = 0; i < count; ++i)
    {
        lua_pushstring(L, capabilities[i]);
        lua_rawseti(L, -2, (int)i + 1);
    }
    return 1;
}

static int SeleneLuaOpenPlatformNative(lua_State *L)
{
    lua_newtable(L);

    lua_pushcfunction(L, SeleneLuaPlatformGetOS);
    lua_setfield(L, -2, "getOS");
    lua_pushcfunction(L, SeleneLuaPlatformIsAndroid);
    lua_setfield(L, -2, "isAndroid");
    lua_pushcfunction(L, SeleneLuaPlatformIsLinux);
    lua_setfield(L, -2, "isLinux");
    lua_pushcfunction(L, SeleneLuaPlatformIsWindows);
    lua_setfield(L, -2, "isWindows");
    lua_pushcfunction(L, SeleneLuaPlatformHas);
    lua_setfield(L, -2, "has");
    lua_pushcfunction(L, SeleneLuaPlatformCapabilities);
    lua_setfield(L, -2, "capabilities");

    return 1;
}

static void SeleneCoreRegisterPlatformLuaModule(lua_State *L)
{
    lua_getglobal(L, "package");
    if (!lua_istable(L, -1))
    {
        lua_pop(L, 1);
        return;
    }

    lua_getfield(L, -1, "preload");
    if (!lua_istable(L, -1))
    {
        lua_pop(L, 2);
        return;
    }

    lua_pushcfunction(L, SeleneLuaOpenPlatformNative);
    lua_setfield(L, -2, "selene.platform_native");
    lua_pop(L, 2);
}

int SeleneCoreAttachRuntime(struct lua_State *L)
{
    if (!s_core_initialized || L == NULL) return 0;
    if (s_runtime_attached && s_runtime == L) return 1;

    if (s_runtime_attached) SelenePlatformShutdown();
    SelenePlatformInitialize((lua_State *)L);
    SeleneCoreRegisterPlatformLuaModule((lua_State *)L);
    SeleneCoreRegisterVFSNativeLuaModule((lua_State *)L);
    s_runtime = L;
    s_runtime_attached = 1;
    return 1;
}

void SeleneCoreShutdown(void)
{
    if (!s_core_initialized) return;

    SeleneCoreDetachRuntime();
    SeleneEventsShutdown();
    SeleneVFSShutdown();
    s_core_initialized = 0;
}

void SeleneCorePump(void)
{
    if (!s_core_initialized || s_core_pumping) return;

    /* Platform callbacks may call back into VFS/Core. Prevent nested pumps. */
    s_core_pumping = 1;
    SeleneVFSPump();
    SeleneEventsPump();
    if (s_runtime_attached) SelenePlatformPump();
    s_core_pumping = 0;
}
