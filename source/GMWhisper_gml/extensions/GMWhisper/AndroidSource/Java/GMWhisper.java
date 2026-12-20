package ${YYAndroidPackageName};

import com.gamemaker.whisper.GMWhisperEngine;

// The whisper_* functions are C++ (GMWhisperInternal calls them). This class only gives the C++ side the app's included
// files and its folder.
public final class GMWhisper extends GMWhisperInternal {
    public GMWhisper() {
        GMWhisperEngine.attach(RunnerActivity.CurrentActivity);
    }
}
