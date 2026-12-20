// GMWhisper: the GML functions of spec.gmidl on top of core/wh_front. The same file on every platform, HTML5 included.
#include "GMWhisper_native.h"

#include "core/wh_front.h"
#include "core/wh_text.h"

#include <algorithm>

using gm::wire::GMBuffer;
using gm::wire::GMFunction;
using namespace gwh;

namespace
{
    constexpr const char* kVersion = "1.0.0";

    // A part of a buffer, copied: the game may change or delete it right after the call
    bool copy(const GMBuffer& b, std::int32_t offset, std::int32_t size, std::string& out)
    {
        if (b.data() && offset >= 0 && size >= 0 && static_cast<std::uint64_t>(offset) + static_cast<std::uint64_t>(size) <= b.length())
        {
            out.assign(reinterpret_cast<const char*>(b.data()) + offset, static_cast<std::size_t>(size));
            return true;
        }
        (void)front::fail(InvalidArgument, std::to_string(size) + " bytes at offset " + std::to_string(offset) + " are not inside the buffer of " + std::to_string(b.data() ? b.length() : 0));
        return false;
    }

    gm_structs::WhisperModelInfo describe(const ModelState& s)
    {
        gm_structs::WhisperModelInfo o{};
        o.model = s.model;
        o.ready = s.ready;
        o.status = s.status;
        o.error_message = s.error;
        o.model_type = s.facts.type;
        o.multilingual = s.facts.multilingual;
        o.precision = s.facts.precision;
        o.vocabulary = s.facts.vocabulary;
        o.memory_bytes = s.facts.bytes;
        o.device = s.facts.device;
        o.device_name = s.facts.device_name.substr(0, 200);
        o.fallback_reason = s.facts.fallback;
        o.threads = s.facts.threads;
        o.load_ms = s.facts.load_ms;
        o.has_vad = s.has_vad;
        return o;
    }
    gm_structs::WhisperSegment describe(const Segment& s)
    {
        gm_structs::WhisperSegment o{};
        o.index = s.index;
        o.text = s.text;
        o.start = s.start;
        o.finish = s.finish;
        o.probability = s.p;
        o.no_speech = s.no_speech;
        for (const Word& w : s.words)
        {
            gm_structs::WhisperWord x{};
            x.text = w.text;
            x.start = w.start;
            x.finish = w.finish;
            x.probability = w.p;
            o.words.push_back(std::move(x));
        }
        return o;
    }
    gm_structs::WhisperResult describe(std::int32_t job, const Result& r)
    {
        gm_structs::WhisperResult o{};
        o.job = job;
        o.status = r.status;
        o.error_message = r.error;
        o.text = r.text;
        o.language = r.language;
        o.language_probability = r.language_p;
        o.speech = r.speech;
        for (const Segment& s : r.segments) o.segments.push_back(describe(s));
        o.phrase = r.phrase;
        o.phrase_text = r.phrase_text;
        o.phrase_score = r.phrase_score;
        o.phrase_scores = r.phrase_scores;
        o.audio_seconds = r.seconds;
        o.process_ms = r.ms;
        return o;
    }

    Options read(const std::optional<gm_structs::WhisperOptions>& in, std::int32_t vad)
    {
        Options o;
        o.vad = vad;
        if (!in) return o;
        o.language = in->language.value_or("auto");
        o.prompt = in->prompt.value_or("");
        o.translate = in->translate.value_or(false);
        o.detect_only = in->detect_only.value_or(false);
        o.words = in->words.value_or(false);
        o.fast = in->fast.value_or(true);
        o.retry = in->retry.value_or(true);
        o.sounds = in->sounds.value_or(false);
        if (in->phrases) o.phrases = *in->phrases;
        o.vad = in->vad.value_or(vad);
        o.beam = in->beam.value_or(1);
        o.max_letters = in->max_letters.value_or(0);
        o.vad_threshold = in->vad_threshold.value_or(0.5);
        o.temperature = in->temperature.value_or(0);
        return o;
    }
    ModelOptions read(const std::optional<gm_structs::WhisperModelOptions>& in)
    {
        ModelOptions o;
        if (!in) return o;
        o.device = in->device.value_or(0);
        o.threads = in->threads.value_or(0);
        o.exact_times = in->exact_word_times.value_or(false);
        return o;
    }

