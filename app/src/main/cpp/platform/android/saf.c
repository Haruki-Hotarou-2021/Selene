#include <jni.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

static JavaVM *g_vm;
static jobject g_bridge;
JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM *vm,void *r){(void)r;g_vm=vm;return JNI_VERSION_1_6;}
JNIEXPORT void JNICALL Java_com_selene_framework_SeleneSafBridge_nativeSetBridge(JNIEnv*e,jclass c,jobject b){
 (void)c;if(g_bridge)(*e)->DeleteGlobalRef(e,g_bridge);g_bridge=b?(*e)->NewGlobalRef(e,b):NULL;(*e)->GetJavaVM(e,&g_vm);if(g_bridge){jclass k=(*e)->GetObjectClass(e,g_bridge);jmethodID m=(*e)->GetMethodID(e,k,"initialize","()V");if(m)(*e)->CallVoidMethod(e,g_bridge,m);if((*e)->ExceptionCheck(e))(*e)->ExceptionClear(e);(*e)->DeleteLocalRef(e,k);}}
static JNIEnv *env_get(int *attached){JNIEnv*e=NULL;*attached=0;if(!g_vm)return NULL;
 if((*g_vm)->GetEnv(g_vm,(void**)&e,JNI_VERSION_1_6)!=JNI_OK){if((*g_vm)->AttachCurrentThread(g_vm,&e,NULL)!=JNI_OK)return NULL;*attached=1;}return e;}
static void env_end(int a){if(a&&g_vm)(*g_vm)->DetachCurrentThread(g_vm);}
static jmethodID method(JNIEnv*e,const char*n,const char*s){if(!g_bridge)return NULL;jclass c=(*e)->GetObjectClass(e,g_bridge);if(!c)return NULL;jmethodID m=(*e)->GetMethodID(e,c,n,s);(*e)->DeleteLocalRef(e,c);return m;}
static jstring js(JNIEnv*e,const char*s){return s?(*e)->NewStringUTF(e,s):NULL;}
static int call_bool(const char*n,const char*sig,const char*a,const char*b){
 int at;JNIEnv*e=env_get(&at);if(!e||!g_bridge)return 0;jmethodID m=method(e,n,sig);jstring x=js(e,a),y=b?js(e,b):NULL;
 jboolean v=JNI_FALSE;if(m)v=b?(*e)->CallBooleanMethod(e,g_bridge,m,x,y):(*e)->CallBooleanMethod(e,g_bridge,m,x);
 if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);v=JNI_FALSE;}if(x)(*e)->DeleteLocalRef(e,x);if(y)(*e)->DeleteLocalRef(e,y);env_end(at);return v?1:0;}
int SeleneSafOpenFolder(void){
 int a;JNIEnv*e=env_get(&a);
 if(!e){return 0;}
 if(!g_bridge){env_end(a);return 0;}
 jmethodID m=method(e,"openFolderPicker","()Z");
 jboolean accepted=JNI_FALSE;
 if(m)accepted=(*e)->CallBooleanMethod(e,g_bridge,m);
 if((*e)->ExceptionCheck(e)){(*e)->ExceptionDescribe(e);(*e)->ExceptionClear(e);accepted=JNI_FALSE;}
 env_end(a);
 return accepted==JNI_TRUE;
}
int SeleneSafIsOpenFolderPending(void){int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge)return 0;jmethodID m=method(e,"isPickerPending","()Z");jboolean v=m?(*e)->CallBooleanMethod(e,g_bridge,m):0;if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);v=0;}env_end(a);return v?1:0;}
int SeleneSafWasOpenFolderCancelled(void){int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge)return 0;jmethodID m=method(e,"wasPickerCancelled","()Z");jboolean v=m?(*e)->CallBooleanMethod(e,g_bridge,m):0;if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);v=0;}env_end(a);return v?1:0;}
int SeleneSafPollOpenFolder(char*out,size_t cap){
 if(!out||!cap)return 0;int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge)return 0;
 jmethodID p=method(e,"pollFolderResult","()Ljava/lang/String;");jstring uri=p?(jstring)(*e)->CallObjectMethod(e,g_bridge,p):NULL;
 if(!uri){if((*e)->ExceptionCheck(e))(*e)->ExceptionClear(e);env_end(a);return 0;}
 jmethodID m=method(e,"mountPickedTree","(Ljava/lang/String;)Ljava/lang/String;");jstring alias=m?(jstring)(*e)->CallObjectMethod(e,g_bridge,m,uri):NULL;
 const char*t=alias?(*e)->GetStringUTFChars(e,alias,NULL):NULL;int ok=0;if(t){size_t n=strlen(t);if(n+1<=cap){memcpy(out,t,n+1);ok=1;}(*e)->ReleaseStringUTFChars(e,alias,t);}
 if(alias)(*e)->DeleteLocalRef(e,alias);(*e)->DeleteLocalRef(e,uri);if((*e)->ExceptionCheck(e))(*e)->ExceptionClear(e);env_end(a);return ok;}
