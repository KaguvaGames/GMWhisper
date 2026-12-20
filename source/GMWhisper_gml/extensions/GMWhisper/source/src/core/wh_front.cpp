#include "wh_front.h"
#include "wh_audio.h"
#include "wh_text.h"

#include <algorithm>
#include <cmath>
#include <map>
#include <mutex>

namespace gwh::front
{
    namespace
    {
        struct Model
        {
            ModelState state;
            ModelCallback loaded, vad_loaded;
            bool vad_waits = false;
        };
        struct Job
        {
            std::int32_t model = 0;
            ResultCallback done;
            ProgressCallback tell;
            std::vector<Progress> early; // pieces that came before whisper_job_on_progress
        };
        struct Live
        {
            std::int32_t model = 0;
            SoundFormat sound;
            LiveCallback tell;
            double fed = 0, seen = 0; // seconds
            bool ending = false;
        };
        struct All
        {
            std::mutex lock;
            std::map<std::int32_t, Model> models;
            std::map<std::int32_t, Job> jobs;
            std::map<std::int32_t, Live> lives;
            std::int32_t next = 1;
            std::string error;
        };
        // never destroyed: a thread may still look at it while the game closes
        All& all()
        {
            static All* a = new All;
            return *a;
        }
        using Guard = std::lock_guard<std::mutex>;

        constexpr double kMostWaiting = 600; // seconds of live sound that may wait

        std::string number(std::int32_t n) { return std::to_string(n); }
        std::int32_t no_model(std::int32_t m) { return fail(InvalidHandle, "there is no model " + number(m)); }
        // Under the lock
        Model* usable(std::int32_t m, std::int32_t& status, std::string& why)
        {
            const auto i = all().models.find(m);
            if (i == all().models.end()) { status = InvalidHandle; why = "there is no model " + number(m); return nullptr; }
            if (i->second.state.status != Ok) { status = i->second.state.status; why = "the model did not load: " + i->second.state.error; return nullptr; }
            return &i->second;
        }
    }

    std::int32_t fail(std::int32_t status, const std::string& why)
    {
        Guard g(all().lock);
        all().error = why;
        return status;
    }
    std::string last_error()
    {
        Guard g(all().lock);
        return all().error;
    }

    std::int32_t load(std::string path, std::string bytes, const ModelOptions& o, ModelCallback done)
    {
        if (path.empty() && bytes.empty()) return fail(InvalidArgument, "no file name and no data");
        if (o.device < 0 || o.device > 1) return fail(InvalidArgument, "device must be a WhisperDevice");
        if (o.threads < 0 || o.threads > 64) return fail(InvalidArgument, "threads must be 0 to 64");
        std::int32_t id;
        {
            Guard g(all().lock);
            id = all().next++;
            Model& m = all().models[id];
            m.state.model = id;
            m.loaded = std::move(done);
        }
        backend::start(id);
        Command c;
        c.kind = Command::Load;
        c.path = std::move(path);
        c.bytes = std::move(bytes);
        c.model = o;
        backend::send(id, std::move(c));
        return id;
    }

    std::int32_t load_vad(std::int32_t model, std::string path, std::string bytes, ModelCallback done)
    {
        if (path.empty() && bytes.empty()) return fail(InvalidArgument, "no file name and no data");
        std::int32_t status = Ok;
        std::string why;
        {
            Guard g(all().lock);
            Model* m = usable(model, status, why);
            if (m && m->vad_waits) { status = InvalidArgument; why = "a voice model is already being loaded for this model"; }
            else if (m)
            {
                m->vad_waits = true;
                m->vad_loaded = std::move(done);
            }
        }
        if (status != Ok) return fail(status, why);
        Command c;
        c.kind = Command::LoadVad;
        c.path = std::move(path);
        c.bytes = std::move(bytes);
        backend::send(model, std::move(c));
        return Ok;
    }

