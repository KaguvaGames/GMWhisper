// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class WhisperStatus : std::int32_t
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
    };

    enum class WhisperFormat : std::int32_t
    {
        S16 = 0,
        F32 = 1,
        U8 = 2
    };

    enum class WhisperVad : std::int32_t
    {
        None = 0,
        Energy = 1,
        Silero = 2
    };

    enum class WhisperDevice : std::int32_t
    {
        Processor = 0,
        Graphics = 1
    };

    enum class WhisperEvent : std::int32_t
    {
        SpeechStarted = 1,
        Partial = 2,
        Final = 3,
        Level = 4,
        Stopped = 5
    };

    enum class WhisperProgress : std::int32_t
    {
        Percent = 1,
        Segment = 2
    };

}


namespace gm_structs
{
    struct WhisperModelOptions;
    struct WhisperOptions;
    struct WhisperModelInfo;
    struct WhisperWord;
    struct WhisperMatch;
    struct WhisperLanguage;
    struct WhisperStats;
    struct WhisperLiveOptions;
    struct WhisperSegment;
    struct WhisperLanguages;
    struct WhisperResult;
    struct WhisperProgressInfo;
    struct WhisperLiveInfo;

    struct WhisperModelOptions
    {
        std::optional<std::int32_t> device;
        std::optional<std::int32_t> threads;
        std::optional<bool> exact_word_times;
    };

    struct WhisperOptions
    {
        std::optional<std::string> language;
        std::optional<bool> translate;
        std::optional<bool> detect_only;
        std::optional<bool> words;
        std::optional<std::string> prompt;
        std::optional<std::vector<std::string>> phrases;
        std::optional<std::int32_t> vad;
        std::optional<double> vad_threshold;
        std::optional<bool> fast;
        std::optional<std::int32_t> beam;
        std::optional<double> temperature;
        std::optional<bool> retry;
        std::optional<bool> sounds;
        std::optional<std::int32_t> max_letters;
    };

    struct WhisperModelInfo
    {
        std::int32_t model;
        bool ready;
        std::int32_t status;
        std::string error_message;
        std::string model_type;
        bool multilingual;
        std::string precision;
        std::int32_t vocabulary;
        double memory_bytes;
        std::int32_t device;
        std::string device_name;
        std::string fallback_reason;
        std::int32_t threads;
        double load_ms;
        bool has_vad;
    };

    struct WhisperWord
    {
        std::string text;
        double start;
        double finish;
        double probability;
    };

    struct WhisperMatch
    {
        std::int32_t index;
        std::string phrase;
        double score;
    };

    struct WhisperLanguage
    {
        std::string code;
        std::string name;
    };

    struct WhisperStats
    {
        std::int32_t models;
        std::int32_t jobs;
        std::int32_t listeners;
    };

    struct WhisperLiveOptions
    {
        std::optional<std::int32_t> sample_rate;
        std::optional<std::int32_t> channels;
        std::optional<std::int32_t> format;
        std::optional<std::int32_t> silence_ms;
        std::optional<std::int32_t> min_speech_ms;
        std::optional<double> max_speech_seconds;
        std::optional<std::int32_t> partial_ms;
        std::optional<bool> report_level;
        std::optional<gm_structs::WhisperOptions> transcribe;
    };

    struct WhisperSegment
    {
        std::int32_t index;
        std::string text;
        double start;
        double finish;
        double probability;
        double no_speech;
        std::vector<gm_structs::WhisperWord> words;
    };

    struct WhisperLanguages
    {
        std::vector<gm_structs::WhisperLanguage> languages;
    };

    struct WhisperResult
    {
        std::int32_t job;
        std::int32_t status;
        std::string error_message;
        std::string text;
        std::string language;
        double language_probability;
        bool speech;
        std::vector<gm_structs::WhisperSegment> segments;
        std::int32_t phrase;
        std::string phrase_text;
        double phrase_score;
        std::vector<double> phrase_scores;
        double audio_seconds;
        double process_ms;
    };

    struct WhisperProgressInfo
    {
        std::int32_t job;
        std::int32_t kind;
        double progress;
        gm_structs::WhisperSegment segment;
    };

