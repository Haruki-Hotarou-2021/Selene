#define _POSIX_C_SOURCE 200809L

#include "../file_picker.h"

#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

static pid_t s_child = -1;
static int s_pipe = -1;
static char s_buffer[8192];
static size_t s_used = 0;
static int s_done = 0;
static int s_cancelled = 0;
static int s_overflow = 0;

typedef enum PickerBackend {
    PICKER_NONE = 0,
    PICKER_ZENITY,
    PICKER_KDIALOG,
    PICKER_YAD,
    PICKER_QARMA,
    PICKER_TKINTER
} PickerBackend;

static int find_executable(const char *name, char *out, size_t out_size)
{
    const char *path = getenv("PATH");
    if (name == NULL || out == NULL || out_size == 0) return 0;

    if (path == NULL || *path == '\0') path = "/usr/local/bin:/usr/bin:/bin";

    const char *part = path;
    while (part != NULL)
    {
        const char *end = strchr(part, ':');
        size_t length = end ? (size_t)(end - part) : strlen(part);
        char candidate[4096];

        if (length == 0)
            snprintf(candidate, sizeof(candidate), "./%s", name);
        else
            snprintf(candidate, sizeof(candidate), "%.*s/%s", (int)length, part, name);

        if (access(candidate, X_OK) == 0)
        {
            if (snprintf(out, out_size, "%s", candidate) >= (int)out_size)
                return 0;
            return 1;
        }

        if (end == NULL) break;
        part = end + 1;
    }

    return 0;
}

static int python_has_tkinter(const char *python)
{
    pid_t child = fork();
    if (child < 0) return 0;
    if (child == 0)
    {
        execl(python, python, "-c", "import tkinter", (char *)NULL);
        _exit(127);
    }

    int status = 0;
    pid_t result;
    do
    {
        result = waitpid(child, &status, 0);
    }
    while (result < 0 && errno == EINTR);

    return result == child && WIFEXITED(status) && WEXITSTATUS(status) == 0;
}

static PickerBackend find_backend(char *executable, size_t executable_size)
{
    static const struct {
        const char *name;
        PickerBackend backend;
    } candidates[] = {
        {"zenity", PICKER_ZENITY},
        {"kdialog", PICKER_KDIALOG},
        {"yad", PICKER_YAD},
        {"qarma", PICKER_QARMA},
        {"python3", PICKER_TKINTER}
    };

    for (size_t i = 0; i < sizeof(candidates) / sizeof(candidates[0]); ++i)
    {
        if (!find_executable(candidates[i].name, executable, executable_size))
            continue;

        /* Many Linux distributions ship Python without the optional Tk
         * module. Do not select that backend unless its GUI toolkit loads;
         * otherwise the picker silently exits without ever opening. */
        if (candidates[i].backend == PICKER_TKINTER &&
            !python_has_tkinter(executable))
            continue;

        return candidates[i].backend;
    }

    return PICKER_NONE;
}

static void mime_to_patterns(const char *mime, char *out, size_t cap)
{
    out[0] = '\0';
    if (!mime || !*mime || strcmp(mime, "*/*") == 0) return;
    FILE *fp = fopen("/usr/share/mime/globs2", "r");
    if (!fp) return;
    char line[1024];
    size_t used = 0;
    while (fgets(line, sizeof(line), fp)) {
        char *type = strchr(line, ':');
        if (!type) continue;
        type++;
        char *glob = strchr(type, ':');
        if (!glob) continue;
        *glob++ = '\0';
        glob[strcspn(glob, "\r\n")] = '\0';
        char *wild = strstr(mime, "/*");
        int match = wild ? (strncmp(type, mime, (size_t)(wild - mime)) == 0 &&
                            type[wild - mime] == '/') : strcmp(type, mime) == 0;
        if (!match || !*glob || strchr(glob, '/') || strchr(glob, ' ')) continue;
        size_t n = strlen(glob);
        if (used + n + (used ? 1 : 0) + 1 > cap) continue;
        if (used) out[used++] = ' ';
        memcpy(out + used, glob, n);
        used += n;
        out[used] = '\0';
    }
    fclose(fp);
}

