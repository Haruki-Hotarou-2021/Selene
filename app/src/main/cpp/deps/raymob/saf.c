/*
 *  RayMob SAF (Storage Access Framework)
 *
 *  Bridges Lua/C VFS to Android SAF folders via com.raylib.raymob.SafFolder
 *  (field NativeLoader.safFolder — same pattern as SoftKeyboard).
 *
 *  Lua:
 *      local rm = require("raymob")
 *      rm.OpenFolder()
 *      -- after user picks: Documents:file.txt / Documents/file.txt
 */

#include "raymob.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <unistd.h>

#ifdef __ANDROID__
#include <android/log.h>
#include <jni.h>
#define RAYMOB_SAF_TAG "RaymobSAF"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO,  RAYMOB_SAF_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, RAYMOB_SAF_TAG, __VA_ARGS__)
#else
#define LOGI(...) do { fprintf(stdout, "[RaymobSAF] " __VA_ARGS__); } while (0)
#define LOGE(...) do { fprintf(stderr, "[RaymobSAF] " __VA_ARGS__); } while (0)
#endif

#define RAYMOB_SAF_MAX_MOUNTS 16
#define RAYMOB_SAF_ALIAS_MAX  64
#define RAYMOB_SAF_URI_MAX    768
#define RAYMOB_SAF_PREFS_MAX  (RAYMOB_SAF_MAX_MOUNTS * (RAYMOB_SAF_ALIAS_MAX + RAYMOB_SAF_URI_MAX + 8))

typedef struct RaymobSafMount {
    int active;
    char alias[RAYMOB_SAF_ALIAS_MAX];
    char uri[RAYMOB_SAF_URI_MAX];
} RaymobSafMount;

static RaymobSafMount g_saf_mounts[RAYMOB_SAF_MAX_MOUNTS];
static int g_saf_count = 0;

/*
 * Picker state is shared between the Android UI thread (onActivityResult ->
 * nativeOnSafFolderPicked) and the native game thread (RaymobWaitOpenFolder).
 * Keep the result flag volatile and publish the alias before the flag.
 *
 * g_saf_picker_result:
 *      0 = no result yet / no picker session
 *      1 = folder mounted successfully
 *     -1 = cancelled or failed
 */
static volatile int g_saf_picker_pending = 0;
static volatile int g_saf_picker_cancelled = 0;
static volatile int g_saf_picker_result = 0;
static char g_saf_picker_alias[RAYMOB_SAF_ALIAS_MAX];
static char g_last_opened_alias[RAYMOB_SAF_ALIAS_MAX];

/*
 * Persisted mounts can only be read after the Java NativeLoader instance
 * exists.  If the first attempt races with Activity startup, retry lazily
 * from RaymobSafPump().
 */
static int g_saf_persisted_loaded = 0;

/* ============================================================
 * Helpers
 * ============================================================ */

static void RaymobSafSanitizeAlias(const char *input, char *out, size_t outSize)
{
    size_t j = 0;

    if (out == NULL || outSize == 0)
        return;

    out[0] = '\0';
    if (input == NULL)
        return;

    for (size_t i = 0; input[i] != '\0' && j + 1 < outSize; ++i) {
        unsigned char c = (unsigned char)input[i];
        if (isalnum(c) || c == '_' || c == '-' || c == '.') {
            out[j++] = (char)c;
        } else if ((c == ' ' || c == '/') && j > 0 && out[j - 1] != '_') {
            out[j++] = '_';
        }
    }

    while (j > 0 && out[j - 1] == '_')
        j--;
    out[j] = '\0';

    if (out[0] == '\0')
        snprintf(out, outSize, "saf_folder");

    /*
     * Never let a user folder alias shadow a built-in VFS protocol
     * (internal:, external:, user:, assets:).
     */
    if (strcmp(out, "internal") == 0 ||
        strcmp(out, "external") == 0 ||
        strcmp(out, "user") == 0 ||
        strcmp(out, "assets") == 0)
    {
        size_t used = strlen(out);
        if (used + 5 < outSize)
            snprintf(out + used, outSize - used, "_saf");
    }
}

static int RaymobSafFindAliasIndex(const char *alias)
{
    if (alias == NULL || alias[0] == '\0')
        return -1;

    for (int i = 0; i < RAYMOB_SAF_MAX_MOUNTS; ++i) {
        if (g_saf_mounts[i].active && strcmp(g_saf_mounts[i].alias, alias) == 0)
            return i;
    }
    return -1;
}

static int RaymobSafFindUriIndex(const char *uri)
{
    if (uri == NULL || uri[0] == '\0')
        return -1;

    for (int i = 0; i < RAYMOB_SAF_MAX_MOUNTS; ++i) {
        if (g_saf_mounts[i].active && strcmp(g_saf_mounts[i].uri, uri) == 0)
            return i;
    }
    return -1;
}

static int RaymobSafFindFreeSlot(void)
{
    for (int i = 0; i < RAYMOB_SAF_MAX_MOUNTS; ++i) {
        if (!g_saf_mounts[i].active)
            return i;
    }
    return -1;
}

static int RaymobSafIsBuiltinProtocol(const char *filename)
{
    return
        strncmp(filename, "internal:", 9) == 0 ||
        strncmp(filename, "external:", 9) == 0 ||
        strncmp(filename, "user:", 5) == 0 ||
        strncmp(filename, "assets:", 7) == 0 ||
        strncmp(filename, "internal/", 9) == 0 ||
        strncmp(filename, "external/", 9) == 0 ||
        strncmp(filename, "user/", 5) == 0 ||
        strncmp(filename, "assets/", 7) == 0;
}

