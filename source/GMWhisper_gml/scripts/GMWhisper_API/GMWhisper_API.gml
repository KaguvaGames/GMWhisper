// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum WhisperStatus
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    FileNotFound = -3,
    LoadFailed = -4,
    OutOfMemory = -5,
    NotSupported = -6,
    Cancelled = -7,
    Failed = -8,
    BadAudio = -9,
    NoVoiceModel = -10
}

enum WhisperFormat
{
    S16 = 0,
    F32 = 1,
    U8 = 2
}

enum WhisperVad
{
    None = 0,
    Energy = 1,
    Silero = 2
}

enum WhisperDevice
{
    Processor = 0,
    Graphics = 1
}

enum WhisperEvent
{
    SpeechStarted = 1,
    Partial = 2,
    Final = 3,
    Level = 4,
    Stopped = 5
}

enum WhisperProgress
{
    Percent = 1,
    Segment = 2
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.WhisperModelOptions}
 */
function WhisperModelOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4067526892;

    self.device = undefined;
    self.threads = undefined;
    self.exact_word_times = undefined;

}

/**
 * @returns {Struct.WhisperOptions}
 */
function WhisperOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3698830397;

    self.language = undefined;
    self.translate = undefined;
    self.detect_only = undefined;
    self.words = undefined;
    self.prompt = undefined;
    self.phrases = undefined;
    self.vad = undefined;
    self.vad_threshold = undefined;
    self.fast = undefined;
    self.beam = undefined;
    self.temperature = undefined;
    self.retry = undefined;
    self.sounds = undefined;
    self.max_letters = undefined;

}

/**
 * @returns {Struct.WhisperModelInfo}
 */
function WhisperModelInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4136846298;

    self.model = undefined;
    self.ready = undefined;
    self.status = undefined;
    self.error_message = undefined;
    self.model_type = undefined;
    self.multilingual = undefined;
    self.precision = undefined;
    self.vocabulary = undefined;
    self.memory_bytes = undefined;
    self.device = undefined;
    self.device_name = undefined;
    self.fallback_reason = undefined;
    self.threads = undefined;
    self.load_ms = undefined;
    self.has_vad = undefined;

}

/**
 * @returns {Struct.WhisperWord}
 */
function WhisperWord() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1095057333;

    self.text = undefined;
    self.start = undefined;
    self.finish = undefined;
    self.probability = undefined;

}

/**
 * @returns {Struct.WhisperMatch}
 */
function WhisperMatch() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3606188814;

    self.index = undefined;
    self.phrase = undefined;
    self.score = undefined;

}

/**
 * @returns {Struct.WhisperLanguage}
 */
function WhisperLanguage() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1483943971;

    self.code = undefined;
    self.name = undefined;

}

/**
 * @returns {Struct.WhisperStats}
 */
function WhisperStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1425939652;

    self.models = undefined;
    self.jobs = undefined;
    self.listeners = undefined;

}

/**
 * @returns {Struct.WhisperLiveOptions}
 */
function WhisperLiveOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 514133731;

    self.sample_rate = undefined;
    self.channels = undefined;
    self.format = undefined;
    self.silence_ms = undefined;
    self.min_speech_ms = undefined;
    self.max_speech_seconds = undefined;
    self.partial_ms = undefined;
    self.report_level = undefined;
    self.transcribe = undefined;

}

/**
 * @returns {Struct.WhisperSegment}
 */
function WhisperSegment() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3631266078;

    self.index = undefined;
    self.text = undefined;
    self.start = undefined;
    self.finish = undefined;
    self.probability = undefined;
    self.no_speech = undefined;
    self.words = undefined;

}

/**
 * @returns {Struct.WhisperLanguages}
 */
function WhisperLanguages() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2371161584;

    self.languages = undefined;

}

/**
 * @returns {Struct.WhisperResult}
 */
function WhisperResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4135455772;

    self.job = undefined;
    self.status = undefined;
    self.error_message = undefined;
    self.text = undefined;
    self.language = undefined;
    self.language_probability = undefined;
    self.speech = undefined;
    self.segments = undefined;
    self.phrase = undefined;
    self.phrase_text = undefined;
    self.phrase_score = undefined;
    self.phrase_scores = undefined;
    self.audio_seconds = undefined;
    self.process_ms = undefined;

}

/**
 * @returns {Struct.WhisperProgressInfo}
 */
function WhisperProgressInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 792440510;

    self.job = undefined;
    self.kind = undefined;
    self.progress = undefined;
    self.segment = undefined;

}

/**
 * @returns {Struct.WhisperLiveInfo}
 */
function WhisperLiveInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2795053299;

    self.listener = undefined;
    self.kind = undefined;
    self.utterance = undefined;
    self.text = undefined;
    self.level = undefined;
    self.speech_probability = undefined;
    self.start = undefined;
    self.delay_seconds = undefined;
    self.result = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __WhisperModelOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperModelOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperModelOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: device, type: optional<Int32>
        if (is_undefined(self.device))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.device)) show_error($"{_where} :: self.device expected number", true);
            buffer_write(_buffer, buffer_s32, self.device);
        }

        // field: threads, type: optional<Int32>
        if (is_undefined(self.threads))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
            buffer_write(_buffer, buffer_s32, self.threads);
        }

        // field: exact_word_times, type: optional<Bool>
        if (is_undefined(self.exact_word_times))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.exact_word_times)) show_error($"{_where} :: self.exact_word_times expected bool", true);
            buffer_write(_buffer, buffer_bool, self.exact_word_times);
        }

    }
}

