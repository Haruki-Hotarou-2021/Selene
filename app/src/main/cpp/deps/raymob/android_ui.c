#include "raymob.h"
#include <string.h>

static jobject GetAndroidUI(JNIEnv *env, jobject *activityOut)
{
    jobject activity=GetNativeLoaderInstance();
    if(activityOut!=NULL)*activityOut=activity;
    if(activity==NULL||env==NULL)return NULL;
    jclass cls=(*env)->GetObjectClass(env,activity);
    jfieldID field=(*env)->GetFieldID(env,cls,"androidUI","Lcom/raylib/raymob/AndroidUI;");
    if(field==NULL){if((*env)->ExceptionCheck(env))(*env)->ExceptionClear(env);return NULL;}
    return (*env)->GetObjectField(env,activity,field);
}
static jstring SafeString(JNIEnv *env,const char *v){return (*env)->NewStringUTF(env,v?v:"");}
void RaymobShowToast(const char *text,int duration,int gravity,int background,int foreground)
{
    JNIEnv *env=AttachCurrentThread();if(!env)return;
    jobject activity=NULL,ui=GetAndroidUI(env,&activity);
    if(ui){jclass c=(*env)->GetObjectClass(env,ui);jmethodID m=(*env)->GetMethodID(env,c,"showToast","(Ljava/lang/String;IIII)V");
        if(m){jstring s=SafeString(env,text);(*env)->CallVoidMethod(env,ui,m,s,(jint)duration,(jint)gravity,(jint)background,(jint)foreground);(*env)->DeleteLocalRef(env,s);}}
    if(activity)(*env)->DeleteLocalRef(env,activity);DetachCurrentThread();
}
void RaymobShowNotificationJson(const char *json)
{
    JNIEnv *env=AttachCurrentThread();if(!env)return;
    jobject activity=NULL,ui=GetAndroidUI(env,&activity);
    if(ui){jclass c=(*env)->GetObjectClass(env,ui);jmethodID m=(*env)->GetMethodID(env,c,"showNotificationJson","(Ljava/lang/String;)V");
        if(m){jstring s=SafeString(env,json);(*env)->CallVoidMethod(env,ui,m,s);(*env)->DeleteLocalRef(env,s);}}
    if(activity)(*env)->DeleteLocalRef(env,activity);DetachCurrentThread();
}
static void CallAndroidUI(const char *name,const char *sig,int value,int hasValue)
{
    JNIEnv *env=AttachCurrentThread();if(!env)return;
    jobject activity=NULL,ui=GetAndroidUI(env,&activity);
    if(ui){jclass c=(*env)->GetObjectClass(env,ui);jmethodID m=(*env)->GetMethodID(env,c,name,sig);
        if(m){if(hasValue)(*env)->CallVoidMethod(env,ui,m,(jint)value);else (*env)->CallVoidMethod(env,ui,m);}}
    if(activity)(*env)->DeleteLocalRef(env,activity);DetachCurrentThread();
}
void RaymobCancelNotification(int id){CallAndroidUI("cancelNotification","(I)V",id,1);}
void RaymobCancelAllNotifications(void){CallAndroidUI("cancelAllNotifications","()V",0,0);}
bool RaymobRequestNotificationPermission(void)
{
    JNIEnv *env=AttachCurrentThread();if(!env)return false;
    jobject activity=NULL,ui=GetAndroidUI(env,&activity);jboolean r=JNI_FALSE;
    if(ui){jclass c=(*env)->GetObjectClass(env,ui);jmethodID m=(*env)->GetMethodID(env,c,"requestNotificationPermission","()Z");if(m)r=(*env)->CallBooleanMethod(env,ui,m);}
    if(activity)(*env)->DeleteLocalRef(env,activity);DetachCurrentThread();return r==JNI_TRUE;
}
bool RaymobHasNotificationPermission(void)
{
    JNIEnv *env=AttachCurrentThread();if(!env)return false;
    jobject activity=NULL,ui=GetAndroidUI(env,&activity);jboolean r=JNI_FALSE;
    if(ui){jclass c=(*env)->GetObjectClass(env,ui);jmethodID m=(*env)->GetMethodID(env,c,"hasNotificationPermission","()Z");if(m)r=(*env)->CallBooleanMethod(env,ui,m);}
    if(activity)(*env)->DeleteLocalRef(env,activity);DetachCurrentThread();return r==JNI_TRUE;
}
const char *RaymobGetNotificationAction(void)
{
    static char result[512];result[0]='\\0';
    JNIEnv *env=AttachCurrentThread();if(!env)return result;
    jobject activity=NULL,ui=GetAndroidUI(env,&activity);
    if(ui){jclass c=(*env)->GetObjectClass(env,ui);jmethodID m=(*env)->GetMethodID(env,c,"consumeNotificationAction","()Ljava/lang/String;");
        if(m){jstring s=(jstring)(*env)->CallObjectMethod(env,ui,m);if(s){const char *p=(*env)->GetStringUTFChars(env,s,NULL);if(p){strncpy(result,p,sizeof(result)-1);result[sizeof(result)-1]='\\0';(*env)->ReleaseStringUTFChars(env,s,p);}(*env)->DeleteLocalRef(env,s);}}}
    if(activity)(*env)->DeleteLocalRef(env,activity);DetachCurrentThread();return result;
}

const char *RaymobGetNotificationReply(void)
{
    static char result[2048];result[0]='\\0';
    JNIEnv *env=AttachCurrentThread();if(!env)return result;
    jobject activity=NULL,ui=GetAndroidUI(env,&activity);
    if(ui){jclass c=(*env)->GetObjectClass(env,ui);jmethodID m=(*env)->GetMethodID(env,c,"consumeNotificationReply","()Ljava/lang/String;");
        if(m){jstring s=(jstring)(*env)->CallObjectMethod(env,ui,m);if(s){const char *p=(*env)->GetStringUTFChars(env,s,NULL);if(p){strncpy(result,p,sizeof(result)-1);result[sizeof(result)-1]='\\0';(*env)->ReleaseStringUTFChars(env,s,p);}(*env)->DeleteLocalRef(env,s);}}}
    if(activity)(*env)->DeleteLocalRef(env,activity);DetachCurrentThread();return result;
}