    ModelCallback model_callback(const GMFunction& f)
    {
        if (!f) return nullptr;
        return [f](const ModelState& s) { f.call(describe(s)); };
    }
    ResultCallback result_callback(const GMFunction& f)
    {
        if (!f) return nullptr;
        return [f](std::int32_t job, const Result& r) { f.call(describe(job, r)); };
    }
    std::string path_of(std::string_view p) { return joined_halves(std::string(p)); }
}

// ---- library ------------------------------------------------------------------------------------------------------------

std::string whisper_get_version() { return kVersion; }
std::string whisper_get_library_version() { return backend::library_version(); }
std::int32_t whisper_get_support() { return backend::support_problem().empty() ? Ok : NotSupported; }
std::string whisper_get_support_reason() { return backend::support_problem(); }
std::string whisper_last_error() { return front::last_error(); }

gm_structs::WhisperLanguages whisper_get_languages()
{
    gm_structs::WhisperLanguages o{};
    for (const auto& l : all_languages())
    {
        gm_structs::WhisperLanguage x{};
        x.code = l.first;
        x.name = l.second;
        o.languages.push_back(std::move(x));
    }
    return o;
}

gm_structs::WhisperStats whisper_get_stats()
{
    gm_structs::WhisperStats o{};
    front::counts(o.models, o.jobs, o.listeners);
    return o;
}

std::int32_t whisper_shutdown()
{
    front::shutdown();
    return Ok;
}

// ---- models -------------------------------------------------------------------------------------------------------------

std::int32_t whisper_model_load(std::string_view path, const std::optional<gm_structs::WhisperModelOptions>& options, const GMFunction& callback)
{
    if (path.empty()) return front::fail(InvalidArgument, "the file name is empty");
    return front::load(path_of(path), "", read(options), model_callback(callback));
}

std::int32_t whisper_model_load_buffer(GMBuffer model_data, std::int32_t offset, std::int32_t size, const std::optional<gm_structs::WhisperModelOptions>& options, const GMFunction& callback)
{
    std::string bytes;
    if (!copy(model_data, offset, size, bytes)) return InvalidArgument;
    return front::load("", std::move(bytes), read(options), model_callback(callback));
}

std::int32_t whisper_model_load_vad(std::int32_t model, std::string_view path, const GMFunction& callback)
{
    if (path.empty()) return front::fail(InvalidArgument, "the file name is empty");
    return front::load_vad(model, path_of(path), "", model_callback(callback));
}

std::int32_t whisper_model_load_vad_buffer(std::int32_t model, GMBuffer vad_data, std::int32_t offset, std::int32_t size, const GMFunction& callback)
{
    std::string bytes;
    if (!copy(vad_data, offset, size, bytes)) return InvalidArgument;
    return front::load_vad(model, "", std::move(bytes), model_callback(callback));
}

std::int32_t whisper_model_free(std::int32_t model) { return front::release(model); }

gm_structs::WhisperModelInfo whisper_model_get_info(std::int32_t model)
{
    ModelState s;
    (void)front::state(model, s);
    return describe(s);
}

bool whisper_model_is_ready(std::int32_t model)
{
    ModelState s;
    return front::state(model, s) && s.ready;
}

// ---- recordings ---------------------------------------------------------------------------------------------------------