/**
 * @func __WhisperModelOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperModelOptions}
 * @ignore
 */
function __WhisperModelOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperModelOptions();
    with (_inst)
    {
        // field: device, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.device = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.device = undefined;
        }

        // field: threads, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.threads = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.threads = undefined;
        }

        // field: exact_word_times, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.exact_word_times = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.exact_word_times = undefined;
        }

    }

    return _inst;
}

/**
 * @func __WhisperOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: language, type: optional<String>
        if (is_undefined(self.language))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.language)) show_error($"{_where} :: self.language expected string", true);
            __whisper_put_text(_buffer, self.language);
        }

        // field: translate, type: optional<Bool>
        if (is_undefined(self.translate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.translate)) show_error($"{_where} :: self.translate expected bool", true);
            buffer_write(_buffer, buffer_bool, self.translate);
        }

        // field: detect_only, type: optional<Bool>
        if (is_undefined(self.detect_only))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.detect_only)) show_error($"{_where} :: self.detect_only expected bool", true);
            buffer_write(_buffer, buffer_bool, self.detect_only);
        }

        // field: words, type: optional<Bool>
        if (is_undefined(self.words))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.words)) show_error($"{_where} :: self.words expected bool", true);
            buffer_write(_buffer, buffer_bool, self.words);
        }

        // field: prompt, type: optional<String>
        if (is_undefined(self.prompt))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.prompt)) show_error($"{_where} :: self.prompt expected string", true);
            __whisper_put_text(_buffer, self.prompt);
        }

        // field: phrases, type: optional<String[]>
        if (is_undefined(self.phrases))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.phrases)) show_error($"{_where} :: self.phrases expected array", true);
            var __length__ = array_length(self.phrases);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.phrases[_i])) show_error($"{_where} :: self.phrases[_i] expected string", true);
                __whisper_put_text(_buffer, self.phrases[_i]);
            }
        }

        // field: vad, type: optional<Int32>
        if (is_undefined(self.vad))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.vad)) show_error($"{_where} :: self.vad expected number", true);
            buffer_write(_buffer, buffer_s32, self.vad);
        }

        // field: vad_threshold, type: optional<Float64>
        if (is_undefined(self.vad_threshold))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.vad_threshold)) show_error($"{_where} :: self.vad_threshold expected number", true);
            buffer_write(_buffer, buffer_f64, self.vad_threshold);
        }

        // field: fast, type: optional<Bool>
        if (is_undefined(self.fast))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.fast)) show_error($"{_where} :: self.fast expected bool", true);
            buffer_write(_buffer, buffer_bool, self.fast);
        }

        // field: beam, type: optional<Int32>
        if (is_undefined(self.beam))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.beam)) show_error($"{_where} :: self.beam expected number", true);
            buffer_write(_buffer, buffer_s32, self.beam);
        }

        // field: temperature, type: optional<Float64>
        if (is_undefined(self.temperature))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.temperature)) show_error($"{_where} :: self.temperature expected number", true);
            buffer_write(_buffer, buffer_f64, self.temperature);
        }

        // field: retry, type: optional<Bool>
        if (is_undefined(self.retry))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.retry)) show_error($"{_where} :: self.retry expected bool", true);
            buffer_write(_buffer, buffer_bool, self.retry);
        }

        // field: sounds, type: optional<Bool>
        if (is_undefined(self.sounds))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.sounds)) show_error($"{_where} :: self.sounds expected bool", true);
            buffer_write(_buffer, buffer_bool, self.sounds);
        }

        // field: max_letters, type: optional<Int32>
        if (is_undefined(self.max_letters))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_letters)) show_error($"{_where} :: self.max_letters expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_letters);
        }

    }
}

/**
 * @func __WhisperOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperOptions}
 * @ignore
 */
function __WhisperOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperOptions();
    with (_inst)
    {
        // field: language, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.language = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.language = undefined;
        }

        // field: translate, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.translate = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.translate = undefined;
        }

        // field: detect_only, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.detect_only = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.detect_only = undefined;
        }

        // field: words, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.words = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.words = undefined;
        }

        // field: prompt, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.prompt = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.prompt = undefined;
        }

        // field: phrases, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.phrases = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.phrases[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.phrases = undefined;
        }

        // field: vad, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.vad = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.vad = undefined;
        }

        // field: vad_threshold, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.vad_threshold = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.vad_threshold = undefined;
        }

        // field: fast, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.fast = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.fast = undefined;
        }

        // field: beam, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.beam = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.beam = undefined;
        }

        // field: temperature, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.temperature = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.temperature = undefined;
        }

        // field: retry, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.retry = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.retry = undefined;
        }

        // field: sounds, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sounds = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.sounds = undefined;
        }

        // field: max_letters, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_letters = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_letters = undefined;
        }

    }

    return _inst;
}