static void launch_picker(PickerBackend backend, const char *executable,
                          SeleneFilePickerMode mode, const char *suggested_name,
                          const char *patterns)
{
    char *folder_zenity[] = {(char *)executable, "--file-selection", "--directory",
                             "--title=Select game folder", NULL};
    char *folder_kdialog[] = {(char *)executable, "--getexistingdirectory", ".", NULL};
    char *folder_yad[] = {(char *)executable, "--file-selection", "--directory",
                          "--title=Select game folder", NULL};
    char *folder_qarma[] = {(char *)executable, "--file-selection", "--directory",
                            "--title=Select game folder", NULL};
    char filter_arg[1200];
    snprintf(filter_arg, sizeof(filter_arg), "--file-filter=Supported files | %s", patterns ? patterns : "");
    char *file_zenity_filtered[] = {(char *)executable, "--file-selection", filter_arg, NULL};
    char *file_zenity[] = {(char *)executable, "--file-selection", NULL};
    char *save_zenity_filtered[] = {(char *)executable, "--file-selection", "--save",
                           "--confirm-overwrite", filter_arg, NULL};
    char *save_zenity[] = {(char *)executable, "--file-selection", "--save",
                           "--confirm-overwrite", NULL};
    char *file_kdialog_filtered[] = {(char *)executable, "--getopenfilename", ".", (char *)(patterns ? patterns : ""), NULL};
    char *file_kdialog[] = {(char *)executable, "--getopenfilename", ".", NULL};
    char *save_kdialog_filtered[] = {(char *)executable, "--getsavefilename", ".", (char *)(patterns ? patterns : ""), NULL};
    char *save_kdialog[] = {(char *)executable, "--getsavefilename", ".", NULL};
    char *file_yad_filtered[] = {(char *)executable, "--file-selection", filter_arg, NULL};
    char *file_yad[] = {(char *)executable, "--file-selection", NULL};
    char *save_yad_filtered[] = {(char *)executable, "--file-selection", "--save", filter_arg, NULL};
    char *save_yad[] = {(char *)executable, "--file-selection", "--save", NULL};

    static char tkinter_script[] =
        "import sys\n"
        "try:\n"
        " import tkinter as tk\n"
        " from tkinter import filedialog\n"
        " root=tk.Tk(); root.withdraw(); root.attributes('-topmost', True)\n"
        " mode=sys.argv[1] if len(sys.argv)>1 else 'open'\n"
        " name=sys.argv[2] if len(sys.argv)>2 else ''\\n"
        " patterns=sys.argv[3].split() if len(sys.argv)>3 and sys.argv[3] else []\\n"
        " types=[('Supported files', patterns)] if patterns else []\\n"
        " if mode=='folder': p=filedialog.askdirectory(title='Select game folder')\\n"
        " elif mode=='save': p=filedialog.asksaveasfilename(title='Save file', initialfile=name, filetypes=types)\\n"
        " else: p=filedialog.askopenfilename(title='Open file', filetypes=types)\\n"
        " root.destroy()\n"
        " if p: print(p, flush=True)\n"
        "except Exception as e:\n"
        " print('Selene file picker: '+str(e), file=sys.stderr)\n"
        " sys.exit(1)\n";

    const char *tkinter_mode = mode == SELENE_PICKER_OPEN_FOLDER ? "folder" :
                               mode == SELENE_PICKER_SAVE_FILE ? "save" : "open";
    char *tkinter_args[] = {(char *)executable, "-c", tkinter_script,
                            (char *)tkinter_mode,
                            (char *)(suggested_name ? suggested_name : ""),
                            (char *)(patterns ? patterns : ""), NULL};

    if (backend == PICKER_TKINTER)
    {
        execv(executable, tkinter_args);
        _exit(127);
    }

    if (mode == SELENE_PICKER_OPEN_FOLDER)
    {
        switch (backend)
        {
            case PICKER_ZENITY: execv(executable, folder_zenity); break;
            case PICKER_KDIALOG: execv(executable, folder_kdialog); break;
            case PICKER_YAD: execv(executable, folder_yad); break;
            case PICKER_QARMA: execv(executable, folder_qarma); break;
            default: break;
        }
    }
    else if (mode == SELENE_PICKER_SAVE_FILE)
    {
        if (backend == PICKER_ZENITY) execv(executable, patterns && *patterns ? save_zenity_filtered : save_zenity);
        else if (backend == PICKER_KDIALOG) execv(executable, patterns && *patterns ? save_kdialog_filtered : save_kdialog);
        else if (backend == PICKER_YAD) execv(executable, patterns && *patterns ? save_yad_filtered : save_yad);
        else if (backend == PICKER_QARMA) execv(executable, patterns && *patterns ? save_zenity_filtered : save_zenity);
    }
    else
    {
        if (backend == PICKER_ZENITY || backend == PICKER_QARMA)
            execv(executable, patterns && *patterns ? file_zenity_filtered : file_zenity);
        else if (backend == PICKER_KDIALOG)
            execv(executable, patterns && *patterns ? file_kdialog_filtered : file_kdialog);
        else if (backend == PICKER_YAD)
            execv(executable, patterns && *patterns ? file_yad_filtered : file_yad);
    }

    fprintf(stderr, "[Selene] Unable to execute Linux file picker '%s': %s\n",
            executable, strerror(errno));
    _exit(127);
}

