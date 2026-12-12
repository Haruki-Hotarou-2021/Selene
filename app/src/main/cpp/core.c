#include "core.h"
#include "core_internal.h"
#include "platform/platform.h"

static int s_core_initialized = 0;
static int s_runtime_attached = 0;
static struct lua_State *s_runtime = NULL;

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

int SeleneCoreAttachRuntime(struct lua_State *L)
{
    if (!s_core_initialized || L == NULL) return 0;
    if (s_runtime_attached && s_runtime == L) return 1;

    if (s_runtime_attached) SelenePlatformShutdown();
    SelenePlatformInitialize((lua_State *)L);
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
    if (!s_core_initialized) return;
    SeleneVFSPump();
    SeleneEventsPump();
    if (s_runtime_attached) SelenePlatformPump();
}