/* ============================================================
 * JNI helpers — safe attach (do not Detach if already attached)
 * ============================================================ */

#ifdef __ANDROID__

typedef struct RaymobSafJni {
    JNIEnv *env;
    int attached_here;
} RaymobSafJni;

static JNIEnv *RaymobSafJniBegin(RaymobSafJni *st)
{
    JavaVM *vm;
    JNIEnv *env = NULL;
    int status;

    st->env = NULL;
    st->attached_here = 0;

    if (GetAndroidApp() == NULL ||
        GetAndroidApp()->activity == NULL ||
        GetAndroidApp()->activity->vm == NULL)
    {
        return NULL;
    }

    vm = GetAndroidApp()->activity->vm;
    status = (*vm)->GetEnv(vm, (void **)&env, JNI_VERSION_1_6);

    if (status == JNI_OK) {
        st->env = env;
        st->attached_here = 0;
        return env;
    }

    if (status == JNI_EDETACHED) {
        if ((*vm)->AttachCurrentThread(vm, &env, NULL) != 0 || env == NULL)
            return NULL;
        st->env = env;
        st->attached_here = 1;
        return env;
    }

    return NULL;
}

static void RaymobSafJniEnd(RaymobSafJni *st)
{
    if (st->attached_here &&
        GetAndroidApp() != NULL &&
        GetAndroidApp()->activity != NULL &&
        GetAndroidApp()->activity->vm != NULL)
    {
        (*GetAndroidApp()->activity->vm)->DetachCurrentThread(
            GetAndroidApp()->activity->vm
        );
    }
    st->env = NULL;
    st->attached_here = 0;
}

static jobject RaymobSafGetInstance(JNIEnv *env)
{
    jobject loader;
    jclass loaderClass;
    jfieldID field;

    if (env == NULL)
        return NULL;

    loader = GetNativeLoaderInstance();
    if (loader == NULL)
        return NULL;

    loaderClass = (*env)->GetObjectClass(env, loader);
    if (loaderClass == NULL)
        return NULL;

    field = (*env)->GetFieldID(
        env, loaderClass, "safFolder", "Lcom/raylib/raymob/SafFolder;"
    );
    if (field == NULL) {
        (*env)->ExceptionClear(env);
        LOGE("NativeLoader.safFolder field not found");
        return NULL;
    }

    return (*env)->GetObjectField(env, loader, field);
}

static int RaymobSafCallVoid(const char *methodName)
{
    RaymobSafJni st;
    JNIEnv *env;
    jobject saf;
    jclass cls;
    jmethodID mid;

    env = RaymobSafJniBegin(&st);
    if (env == NULL)
        return 0;

    saf = RaymobSafGetInstance(env);
    if (saf == NULL) {
        LOGE("SafFolder instance missing (field safFolder on NativeLoader)");
        RaymobSafJniEnd(&st);
        return 0;
    }

    cls = (*env)->GetObjectClass(env, saf);
    mid = (*env)->GetMethodID(env, cls, methodName, "()V");
    if (mid == NULL) {
        (*env)->ExceptionClear(env);
        LOGE("SafFolder.%s() not found", methodName);
        RaymobSafJniEnd(&st);
        return 0;
    }

    (*env)->CallVoidMethod(env, saf, mid);
    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionDescribe(env);
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return 0;
    }

    RaymobSafJniEnd(&st);
    return 1;
}

static char *RaymobSafCallStringNoArg(const char *methodName)
{
    RaymobSafJni st;
    JNIEnv *env;
    jobject saf;
    jclass cls;
    jmethodID mid;
    jstring jresult;
    const char *utf;
    char *copy = NULL;

    env = RaymobSafJniBegin(&st);
    if (env == NULL)
        return NULL;

    saf = RaymobSafGetInstance(env);
    if (saf == NULL) {
        RaymobSafJniEnd(&st);
        return NULL;
    }

    cls = (*env)->GetObjectClass(env, saf);
    mid = (*env)->GetMethodID(env, cls, methodName, "()Ljava/lang/String;");
    if (mid == NULL) {
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return NULL;
    }

    jresult = (jstring)(*env)->CallObjectMethod(env, saf, mid);
    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionDescribe(env);
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return NULL;
    }

    if (jresult == NULL) {
        RaymobSafJniEnd(&st);
        return NULL;
    }

    utf = (*env)->GetStringUTFChars(env, jresult, NULL);
    if (utf != NULL) {
        copy = strdup(utf);
        (*env)->ReleaseStringUTFChars(env, jresult, utf);
    }

    RaymobSafJniEnd(&st);
    return copy;
}

static char *RaymobSafCallString1(const char *methodName, const char *arg)
{
    RaymobSafJni st;
    JNIEnv *env;
    jobject saf;
    jclass cls;
    jmethodID mid;
    jstring jarg;
    jstring jresult;
    const char *utf;
    char *copy = NULL;

    if (arg == NULL)
        return NULL;

    env = RaymobSafJniBegin(&st);
    if (env == NULL)
        return NULL;

    saf = RaymobSafGetInstance(env);
    if (saf == NULL) {
        RaymobSafJniEnd(&st);
        return NULL;
    }

    cls = (*env)->GetObjectClass(env, saf);
    mid = (*env)->GetMethodID(env, cls, methodName, "(Ljava/lang/String;)Ljava/lang/String;");
    if (mid == NULL) {
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return NULL;
    }

    jarg = (*env)->NewStringUTF(env, arg);
    jresult = (jstring)(*env)->CallObjectMethod(env, saf, mid, jarg);
    (*env)->DeleteLocalRef(env, jarg);

    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionDescribe(env);
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return NULL;
    }

    if (jresult == NULL) {
        RaymobSafJniEnd(&st);
        return NULL;
    }

    utf = (*env)->GetStringUTFChars(env, jresult, NULL);
    if (utf != NULL) {
        copy = strdup(utf);
        (*env)->ReleaseStringUTFChars(env, jresult, utf);
    }

    RaymobSafJniEnd(&st);
    return copy;
}