int SeleneSafMountCount(void){int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge)return 0;jmethodID m=method(e,"mountCount","()I");jint n=m?(*e)->CallIntMethod(e,g_bridge,m):0;if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);n=0;}env_end(a);return n;}
int SeleneSafSetStartupGameAlias(const char *alias){
 int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge){if(e)env_end(a);return 0;}
 jmethodID m=method(e,"setStartupGameAlias","(Ljava/lang/String;)V");
 jstring value=js(e,alias?alias:"");if(m)(*e)->CallVoidMethod(e,g_bridge,m,value);
 if(value)(*e)->DeleteLocalRef(e,value);
 int ok=m!=NULL&&!(*e)->ExceptionCheck(e);if((*e)->ExceptionCheck(e))(*e)->ExceptionClear(e);
 env_end(a);return ok;
}
int SeleneSafGetStartupGameAlias(char*out,size_t cap){
 if(!out||cap==0)return 0;out[0]='\\0';int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge){if(e)env_end(a);return 0;}
 jmethodID m=method(e,"getStartupGameAlias","()Ljava/lang/String;");
 jstring value=m?(jstring)(*e)->CallObjectMethod(e,g_bridge,m):NULL;
 const char*t=value?(*e)->GetStringUTFChars(e,value,NULL):NULL;int ok=0;
 if(t){size_t n=strlen(t);if(n+1<=cap){memcpy(out,t,n+1);ok=1;}(*e)->ReleaseStringUTFChars(e,value,t);}
 if(value)(*e)->DeleteLocalRef(e,value);if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);ok=0;out[0]='\\0';}
 env_end(a);return ok;
}
int SeleneAndroidExitApplication(int clearStartupGame){
 int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge){if(e)env_end(a);return 0;}
 jmethodID m=method(e,"exitApplication","(Z)V");
 if(m)(*e)->CallVoidMethod(e,g_bridge,m,clearStartupGame?JNI_TRUE:JNI_FALSE);
 int ok=m!=NULL&&!(*e)->ExceptionCheck(e);if((*e)->ExceptionCheck(e))(*e)->ExceptionClear(e);
 env_end(a);return ok;
}
const char *SeleneSafMountAlias(int i){static char out[256];int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge)return NULL;jmethodID m=method(e,"mountAliasAt","(I)Ljava/lang/String;");jstring s=m?(jstring)(*e)->CallObjectMethod(e,g_bridge,m,(jint)i):NULL;const char*t=s?(*e)->GetStringUTFChars(e,s,NULL):NULL;if(t){snprintf(out,sizeof(out),"%s",t);(*e)->ReleaseStringUTFChars(e,s,t);}else out[0]=0;if(s)(*e)->DeleteLocalRef(e,s);if((*e)->ExceptionCheck(e))(*e)->ExceptionClear(e);env_end(a);return out[0]?out:NULL;}
const char *SeleneSafMountURI(const char*alias){static char out[4096];int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge)return NULL;jmethodID m=method(e,"mountUri","(Ljava/lang/String;)Ljava/lang/String;");jstring x=js(e,alias),s=m?(jstring)(*e)->CallObjectMethod(e,g_bridge,m,x):NULL;const char*t=s?(*e)->GetStringUTFChars(e,s,NULL):NULL;if(t){snprintf(out,sizeof(out),"%s",t);(*e)->ReleaseStringUTFChars(e,s,t);}else out[0]=0;if(x)(*e)->DeleteLocalRef(e,x);if(s)(*e)->DeleteLocalRef(e,s);if((*e)->ExceptionCheck(e))(*e)->ExceptionClear(e);env_end(a);return out[0]?out:NULL;}
int SeleneSafIsAlias(const char*a){return call_bool("isAlias","(Ljava/lang/String;)Z",a,NULL);}
int SeleneSafIsDirectory(const char*a,const char*p){return call_bool("isDirectory","(Ljava/lang/String;Ljava/lang/String;)Z",a,p);}
long SeleneSafGetFileModTime(const char*a,const char*p){
 int at;JNIEnv*e=env_get(&at);if(!e||!g_bridge)return -1;
 jmethodID m=method(e,"lastModified","(Ljava/lang/String;Ljava/lang/String;)J");
 jstring x=js(e,a),y=js(e,p);jlong v=m?(*e)->CallLongMethod(e,g_bridge,m,x,y):-1;
 if(x)(*e)->DeleteLocalRef(e,x);if(y)(*e)->DeleteLocalRef(e,y);
 if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);v=-1;}
 env_end(at);return (long)v;
}
int SeleneSafUnmount(const char*a){return call_bool("unmount","(Ljava/lang/String;)Z",a,NULL);}
int SeleneSafFileExists(const char*a,const char*p){return call_bool("fileExists","(Ljava/lang/String;Ljava/lang/String;)Z",a,p);}
int SeleneSafMakeDirectory(const char*a,const char*p){return call_bool("makeDirectory","(Ljava/lang/String;Ljava/lang/String;)Z",a,p);}
int SeleneSafDeleteFile(const char*a,const char*p){return call_bool("deleteFile","(Ljava/lang/String;Ljava/lang/String;)Z",a,p);}
unsigned char *SeleneSafLoadFileData(const char*a,const char*p,int*nout){
 if(nout)*nout=0;int at;JNIEnv*e=env_get(&at);if(!e||!g_bridge)return NULL;jmethodID m=method(e,"readFile","(Ljava/lang/String;Ljava/lang/String;)[B");jstring x=js(e,a),y=js(e,p);jbyteArray b=m?(jbyteArray)(*e)->CallObjectMethod(e,g_bridge,m,x,y):NULL;unsigned char*out=NULL;
 if(b){jsize n=(*e)->GetArrayLength(e,b);out=(unsigned char*)malloc((size_t)n+1);if(out){(*e)->GetByteArrayRegion(e,b,0,n,(jbyte*)out);out[n]=0;if(nout)*nout=n;}(*e)->DeleteLocalRef(e,b);}
 if(x)(*e)->DeleteLocalRef(e,x);if(y)(*e)->DeleteLocalRef(e,y);if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);free(out);out=NULL;if(nout)*nout=0;}env_end(at);return out;}
