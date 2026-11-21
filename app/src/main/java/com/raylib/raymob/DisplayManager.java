package io.raylib.raymob.selene;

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
        if (BuildConfig.FEATURE_DISPLAY_KEEP_ON) {
            keepScreenOn(true);
        }
        if (BuildConfig.FEATURE_DISPLAY_IMMERSIVE) {
            setImmersiveMode();
        }
        if (BuildConfig.FEATURE_DISPLAY_INTO_CUTOUT) {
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


    /** Orientation: 0=portrait, 1=portrait reverse, 2=landscape, 3=landscape reverse, -1=sensor full */
    public void setOrientation(int orientation) {
        try {
            final int o = orientation;
            activity.runOnUiThread(() -> {
                if (o < 0) {
                    activity.setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_FULL_SENSOR);
                } else if (o == 0) {
                    activity.setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_PORTRAIT);
                } else if (o == 1) {
                    activity.setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_REVERSE_PORTRAIT);
                } else if (o == 2) {
                    activity.setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE);
                } else if (o == 3) {
                    activity.setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_REVERSE_LANDSCAPE);
                } else {
                    activity.setRequestedOrientation(android.content.pm.ActivityInfo.SCREEN_ORIENTATION_SENSOR);
                }
            });
        } catch (Exception e) {
            android.util.Log.e("RaymobDisplay", "setOrientation failed", e);
        }
    }

    public void lockPortrait() { setOrientation(0); }
    public void lockLandscape() { setOrientation(2); }
    public void unlockOrientation() { setOrientation(-1); }

}
