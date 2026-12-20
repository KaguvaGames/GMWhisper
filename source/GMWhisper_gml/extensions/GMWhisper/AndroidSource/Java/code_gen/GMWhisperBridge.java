package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMWhisperBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMWhisper");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMWhisper_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMWhisper_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__whisper_get_version();
    public static native String __EXT_JNI__whisper_get_library_version();
    public static native double __EXT_JNI__whisper_get_support();
    public static native String __EXT_JNI__whisper_get_support_reason();
    public static native String __EXT_JNI__whisper_last_error();
    public static native double __EXT_JNI__whisper_get_languages(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__whisper_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__whisper_shutdown();
    public static native double __EXT_JNI__whisper_model_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__whisper_model_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__whisper_model_load_vad(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__whisper_model_load_vad_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__whisper_model_free(double model);
    public static native double __EXT_JNI__whisper_model_get_info(double model, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__whisper_model_is_ready(double model);
    public static native double __EXT_JNI__whisper_transcribe_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__whisper_transcribe_file(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__whisper_job_on_progress(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__whisper_job_cancel(double job);
    public static native double __EXT_JNI__whisper_job_is_active(double job);
    public static native double __EXT_JNI__whisper_live_start(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__whisper_live_feed(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__whisper_live_flush(double listener);
    public static native double __EXT_JNI__whisper_live_finish(double listener);
    public static native double __EXT_JNI__whisper_live_stop(double listener);
    public static native double __EXT_JNI__whisper_live_is_active(double listener);
    public static native double __EXT_JNI__whisper_match_phrase(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
}