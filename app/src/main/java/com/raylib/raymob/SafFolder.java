/*
 *  raymob License (MIT)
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

package com.raylib.raymob;

import android.app.Activity;
import android.app.NativeActivity;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.database.Cursor;
import android.net.Uri;
import android.provider.DocumentsContract;
import android.util.Log;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.List;

/**
 * Storage Access Framework helper for RayMob native code (saf.c).
 *
 * Field name on NativeLoader must remain "safFolder" (see saf.c JNI).
 *
 * Usage from Lua:
 *   rm.OpenFolder()  -- opens the system folder picker
 * After the user picks a folder, native VFS mounts it automatically
 * (alias = folder display name), e.g. Documents:save.dat
 */
public class SafFolder {

    private static final String TAG = "RaymobSAF";
    private static final int REQUEST_OPEN_TREE = 0x524D4F54; // 'RMOT'
    private static final String PREFS = "raymob_saf";
    private static final String KEY_MOUNTS = "mounts";

    private final NativeActivity activity;

    /** Pending URI if native callback is not linked yet (poll fallback). */
    private String pendingResultUri = null;

    /**
     * Implemented in native saf.c.
     * Mounts the tree URI into the VFS as soon as the user picks a folder.
     */
    public native void nativeOnSafFolderPicked(String treeUri);
    public native void nativeOnSafFolderCancelled();

    public SafFolder(Context context) {
        this.activity = (NativeActivity) context;
    }

    /* ============================================================
     * Picker (called from JNI / RaymobOpenFolder)
     * ============================================================ */

