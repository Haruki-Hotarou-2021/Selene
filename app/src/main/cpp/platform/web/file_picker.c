#include "../file_picker.h"
#include <stdlib.h>
#include <string.h>

#ifdef __EMSCRIPTEN__
#include <emscripten.h>

static char *s_result;
static int s_pending;
static int s_cancelled;
static int s_request_id;

EMSCRIPTEN_KEEPALIVE
void SeleneWebFilePickerComplete(int request_id, const char *value)
{
    /* Ignore callbacks from a browser dialog invalidated by cancel/shutdown. */
    if (request_id != s_request_id || !s_pending) return;
    free(s_result);
    s_result = NULL;
    if (value != NULL && value[0] != '\0')
    {
        size_t length = strlen(value) + 1;
        s_result = (char *)malloc(length);
        if (s_result != NULL) memcpy(s_result, value, length);
        s_cancelled = s_result == NULL;
    }
    else
    {
        s_cancelled = 1;
    }
    s_pending = 0;
}

/*
 * Browser directory inputs expose File objects, not native paths. Copy every
 * selected file into Emscripten's virtual filesystem before reporting the
 * imported directory to the shared PhysicsFS/Core VFS adapter.
 */
EM_JS(void, selene_web_picker_open, (int mode, int request_id), {
    const previous = document.getElementById('selene-file-picker');
    if (previous) previous.remove();

    if (mode === 1) {
        _SeleneWebFilePickerComplete(request_id, 0);
        return;
    }

    const input = document.createElement('input');
    input.id = 'selene-file-picker';
    input.type = 'file';
    if (mode === 2) {
        input.webkitdirectory = true;
        input.directory = true;
    }
    input.style.display = 'none';
    document.body.appendChild(input);

    const complete = (value) => {
        const length = lengthBytesUTF8(value || '') + 1;
        const pointer = _malloc(length);
        if (!pointer) {
            _SeleneWebFilePickerComplete(0);
            input.remove();
            return;
        }
        stringToUTF8(value || '', pointer, length);
        _SeleneWebFilePickerComplete(request_id, pointer);
        _free(pointer);
        input.remove();
    };

    input.addEventListener('change', async () => {
        const files = Array.from(input.files || []);
        if (!files.length) {
            complete('');
            return;
        }

        const mountRoot = '/selene-browser-import-' +
            Date.now().toString(36) + '-' +
            Math.floor(Math.random() * 0x100000).toString(36);

        try {
            for (const file of files) {
                let relative = mode === 2
                    ? (file.webkitRelativePath || '').split('/').slice(1).join('/')
                    : file.name;
                const parts = relative.split('/').filter(
                    part => part && part !== '.' && part !== '..'
                );
                relative = parts.join('/');
                if (!relative) continue;

                const destination = mountRoot + '/' + relative;
                const parent = destination.slice(0, destination.lastIndexOf('/'));
                FS.mkdirTree(parent);
                const bytes = new Uint8Array(await file.arrayBuffer());
                FS.writeFile(destination, bytes);
            }

            if (mode === 2) {
                complete(mountRoot);
            } else {
                complete(mountRoot + '/' + files[0].name);
            }
        } catch (error) {
            console.error('Selene browser file import failed:', error);
            complete('');
        }
    }, { once: true });

    input.addEventListener('cancel', () => complete(''), { once: true });
    input.click();
});

int SelenePlatformFilePickerOpen(SeleneFilePickerMode mode,
                                 const char *filter,
                                 const char *suggested_name)
{
    (void)filter;
    (void)suggested_name;
    if (s_pending || mode == SELENE_PICKER_SAVE_FILE) return 0;

    free(s_result);
    s_result = NULL;
    s_cancelled = 0;
    s_pending = 1;
    ++s_request_id;
    if (s_request_id == 0) ++s_request_id;
    selene_web_picker_open((int)mode, s_request_id);
    return 1;
}

int SelenePlatformFilePickerPoll(char *out, size_t out_size)
{
    if (s_pending) return 0;
    if (s_cancelled || s_result == NULL) {
        s_cancelled = 0;
        return -1;
    }

    size_t length = strlen(s_result) + 1;
    if (out == NULL || length > out_size) return -1;
    memcpy(out, s_result, length);
    free(s_result);
    s_result = NULL;
    return 1;
}

void SelenePlatformFilePickerCancel(void)
{
    free(s_result);
    s_result = NULL;
    s_pending = 0;
    s_cancelled = 1;
    ++s_request_id; /* Invalidate any outstanding DOM/Promise callback. */
    if (s_request_id == 0) ++s_request_id;
}

int SelenePlatformFilePickerIsPending(void)
{
    return s_pending;
}
#else
int SelenePlatformFilePickerOpen(SeleneFilePickerMode mode,
                                 const char *filter,
                                 const char *suggested_name)
{
    (void)mode;
    (void)filter;
    (void)suggested_name;
    return 0;
}
int SelenePlatformFilePickerPoll(char *out, size_t out_size)
{
    (void)out;
    (void)out_size;
    return -1;
}
void SelenePlatformFilePickerCancel(void) {}
int SelenePlatformFilePickerIsPending(void) { return 0; }
#endif