static int RaymobSafCallBool1(const char *methodName, const char *arg)
{
    RaymobSafJni st;
    JNIEnv *env;
    jobject saf;
    jclass cls;
    jmethodID mid;
    jstring jarg;
    jboolean ok;

    if (arg == NULL)
        return 0;

    env = RaymobSafJniBegin(&st);
    if (env == NULL)
        return 0;

    saf = RaymobSafGetInstance(env);
    if (saf == NULL) {
        RaymobSafJniEnd(&st);
        return 0;
    }

    cls = (*env)->GetObjectClass(env, saf);
    mid = (*env)->GetMethodID(env, cls, methodName, "(Ljava/lang/String;)Z");
    if (mid == NULL) {
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return 0;
    }

    jarg = (*env)->NewStringUTF(env, arg);
    ok = (*env)->CallBooleanMethod(env, saf, mid, jarg);
    (*env)->DeleteLocalRef(env, jarg);

    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionDescribe(env);
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return 0;
    }

    RaymobSafJniEnd(&st);
    return ok == JNI_TRUE;
}

static int RaymobSafCallBool2(const char *methodName, const char *a, const char *b)
{
    RaymobSafJni st;
    JNIEnv *env;
    jobject saf;
    jclass cls;
    jmethodID mid;
    jstring ja, jb;
    jboolean ok;

    if (a == NULL || b == NULL)
        return 0;

    env = RaymobSafJniBegin(&st);
    if (env == NULL)
        return 0;

    saf = RaymobSafGetInstance(env);
    if (saf == NULL) {
        RaymobSafJniEnd(&st);
        return 0;
    }

    cls = (*env)->GetObjectClass(env, saf);
    mid = (*env)->GetMethodID(env, cls, methodName, "(Ljava/lang/String;Ljava/lang/String;)Z");
    if (mid == NULL) {
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return 0;
    }

    ja = (*env)->NewStringUTF(env, a);
    jb = (*env)->NewStringUTF(env, b);
    ok = (*env)->CallBooleanMethod(env, saf, mid, ja, jb);
    (*env)->DeleteLocalRef(env, ja);
    (*env)->DeleteLocalRef(env, jb);

    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionDescribe(env);
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return 0;
    }

    RaymobSafJniEnd(&st);
    return ok == JNI_TRUE;
}

static long long RaymobSafCallLong2(const char *methodName, const char *a, const char *b)
{
    RaymobSafJni st;
    JNIEnv *env;
    jobject saf;
    jclass cls;
    jmethodID mid;
    jstring ja, jb;
    jlong value;

    if (a == NULL || b == NULL)
        return -1;

    env = RaymobSafJniBegin(&st);
    if (env == NULL)
        return -1;

    saf = RaymobSafGetInstance(env);
    if (saf == NULL) {
        RaymobSafJniEnd(&st);
        return -1;
    }

    cls = (*env)->GetObjectClass(env, saf);
    mid = (*env)->GetMethodID(env, cls, methodName, "(Ljava/lang/String;Ljava/lang/String;)J");
    if (mid == NULL) {
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return -1;
    }

    ja = (*env)->NewStringUTF(env, a);
    jb = (*env)->NewStringUTF(env, b);
    value = (*env)->CallLongMethod(env, saf, mid, ja, jb);
    (*env)->DeleteLocalRef(env, ja);
    (*env)->DeleteLocalRef(env, jb);

    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionDescribe(env);
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return -1;
    }

    RaymobSafJniEnd(&st);
    return (long long)value;
}

static unsigned char *RaymobSafCallReadFile(const char *treeUri, const char *relativePath, int *outSize)
{
    RaymobSafJni st;
    JNIEnv *env;
    jobject saf;
    jclass cls;
    jmethodID mid;
    jstring juri, jrel;
    jbyteArray arr;
    jsize len;
    unsigned char *buf;

    if (outSize)
        *outSize = 0;
    if (treeUri == NULL || relativePath == NULL)
        return NULL;

    env = RaymobSafJniBegin(&st);
    if (env == NULL)
        return NULL;

    saf = RaymobSafGetInstance(env);
    if (saf == NULL) {
        RaymobSafJniEnd(&st);
        return NULL;
    }

    cls = (*env)->GetObjectClass(env, saf);
    mid = (*env)->GetMethodID(env, cls, "readFile", "(Ljava/lang/String;Ljava/lang/String;)[B");
    if (mid == NULL) {
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return NULL;
    }

    juri = (*env)->NewStringUTF(env, treeUri);
    jrel = (*env)->NewStringUTF(env, relativePath);
    arr = (jbyteArray)(*env)->CallObjectMethod(env, saf, mid, juri, jrel);
    (*env)->DeleteLocalRef(env, juri);
    (*env)->DeleteLocalRef(env, jrel);

    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionDescribe(env);
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return NULL;
    }

    if (arr == NULL) {
        RaymobSafJniEnd(&st);
        return NULL;
    }

    len = (*env)->GetArrayLength(env, arr);
    buf = (unsigned char *)malloc((size_t)len + 1);
    if (buf == NULL) {
        RaymobSafJniEnd(&st);
        return NULL;
    }

    (*env)->GetByteArrayRegion(env, arr, 0, len, (jbyte *)buf);
    buf[len] = 0;
    if (outSize)
        *outSize = (int)len;

    RaymobSafJniEnd(&st);
    return buf;
}

