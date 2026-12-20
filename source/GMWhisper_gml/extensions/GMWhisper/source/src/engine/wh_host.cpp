// GMWhisper: loading a model, and turning a recording into text. wh_live.cpp listens to a microphone
#include "wh_host.h"
#include "wh_whisper.h"
#include "core/wh_text.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdlib>
#include <numeric>
#include <sstream>
#include <thread>
#ifdef __APPLE__
#include <TargetConditionals.h>
#endif
#if defined(__x86_64__) || defined(_M_X64)
#ifdef _MSC_VER
#include <intrin.h>
#else
#include <cpuid.h>
#endif
#elif defined(__aarch64__) && defined(__linux__)
#include <sys/auxv.h>
#endif

// Frames (20 ms) that the model sees beyond the end of a short sound, and the least it ever sees. Measured: docs/TESTING.md
#ifndef GMW_CTX_ROOM
#define GMW_CTX_ROOM 128
#endif
#ifndef GMW_CTX_LEAST
#define GMW_CTX_LEAST 384
#endif

namespace gwh
{
    namespace
    {
        constexpr double kRateD = kRate;

        struct Loading
        {
            ByteSource* from;
            std::string head; // was read before, to look at it
            std::size_t at = 0;
            int past = 0; // reads after the end
            bool end = false, cut = false;
        };
        std::size_t load_read(void* c, void* to, std::size_t n)
        {
            Loading& l = *static_cast<Loading*>(c);
            char* t = static_cast<char*>(to);
            std::size_t got = 0;
            if (l.at < l.head.size())
            {
                got = std::min(n, l.head.size() - l.at);
                std::memcpy(t, l.head.data() + l.at, got);
                l.at += got;
            }
            while (got < n)
            {
                const std::size_t k = l.from->read(t + got, n - got);
                if (k == 0) break;
                got += k;
            }
            if (got < n)
            {
                std::memset(t + got, 0, n - got);
                // whisper.cpp finds the end by asking for three more numbers
                if (got > 0 || n != 4 || ++l.past > 3) l.cut = true;
                l.end = true;
            }
            return got;
        }
        bool load_eof(void* c) { return static_cast<Loading*>(c)->end; }
        void load_close(void*) {}

        struct Bytes final : ByteSource
        {
            explicit Bytes(const std::string& s) : s_(s) {}
            std::size_t read(void* to, std::size_t n) override
            {
                // A browser's grow buffer has unused zeros behind the model, where the next piece would begin with its number of dimensions
                if (n == 4 && s_.find_first_not_of('\0', at_) == std::string::npos) at_ = s_.size();
                n = std::min(n, s_.size() - at_);
                std::memcpy(to, s_.data() + at_, n);
                at_ += n;
                return n;
            }

        private:
            const std::string& s_;
            std::size_t at_ = 0;
        };

        void quiet(ggml_log_level, const char*, void*) {}
        void no_prints()
        {
            static const bool once = (whisper_log_set(quiet, nullptr), true);
            (void)once;
        }

        // ggml stops the whole game when a model asks for impossible sizes: look at them first
        std::string wrong_head(const std::string& h, std::int32_t* n)
        {
            if (h.size() < 48) return "the file is empty or cut short";
            std::uint32_t magic;
            std::memcpy(&magic, h.data(), 4);
            std::memcpy(n, h.data() + 4, 44);
            if (magic == 0x46554747) return "this is a GGUF file: GMWhisper needs whisper.cpp's own ggml .bin files";
            if (magic != 0x67676d6c) return "this is not a ggml Whisper model";
            const auto in = [](std::int32_t v, std::int32_t a, std::int32_t b) { return v >= a && v <= b; };
            // vocabulary, audio context / state / heads / layers, text context / state / heads / layers, mels, type
            const bool good = in(n[0], 51000, 53000) && n[1] == 1500 && in(n[2], 64, 2048) && in(n[3], 1, 64) && n[2] % n[3] == 0 && in(n[4], 1, 64)
                && in(n[5], 64, 448) && n[6] == n[2] && in(n[7], 1, 64) && n[6] % n[7] == 0 && in(n[8], 1, 64) && (n[9] == 80 || n[9] == 128) && in(n[10] % 1000, 0, 30);
            return good ? "" : "the model is damaged, or of a kind that GMWhisper doesn't know";
        }

