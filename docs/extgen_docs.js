/**
 * @function_partial whisper_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial whisper_get_library_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial whisper_get_support
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_get_support_reason
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial whisper_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial whisper_get_languages
 * @returns {Struct.WhisperLanguages}
 * @function_end
 */

/**
 * @function_partial whisper_get_stats
 * @returns {Struct.WhisperStats}
 * @function_end
 */

/**
 * @function_partial whisper_shutdown
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_model_load
 * @param {String} path
 * @param {Struct.WhisperModelOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_model_load_buffer
 * @param {Buffer} model_data
 * @param {Real} offset
 * @param {Real} size
 * @param {Struct.WhisperModelOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_model_load_vad
 * @param {Real} model
 * @param {String} path
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_model_load_vad_buffer
 * @param {Real} model
 * @param {Buffer} vad_data
 * @param {Real} offset
 * @param {Real} size
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_model_free
 * @param {Real} model
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_model_get_info
 * @param {Real} model
 * @returns {Struct.WhisperModelInfo}
 * @function_end
 */

/**
 * @function_partial whisper_model_is_ready
 * @param {Real} model
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial whisper_transcribe_buffer
 * @param {Real} model
 * @param {Buffer} sound
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} sample_rate
 * @param {Real} channels
 * @param {Real} format
 * @param {Struct.WhisperOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_transcribe_file
 * @param {Real} model
 * @param {String} path
 * @param {Struct.WhisperOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_job_on_progress
 * @param {Real} job
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_job_cancel
 * @param {Real} job
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_job_is_active
 * @param {Real} job
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial whisper_live_start
 * @param {Real} model
 * @param {Struct.WhisperLiveOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_live_feed
 * @param {Real} listener
 * @param {Buffer} sound
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_live_flush
 * @param {Real} listener
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_live_finish
 * @param {Real} listener
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_live_stop
 * @param {Real} listener
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial whisper_live_is_active
 * @param {Real} listener
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial whisper_match_phrase
 * @param {String} text
 * @param {Array[String]} phrases
 * @returns {Struct.WhisperMatch}
 * @function_end
 */

/**
 * @struct_partial WhisperModelOptions
 * @member {Real} [device]
 * @member {Real} [threads]
 * @member {Bool} [exact_word_times]
 * @struct_end
 */

/**
 * @struct_partial WhisperOptions
 * @member {String} [language]
 * @member {Bool} [translate]
 * @member {Bool} [detect_only]
 * @member {Bool} [words]
 * @member {String} [prompt]
 * @member {Array[String]} [phrases]
 * @member {Real} [vad]
 * @member {Real} [vad_threshold]
 * @member {Bool} [fast]
 * @member {Real} [beam]
 * @member {Real} [temperature]
 * @member {Bool} [retry]
 * @member {Bool} [sounds]
 * @member {Real} [max_letters]
 * @struct_end
 */

/**
 * @struct_partial WhisperModelInfo
 * @member {Real} model
 * @member {Bool} ready
 * @member {Real} status
 * @member {String} error_message
 * @member {String} model_type
 * @member {Bool} multilingual
 * @member {String} precision
 * @member {Real} vocabulary
 * @member {Real} memory_bytes
 * @member {Real} device
 * @member {String} device_name
 * @member {String} fallback_reason
 * @member {Real} threads
 * @member {Real} load_ms
 * @member {Bool} has_vad
 * @struct_end
 */

/**
 * @struct_partial WhisperWord
 * @member {String} text
 * @member {Real} start
 * @member {Real} finish
 * @member {Real} probability
 * @struct_end
 */

/**
 * @struct_partial WhisperMatch
 * @member {Real} index
 * @member {String} phrase
 * @member {Real} score
 * @struct_end
 */

/**
 * @struct_partial WhisperLanguage
 * @member {String} code
 * @member {String} name
 * @struct_end
 */

/**
 * @struct_partial WhisperStats
 * @member {Real} models
 * @member {Real} jobs
 * @member {Real} listeners
 * @struct_end
 */

/**
 * @struct_partial WhisperLiveOptions
 * @member {Real} [sample_rate]
 * @member {Real} [channels]
 * @member {Real} [format]
 * @member {Real} [silence_ms]
 * @member {Real} [min_speech_ms]
 * @member {Real} [max_speech_seconds]
 * @member {Real} [partial_ms]
 * @member {Bool} [report_level]
 * @member {Struct.WhisperOptions} [transcribe]
 * @struct_end
 */

/**
 * @struct_partial WhisperSegment
 * @member {Real} index
 * @member {String} text
 * @member {Real} start
 * @member {Real} finish
 * @member {Real} probability
 * @member {Real} no_speech
 * @member {Array[Struct.WhisperWord]} words
 * @struct_end
 */

/**
 * @struct_partial WhisperLanguages
 * @member {Array[Struct.WhisperLanguage]} languages
 * @struct_end
 */

/**
 * @struct_partial WhisperResult
 * @member {Real} job
 * @member {Real} status
 * @member {String} error_message
 * @member {String} text
 * @member {String} language
 * @member {Real} language_probability
 * @member {Bool} speech
 * @member {Array[Struct.WhisperSegment]} segments
 * @member {Real} phrase
 * @member {String} phrase_text
 * @member {Real} phrase_score
 * @member {Array[Real]} phrase_scores
 * @member {Real} audio_seconds
 * @member {Real} process_ms
 * @struct_end
 */

/**
 * @struct_partial WhisperProgressInfo
 * @member {Real} job
 * @member {Real} kind
 * @member {Real} progress
 * @member {Struct.WhisperSegment} segment
 * @struct_end
 */

/**
 * @struct_partial WhisperLiveInfo
 * @member {Real} listener
 * @member {Real} kind
 * @member {Real} utterance
 * @member {String} text
 * @member {Real} level
 * @member {Real} speech_probability
 * @member {Real} start
 * @member {Real} delay_seconds
 * @member {Struct.WhisperResult} result
 * @struct_end
 */

/**
 * @enum_partial WhisperStatus
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member FileNotFound
 * @member LoadFailed
 * @member OutOfMemory
 * @member NotSupported
 * @member Cancelled
 * @member Failed
 * @member BadAudio
 * @member NoVoiceModel
 * @enum_end
 */

/**
 * @enum_partial WhisperFormat
 * @member S16
 * @member F32
 * @member U8
 * @enum_end
 */

/**
 * @enum_partial WhisperVad
 * @member None
 * @member Energy
 * @member Silero
 * @enum_end
 */

/**
 * @enum_partial WhisperDevice
 * @member Processor
 * @member Graphics
 * @enum_end
 */

/**
 * @enum_partial WhisperEvent
 * @member SpeechStarted
 * @member Partial
 * @member Final
 * @member Level
 * @member Stopped
 * @enum_end
 */

/**
 * @enum_partial WhisperProgress
 * @member Percent
 * @member Segment
 * @enum_end
 */

