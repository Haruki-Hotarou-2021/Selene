#ifndef SELENE_FILE_PICKER_H
#define SELENE_FILE_PICKER_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef enum SeleneFilePickerMode {
    SELENE_PICKER_OPEN_FILE = 0,
    SELENE_PICKER_SAVE_FILE = 1,
    SELENE_PICKER_OPEN_FOLDER = 2
} SeleneFilePickerMode;

/*
 * Cross-platform, single-request asynchronous picker contract.
 * Open returns 1 when a request was accepted, 0 when unsupported/busy/error.
 * Poll returns 1 when a selection is ready, 0 while pending, and -1 when the
 * request was cancelled or failed. The selected path/URI is copied to out.
 * Android returns content:// URIs; desktop targets return native paths.
 */
int SelenePlatformFilePickerOpen(SeleneFilePickerMode mode,
                                 const char *filter,
                                 const char *suggested_name);
int SelenePlatformFilePickerPoll(char *out, size_t out_size);
void SelenePlatformFilePickerCancel(void);
int SelenePlatformFilePickerIsPending(void);

#ifdef __cplusplus
}
#endif
#endif
