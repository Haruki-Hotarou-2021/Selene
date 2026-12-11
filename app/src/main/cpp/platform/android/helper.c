/*
 * Selene Android helper adapter.
 *
 * Implements the Selene Android helper bridge with a bridge owned by Selene. JNI and Activity
 * access stay encapsulated in saf.c/SeleneSafBridge.java.
 */

#include "saf.h"
#include "raylib.h"

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static char *SeleneCopyString(const char *value)
{
    if (value == NULL) return NULL;
    size_t length = strlen(value) + 1;
    char *copy = RL_MALLOC(length);
    if (copy != NULL) memcpy(copy, value, length);
    return copy;
}

char *GetCacheDir(void)
{
    return SeleneCopyString(SeleneAndroidGetCacheDir());
}

char *GetAppStoragePath(void)
{
    return SeleneCopyString(SeleneAndroidGetAppStoragePath());
}

char *GetL10NString(const char *value)
{
    if (value == NULL || value[0] == '\0') return NULL;
    return SeleneCopyString(SeleneAndroidGetLocalizedString(value));
}

static char *SeleneJoinAppPath(const char *relative)
{
    if (relative == NULL || relative[0] == '\0') return NULL;
    /* Storage helper accepts relative paths only; reject traversal and roots. */
    if (relative[0] == '/' || relative[0] == '\\') return NULL;
    if (strstr(relative, "../") != NULL || strstr(relative, "..\\") != NULL ||
        strcmp(relative, "..") == 0 || strchr(relative, ':') != NULL) return NULL;

    char *root = GetAppStoragePath();
    if (root == NULL) return NULL;
    size_t root_len = strlen(root), rel_len = strlen(relative);
    if (root_len > SIZE_MAX - rel_len - 2) {
        RL_FREE(root);
        return NULL;
    }
    char *path = RL_MALLOC(root_len + rel_len + 2);
    if (path != NULL) snprintf(path, root_len + rel_len + 2, "%s/%s", root, relative);
    RL_FREE(root);
    return path;
}

char *LoadCacheFile(const char *fileName)
{
    if (fileName == NULL || fileName[0] == '\0' || strchr(fileName, '/') != NULL ||
        strchr(fileName, '\\') != NULL || strstr(fileName, "..") != NULL) return NULL;
    char *root = GetCacheDir();
    if (root == NULL) return NULL;

    size_t root_len = strlen(root), name_len = strlen(fileName);
    char *path = RL_MALLOC(root_len + name_len + 2);
    if (path == NULL) { RL_FREE(root); return NULL; }
    snprintf(path, root_len + name_len + 2, "%s/%s", root, fileName);
    RL_FREE(root);

    FILE *file = fopen(path, "rb");
    RL_FREE(path);
    if (file == NULL) return NULL;
    if (fseek(file, 0, SEEK_END) != 0) { fclose(file); return NULL; }
    long length = ftell(file);
    if (length < 0 || fseek(file, 0, SEEK_SET) != 0) { fclose(file); return NULL; }

    char *text = RL_MALLOC((size_t)length + 1);
    if (text == NULL) { fclose(file); return NULL; }
    size_t count = fread(text, 1, (size_t)length, file);
    fclose(file);
    if (count != (size_t)length) { RL_FREE(text); return NULL; }
    text[count] = '\0';
    return text;
}

void *ReadFromAppStorage(const char *filepath, int *dataSize)
{
    if (dataSize != NULL) *dataSize = 0;
    if (dataSize == NULL) return NULL;
    char *path = SeleneJoinAppPath(filepath);
    if (path == NULL) return NULL;
    FILE *file = fopen(path, "rb");
    if (file == NULL) { RL_FREE(path); return NULL; }
    if (fseek(file, 0, SEEK_END) != 0) { fclose(file); RL_FREE(path); return NULL; }
    long length = ftell(file);
    if (length < 0 || length > 2147483647L || fseek(file, 0, SEEK_SET) != 0) {
        fclose(file); RL_FREE(path); return NULL;
    }
    unsigned char *data = NULL;
    if (length > 0) {
        data = RL_MALLOC((size_t)length);
        if (data == NULL) { fclose(file); RL_FREE(path); return NULL; }
        size_t count = fread(data, 1, (size_t)length, file);
        if (count != (size_t)length) { RL_FREE(data); data = NULL; }
        else *dataSize = (int)count;
    }
    fclose(file);
    RL_FREE(path);
    return data;
}

bool WriteToAppStorage(const char *filepath, const void *data, unsigned int dataSize)
{
    if (data == NULL && dataSize != 0) return false;
    char *path = SeleneJoinAppPath(filepath);
    if (path == NULL) return false;
    FILE *file = fopen(path, "wb");
    RL_FREE(path);
    if (file == NULL) return false;
    size_t written = dataSize > 0 ? fwrite(data, 1, dataSize, file) : 0;
    bool success = (written == dataSize);
    if (fclose(file) != 0) success = false;
    return success;
}

bool IsFileExistsInAppStorage(const char *filepath)
{
    char *path = SeleneJoinAppPath(filepath);
    if (path == NULL) return false;
    struct stat info;
    bool exists = stat(path, &info) == 0 && S_ISREG(info.st_mode);
    RL_FREE(path);
    return exists;
}

void RemoveFileInAppStorage(const char *filepath)
{
    char *path = SeleneJoinAppPath(filepath);
    if (path == NULL) return;
    (void)remove(path);
    RL_FREE(path);
}
