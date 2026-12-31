/*
 *  Selene Framework License (MIT)
 *
 *  Copyright (c) 2023-2024 Le Juez Victor
 *
 *  Permission is hereby granted, free of charge, to any person obtaining a copy
 *  of this software and associated documentation files (the "Software"), to deal
 *  in the Software without restriction, including without limitation the rights
 *  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 *  copies of the Software, and to permit persons to whom the Software is
 *  furnished to do so, subject to the following conditions:
 *
 *  The above copyright notice and this permission notice shall be included in all
 *  copies or substantial portions of the Software.
 *
 *  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 *  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 *  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 *  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 *  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 *  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 *  SOFTWARE.
 */

package com.selene.framework;  // Don't change the package name (see gradle.properties)

import android.app.NativeActivity;
import android.content.Intent;
import android.view.KeyEvent;
import android.os.Bundle;
import android.content.res.Configuration;
import android.view.View;

public class NativeLoader extends NativeActivity {

    public DisplayManager displayManager;
    public SeleneSafBridge seleneSafBridge;
    public AndroidUI androidUI;
    public boolean initCallback = false;

    // Loading method of your native application
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        seleneSafBridge = new SeleneSafBridge(this);
        androidUI = new AndroidUI(this);

        /*
         * Load the native library and publish the Selene SAF bridge BEFORE
         * NativeActivity starts its native thread in super.onCreate().
         * Otherwise Lua can become interactive while the native SAF bridge
         * is still unset, making OpenFolder() fail immediately.
         */
        System.loadLibrary("selene");
        SeleneSafBridge.nativeSetBridge(seleneSafBridge);

        super.onCreate(savedInstanceState);
        // NativeActivity can recreate parts of its native lifecycle during
        // super.onCreate(); publish the bridge again after Activity setup.
        SeleneSafBridge.nativeSetBridge(seleneSafBridge);
        displayManager = new DisplayManager(this);

        // The decor view reports its final dimensions after Android completes
        // a rotation/layout pass. JNI only queues the values; it never enters Lua.
        View decor = getWindow() != null ? getWindow().getDecorView() : null;
        if (decor != null) {
            decor.addOnLayoutChangeListener((view, left, top, right, bottom,
                    oldLeft, oldTop, oldRight, oldBottom) -> {
                if (right != oldRight || bottom != oldBottom ||
                        left != oldLeft || top != oldTop) {
                    dispatchNativeResize();
                }
            });
            decor.post(this::dispatchNativeResize);
        }
    }

    @Override
    protected void onStart() {
        super.onStart();
        SeleneSafBridge.nativeOnAppStart();
    }

    // Re-publish the bridge whenever Android recreates/resumes the activity.
    @Override
    protected void onResume() {
        super.onResume();
        if (seleneSafBridge != null) {
            SeleneSafBridge.nativeSetBridge(seleneSafBridge);
        }
        SeleneSafBridge.nativeOnAppResume();
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        // Keep notification action and RemoteInput data visible to AndroidUI
        // when the existing NativeActivity instance receives a PendingIntent.
        setIntent(intent);
    }

    @Override
    protected void onPause() {
        SeleneSafBridge.nativeOnAppPause();
        super.onPause();
    }

    @Override
    protected void onStop() {
        SeleneSafBridge.nativeOnAppStop();
        super.onStop();
    }

    // Handling loss and regain of application focus
    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        SeleneSafBridge.nativeOnAppFocus(hasFocus);
        dispatchNativeResize();
        if (SeleneConfig.isEnabled(this, "selene.feature.display_immersive") && hasFocus) {
            displayManager.setImmersiveMode(); // If the app has focus, re-enable immersive mode
        }
    }

    private void dispatchNativeResize() {
        if (getWindow() == null) return;
        View decor = getWindow().getDecorView();
        if (decor == null) return;
        int width = decor.getWidth();
        int height = decor.getHeight();
        if (width > 0 && height > 0) {
            SeleneSafBridge.nativeOnAppResize(width, height);
        }
    }

    @Override
    public void onConfigurationChanged(Configuration newConfig) {
        super.onConfigurationChanged(newConfig);
        // Wait until the decor view has adopted the new configuration before
        // publishing dimensions to the native runtime.
        View decor = getWindow() != null ? getWindow().getDecorView() : null;
        if (decor != null) decor.post(this::dispatchNativeResize);
    }

    // Callback methods for managing the Android software keyboard
    @Override
    public boolean onKeyUp(int keyCode, KeyEvent event) {
        if (seleneSafBridge != null) seleneSafBridge.onSoftKeyUp(event);
        return super.onKeyUp(keyCode, event);
    }

    @Override
    public void onBackPressed() {
        // Do not close the application when the back button is pressed
    }

    // SAF picker results are handled exclusively by SeleneSafBridge.
    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (androidUI != null) androidUI.onNotificationPermissionResult(requestCode, grantResults);
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (seleneSafBridge != null) {
            seleneSafBridge.onActivityResult(requestCode, resultCode, data);
        }
        super.onActivityResult(requestCode, resultCode, data);
    }
}