        whisper_alignment_heads_preset heads(const std::int32_t* n, bool multilingual)
        {
            switch (n[4])
            {
            case 4: return multilingual ? WHISPER_AHEADS_TINY : WHISPER_AHEADS_TINY_EN;
            case 6: return multilingual ? WHISPER_AHEADS_BASE : WHISPER_AHEADS_BASE_EN;
            case 12: return multilingual ? WHISPER_AHEADS_SMALL : WHISPER_AHEADS_SMALL_EN;
            case 24: return multilingual ? WHISPER_AHEADS_MEDIUM : WHISPER_AHEADS_MEDIUM_EN;
            case 32: return n[8] == 4 ? WHISPER_AHEADS_LARGE_V3_TURBO : n[9] == 128 ? WHISPER_AHEADS_LARGE_V3 : WHISPER_AHEADS_NONE;
            default: return WHISPER_AHEADS_NONE;
            }
        }

        // A sound shorter than 30 s: the model only needs to look at that much, plus some room
        int audio_ctx(std::size_t samples, bool fast)
        {
            if (!fast) return 1500;
#if defined(GMW_TUNE) // only in the bench
            static const int room = std::getenv("ROOM") ? std::atoi(std::getenv("ROOM")) : GMW_CTX_ROOM, least = std::getenv("LEAST") ? std::atoi(std::getenv("LEAST")) : GMW_CTX_LEAST;
#undef GMW_CTX_ROOM
#undef GMW_CTX_LEAST
#define GMW_CTX_ROOM room
#define GMW_CTX_LEAST least
#endif
            const int need = static_cast<int>(std::ceil(static_cast<double>(std::min<std::size_t>(samples, 30 * kRate)) / kRateD * 50)) + GMW_CTX_ROOM;
            return need >= 1400 ? 1500 : std::max(GMW_CTX_LEAST, (need + 63) / 64 * 64);
        }

        // A model with a shortened view sometimes says the last words again, or goes round in circles
        bool circles(const std::string& text)
        {
            std::vector<std::string> w;
            std::istringstream all(plain(text));
            for (std::string x; all >> x;) w.push_back(x);
            const std::size_t n = w.size();
            for (std::size_t k = 1; k <= n / 2; ++k)
            {
                std::size_t same = 0; // words that are the same as k words before
                for (std::size_t i = k; i < n; ++i)
                {
                    same = w[i] == w[i - k] ? same + 1 : 0;
                    if (same >= 2 * k || (same >= k && (k > 8 || i + 1 == n))) return true;
                }
            }
            return false;
        }

        double log_sum(double a, double b)
        {
            const double m = std::max(a, b);
            return m + std::log1p(std::exp(std::min(a, b) - m));
        }
    }

    double clock_ms() { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count(); }

    std::string library_version() { return whisper_version(); }

    std::vector<std::pair<std::string, std::string>> languages()
    {
        std::vector<std::pair<std::string, std::string>> l;
        for (int i = 0; i <= whisper_lang_max_id(); ++i) l.emplace_back(whisper_lang_str(i), whisper_lang_str_full(i));
        return l;
    }

    std::string support_problem()
    {
#if defined(GMW_NEEDS_AVX2)
        unsigned c = 0, b7 = 0, x = 0;
#ifdef _MSC_VER
        int r[4];
        __cpuid(r, 0);
        const int most = r[0];
        __cpuid(r, 1);
        c = static_cast<unsigned>(r[2]);
        if (most >= 7)
        {
            __cpuidex(r, 7, 0);
            b7 = static_cast<unsigned>(r[1]);
        }
        if (c & 1u << 27) x = static_cast<unsigned>(_xgetbv(0));
#else
        unsigned a = 0, b = 0, d = 0, hi = 0;
        __get_cpuid(1, &a, &b, &c, &d);
        unsigned a7 = 0, c7 = 0, d7 = 0;
        __get_cpuid_count(7, 0, &a7, &b7, &c7, &d7);
        if (c & 1u << 27) __asm__("xgetbv" : "=a"(x), "=d"(hi) : "c"(0));
#endif
        // FMA, AVX, F16C, AVX2, and the system saves their registers
        const bool good = (c & 1u << 12) && (c & 1u << 28) && (c & 1u << 29) && (b7 & 1u << 5) && (x & 6) == 6;
        return good ? "" : "this processor has no AVX2 (Intel before 2013, AMD before 2015)";
#elif defined(__aarch64__) && defined(__linux__)
        const unsigned long h = getauxval(AT_HWCAP); // dot product, half precision (vectors and numbers)
        return (h & 1ul << 20) && (h & 1ul << 10) && (h & 1ul << 9) ? "" : "this processor has no dot product or half precision instructions (many phones before 2019)";
#else
        return "";
#endif
    }