/**
 * @func __WhisperModelInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperModelInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperModelInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: model, type: Int32
        if (!is_numeric(self.model)) show_error($"{_where} :: self.model expected number", true);
        buffer_write(_buffer, buffer_s32, self.model);

        // field: ready, type: Bool
        if (!is_bool(self.ready)) show_error($"{_where} :: self.ready expected bool", true);
        buffer_write(_buffer, buffer_bool, self.ready);

        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: error_message, type: String
        if (!is_string(self.error_message)) show_error($"{_where} :: self.error_message expected string", true);
        __whisper_put_text(_buffer, self.error_message);

        // field: model_type, type: String
        if (!is_string(self.model_type)) show_error($"{_where} :: self.model_type expected string", true);
        __whisper_put_text(_buffer, self.model_type);

        // field: multilingual, type: Bool
        if (!is_bool(self.multilingual)) show_error($"{_where} :: self.multilingual expected bool", true);
        buffer_write(_buffer, buffer_bool, self.multilingual);

        // field: precision, type: String
        if (!is_string(self.precision)) show_error($"{_where} :: self.precision expected string", true);
        __whisper_put_text(_buffer, self.precision);

        // field: vocabulary, type: Int32
        if (!is_numeric(self.vocabulary)) show_error($"{_where} :: self.vocabulary expected number", true);
        buffer_write(_buffer, buffer_s32, self.vocabulary);

        // field: memory_bytes, type: Float64
        if (!is_numeric(self.memory_bytes)) show_error($"{_where} :: self.memory_bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.memory_bytes);

        // field: device, type: Int32
        if (!is_numeric(self.device)) show_error($"{_where} :: self.device expected number", true);
        buffer_write(_buffer, buffer_s32, self.device);

        // field: device_name, type: String
        if (!is_string(self.device_name)) show_error($"{_where} :: self.device_name expected string", true);
        __whisper_put_text(_buffer, self.device_name);

        // field: fallback_reason, type: String
        if (!is_string(self.fallback_reason)) show_error($"{_where} :: self.fallback_reason expected string", true);
        __whisper_put_text(_buffer, self.fallback_reason);

        // field: threads, type: Int32
        if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
        buffer_write(_buffer, buffer_s32, self.threads);

        // field: load_ms, type: Float64
        if (!is_numeric(self.load_ms)) show_error($"{_where} :: self.load_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.load_ms);

        // field: has_vad, type: Bool
        if (!is_bool(self.has_vad)) show_error($"{_where} :: self.has_vad expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_vad);

    }
}

/**
 * @func __WhisperModelInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperModelInfo}
 * @ignore
 */
function __WhisperModelInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperModelInfo();
    with (_inst)
    {
        // field: model, type: Int32
        self.model = buffer_read(_buffer, buffer_s32);

        // field: ready, type: Bool
        self.ready = bool(buffer_read(_buffer, buffer_bool));

        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: error_message, type: String
        buffer_read(_buffer, buffer_u32);
        self.error_message = buffer_read(_buffer, buffer_string);

        // field: model_type, type: String
        buffer_read(_buffer, buffer_u32);
        self.model_type = buffer_read(_buffer, buffer_string);

        // field: multilingual, type: Bool
        self.multilingual = bool(buffer_read(_buffer, buffer_bool));

        // field: precision, type: String
        buffer_read(_buffer, buffer_u32);
        self.precision = buffer_read(_buffer, buffer_string);

        // field: vocabulary, type: Int32
        self.vocabulary = buffer_read(_buffer, buffer_s32);

        // field: memory_bytes, type: Float64
        self.memory_bytes = buffer_read(_buffer, buffer_f64);

        // field: device, type: Int32
        self.device = buffer_read(_buffer, buffer_s32);

        // field: device_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.device_name = buffer_read(_buffer, buffer_string);

        // field: fallback_reason, type: String
        buffer_read(_buffer, buffer_u32);
        self.fallback_reason = buffer_read(_buffer, buffer_string);

        // field: threads, type: Int32
        self.threads = buffer_read(_buffer, buffer_s32);

        // field: load_ms, type: Float64
        self.load_ms = buffer_read(_buffer, buffer_f64);

        // field: has_vad, type: Bool
        self.has_vad = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __WhisperWord_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperWord} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperWord_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        __whisper_put_text(_buffer, self.text);

        // field: start, type: Float64
        if (!is_numeric(self.start)) show_error($"{_where} :: self.start expected number", true);
        buffer_write(_buffer, buffer_f64, self.start);

        // field: finish, type: Float64
        if (!is_numeric(self.finish)) show_error($"{_where} :: self.finish expected number", true);
        buffer_write(_buffer, buffer_f64, self.finish);

        // field: probability, type: Float64
        if (!is_numeric(self.probability)) show_error($"{_where} :: self.probability expected number", true);
        buffer_write(_buffer, buffer_f64, self.probability);

    }
}

/**
 * @func __WhisperWord_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperWord}
 * @ignore
 */
function __WhisperWord_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperWord();
    with (_inst)
    {
        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

        // field: start, type: Float64
        self.start = buffer_read(_buffer, buffer_f64);

        // field: finish, type: Float64
        self.finish = buffer_read(_buffer, buffer_f64);

        // field: probability, type: Float64
        self.probability = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __WhisperMatch_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperMatch} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperMatch_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: index, type: Int32
        if (!is_numeric(self.index)) show_error($"{_where} :: self.index expected number", true);
        buffer_write(_buffer, buffer_s32, self.index);

        // field: phrase, type: String
        if (!is_string(self.phrase)) show_error($"{_where} :: self.phrase expected string", true);
        __whisper_put_text(_buffer, self.phrase);

        // field: score, type: Float64
        if (!is_numeric(self.score)) show_error($"{_where} :: self.score expected number", true);
        buffer_write(_buffer, buffer_f64, self.score);

    }
}