int SeleneSafSaveFileData(const char*a,const char*p,const void*d,int n){
 if(n<0||(!d&&n))return 0;int at;JNIEnv*e=env_get(&at);if(!e||!g_bridge)return 0;jmethodID m=method(e,"writeFile","(Ljava/lang/String;Ljava/lang/String;[B)Z");jstring x=js(e,a),y=js(e,p);jbyteArray b=(*e)->NewByteArray(e,n);if(b&&n)(*e)->SetByteArrayRegion(e,b,0,n,(const jbyte*)d);jboolean v=m&&b?(*e)->CallBooleanMethod(e,g_bridge,m,x,y,b):JNI_FALSE;
 if(x)(*e)->DeleteLocalRef(e,x);if(y)(*e)->DeleteLocalRef(e,y);if(b)(*e)->DeleteLocalRef(e,b);if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);v=JNI_FALSE;}env_end(at);return v?1:0;}
char **SeleneSafListDirectory(const char*a,const char*p,int*count){
 if(count)*count=0;int at;JNIEnv*e=env_get(&at);if(!e||!g_bridge)return NULL;jmethodID m=method(e,"listDirectory","(Ljava/lang/String;Ljava/lang/String;)[Ljava/lang/String;");jstring x=js(e,a),y=js(e,p);jobjectArray ar=m?(jobjectArray)(*e)->CallObjectMethod(e,g_bridge,m,x,y):NULL;char**out=NULL;
 if(ar){jsize n=(*e)->GetArrayLength(e,ar);out=(char**)calloc((size_t)n+1,sizeof(char*));if(out){for(jsize i=0;i<n;i++){jstring s=(jstring)(*e)->GetObjectArrayElement(e,ar,i);const char*t=s?(*e)->GetStringUTFChars(e,s,NULL):NULL;if(t)out[i]=strdup(t);if(t)(*e)->ReleaseStringUTFChars(e,s,t);if(s)(*e)->DeleteLocalRef(e,s);if(!out[i]){for(jsize j=0;j<i;j++)free(out[j]);free(out);out=NULL;break;}}if(out&&count)*count=n;}(*e)->DeleteLocalRef(e,ar);}
 if(x)(*e)->DeleteLocalRef(e,x);if(y)(*e)->DeleteLocalRef(e,y);if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);out=NULL;if(count)*count=0;}env_end(at);return out;}
