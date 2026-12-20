// GMWhisper: the game's side. Knows every model, job and listener, checks what the game asks for, and passes answers on.
// The same on every platform; `backend` is a thread per model (src/native/wh_thread.cpp) or a Web Worker (src/web/wh_web.cpp)
#pragma once

#include "wh_types.h"

#include <functional>

namespace gwh
{
    namespace backend
    {
        void start(std::int32_t model);
        void send(std::int32_t model, Command&& c);
        void cancel(std::int32_t model, std::int32_t id);
        void close(std::int32_t model); // stops what it does and forgets it. Answers that still come are ignored
        void wait_closed();             // until nothing runs any more
        std::string support_problem();
        std::string library_version();
    }

    struct ModelState
    {
        std::int32_t model = 0, status = Ok;
        bool ready = false, has_vad = false;
        std::string error;
        ModelFacts facts;
    };
    struct Progress { std::int32_t job = 0, kind = 0; double progress = 0; Segment segment; };

    using ModelCallback = std::function<void(const ModelState&)>;
    using ResultCallback = std::function<void(std::int32_t job, const Result&)>;
    using ProgressCallback = std::function<void(const Progress&)>;
    using LiveCallback = std::function<void(const Event&)>;

    namespace front
    {
        std::int32_t fail(std::int32_t status, const std::string& why); // remembers the reason and gives the status back
        std::string last_error();

        std::int32_t load(std::string path, std::string bytes, const ModelOptions& o, ModelCallback done);
        std::int32_t load_vad(std::int32_t model, std::string path, std::string bytes, ModelCallback done);
        std::int32_t release(std::int32_t model);
        bool state(std::int32_t model, ModelState& s);

        std::int32_t check(const SoundFormat& f);
        std::int32_t check(Options& o);
        std::int32_t transcribe(std::int32_t model, std::string path, std::string bytes, const SoundFormat& f, Options o, ResultCallback done);
        std::int32_t follow(std::int32_t job, ProgressCallback tell);
        std::int32_t cancel(std::int32_t job);
        bool active_job(std::int32_t job);

        std::int32_t live_start(std::int32_t model, LiveOptions o, LiveCallback tell);
        std::int32_t live_feed(std::int32_t id, std::string bytes);
        std::int32_t live_tell(std::int32_t id, std::int32_t kind); // Command::LiveFlush, LiveFinish, LiveStop
        bool active_live(std::int32_t id);

        void counts(std::int32_t& models, std::int32_t& jobs, std::int32_t& lives);
        void shutdown();

        void on_event(std::int32_t model, Event& e); // from the backend, on any thread
        void on_broken(std::int32_t model, std::int32_t status, const std::string& why); // the backend died (a Web Worker can)
    }

    const std::vector<std::pair<const char*, const char*>>& all_languages(); // code, name
}
