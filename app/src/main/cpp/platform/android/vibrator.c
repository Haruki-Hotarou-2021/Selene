#include "saf.h"

#include <stdint.h>

void VibrateMS(uint64_t milliseconds);
void VibrateExMS(uint64_t milliseconds, float intensity);

static uint64_t SeleneVibratorMilliseconds(float seconds)
{
    if (seconds <= 0.0f) return 0;
    double value = (double)seconds * 1000.0;
    if (value > 86400000.0) value = 86400000.0;
    return (uint64_t)value;
}

void VibrateMS(uint64_t milliseconds)
{
    if (milliseconds == 0) return;
    (void)SeleneAndroidVibrate((unsigned long long)milliseconds, 1.0f, 0);
}

void Vibrate(float seconds)
{
    VibrateMS(SeleneVibratorMilliseconds(seconds));
}

void VibrateExMS(uint64_t milliseconds, float intensity)
{
    if (milliseconds == 0) return;
    if (intensity < 0.0f) intensity = 0.0f;
    if (intensity > 1.0f) intensity = 1.0f;
    (void)SeleneAndroidVibrate((unsigned long long)milliseconds, intensity, 1);
}

void VibrateEx(float seconds, float intensity)
{
    VibrateExMS(SeleneVibratorMilliseconds(seconds), intensity);
}