void SeleneSafFreeDirectoryList(char**v,int n){if(v){for(int i=0;i<n;i++)free(v[i]);free(v);}}

int SeleneSafOpenFilePicker(const char*mime){int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge)return 0;jmethodID m=method(e,"openFilePicker","(Ljava/lang/String;)V");jstring x=js(e,mime);if(m)(*e)->CallVoidMethod(e,g_bridge,m,x);if(x)(*e)->DeleteLocalRef(e,x);int ok=m!=NULL;if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);ok=0;}env_end(a);return ok;}
int SeleneSafOpenSavePicker(const char*mime,const char*name){int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge)return 0;jmethodID m=method(e,"openSavePicker","(Ljava/lang/String;Ljava/lang/String;)V");jstring x=js(e,mime),y=js(e,name);if(m)(*e)->CallVoidMethod(e,g_bridge,m,x,y);if(x)(*e)->DeleteLocalRef(e,x);if(y)(*e)->DeleteLocalRef(e,y);int ok=m!=NULL;if((*e)->ExceptionCheck(e)){(*e)->ExceptionClear(e);ok=0;}env_end(a);return ok;}
int SeleneSafPollFile(char*out,size_t cap){if(!out||!cap)return 0;int a;JNIEnv*e=env_get(&a);if(!e||!g_bridge)return 0;jmethodID m=method(e,"pollFileResult","()Ljava/lang/String;");jstring s=m?(jstring)(*e)->CallObjectMethod(e,g_bridge,m):NULL;const char*t=s?(*e)->GetStringUTFChars(e,s,NULL):NULL;int ok=0;if(t){size_t n=strlen(t);if(n+1<=cap){memcpy(out,t,n+1);ok=1;}(*e)->ReleaseStringUTFChars(e,s,t);}if(s)(*e)->DeleteLocalRef(e,s);if((*e)->ExceptionCheck(e))(*e)->ExceptionClear(e);env_end(a);return ok;}

