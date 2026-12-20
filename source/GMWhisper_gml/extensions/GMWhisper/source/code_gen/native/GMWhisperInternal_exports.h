// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMWhisper_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMWhisper_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__whisper_get_version();
GMEXPORT char* __EXT_NATIVE__whisper_get_library_version();
GMEXPORT double __EXT_NATIVE__whisper_get_support();
GMEXPORT char* __EXT_NATIVE__whisper_get_support_reason();
GMEXPORT char* __EXT_NATIVE__whisper_last_error();
GMEXPORT double __EXT_NATIVE__whisper_get_languages(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_get_stats(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_shutdown();
GMEXPORT double __EXT_NATIVE__whisper_model_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_model_load_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_model_load_vad(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_model_load_vad_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_model_free(double model);
GMEXPORT double __EXT_NATIVE__whisper_model_get_info(double model, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_model_is_ready(double model);
GMEXPORT double __EXT_NATIVE__whisper_transcribe_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_transcribe_file(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_job_on_progress(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_job_cancel(double job);
GMEXPORT double __EXT_NATIVE__whisper_job_is_active(double job);
GMEXPORT double __EXT_NATIVE__whisper_live_start(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_live_feed(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__whisper_live_flush(double listener);
GMEXPORT double __EXT_NATIVE__whisper_live_finish(double listener);
GMEXPORT double __EXT_NATIVE__whisper_live_stop(double listener);
GMEXPORT double __EXT_NATIVE__whisper_live_is_active(double listener);
GMEXPORT double __EXT_NATIVE__whisper_match_phrase(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);