std::int32_t whisper_transcribe_buffer(std::int32_t model, GMBuffer sound, std::int32_t offset, std::int32_t size, std::int32_t sample_rate, std::int32_t channels, std::int32_t format,
    const std::optional<gm_structs::WhisperOptions>& options, const GMFunction& callback)
{
    std::string bytes;
    if (!copy(sound, offset, size, bytes)) return InvalidArgument;
    SoundFormat f;
    f.rate = sample_rate;
    f.channels = channels;
    f.format = format;
    return front::transcribe(model, "", std::move(bytes), f, read(options, VadNone), result_callback(callback));
}

std::int32_t whisper_transcribe_file(std::int32_t model, std::string_view path, const std::optional<gm_structs::WhisperOptions>& options, const GMFunction& callback)
{
    return front::transcribe(model, path_of(path), "", {}, read(options, VadNone), result_callback(callback));
}

std::int32_t whisper_job_on_progress(std::int32_t job, const GMFunction& callback)
{
    if (!callback) return front::fail(InvalidArgument, "no callback");
    return front::follow(job, [callback](const Progress& p) {
        gm_structs::WhisperProgressInfo o{};
        o.job = p.job;
        o.kind = p.kind;
        o.progress = p.progress;
        o.segment = describe(p.segment);
        callback.call(o);
    });
}

std::int32_t whisper_job_cancel(std::int32_t job) { return front::cancel(job); }
bool whisper_job_is_active(std::int32_t job) { return front::active_job(job); }

// ---- live listening -----------------------------------------------------------------------------------------------------

std::int32_t whisper_live_start(std::int32_t model, const std::optional<gm_structs::WhisperLiveOptions>& options, const GMFunction& callback)
{
    LiveOptions o;
    o.run.vad = VadEnergy;
    if (options)
    {
        o.sound.rate = options->sample_rate.value_or(kRate);
        o.sound.channels = options->channels.value_or(1);
        o.sound.format = options->format.value_or(S16);
        o.silence_ms = options->silence_ms.value_or(600);
        o.min_speech_ms = options->min_speech_ms.value_or(120);
        o.partial_ms = options->partial_ms.value_or(800);
        o.max_speech = options->max_speech_seconds.value_or(20);
        o.level = options->report_level.value_or(false);
        o.run = read(options->transcribe, VadEnergy);
    }
    LiveCallback tell;
    if (callback)
        tell = [callback](const Event& e) {
            gm_structs::WhisperLiveInfo i{};
            i.listener = e.id;
            i.kind = e.live_kind;
            i.utterance = e.utterance;
            i.text = e.text;
            i.level = e.level;
            i.speech_probability = e.speech_p;
            i.start = e.start;
            i.delay_seconds = e.delay;
            i.result = describe(0, e.result);
            callback.call(i);
        };
    return front::live_start(model, std::move(o), std::move(tell));
}

std::int32_t whisper_live_feed(std::int32_t listener, GMBuffer sound, std::int32_t offset, std::int32_t size)
{
    std::string bytes;
    if (!copy(sound, offset, size, bytes)) return InvalidArgument;
    return front::live_feed(listener, std::move(bytes));
}

std::int32_t whisper_live_flush(std::int32_t listener) { return front::live_tell(listener, Command::LiveFlush); }
std::int32_t whisper_live_finish(std::int32_t listener) { return front::live_tell(listener, Command::LiveFinish); }
std::int32_t whisper_live_stop(std::int32_t listener) { return front::live_tell(listener, Command::LiveStop); }
bool whisper_live_is_active(std::int32_t listener) { return front::active_live(listener); }

// ---- text ---------------------------------------------------------------------------------------------------------------

gm_structs::WhisperMatch whisper_match_phrase(std::string_view text, const std::vector<std::string_view>& phrases)
{
    std::vector<std::string> list(phrases.begin(), phrases.end());
    const Match m = best_phrase(std::string(text), list);
    gm_structs::WhisperMatch o{};
    o.index = m.index;
    o.score = m.score;
    if (m.index >= 0) o.phrase = joined_halves(list[static_cast<std::size_t>(m.index)]);
    return o;
}
