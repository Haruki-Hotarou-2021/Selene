package com.selene.framework;

import android.Manifest;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.RemoteInput;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Color;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Build;
import android.view.Gravity;
import android.widget.TextView;
import android.widget.Toast;
import org.json.JSONArray;
import org.json.JSONObject;
import java.io.File;
import java.util.ArrayList;

public final class AndroidUI {
    private final NativeLoader activity;
    private static final int PERMISSION_REQUEST = 7412;
    private static final String ACTION_EXTRA = "selene.notification.action";
    private final ArrayList<String> pendingNotifications = new ArrayList<>();
    private boolean permissionRequestPending = false;
    public AndroidUI(NativeLoader activity) { this.activity = activity; }

    public void showToast(String text, int duration, int gravity, int backgroundColor, int textColor) {
        activity.runOnUiThread(() -> {
            try {
                Toast toast = Toast.makeText(activity, text, duration == 1 ? Toast.LENGTH_LONG : Toast.LENGTH_SHORT);
                if (Build.VERSION.SDK_INT < 30) {
                    TextView view = new TextView(activity);
                    view.setText(text); view.setTextColor(textColor); view.setTextSize(14);
                    view.setPadding(32, 20, 32, 20);
                    GradientDrawable shape = new GradientDrawable();
                    shape.setColor(backgroundColor); shape.setCornerRadius(24f);
                    view.setBackground(shape); toast.setView(view);
                }
                int g = gravity == 1 ? Gravity.CENTER : gravity == 2 ? Gravity.TOP : Gravity.BOTTOM;
                toast.setGravity(g | Gravity.CENTER_HORIZONTAL, 0, 64); toast.show();
            } catch (Exception e) { android.util.Log.e("SeleneAndroid", "Toast failed", e); }
        });
    }

    public boolean hasNotificationPermission() {
        return Build.VERSION.SDK_INT < 33 ||
            activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED;
    }
    public boolean requestNotificationPermission() {
        if (hasNotificationPermission()) return true;
        boolean request = false;
        synchronized (this) {
            if (!permissionRequestPending) {
                permissionRequestPending = true;
                request = true;
            }
        }
        if (request) activity.runOnUiThread(() -> activity.requestPermissions(
            new String[]{Manifest.permission.POST_NOTIFICATIONS}, PERMISSION_REQUEST));
        return false;
    }

    public void onNotificationPermissionResult(int requestCode, int[] grantResults) {
        if (requestCode != PERMISSION_REQUEST) return;
        synchronized (this) { permissionRequestPending = false; }
        boolean granted = grantResults != null && grantResults.length > 0 &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED && hasNotificationPermission();
        if (!granted) {
            pendingNotifications.clear();
            return;
        }
        ArrayList<String> queued = new ArrayList<>(pendingNotifications);
        pendingNotifications.clear();
        for (String json : queued) showNotificationJson(json);
    }