/**
 * @func __WhisperMatch_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperMatch}
 * @ignore
 */
function __WhisperMatch_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperMatch();
    with (_inst)
    {
        // field: index, type: Int32
        self.index = buffer_read(_buffer, buffer_s32);

        // field: phrase, type: String
        buffer_read(_buffer, buffer_u32);
        self.phrase = buffer_read(_buffer, buffer_string);

        // field: score, type: Float64
        self.score = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __WhisperLanguage_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperLanguage} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperLanguage_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: code, type: String
        if (!is_string(self.code)) show_error($"{_where} :: self.code expected string", true);
        __whisper_put_text(_buffer, self.code);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        __whisper_put_text(_buffer, self.name);

    }
}

/**
 * @func __WhisperLanguage_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperLanguage}
 * @ignore
 */
function __WhisperLanguage_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperLanguage();
    with (_inst)
    {
        // field: code, type: String
        buffer_read(_buffer, buffer_u32);
        self.code = buffer_read(_buffer, buffer_string);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __WhisperStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: models, type: Int32
        if (!is_numeric(self.models)) show_error($"{_where} :: self.models expected number", true);
        buffer_write(_buffer, buffer_s32, self.models);

        // field: jobs, type: Int32
        if (!is_numeric(self.jobs)) show_error($"{_where} :: self.jobs expected number", true);
        buffer_write(_buffer, buffer_s32, self.jobs);

        // field: listeners, type: Int32
        if (!is_numeric(self.listeners)) show_error($"{_where} :: self.listeners expected number", true);
        buffer_write(_buffer, buffer_s32, self.listeners);

    }
}

/**
 * @func __WhisperStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperStats}
 * @ignore
 */
function __WhisperStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperStats();
    with (_inst)
    {
        // field: models, type: Int32
        self.models = buffer_read(_buffer, buffer_s32);

        // field: jobs, type: Int32
        self.jobs = buffer_read(_buffer, buffer_s32);

        // field: listeners, type: Int32
        self.listeners = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __WhisperLiveOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperLiveOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperLiveOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: sample_rate, type: optional<Int32>
        if (is_undefined(self.sample_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.sample_rate)) show_error($"{_where} :: self.sample_rate expected number", true);
            buffer_write(_buffer, buffer_s32, self.sample_rate);
        }

        // field: channels, type: optional<Int32>
        if (is_undefined(self.channels))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.channels)) show_error($"{_where} :: self.channels expected number", true);
            buffer_write(_buffer, buffer_s32, self.channels);
        }

        // field: format, type: optional<Int32>
        if (is_undefined(self.format))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.format)) show_error($"{_where} :: self.format expected number", true);
            buffer_write(_buffer, buffer_s32, self.format);
        }

        // field: silence_ms, type: optional<Int32>
        if (is_undefined(self.silence_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.silence_ms)) show_error($"{_where} :: self.silence_ms expected number", true);
            buffer_write(_buffer, buffer_s32, self.silence_ms);
        }

        // field: min_speech_ms, type: optional<Int32>
        if (is_undefined(self.min_speech_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.min_speech_ms)) show_error($"{_where} :: self.min_speech_ms expected number", true);
            buffer_write(_buffer, buffer_s32, self.min_speech_ms);
        }

        // field: max_speech_seconds, type: optional<Float64>
        if (is_undefined(self.max_speech_seconds))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_speech_seconds)) show_error($"{_where} :: self.max_speech_seconds expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_speech_seconds);
        }

        // field: partial_ms, type: optional<Int32>
        if (is_undefined(self.partial_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.partial_ms)) show_error($"{_where} :: self.partial_ms expected number", true);
            buffer_write(_buffer, buffer_s32, self.partial_ms);
        }

        // field: report_level, type: optional<Bool>
        if (is_undefined(self.report_level))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.report_level)) show_error($"{_where} :: self.report_level expected bool", true);
            buffer_write(_buffer, buffer_bool, self.report_level);
        }

        // field: transcribe, type: optional<struct WhisperOptions>
        if (is_undefined(self.transcribe))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (self.transcribe.__uid != 3698830397) show_error($"{_where} :: self.transcribe expected WhisperOptions", true);
            __WhisperOptions_encode(self.transcribe, _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __WhisperLiveOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperLiveOptions}
 * @ignore
 */
function __WhisperLiveOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperLiveOptions();
    with (_inst)
    {
        // field: sample_rate, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sample_rate = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.sample_rate = undefined;
        }

        // field: channels, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.channels = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.channels = undefined;
        }

        // field: format, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.format = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.format = undefined;
        }

        // field: silence_ms, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.silence_ms = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.silence_ms = undefined;
        }

        // field: min_speech_ms, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.min_speech_ms = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.min_speech_ms = undefined;
        }

        // field: max_speech_seconds, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_speech_seconds = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_speech_seconds = undefined;
        }

        // field: partial_ms, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.partial_ms = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.partial_ms = undefined;
        }

        // field: report_level, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.report_level = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.report_level = undefined;
        }

        // field: transcribe, type: optional<struct WhisperOptions>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.transcribe = __WhisperOptions_decode(_buffer, buffer_tell(_buffer));
        }
        else
        {
            self.transcribe = undefined;
        }

    }

    return _inst;
}