    Host::~Host()
    {
        if (vad_) whisper_vad_free(vad_);
        if (model_) whisper_free(model_);
    }

    bool Host::stop_now(void* self)
    {
        const Host& h = *static_cast<Host*>(self);
        return h.p_.stop(h.busy_);
    }

    // ---- loading --------------------------------------------------------------------------------------------------------

    void Host::load(Command& c)
    {
        no_prints();
        Event e;
        e.kind = Event::Loaded;
        const double start = clock_ms();
        const auto fail = [&](std::int32_t status, const std::string& why) {
            if (model_) whisper_free(model_);
            model_ = nullptr;
            e.status = status;
            e.error = why;
            p_.emit(e);
        };
        const std::string problem = support_problem();
        if (!problem.empty()) return fail(NotSupported, problem);
        std::unique_ptr<ByteSource> file = c.path.empty() ? std::make_unique<Bytes>(c.bytes) : p_.open(c.path);
        if (!file) return fail(FileNotFound, "there is no file " + c.path);

        Loading l{file.get(), std::string(48, '\0')};
        std::size_t got = 0;
        while (got < l.head.size())
        {
            const std::size_t k = file->read(&l.head[got], l.head.size() - got);
            if (k == 0) break;
            got += k;
        }
        l.head.resize(got);
        std::int32_t n[11]{};
        const std::string wrong = wrong_head(l.head, n);
        if (!wrong.empty()) return fail(LoadFailed, wrong);
        const bool multilingual = n[0] >= 51865;

        whisper_context_params p = whisper_context_default_params();
        bool graphics = false;
#if defined(GMW_METAL) && !TARGET_OS_SIMULATOR // the simulator's Metal crashes in ggml's shaders
        graphics = c.model.device == 1;
#endif
        p.use_gpu = graphics;
        exact_ = c.model.exact_times && heads(n, multilingual) != WHISPER_AHEADS_NONE;
        if (exact_)
        {
            p.flash_attn = false;
            p.dtw_token_timestamps = true;
            p.dtw_aheads_preset = heads(n, multilingual);
        }
        whisper_model_loader loader{&l, load_read, load_eof, load_close};
        try { model_ = whisper_init_with_params(&loader, p); }
        catch (const std::bad_alloc&) { return fail(OutOfMemory, "not enough memory for this model"); }
        catch (const std::exception& x) { return fail(LoadFailed, std::string("the model is damaged (") + x.what() + ")"); }
        if (l.cut) return fail(LoadFailed, "the model is cut short: download or copy it again");
        if (!model_) return fail(LoadFailed, "the model is damaged, or there is not enough memory");
        door::stop_with(model_, stop_now, this);

        static const char* const precision[] = {"f32", "f16", "q4_0", "q4_1", "q4_1", "", "", "q8_0", "q5_0", "q5_1"};
        const int type = n[10] % 1000;
        facts_.type = whisper_model_type_readable(model_);
        facts_.precision = type < 10 ? precision[type] : std::to_string(type);
        facts_.multilingual = multilingual;
        facts_.vocabulary = n[0];
        facts_.bytes = door::weight_bytes(model_);
        const int cores = static_cast<int>(std::thread::hardware_concurrency());
        facts_.threads = c.model.threads > 0 ? std::min(c.model.threads, 16) : std::clamp(cores / 2, 1, 4);
#if defined(__EMSCRIPTEN__) && !defined(__EMSCRIPTEN_PTHREADS__)
        facts_.threads = 1;
#endif
        const char* chip = graphics ? door::device_name(model_) : nullptr;
        facts_.device = chip ? 1 : 0;
        facts_.device_name = chip ? chip : "Processor";
        if (c.model.device == 1 && !chip) facts_.fallback = graphics ? "this device has no graphics chip that Metal can use" : "only Macs with Apple chips, iPhones and iPads can use the graphics chip (not the iOS simulator)";
        facts_.load_ms = clock_ms() - start;
        e.facts = facts_;
        p_.emit(e);
    }

