#include "raymob.h"

static jobject GetAndroidUI(JNIEnv *env, jobject *activityOut)
{
    jobject activity = GetNativeLoaderInstance();
    if (activityOut != NULL) *activityOut = activity;
    if (activity == NULL || env == NULL) return NULL;
    jclass cls = (*env)->GetObjectClass(env, activity);
    jfieldID field = (*env)->GetFieldID(env, cls, "androidUI", "Lcom/raylib/raymob/AndroidUI;");
    if (field == NULL) {
        if ((*env)->ExceptionCheck(env)) (*env)->ExceptionClear(env);
        return NULL;
    }
    return (*env)->GetObjectField(env, activity, field);
}

static jstring SafeString(JNIEnv *env, const char *value)
{
    return (*env)->NewStringUTF(env, value != NULL ? value : "");
}

void RaymobShowToast(const char *text, int duration, int gravity, int background, int foreground)
{
    JNIEnv *env = AttachCurrentThread();
    if (env == NULL) return;
    jobject activity = NULL, ui = GetAndroidUI(env, &activity);
    if (ui != NULL) {
        jclass cls = (*env)->GetObjectClass(env, ui);
        jmethodID method = (*env)->GetMethodID(env, cls, "showToast", "(Ljava/lang/String;IIII)V");
        if (method != NULL) {
            jstring value = SafeString(env, text);
            (*env)->CallVoidMethod(env, ui, method, value, (jint)duration,
                (jint)gravity, (jint)background, (jint)foreground);
            (*env)->DeleteLocalRef(env, value);
        }
    }
    if (activity != NULL) (*env)->DeleteLocalRef(env, activity);
    DetachCurrentThread();
}

void RaymobShowNotification(int id, const char *channelId, const char *channelName,
    const char *title, const char *text, const char *bigText, int style,
    int priority, int importance, int flags, int progress, int maxProgress)
{
    JNIEnv *env = AttachCurrentThread();
    if (env == NULL) return;
    jobject activity = NULL, ui = GetAndroidUI(env, &activity);
    if (ui != NULL) {
        jclass cls = (*env)->GetObjectClass(env, ui);
        jmethodID method = (*env)->GetMethodID(env, cls, "showNotification",
            "(ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IIIIII)V");
        if (method != NULL) {
            jstring a = SafeString(env, channelId), b = SafeString(env, channelName);
            jstring c = SafeString(env, title), d = SafeString(env, text);
            jstring e = SafeString(env, bigText);
            (*env)->CallVoidMethod(env, ui, method, (jint)id, a, b, c, d, e,
                (jint)style, (jint)priority, (jint)importance, (jint)flags,
                (jint)progress, (jint)maxProgress);
            (*env)->DeleteLocalRef(env, a); (*env)->DeleteLocalRef(env, b);
            (*env)->DeleteLocalRef(env, c); (*env)->DeleteLocalRef(env, d);
            (*env)->DeleteLocalRef(env, e);
        }
    }
    if (activity != NULL) (*env)->DeleteLocalRef(env, activity);
    DetachCurrentThread();
}

static void CallAndroidUI(const char *name, const char *signature, int value, int hasValue)
{
    JNIEnv *env = AttachCurrentThread();
    if (env == NULL) return;
    jobject activity = NULL, ui = GetAndroidUI(env, &activity);
    if (ui != NULL) {
        jclass cls = (*env)->GetObjectClass(env, ui);
        jmethodID method = (*env)->GetMethodID(env, cls, name, signature);
        if (method != NULL) {
            if (hasValue) (*env)->CallVoidMethod(env, ui, method, (jint)value);
            else (*env)->CallVoidMethod(env, ui, method);
        }
    }
    if (activity != NULL) (*env)->DeleteLocalRef(env, activity);
    DetachCurrentThread();
}

void RaymobCancelNotification(int id)
{
    CallAndroidUI("cancelNotification", "(I)V", id, 1);
}

void RaymobCancelAllNotifications(void)
{
    CallAndroidUI("cancelAllNotifications", "()V", 0, 0);
}

bool RaymobRequestNotificationPermission(void)
{
    JNIEnv *env = AttachCurrentThread();
    if (env == NULL) return false;
    jobject activity = NULL, ui = GetAndroidUI(env, &activity);
    jboolean result = JNI_FALSE;
    if (ui != NULL) {
        jclass cls = (*env)->GetObjectClass(env, ui);
        jmethodID method = (*env)->GetMethodID(env, cls, "requestNotificationPermission", "()Z");
        if (method != NULL) result = (*env)->CallBooleanMethod(env, ui, method);
    }
    if (activity != NULL) (*env)->DeleteLocalRef(env, activity);
    DetachCurrentThread();
    return result == JNI_TRUE;
}

bool RaymobHasNotificationPermission(void)
{
    JNIEnv *env = AttachCurrentThread();
    if (env == NULL) return false;
    jobject activity = NULL, ui = GetAndroidUI(env, &activity);
    jboolean result = JNI_FALSE;
    if (ui != NULL) {
        jclass cls = (*env)->GetObjectClass(env, ui);
        jmethodID method = (*env)->GetMethodID(env, cls, "hasNotificationPermission", "()Z");
        if (method != NULL) result = (*env)->CallBooleanMethod(env, ui, method);
    }
    if (activity != NULL) (*env)->DeleteLocalRef(env, activity);
    DetachCurrentThread();
    return result == JNI_TRUE;
}