    namespace
    {
        // Everybody who waits for an answer gets one
        std::int32_t end(std::int32_t model, bool forget, std::int32_t status, const std::string& why)
        {
            ModelState state;
            ModelCallback loaded, vad_loaded;
            std::vector<std::pair<std::int32_t, ResultCallback>> jobs;
            std::vector<std::pair<std::int32_t, LiveCallback>> lives;
            {
                Guard g(all().lock);
                const auto i = all().models.find(model);
                if (i == all().models.end()) { all().error = "there is no model " + number(model); return InvalidHandle; }
                Model& m = i->second;
                m.state.ready = m.vad_waits = false;
                m.state.status = status;
                m.state.error = why;
                state = m.state;
                loaded = std::move(m.loaded);
                vad_loaded = std::move(m.vad_loaded);
                m.loaded = m.vad_loaded = nullptr;
                if (forget) all().models.erase(i);
                for (auto k = all().jobs.begin(); k != all().jobs.end();)
                {
                    if (k->second.model != model) { ++k; continue; }
                    jobs.emplace_back(k->first, std::move(k->second.done));
                    k = all().jobs.erase(k);
                }
                for (auto k = all().lives.begin(); k != all().lives.end();)
                {
                    if (k->second.model != model) { ++k; continue; }
                    lives.emplace_back(k->first, std::move(k->second.tell));
                    k = all().lives.erase(k);
                }
            }
            backend::close(model);
            if (loaded) loaded(state);
            if (vad_loaded) vad_loaded(state);
            Result r;
            r.status = status;
            r.error = why;
            for (const auto& j : jobs)
                if (j.second) j.second(j.first, r);
            for (const auto& l : lives)
            {
                Event e;
                e.kind = Event::Live;
                e.id = l.first;
                e.live_kind = Stopped;
                e.result = r;
                if (l.second) l.second(e);
            }
            return Ok;
        }
    }

    std::int32_t release(std::int32_t model) { return end(model, true, Cancelled, "the model was freed"); }
    void on_broken(std::int32_t model, std::int32_t status, const std::string& why)
    {
        (void)fail(status, why);
        (void)end(model, false, status, why);
    }

    bool state(std::int32_t model, ModelState& s)
    {
        {
            Guard g(all().lock);
            const auto i = all().models.find(model);
            if (i != all().models.end()) { s = i->second.state; return true; }
        }
        s.model = model;
        s.status = no_model(model);
        s.error = last_error();
        return false;
    }

    std::int32_t check(const SoundFormat& f)
    {
        if (f.rate < 4000 || f.rate > 192000) return fail(InvalidArgument, "the sample rate must be 4000 to 192000, not " + number(f.rate));
        if (f.channels < 1 || f.channels > 8) return fail(InvalidArgument, "there must be 1 to 8 channels, not " + number(f.channels));
        if (f.format < S16 || f.format > U8) return fail(InvalidArgument, "format must be a WhisperFormat");
        return Ok;
    }

    std::int32_t check(Options& o)
    {
        for (char& c : o.language)
            if (c >= 'A' && c <= 'Z') c = static_cast<char>(c + 32);
        if (o.language.empty()) o.language = "auto";
        bool known = o.language == "auto";
        for (const auto& l : all_languages())
            if (o.language == l.first || o.language == l.second) { o.language = l.first; known = true; break; }
        if (!known) return fail(InvalidArgument, "Whisper doesn't know the language \"" + o.language + "\": use a code such as \"en\" or \"es\", or \"auto\"");
        if (o.vad < VadNone || o.vad > VadSilero) return fail(InvalidArgument, "vad must be a WhisperVad");
        if (!(o.vad_threshold >= 0.05 && o.vad_threshold <= 0.95)) return fail(InvalidArgument, "vad_threshold must be 0.05 to 0.95");
        if (o.beam < 1 || o.beam > 8) return fail(InvalidArgument, "beam must be 1 to 8");
        if (!(o.temperature >= 0 && o.temperature <= 1)) return fail(InvalidArgument, "temperature must be 0 to 1");
        if (o.max_letters < 0 || o.max_letters > 10000) return fail(InvalidArgument, "max_letters must be 0 to 10000");
        if (o.prompt.size() > 20000) return fail(InvalidArgument, "the prompt is too long");
        if (o.phrases.size() > 200) return fail(InvalidArgument, "there are " + std::to_string(o.phrases.size()) + " phrases, 200 is the most");
        o.prompt = valid_utf8(joined_halves(o.prompt));
        for (std::string& p : o.phrases)
        {
            p = valid_utf8(joined_halves(p));
            if (plain(p).empty()) return fail(InvalidArgument, "a phrase has no letters in it");
            if (p.size() > 400) return fail(InvalidArgument, "a phrase is longer than 400 bytes: " + p.substr(0, 40) + "...");
        }
        return Ok;
    }

