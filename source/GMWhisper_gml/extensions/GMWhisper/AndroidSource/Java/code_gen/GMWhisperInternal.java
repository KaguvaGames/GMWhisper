package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMWhisperBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMWhisperInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMWhisper_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMWhisper_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMWhisper_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMWhisper_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__whisper_get_version()
    {
        return __EXT_JNI__whisper_get_version();
    }
    public String __EXT_NATIVE__whisper_get_library_version()
    {
        return __EXT_JNI__whisper_get_library_version();
    }
    public double __EXT_NATIVE__whisper_get_support()
    {
        return __EXT_JNI__whisper_get_support();
    }
    public String __EXT_NATIVE__whisper_get_support_reason()
    {
        return __EXT_JNI__whisper_get_support_reason();
    }
    public String __EXT_NATIVE__whisper_last_error()
    {
        return __EXT_JNI__whisper_last_error();
    }
    public double __EXT_NATIVE__whisper_get_languages(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__whisper_get_languages(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__whisper_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__whisper_get_stats(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__whisper_shutdown()
    {
        return __EXT_JNI__whisper_shutdown();
    }
    public double __EXT_NATIVE__whisper_model_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__whisper_model_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__whisper_model_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__whisper_model_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__whisper_model_load_vad(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__whisper_model_load_vad(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__whisper_model_load_vad_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__whisper_model_load_vad_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__whisper_model_free(double model)
    {
        return __EXT_JNI__whisper_model_free(model);
    }
    public double __EXT_NATIVE__whisper_model_get_info(double model, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__whisper_model_get_info(model, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__whisper_model_is_ready(double model)
    {
        return __EXT_JNI__whisper_model_is_ready(model);
    }
    public double __EXT_NATIVE__whisper_transcribe_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__whisper_transcribe_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__whisper_transcribe_file(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__whisper_transcribe_file(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__whisper_job_on_progress(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__whisper_job_on_progress(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__whisper_job_cancel(double job)
    {
        return __EXT_JNI__whisper_job_cancel(job);
    }
    public double __EXT_NATIVE__whisper_job_is_active(double job)
    {
        return __EXT_JNI__whisper_job_is_active(job);
    }
    public double __EXT_NATIVE__whisper_live_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__whisper_live_start(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__whisper_live_feed(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__whisper_live_feed(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__whisper_live_flush(double listener)
    {
        return __EXT_JNI__whisper_live_flush(listener);
    }
    public double __EXT_NATIVE__whisper_live_finish(double listener)
    {
        return __EXT_JNI__whisper_live_finish(listener);
    }
    public double __EXT_NATIVE__whisper_live_stop(double listener)
    {
        return __EXT_JNI__whisper_live_stop(listener);
    }
    public double __EXT_NATIVE__whisper_live_is_active(double listener)
    {
        return __EXT_JNI__whisper_live_is_active(listener);
    }
    public double __EXT_NATIVE__whisper_match_phrase(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__whisper_match_phrase(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
}