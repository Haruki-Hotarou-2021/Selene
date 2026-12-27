#include "network_modules.h"

#include "lauxlib.h"

#include "network_lua_modules.h"

extern int luaopen_socket_core(lua_State *L);
extern int luaopen_mime_core(lua_State *L);
extern int luaopen_enet(lua_State *L);

static int preload_socket(lua_State *L)
{
    lua_pushcfunction(L, luaopen_socket_core);
    return 1;
}

static int preload_mime_core(lua_State *L)
{
    lua_pushcfunction(L, luaopen_mime_core);
    return 1;
}

static void set_preload(lua_State *L, const char *name, lua_CFunction loader)
{
    lua_getglobal(L, "package");
    lua_getfield(L, -1, "preload");
    lua_pushcfunction(L, loader);
    lua_setfield(L, -2, name);
    lua_pop(L, 2);
}

int SeleneRegisterNetworkModules(lua_State *L)
{
    if (L == NULL) return 0;

    set_preload(L, "socket.core", preload_socket);
    set_preload(L, "mime.core", preload_mime_core);
    set_preload(L, "enet", luaopen_enet);

    set_preload(L, "socket", selene_open_socket);
    set_preload(L, "mime", selene_open_mime);
    set_preload(L, "ltn12", selene_open_ltn12);
    set_preload(L, "socket.http", selene_open_socket_http);
    set_preload(L, "socket.url", selene_open_socket_url);
    set_preload(L, "socket.tp", selene_open_socket_tp);
    set_preload(L, "socket.ftp", selene_open_socket_ftp);
    set_preload(L, "socket.headers", selene_open_socket_headers);
    set_preload(L, "socket.smtp", selene_open_socket_smtp);

    return 1;
}
