// GMWhisper: what the game's side and the working side tell each other. The working side is a thread on native platforms and a
// Web Worker in a browser, so everything here can also be written into bytes and read back.
#pragma once

#include <cstdint>
#include <cstring>
#include <string>
#include <type_traits>
#include <vector>

namespace gwh
{
    enum Status : std::int32_t { Ok = 0, InvalidHandle = -1, InvalidArgument = -2, FileNotFound = -3, LoadFailed = -4, OutOfMemory = -5, NotSupported = -6, Cancelled = -7, Failed = -8, BadAudio = -9, NoVoiceModel = -10 };
    enum Format : std::int32_t { S16 = 0, F32 = 1, U8 = 2, S24 = 3, S32 = 4 }; // the last two only in .wav files
    enum Vad : std::int32_t { VadNone = 0, VadEnergy = 1, VadSilero = 2 };
    enum LiveKind : std::int32_t { SpeechStarted = 1, Partial = 2, Final = 3, Level = 4, Stopped = 5 };

    constexpr std::int32_t kRate = 16000; // what Whisper listens to

    struct ModelOptions
    {
        std::int32_t device = 0, threads = 0;
        bool exact_times = false;
        template<class A> void io(A& a) { a(device, threads, exact_times); }
    };
    struct Options
    {
        std::string language = "auto", prompt;
        bool translate = false, detect_only = false, words = false, fast = true, retry = true, sounds = false;
        std::vector<std::string> phrases;
        std::int32_t vad = VadNone, beam = 1, max_letters = 0;
        double vad_threshold = 0.5, temperature = 0;
        template<class A> void io(A& a) { a(language, prompt, translate, detect_only, words, fast, retry, sounds, phrases, vad, beam, max_letters, vad_threshold, temperature); }
    };
    struct SoundFormat
    {
        std::int32_t rate = kRate, channels = 1, format = S16;
        template<class A> void io(A& a) { a(rate, channels, format); }
    };
    struct LiveOptions
    {
        SoundFormat sound;
        std::int32_t silence_ms = 600, min_speech_ms = 120, partial_ms = 800;
        double max_speech = 20;
        bool level = false;
        Options run;
        template<class A> void io(A& a) { a(sound, silence_ms, min_speech_ms, partial_ms, max_speech, level, run); }
    };

    struct Command
    {
        enum Kind : std::int32_t { Load = 1, LoadVad, Run, LiveStart, LiveFeed, LiveFlush, LiveFinish, LiveStop };
        std::int32_t kind = 0, id = 0; // id: the job or the listener
        std::string path, bytes;       // a file to read, or the data itself (model, .wav or samples)
        bool wav = false;
        ModelOptions model;
        SoundFormat sound;
        Options options;
        LiveOptions live;
        template<class A> void io(A& a) { a(kind, id, path, bytes, wav, model, sound, options, live); }
    };

    struct ModelFacts
    {
        std::string type, precision, device_name, fallback;
        bool multilingual = false;
        std::int32_t vocabulary = 0, device = 0, threads = 0;
        double bytes = 0, load_ms = 0;
        template<class A> void io(A& a) { a(type, precision, device_name, fallback, multilingual, vocabulary, device, threads, bytes, load_ms); }
    };
    struct Word
    {
        std::string text;
        double start = 0, finish = 0, p = 0;
        template<class A> void io(A& a) { a(text, start, finish, p); }
    };
    struct Segment
    {
        std::int32_t index = 0;
        std::string text;
        double start = 0, finish = 0, p = 0, no_speech = 0;
        std::vector<Word> words;
        template<class A> void io(A& a) { a(index, text, start, finish, p, no_speech, words); }
    };
    struct Result
    {
        std::int32_t status = Ok, phrase = -1;
        std::string error, text, language, phrase_text;
        double language_p = 0, phrase_score = 0, seconds = 0, ms = 0;
        bool speech = false;
        std::vector<Segment> segments;
        std::vector<double> phrase_scores;
        template<class A> void io(A& a) { a(status, phrase, error, text, language, phrase_text, language_p, phrase_score, seconds, ms, speech, segments, phrase_scores); }
    };
    struct Event
    {
        enum Kind : std::int32_t { Loaded = 1, VadLoaded, Percent, Piece, Finished, Live };
        std::int32_t kind = 0, id = 0, status = Ok, live_kind = 0, utterance = 0;
        std::string error, text;
        double progress = 0, level = 0, speech_p = 0, start = 0, delay = 0;
        ModelFacts facts;
        Segment segment;
        Result result;
        template<class A> void io(A& a) { a(kind, id, status, live_kind, utterance, error, text, progress, level, speech_p, start, delay, facts, segment, result); }
    };

    // Bytes and back. Both sides are always the same build, so there are no versions
    class Writer
    {
    public:
        std::string out;
        template<class... T> void operator()(T&... v) { (put(v), ...); }

    private:
        void put(std::string& s) { size(s.size()); out += s; }
        template<class T> void put(std::vector<T>& v) { size(v.size()); for (T& x : v) put(x); }
        template<class T> void put(T& v)
        {
            if constexpr (std::is_arithmetic_v<T>) out.append(reinterpret_cast<const char*>(&v), sizeof v);
            else v.io(*this);
        }
        void size(std::size_t n) { std::uint32_t u = static_cast<std::uint32_t>(n); put(u); }
    };
    class Reader
    {
    public:
        Reader(const char* p, std::size_t n) : p_(p), end_(p + n) {}
        bool good = true;
        template<class... T> void operator()(T&... v) { (get(v), ...); }

    private:
        const char *p_, *end_;
        void get(std::string& s)
        {
            const std::size_t n = size();
            if (good) { s.assign(p_, n); p_ += n; }
        }
        template<class T> void get(std::vector<T>& v)
        {
            const std::size_t n = size();
            v.clear();
            for (std::size_t i = 0; good && i < n; ++i) { v.emplace_back(); get(v.back()); }
        }
        template<class T> void get(T& v)
        {
            if constexpr (std::is_arithmetic_v<T>)
            {
                if (static_cast<std::size_t>(end_ - p_) < sizeof v) { good = false; return; }
                std::memcpy(&v, p_, sizeof v);
                p_ += sizeof v;
            }
            else v.io(*this);
        }
        std::size_t size()
        {
            std::uint32_t n = 0;
            get(n);
            if (n > static_cast<std::size_t>(end_ - p_)) good = false;
            return good ? n : 0;
        }
    };
    template<class T> std::string pack(T& v) { Writer w; w(v); return std::move(w.out); }
    template<class T> bool unpack(const char* p, std::size_t n, T& v) { Reader r(p, n); r(v); return r.good; }
}