/**
 * @func __WhisperSegment_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperSegment} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperSegment_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: index, type: Int32
        if (!is_numeric(self.index)) show_error($"{_where} :: self.index expected number", true);
        buffer_write(_buffer, buffer_s32, self.index);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        __whisper_put_text(_buffer, self.text);

        // field: start, type: Float64
        if (!is_numeric(self.start)) show_error($"{_where} :: self.start expected number", true);
        buffer_write(_buffer, buffer_f64, self.start);

        // field: finish, type: Float64
        if (!is_numeric(self.finish)) show_error($"{_where} :: self.finish expected number", true);
        buffer_write(_buffer, buffer_f64, self.finish);

        // field: probability, type: Float64
        if (!is_numeric(self.probability)) show_error($"{_where} :: self.probability expected number", true);
        buffer_write(_buffer, buffer_f64, self.probability);

        // field: no_speech, type: Float64
        if (!is_numeric(self.no_speech)) show_error($"{_where} :: self.no_speech expected number", true);
        buffer_write(_buffer, buffer_f64, self.no_speech);

        // field: words, type: struct WhisperWord[]
        if (!is_array(self.words)) show_error($"{_where} :: self.words expected array", true);
        var __length__ = array_length(self.words);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.words[_i].__uid != 1095057333) show_error($"{_where} :: self.words[_i] expected WhisperWord", true);
            __WhisperWord_encode(self.words[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __WhisperSegment_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperSegment}
 * @ignore
 */
function __WhisperSegment_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperSegment();
    with (_inst)
    {
        // field: index, type: Int32
        self.index = buffer_read(_buffer, buffer_s32);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

        // field: start, type: Float64
        self.start = buffer_read(_buffer, buffer_f64);

        // field: finish, type: Float64
        self.finish = buffer_read(_buffer, buffer_f64);

        // field: probability, type: Float64
        self.probability = buffer_read(_buffer, buffer_f64);

        // field: no_speech, type: Float64
        self.no_speech = buffer_read(_buffer, buffer_f64);

        // field: words, type: struct WhisperWord[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.words = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.words[_i] = __WhisperWord_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

/**
 * @func __WhisperLanguages_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperLanguages} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperLanguages_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: languages, type: struct WhisperLanguage[]
        if (!is_array(self.languages)) show_error($"{_where} :: self.languages expected array", true);
        var __length__ = array_length(self.languages);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.languages[_i].__uid != 1483943971) show_error($"{_where} :: self.languages[_i] expected WhisperLanguage", true);
            __WhisperLanguage_encode(self.languages[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __WhisperLanguages_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperLanguages}
 * @ignore
 */
function __WhisperLanguages_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperLanguages();
    with (_inst)
    {
        // field: languages, type: struct WhisperLanguage[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.languages = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.languages[_i] = __WhisperLanguage_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

/**
 * @func __WhisperResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: job, type: Int32
        if (!is_numeric(self.job)) show_error($"{_where} :: self.job expected number", true);
        buffer_write(_buffer, buffer_s32, self.job);

        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: error_message, type: String
        if (!is_string(self.error_message)) show_error($"{_where} :: self.error_message expected string", true);
        __whisper_put_text(_buffer, self.error_message);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        __whisper_put_text(_buffer, self.text);

        // field: language, type: String
        if (!is_string(self.language)) show_error($"{_where} :: self.language expected string", true);
        __whisper_put_text(_buffer, self.language);

        // field: language_probability, type: Float64
        if (!is_numeric(self.language_probability)) show_error($"{_where} :: self.language_probability expected number", true);
        buffer_write(_buffer, buffer_f64, self.language_probability);

        // field: speech, type: Bool
        if (!is_bool(self.speech)) show_error($"{_where} :: self.speech expected bool", true);
        buffer_write(_buffer, buffer_bool, self.speech);

        // field: segments, type: struct WhisperSegment[]
        if (!is_array(self.segments)) show_error($"{_where} :: self.segments expected array", true);
        var __length__ = array_length(self.segments);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.segments[_i].__uid != 3631266078) show_error($"{_where} :: self.segments[_i] expected WhisperSegment", true);
            __WhisperSegment_encode(self.segments[_i], _buffer, buffer_tell(_buffer), _where);
        }

        // field: phrase, type: Int32
        if (!is_numeric(self.phrase)) show_error($"{_where} :: self.phrase expected number", true);
        buffer_write(_buffer, buffer_s32, self.phrase);

        // field: phrase_text, type: String
        if (!is_string(self.phrase_text)) show_error($"{_where} :: self.phrase_text expected string", true);
        __whisper_put_text(_buffer, self.phrase_text);

        // field: phrase_score, type: Float64
        if (!is_numeric(self.phrase_score)) show_error($"{_where} :: self.phrase_score expected number", true);
        buffer_write(_buffer, buffer_f64, self.phrase_score);

        // field: phrase_scores, type: Float64[]
        if (!is_array(self.phrase_scores)) show_error($"{_where} :: self.phrase_scores expected array", true);
        var __length__ = array_length(self.phrase_scores);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.phrase_scores[_i])) show_error($"{_where} :: self.phrase_scores[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.phrase_scores[_i]);
        }

        // field: audio_seconds, type: Float64
        if (!is_numeric(self.audio_seconds)) show_error($"{_where} :: self.audio_seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.audio_seconds);

        // field: process_ms, type: Float64
        if (!is_numeric(self.process_ms)) show_error($"{_where} :: self.process_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.process_ms);

    }
}

/**
 * @func __WhisperResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperResult}
 * @ignore
 */
function __WhisperResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperResult();
    with (_inst)
    {
        // field: job, type: Int32
        self.job = buffer_read(_buffer, buffer_s32);

        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: error_message, type: String
        buffer_read(_buffer, buffer_u32);
        self.error_message = buffer_read(_buffer, buffer_string);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

        // field: language, type: String
        buffer_read(_buffer, buffer_u32);
        self.language = buffer_read(_buffer, buffer_string);

        // field: language_probability, type: Float64
        self.language_probability = buffer_read(_buffer, buffer_f64);

        // field: speech, type: Bool
        self.speech = bool(buffer_read(_buffer, buffer_bool));

        // field: segments, type: struct WhisperSegment[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.segments = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.segments[_i] = __WhisperSegment_decode(_buffer, buffer_tell(_buffer));
        }

        // field: phrase, type: Int32
        self.phrase = buffer_read(_buffer, buffer_s32);

        // field: phrase_text, type: String
        buffer_read(_buffer, buffer_u32);
        self.phrase_text = buffer_read(_buffer, buffer_string);

        // field: phrase_score, type: Float64
        self.phrase_score = buffer_read(_buffer, buffer_f64);

        // field: phrase_scores, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.phrase_scores = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.phrase_scores[_i] = buffer_read(_buffer, buffer_f64);
        }

        // field: audio_seconds, type: Float64
        self.audio_seconds = buffer_read(_buffer, buffer_f64);

        // field: process_ms, type: Float64
        self.process_ms = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __WhisperProgressInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperProgressInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperProgressInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: job, type: Int32
        if (!is_numeric(self.job)) show_error($"{_where} :: self.job expected number", true);
        buffer_write(_buffer, buffer_s32, self.job);

        // field: kind, type: Int32
        if (!is_numeric(self.kind)) show_error($"{_where} :: self.kind expected number", true);
        buffer_write(_buffer, buffer_s32, self.kind);

        // field: progress, type: Float64
        if (!is_numeric(self.progress)) show_error($"{_where} :: self.progress expected number", true);
        buffer_write(_buffer, buffer_f64, self.progress);

        // field: segment, type: struct WhisperSegment
        if (self.segment.__uid != 3631266078) show_error($"{_where} :: self.segment expected WhisperSegment", true);
        __WhisperSegment_encode(self.segment, _buffer, buffer_tell(_buffer), _where);

    }
}