/* Android service bridge shared by Selene platform adapters. */
int SeleneAndroidVibrate(unsigned long long milliseconds, float intensity, int use_effect)
{
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return 0;
    }

    jmethodID vibrate = method(env, "vibrate",
        "(JFZ)V");
    if (vibrate == NULL) {
        if ((*env)->ExceptionCheck(env)) (*env)->ExceptionClear(env);
        env_end(attached);
        return 0;
    }

    jboolean result = JNI_FALSE;
    (*env)->CallVoidMethod(env, g_bridge, vibrate,
        (jlong)milliseconds, (jfloat)intensity,
        use_effect ? JNI_TRUE : JNI_FALSE);
    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionClear(env);
    } else {
        result = JNI_TRUE;
    }

    env_end(attached);
    return result == JNI_TRUE;
}

/* Display operations are routed through the Selene-owned Java bridge. */
static int SeleneAndroidCallDisplay(const char *name, const char *signature,
                                    int value, int has_value, int returns_int)
{
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return -1;
    }

    jmethodID call = method(env, name, signature);
    jint result = call != NULL ? 0 : -1;
    if (call != NULL) {
        if (returns_int) result = (*env)->CallIntMethod(env, g_bridge, call);
        else if (has_value) (*env)->CallVoidMethod(env, g_bridge, call, (jint)value);
        else (*env)->CallVoidMethod(env, g_bridge, call);
    }
    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionClear(env);
        result = -1;
    }
    env_end(attached);
    return result;
}

int SeleneAndroidKeepScreenOn(int enabled)
{
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return 0;
    }
    jmethodID call = method(env, "keepScreenOn", "(Z)V");
    if (call != NULL) (*env)->CallVoidMethod(env, g_bridge, call,
        enabled ? JNI_TRUE : JNI_FALSE);
    int ok = call != NULL && !(*env)->ExceptionCheck(env);
    if ((*env)->ExceptionCheck(env)) (*env)->ExceptionClear(env);
    env_end(attached);
    return ok;
}

int SeleneAndroidGetScreenOrientation(void)
{
    return SeleneAndroidCallDisplay("getScreenOrientation", "()I", 0, 0, 1);
}

int SeleneAndroidGetRequestedScreenOrientation(void)
{
    return SeleneAndroidCallDisplay("getRequestedScreenOrientation", "()I", 0, 0, 1);
}

int SeleneAndroidSetScreenOrientation(int orientation)
{
    return SeleneAndroidCallDisplay("setScreenOrientation", "(I)V",
                                    orientation, 1, 0) == 0 ? 1 : 0;
}

/* Soft keyboard services exposed by the Selene-owned Android bridge. */
static int SeleneAndroidSoftKeyInt(const char *name, const char *signature,
                                   int return_char)
{
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return 0;
    }
    jmethodID call = method(env, name, signature);
    jint value = 0;
    if (call != NULL) {
        value = return_char
            ? (jint)(*env)->CallCharMethod(env, g_bridge, call)
            : (*env)->CallIntMethod(env, g_bridge, call);
    }
    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionClear(env);
        value = 0;
    }
    env_end(attached);
    return (int)value;
}

static int SeleneAndroidSoftKeyVoid(const char *name, const char *signature,
                                    jobject argument)
{
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return 0;
    }
    jmethodID call = method(env, name, signature);
    if (call != NULL) {
        if (argument != NULL) (*env)->CallVoidMethod(env, g_bridge, call, argument);
        else (*env)->CallVoidMethod(env, g_bridge, call);
    }
    int ok = call != NULL && !(*env)->ExceptionCheck(env);
    if ((*env)->ExceptionCheck(env)) (*env)->ExceptionClear(env);
    env_end(attached);
    return ok;
}

