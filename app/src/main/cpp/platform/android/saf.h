#ifndef SELENE_ANDROID_SAF_H
#define SELENE_ANDROID_SAF_H
#include <stddef.h>
int SeleneSafOpenFolder(void);
int SeleneSafOpenFilePicker(const char *mime);
int SeleneSafOpenSavePicker(const char *mime,const char *name);
int SeleneSafPollOpenFolder(char *out,size_t capacity);
int SeleneSafPollFile(char *out,size_t capacity);
int SeleneSafIsOpenFolderPending(void);
int SeleneSafWasOpenFolderCancelled(void);
int SeleneSafMountCount(void);
int SeleneSafSetStartupGameAlias(const char *alias);
int SeleneSafGetStartupGameAlias(char *out,size_t capacity);
int SeleneAndroidExitApplication(int clearStartupGame);
const char *SeleneSafMountAlias(int index);
const char *SeleneSafMountURI(const char *alias);
int SeleneSafIsAlias(const char *alias);
int SeleneSafUnmount(const char *alias);
int SeleneSafFileExists(const char *alias,const char *path);
int SeleneSafIsDirectory(const char *alias,const char *path);
long SeleneSafGetFileModTime(const char *alias,const char *path);
unsigned char *SeleneSafLoadFileData(const char *alias,const char *path,int *size);
int SeleneSafSaveFileData(const char *alias,const char *path,const void *data,int size);
char **SeleneSafListDirectory(const char *alias,const char *path,int *count);
void SeleneSafFreeDirectoryList(char **list,int count);
int SeleneSafMakeDirectory(const char *alias,const char *path);
int SeleneSafDeleteFile(const char *alias,const char *path);
/* Shared Android bridge used by native platform adapters. */
int SeleneAndroidVibrate(unsigned long long milliseconds, float intensity, int use_effect);
int SeleneAndroidKeepScreenOn(int enabled);
int SeleneAndroidGetScreenOrientation(void);
int SeleneAndroidGetRequestedScreenOrientation(void);
int SeleneAndroidGetRequestedScreenOrientation(void);
int SeleneAndroidSetScreenOrientation(int orientation);
int SeleneAndroidShowSoftKeyboard(void);
int SeleneAndroidHideSoftKeyboard(void);
int SeleneAndroidGetLastSoftKeyCode(void);
int SeleneAndroidGetLastSoftKeyLabel(void);
int SeleneAndroidGetLastSoftKeyUnicode(void);
int SeleneAndroidClearLastSoftKey(void);

/* Android notification services exposed by the shared Java bridge. */
int SeleneAndroidShowToast(const char *text, int duration, int gravity, int background, int foreground);
int SeleneAndroidShowNotificationJson(const char *json);
int SeleneAndroidCancelNotification(int id);
int SeleneAndroidCancelAllNotifications(void);
int SeleneAndroidRequestNotificationPermission(void);
int SeleneAndroidHasNotificationPermission(void);
const char *SeleneAndroidConsumeNotificationAction(void);
const char *SeleneAndroidConsumeNotificationReply(void);


/* App paths and localized Android resources. Returned strings are borrowed bridge buffers. */
const char *SeleneAndroidGetCacheDir(void);
const char *SeleneAndroidGetAppStoragePath(void);
const char *SeleneAndroidGetLocalizedString(const char *name);


/* Android application paths used by the PhysicsFS adapter. */
const char *SeleneAndroidGetInternalDataPath(void);
const char *SeleneAndroidGetExternalDataPath(void);
const char *SeleneAndroidGetPackageCodePath(void);

#endif