/**
 * @func __WhisperProgressInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperProgressInfo}
 * @ignore
 */
function __WhisperProgressInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperProgressInfo();
    with (_inst)
    {
        // field: job, type: Int32
        self.job = buffer_read(_buffer, buffer_s32);

        // field: kind, type: Int32
        self.kind = buffer_read(_buffer, buffer_s32);

        // field: progress, type: Float64
        self.progress = buffer_read(_buffer, buffer_f64);

        // field: segment, type: struct WhisperSegment
        self.segment = __WhisperSegment_decode(_buffer, buffer_tell(_buffer));

    }

    return _inst;
}

/**
 * @func __WhisperLiveInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WhisperLiveInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WhisperLiveInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: listener, type: Int32
        if (!is_numeric(self.listener)) show_error($"{_where} :: self.listener expected number", true);
        buffer_write(_buffer, buffer_s32, self.listener);

        // field: kind, type: Int32
        if (!is_numeric(self.kind)) show_error($"{_where} :: self.kind expected number", true);
        buffer_write(_buffer, buffer_s32, self.kind);

        // field: utterance, type: Int32
        if (!is_numeric(self.utterance)) show_error($"{_where} :: self.utterance expected number", true);
        buffer_write(_buffer, buffer_s32, self.utterance);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        __whisper_put_text(_buffer, self.text);

        // field: level, type: Float64
        if (!is_numeric(self.level)) show_error($"{_where} :: self.level expected number", true);
        buffer_write(_buffer, buffer_f64, self.level);

        // field: speech_probability, type: Float64
        if (!is_numeric(self.speech_probability)) show_error($"{_where} :: self.speech_probability expected number", true);
        buffer_write(_buffer, buffer_f64, self.speech_probability);

        // field: start, type: Float64
        if (!is_numeric(self.start)) show_error($"{_where} :: self.start expected number", true);
        buffer_write(_buffer, buffer_f64, self.start);

        // field: delay_seconds, type: Float64
        if (!is_numeric(self.delay_seconds)) show_error($"{_where} :: self.delay_seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.delay_seconds);

        // field: result, type: struct WhisperResult
        if (self.result.__uid != 4135455772) show_error($"{_where} :: self.result expected WhisperResult", true);
        __WhisperResult_encode(self.result, _buffer, buffer_tell(_buffer), _where);

    }
}

/**
 * @func __WhisperLiveInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WhisperLiveInfo}
 * @ignore
 */
