#define COBJMACROS
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <shobjidl.h>
#include <stdlib.h>
#include <string.h>
#include <wchar.h>
#include "../file_picker.h"

static char *s_result;
static int s_pending;

static char *wide_to_utf8(const wchar_t *w)
{
    int n = WideCharToMultiByte(CP_UTF8, 0, w, -1, NULL, 0, NULL, NULL);
    if (n <= 0) return NULL;
    char *p = (char *)malloc((size_t)n);
    if (!p) return NULL;
    if (!WideCharToMultiByte(CP_UTF8, 0, w, -1, p, n, NULL, NULL)) {
        free(p); return NULL;
    }
    return p;
}

static wchar_t *utf8_to_wide(const char *s)
{
    if (!s) return NULL;
    int n = MultiByteToWideChar(CP_UTF8, 0, s, -1, NULL, 0);
    if (n <= 0) return NULL;
    wchar_t *p = (wchar_t *)malloc((size_t)n * sizeof(wchar_t));
    if (!p) return NULL;
    if (!MultiByteToWideChar(CP_UTF8, 0, s, -1, p, n)) {
        free(p); return NULL;
    }
    return p;
}

static const char *mime_to_windows_patterns(const char *mime)
{
    if (!mime || !*mime || strcmp(mime, "*/*") == 0) return NULL;
    if (strcmp(mime, "image/*") == 0) return "*.png;*.jpg;*.jpeg;*.gif;*.bmp;*.webp;*.tif;*.tiff";
    if (strcmp(mime, "audio/*") == 0) return "*.mp3;*.wav;*.ogg;*.flac;*.m4a;*.aac";
    if (strcmp(mime, "video/*") == 0) return "*.mp4;*.mkv;*.avi;*.mov;*.webm;*.wmv";
    if (strcmp(mime, "text/*") == 0) return "*.txt;*.text;*.log;*.md;*.csv";
    if (strcmp(mime, "application/pdf") == 0) return "*.pdf";
    if (strcmp(mime, "application/json") == 0) return "*.json";
    if (strcmp(mime, "application/xml") == 0 || strcmp(mime, "text/xml") == 0) return "*.xml";
    if (strcmp(mime, "text/html") == 0) return "*.html;*.htm";
    if (strcmp(mime, "text/css") == 0) return "*.css";
    if (strcmp(mime, "application/javascript") == 0 || strcmp(mime, "text/javascript") == 0) return "*.js;*.mjs";
    if (strcmp(mime, "application/zip") == 0) return "*.zip";
    if (strcmp(mime, "application/x-7z-compressed") == 0) return "*.7z";
    if (strcmp(mime, "application/x-tar") == 0) return "*.tar";
    if (strcmp(mime, "application/gzip") == 0) return "*.gz";
    if (strcmp(mime, "application/octet-stream") == 0) return NULL;
    return NULL;
}

/* The Windows common dialog is modal, but its result is exposed through the
 * same poll contract as the asynchronous Linux and browser implementations. */
int SelenePlatformFilePickerOpen(SeleneFilePickerMode mode,
                                 const char *filter,
                                 const char *suggested_name)
{

    if (s_pending) return 0;
    free(s_result); s_result = NULL;
    s_pending = 1;

    HRESULT hr = CoInitializeEx(NULL, COINIT_APARTMENTTHREADED);
    int uninit = SUCCEEDED(hr);
    if (FAILED(hr) && hr != RPC_E_CHANGED_MODE) { s_pending = 0; return 0; }

    IFileDialog *dialog = NULL;
    DWORD options = 0;
    HRESULT create_hr = mode == SELENE_PICKER_OPEN_FOLDER
        ? CoCreateInstance(&CLSID_FileOpenDialog, NULL, CLSCTX_INPROC_SERVER,
                           &IID_IFileOpenDialog, (void **)&dialog)
        : CoCreateInstance(mode == SELENE_PICKER_SAVE_FILE ? &CLSID_FileSaveDialog : &CLSID_FileOpenDialog,
                           NULL, CLSCTX_INPROC_SERVER, &IID_IFileDialog, (void **)&dialog);
    if (FAILED(create_hr) || !dialog) goto done;

    if (SUCCEEDED(IFileDialog_GetOptions(dialog, &options))) {
        options |= FOS_FORCEFILESYSTEM | FOS_PATHMUSTEXIST;
        if (mode == SELENE_PICKER_OPEN_FOLDER) options |= FOS_PICKFOLDERS;
        if (mode == SELENE_PICKER_OPEN_FILE) options |= FOS_FILEMUSTEXIST;
        IFileDialog_SetOptions(dialog, options);
    }
    if (filter && mode != SELENE_PICKER_OPEN_FOLDER) {
        const char *patterns = mime_to_windows_patterns(filter);
        if (patterns) {
            wchar_t *wide_patterns = utf8_to_wide(patterns);
            if (wide_patterns) {
                COMDLG_FILTERSPEC spec;
                spec.pszName = L"Supported files";
                spec.pszSpec = wide_patterns;
                IFileDialog_SetFileTypes(dialog, 1, &spec);
                free(wide_patterns);
            }
        }
    }

    if (mode == SELENE_PICKER_SAVE_FILE && suggested_name) {
        wchar_t *name = utf8_to_wide(suggested_name);
        if (name) { IFileDialog_SetFileName(dialog, name); free(name); }
    }

    hr = IFileDialog_Show(dialog, NULL);
    if (SUCCEEDED(hr)) {
        IShellItem *item = NULL;
        if (SUCCEEDED(IFileDialog_GetResult(dialog, &item)) && item) {
            PWSTR path = NULL;
            if (SUCCEEDED(IShellItem_GetDisplayName(item, SIGDN_FILESYSPATH, &path)) && path) {
                s_result = wide_to_utf8(path);
                CoTaskMemFree(path);
            }
            IShellItem_Release(item);
        }
    }
    IFileDialog_Release(dialog);

done:
    if (uninit) CoUninitialize();
    s_pending = 0;
    return s_result ? 1 : 0;
}

int SelenePlatformFilePickerPoll(char *out, size_t size)
{
    if (!s_result) return s_pending ? 0 : -1;
    if (!out || !size) return -1;
    size_t n = strlen(s_result);
    if (n + 1 > size) return -1;
    memcpy(out, s_result, n + 1);
    free(s_result); s_result = NULL;
    return 1;
}
void SelenePlatformFilePickerCancel(void) { free(s_result); s_result = NULL; s_pending = 0; }
int SelenePlatformFilePickerIsPending(void) { return s_pending; }
