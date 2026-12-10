package com.raylib.raymob;

import android.Manifest;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.content.Context;
import android.content.pm.PackageManager;
import android.graphics.drawable.GradientDrawable;
import android.os.Build;
import android.view.Gravity;
import android.widget.TextView;
import android.widget.Toast;

public final class AndroidUI {
    private final NativeLoader activity;
    private static final int PERMISSION_REQUEST = 7412;

    public AndroidUI(NativeLoader activity) { this.activity = activity; }

    public void showToast(String text, int duration, int gravity,
                          int backgroundColor, int textColor) {
        activity.runOnUiThread(() -> {
            try {
                Toast toast = Toast.makeText(activity, text,
                    duration == 1 ? Toast.LENGTH_LONG : Toast.LENGTH_SHORT);
                if (Build.VERSION.SDK_INT < 30) {
                    TextView view = new TextView(activity);
                    view.setText(text);
                    view.setTextColor(textColor);
                    view.setTextSize(14);
                    view.setPadding(32, 20, 32, 20);
                    GradientDrawable shape = new GradientDrawable();
                    shape.setColor(backgroundColor);
                    shape.setCornerRadius(24f);
                    view.setBackground(shape);
                    toast.setView(view);
                }
                int g = gravity == 1 ? Gravity.CENTER : gravity == 2 ? Gravity.TOP : Gravity.BOTTOM;
                toast.setGravity(g | Gravity.CENTER_HORIZONTAL, 0, 64);
                toast.show();
            } catch (Exception e) {
                android.util.Log.e("SeleneAndroid", "Toast failed", e);
            }
        });
    }

    public boolean hasNotificationPermission() {
        return Build.VERSION.SDK_INT < 33 ||
            activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)
                == PackageManager.PERMISSION_GRANTED;
    }

    public boolean requestNotificationPermission() {
        if (hasNotificationPermission()) return true;
        activity.runOnUiThread(() -> activity.requestPermissions(
            new String[]{Manifest.permission.POST_NOTIFICATIONS}, PERMISSION_REQUEST));
        return false;
    }

    public void showNotification(int id, String channelId, String channelName,
            String title, String text, String bigText, int style, int priority,
            int importance, int flags, int progress, int maxProgress) {
        activity.runOnUiThread(() -> {
            try {
                if (!hasNotificationPermission()) {
                    requestNotificationPermission();
                    return;
                }
                NotificationManager manager = (NotificationManager)
                    activity.getSystemService(Context.NOTIFICATION_SERVICE);
                if (manager == null) return;
                if (Build.VERSION.SDK_INT >= 26) {
                    int level = Math.max(0, Math.min(5, importance));
                    NotificationChannel channel = new NotificationChannel(channelId, channelName, level);
                    channel.enableVibration((flags & 8) != 0);
                    channel.setSound((flags & 4) != 0
                        ? android.provider.Settings.System.DEFAULT_NOTIFICATION_URI : null, null);
                    manager.createNotificationChannel(channel);
                }
                int icon = activity.getApplicationInfo().icon;
                if (icon == 0) icon = android.R.drawable.ic_dialog_info;
                Notification.Builder builder = Build.VERSION.SDK_INT >= 26
                    ? new Notification.Builder(activity, channelId)
                    : new Notification.Builder(activity);
                builder.setSmallIcon(icon).setContentTitle(title).setContentText(text)
                    .setPriority(Math.max(-2, Math.min(2, priority)))
                    .setOngoing((flags & 1) != 0).setAutoCancel((flags & 2) != 0)
                    .setDefaults(((flags & 4) != 0 ? Notification.DEFAULT_SOUND : 0)
                        | ((flags & 8) != 0 ? Notification.DEFAULT_VIBRATE : 0));
                if (style == 1) builder.setStyle(new Notification.BigTextStyle().bigText(bigText));
                if (style == 3) {
                    Notification.InboxStyle inbox = new Notification.InboxStyle();
                    for (String line : bigText.split("\\n")) inbox.addLine(line);
                    builder.setStyle(inbox);
                }
                if (style == 2) {
                    int max = Math.max(1, maxProgress);
                    builder.setProgress(max, Math.max(0, Math.min(progress, max)), false);
                }
                manager.notify(id, builder.build());
            } catch (SecurityException e) {
                android.util.Log.w("SeleneAndroid", "Notification permission missing", e);
            } catch (Exception e) {
                android.util.Log.e("SeleneAndroid", "Notification failed", e);
            }
        });
    }

    public void cancelNotification(int id) {
        activity.runOnUiThread(() -> {
            NotificationManager m = (NotificationManager)
                activity.getSystemService(Context.NOTIFICATION_SERVICE);
            if (m != null) m.cancel(id);
        });
    }

    public void cancelAllNotifications() {
        activity.runOnUiThread(() -> {
            NotificationManager m = (NotificationManager)
                activity.getSystemService(Context.NOTIFICATION_SERVICE);
            if (m != null) m.cancelAll();
        });
    }
}