static int RaymobSafCallWriteFile(const char *treeUri, const char *relativePath, const void *data, int size)
{
    RaymobSafJni st;
    JNIEnv *env;
    jobject saf;
    jclass cls;
    jmethodID mid;
    jstring juri, jrel;
    jbyteArray arr;
    jboolean ok;

    if (treeUri == NULL || relativePath == NULL || data == NULL || size < 0)
        return 0;

    env = RaymobSafJniBegin(&st);
    if (env == NULL)
        return 0;

    saf = RaymobSafGetInstance(env);
    if (saf == NULL) {
        RaymobSafJniEnd(&st);
        return 0;
    }

    cls = (*env)->GetObjectClass(env, saf);
    mid = (*env)->GetMethodID(env, cls, "writeFile", "(Ljava/lang/String;Ljava/lang/String;[B)Z");
    if (mid == NULL) {
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return 0;
    }

    arr = (*env)->NewByteArray(env, size);
    if (arr == NULL) {
        RaymobSafJniEnd(&st);
        return 0;
    }
    if (size > 0)
        (*env)->SetByteArrayRegion(env, arr, 0, size, (const jbyte *)data);

    juri = (*env)->NewStringUTF(env, treeUri);
    jrel = (*env)->NewStringUTF(env, relativePath);
    ok = (*env)->CallBooleanMethod(env, saf, mid, juri, jrel, arr);
    (*env)->DeleteLocalRef(env, juri);
    (*env)->DeleteLocalRef(env, jrel);
    (*env)->DeleteLocalRef(env, arr);

    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionDescribe(env);
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return 0;
    }

    RaymobSafJniEnd(&st);
    return ok == JNI_TRUE;
}

static char **RaymobSafCallListDirectory(const char *treeUri, const char *relativePath, int *outCount)
{
    RaymobSafJni st;
    JNIEnv *env;
    jobject saf;
    jclass cls;
    jmethodID mid;
    jstring juri, jrel;
    jobjectArray arr;
    jsize n, i;
    char **list;
    int count = 0;
    const char *rel = relativePath ? relativePath : "";

    if (outCount)
        *outCount = 0;
    if (treeUri == NULL)
        return NULL;

    env = RaymobSafJniBegin(&st);
    if (env == NULL)
        return NULL;

    saf = RaymobSafGetInstance(env);
    if (saf == NULL) {
        RaymobSafJniEnd(&st);
        return NULL;
    }

    cls = (*env)->GetObjectClass(env, saf);
    mid = (*env)->GetMethodID(
        env, cls, "listDirectory",
        "(Ljava/lang/String;Ljava/lang/String;)[Ljava/lang/String;"
    );
    if (mid == NULL) {
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return NULL;
    }

    juri = (*env)->NewStringUTF(env, treeUri);
    jrel = (*env)->NewStringUTF(env, rel);
    arr = (jobjectArray)(*env)->CallObjectMethod(env, saf, mid, juri, jrel);
    (*env)->DeleteLocalRef(env, juri);
    (*env)->DeleteLocalRef(env, jrel);

    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionDescribe(env);
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return NULL;
    }

    if (arr == NULL) {
        RaymobSafJniEnd(&st);
        return NULL;
    }

    n = (*env)->GetArrayLength(env, arr);
    list = (char **)calloc((size_t)n + 1, sizeof(char *));
    if (list == NULL) {
        RaymobSafJniEnd(&st);
        return NULL;
    }

    for (i = 0; i < n; ++i) {
        jstring js = (jstring)(*env)->GetObjectArrayElement(env, arr, i);
        const char *utf;
        if (js == NULL)
            continue;
        utf = (*env)->GetStringUTFChars(env, js, NULL);
        if (utf != NULL) {
            list[count] = strdup(utf);
            if (list[count] != NULL)
                count++;
            (*env)->ReleaseStringUTFChars(env, js, utf);
        }
        (*env)->DeleteLocalRef(env, js);
    }

    if (outCount)
        *outCount = count;

    RaymobSafJniEnd(&st);
    return list;
}