    std::int32_t transcribe(std::int32_t model, std::string path, std::string bytes, const SoundFormat& f, Options o, ResultCallback done)
    {
        const bool file = !path.empty();
        if (!file && bytes.empty()) return fail(BadAudio, "there is no sound: the size is 0, or the file name is empty");
        std::int32_t status = file ? Ok : check(f);
        if (status == Ok) status = check(o);
        if (status != Ok) return status;
        std::string why;
        std::int32_t id = 0;
        {
            Guard g(all().lock);
            if (usable(model, status, why))
            {
                id = all().next++;
                Job& j = all().jobs[id];
                j.model = model;
                j.done = std::move(done);
            }
        }
        if (status != Ok) return fail(status, why);
        Command c;
        c.kind = Command::Run;
        c.id = id;
        c.path = std::move(path);
        c.bytes = std::move(bytes);
        c.wav = file;
        c.sound = f;
        c.options = std::move(o);
        backend::send(model, std::move(c));
        return id;
    }

    std::int32_t follow(std::int32_t job, ProgressCallback tell)
    {
        std::vector<Progress> early;
        {
            Guard g(all().lock);
            const auto i = all().jobs.find(job);
            if (i == all().jobs.end()) { all().error = "there is no job " + number(job) + ", or it is done"; return InvalidHandle; }
            i->second.tell = tell;
            early.swap(i->second.early);
        }
        for (const Progress& p : early) tell(p);
        return Ok;
    }

    std::int32_t cancel(std::int32_t job)
    {
        std::int32_t model;
        {
            Guard g(all().lock);
            const auto i = all().jobs.find(job);
            if (i == all().jobs.end()) { all().error = "there is no job " + number(job) + ", or it is done"; return InvalidHandle; }
            model = i->second.model;
        }
        backend::cancel(model, job);
        return Ok;
    }

    bool active_job(std::int32_t job)
    {
        Guard g(all().lock);
        return all().jobs.count(job) != 0;
    }

    std::int32_t live_start(std::int32_t model, LiveOptions o, LiveCallback tell)
    {
        std::int32_t status = check(o.sound);
        if (status == Ok) status = check(o.run);
        if (status != Ok) return status;
        if (o.silence_ms < 100 || o.silence_ms > 10000) return fail(InvalidArgument, "silence_ms must be 100 to 10000");
        if (o.min_speech_ms < 0 || o.min_speech_ms > 2000) return fail(InvalidArgument, "min_speech_ms must be 0 to 2000");
        if (o.partial_ms < 0 || o.partial_ms > 60000) return fail(InvalidArgument, "partial_ms must be 0 to 60000");
        if (!(o.max_speech >= 2 && o.max_speech <= 29)) return fail(InvalidArgument, "max_speech_seconds must be 2 to 29");
        std::string why;
        std::int32_t id = 0;
        {
            Guard g(all().lock);
            if (usable(model, status, why))
            {
                id = all().next++;
                Live& l = all().lives[id];
                l.model = model;
                l.sound = o.sound;
                l.tell = std::move(tell);
            }
        }
        if (status != Ok) return fail(status, why);
        Command c;
        c.kind = Command::LiveStart;
        c.id = id;
        c.live = std::move(o);
        backend::send(model, std::move(c));
        return id;
    }

    std::int32_t live_feed(std::int32_t id, std::string bytes)
    {
        std::int32_t model = 0, status = Ok;
        std::string why;
        {
            Guard g(all().lock);
            const auto i = all().lives.find(id);
            if (i == all().lives.end()) { status = InvalidHandle; why = "there is no listener " + number(id) + ", or it has stopped"; }
            else if (i->second.ending) { status = InvalidHandle; why = "the listener " + number(id) + " is already ending"; }
            else
            {
                Live& l = i->second;
                const double more = static_cast<double>(bytes.size()) / static_cast<double>(sample_bytes(l.sound.format) * static_cast<std::size_t>(l.sound.channels)) / l.sound.rate;
                if (l.fed + more - l.seen > kMostWaiting) { status = OutOfMemory; why = "ten minutes of sound already wait: this device is too slow for the model"; }
                else l.fed += more;
                model = l.model;
            }
        }
        if (status != Ok) return fail(status, why);
        if (bytes.empty()) return Ok;
        Command c;
        c.kind = Command::LiveFeed;
        c.id = id;
        c.bytes = std::move(bytes);
        backend::send(model, std::move(c));
        return Ok;
    }

