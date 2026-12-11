#include "core.h"

static int s_core_initialized = 0;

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

void SeleneCoreShutdown(void)
{
    if (!s_core_initialized) return;

    SeleneEventsShutdown();
    SeleneVFSShutdown();
    s_core_initialized = 0;
}

void SeleneCorePump(void)
{
    if (!s_core_initialized) return;
    SeleneVFSPump();
    SeleneEventsPump();
}
