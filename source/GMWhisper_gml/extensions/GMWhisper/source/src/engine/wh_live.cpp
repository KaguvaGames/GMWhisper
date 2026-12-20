// GMWhisper: listening to sound that keeps coming. Finds where the player speaks, tells the text so far now and then, and the
// finished text when the player stops
#include "wh_host.h"
#include "wh_whisper.h"

#include <algorithm>
#include <cmath>

namespace gwh
{
    namespace { constexpr double kRateD = kRate; }

    void Host::execute(Command& c)
    {
        busy_ = c.id;
        if (c.kind == Command::Load) return load(c);
        if (c.kind == Command::LoadVad) return load_vad(c);
        if (c.kind == Command::Run) return run(c);
        if (c.kind == Command::LiveStart) return live_start(c);
        const auto i = live_.find(c.id);
        if (i == live_.end()) return;
        Listener& l = i->second;
        if (c.kind == Command::LiveStop || p_.stop(c.id)) return live_end(c.id, Cancelled, "stopped");
        std::vector<float> sound;
        if (c.kind == Command::LiveFeed) l.reader.push(c.bytes.data(), c.bytes.size(), sound);
        if (c.kind == Command::LiveFinish) l.reader.finish(sound);
        if (!sound.empty()) live_sound(c.id, l, sound);
        if (c.kind == Command::LiveFeed) return;
        if (!l.wait.empty()) // the rest, filled up with silence
        {
            std::vector<float> w = std::move(l.wait);
            l.wait.clear();
            w.resize(kFrame, 0.0f);
            live_frame(c.id, l, w.data());
        }
        if (l.speaking) live_final(c.id, l);
        const bool stopped = p_.stop(c.id);
        if (c.kind == Command::LiveFinish || stopped) live_end(c.id, stopped ? Cancelled : Ok, stopped ? "stopped" : "");
    }

    void Host::live_event(std::int32_t id, const Listener& l, Event& e)
    {
        e.kind = Event::Live;
        e.id = id;
        e.utterance = l.utterance;
        e.start = static_cast<double>(l.begin) / kRateD;
        e.level = l.level;
        e.speech_p = l.speech_p;
        e.delay = static_cast<double>(l.seen) / kRateD; // the game's side turns it into what still waits
        p_.emit(e);
    }

    void Host::live_end(std::int32_t id, std::int32_t status, const std::string& why)
    {
        Event e;
        e.live_kind = Stopped;
        e.result.status = status;
        e.result.error = why;
        const Listener none;
        const auto i = live_.find(id);
        live_event(id, i == live_.end() ? none : i->second, e);
        if (i != live_.end()) live_.erase(i);
    }

    void Host::live_start(Command& c)
    {
        if (p_.stop(c.id)) return live_end(c.id, Cancelled, "stopped");
        if (!model_) return live_end(c.id, LoadFailed, "the model did not load");
        const Options& o = c.live.run;
        if (!facts_.multilingual && (o.translate || (o.language != "auto" && o.language != "en"))) return live_end(c.id, InvalidArgument, "this model only knows English: use a multilingual one (without .en in its name)");
        if (o.vad == VadSilero && !vad_) return live_end(c.id, NoVoiceModel, "WhisperVad.Silero needs whisper_model_load_vad first");
        Listener& l = live_[c.id];
        l.o = c.live;
        l.reader.start(c.live.sound);
    }

    void Host::live_sound(std::int32_t id, Listener& l, const std::vector<float>& sound)
    {
        std::vector<float> w = std::move(l.wait);
        w.insert(w.end(), sound.begin(), sound.end());
        std::size_t i = 0;
        for (; i + kFrame <= w.size() && !p_.stop(id); i += kFrame) live_frame(id, l, w.data() + i);
        l.wait.assign(w.begin() + static_cast<std::ptrdiff_t>(i), w.end());
    }