    void Host::load_vad(Command& c)
    {
        Event e;
        e.kind = Event::VadLoaded;
        e.facts = facts_;
        const auto fail = [&](std::int32_t status, const std::string& why) {
            e.status = status;
            e.error = why;
            p_.emit(e);
        };
        if (!model_) return fail(LoadFailed, "the model itself did not load");
        std::string bytes = std::move(c.bytes);
        if (!c.path.empty())
        {
            std::unique_ptr<ByteSource> file = p_.open(c.path);
            if (!file) return fail(FileNotFound, "there is no file " + c.path);
            std::vector<char> part(1 << 16);
            for (std::size_t k; bytes.size() < (8u << 20) && (k = file->read(part.data(), part.size())) > 0;) bytes.append(part.data(), k);
        }
        // a magic number, the length of the name, then "silero-16k"
        std::uint32_t magic = 0, length = 0;
        if (bytes.size() > 64)
        {
            std::memcpy(&magic, bytes.data(), 4);
            std::memcpy(&length, bytes.data() + 4, 4);
        }
        if (magic != 0x67676d6c || length > 64 || bytes.compare(8, 6, "silero") != 0 || bytes.size() > 4000000) return fail(LoadFailed, "this is not a Silero model for whisper.cpp (ggml-silero-v6.2.0.bin)");
        Bytes source(bytes);
        Loading l{&source, ""};
        whisper_model_loader loader{&l, load_read, load_eof, load_close};
        whisper_vad_context_params p = whisper_vad_default_context_params();
        p.n_threads = 1;
        p.use_gpu = false;
        whisper_vad_context* v = nullptr;
        try { v = whisper_vad_init_with_params(&loader, p); } catch (const std::exception&) {}
        if (!v || l.cut)
        {
            if (v) whisper_vad_free(v);
            return fail(LoadFailed, "the Silero model is damaged or cut short");
        }
        if (vad_) whisper_vad_free(vad_);
        vad_ = v;
        vad_user_ = 0;
        p_.emit(e);
    }

    // ---- recordings -----------------------------------------------------------------------------------------------------

    void Host::run(Command& c)
    {
        Event e;
        e.kind = Event::Finished;
        e.id = c.id;
        Result& r = e.result;
        const double start = clock_ms();
        const auto finish = [&](std::int32_t status, const std::string& why) {
            if (status != Ok)
            {
                r = Result();
                r.status = status;
                r.error = why;
            }
            r.ms = clock_ms() - start;
            p_.emit(e);
        };
        if (p_.stop(c.id)) return finish(Cancelled, "cancelled");
        if (!model_) return finish(LoadFailed, "the model did not load");
        try
        {
            std::string bytes = std::move(c.bytes);
            if (!c.path.empty())
            {
                std::unique_ptr<ByteSource> file = p_.open(c.path);
                if (!file) return finish(FileNotFound, "there is no file " + c.path);
                std::vector<char> part(1 << 18);
                for (std::size_t k; (k = file->read(part.data(), part.size())) > 0;) bytes.append(part.data(), k);
            }
            std::size_t from = 0, size = bytes.size();
            if (c.wav)
            {
                std::string why;
                const std::int32_t s = read_wav(bytes, c.sound, from, size, why);
                if (s != Ok) return finish(s, why);
            }
            const double frames = static_cast<double>(size) / static_cast<double>(sample_bytes(c.sound.format) * static_cast<std::size_t>(c.sound.channels));
            if (frames / c.sound.rate > 3 * 3600) return finish(BadAudio, "the recording is longer than 3 hours");
            std::vector<float> sound;
            SoundReader reader;
            reader.start(c.sound);
            for (std::size_t i = 0; i < size; i += 1 << 20)
            {
                reader.push(bytes.data() + from + i, std::min<std::size_t>(size - i, 1 << 20), sound);
                if (p_.stop(c.id)) return finish(Cancelled, "cancelled");
            }
            reader.finish(sound);
            bytes = std::string();
            if (sound.empty()) return finish(BadAudio, "there is no sound in it");
            r.seconds = static_cast<double>(sound.size()) / kRateD;
            transcribe(sound, c.options, r,
                [&](double v) {
                    Event x;
                    x.kind = Event::Percent;
                    x.id = c.id;
                    x.progress = v;
                    p_.emit(x);
                },
                [&](Segment& s) {
                    Event x;
                    x.kind = Event::Piece;
                    x.id = c.id;
                    x.progress = std::min(1.0, s.finish / r.seconds);
                    x.segment = s;
                    p_.emit(x);
                });
            finish(r.status, std::string(r.error));
        }
        catch (const std::bad_alloc&) { finish(OutOfMemory, "not enough memory"); }
        catch (const std::exception& x) { finish(Failed, x.what()); }
    }