    public void openPicker() {
        /* MUST run on UI thread — JNI calls from the native game thread
         * otherwise fail silently and the system picker never appears. */
        activity.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                try {
                    // Never reuse a result from a previous picker session.
                    pendingResultUri = null;

                    Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE);
                    intent.addFlags(
                            Intent.FLAG_GRANT_READ_URI_PERMISSION
                                    | Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                                    | Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
                                    | Intent.FLAG_GRANT_PREFIX_URI_PERMISSION
                    );
                    activity.startActivityForResult(intent, REQUEST_OPEN_TREE);
                    Log.i(TAG, "Folder picker launched (UI thread)");
                } catch (Exception e) {
                    Log.e(TAG, "openPicker failed", e);
                }
            }
        });
    }

    /**
     * Forward from NativeLoader.onActivityResult.
     */
    public void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode != REQUEST_OPEN_TREE) {
            return;
        }

        if (resultCode != Activity.RESULT_OK || data == null || data.getData() == null) {
            pendingResultUri = null;
            Log.i(TAG, "Folder picker cancelled or failed");
            try {
                nativeOnSafFolderCancelled();
            } catch (UnsatisfiedLinkError e) {
                Log.w(TAG, "nativeOnSafFolderCancelled not linked", e);
            }
            return;
        }

        String uri = data.getData().toString();
        Log.i(TAG, "Folder picked: " + uri);

        /*
         * Always keep the URI in pendingResultUri so native RaymobSafPump /
         * pollResult() can mount even if the direct JNI call fails or races
         * with the native thread. pollResult() clears it once consumed.
         */
        pendingResultUri = uri;

        // Persist permission ASAP (before native mount)
        takePersistablePermission(uri);

        try {
            nativeOnSafFolderPicked(uri);
        } catch (UnsatisfiedLinkError e) {
            Log.w(TAG, "nativeOnSafFolderPicked not linked; poll fallback active", e);
        } catch (Exception e) {
            Log.e(TAG, "nativeOnSafFolderPicked failed", e);
        }
    }

    /**
     * Called from native RaymobPollOpenFolder / RaymobSafPump.
     * Returns the URI once, then clears it.
     */
    public String pollResult() {
        String uri = pendingResultUri;
        pendingResultUri = null;
        return uri;
    }

    /* ============================================================
     * Permissions / display name
     * ============================================================ */

    public boolean takePersistablePermission(String treeUri) {
        try {
            Uri uri = Uri.parse(treeUri);
            final int flags =
                    Intent.FLAG_GRANT_READ_URI_PERMISSION
                            | Intent.FLAG_GRANT_WRITE_URI_PERMISSION;
            activity.getContentResolver().takePersistableUriPermission(uri, flags);
            return true;
        } catch (Exception e) {
            Log.e(TAG, "takePersistablePermission failed", e);
            return false;
        }
    }

    public String getDisplayName(String treeUri) {
        try {
            Uri uri = Uri.parse(treeUri);
            String docId = DocumentsContract.getTreeDocumentId(uri);
            Uri docUri = DocumentsContract.buildDocumentUriUsingTree(uri, docId);
            Cursor c = activity.getContentResolver().query(
                    docUri,
                    new String[]{DocumentsContract.Document.COLUMN_DISPLAY_NAME},
                    null, null, null
            );
            if (c != null) {
                try {
                    if (c.moveToFirst()) {
                        String name = c.getString(0);
                        if (name != null && !name.isEmpty()) {
                            return name;
                        }
                    }
                } finally {
                    c.close();
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "getDisplayName failed", e);
        }
        return "folder";
    }

    /* ============================================================
     * Persistence (SharedPreferences)
     * ============================================================ */

    public void saveMounts(String data) {
        SharedPreferences sp = activity.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        sp.edit().putString(KEY_MOUNTS, data != null ? data : "").apply();
    }

    public String loadMounts() {
        SharedPreferences sp = activity.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        return sp.getString(KEY_MOUNTS, "");
    }

    /* ============================================================
     * Document path helpers
     * ============================================================ */

    private Uri treeUri(String tree) {
        return Uri.parse(tree);
    }

    private Uri childDocumentUri(String tree, String relativePath) throws Exception {
        Uri treeU = treeUri(tree);
        String docId = DocumentsContract.getTreeDocumentId(treeU);

        if (relativePath == null || relativePath.isEmpty() || relativePath.equals("/")) {
            return DocumentsContract.buildDocumentUriUsingTree(treeU, docId);
        }

        String[] parts = relativePath.replace("\\", "/").split("/");
        String currentId = docId;

        for (String part : parts) {
            if (part == null || part.isEmpty()) {
                continue;
            }

            Uri children = DocumentsContract.buildChildDocumentsUriUsingTree(treeU, currentId);
            String nextId = null;

            Cursor c = activity.getContentResolver().query(
                    children,
                    new String[]{
                            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                            DocumentsContract.Document.COLUMN_DISPLAY_NAME
                    },
                    null, null, null
            );

            if (c != null) {
                try {
                    while (c.moveToNext()) {
                        String name = c.getString(1);
                        if (part.equals(name)) {
                            nextId = c.getString(0);
                            break;
                        }
                    }
                } finally {
                    c.close();
                }
            }

            if (nextId == null) {
                throw new IllegalArgumentException("Not found: " + part);
            }
            currentId = nextId;
        }

        return DocumentsContract.buildDocumentUriUsingTree(treeU, currentId);
    }

    /* ============================================================
     * File IO (called from saf.c JNI)
     * ============================================================ */

    public boolean fileExists(String tree, String relativePath) {
        try {
            Uri doc = childDocumentUri(tree, relativePath);
            Cursor c = activity.getContentResolver().query(
                    doc,
                    new String[]{DocumentsContract.Document.COLUMN_DOCUMENT_ID},
                    null, null, null
            );
            if (c == null) {
                return false;
            }
            try {
                return c.moveToFirst();
            } finally {
                c.close();
            }
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * Cheap change stamp for hot reload (mtime + size).
     * Returns -1 when the document does not exist.
     */
    public long fileStamp(String tree, String relativePath) {
        try {
            Uri doc = childDocumentUri(tree, relativePath);
            Cursor c = activity.getContentResolver().query(
                    doc,
                    new String[]{
                            DocumentsContract.Document.COLUMN_LAST_MODIFIED,
                            DocumentsContract.Document.COLUMN_SIZE
                    },
                    null, null, null
            );
            if (c == null) {
                return -1L;
            }
            try {
                if (!c.moveToFirst()) {
                    return -1L;
                }
                long modified = c.isNull(0) ? 0L : c.getLong(0);
                long size = c.isNull(1) ? 0L : c.getLong(1);
                return modified * 1000003L + size;
            } finally {
                c.close();
            }
        } catch (Exception e) {
            return -1L;
        }
    }

    public byte[] readFile(String tree, String relativePath) {
        try {
            Uri doc = childDocumentUri(tree, relativePath);
            InputStream in = activity.getContentResolver().openInputStream(doc);
            if (in == null) {
                return null;
            }
            try {
                ByteArrayOutputStream bos = new ByteArrayOutputStream();
                byte[] buf = new byte[8192];
                int n;
                while ((n = in.read(buf)) >= 0) {
                    bos.write(buf, 0, n);
                }
                return bos.toByteArray();
            } finally {
                in.close();
            }
        } catch (Exception e) {
            Log.e(TAG, "readFile failed: " + relativePath, e);
            return null;
        }
    }

    public boolean writeFile(String tree, String relativePath, byte[] data) {
        try {
            Uri treeU = treeUri(tree);
            String parentPath = "";
            String fileName = relativePath;

            int slash = relativePath.lastIndexOf('/');
            if (slash >= 0) {
                parentPath = relativePath.substring(0, slash);
                fileName = relativePath.substring(slash + 1);
            }

            String parentId = DocumentsContract.getTreeDocumentId(treeU);

            // Ensure parent directories exist
            if (parentPath != null && !parentPath.isEmpty()) {
                String[] parts = parentPath.split("/");
                for (String part : parts) {
                    if (part.isEmpty()) {
                        continue;
                    }

                    Uri children = DocumentsContract.buildChildDocumentsUriUsingTree(treeU, parentId);
                    String found = null;

                    Cursor c = activity.getContentResolver().query(
                            children,
                            new String[]{
                                    DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                                    DocumentsContract.Document.COLUMN_DISPLAY_NAME
                            },
                            null, null, null
                    );

                    if (c != null) {
                        try {
                            while (c.moveToNext()) {
                                if (part.equals(c.getString(1))) {
                                    found = c.getString(0);
                                    break;
                                }
                            }
                        } finally {
                            c.close();
                        }
                    }

                    if (found == null) {
                        Uri parentDoc = DocumentsContract.buildDocumentUriUsingTree(treeU, parentId);
                        Uri created = DocumentsContract.createDocument(
                                activity.getContentResolver(),
                                parentDoc,
                                DocumentsContract.Document.MIME_TYPE_DIR,
                                part
                        );
                        if (created == null) {
                            return false;
                        }
                        found = DocumentsContract.getDocumentId(created);
                    }
                    parentId = found;
                }
            }

            Uri parentDoc = DocumentsContract.buildDocumentUriUsingTree(treeU, parentId);

            // Find or create file
            Uri children = DocumentsContract.buildChildDocumentsUriUsingTree(treeU, parentId);
            String fileId = null;

            Cursor c = activity.getContentResolver().query(
                    children,
                    new String[]{
                            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                            DocumentsContract.Document.COLUMN_DISPLAY_NAME
                    },
                    null, null, null
            );

            if (c != null) {
                try {
                    while (c.moveToNext()) {
                        if (fileName.equals(c.getString(1))) {
                            fileId = c.getString(0);
                            break;
                        }
                    }
                } finally {
                    c.close();
                }
            }

            Uri fileUri;
            if (fileId != null) {
                fileUri = DocumentsContract.buildDocumentUriUsingTree(treeU, fileId);
            } else {
                fileUri = DocumentsContract.createDocument(
                        activity.getContentResolver(),
                        parentDoc,
                        "application/octet-stream",
                        fileName
                );
            }

            if (fileUri == null) {
                return false;
            }

            OutputStream out = activity.getContentResolver().openOutputStream(fileUri, "wt");
            if (out == null) {
                return false;
            }
            try {
                if (data != null && data.length > 0) {
                    out.write(data);
                }
                out.flush();
            } finally {
                out.close();
            }
            return true;
        } catch (Exception e) {
            Log.e(TAG, "writeFile failed: " + relativePath, e);
            return false;
        }
    }

    public String[] listDirectory(String tree, String relativePath) {
        try {
            Uri treeU = treeUri(tree);
            String docId = DocumentsContract.getTreeDocumentId(treeU);

            if (relativePath != null && !relativePath.isEmpty()) {
                Uri doc = childDocumentUri(tree, relativePath);
                docId = DocumentsContract.getDocumentId(doc);
            }

            Uri children = DocumentsContract.buildChildDocumentsUriUsingTree(treeU, docId);
            Cursor c = activity.getContentResolver().query(
                    children,
                    new String[]{DocumentsContract.Document.COLUMN_DISPLAY_NAME},
                    null, null, null
            );

            List<String> names = new ArrayList<>();
            if (c != null) {
                try {
                    while (c.moveToNext()) {
                        String name = c.getString(0);
                        if (name != null) {
                            names.add(name);
                        }
                    }
                } finally {
                    c.close();
                }
            }
            return names.toArray(new String[0]);
        } catch (Exception e) {
            Log.e(TAG, "listDirectory failed", e);
            return new String[0];
        }
    }

    public boolean makeDirectory(String tree, String relativePath) {
        try {
            if (relativePath == null || relativePath.isEmpty()) {
                return true;
            }

            Uri treeU = treeUri(tree);
            String parentId = DocumentsContract.getTreeDocumentId(treeU);
            String[] parts = relativePath.replace("\\", "/").split("/");

            for (String part : parts) {
                if (part.isEmpty()) {
                    continue;
                }

                Uri children = DocumentsContract.buildChildDocumentsUriUsingTree(treeU, parentId);
                String found = null;

                Cursor c = activity.getContentResolver().query(
                        children,
                        new String[]{
                                DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                                DocumentsContract.Document.COLUMN_DISPLAY_NAME
                        },
                        null, null, null
                );

                if (c != null) {
                    try {
                        while (c.moveToNext()) {
                            if (part.equals(c.getString(1))) {
                                found = c.getString(0);
                                break;
                            }
                        }
                    } finally {
                        c.close();
                    }
                }

                if (found == null) {
                    Uri parentDoc = DocumentsContract.buildDocumentUriUsingTree(treeU, parentId);
                    Uri created = DocumentsContract.createDocument(
                            activity.getContentResolver(),
                            parentDoc,
                            DocumentsContract.Document.MIME_TYPE_DIR,
                            part
                    );
                    if (created == null) {
                        return false;
                    }
                    found = DocumentsContract.getDocumentId(created);
                }
                parentId = found;
            }
            return true;
        } catch (Exception e) {
            Log.e(TAG, "makeDirectory failed", e);
            return false;
        }
    }

    public boolean deleteFile(String tree, String relativePath) {
        try {
            Uri doc = childDocumentUri(tree, relativePath);
            return DocumentsContract.deleteDocument(activity.getContentResolver(), doc);
        } catch (Exception e) {
            Log.e(TAG, "deleteFile failed", e);
            return false;
        }
    }

    /* ============================================================
     * Application restart
     * ============================================================ */

    /**
     * Restarts the whole application process.
     *
     * A relaunch is scheduled through AlarmManager before the process
     * is killed, so the app always comes back even when the native
     * thread terminates together with the process.
     *
     * Called from native code through saf.c (RaymobRestartApp).
     */
    public void restartApp() {
        try {
            Context context = activity.getApplicationContext();
            Intent intent = context.getPackageManager()
                    .getLaunchIntentForPackage(context.getPackageName());

            if (intent != null) {
                intent.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP
                        | Intent.FLAG_ACTIVITY_CLEAR_TASK
                        | Intent.FLAG_ACTIVITY_NEW_TASK);

                int flags = android.os.Build.VERSION.SDK_INT >= 23
                        ? android.app.PendingIntent.FLAG_CANCEL_CURRENT
                            | android.app.PendingIntent.FLAG_IMMUTABLE
                        : android.app.PendingIntent.FLAG_CANCEL_CURRENT;

                android.app.PendingIntent pending = android.app.PendingIntent.getActivity(
                        context, 0, intent, flags);

                android.app.AlarmManager alarm = (android.app.AlarmManager)
                        context.getSystemService(Context.ALARM_SERVICE);

                if (alarm != null) {
                    alarm.set(android.app.AlarmManager.RTC,
                            System.currentTimeMillis() + 300L, pending);
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "restartApp failed", e);
        }

        try {
            activity.runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    try {
                        activity.finishAffinity();
                    } catch (Exception ignored) {
                        // The process is killed right after.
                    }
                }
            });
        } catch (Exception e) {
            Log.e(TAG, "restartApp finish failed", e);
        }

        android.os.Process.killProcess(android.os.Process.myPid());
    }
}