static void RaymobSafPersistAll(void)
{
    char buffer[RAYMOB_SAF_PREFS_MAX];
    size_t used = 0;
    RaymobSafJni st;
    JNIEnv *env;
    jobject saf;
    jclass cls;
    jmethodID mid;
    jstring jdata;

    buffer[0] = '\0';

    /*
     * Restore uses the LAST persisted mount as the default SAF game root,
     * so write the current default alias first and the remaining mounts
     * afterwards.
     */
    const char *defaultAlias = RaymobGetDefaultSafAlias();

    for (int pass = 0; pass < 2; ++pass) {
        for (int i = 0; i < RAYMOB_SAF_MAX_MOUNTS; ++i) {
            int written;
            int isDefault;

            if (!g_saf_mounts[i].active)
                continue;

            isDefault =
                defaultAlias != NULL &&
                defaultAlias[0] != '\0' &&
                strcmp(g_saf_mounts[i].alias, defaultAlias) == 0;

            if ((pass == 0) != isDefault)
                continue;

            written = snprintf(
                buffer + used, sizeof(buffer) - used,
                "%s\t%s\n", g_saf_mounts[i].alias, g_saf_mounts[i].uri
            );
            if (written < 0 || (size_t)written >= sizeof(buffer) - used)
                break;
            used += (size_t)written;
        }
    }

    env = RaymobSafJniBegin(&st);
    if (env == NULL)
        return;

    saf = RaymobSafGetInstance(env);
    if (saf == NULL) {
        RaymobSafJniEnd(&st);
        return;
    }

    cls = (*env)->GetObjectClass(env, saf);
    mid = (*env)->GetMethodID(env, cls, "saveMounts", "(Ljava/lang/String;)V");
    if (mid == NULL) {
        (*env)->ExceptionClear(env);
        RaymobSafJniEnd(&st);
        return;
    }

    jdata = (*env)->NewStringUTF(env, buffer);
    (*env)->CallVoidMethod(env, saf, mid, jdata);
    (*env)->DeleteLocalRef(env, jdata);

    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionDescribe(env);
        (*env)->ExceptionClear(env);
    }

    RaymobSafJniEnd(&st);
}

static int RaymobSafLoadPersisted(void)
{
    char *data;
    char *saveptr = NULL;
    char *line;

    data = RaymobSafCallStringNoArg("loadMounts");
    if (data == NULL)
        return 0;

    for (line = strtok_r(data, "\n", &saveptr);
         line != NULL;
         line = strtok_r(NULL, "\n", &saveptr))
    {
        char *tab;
        const char *alias;
        const char *uri;
        int slot;

        tab = strchr(line, '\t');
        if (tab == NULL)
            continue;
        *tab = '\0';
        alias = line;
        uri = tab + 1;
        if (alias[0] == '\0' || uri[0] == '\0')
            continue;
        if (RaymobSafFindAliasIndex(alias) >= 0)
            continue;

        slot = RaymobSafFindFreeSlot();
        if (slot < 0)
            break;

        RaymobSafSanitizeAlias(alias, g_saf_mounts[slot].alias, sizeof(g_saf_mounts[slot].alias));
        snprintf(g_saf_mounts[slot].uri, sizeof(g_saf_mounts[slot].uri), "%s", uri);
        g_saf_mounts[slot].active = 1;
        g_saf_count++;
        /* Prefer last restored as "current" alias for GetLastOpenedFolder */
        snprintf(g_last_opened_alias, sizeof(g_last_opened_alias), "%s",
                 g_saf_mounts[slot].alias);
        RaymobSetDefaultSafAlias(g_saf_mounts[slot].alias);
        LOGI("Restored SAF mount '%s'", g_saf_mounts[slot].alias);
    }

    free(data);
    return 1;
}

#else /* !__ANDROID__ */

static void RaymobSafPersistAll(void) {}
static int RaymobSafLoadPersisted(void) { return 1; }
static int RaymobSafCallVoid(const char *m) { (void)m; return 0; }
static char *RaymobSafCallStringNoArg(const char *m) { (void)m; return NULL; }
static char *RaymobSafCallString1(const char *m, const char *a) { (void)m; (void)a; return NULL; }
static int RaymobSafCallBool1(const char *m, const char *a) { (void)m; (void)a; return 0; }
static int RaymobSafCallBool2(const char *m, const char *a, const char *b) { (void)m; (void)a; (void)b; return 0; }
static long long RaymobSafCallLong2(const char *m, const char *a, const char *b) { (void)m; (void)a; (void)b; return -1; }
static unsigned char *RaymobSafCallReadFile(const char *u, const char *r, int *s)
{ (void)u; (void)r; if (s) *s = 0; return NULL; }
static int RaymobSafCallWriteFile(const char *u, const char *r, const void *d, int n)
{ (void)u; (void)r; (void)d; (void)n; return 0; }
static char **RaymobSafCallListDirectory(const char *u, const char *r, int *c)
{ (void)u; (void)r; if (c) *c = 0; return NULL; }

#endif /* __ANDROID__ */

/* ============================================================
 * Mount from URI (shared by poll + JNI callback)
 * ============================================================ */

