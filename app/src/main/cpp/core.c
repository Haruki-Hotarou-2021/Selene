#include "core.h"
#include "core_internal.h"
#include "lauxlib.h"
#include <string.h>
#include "platform/platform.h"

static int s_core_initialized = 0;
static int s_runtime_attached = 0;
static struct lua_State *s_runtime = NULL;
static int s_core_pumping = 0;

/* Stable public platform API. Adapters remain private behind Core. */
const char *SeleneCoreGetPlatformName(void) { return SelenePlatformGetName(); }
int SeleneCoreIsAndroid(void) { return strcmp(SelenePlatformGetName(), "android") == 0; }
int SeleneCoreIsLinux(void) { return strcmp(SelenePlatformGetName(), "linux") == 0; }
int SeleneCoreIsWindows(void) { return strcmp(SelenePlatformGetName(), "windows") == 0; }
int SeleneCoreHasPlatformCapability(const char *capability)
{
    return capability != NULL && SelenePlatformHasCapability(capability);
}
size_t SeleneCoreGetPlatformCapabilityCount(void)
{
    size_t count = 0;
    (void)SelenePlatformGetCapabilities(&count);
    return count;
}
const char *SeleneCoreGetPlatformCapability(size_t index)
{
    size_t count = 0;
    const char *const *capabilities = SelenePlatformGetCapabilities(&count);
    return index < count ? capabilities[index] : NULL;
}

/* Android services are dispatched through the selected platform adapter. */
int SeleneCoreAndroidSetOrientation(int orientation) { return SelenePlatformAndroidSetOrientation(orientation); }
int SeleneCoreAndroidGetOrientation(void) { return SelenePlatformAndroidGetOrientation(); }
int SeleneCoreAndroidGetRequestedOrientation(void) { return SelenePlatformAndroidGetRequestedOrientation(); }
void SeleneCoreAndroidSensorsInitialize(void) { SelenePlatformAndroidSensorsInitialize(); }
void SeleneCoreAndroidSensorEnable(int sensor) { SelenePlatformAndroidSensorEnable(sensor); }
void SeleneCoreAndroidSensorDisable(int sensor) { SelenePlatformAndroidSensorDisable(sensor); }
int SeleneCoreAndroidSensorIsAvailable(int sensor) { return SelenePlatformAndroidSensorIsAvailable(sensor); }
void SeleneCoreAndroidGetAccelerometer(float *x, float *y, float *z) { SelenePlatformAndroidGetAccelerometer(x, y, z); }
void SeleneCoreAndroidGetGyroscope(float *x, float *y, float *z) { SelenePlatformAndroidGetGyroscope(x, y, z); }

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
    if (!s_core_initialized || s_core_pumping) return;

    /* Platform callbacks may call back into VFS/Core. Prevent nested pumps. */
    s_core_pumping = 1;
    SeleneVFSPump();
    SeleneEventsPump();
    if (s_runtime_attached) SelenePlatformPump();
    s_core_pumping = 0;
}
