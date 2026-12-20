// GMWhisper: the working side. One Host has one model and does one thing after the other, on a thread or in a Web Worker
#pragma once

#include "core/wh_audio.h"

#include <functional>
#include <map>
#include <memory>

struct whisper_context;
struct whisper_vad_context;

namespace gwh
{
    struct ByteSource // a file that is read from front to back
    {
        virtual ~ByteSource() = default;
        virtual std::size_t read(void* to, std::size_t n) = 0;
    };

    struct Platform
    {
        std::function<void(Event&)> emit;
        std::function<bool(std::int32_t id)> stop;                           // was this job or listener cancelled, or everything?
        std::function<std::unique_ptr<ByteSource>(const std::string&)> open; // null: no such file
    };

    class Host
    {
    public:
        explicit Host(Platform p) : p_(std::move(p)) {}
        ~Host();
        Host(const Host&) = delete;
        Host& operator=(const Host&) = delete;
        void execute(Command& c);
        void idle(); // nothing waits: time for the text so far of the listeners

    private:
        using Percent = std::function<void(double)>;
        using Piece = std::function<void(Segment&)>;
        struct Listener
        {
            LiveOptions o;
            SoundReader reader;
            EnergyVad energy;
            std::vector<float> wait, sound;   // less than a frame, and the utterance or what came just before it
            std::int64_t seen = 0, begin = 0; // samples since the start, and the first one of `sound`
            bool speaking = false;
            std::int32_t utterance = 0, loud = 0, frames = 0;
            std::size_t quiet = 0, told = 0;
            double level = 0, speech_p = 0, partial_ms = 0;
        };
        Platform p_;
        whisper_context* model_ = nullptr;
        whisper_vad_context* vad_ = nullptr;
        ModelFacts facts_;
        bool exact_ = false;
        std::map<std::int32_t, Listener> live_;
        std::int32_t vad_user_ = 0; // the listener whose sound the Silero network remembers
        std::int32_t busy_ = 0;     // what p_.stop is asked about

        void load(Command& c);
        void load_vad(Command& c);
        void run(Command& c);
        void transcribe(const std::vector<float>& sound, const Options& o, Result& r, const Percent& percent, const Piece& piece);
        void phrases(int ctx, const Options& o, Result& r);
        bool read_segment(int i, bool words, const std::function<double(double)>& real, Segment& s);
        std::int32_t detect(std::vector<double>& p, const std::vector<float>& sound, std::int32_t kind);

        void live_start(Command& c);
        void live_sound(std::int32_t id, Listener& l, const std::vector<float>& sound);
        void live_frame(std::int32_t id, Listener& l, const float* frame);
        void live_partial(std::int32_t id, Listener& l);
        void live_final(std::int32_t id, Listener& l);
        void live_end(std::int32_t id, std::int32_t status, const std::string& why);
        void live_event(std::int32_t id, const Listener& l, Event& e);
        static bool stop_now(void* self);
    };

    std::string library_version();
    std::string support_problem(); // "": this processor can run it
    std::vector<std::pair<std::string, std::string>> languages();
    double clock_ms();
}