int SeleneAndroidShowSoftKeyboard(void)
{
    return SeleneAndroidSoftKeyVoid("showSoftKeyboard", "()V", NULL);
}
int SeleneAndroidHideSoftKeyboard(void)
{
    return SeleneAndroidSoftKeyVoid("hideSoftKeyboard", "()V", NULL);
}
int SeleneAndroidGetLastSoftKeyCode(void)
{
    return SeleneAndroidSoftKeyInt("getLastSoftKeyCode", "()I", 0);
}
int SeleneAndroidGetLastSoftKeyLabel(void)
{
    return SeleneAndroidSoftKeyInt("getLastSoftKeyLabel", "()C", 1);
}
int SeleneAndroidGetLastSoftKeyUnicode(void)
{
    return SeleneAndroidSoftKeyInt("getLastSoftKeyUnicode", "()I", 0);
}
int SeleneAndroidClearLastSoftKey(void)
{
    return SeleneAndroidSoftKeyVoid("clearLastSoftKey", "()V", NULL);
}


/* Android notification/UI service bridge. */
static int SeleneAndroidCallVoidString(const char *name, const char *value)
{
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return 0;
    }

    jmethodID call = method(env, name, "(Ljava/lang/String;)V");
    jstring text = js(env, value);
    if (call != NULL) (*env)->CallVoidMethod(env, g_bridge, call, text);
    int ok = call != NULL && !(*env)->ExceptionCheck(env);
    if ((*env)->ExceptionCheck(env)) (*env)->ExceptionClear(env);
    if (text != NULL) (*env)->DeleteLocalRef(env, text);
    env_end(attached);
    return ok;
}

static int SeleneAndroidCallVoidStringInts(const char *name, const char *value,
                                           int a, int b, int c, int d)
{
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return 0;
    }

    jmethodID call = method(env, name, "(Ljava/lang/String;IIII)V");
    jstring text = js(env, value);
    if (call != NULL) (*env)->CallVoidMethod(env, g_bridge, call, text,
        (jint)a, (jint)b, (jint)c, (jint)d);
    int ok = call != NULL && !(*env)->ExceptionCheck(env);
    if ((*env)->ExceptionCheck(env)) (*env)->ExceptionClear(env);
    if (text != NULL) (*env)->DeleteLocalRef(env, text);
    env_end(attached);
    return ok;
}

static int SeleneAndroidCallVoidInt(const char *name, int value)
{
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return 0;
    }

    jmethodID call = method(env, name, "(I)V");
    if (call != NULL) (*env)->CallVoidMethod(env, g_bridge, call, (jint)value);
    int ok = call != NULL && !(*env)->ExceptionCheck(env);
    if ((*env)->ExceptionCheck(env)) (*env)->ExceptionClear(env);
    env_end(attached);
    return ok;
}

static int SeleneAndroidCallVoid(const char *name)
{
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return 0;
    }

    jmethodID call = method(env, name, "()V");
    if (call != NULL) (*env)->CallVoidMethod(env, g_bridge, call);
    int ok = call != NULL && !(*env)->ExceptionCheck(env);
    if ((*env)->ExceptionCheck(env)) (*env)->ExceptionClear(env);
    env_end(attached);
    return ok;
}

static int SeleneAndroidCallBool(const char *name)
{
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return 0;
    }

    jmethodID call = method(env, name, "()Z");
    jboolean result = call != NULL
        ? (*env)->CallBooleanMethod(env, g_bridge, call) : JNI_FALSE;
    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionClear(env);
        result = JNI_FALSE;
    }
    env_end(attached);
    return result == JNI_TRUE;
}

static const char *SeleneAndroidCallString(const char *name)
{
    static char result[2048];
    result[0] = '\0';

    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return result;
    }

    jmethodID call = method(env, name, "()Ljava/lang/String;");
    jstring value = call != NULL
        ? (jstring)(*env)->CallObjectMethod(env, g_bridge, call) : NULL;
    const char *utf = value != NULL
        ? (*env)->GetStringUTFChars(env, value, NULL) : NULL;
    if (utf != NULL) {
        snprintf(result, sizeof(result), "%s", utf);
        (*env)->ReleaseStringUTFChars(env, value, utf);
    }
    if (value != NULL) (*env)->DeleteLocalRef(env, value);
    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionClear(env);
        result[0] = '\0';
    }
    env_end(attached);
    return result;
}