    void Host::live_frame(std::int32_t id, Listener& l, const float* f)
    {
        const std::int32_t kind = l.o.run.vad;
        const double threshold = l.o.run.vad_threshold;
        double p = 1;
        if (kind == VadEnergy) p = l.energy(f);
        else if (kind == VadSilero)
        {
            if (vad_user_ != id) whisper_vad_reset_state(vad_);
            vad_user_ = id;
            p = whisper_vad_detect_speech_no_reset(vad_, f, static_cast<int>(kFrame)) && whisper_vad_n_probs(vad_) > 0 ? static_cast<double>(whisper_vad_probs(vad_)[0]) : 0;
        }
        l.seen += static_cast<std::int64_t>(kFrame);
        l.sound.insert(l.sound.end(), f, f + kFrame);

        double sum = 0;
        for (std::size_t i = 0; i < kFrame; ++i) sum += static_cast<double>(f[i]) * static_cast<double>(f[i]);
        // -60 dB: 0, -10 dB: 1. Falls slowly, so that a meter looks calm
        const double level = std::clamp((10 * std::log10(sum / static_cast<double>(kFrame) + 1e-10) + 60) / 50, 0.0, 1.0);
        l.level = std::max(level, l.level * 0.8);
        l.speech_p = p;
        if (l.o.level && ++l.frames % 3 == 0)
        {
            Event e;
            e.live_kind = Level;
            live_event(id, l, e);
        }

        if (!l.speaking)
        {
            const std::int32_t least = std::max(1, (l.o.min_speech_ms + 16) / 32);
            l.loud = p >= threshold ? l.loud + 1 : std::max(0, l.loud - 1);
            if (l.loud < least)
            {
                const std::size_t keep = static_cast<std::size_t>(least + 12) * kFrame; // what came just before: words begin quietly
                if (l.sound.size() > keep + 8 * kFrame) l.sound.erase(l.sound.begin(), l.sound.end() - static_cast<std::ptrdiff_t>(keep));
                return;
            }
            l.speaking = true;
            l.quiet = l.told = 0;
            l.loud = 0;
            ++l.utterance;
            l.begin = l.seen - static_cast<std::int64_t>(l.sound.size());
            Event e;
            e.live_kind = SpeechStarted;
            live_event(id, l, e);
            return;
        }
        l.quiet = kind == VadNone || p >= threshold - 0.15 ? 0 : l.quiet + kFrame;
        const bool ended = kind != VadNone && static_cast<double>(l.quiet) >= l.o.silence_ms / 1000.0 * kRateD;
        if (ended || static_cast<double>(l.sound.size()) >= l.o.max_speech * kRateD) live_final(id, l);
    }

    void Host::live_partial(std::int32_t id, Listener& l)
    {
        Options o = l.o.run;
        o.vad = VadNone;
        o.words = o.retry = false;
        o.beam = 1;
        o.phrases.clear();
        l.told = l.sound.size();
        Event e;
        Result r;
        r.seconds = static_cast<double>(l.sound.size()) / kRateD;
        const double start = clock_ms();
        busy_ = id;
        try { transcribe(l.sound, o, r, nullptr, nullptr); } catch (const std::exception&) { return; }
        l.partial_ms = clock_ms() - start;
        if (r.status != Ok || r.text.empty()) return;
        e.live_kind = Partial;
        e.text = r.text;
        live_event(id, l, e);
    }

    void Host::live_final(std::int32_t id, Listener& l)
    {
        Options o = l.o.run;
        o.vad = VadNone;
        std::vector<float> sound = std::move(l.sound);
        l.sound.clear();
        l.speaking = false;
        l.loud = 0;
        // most of the silence at the end says nothing
        const std::size_t keep = static_cast<std::size_t>(kRate) / 4;
        if (l.quiet > keep) sound.resize(sound.size() - (l.quiet - keep));
        Event e;
        e.live_kind = Final;
        Result& r = e.result;
        r.seconds = static_cast<double>(sound.size()) / kRateD;
        const double start = clock_ms();
        busy_ = id;
        try { transcribe(sound, o, r, nullptr, nullptr); }
        catch (const std::exception& x)
        {
            r.status = Failed;
            r.error = x.what();
        }
        r.ms = clock_ms() - start;
        if (r.status == Cancelled) return; // Stopped comes next
        const double begin = static_cast<double>(l.begin) / kRateD;
        for (Segment& s : r.segments)
        {
            s.start += begin;
            s.finish += begin;
            for (Word& w : s.words)
            {
                w.start += begin;
                w.finish += begin;
            }
        }
        e.text = r.text;
        live_event(id, l, e);
    }

    void Host::idle()
    {
        for (auto& i : live_)
        {
            Listener& l = i.second;
            if (!l.speaking || l.o.partial_ms <= 0 || p_.stop(i.first)) continue;
            // a slow device: never more than half of the time for texts that will still change
            const double fresh = static_cast<double>(l.sound.size() - l.told) / kRateD * 1000;
            if (fresh >= std::max(static_cast<double>(l.o.partial_ms), 2 * l.partial_ms)) live_partial(i.first, l);
        }
    }
}
