// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMWhisperInternal : NSObject
- (char*)__EXT_NATIVE__whisper_get_version;
- (char*)__EXT_NATIVE__whisper_get_library_version;
- (double)__EXT_NATIVE__whisper_get_support;
- (char*)__EXT_NATIVE__whisper_get_support_reason;
- (char*)__EXT_NATIVE__whisper_last_error;
- (double)__EXT_NATIVE__whisper_get_languages:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__whisper_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__whisper_shutdown;
- (double)__EXT_NATIVE__whisper_model_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__whisper_model_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__whisper_model_load_vad:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__whisper_model_load_vad_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__whisper_model_free:(double)model;
- (double)__EXT_NATIVE__whisper_model_get_info:(double)model arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__whisper_model_is_ready:(double)model;
- (double)__EXT_NATIVE__whisper_transcribe_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__whisper_transcribe_file:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__whisper_job_on_progress:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__whisper_job_cancel:(double)job;
- (double)__EXT_NATIVE__whisper_job_is_active:(double)job;
- (double)__EXT_NATIVE__whisper_live_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__whisper_live_feed:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__whisper_live_flush:(double)listener;
- (double)__EXT_NATIVE__whisper_live_finish:(double)listener;
- (double)__EXT_NATIVE__whisper_live_stop:(double)listener;
- (double)__EXT_NATIVE__whisper_live_is_active:(double)listener;
- (double)__EXT_NATIVE__whisper_match_phrase:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMWhisper_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMWhisper_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