    std::int32_t live_tell(std::int32_t id, std::int32_t kind)
    {
        std::int32_t model;
        {
            Guard g(all().lock);
            const auto i = all().lives.find(id);
            if (i == all().lives.end() || (i->second.ending && kind != Command::LiveStop)) { all().error = "there is no listener " + number(id) + ", or it has stopped"; return InvalidHandle; }
            model = i->second.model;
            if (kind != Command::LiveFlush) i->second.ending = true;
        }
        if (kind == Command::LiveStop) backend::cancel(model, id); // also what it does right now
        Command c;
        c.kind = kind;
        c.id = id;
        backend::send(model, std::move(c));
        return Ok;
    }

    bool active_live(std::int32_t id)
    {
        Guard g(all().lock);
        return all().lives.count(id) != 0;
    }

    void counts(std::int32_t& models, std::int32_t& jobs, std::int32_t& lives)
    {
        Guard g(all().lock);
        models = static_cast<std::int32_t>(all().models.size());
        jobs = static_cast<std::int32_t>(all().jobs.size());
        lives = static_cast<std::int32_t>(all().lives.size());
    }

    void shutdown()
    {
        for (;;)
        {
            std::int32_t m;
            {
                Guard g(all().lock);
                if (all().models.empty()) break;
                m = all().models.begin()->first;
            }
            (void)release(m);
        }
        backend::wait_closed();
    }

    void on_event(std::int32_t model, Event& e)
    {
        switch (e.kind)
        {
        case Event::Loaded:
        case Event::VadLoaded:
        {
            ModelCallback done;
            ModelState s;
            {
                Guard g(all().lock);
                const auto i = all().models.find(model);
                if (i == all().models.end()) return;
                Model& m = i->second;
                if (e.kind == Event::Loaded)
                {
                    m.state.facts = e.facts;
                    m.state.status = e.status;
                    m.state.error = e.error;
                    m.state.ready = e.status == Ok;
                    done = std::move(m.loaded);
                    m.loaded = nullptr;
                }
                else
                {
                    m.vad_waits = false;
                    if (e.status == Ok) m.state.has_vad = true;
                    done = std::move(m.vad_loaded);
                    m.vad_loaded = nullptr;
                }
                if (e.status != Ok) all().error = e.error;
                s = m.state;
                s.status = e.status;
                s.error = e.error;
            }
            if (done) done(s);
            return;
        }
        case Event::Percent:
        case Event::Piece:
        {
            Progress p{e.id, e.kind == Event::Piece ? 2 : 1, e.progress, std::move(e.segment)};
            ProgressCallback tell;
            {
                Guard g(all().lock);
                const auto i = all().jobs.find(e.id);
                if (i == all().jobs.end()) return;
                tell = i->second.tell;
                if (!tell && p.kind == 2 && i->second.early.size() < 1000) i->second.early.push_back(p);
            }
            if (tell) tell(p);
            return;
        }
        case Event::Finished:
        {
            ResultCallback done;
            {
                Guard g(all().lock);
                const auto i = all().jobs.find(e.id);
                if (i == all().jobs.end()) return;
                done = std::move(i->second.done);
                all().jobs.erase(i);
                if (e.result.status != Ok) all().error = e.result.error;
            }
            if (done) done(e.id, e.result);
            return;
        }
        case Event::Live:
        {
            LiveCallback tell;
            {
                Guard g(all().lock);
                const auto i = all().lives.find(e.id);
                if (i == all().lives.end()) return;
                Live& l = i->second;
                l.seen = std::max(l.seen, e.delay); // the event says how far it has listened
                e.delay = std::max(0.0, l.fed - l.seen);
                tell = l.tell;
                if (e.live_kind == Stopped)
                {
                    all().lives.erase(i);
                    if (e.result.status != Ok && e.result.status != Cancelled) all().error = e.result.error;
                }
            }
            if (tell) tell(e);
            return;
        }
        default: return;
        }
    }
}
