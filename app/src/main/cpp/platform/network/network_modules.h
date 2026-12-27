#ifndef SELENE_NETWORK_MODULES_H
#define SELENE_NETWORK_MODULES_H

#include "lua.h"

/* Registers LuaSocket, MIME, HTTP helpers and lua-enet in package.preload. */
int SeleneRegisterNetworkModules(lua_State *L);

#endif