    std::int32_t Host::detect(std::vector<double>& p, const std::vector<float>& sound, std::int32_t kind)
    {
        const std::size_t frames = (sound.size() + kFrame - 1) / kFrame;
        p.assign(frames, 0);
        if (kind == VadSilero)
        {
            if (!vad_) return NoVoiceModel;
            vad_user_ = 0;
            if (!whisper_vad_detect_speech(vad_, sound.data(), static_cast<int>(sound.size()))) return Failed;
            const int n = whisper_vad_n_probs(vad_);
            for (std::size_t i = 0; i < frames && static_cast<int>(i) < n; ++i) p[i] = static_cast<double>(whisper_vad_probs(vad_)[i]);
            return Ok;
        }
        // the whole recording is there: its quiet tenth is the background
        std::vector<double> db(frames);
        std::vector<float> last(kFrame, 0.0f);
        for (std::size_t i = 0; i < frames; ++i)
        {
            const float* f = sound.data() + i * kFrame;
            if (i + 1 == frames)
            {
                std::copy(f, sound.data() + sound.size(), last.begin());
                f = last.data();
            }
            db[i] = EnergyVad::loudness(f);
        }
        std::vector<double> sorted = db;
        std::sort(sorted.begin(), sorted.end());
        // speech without a pause has no quiet tenth: the background is always well below the loud parts
        const double background = std::max(-62.0, std::min(sorted[frames / 10], sorted[frames * 9 / 10] - 20));
        // sound that never changes is no speech: a fan, a hum
        const bool steady = sorted[frames * 9 / 10] - sorted[frames / 10] < 4 && frames > 15;
        for (std::size_t i = 0; i < frames && !steady; ++i) p[i] = std::clamp((db[i] - background - 5) / 10, 0.0, 1.0);
        return Ok;
    }

