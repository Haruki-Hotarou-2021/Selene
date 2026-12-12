#define _POSIX_C_SOURCE 200809L

#include "../file_picker.h"

#include <errno.h>
#include <fcntl.h>
#include <signal.h>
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

static void launch_picker(SeleneFilePickerMode mode)
{
    if (mode == SELENE_PICKER_OPEN_FOLDER)
    {
        char *zenity[] = {"zenity", "--file-selection", "--directory",
                          "--title=Select game folder", NULL};
        char *kdialog[] = {"kdialog", "--getexistingdirectory", ".", NULL};
        char *yad[] = {"yad", "--file-selection", "--directory",
                       "--title=Select game folder", NULL};
        char *qarma[] = {"qarma", "--file-selection", "--directory",
                         "--title=Select game folder", NULL};

        execvp("zenity", zenity);
        if (errno != ENOENT) _exit(127);
        execvp("kdialog", kdialog);
        if (errno != ENOENT) _exit(127);
        execvp("yad", yad);
        if (errno != ENOENT) _exit(127);
        execvp("qarma", qarma);
        _exit(127);
    }

    if (mode == SELENE_PICKER_SAVE_FILE)
    {
        char *zenity[] = {"zenity", "--file-selection", "--save",
                          "--confirm-overwrite", NULL};
        char *kdialog[] = {"kdialog", "--getsavefilename", ".", NULL};
        char *yad[] = {"yad", "--file-selection", "--save", NULL};
        execvp("zenity", zenity);
        if (errno != ENOENT) _exit(127);
        execvp("kdialog", kdialog);
        if (errno != ENOENT) _exit(127);
        execvp("yad", yad);
        _exit(127);
    }

    char *zenity[] = {"zenity", "--file-selection", NULL};
    char *kdialog[] = {"kdialog", "--getopenfilename", ".", NULL};
    char *yad[] = {"yad", "--file-selection", NULL};
    execvp("zenity", zenity);
    if (errno != ENOENT) _exit(127);
    execvp("kdialog", kdialog);
    if (errno != ENOENT) _exit(127);
    execvp("yad", yad);
    _exit(127);
}

int SelenePlatformFilePickerOpen(SeleneFilePickerMode mode,
                                 const char *filter,
                                 const char *suggested_name)
{
    (void)filter;
    (void)suggested_name;

    if (s_child > 0 || s_pipe >= 0) return 0;

    int fds[2];
    if (pipe(fds) != 0) return 0;

    pid_t pid = fork();
    if (pid < 0)
    {
        close(fds[0]);
        close(fds[1]);
        return 0;
    }

    if (pid == 0)
    {
        if (dup2(fds[1], STDOUT_FILENO) < 0) _exit(127);
        close(fds[0]);
        close(fds[1]);
        launch_picker(mode);
        _exit(127);
    }

    close(fds[1]);

    int flags = fcntl(fds[0], F_GETFL, 0);
    if (flags >= 0) (void)fcntl(fds[0], F_SETFL, flags | O_NONBLOCK);

    s_child = pid;
    s_pipe = fds[0];
    s_used = 0;
    s_done = 0;
    s_cancelled = 0;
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
                size_t take = (size_t)n;
                if (take > sizeof(s_buffer) - 1 - s_used)
                    take = sizeof(s_buffer) - 1 - s_used;
                memcpy(s_buffer + s_used, chunk, take);
                s_used += take;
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
        {
            s_cancelled = 1;
        }
        else
        {
            s_cancelled = !WIFEXITED(status) || WEXITSTATUS(status) != 0;
        }

        s_done = 1;
        close(s_pipe);
        s_pipe = -1;
        s_child = -1;

        while (s_used &&
               (s_buffer[s_used - 1] == '\n' || s_buffer[s_used - 1] == '\r'))
        {
            --s_used;
        }

        s_buffer[s_used] = '\0';
        if (s_used == 0) s_cancelled = 1;
    }

    if (s_cancelled)
    {
        s_done = 0;
        s_cancelled = 0;
        s_used = 0;
        return -1;
    }

    if (out == NULL || size == 0 || s_used + 1 > size) return -1;

    memcpy(out, s_buffer, s_used + 1);
    s_done = 0;
    s_used = 0;
    return 1;
}

void SelenePlatformFilePickerCancel(void)
{
    if (s_child > 0)
    {
        (void)kill(s_child, SIGTERM);
        while (waitpid(s_child, NULL, 0) < 0 && errno == EINTR) {}
    }

    if (s_pipe >= 0) close(s_pipe);

    s_child = -1;
    s_pipe = -1;
    s_used = 0;
    s_done = 0;
    s_cancelled = 1;
}

int SelenePlatformFilePickerIsPending(void)
{
    return s_child > 0;
}