function __WhisperLiveInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WhisperLiveInfo();
    with (_inst)
    {
        // field: listener, type: Int32
        self.listener = buffer_read(_buffer, buffer_s32);

        // field: kind, type: Int32
        self.kind = buffer_read(_buffer, buffer_s32);

        // field: utterance, type: Int32
        self.utterance = buffer_read(_buffer, buffer_s32);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

        // field: level, type: Float64
        self.level = buffer_read(_buffer, buffer_f64);

        // field: speech_probability, type: Float64
        self.speech_probability = buffer_read(_buffer, buffer_f64);

        // field: start, type: Float64
        self.start = buffer_read(_buffer, buffer_f64);

        // field: delay_seconds, type: Float64
        self.delay_seconds = buffer_read(_buffer, buffer_f64);

        // field: result, type: struct WhisperResult
        self.result = __WhisperResult_decode(_buffer, buffer_tell(_buffer));

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function whisper_get_version (no wrapper is required)


// Skipping function whisper_get_library_version (no wrapper is required)


// Skipping function whisper_get_support (no wrapper is required)


// Skipping function whisper_get_support_reason (no wrapper is required)


// Skipping function whisper_last_error (no wrapper is required)


/**
 * @returns {Struct.WhisperLanguages}
 */
function whisper_get_languages()
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __whisper_get_languages(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));
    if (os_browser != browser_not_a_browser) buffer_set_used_size(__ret_buffer__, buffer_get_size(__ret_buffer__));   // patch_callbacks_web.py

    var __result__ = undefined;
    __result__ = __WhisperLanguages_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @returns {Struct.WhisperStats}
 */
function whisper_get_stats()
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __whisper_get_stats(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));
    if (os_browser != browser_not_a_browser) buffer_set_used_size(__ret_buffer__, buffer_get_size(__ret_buffer__));   // patch_callbacks_web.py

    var __result__ = undefined;
    __result__ = __WhisperStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function whisper_shutdown (no wrapper is required)


/**
 * @param {String} _path
 * @param {Struct.WhisperModelOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function whisper_model_load(_path, _options, _callback)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMWhisper_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    __whisper_put_text(__args_buffer__, _path);

    // param: _options, type: optional<struct WhisperModelOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 4067526892) show_error($"{_GMFUNCTION_} :: _options expected WhisperModelOptions", true);
        __WhisperModelOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __whisper_model_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _model_data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Struct.WhisperModelOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function whisper_model_load_buffer(_model_data, _offset, _size, _options, _callback)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMWhisper_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model_data, type: Buffer
    if (!buffer_exists(_model_data)) show_error($"{_GMFUNCTION_} :: _model_data expected Id.Buffer", true);

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _options, type: optional<struct WhisperModelOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 4067526892) show_error($"{_GMFUNCTION_} :: _options expected WhisperModelOptions", true);
        __WhisperModelOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    __GMWhisper_queue_buffer(buffer_get_address(_model_data), buffer_get_size(_model_data));
    var __return_value__ = __whisper_model_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _model
 * @param {String} _path
 * @param {Function} _callback
 * @returns {Real}
 */