    void Host::transcribe(const std::vector<float>& all, const Options& o, Result& r, const Percent& percent, const Piece& piece)
    {
        const auto fail = [&](std::int32_t status, const std::string& why) {
            r.status = status;
            r.error = why;
        };
        const auto ended = [&](const std::string& what) { p_.stop(busy_) ? fail(Cancelled, "cancelled") : fail(Failed, "the model could not " + what); };
        if (!facts_.multilingual && (o.translate || (o.language != "auto" && o.language != "en"))) return fail(InvalidArgument, "this model only knows English: use a multilingual one (without .en in its name)");
        if (!facts_.multilingual && o.detect_only) return fail(InvalidArgument, "this model only knows English: it can't detect languages");

        // only the parts with speech, with a short silence between them, and where each came from
        struct Part { std::size_t at, from, size; };
        std::vector<Part> parts;
        std::vector<float> cut;
        const std::vector<float>* sound = &all;
        if (o.vad != VadNone)
        {
            std::vector<double> p;
            const std::int32_t s = detect(p, all, o.vad);
            if (s != Ok) return fail(s, s == NoVoiceModel ? "WhisperVad.Silero needs whisper_model_load_vad first" : "the voice detection failed");
            for (const Span& x : spans(p, o.vad_threshold, all.size()))
            {
                if (!cut.empty()) cut.insert(cut.end(), kRate / 5, 0.0f);
                parts.push_back({cut.size(), x.from, x.to - x.from});
                cut.insert(cut.end(), all.begin() + static_cast<std::ptrdiff_t>(x.from), all.begin() + static_cast<std::ptrdiff_t>(x.to));
            }
            if (parts.empty()) return; // nobody spoke: no text, and no invented one
            sound = &cut;
        }
        const double seconds = r.seconds;
        const std::function<double(double)> real = [&parts, seconds](double t) { // seconds in the cut sound -> in the recording
            if (parts.empty()) return std::clamp(t, 0.0, seconds);
            const double s = t * kRateD;
            std::size_t i = parts.size() - 1;
            while (i > 0 && s < static_cast<double>(parts[i].at)) --i;
            return (static_cast<double>(parts[i].from) + std::clamp(s - static_cast<double>(parts[i].at), 0.0, static_cast<double>(parts[i].size))) / kRateD;
        };
        // whisper.cpp refuses less than 0.1 s, and hears the end of a word better with silence after it
        std::vector<float> longer;
        const std::size_t least = static_cast<std::size_t>(kRate) * 12 / 10;
        if (sound->size() < least)
        {
            longer = *sound;
            longer.resize(least, 0.0f);
            sound = &longer;
        }

        int ctx = audio_ctx(sound->size(), o.fast);
        const bool later = ctx < 1500; // the pieces are only sure at the end
        const int threads = facts_.threads, samples = static_cast<int>(sound->size());
        std::string language = facts_.multilingual ? o.language : "en";
        if (language == "auto")
        {
            std::vector<float> p(static_cast<std::size_t>(whisper_lang_max_id()) + 1, 0.0f);
            if (whisper_pcm_to_mel(model_, sound->data(), std::min(samples, 30 * kRate), threads) != 0) return ended("read the sound");
            door::set_audio_ctx(model_, ctx);
            const int id = door::detect_language(model_, threads, p.data(), stop_now, this);
            if (id < 0 || p_.stop(busy_)) return ended("detect the language");
            language = whisper_lang_str(id);
            r.language_p = static_cast<double>(p[static_cast<std::size_t>(id)]);
        }
        r.language = language;
        if (o.detect_only)
        {
            r.speech = true;
            return;
        }

        const bool commands = !o.phrases.empty() && samples <= 30 * kRate;
        whisper_full_params p = whisper_full_default_params(o.beam > 1 ? WHISPER_SAMPLING_BEAM_SEARCH : WHISPER_SAMPLING_GREEDY);
        p.beam_search.beam_size = o.beam;
        p.greedy.best_of = 3;
        p.n_threads = threads;
        p.audio_ctx = ctx;
        p.language = language.c_str();
        p.translate = o.translate;
        p.no_context = true;
        p.print_progress = p.print_realtime = p.print_special = p.print_timestamps = false;
        p.suppress_nst = !o.sounds;
        p.temperature = static_cast<float>(o.temperature);
        p.temperature_inc = o.retry ? 0.4f : 0.0f;
        p.initial_prompt = o.prompt.empty() ? nullptr : o.prompt.c_str();
        p.token_timestamps = o.words || o.max_letters > 0;
        p.max_len = o.max_letters;
        p.split_on_word = true;
        // a model that goes round in circles must not take long: nobody says more than 10 tokens a second
        if (ctx < 1500) p.max_tokens = std::max(24, static_cast<int>(static_cast<double>(samples) / kRateD * 10));
        if (commands && !o.words) p.single_segment = p.no_timestamps = true;
        p.abort_callback = stop_now;
        p.abort_callback_user_data = this;
        struct Tell
        {
            Host* h;
            const Options& o;
            const Percent& percent;
            const Piece& piece;
            const std::function<double(double)>& real;
            int told;
        } tell{this, o, percent, piece, real, 0};
        if (percent)
        {
            p.progress_callback_user_data = &tell;
            p.progress_callback = [](whisper_context*, whisper_state*, int v, void* t) { static_cast<Tell*>(t)->percent(std::clamp(v / 100.0, 0.0, 1.0)); };
        }
        if (piece && ctx == 1500)
        {
            p.new_segment_callback_user_data = &tell;
            p.new_segment_callback = [](whisper_context* c, whisper_state*, int fresh, void* t) {
                Tell& w = *static_cast<Tell*>(t);
                const int count = whisper_full_n_segments(c);
                for (int i = std::max(0, count - fresh); i < count; ++i)
                {
                    Segment s;
                    if (!w.h->read_segment(i, w.o.words, w.real, s)) continue;
                    s.index = w.told++;
                    w.piece(s);
                }
            };
        }
        if (whisper_full(model_, p, sound->data(), samples) != 0 || p_.stop(busy_)) return ended("read this sound");
        const auto heard = [this] {
            std::string t;
            for (int i = 0; i < whisper_full_n_segments(model_); ++i) t += whisper_full_get_segment_text(model_, i);
            return t;
        };
        if (ctx < 1500 && o.retry && circles(heard()))
        {
            p.audio_ctx = ctx = 1500;
            p.max_tokens = 0;
            if (whisper_full(model_, p, sound->data(), samples) != 0 || p_.stop(busy_)) return ended("read this sound");
        }

        const int n = whisper_full_n_segments(model_);
        for (int i = 0; i < n; ++i)
        {
            Segment s;
            if (!read_segment(i, o.words, real, s)) continue;
            s.index = static_cast<std::int32_t>(r.segments.size());
            if (later && piece) piece(s);
            r.text += (r.text.empty() ? "" : " ") + s.text;
            r.segments.push_back(std::move(s));
        }
        r.speech = !r.text.empty();
        if (o.phrases.empty()) return;
        if (commands && r.speech) phrases(ctx, o, r);
        else for (const std::string& x : o.phrases) r.phrase_scores.push_back(r.speech ? likeness(r.text, x) : 0);
        if (r.status != Ok) return;
        for (std::size_t i = 0; i < r.phrase_scores.size(); ++i)
            if (r.phrase < 0 || r.phrase_scores[i] > r.phrase_score)
            {
                r.phrase = static_cast<std::int32_t>(i);
                r.phrase_score = r.phrase_scores[i];
            }
        if (r.phrase_score < 0.02)
        {
            r.phrase = -1;
            r.phrase_score = 0;
        }
        else r.phrase_text = o.phrases[static_cast<std::size_t>(r.phrase)];
    }

