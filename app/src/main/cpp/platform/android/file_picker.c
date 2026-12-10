#include "../file_picker.h"
/* Android picker is provided by the Java SAF bridge. This translation unit
 * intentionally stays independent from RayMob; JNI wiring is added when the
 * Core-facing picker API is integrated. */
int SelenePlatformFilePickerOpen(SeleneFilePickerMode mode, const char *filter, const char *name)
{ (void)mode; (void)filter; (void)name; return 0; }
int SelenePlatformFilePickerPoll(char *out, size_t size)
{ (void)out; (void)size; return -1; }
void SelenePlatformFilePickerCancel(void) {}
int SelenePlatformFilePickerIsPending(void) { return 0; }
