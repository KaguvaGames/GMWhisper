// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMWhisperInternal_native.h"
#include "GMWhisperInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMWhisper_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMWhisper_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__whisper_get_version()
{
    static std::string __result;
    __result = whisper_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__whisper_get_library_version()
{
    static std::string __result;
    __result = whisper_get_library_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__whisper_get_support()
{
    auto&& __result = whisper_get_support();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__whisper_get_support_reason()
{
    static std::string __result;
    __result = whisper_get_support_reason();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__whisper_last_error()
{
    static std::string __result;
    __result = whisper_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__whisper_get_languages(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = whisper_get_languages();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct WhisperLanguages
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__whisper_get_stats(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = whisper_get_stats();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct WhisperStats
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__whisper_shutdown()
{
    auto&& __result = whisper_shutdown();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_model_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: options, type: optional<struct WhisperModelOptions>
    std::optional<gm_structs::WhisperModelOptions> options = gm::wire::codec::readOptional<gm_structs::WhisperModelOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = whisper_model_load(path, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_model_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model_data, type: Buffer
    gm::wire::GMBuffer model_data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct WhisperModelOptions>
    std::optional<gm_structs::WhisperModelOptions> options = gm::wire::codec::readOptional<gm_structs::WhisperModelOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = whisper_model_load_buffer(model_data, offset, size, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_model_load_vad(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Int32
    std::int32_t model = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = whisper_model_load_vad(model, path, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_model_load_vad_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Int32
    std::int32_t model = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: vad_data, type: Buffer
    gm::wire::GMBuffer vad_data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = whisper_model_load_vad_buffer(model, vad_data, offset, size, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_model_free(double model)
{
    auto&& __result = whisper_model_free(static_cast<std::int32_t>(model));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_model_get_info(double model, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = whisper_model_get_info(static_cast<std::int32_t>(model));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct WhisperModelInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__whisper_model_is_ready(double model)
{
    auto&& __result = whisper_model_is_ready(static_cast<std::int32_t>(model));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_transcribe_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Int32
    std::int32_t model = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sound, type: Buffer
    gm::wire::GMBuffer sound = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sample_rate, type: Int32
    std::int32_t sample_rate = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: channels, type: Int32
    std::int32_t channels = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: format, type: Int32
    std::int32_t format = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct WhisperOptions>
    std::optional<gm_structs::WhisperOptions> options = gm::wire::codec::readOptional<gm_structs::WhisperOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = whisper_transcribe_buffer(model, sound, offset, size, sample_rate, channels, format, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_transcribe_file(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Int32
    std::int32_t model = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: options, type: optional<struct WhisperOptions>
    std::optional<gm_structs::WhisperOptions> options = gm::wire::codec::readOptional<gm_structs::WhisperOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = whisper_transcribe_file(model, path, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_job_on_progress(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: job, type: Int32
    std::int32_t job = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = whisper_job_on_progress(job, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_job_cancel(double job)
{
    auto&& __result = whisper_job_cancel(static_cast<std::int32_t>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_job_is_active(double job)
{
    auto&& __result = whisper_job_is_active(static_cast<std::int32_t>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_live_start(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Int32
    std::int32_t model = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct WhisperLiveOptions>
    std::optional<gm_structs::WhisperLiveOptions> options = gm::wire::codec::readOptional<gm_structs::WhisperLiveOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = whisper_live_start(model, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_live_feed(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: listener, type: Int32
    std::int32_t listener = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sound, type: Buffer
    gm::wire::GMBuffer sound = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = whisper_live_feed(listener, sound, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_live_flush(double listener)
{
    auto&& __result = whisper_live_flush(static_cast<std::int32_t>(listener));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_live_finish(double listener)
{
    auto&& __result = whisper_live_finish(static_cast<std::int32_t>(listener));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_live_stop(double listener)
{
    auto&& __result = whisper_live_stop(static_cast<std::int32_t>(listener));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_live_is_active(double listener)
{
    auto&& __result = whisper_live_is_active(static_cast<std::int32_t>(listener));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__whisper_match_phrase(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: text, type: String
    std::string_view text = gm::wire::codec::readValue<std::string_view>(__br);

    // field: phrases, type: String[]
    std::vector<std::string_view> phrases = gm::wire::codec::readVector<std::string_view>(__br);

    auto&& __result = whisper_match_phrase(text, phrases);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct WhisperMatch
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