bool RaymobSafMountFromUri(const char *uri, char *outAlias, size_t outAliasSize)
{
    char *displayName;
    char alias[RAYMOB_SAF_ALIAS_MAX];
    char unique[RAYMOB_SAF_ALIAS_MAX];
    int existingUri;
    int slot;
    int suffix;

    if (outAlias != NULL && outAliasSize > 0)
        outAlias[0] = '\0';

    if (uri == NULL || uri[0] == '\0')
        return false;

#ifdef __ANDROID__
    /*
     * Persistable permission is required to survive app restarts.  Some
     * document providers do not support it, so a failure is not fatal: the
     * folder can still be used for the current session.
     */
    if (!RaymobSafCallBool1("takePersistablePermission", uri)) {
        LOGE("takePersistablePermission failed (continuing for this session)");
    }

    /* Reuse existing mount for the same tree URI */
    existingUri = RaymobSafFindUriIndex(uri);
    if (existingUri >= 0) {
        snprintf(g_last_opened_alias, sizeof(g_last_opened_alias),
                 "%s", g_saf_mounts[existingUri].alias);

        /*
         * Re-selecting an already known folder must also make it the
         * active game root again.
         */
        RaymobSetDefaultSafAlias(g_saf_mounts[existingUri].alias);
        RaymobSafPersistAll();

        if (outAlias != NULL && outAliasSize > 0)
            snprintf(outAlias, outAliasSize, "%s", g_saf_mounts[existingUri].alias);
        LOGI("SAF URI already mounted as '%s'", g_saf_mounts[existingUri].alias);
        return true;
    }

    displayName = RaymobSafCallString1("getDisplayName", uri);
    RaymobSafSanitizeAlias(displayName ? displayName : "folder", alias, sizeof(alias));
    free(displayName);

    snprintf(unique, sizeof(unique), "%s", alias);
    suffix = 2;
    while (RaymobSafFindAliasIndex(unique) >= 0 && suffix < 1000) {
        snprintf(unique, sizeof(unique), "%s_%d", alias, suffix);
        suffix++;
    }

    slot = RaymobSafFindFreeSlot();
    if (slot < 0) {
        LOGE("No free SAF mount slots (max %d)", RAYMOB_SAF_MAX_MOUNTS);
        return false;
    }

    g_saf_mounts[slot].active = 1;
    snprintf(g_saf_mounts[slot].alias, sizeof(g_saf_mounts[slot].alias), "%s", unique);
    snprintf(g_saf_mounts[slot].uri, sizeof(g_saf_mounts[slot].uri), "%s", uri);
    g_saf_count++;

    snprintf(g_last_opened_alias, sizeof(g_last_opened_alias), "%s", unique);
    RaymobSetDefaultSafAlias(unique);
    RaymobSafPersistAll();

    if (outAlias != NULL && outAliasSize > 0)
        snprintf(outAlias, outAliasSize, "%s", unique);

    LOGI("SAF folder mounted as alias '%s'", unique);
    return true;
#else
    (void)uri;
    return false;
#endif
}

/* ============================================================
 * Public API
 * ============================================================ */

void RaymobSafInit(void)
{
    memset(g_saf_mounts, 0, sizeof(g_saf_mounts));
    g_saf_count = 0;
    g_saf_picker_pending = 0;
    g_saf_picker_cancelled = 0;
    g_saf_picker_result = 0;
    g_saf_picker_alias[0] = '\0';
    g_last_opened_alias[0] = '\0';
    g_saf_persisted_loaded = 0;

#ifdef __ANDROID__
    g_saf_persisted_loaded = RaymobSafLoadPersisted();
#endif
}

void RaymobSafShutdown(void)
{
    RaymobSafPersistAll();
    memset(g_saf_mounts, 0, sizeof(g_saf_mounts));
    g_saf_count = 0;
    g_saf_picker_pending = 0;
    g_saf_picker_cancelled = 0;
    g_saf_picker_result = 0;
    g_saf_picker_alias[0] = '\0';
    g_last_opened_alias[0] = '\0';
}

bool RaymobOpenFolder(void)
{
#ifdef __ANDROID__
    /*
     * A previous mount may already be persisted and have populated
     * g_last_opened_alias.  Clear the per-session picker state so
     * RaymobWaitOpenFolder waits for the *new* selection instead of
     * returning the old alias immediately.
     */
    g_saf_picker_alias[0] = '\0';
    g_saf_picker_result = 0;
    g_saf_picker_cancelled = 0;

    if (!RaymobSafCallVoid("openPicker")) {
        LOGE("Failed to launch SAF folder picker");
        g_saf_picker_result = -1;
        return false;
    }
    g_saf_picker_pending = 1;
    LOGI("SAF folder picker launched");
    return true;
#else
    LOGE("RaymobOpenFolder is only available on Android");
    return false;
#endif
}

bool RaymobPollOpenFolder(char *outAlias, size_t outAliasSize)
{
    char *uri;
    int ok;

    if (outAlias != NULL && outAliasSize > 0)
        outAlias[0] = '\0';

#ifdef __ANDROID__
    uri = RaymobSafCallStringNoArg("pollResult");
    if (uri == NULL)
        return false;

    g_saf_picker_pending = 0;
    ok = RaymobSafMountFromUri(uri, outAlias, outAliasSize);
    free(uri);

    if (ok) {
        if (outAlias != NULL && outAliasSize > 0) {
            snprintf(g_saf_picker_alias, sizeof(g_saf_picker_alias), "%s", outAlias);
        } else if (g_last_opened_alias[0] != '\0') {
            snprintf(g_saf_picker_alias, sizeof(g_saf_picker_alias), "%s", g_last_opened_alias);
        }
        g_saf_picker_result = 1;
    } else {
        g_saf_picker_result = -1;
    }

    return ok ? true : false;
#else
    (void)outAlias;
    (void)outAliasSize;
    return false;
#endif
}

void RaymobSafPump(void)
{
#ifdef __ANDROID__
    /*
     * Retry restoring persisted mounts if the first attempt raced with
     * Activity/NativeLoader startup.
     */
    if (!g_saf_persisted_loaded)
        g_saf_persisted_loaded = RaymobSafLoadPersisted();

    if (!g_saf_picker_pending)
        return;
    (void)RaymobPollOpenFolder(NULL, 0);
#else
    /* no-op */
#endif
}


bool RaymobIsOpenFolderPending(void)
{
    return g_saf_picker_pending != 0;
}


bool RaymobWasOpenFolderCancelled(void)
{
    return g_saf_picker_cancelled != 0;
}


