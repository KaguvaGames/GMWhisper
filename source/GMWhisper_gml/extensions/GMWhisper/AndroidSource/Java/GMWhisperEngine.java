package com.gamemaker.whisper;

import android.content.Context;
import android.content.res.AssetManager;

// Gives the C++ side the app's included files and its folder (src/native/wh_files.cpp)
public final class GMWhisperEngine {
    private static native void nativeAttach(AssetManager assets, String folder);

    public static void attach(Context c) {
        if (c == null) return;
        System.loadLibrary("GMWhisper");
        Context app = c.getApplicationContext();
        nativeAttach(app.getAssets(), app.getFilesDir().getAbsolutePath());
    }
}
