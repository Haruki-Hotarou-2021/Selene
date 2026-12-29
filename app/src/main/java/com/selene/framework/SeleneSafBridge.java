package com.selene.framework;
import android.app.Activity;
import android.content.*;
import android.database.Cursor;
import android.net.Uri;
import android.provider.DocumentsContract;
import android.util.Base64;
import android.view.View;
import java.io.*;
import java.util.*;

/** Selene-owned SAF implementation; independent of legacy platform glue's SafFolder. */
public final class SeleneSafBridge {
  private static final int REQUEST_TREE=0x53454C54, REQUEST_FILE=0x53454C46, REQUEST_SAVE=0x53454C47;
  private static final String PREFS="selene_saf_v1", KEY="mounts", KEY_STARTUP_GAME="startup_game";
  private final Activity activity;
  private final LinkedHashMap<String,String> mounts=new LinkedHashMap<>();
  private String pendingUri,pendingFileUri;
  private volatile boolean pending,cancelled;
  private boolean restored;
  public SeleneSafBridge(Activity a){activity=a;}
  public synchronized void initialize(){if(!restored){restore();restored=true;}}
  public static native void nativeSetBridge(SeleneSafBridge bridge);
  public void openFilePicker(String mime){launchPicker(REQUEST_FILE,mime,null);}
  public void openSavePicker(String mime,String name){launchPicker(REQUEST_SAVE,mime,name);}
  private void launchPicker(int request,String mime,String name){
    if(pending)return;pending=true;cancelled=false;pendingUri=null;pendingFileUri=null;
    activity.runOnUiThread(()->{try{Intent i;
      if(request==REQUEST_FILE){i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.addCategory(Intent.CATEGORY_OPENABLE);i.setType(mime==null||mime.isEmpty()?"*/*":mime);}
      else{i=new Intent(Intent.ACTION_CREATE_DOCUMENT);i.addCategory(Intent.CATEGORY_OPENABLE);i.setType(mime==null||mime.isEmpty()?"application/octet-stream":mime);if(name!=null&&!name.isEmpty())i.putExtra(Intent.EXTRA_TITLE,name);}
      i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION|Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION);activity.startActivityForResult(i,request);
    }catch(Exception e){pending=false;cancelled=true;}});
  }
  public boolean openFolderPicker(){
    if(activity==null||activity.isFinishing()||activity.isDestroyed())return false;
    synchronized(this){
      if(pending)return false;
      pending=true;cancelled=false;pendingUri=null;
    }
    try {
      activity.runOnUiThread(()->{
        try {
          if(activity.isFinishing()||activity.isDestroyed())throw new IllegalStateException("Activity is not available");
          Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE);
          i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION|
            Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION|Intent.FLAG_GRANT_PREFIX_URI_PERMISSION);
          activity.startActivityForResult(i,REQUEST_TREE);
        } catch(Exception e) {
          synchronized(this){pending=false;cancelled=true;}
          android.util.Log.e("SeleneSAF","Unable to launch ACTION_OPEN_DOCUMENT_TREE",e);
        }
      });
      return true;
    } catch(Exception e) {
      synchronized(this){pending=false;cancelled=true;}
      android.util.Log.e("SeleneSAF","Unable to schedule folder picker",e);
      return false;
    }
  }
  public void onActivityResult(int code,int result,Intent data){
    if(code!=REQUEST_TREE&&code!=REQUEST_FILE&&code!=REQUEST_SAVE)return;
    if(result!=Activity.RESULT_OK||data==null||data.getData()==null){pending=false;cancelled=true;return;}
    Uri uri=data.getData();int flags=data.getFlags()&(Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION);
    try{activity.getContentResolver().takePersistableUriPermission(uri,flags);if(code==REQUEST_TREE)pendingUri=uri.toString();else pendingFileUri=uri.toString();pending=false;cancelled=false;}
    catch(Exception e){pending=false;cancelled=true;}
  }
  public String pollFolderResult(){String s=pendingUri;pendingUri=null;return s;}
  public String pollFileResult(){String s=pendingFileUri;pendingFileUri=null;return s;}
  public boolean isPickerPending(){return pending;}
  public boolean wasPickerCancelled(){return cancelled;}
  public synchronized String mountPickedTree(String uri){
    if(uri==null||uri.isEmpty())return null;String base=sanitize(displayName(uri)),alias=base;int n=2;
    while(mounts.containsKey(alias)&&!uri.equals(mounts.get(alias)))alias=base+(n++);
    mounts.put(alias,uri);persist();return alias;
  }
  /** Persists only the explicitly selected game, independently of SAF grants. */
  public synchronized void setStartupGameAlias(String alias){
    String value=alias==null?"":alias.trim();
    if(!value.isEmpty()&&!mounts.containsKey(value))return;
    activity.getSharedPreferences(PREFS,Context.MODE_PRIVATE).edit()
      .putString(KEY_STARTUP_GAME,value).commit();
  }
  public synchronized String getStartupGameAlias(){
    return activity.getSharedPreferences(PREFS,Context.MODE_PRIVATE)
      .getString(KEY_STARTUP_GAME,"");
  }
  /**
   * Request a normal Activity finish after the native Lua frame has unwound.
   * Do not use finishAndRemoveTask(): NativeActivity owns a native render
   * thread and removing its task while Lua is still unwinding can race
   * onDestroy() against the native loop, leaving a black, stuck task.
   */
  public void exitApplication(boolean clearStartupGame){
    if(clearStartupGame)setStartupGameAlias("");
    final Activity target=activity;
    target.runOnUiThread(()->{
      Runnable finish=()->{
        if(target.isFinishing()||target.isDestroyed())return;
        try{target.finish();}
        catch(Exception e){android.util.Log.e("SeleneLifecycle","Unable to finish Activity",e);}
      };
      View decor=target.getWindow()!=null?target.getWindow().getDecorView():null;
      if(decor!=null)decor.postDelayed(finish,250);
      else new android.os.Handler(android.os.Looper.getMainLooper()).postDelayed(finish,250);
    });
  }
  public synchronized boolean mount(String alias,String uri){
    if(alias==null||uri==null||alias.isEmpty()||uri.isEmpty())return false;
    try{activity.getContentResolver().takePersistableUriPermission(Uri.parse(uri),Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION);}
    catch(Exception e){return false;}mounts.put(sanitize(alias),uri);persist();return true;
  }
  public synchronized boolean unmount(String alias){
    String uri=mounts.remove(alias);if(uri==null)return false;
    try{activity.getContentResolver().releasePersistableUriPermission(Uri.parse(uri),Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION);}catch(Exception ignored){}
    persist();return true;
  }
  public synchronized int mountCount(){return mounts.size();}
  public synchronized String mountAliasAt(int i){return i<0||i>=mounts.size()?null:new ArrayList<>(mounts.keySet()).get(i);}
  public synchronized String mountUri(String a){return mounts.get(a);}
  public synchronized boolean isAlias(String a){return mounts.containsKey(a);}
  public boolean fileExists(String a,String p){try{return resolve(a,p)!=null;}catch(Exception e){return false;}}
  public long lastModified(String a,String p){
    try{Uri u=resolve(a,p);if(u==null)return -1L;
      Cursor c=activity.getContentResolver().query(u,new String[]{DocumentsContract.Document.COLUMN_LAST_MODIFIED},null,null,null);
      if(c==null)return -1L;try{return c.moveToFirst()?c.getLong(0):-1L;}finally{c.close();}
    }catch(Exception e){return -1L;}
  }
  public boolean isDirectory(String a,String p){try{Uri u=resolve(a,p);if(u==null)return false;Cursor c=activity.getContentResolver().query(u,new String[]{DocumentsContract.Document.COLUMN_MIME_TYPE},null,null,null);if(c==null)return false;try{return c.moveToFirst()&&DocumentsContract.Document.MIME_TYPE_DIR.equals(c.getString(0));}finally{c.close();}}catch(Exception e){return false;}}
  public byte[] readFile(String a,String p){
    try{Uri u=resolve(a,p);if(u==null)return null;InputStream in=activity.getContentResolver().openInputStream(u);if(in==null)return null;
      try{ByteArrayOutputStream out=new ByteArrayOutputStream();byte[] b=new byte[8192];int n;while((n=in.read(b))!=-1)out.write(b,0,n);return out.toByteArray();}finally{in.close();}
    }catch(Exception e){return null;}
  }
  public boolean writeFile(String a,String p,byte[] data){
    if(data==null||!safe(p))return false;
    try{String[] parts=p.replace('\\','/').split("/");Uri parent=root(a);if(parent==null)return false;
      for(int i=0;i<parts.length-1;i++){if(parts[i].isEmpty())continue;Uri c=findChild(parent,parts[i],a);
        if(c==null)c=DocumentsContract.createDocument(activity.getContentResolver(),parent,DocumentsContract.Document.MIME_TYPE_DIR,parts[i]);if(c==null)return false;parent=c;}
      String name=parts[parts.length-1];if(name.isEmpty())return false;Uri file=findChild(parent,name,a);
      if(file==null)file=DocumentsContract.createDocument(activity.getContentResolver(),parent,"application/octet-stream",name);if(file==null)return false;
      OutputStream out=activity.getContentResolver().openOutputStream(file,"wt");if(out==null)return false;
      try{out.write(data);out.flush();}finally{out.close();}return true;
    }catch(Exception e){return false;}
  }
  public String[] listDirectory(String a,String p){
    try{Uri dir=resolve(a,p);if(dir==null)return null;Uri tree=Uri.parse(mountUri(a));
      Uri children=DocumentsContract.buildChildDocumentsUriUsingTree(tree,DocumentsContract.getDocumentId(dir));
      Cursor c=activity.getContentResolver().query(children,new String[]{DocumentsContract.Document.COLUMN_DISPLAY_NAME},null,null,null);
      if(c==null)return null;try{ArrayList<String> names=new ArrayList<>();while(c.moveToNext())names.add(c.getString(0));return names.toArray(new String[0]);}finally{c.close();}
    }catch(Exception e){return null;}
  }
  public boolean makeDirectory(String a,String p){
    if(!safe(p))return false;try{Uri parent=root(a);if(parent==null)return false;
      for(String part:p.replace('\\','/').split("/")){if(part.isEmpty())continue;Uri c=findChild(parent,part,a);
        if(c==null)c=DocumentsContract.createDocument(activity.getContentResolver(),parent,DocumentsContract.Document.MIME_TYPE_DIR,part);if(c==null)return false;parent=c;}return true;
    }catch(Exception e){return false;}
  }
  public boolean deleteFile(String a,String p){try{Uri u=resolve(a,p);return u!=null&&DocumentsContract.deleteDocument(activity.getContentResolver(),u);}catch(Exception e){return false;}}
  private Uri root(String a){String t=mountUri(a);if(t==null)return null;Uri u=Uri.parse(t);return DocumentsContract.buildDocumentUriUsingTree(u,DocumentsContract.getTreeDocumentId(u));}
  private Uri resolve(String a,String p)throws Exception{
    if(!safe(p))return null;Uri u=root(a);if(u==null)return null;if(p==null||p.isEmpty()||p.equals("."))return u;
    for(String part:p.replace('\\','/').split("/")){if(part.isEmpty()||part.equals("."))continue;u=findChild(u,part,a);if(u==null)return null;}return u;
  }
  private Uri findChild(Uri parent,String name,String alias){
    try{Uri tree=Uri.parse(mountUri(alias));String id=DocumentsContract.getDocumentId(parent);
      Uri children=DocumentsContract.buildChildDocumentsUriUsingTree(tree,id);
      Cursor c=activity.getContentResolver().query(children,new String[]{DocumentsContract.Document.COLUMN_DOCUMENT_ID,DocumentsContract.Document.COLUMN_DISPLAY_NAME},null,null,null);
      if(c==null)return null;try{while(c.moveToNext())if(name.equals(c.getString(1)))return DocumentsContract.buildDocumentUriUsingTree(tree,c.getString(0));}finally{c.close();}
    }catch(Exception ignored){}return null;
  }
  private String displayName(String value){
    try{Uri t=Uri.parse(value);Uri d=DocumentsContract.buildDocumentUriUsingTree(t,DocumentsContract.getTreeDocumentId(t));
      Cursor c=activity.getContentResolver().query(d,new String[]{DocumentsContract.Document.COLUMN_DISPLAY_NAME},null,null,null);
      if(c!=null)try{if(c.moveToFirst())return c.getString(0);}finally{c.close();}
    }catch(Exception ignored){}return "folder";
  }
  private static boolean safe(String p){if(p==null||p.startsWith("/")||p.indexOf(':')>=0)return false;for(String s:p.replace('\\','/').split("/"))if(s.equals(".."))return false;return true;}
  private static String sanitize(String s){String v=s==null?"folder":s.replaceAll("[^A-Za-z0-9._-]","_");if(v.isEmpty()||v.equals(".")||v.equals(".."))v="folder";return v.length()>63?v.substring(0,63):v;}
  private synchronized void persist(){
    StringBuilder b=new StringBuilder();for(Map.Entry<String,String> e:mounts.entrySet()){if(b.length()>0)b.append('\n');
      b.append(Base64.encodeToString(e.getKey().getBytes(),Base64.NO_WRAP)).append(':').append(Base64.encodeToString(e.getValue().getBytes(),Base64.NO_WRAP));}
    activity.getSharedPreferences(PREFS,Context.MODE_PRIVATE).edit().putString(KEY,b.toString()).apply();
  }
  private synchronized void restore(){
    String data=activity.getSharedPreferences(PREFS,Context.MODE_PRIVATE).getString(KEY,"");
    for(String line:data.split("\n")){int i=line.indexOf(':');if(i<=0)continue;try{
      String a=new String(Base64.decode(line.substring(0,i),Base64.NO_WRAP)),u=new String(Base64.decode(line.substring(i+1),Base64.NO_WRAP));
      if(u.startsWith("content://"))mounts.put(a,u);
    }catch(Exception ignored){}}
  }
  /** Executes vibration through the Android framework without legacy platform glue services. */
  public void vibrate(long milliseconds,float intensity,boolean useEffect){
    if(milliseconds<=0)return;
    try{
      android.os.Vibrator vibrator=(android.os.Vibrator)activity.getSystemService(Context.VIBRATOR_SERVICE);
      if(vibrator==null||!vibrator.hasVibrator())return;
      if(android.os.Build.VERSION.SDK_INT>=26&&useEffect){
        int amplitude=(int)(Math.max(0.0f,Math.min(1.0f,intensity))*255.0f);
        if(amplitude<1)amplitude=1;
        android.os.VibrationEffect effect=android.os.VibrationEffect.createOneShot(
          milliseconds,amplitude);
        vibrator.vibrate(effect);
      }else{
        vibrator.vibrate(milliseconds);
      }
    }catch(Exception e){
      android.util.Log.w("SelenePlatform","Vibration request failed",e);
    }
  }

  /** Keep the Android window awake without using legacy platform glue's DisplayManager. */
  public void keepScreenOn(boolean enabled){
    activity.runOnUiThread(()->{
      if(enabled)activity.getWindow().addFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
      else activity.getWindow().clearFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
    });
  }

  /** Returns Android display rotation (0..3), or -1 when unavailable. */
  public int getScreenOrientation(){
    try{return activity.getWindowManager().getDefaultDisplay().getRotation();}
    catch(Exception e){return -1;}
  }

  /** Returns the Activity's requested orientation in Selene's stable 0..15 enum. */
  public int getRequestedScreenOrientation(){
    try{
      switch(activity.getRequestedOrientation()){
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_PORTRAIT: return 0;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_REVERSE_PORTRAIT: return 1;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE: return 2;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_REVERSE_LANDSCAPE: return 3;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR: return 4;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_FULL_SENSOR: return 5;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_USER: return 6;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_LOCKED: return 7;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED: return 8;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_BEHIND: return 9;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_NOSENSOR: return 10;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE: return 11;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR_PORTRAIT: return 12;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_USER_LANDSCAPE: return 13;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_USER_PORTRAIT: return 14;
        case android.content.pm.ActivityInfo.SCREEN_ORIENTATION_FULL_USER: return 15;
        default: return 8;
      }
    }catch(Exception e){
      android.util.Log.w("SeleneDisplay","Unable to read requested orientation",e);
      return 8;
    }
  }

  /**
   * Applies an orientation request and, for fixed portrait/landscape modes,
   * waits until Android has completed the decor layout in that orientation.
   *
   * Lua calls this from the native runtime thread. The UI thread remains free
   * to process configuration and layout callbacks while the caller waits.
   * A bounded wait prevents a broken/vendor-specific orientation transition
   * from permanently blocking the game runtime.
   */
  public void setScreenOrientation(int orientation){
    final int requested;
    final int target = orientation == 0 || orientation == 1 ||
        orientation == 12 || orientation == 14 ? 0 :
        orientation == 2 || orientation == 3 ||
        orientation == 11 || orientation == 13 ? 1 : -1;
    switch(orientation){
      case 0: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_PORTRAIT;break;
      case 1: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_REVERSE_PORTRAIT;break;
      case 2: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE;break;
      case 3: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_REVERSE_LANDSCAPE;break;
      case 4: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR;break;
      case 5: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_FULL_SENSOR;break;
      case 6: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_USER;break;
      case 7: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_LOCKED;break;
      case 8: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED;break;
      case 9: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_BEHIND;break;
      case 10: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_NOSENSOR;break;
      case 11: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE;break;
      case 12: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR_PORTRAIT;break;
      case 13: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_USER_LANDSCAPE;break;
      case 14: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_USER_PORTRAIT;break;
      case 15: requested=android.content.pm.ActivityInfo.SCREEN_ORIENTATION_FULL_USER;break;
      default: throw new IllegalArgumentException("Unknown orientation: "+orientation);
    }

    final android.view.View decor = activity.getWindow() != null
        ? activity.getWindow().getDecorView() : null;
    if (decor == null || target < 0 ||
        android.os.Looper.myLooper() == android.os.Looper.getMainLooper()) {
      activity.runOnUiThread(()->{
        try{activity.setRequestedOrientation(requested);}
        catch(Exception e){android.util.Log.e("SeleneDisplay","setOrientation failed",e);}
      });
      return;
    }

    final java.util.concurrent.CountDownLatch laidOut =
        new java.util.concurrent.CountDownLatch(1);
    final android.view.View.OnLayoutChangeListener listener =
        (view,left,top,right,bottom,oldLeft,oldTop,oldRight,oldBottom)->{
          int width=right-left, height=bottom-top;
          if(width>0 && height>0 &&
              ((target==1 && width>=height) || (target==0 && height>width))) {
            laidOut.countDown();
          }
        };

    activity.runOnUiThread(()->{
      try {
        decor.addOnLayoutChangeListener(listener);
        activity.setRequestedOrientation(requested);
        int width=decor.getWidth(), height=decor.getHeight();
        if(width>0 && height>0 &&
            ((target==1 && width>=height) || (target==0 && height>width))) {
          laidOut.countDown();
        }
      } catch(Exception e) {
        android.util.Log.e("SeleneDisplay","setOrientation failed",e);
        laidOut.countDown();
      }
    });

    try {
      if(!laidOut.await(5,java.util.concurrent.TimeUnit.SECONDS)) {
        android.util.Log.w("SeleneDisplay",
            "Timed out waiting for orientation layout; continuing with current surface");
      }
    } catch(InterruptedException e) {
      Thread.currentThread().interrupt();
      android.util.Log.w("SeleneDisplay","Interrupted while waiting for orientation layout",e);
    } finally {
      activity.runOnUiThread(()->decor.removeOnLayoutChangeListener(listener));
    }
  }

  private volatile android.view.KeyEvent lastSoftKeyEvent;

  public void showSoftKeyboard(){
    activity.runOnUiThread(()->{
      try{
        android.view.inputmethod.InputMethodManager manager=
          (android.view.inputmethod.InputMethodManager)activity.getSystemService(Context.INPUT_METHOD_SERVICE);
        if(manager!=null)manager.showSoftInput(activity.getWindow().getDecorView(),
          android.view.inputmethod.InputMethodManager.SHOW_FORCED);
      }catch(Exception e){android.util.Log.w("SeleneInput","Unable to show soft keyboard",e);}
    });
  }

  public void hideSoftKeyboard(){
    activity.runOnUiThread(()->{
      try{
        android.view.inputmethod.InputMethodManager manager=
          (android.view.inputmethod.InputMethodManager)activity.getSystemService(Context.INPUT_METHOD_SERVICE);
        if(manager!=null)manager.hideSoftInputFromWindow(activity.getWindow().getDecorView().getWindowToken(),0);
      }catch(Exception e){android.util.Log.w("SeleneInput","Unable to hide soft keyboard",e);}
    });
  }

  public void onSoftKeyUp(android.view.KeyEvent event){lastSoftKeyEvent=event;}
  public int getLastSoftKeyCode(){return lastSoftKeyEvent==null?0:lastSoftKeyEvent.getKeyCode();}
  public char getLastSoftKeyLabel(){return lastSoftKeyEvent==null?'\0':lastSoftKeyEvent.getDisplayLabel();}
  public int getLastSoftKeyUnicode(){return lastSoftKeyEvent==null?0:lastSoftKeyEvent.getUnicodeChar();}
  public void clearLastSoftKey(){lastSoftKeyEvent=null;}

  /* Native lifecycle notifications consumed by Selene's platform adapter. */
  public static native void nativeOnAppStart();
  public static native void nativeOnAppResume();
  public static native void nativeOnAppPause();
  public static native void nativeOnAppStop();
  public static native void nativeOnAppFocus(boolean focused);
  public static native void nativeOnAppResize(int width, int height);


    /*
     * Native Android UI bridge. The implementation lives in the app's
     * AndroidUI service; native platform code only talks to this bridge.
     */
    private AndroidUI getAndroidUI() {
        if (!(activity instanceof NativeLoader)) return null;
        return ((NativeLoader) activity).androidUI;
    }

    public void showToast(String text, int duration, int gravity, int background, int foreground) {
        AndroidUI ui = getAndroidUI();
        if (ui != null) ui.showToast(text, duration, gravity, background, foreground);
    }

    public void showNotificationJson(String json) {
        AndroidUI ui = getAndroidUI();
        if (ui != null) ui.showNotificationJson(json);
    }

    public void cancelNotification(int id) {
        AndroidUI ui = getAndroidUI();
        if (ui != null) ui.cancelNotification(id);
    }

    public void cancelAllNotifications() {
        AndroidUI ui = getAndroidUI();
        if (ui != null) ui.cancelAllNotifications();
    }

    public boolean requestNotificationPermission() {
        AndroidUI ui = getAndroidUI();
        return ui != null && ui.requestNotificationPermission();
    }

    public boolean hasNotificationPermission() {
        AndroidUI ui = getAndroidUI();
        return ui != null && ui.hasNotificationPermission();
    }

    public String consumeNotificationAction() {
        AndroidUI ui = getAndroidUI();
        return ui != null ? ui.consumeNotificationAction() : "";
    }

    public String consumeNotificationReply() {
        AndroidUI ui = getAndroidUI();
        return ui != null ? ui.consumeNotificationReply() : "";
    }


    /** Returns the app-private cache directory used by Selene. */
    public String getCacheDirPath() {
        try {
            java.io.File dir = activity.getCacheDir();
            return dir != null ? dir.getAbsolutePath() : "";
        } catch (Exception e) {
            android.util.Log.e("SeleneAndroid", "Cannot resolve cache directory", e);
            return "";
        }
    }

    /** Returns the app-specific external files directory, with internal fallback. */
    public String getAppStoragePath() {
        try {
            java.io.File dir = activity.getExternalFilesDir(null);
            if (dir == null) dir = activity.getFilesDir();
            return dir != null ? dir.getAbsolutePath() : "";
        } catch (Exception e) {
            android.util.Log.e("SeleneAndroid", "Cannot resolve app storage directory", e);
            return "";
        }
    }

    /** Resolves an Android string resource by its resource name. */
    public String getLocalizedString(String name) {
        if (name == null || name.isEmpty()) return null;
        try {
            int id = activity.getResources().getIdentifier(name, "string", activity.getPackageName());
            return id != 0 ? activity.getString(id) : null;
        } catch (Exception e) {
            android.util.Log.w("SeleneAndroid", "Cannot resolve localized string: " + name, e);
            return null;
        }
    }

    
    /** Native VFS bootstrap paths, exposed without NativeActivity/legacy platform glue access. */
    public String getInternalDataPath() {
        try {
            java.io.File dir = activity.getFilesDir();
            return dir != null ? dir.getAbsolutePath() : "";
        } catch (Exception e) {
            android.util.Log.e("SeleneAndroid", "Cannot resolve internal data path", e);
            return "";
        }
    }

    public String getExternalDataPath() {
        try {
            java.io.File dir = activity.getExternalFilesDir(null);
            return dir != null ? dir.getAbsolutePath() : "";
        } catch (Exception e) {
            android.util.Log.w("SeleneAndroid", "Cannot resolve external data path", e);
            return "";
        }
    }

    public String getPackageCodePath() {
        try {
            return activity.getPackageCodePath();
        } catch (Exception e) {
            android.util.Log.e("SeleneAndroid", "Cannot resolve APK path", e);
            return "";
        }
    }
}
