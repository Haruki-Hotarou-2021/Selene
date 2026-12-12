package com.selene.framework;

import android.os.Build;
import android.view.Display;
import android.view.View;
import android.app.NativeActivity;
import android.view.WindowManager.LayoutParams;

public class DisplayManager {

    NativeActivity activity;
    public Display display;

    public DisplayManager(android.content.Context context) {
        activity = (NativeActivity)(context);
        if (SeleneConfig.isEnabled(context, "selene.feature.display_keep_on")) {
            keepScreenOn(true);
        }
        if (SeleneConfig.isEnabled(context, "selene.feature.display_immersive")) {
            setImmersiveMode();
        }
        if (SeleneConfig.isEnabled(context, "selene.feature.display_into_cutout")) {
            renderIntoCutoutArea();
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            display = context.getDisplay();
        } else {
            display = ((NativeActivity) (context)).getWindowManager().getDefaultDisplay();
        }
    }

    public void keepScreenOn(boolean keepOn) {
        if (keepOn) {
            activity.getWindow().addFlags(LayoutParams.FLAG_KEEP_SCREEN_ON);
        } else {
            activity.getWindow().clearFlags(LayoutParams.FLAG_KEEP_SCREEN_ON);
        }
    }

    public void setImmersiveMode() {
        activity.getWindow().getDecorView().setSystemUiVisibility(
            View.SYSTEM_UI_FLAG_FULLSCREEN              |
            View.SYSTEM_UI_FLAG_HIDE_NAVIGATION         |
            View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY        |
            View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN       |
            View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION  |
            View.SYSTEM_UI_FLAG_LAYOUT_STABLE
        );
    }

    public int getOrientation()
    {
        return display != null ? display.getRotation() : -1;
    }

    public void renderIntoCutoutArea() {
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.P) {
            LayoutParams lp = activity.getWindow().getAttributes();
            lp.layoutInDisplayCutoutMode = LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
            activity.getWindow().setAttributes(lp);
        }
    }


    /**
     * Android orientation abstraction:
     * 0 portrait, 1 reverse portrait, 2 landscape, 3 reverse landscape,
     * 4 sensor, 5 full sensor, 6 user, 7 locked, 8 unspecified,
     * 9 behind, 10 no sensor, 11 sensor landscape, 12 sensor portrait,
     * 13 user landscape, 14 user portrait, 15 full user.
     */
    public void setOrientation(int orientation) {
        final int requested;
        switch (orientation) {
            case 0: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_PORTRAIT; break;
            case 1: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_REVERSE_PORTRAIT; break;
            case 2: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE; break;
            case 3: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_REVERSE_LANDSCAPE; break;
            case 4: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR; break;
            case 5: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_FULL_SENSOR; break;
            case 6: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_USER; break;
            case 7: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_LOCKED; break;
            case 8: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED; break;
            case 9: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_BEHIND; break;
            case 10: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_NOSENSOR; break;
            case 11: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE; break;
            case 12: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR_PORTRAIT; break;
            case 13: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_USER_LANDSCAPE; break;
            case 14: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_USER_PORTRAIT; break;
            case 15: requested = android.content.pm.ActivityInfo.SCREEN_ORIENTATION_FULL_USER; break;
            default: throw new IllegalArgumentException("Unknown orientation: " + orientation);
        }
        activity.runOnUiThread(() -> {
            try {
                activity.setRequestedOrientation(requested);
            } catch (Exception e) {
                android.util.Log.e("SeleneDisplay", "setOrientation failed", e);
            }
        });
    }

    public void lockPortrait() { setOrientation(0); }
    public void lockLandscape() { setOrientation(2); }
    public void unlockOrientation() { setOrientation(5); }

}