function whisper_model_load_vad(_model, _path, _callback)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMWhisper_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Int32
    if (!is_numeric(_model)) show_error($"{_GMFUNCTION_} :: _model expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _model);

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    __whisper_put_text(__args_buffer__, _path);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __whisper_model_load_vad(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _model
 * @param {Id.Buffer} _vad_data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Function} _callback
 * @returns {Real}
 */
function whisper_model_load_vad_buffer(_model, _vad_data, _offset, _size, _callback)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMWhisper_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Int32
    if (!is_numeric(_model)) show_error($"{_GMFUNCTION_} :: _model expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _model);

    // param: _vad_data, type: Buffer
    if (!buffer_exists(_vad_data)) show_error($"{_GMFUNCTION_} :: _vad_data expected Id.Buffer", true);

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    __GMWhisper_queue_buffer(buffer_get_address(_vad_data), buffer_get_size(_vad_data));
    var __return_value__ = __whisper_model_load_vad_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function whisper_model_free (no wrapper is required)


/**
 * @param {Real} _model
 * @returns {Struct.WhisperModelInfo}
 */
function whisper_model_get_info(_model)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __whisper_model_get_info(_model, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));
    if (os_browser != browser_not_a_browser) buffer_set_used_size(__ret_buffer__, buffer_get_size(__ret_buffer__));   // patch_callbacks_web.py

    var __result__ = undefined;
    __result__ = __WhisperModelInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function whisper_model_is_ready (no wrapper is required)


/**
 * @param {Real} _model
 * @param {Id.Buffer} _sound
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _sample_rate
 * @param {Real} _channels
 * @param {Real} _format
 * @param {Struct.WhisperOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function whisper_transcribe_buffer(_model, _sound, _offset, _size, _sample_rate, _channels, _format, _options, _callback)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMWhisper_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Int32
    if (!is_numeric(_model)) show_error($"{_GMFUNCTION_} :: _model expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _model);

    // param: _sound, type: Buffer
    if (!buffer_exists(_sound)) show_error($"{_GMFUNCTION_} :: _sound expected Id.Buffer", true);

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _sample_rate, type: Int32
    if (!is_numeric(_sample_rate)) show_error($"{_GMFUNCTION_} :: _sample_rate expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_rate);

    // param: _channels, type: Int32
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channels);

    // param: _format, type: Int32
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    // param: _options, type: optional<struct WhisperOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 3698830397) show_error($"{_GMFUNCTION_} :: _options expected WhisperOptions", true);
        __WhisperOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    __GMWhisper_queue_buffer(buffer_get_address(_sound), buffer_get_size(_sound));
    var __return_value__ = __whisper_transcribe_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _model
 * @param {String} _path
 * @param {Struct.WhisperOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function whisper_transcribe_file(_model, _path, _options, _callback)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMWhisper_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Int32
    if (!is_numeric(_model)) show_error($"{_GMFUNCTION_} :: _model expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _model);

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    __whisper_put_text(__args_buffer__, _path);

    // param: _options, type: optional<struct WhisperOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 3698830397) show_error($"{_GMFUNCTION_} :: _options expected WhisperOptions", true);
        __WhisperOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __whisper_transcribe_file(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _job
 * @param {Function} _callback
 * @returns {Real}
 */
function whisper_job_on_progress(_job, _callback)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMWhisper_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _job, type: Int32
    if (!is_numeric(_job)) show_error($"{_GMFUNCTION_} :: _job expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _job);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __whisper_job_on_progress(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function whisper_job_cancel (no wrapper is required)


// Skipping function whisper_job_is_active (no wrapper is required)


/**
 * @param {Real} _model
 * @param {Struct.WhisperLiveOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function whisper_live_start(_model, _options, _callback)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMWhisper_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Int32
    if (!is_numeric(_model)) show_error($"{_GMFUNCTION_} :: _model expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _model);

    // param: _options, type: optional<struct WhisperLiveOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 514133731) show_error($"{_GMFUNCTION_} :: _options expected WhisperLiveOptions", true);
        __WhisperLiveOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __whisper_live_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _listener
 * @param {Id.Buffer} _sound
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function whisper_live_feed(_listener, _sound, _offset, _size)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _listener, type: Int32
    if (!is_numeric(_listener)) show_error($"{_GMFUNCTION_} :: _listener expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _listener);

    // param: _sound, type: Buffer
    if (!buffer_exists(_sound)) show_error($"{_GMFUNCTION_} :: _sound expected Id.Buffer", true);

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    __GMWhisper_queue_buffer(buffer_get_address(_sound), buffer_get_size(_sound));
    var __return_value__ = __whisper_live_feed(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function whisper_live_flush (no wrapper is required)


// Skipping function whisper_live_finish (no wrapper is required)


// Skipping function whisper_live_stop (no wrapper is required)


// Skipping function whisper_live_is_active (no wrapper is required)


/**
 * @param {String} _text
 * @param {Array[String]} _phrases
 * @returns {Struct.WhisperMatch}
 */
function whisper_match_phrase(_text, _phrases)
{
    var __available__ = __GMWhisper_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _text, type: String
    if (!is_string(_text)) show_error($"{_GMFUNCTION_} :: _text expected string", true);
    __whisper_put_text(__args_buffer__, _text);

    // param: _phrases, type: String[]
    if (!is_array(_phrases)) show_error($"{_GMFUNCTION_} :: _phrases expected array", true);
    var __length__ = array_length(_phrases);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_string(_phrases[_i])) show_error($"{_GMFUNCTION_} :: _phrases[_i] expected string", true);
        __whisper_put_text(__args_buffer__, _phrases[_i]);
    }

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __whisper_match_phrase(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));
    if (os_browser != browser_not_a_browser) buffer_set_used_size(__ret_buffer__, buffer_get_size(__ret_buffer__));   // patch_callbacks_web.py

    var __result__ = undefined;
    __result__ = __WhisperMatch_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/// @ignore
function __GMWhisper_get_decoders()
{
    static __decoders__ = [
        __WhisperModelOptions_decode,
        __WhisperOptions_decode,
        __WhisperModelInfo_decode,
        __WhisperWord_decode,
        __WhisperMatch_decode,
        __WhisperLanguage_decode,
        __WhisperStats_decode,
        __WhisperLiveOptions_decode,
        __WhisperSegment_decode,
        __WhisperLanguages_decode,
        __WhisperResult_decode,
        __WhisperProgressInfo_decode,
        __WhisperLiveInfo_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMWhisper_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMWhisper_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMWhisper_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMWhisper_is_available()
{
    static __available__ = extension_exists("GMWhisper");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export WhisperStatus, WhisperFormat, WhisperVad, WhisperDevice, WhisperEvent, WhisperProgress, WhisperModelOptions, WhisperOptions, WhisperModelInfo, WhisperWord, WhisperMatch, WhisperLanguage, WhisperStats, WhisperLiveOptions, WhisperSegment, WhisperLanguages, WhisperResult, WhisperProgressInfo, WhisperLiveInfo, whisper_get_languages, whisper_get_stats, whisper_model_load, whisper_model_load_buffer, whisper_model_load_vad, whisper_model_load_vad_buffer, whisper_model_get_info, whisper_transcribe_buffer, whisper_transcribe_file, whisper_job_on_progress, whisper_live_start, whisper_live_feed, whisper_match_phrase
