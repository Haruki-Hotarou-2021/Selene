#ifndef SELENE_CORE_INTERNAL_H
#define SELENE_CORE_INTERNAL_H

#include "lua.h"

#ifdef __cplusplus
extern "C" {
#endif

/* Internal bridge: bind the selected native platform adapter to the runtime. */
int SeleneCoreAttachRuntime(lua_State *L);
void SeleneCoreDetachRuntime(void);

#ifdef __cplusplus
}
#endif

#endif /* SELENE_CORE_INTERNAL_H */