    struct WhisperLiveInfo
    {
        std::int32_t listener;
        std::int32_t kind;
        std::int32_t utterance;
        std::string text;
        double level;
        double speech_probability;
        double start;
        double delay_seconds;
        gm_structs::WhisperResult result;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::WhisperModelOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperModelOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.exact_word_times);
    }

    template<>
    inline gm_structs::WhisperModelOptions readValue<gm_structs::WhisperModelOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperModelOptions obj;
        obj.device = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.threads = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.exact_word_times = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.language);
        gm::wire::codec::writeValue(_buf, obj.translate);
        gm::wire::codec::writeValue(_buf, obj.detect_only);
        gm::wire::codec::writeValue(_buf, obj.words);
        gm::wire::codec::writeValue(_buf, obj.prompt);
        gm::wire::codec::writeValue(_buf, obj.phrases);
        gm::wire::codec::writeValue(_buf, obj.vad);
        gm::wire::codec::writeValue(_buf, obj.vad_threshold);
        gm::wire::codec::writeValue(_buf, obj.fast);
        gm::wire::codec::writeValue(_buf, obj.beam);
        gm::wire::codec::writeValue(_buf, obj.temperature);
        gm::wire::codec::writeValue(_buf, obj.retry);
        gm::wire::codec::writeValue(_buf, obj.sounds);
        gm::wire::codec::writeValue(_buf, obj.max_letters);
    }

    template<>
    inline gm_structs::WhisperOptions readValue<gm_structs::WhisperOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperOptions obj;
        obj.language = gm::wire::codec::readOptional<std::string>(_buf);
        obj.translate = gm::wire::codec::readOptional<bool>(_buf);
        obj.detect_only = gm::wire::codec::readOptional<bool>(_buf);
        obj.words = gm::wire::codec::readOptional<bool>(_buf);
        obj.prompt = gm::wire::codec::readOptional<std::string>(_buf);
        obj.phrases = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.vad = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.vad_threshold = gm::wire::codec::readOptional<double>(_buf);
        obj.fast = gm::wire::codec::readOptional<bool>(_buf);
        obj.beam = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.temperature = gm::wire::codec::readOptional<double>(_buf);
        obj.retry = gm::wire::codec::readOptional<bool>(_buf);
        obj.sounds = gm::wire::codec::readOptional<bool>(_buf);
        obj.max_letters = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperModelInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperModelInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.model);
        gm::wire::codec::writeValue(_buf, obj.ready);
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.error_message);
        gm::wire::codec::writeValue(_buf, obj.model_type);
        gm::wire::codec::writeValue(_buf, obj.multilingual);
        gm::wire::codec::writeValue(_buf, obj.precision);
        gm::wire::codec::writeValue(_buf, obj.vocabulary);
        gm::wire::codec::writeValue(_buf, obj.memory_bytes);
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.device_name);
        gm::wire::codec::writeValue(_buf, obj.fallback_reason);
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.load_ms);
        gm::wire::codec::writeValue(_buf, obj.has_vad);
    }

    template<>
    inline gm_structs::WhisperModelInfo readValue<gm_structs::WhisperModelInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperModelInfo obj;
        obj.model = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.ready = gm::wire::codec::readValue<bool>(_buf);
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error_message = gm::wire::codec::readValue<std::string>(_buf);
        obj.model_type = gm::wire::codec::readValue<std::string>(_buf);
        obj.multilingual = gm::wire::codec::readValue<bool>(_buf);
        obj.precision = gm::wire::codec::readValue<std::string>(_buf);
        obj.vocabulary = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.memory_bytes = gm::wire::codec::readValue<double>(_buf);
        obj.device = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.device_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.fallback_reason = gm::wire::codec::readValue<std::string>(_buf);
        obj.threads = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.load_ms = gm::wire::codec::readValue<double>(_buf);
        obj.has_vad = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperWord>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperWord& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.text);
        gm::wire::codec::writeValue(_buf, obj.start);
        gm::wire::codec::writeValue(_buf, obj.finish);
        gm::wire::codec::writeValue(_buf, obj.probability);
    }

    template<>
    inline gm_structs::WhisperWord readValue<gm_structs::WhisperWord>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperWord obj;
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        obj.start = gm::wire::codec::readValue<double>(_buf);
        obj.finish = gm::wire::codec::readValue<double>(_buf);
        obj.probability = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperMatch>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperMatch& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.index);
        gm::wire::codec::writeValue(_buf, obj.phrase);
        gm::wire::codec::writeValue(_buf, obj.score);
    }

    template<>
    inline gm_structs::WhisperMatch readValue<gm_structs::WhisperMatch>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperMatch obj;
        obj.index = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.phrase = gm::wire::codec::readValue<std::string>(_buf);
        obj.score = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperLanguage>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperLanguage& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.code);
        gm::wire::codec::writeValue(_buf, obj.name);
    }

    template<>
    inline gm_structs::WhisperLanguage readValue<gm_structs::WhisperLanguage>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperLanguage obj;
        obj.code = gm::wire::codec::readValue<std::string>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperStats>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.models);
        gm::wire::codec::writeValue(_buf, obj.jobs);
        gm::wire::codec::writeValue(_buf, obj.listeners);
    }

    template<>
    inline gm_structs::WhisperStats readValue<gm_structs::WhisperStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperStats obj;
        obj.models = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.jobs = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.listeners = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperLiveOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperLiveOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.sample_rate);
        gm::wire::codec::writeValue(_buf, obj.channels);
        gm::wire::codec::writeValue(_buf, obj.format);
        gm::wire::codec::writeValue(_buf, obj.silence_ms);
        gm::wire::codec::writeValue(_buf, obj.min_speech_ms);
        gm::wire::codec::writeValue(_buf, obj.max_speech_seconds);
        gm::wire::codec::writeValue(_buf, obj.partial_ms);
        gm::wire::codec::writeValue(_buf, obj.report_level);
        gm::wire::codec::writeValue(_buf, obj.transcribe);
    }

    template<>
    inline gm_structs::WhisperLiveOptions readValue<gm_structs::WhisperLiveOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperLiveOptions obj;
        obj.sample_rate = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.channels = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.format = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.silence_ms = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.min_speech_ms = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_speech_seconds = gm::wire::codec::readOptional<double>(_buf);
        obj.partial_ms = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.report_level = gm::wire::codec::readOptional<bool>(_buf);
        obj.transcribe = gm::wire::codec::readOptional<gm_structs::WhisperOptions>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperSegment>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperSegment& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.index);
        gm::wire::codec::writeValue(_buf, obj.text);
        gm::wire::codec::writeValue(_buf, obj.start);
        gm::wire::codec::writeValue(_buf, obj.finish);
        gm::wire::codec::writeValue(_buf, obj.probability);
        gm::wire::codec::writeValue(_buf, obj.no_speech);
        gm::wire::codec::writeValue(_buf, obj.words);
    }

    template<>
    inline gm_structs::WhisperSegment readValue<gm_structs::WhisperSegment>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperSegment obj;
        obj.index = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        obj.start = gm::wire::codec::readValue<double>(_buf);
        obj.finish = gm::wire::codec::readValue<double>(_buf);
        obj.probability = gm::wire::codec::readValue<double>(_buf);
        obj.no_speech = gm::wire::codec::readValue<double>(_buf);
        obj.words = gm::wire::codec::readVector<gm_structs::WhisperWord>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperLanguages>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperLanguages& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.languages);
    }

    template<>
    inline gm_structs::WhisperLanguages readValue<gm_structs::WhisperLanguages>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperLanguages obj;
        obj.languages = gm::wire::codec::readVector<gm_structs::WhisperLanguage>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperResult>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.job);
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.error_message);
        gm::wire::codec::writeValue(_buf, obj.text);
        gm::wire::codec::writeValue(_buf, obj.language);
        gm::wire::codec::writeValue(_buf, obj.language_probability);
        gm::wire::codec::writeValue(_buf, obj.speech);
        gm::wire::codec::writeValue(_buf, obj.segments);
        gm::wire::codec::writeValue(_buf, obj.phrase);
        gm::wire::codec::writeValue(_buf, obj.phrase_text);
        gm::wire::codec::writeValue(_buf, obj.phrase_score);
        gm::wire::codec::writeValue(_buf, obj.phrase_scores);
        gm::wire::codec::writeValue(_buf, obj.audio_seconds);
        gm::wire::codec::writeValue(_buf, obj.process_ms);
    }

    template<>
    inline gm_structs::WhisperResult readValue<gm_structs::WhisperResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperResult obj;
        obj.job = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error_message = gm::wire::codec::readValue<std::string>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        obj.language = gm::wire::codec::readValue<std::string>(_buf);
        obj.language_probability = gm::wire::codec::readValue<double>(_buf);
        obj.speech = gm::wire::codec::readValue<bool>(_buf);
        obj.segments = gm::wire::codec::readVector<gm_structs::WhisperSegment>(_buf);
        obj.phrase = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.phrase_text = gm::wire::codec::readValue<std::string>(_buf);
        obj.phrase_score = gm::wire::codec::readValue<double>(_buf);
        obj.phrase_scores = gm::wire::codec::readVector<double>(_buf);
        obj.audio_seconds = gm::wire::codec::readValue<double>(_buf);
        obj.process_ms = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperProgressInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperProgressInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.job);
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.progress);
        gm::wire::codec::writeValue(_buf, obj.segment);
    }

    template<>
    inline gm_structs::WhisperProgressInfo readValue<gm_structs::WhisperProgressInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperProgressInfo obj;
        obj.job = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.kind = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.progress = gm::wire::codec::readValue<double>(_buf);
        obj.segment = gm::wire::codec::readValue<gm_structs::WhisperSegment>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WhisperLiveInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::WhisperLiveInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.listener);
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.utterance);
        gm::wire::codec::writeValue(_buf, obj.text);
        gm::wire::codec::writeValue(_buf, obj.level);
        gm::wire::codec::writeValue(_buf, obj.speech_probability);
        gm::wire::codec::writeValue(_buf, obj.start);
        gm::wire::codec::writeValue(_buf, obj.delay_seconds);
        gm::wire::codec::writeValue(_buf, obj.result);
    }

    template<>
    inline gm_structs::WhisperLiveInfo readValue<gm_structs::WhisperLiveInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WhisperLiveInfo obj;
        obj.listener = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.kind = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.utterance = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        obj.level = gm::wire::codec::readValue<double>(_buf);
        obj.speech_probability = gm::wire::codec::readValue<double>(_buf);
        obj.start = gm::wire::codec::readValue<double>(_buf);
        obj.delay_seconds = gm::wire::codec::readValue<double>(_buf);
        obj.result = gm::wire::codec::readValue<gm_structs::WhisperResult>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::WhisperModelOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperModelInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperWord>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperMatch>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperLanguage>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperLiveOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperSegment>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 8;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperLanguages>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 9;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 10;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperProgressInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 11;
    };

    template<>
    struct gm_struct_traits<gm_structs::WhisperLiveInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 12;
    };

}

