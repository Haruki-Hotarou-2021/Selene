package com.selene.framework;

import android.content.Context;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.os.Build;

/** Reads feature switches injected into the merged Android manifest. */
public final class SeleneConfig {
    private SeleneConfig() {}

    public static boolean isEnabled(Context context, String key) {
        try {
            final ApplicationInfo info;
            if (Build.VERSION.SDK_INT >= 33) {
                info = context.getPackageManager().getApplicationInfo(
                    context.getPackageName(),
                    PackageManager.ApplicationInfoFlags.of(PackageManager.GET_META_DATA));
            } else {
                info = context.getPackageManager().getApplicationInfo(
                    context.getPackageName(), PackageManager.GET_META_DATA);
            }
            return info.metaData != null && info.metaData.getBoolean(key, false);
        } catch (PackageManager.NameNotFoundException e) {
            android.util.Log.e("SeleneConfig", "Unable to read application metadata", e);
            return false;
        }
    }
}