    private Bitmap bitmap(Object value) {
        if (value == null) return null;
        if (value instanceof Number)
            return BitmapFactory.decodeResource(activity.getResources(), ((Number)value).intValue());
        String source=String.valueOf(value);
        if (source.isEmpty()) return null;
        try {
            if (source.startsWith("content://") || source.startsWith("file://"))
                return BitmapFactory.decodeStream(activity.getContentResolver().openInputStream(Uri.parse(source)));
            Bitmap file=BitmapFactory.decodeFile(new File(source).getAbsolutePath());
            if(file!=null) return file;
            String resource=source.replaceFirst("^(drawable|mipmap)/","");
            int id=activity.getResources().getIdentifier(resource, "drawable", activity.getPackageName());
            if(id==0) id=activity.getResources().getIdentifier(resource, "mipmap", activity.getPackageName());
            return id==0?null:BitmapFactory.decodeResource(activity.getResources(),id);
        } catch (Exception e) {
            android.util.Log.w("SeleneAndroid", "Cannot decode notification image: " + source, e);
            return null;
        }
    }
    private int resourceIcon(Object value, int fallback) {
        if (value == null) return fallback;
        if (value instanceof Number) return ((Number)value).intValue();
        String name = String.valueOf(value);
        int id = activity.getResources().getIdentifier(name, "drawable", activity.getPackageName());
        if (id == 0) id = activity.getResources().getIdentifier(name, "mipmap", activity.getPackageName());
        return id == 0 ? fallback : id;
    }
    private PendingIntent activityIntent(int requestCode, String action, boolean mutable) {
        Intent intent = new Intent(activity, NativeLoader.class);
        intent.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_SINGLE_TOP);
        if (action != null) intent.putExtra(ACTION_EXTRA, action);
        int flags = PendingIntent.FLAG_UPDATE_CURRENT;
        if (Build.VERSION.SDK_INT >= 31) flags |= mutable ? PendingIntent.FLAG_MUTABLE : PendingIntent.FLAG_IMMUTABLE;
        else if (Build.VERSION.SDK_INT >= 23 && !mutable) flags |= PendingIntent.FLAG_IMMUTABLE;
        return PendingIntent.getActivity(activity, requestCode, intent, flags);
    }

    public void showNotificationJson(String json) {
        activity.runOnUiThread(() -> {
            try {
                if (!hasNotificationPermission()) {
                    pendingNotifications.add(json);
                    requestNotificationPermission();
                    return;
                }
                JSONObject o = new JSONObject(json);
                int id = o.optInt("id", 1);
                String channelId = o.optString("channel_id", "selene_default");
                String channelName = o.optString("channel_name", "Selene");
                int importance = Math.max(0, Math.min(5, o.optInt("importance", 3)));
                NotificationManager manager = (NotificationManager)activity.getSystemService(Context.NOTIFICATION_SERVICE);
                if (manager == null) return;
                if (Build.VERSION.SDK_INT >= 26) {
                    NotificationChannel channel = new NotificationChannel(channelId, channelName, importance);
                    channel.enableVibration(o.optBoolean("vibrate", false));
                    channel.setSound(o.optBoolean("sound", false)
                        ? android.provider.Settings.System.DEFAULT_NOTIFICATION_URI : null, null);
                    if (o.has("description")) channel.setDescription(o.optString("description"));
                    manager.createNotificationChannel(channel);
                }
                int smallIcon = resourceIcon(o.has("small_icon") ? o.opt("small_icon") : null,
                    activity.getApplicationInfo().icon != 0 ? activity.getApplicationInfo().icon : android.R.drawable.ic_dialog_info);
                Notification.Builder b = Build.VERSION.SDK_INT >= 26
                    ? new Notification.Builder(activity, channelId) : new Notification.Builder(activity);
                String title=o.optString("title", ""), text=o.optString("text", "");
                b.setSmallIcon(smallIcon).setContentTitle(title).setContentText(text)
                    .setTicker(o.optString("ticker", null))
                    .setPriority(Math.max(-2, Math.min(2, o.optInt("priority", 0))))
                    .setOngoing(o.optBoolean("ongoing", false))
                    .setAutoCancel(o.optBoolean("auto_cancel", true))
                    .setOnlyAlertOnce(o.optBoolean("only_alert_once", false))
                    .setLocalOnly(o.optBoolean("local_only", false))
                    .setShowWhen(o.optBoolean("show_when", true))
                    .setWhen(o.optLong("when", System.currentTimeMillis()))
                    .setNumber(o.optInt("number", 0))
                    .setColor(o.optInt("color", Color.TRANSPARENT))
                    .setCategory(o.optString("category", Notification.CATEGORY_STATUS))
                    .setVisibility(o.optInt("visibility", Notification.VISIBILITY_PRIVATE))
                    .setSubText(o.optString("sub_text", null));
                if (o.optBoolean("sound", false) || o.optBoolean("vibrate", false))
                    b.setDefaults((o.optBoolean("sound", false) ? Notification.DEFAULT_SOUND : 0) |
                        (o.optBoolean("vibrate", false) ? Notification.DEFAULT_VIBRATE : 0));
                if (o.has("content_intent") || o.optBoolean("open_app", true))
                    b.setContentIntent(activityIntent(id * 1000, o.optString("content_action", null), false));

                Bitmap large = bitmap(o.opt("large_icon"));
                if (large != null) b.setLargeIcon(large);
                Bitmap picture = bitmap(o.has("image") ? o.opt("image") : o.opt("big_picture"));
                int style=o.optInt("style", 0);
                if (style == 1) b.setStyle(new Notification.BigTextStyle().bigText(o.optString("big_text", text)));
                else if (style == 2) {
                    int max=Math.max(1,o.optInt("max_progress",100));
                    b.setProgress(max,Math.max(0,Math.min(o.optInt("progress",0),max)),o.optBoolean("indeterminate",false));
                } else if (style == 3) {
                    Notification.InboxStyle inbox=new Notification.InboxStyle();
                    JSONArray lines=o.optJSONArray("lines");
                    if(lines!=null) for(int i=0;i<lines.length();i++) inbox.addLine(lines.optString(i));
                    else for(String line:o.optString("big_text",text).split("\\n")) inbox.addLine(line);
                    b.setStyle(inbox);
                } else if (style == 4 || picture != null) {
                    if (picture != null) b.setStyle(new Notification.BigPictureStyle().bigPicture(picture)
                        .setBigContentTitle(o.optString("big_title", title))
                        .setSummaryText(o.optString("summary", text)));
                } else if (style == 5) {
                    Notification.MessagingStyle ms=new Notification.MessagingStyle(o.optString("person", "Selene"));
                    JSONArray messages=o.optJSONArray("messages");
                    if(messages!=null) for(int i=0;i<messages.length();i++) {
                        JSONObject m=messages.optJSONObject(i);
                        if(m!=null) ms.addMessage(m.optString("text"),m.optLong("time",System.currentTimeMillis()),m.optString("sender",""));
                    }
                    b.setStyle(ms);
                }

                JSONArray actions=o.optJSONArray("buttons");
                if(actions==null) actions=o.optJSONArray("actions");
                if(actions!=null) for(int i=0;i<actions.length();i++) {
                    JSONObject a=actions.optJSONObject(i); if(a==null) continue;
                    String label=a.optString("title",a.optString("text","Action"));
                    String action=a.optString("action",a.optString("id",label));
                    int icon=resourceIcon(a.has("icon")?a.opt("icon"):null,android.R.drawable.ic_menu_view);
                    String inputKey=a.optString("remote_input", "");
                    PendingIntent pi=activityIntent(id*100+i+1,action,!inputKey.isEmpty());
                    if(Build.VERSION.SDK_INT>=23) {
                        Notification.Action.Builder actionBuilder=new Notification.Action.Builder(icon,label,pi);
                        if(!inputKey.isEmpty() && Build.VERSION.SDK_INT>=20) {
                            RemoteInput input=new RemoteInput.Builder(inputKey)
                                .setLabel(a.optString("input_label","Reply")).build();
                            actionBuilder.addRemoteInput(input);
                        }
                        b.addAction(actionBuilder.build());
                    } else b.addAction(icon,label,pi);
                }
                if(o.optBoolean("chronometer",false)) b.setUsesChronometer(true);
                if(o.has("group")) b.setGroup(o.optString("group"));
                if(o.has("group_summary")) b.setGroupSummary(o.optBoolean("group_summary"));
                if(o.has("sort_key")) b.setSortKey(o.optString("sort_key"));
                if(o.has("timeout_after") && Build.VERSION.SDK_INT>=26) b.setTimeoutAfter(Math.max(0,o.optLong("timeout_after")));
                if(o.has("badge_icon_type") && Build.VERSION.SDK_INT>=26) b.setBadgeIconType(o.optInt("badge_icon_type"));
                if(o.has("allow_system_generated_contextual_actions") && Build.VERSION.SDK_INT>=29)
                    b.setAllowSystemGeneratedContextualActions(o.optBoolean("allow_system_generated_contextual_actions"));
                manager.notify(id,b.build());
            } catch (SecurityException e) {
                android.util.Log.w("SeleneAndroid","Notification permission missing",e);
            } catch (Exception e) {
                android.util.Log.e("SeleneAndroid","Notification failed",e);
            }
        });
    }

    public String consumeNotificationAction() {
        Intent intent=activity.getIntent();
        if(intent==null) return "";
        String action=intent.getStringExtra(ACTION_EXTRA);
        if(action!=null) { intent.removeExtra(ACTION_EXTRA); return action; }
        return "";
    }
    public String consumeNotificationReply() {
        Intent intent=activity.getIntent();
        if(intent==null || Build.VERSION.SDK_INT<20) return "";
        android.os.Bundle results=RemoteInput.getResultsFromIntent(intent);
        if(results==null) return "";
        String key=results.keySet().isEmpty()?null:results.keySet().iterator().next();
        if(key==null) return "";
        CharSequence reply=results.getCharSequence(key);
        // RemoteInput stores its results in the Intent ClipData. Mutating the
        // Bundle returned by getResultsFromIntent() does not clear that payload,
        // so a later poll would otherwise deliver the same reply again.
        intent.setClipData(null);
        return reply==null?"":reply.toString();
    }
    public void cancelNotification(int id) {
        activity.runOnUiThread(() -> { NotificationManager m=(NotificationManager)activity.getSystemService(Context.NOTIFICATION_SERVICE); if(m!=null)m.cancel(id); });
    }
    public void cancelAllNotifications() {
        activity.runOnUiThread(() -> { NotificationManager m=(NotificationManager)activity.getSystemService(Context.NOTIFICATION_SERVICE); if(m!=null)m.cancelAll(); });
    }
}