std::string whisper_get_version();
std::string whisper_get_library_version();
std::int32_t whisper_get_support();
std::string whisper_get_support_reason();
std::string whisper_last_error();
gm_structs::WhisperLanguages whisper_get_languages();
gm_structs::WhisperStats whisper_get_stats();
std::int32_t whisper_shutdown();
std::int32_t whisper_model_load(std::string_view path, const std::optional<gm_structs::WhisperModelOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t whisper_model_load_buffer(gm::wire::GMBuffer model_data, std::int32_t offset, std::int32_t size, const std::optional<gm_structs::WhisperModelOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t whisper_model_load_vad(std::int32_t model, std::string_view path, const gm::wire::GMFunction& callback);
std::int32_t whisper_model_load_vad_buffer(std::int32_t model, gm::wire::GMBuffer vad_data, std::int32_t offset, std::int32_t size, const gm::wire::GMFunction& callback);
std::int32_t whisper_model_free(std::int32_t model);
gm_structs::WhisperModelInfo whisper_model_get_info(std::int32_t model);
bool whisper_model_is_ready(std::int32_t model);
std::int32_t whisper_transcribe_buffer(std::int32_t model, gm::wire::GMBuffer sound, std::int32_t offset, std::int32_t size, std::int32_t sample_rate, std::int32_t channels, std::int32_t format, const std::optional<gm_structs::WhisperOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t whisper_transcribe_file(std::int32_t model, std::string_view path, const std::optional<gm_structs::WhisperOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t whisper_job_on_progress(std::int32_t job, const gm::wire::GMFunction& callback);
std::int32_t whisper_job_cancel(std::int32_t job);
bool whisper_job_is_active(std::int32_t job);
std::int32_t whisper_live_start(std::int32_t model, const std::optional<gm_structs::WhisperLiveOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t whisper_live_feed(std::int32_t listener, gm::wire::GMBuffer sound, std::int32_t offset, std::int32_t size);
std::int32_t whisper_live_flush(std::int32_t listener);
std::int32_t whisper_live_finish(std::int32_t listener);
std::int32_t whisper_live_stop(std::int32_t listener);
bool whisper_live_is_active(std::int32_t listener);
gm_structs::WhisperMatch whisper_match_phrase(std::string_view text, const std::vector<std::string_view>& phrases);
