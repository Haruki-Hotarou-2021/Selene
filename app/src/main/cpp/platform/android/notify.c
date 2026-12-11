
#include "saf.h"

#include <stdbool.h>

/*
 * Compatibility exports for the existing RayMob Lua/native API.
 * Implementations are owned by Selene and route through SeleneSafBridge.
 */
void RaymobShowToast(const char *text, int duration, int gravity,
                     int background, int foreground)
{
    (void)SeleneAndroidShowToast(text, duration, gravity, background, foreground);
}

void RaymobShowNotificationJson(const char *json)
{
    (void)SeleneAndroidShowNotificationJson(json);
}

void RaymobCancelNotification(int id)
{
    (void)SeleneAndroidCancelNotification(id);
}

void RaymobCancelAllNotifications(void)
{
    (void)SeleneAndroidCancelAllNotifications();
}

bool RaymobRequestNotificationPermission(void)
{
    return SeleneAndroidRequestNotificationPermission() != 0;
}

bool RaymobHasNotificationPermission(void)
{
    return SeleneAndroidHasNotificationPermission() != 0;
}

const char *RaymobGetNotificationAction(void)
{
    return SeleneAndroidConsumeNotificationAction();
}

const char *RaymobGetNotificationReply(void)
{
    return SeleneAndroidConsumeNotificationReply();
}
