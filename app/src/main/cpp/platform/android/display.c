#include "saf.h"

#include <stdbool.h>

/*
 * Selene-owned display adapter.
 * Orientation values intentionally retain the legacy RayMob ABI:
 * 0..3 are the four fixed orientations; 4..15 are Android policies.
 */

void KeepScreenOn(bool keepOn)
{
    (void)SeleneAndroidKeepScreenOn(keepOn ? 1 : 0);
}

int GetScreenOrientation(void)
{
    return SeleneAndroidGetScreenOrientation();
}

void RaymobSetScreenOrientation(int orientation)
{
    (void)SeleneAndroidSetScreenOrientation(orientation);
}

void RaymobLockPortrait(void)
{
    RaymobSetScreenOrientation(0);
}

void RaymobLockLandscape(void)
{
    RaymobSetScreenOrientation(2);
}

void RaymobUnlockOrientation(void)
{
    RaymobSetScreenOrientation(5);
}