int SelenePlatformFilePickerOpen(SeleneFilePickerMode mode,
                                 const char *filter,
                                 const char *suggested_name)
{
    if (s_child > 0 || s_pipe >= 0) return 0;

    char executable[4096];
    PickerBackend backend = find_backend(executable, sizeof(executable));
    if (backend == PICKER_NONE)
    {
        fprintf(stderr,
                "[Selene] No Linux folder picker found. Install zenity, kdialog, "
                "yad, qarma, or Python 3 with Tkinter.\n");
        return 0;
    }

    char patterns[4096];
    mime_to_patterns(filter, patterns, sizeof(patterns));

    int fds[2];
    if (pipe(fds) != 0)
    {
        fprintf(stderr, "[Selene] Unable to create file picker pipe: %s\n", strerror(errno));
        return 0;
    }

    pid_t pid = fork();
    if (pid < 0)
    {
        fprintf(stderr, "[Selene] Unable to start file picker: %s\n", strerror(errno));
        close(fds[0]);
        close(fds[1]);
        return 0;
    }

    if (pid == 0)
    {
        (void)setpgid(0, 0);
        if (dup2(fds[1], STDOUT_FILENO) < 0) _exit(127);
        close(fds[0]);
        close(fds[1]);
        launch_picker(backend, executable, mode, suggested_name, patterns);
        _exit(127);
    }

    (void)setpgid(pid, pid);
    close(fds[1]);

    int flags = fcntl(fds[0], F_GETFL, 0);
    if (flags >= 0) (void)fcntl(fds[0], F_SETFL, flags | O_NONBLOCK);

    s_child = pid;
    s_pipe = fds[0];
    s_used = 0;
    s_done = 0;
    s_cancelled = 0;
    s_overflow = 0;
    s_buffer[0] = '\0';
    return 1;
}

int SelenePlatformFilePickerPoll(char *out, size_t size)
{
    if (s_child <= 0 && !s_done) return -1;

    if (!s_done)
    {
        char chunk[512];

        for (;;)
        {
            ssize_t n = read(s_pipe, chunk, sizeof(chunk));
            if (n > 0)
            {
                size_t available = sizeof(s_buffer) - 1 - s_used;
                size_t take = (size_t)n;
                if (take > available)
                {
                    take = available;
                    s_overflow = 1;
                }
                if (take > 0)
                {
                    memcpy(s_buffer + s_used, chunk, take);
                    s_used += take;
                }
            }
            else if (n < 0 && errno == EINTR)
            {
                continue;
            }
            else
            {
                break;
            }
        }

        int status = 0;
        pid_t result;
        do
        {
            result = waitpid(s_child, &status, WNOHANG);
        }
        while (result < 0 && errno == EINTR);

        if (result == 0) return 0;

        if (result < 0)
            s_cancelled = 1;
        else
            s_cancelled = !WIFEXITED(status) || WEXITSTATUS(status) != 0;

        s_done = 1;
        close(s_pipe);
        s_pipe = -1;
        s_child = -1;

        while (s_used &&
               (s_buffer[s_used - 1] == '\n' || s_buffer[s_used - 1] == '\r'))
            --s_used;

        s_buffer[s_used] = '\0';
        if (s_used == 0 || s_overflow) s_cancelled = 1;
    }

    if (s_cancelled)
    {
        s_done = 0;
        s_cancelled = 0;
        s_used = 0;
        s_overflow = 0;
        return -1;
    }

    if (out == NULL || size == 0 || s_used + 1 > size) return -1;

    memcpy(out, s_buffer, s_used + 1);
    s_done = 0;
    s_used = 0;
    s_overflow = 0;
    return 1;
}

void SelenePlatformFilePickerCancel(void)
{
    if (s_child > 0)
    {
        (void)kill(-s_child, SIGTERM);
        while (waitpid(s_child, NULL, 0) < 0 && errno == EINTR) {}
    }

    if (s_pipe >= 0) close(s_pipe);

    s_child = -1;
    s_pipe = -1;
    s_used = 0;
    s_done = 0;
    s_cancelled = 1;
    s_overflow = 0;
}

int SelenePlatformFilePickerIsPending(void)
{
    return s_child > 0;
}