int SeleneAndroidShowToast(const char *text, int duration, int gravity,
                           int background, int foreground)
{
    return SeleneAndroidCallVoidStringInts("showToast", text,
        duration, gravity, background, foreground);
}

int SeleneAndroidShowNotificationJson(const char *json)
{
    return SeleneAndroidCallVoidString("showNotificationJson", json);
}

int SeleneAndroidCancelNotification(int id)
{
    return SeleneAndroidCallVoidInt("cancelNotification", id);
}

int SeleneAndroidCancelAllNotifications(void)
{
    return SeleneAndroidCallVoid("cancelAllNotifications");
}

int SeleneAndroidRequestNotificationPermission(void)
{
    return SeleneAndroidCallBool("requestNotificationPermission");
}

int SeleneAndroidHasNotificationPermission(void)
{
    return SeleneAndroidCallBool("hasNotificationPermission");
}

const char *SeleneAndroidConsumeNotificationAction(void)
{
    return SeleneAndroidCallString("consumeNotificationAction");
}

const char *SeleneAndroidConsumeNotificationReply(void)
{
    return SeleneAndroidCallString("consumeNotificationReply");
}


/* App paths and localization used by the Selene Android helper adapter. */
static const char *SeleneAndroidGetBridgeString(const char *name,
                                               const char *signature,
                                               const char *argument)
{
    static char result[4096];
    result[0] = '\0';
    int attached = 0;
    JNIEnv *env = env_get(&attached);
    if (env == NULL || g_bridge == NULL) {
        if (env != NULL) env_end(attached);
        return result;
    }

    jmethodID call = method(env, name, signature);
    jstring arg = argument != NULL ? js(env, argument) : NULL;
    jstring value = NULL;
    if (call != NULL) {
        value = (jstring)(argument != NULL
            ? (*env)->CallObjectMethod(env, g_bridge, call, arg)
            : (*env)->CallObjectMethod(env, g_bridge, call));
    }

    const char *utf = value != NULL ? (*env)->GetStringUTFChars(env, value, NULL) : NULL;
    if (utf != NULL) {
        snprintf(result, sizeof(result), "%s", utf);
        (*env)->ReleaseStringUTFChars(env, value, utf);
    }
    if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionClear(env);
        result[0] = '\0';
    }
    if (arg != NULL) (*env)->DeleteLocalRef(env, arg);
    if (value != NULL) (*env)->DeleteLocalRef(env, value);
    env_end(attached);
    return result;
}

const char *SeleneAndroidGetCacheDir(void)
{
    return SeleneAndroidGetBridgeString("getCacheDirPath", "()Ljava/lang/String;", NULL);
}

const char *SeleneAndroidGetAppStoragePath(void)
{
    return SeleneAndroidGetBridgeString("getAppStoragePath", "()Ljava/lang/String;", NULL);
}

const char *SeleneAndroidGetLocalizedString(const char *name)
{
    return SeleneAndroidGetBridgeString("getLocalizedString",
        "(Ljava/lang/String;)Ljava/lang/String;", name);
}


/* Paths needed by the Android PhysicsFS adapter, obtained through Selene's
 * bridge instead of android_app/NativeActivity internals. */
const char *SeleneAndroidGetInternalDataPath(void)
{
    return SeleneAndroidGetBridgeString("getInternalDataPath", "()Ljava/lang/String;", NULL);
}

const char *SeleneAndroidGetExternalDataPath(void)
{
    return SeleneAndroidGetBridgeString("getExternalDataPath", "()Ljava/lang/String;", NULL);
}

const char *SeleneAndroidGetPackageCodePath(void)
{
    return SeleneAndroidGetBridgeString("getPackageCodePath", "()Ljava/lang/String;", NULL);
}