/*
 * Block until the user picks a folder (or cancels / timeout).
 * Does NOT require InitWindow — sleeps on the native thread while the
 * Java UI thread delivers onActivityResult -> nativeOnSafFolderPicked.
 *
 * timeout_ms < 0 means wait forever.
 */

bool RaymobWaitOpenFolder(char *outAlias, size_t outAliasSize, int timeout_ms)
{
    if (outAlias != NULL && outAliasSize > 0)
        outAlias[0] = '\0';

#ifdef __ANDROID__
    if (!RaymobOpenFolder())
        return false;

    int waited = 0;
    const int step_ms = 50;
    struct android_app *app = GetAndroidApp();

    /*
     * Wait strategy:
     * 1) RaymobSafPump() polls Java pollResult() + JNI mount flags
     * 2) Process ONLY input events (LOOPER_ID_INPUT), never LOOPER_ID_MAIN
     *    so APP_CMD_INIT_WINDOW stays queued for raylib InitWindow.
     */
    while (timeout_ms < 0 || waited < timeout_ms) {
        RaymobSafPump();

        /*
         * The result flag is published after the alias, so reading the
         * flag first guarantees the alias is visible on the native thread.
         */
        if (g_saf_picker_result == 1) {
            const char *picked =
                g_saf_picker_alias[0] != '\0'
                    ? g_saf_picker_alias
                    : g_last_opened_alias;

            if (outAlias != NULL && outAliasSize > 0)
                snprintf(outAlias, outAliasSize, "%s", picked);
            g_saf_picker_pending = 0;
            return true;
        }

        if (g_saf_picker_result == -1 || g_saf_picker_cancelled) {
            g_saf_picker_pending = 0;
            return false;
        }

        if (app != NULL) {
            int events = 0;
            struct android_poll_source *source = NULL;
            int ident = ALooper_pollAll(step_ms, NULL, &events, (void **)&source);
            /* LOOPER_ID_INPUT == 1, LOOPER_ID_MAIN == 2 in native_app_glue.h */
            if (ident == 1 /* LOOPER_ID_INPUT */ && source != NULL)
                source->process(app, source);
            /* intentionally ignore LOOPER_ID_MAIN (app commands) */
        } else {
            usleep((useconds_t)(step_ms * 1000));
        }

        waited += step_ms;
    }

    LOGE("RaymobWaitOpenFolder timed out after %d ms", timeout_ms);
    return false;
#else
    (void)timeout_ms;
    return false;
#endif
}


const char *RaymobGetLastOpenedFolder(void)
{
    if (g_last_opened_alias[0] == '\0')
        return NULL;
    return g_last_opened_alias;
}

int RaymobGetSafMountCount(void)
{
    int count = 0;
    for (int i = 0; i < RAYMOB_SAF_MAX_MOUNTS; ++i) {
        if (g_saf_mounts[i].active)
            count++;
    }
    return count;
}

const char *RaymobGetSafMountAlias(int index)
{
    int n = 0;
    for (int i = 0; i < RAYMOB_SAF_MAX_MOUNTS; ++i) {
        if (!g_saf_mounts[i].active)
            continue;
        if (n == index)
            return g_saf_mounts[i].alias;
        n++;
    }
    return NULL;
}

const char *RaymobGetSafMountUri(const char *alias)
{
    int idx = RaymobSafFindAliasIndex(alias);
    if (idx < 0)
        return NULL;
    return g_saf_mounts[idx].uri;
}

bool RaymobIsSafAlias(const char *alias)
{
    return RaymobSafFindAliasIndex(alias) >= 0;
}

bool RaymobUnmountSaf(const char *alias)
{
    int idx = RaymobSafFindAliasIndex(alias);
    if (idx < 0)
        return false;

    g_saf_mounts[idx].active = 0;
    g_saf_mounts[idx].alias[0] = '\0';
    g_saf_mounts[idx].uri[0] = '\0';
    if (g_saf_count > 0)
        g_saf_count--;

    RaymobSafPersistAll();
    return true;
}

bool RaymobSafParsePath(
    const char *filename,
    char *outAlias,
    size_t aliasSize,
    const char **outRelative
)
{
    const char *colon;
    const char *slash;
    const char *sep;
    size_t aliasLen;
    char alias[RAYMOB_SAF_ALIAS_MAX];

    RaymobSafPump();

    if (filename == NULL || outRelative == NULL)
        return false;

    if (outAlias != NULL && aliasSize > 0)
        outAlias[0] = '\0';

    if (RaymobSafIsBuiltinProtocol(filename))
        return false;

    colon = strchr(filename, ':');
    slash = strchr(filename, '/');
    sep = NULL;
    aliasLen = 0;

    if (colon != NULL && (slash == NULL || colon < slash)) {
        sep = colon;
        aliasLen = (size_t)(colon - filename);
        *outRelative = colon + 1;
    } else if (slash != NULL && slash != filename) {
        sep = slash;
        aliasLen = (size_t)(slash - filename);
        *outRelative = slash + 1;
    } else {
        return false;
    }

    (void)sep;

    if (aliasLen == 0 || aliasLen >= RAYMOB_SAF_ALIAS_MAX)
        return false;

    memcpy(alias, filename, aliasLen);
    alias[aliasLen] = '\0';

    if (!RaymobIsSafAlias(alias))
        return false;

    if (outAlias != NULL && aliasSize > 0)
        snprintf(outAlias, aliasSize, "%s", alias);

    return true;
}