    bool Host::read_segment(int i, bool words, const std::function<double(double)>& real, Segment& s)
    {
        s.index = i;
        s.text = trim(valid_utf8(whisper_full_get_segment_text(model_, i)));
        if (plain(s.text).empty()) return false; // "..." or "-" is what Whisper makes of noise
        s.start = real(static_cast<double>(whisper_full_get_segment_t0(model_, i)) / 100);
        s.finish = std::max(s.start, real(static_cast<double>(whisper_full_get_segment_t1(model_, i)) / 100));
        s.no_speech = static_cast<double>(whisper_full_get_segment_no_speech_prob(model_, i));
        const int n = whisper_full_n_tokens(model_, i);
        double sum = 0;
        int count = 0, in_word = 0;
        const auto close = [&](double at) {
            if (s.words.empty()) return;
            Word& w = s.words.back();
            w.p /= std::max(1, in_word);
            if (exact_) w.finish = std::max(w.start, at);
        };
        for (int k = 0; k < n; ++k)
        {
            const whisper_token_data d = whisper_full_get_token_data(model_, i, k);
            if (d.id >= whisper_token_eot(model_)) continue;
            sum += static_cast<double>(d.p);
            ++count;
            if (!words) continue;
            const std::string& t = door::token_text(model_, d.id);
            if (t.empty()) continue;
            const bool whole = !s.words.empty() && valid_utf8(s.words.back().text) == s.words.back().text; // ends with a whole letter
            const bool letters = !plain(t).empty();
            // a new word starts with a space. Chinese, Japanese and Thai have none: there every token is a word
            const bool fresh = s.words.empty() || (t[0] == ' ' && letters) || (whole && letters && static_cast<unsigned char>(t[0]) >= 0xE0);
            const double a = real(static_cast<double>(exact_ && d.t_dtw >= 0 ? d.t_dtw : d.t0) / 100), b = real(static_cast<double>(d.t1) / 100);
            if (fresh)
            {
                close(a);
                s.words.push_back({t, a, std::max(a, b), static_cast<double>(d.p)});
                in_word = 1;
                continue;
            }
            Word& w = s.words.back();
            w.text += t;
            w.finish = std::max(w.finish, b);
            w.p += static_cast<double>(d.p);
            ++in_word;
        }
        close(s.finish);
        double last = s.start;
        for (Word& w : s.words)
        {
            w.text = trim(valid_utf8(w.text));
            w.start = std::max(last, w.start);
            w.finish = std::max(w.start, w.finish);
            last = w.start;
        }
        s.words.erase(std::remove_if(s.words.begin(), s.words.end(), [](const Word& w) { return w.text.empty(); }), s.words.end());
        s.p = count ? sum / count : 0;
        return true;
    }