bool RaymobSafFileExists(const char *alias, const char *relativePath)
{
#ifdef __ANDROID__
    const char *uri = RaymobGetSafMountUri(alias);
    if (uri == NULL)
        return false;
    return RaymobSafCallBool2("fileExists", uri, relativePath ? relativePath : "") ? true : false;
#else
    (void)alias;
    (void)relativePath;
    return false;
#endif
}

long long RaymobSafFileStamp(const char *alias, const char *relativePath)
{
#ifdef __ANDROID__
    const char *uri = RaymobGetSafMountUri(alias);
    if (uri == NULL)
        return -1;
    return RaymobSafCallLong2("fileStamp", uri, relativePath ? relativePath : "");
#else
    (void)alias;
    (void)relativePath;
    return -1;
#endif
}

unsigned char *RaymobSafLoadFileData(const char *alias, const char *relativePath, int *dataSize)
{
#ifdef __ANDROID__
    const char *uri = RaymobGetSafMountUri(alias);
    if (uri == NULL) {
        if (dataSize) *dataSize = 0;
        return NULL;
    }
    return RaymobSafCallReadFile(uri, relativePath ? relativePath : "", dataSize);
#else
    (void)alias;
    (void)relativePath;
    if (dataSize) *dataSize = 0;
    return NULL;
#endif
}

bool RaymobSafSaveFileData(
    const char *alias,
    const char *relativePath,
    const void *data,
    int dataSize
)
{
#ifdef __ANDROID__
    const char *uri = RaymobGetSafMountUri(alias);
    if (uri == NULL)
        return false;
    return RaymobSafCallWriteFile(
        uri, relativePath ? relativePath : "", data, dataSize
    ) ? true : false;
#else
    (void)alias;
    (void)relativePath;
    (void)data;
    (void)dataSize;
    return false;
#endif
}

char **RaymobSafListDirectory(const char *alias, const char *relativePath, int *count)
{
#ifdef __ANDROID__
    const char *uri = RaymobGetSafMountUri(alias);
    if (uri == NULL) {
        if (count) *count = 0;
        return NULL;
    }
    return RaymobSafCallListDirectory(uri, relativePath ? relativePath : "", count);
#else
    (void)alias;
    (void)relativePath;
    if (count) *count = 0;
    return NULL;
#endif
}

bool RaymobSafMakeDirectory(const char *alias, const char *relativePath)
{
#ifdef __ANDROID__
    const char *uri = RaymobGetSafMountUri(alias);
    if (uri == NULL)
        return false;
    return RaymobSafCallBool2("makeDirectory", uri, relativePath ? relativePath : "") ? true : false;
#else
    (void)alias;
    (void)relativePath;
    return false;
#endif
}

bool RaymobSafDeleteFile(const char *alias, const char *relativePath)
{
#ifdef __ANDROID__
    const char *uri = RaymobGetSafMountUri(alias);
    if (uri == NULL)
        return false;
    return RaymobSafCallBool2("deleteFile", uri, relativePath ? relativePath : "") ? true : false;
#else
    (void)alias;
    (void)relativePath;
    return false;
#endif
}

/* ============================================================
 * Application restart
 * ============================================================ */

bool RaymobRestartApp(void)
{
#ifdef __ANDROID__
    /*
     * SafFolder.restartApp() schedules a relaunch through AlarmManager
     * and then kills the process.  This call may therefore not return.
     */
    return RaymobSafCallVoid("restartApp") ? true : false;
#else
    return false;
#endif
}

/* ============================================================
 * JNI callback from SafFolder.onActivityResult
 * ============================================================ */

#ifdef __ANDROID__

#define RAYMOB_JNI_EXPORT \
    JNIEXPORT __attribute__((visibility("default")))

RAYMOB_JNI_EXPORT void JNICALL
Java_com_raylib_raymob_SafFolder_nativeOnSafFolderPicked(
    JNIEnv *env,
    jobject thiz,
    jstring juri
)
{
    const char *uri;
    char alias[RAYMOB_SAF_ALIAS_MAX];

    (void)thiz;

    if (env == NULL || juri == NULL)
        return;

    uri = (*env)->GetStringUTFChars(env, juri, NULL);
    if (uri == NULL)
        return;

    g_saf_picker_cancelled = 0;
    alias[0] = '\0';

    if (RaymobSafMountFromUri(uri, alias, sizeof(alias))) {
        /*
         * Publish the alias first, then the result flag.  The native
         * wait loop reads the flag before the alias.
         */
        snprintf(g_saf_picker_alias, sizeof(g_saf_picker_alias), "%s", alias);
        g_saf_picker_pending = 0;
        g_saf_picker_result = 1;
        LOGI("nativeOnSafFolderPicked: mount OK (%s)", alias);
    } else {
        /*
         * Keep pending=1 so RaymobSafPump/pollResult can retry from Java
         * pendingResultUri (takePersistable may need a moment, etc.).
         */
        LOGE("nativeOnSafFolderPicked: mount failed; leaving poll fallback");
        g_saf_picker_pending = 1;
    }
    (*env)->ReleaseStringUTFChars(env, juri, uri);
}

RAYMOB_JNI_EXPORT void JNICALL
Java_com_raylib_raymob_SafFolder_nativeOnSafFolderCancelled(
    JNIEnv *env,
    jobject thiz
)
{
    (void)env;
    (void)thiz;
    g_saf_picker_alias[0] = '\0';
    g_saf_picker_pending = 0;
    g_saf_picker_cancelled = 1;
    g_saf_picker_result = -1;
    LOGI("SAF folder picker cancelled");
}

#endif /* __ANDROID__ */