    // How likely each phrase is after this sound: the model reads every phrase token by token, beside the text it heard by itself
    void Host::phrases(int ctx, const Options& o, Result& r)
    {
        struct Try
        {
            std::vector<whisper_token> tokens;
            int phrase;
            double log_p;
        };
        std::vector<Try> tries;
        const auto add = [&](const std::string& text, int phrase) {
            const std::string spaced = " " + trim(text);
            std::vector<whisper_token> t(spaced.size() + 8);
            const int n = whisper_tokenize(model_, spaced.c_str(), t.data(), static_cast<int>(t.size()));
            if (n <= 0 || n > 100) return;
            t.resize(static_cast<std::size_t>(n));
            for (const Try& x : tries)
                if (x.phrase == phrase && x.tokens == t) return;
            tries.push_back({std::move(t), phrase, 0});
        };
        const auto both = [&](std::string text, int phrase) { // the model writes sentences: Open the door.
            while (!text.empty() && std::string(".!?, ").find(text.back()) != std::string::npos) text.pop_back();
            add(text, phrase);
            if (text.empty() || text[0] < 'a' || text[0] > 'z') return;
            text[0] = static_cast<char>(text[0] - 32);
            add(text, phrase);
        };
        for (std::size_t i = 0; i < o.phrases.size(); ++i) both(o.phrases[i], static_cast<int>(i));
        if (r.text.size() < 250) both(r.text, -1);

        r.phrase_scores.assign(o.phrases.size(), 0);
        const auto broke = [&] {
            const bool stopped = p_.stop(busy_);
            r.status = stopped ? Cancelled : Failed;
            r.error = stopped ? "cancelled" : "the model could not compare the phrases";
        };
        // what the encoder found for this sound is still there
        door::set_audio_ctx(model_, ctx);
        std::vector<whisper_token> start{whisper_token_sot(model_)};
        if (facts_.multilingual)
        {
            start.push_back(whisper_token_lang(model_, whisper_lang_id(r.language.c_str())));
            start.push_back(o.translate ? whisper_token_translate(model_) : whisper_token_transcribe(model_));
        }
        start.push_back(whisper_token_not(model_));

        const int eot = whisper_token_eot(model_), root = static_cast<int>(start.size());
        std::vector<whisper_token> ends{eot};
        for (const char* s : {".", "!", "?", ","})
        {
            whisper_token t = 0;
            if (whisper_tokenize(model_, s, &t, 1) == 1) ends.push_back(t);
        }
        bool broken = false;
        // everybody in `who` shares the first `depth` tokens, and the model has just read those
        const std::function<void(const std::vector<std::size_t>&, int)> walk = [&](const std::vector<std::size_t>& who, int depth) {
            const float* l = whisper_get_logits(model_);
            const double most = static_cast<double>(*std::max_element(l, l + eot + 1));
            double sum = 0;
            for (int i = 0; i <= eot; ++i) sum += std::exp(static_cast<double>(l[i]) - most);
            const double base = most + std::log(sum);
            std::map<whisper_token, std::pair<double, std::vector<std::size_t>>> next;
            for (const std::size_t w : who)
            {
                Try& t = tries[w];
                if (static_cast<int>(t.tokens.size()) == depth)
                {
                    double end = static_cast<double>(l[eot]) - base;
                    for (std::size_t k = 1; k < ends.size(); ++k) end = log_sum(end, static_cast<double>(l[ends[k]]) - base);
                    t.log_p += end;
                    continue;
                }
                const whisper_token x = t.tokens[static_cast<std::size_t>(depth)];
                auto& n = next[x];
                n.first = static_cast<double>(l[x]) - base;
                n.second.push_back(w);
            }
            for (const auto& n : next)
            {
                for (const std::size_t w : n.second.second) tries[w].log_p += n.second.first;
                if (broken || p_.stop(busy_) || whisper_decode(model_, &n.first, 1, root + depth, facts_.threads) != 0)
                {
                    broken = true;
                    return;
                }
                walk(n.second.second, depth + 1);
            }
        };
        if (whisper_decode(model_, start.data(), root, 0, facts_.threads) != 0) return broke();
        std::vector<std::size_t> everyone(tries.size());
        std::iota(everyone.begin(), everyone.end(), std::size_t{0});
        walk(everyone, 0);
        if (broken) return broke();

        // Each phrase against the best explanation of the sound, per token, and a little by how alike the letters are
        std::vector<double> best(o.phrases.size(), -1e9);
        std::vector<std::size_t> length(o.phrases.size(), 1);
        double top = -1e9;
        for (const Try& t : tries)
        {
            top = std::max(top, t.log_p);
            if (t.phrase < 0) continue;
            const std::size_t i = static_cast<std::size_t>(t.phrase);
            if (t.log_p <= best[i]) continue;
            best[i] = t.log_p;
            length[i] = t.tokens.size() + 1;
        }
        for (std::size_t i = 0; i < best.size(); ++i)
        {
            const double letters = likeness(r.text, o.phrases[i]);
            const double sounds = std::exp((best[i] - top) / static_cast<double>(length[i]));
            r.phrase_scores[i] = letters >= 0.999 ? 1 : std::clamp(sounds * (0.2 + 0.8 * letters), 0.0, 1.0);
        }
    }
}
