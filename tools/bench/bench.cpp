// The engine without GameMaker, for measurements:
//     gmw_bench <model.bin> [options] <sound.wav>...
//     -l <language>   -t <threads>   -g graphics chip   -slow (fast = false)   -w words   -x exact word times   -v <vad.bin>
//     -b <beam>   -p "open the door|stop"   -live (feeds the sound in pieces, as a microphone does)   -q only the summary
// A file sound.txt beside sound.wav has the right text: then the word error rate is printed too.
#include "core/wh_text.h"
#include "engine/wh_host.h"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iterator>
#include <sstream>

using namespace gwh;

namespace
{
    struct File final : ByteSource
    {
        std::FILE* f;
        explicit File(const std::string& p) : f(std::fopen(p.c_str(), "rb")) {}
        ~File() override { if (f) std::fclose(f); }
        std::size_t read(void* to, std::size_t n) override { return std::fread(to, 1, n, f); }
    };
    std::vector<std::string> words(const std::string& s)
    {
        std::istringstream i(plain(s));
        return {std::istream_iterator<std::string>(i), {}};
    }
    std::size_t errors(const std::vector<std::string>& a, const std::vector<std::string>& b)
    {
        std::vector<std::size_t> row(b.size() + 1);
        for (std::size_t k = 0; k <= b.size(); ++k) row[k] = k;
        for (std::size_t i = 1; i <= a.size(); ++i)
        {
            std::size_t corner = row[0];
            row[0] = i;
            for (std::size_t k = 1; k <= b.size(); ++k)
            {
                const std::size_t up = row[k];
                row[k] = std::min({up + 1, row[k - 1] + 1, corner + (a[i - 1] == b[k - 1] ? 0 : 1)});
                corner = up;
            }
        }
        return row.back();
    }
    std::string whole(const std::string& p)
    {
        std::ifstream f(p, std::ios::binary);
        return {std::istreambuf_iterator<char>(f), {}};
    }
}

int main(int argc, char** argv)
{
    if (argc < 3) { std::puts("gmw_bench <model.bin> [options] <sound.wav>..."); return 1; }
    Options o;
    o.language = "en";
    Command load;
    load.kind = Command::Load;
    load.path = argv[1];
    std::string vad;
    bool live = false, quiet = false;
    std::vector<std::string> files;
    for (int i = 2; i < argc; ++i)
    {
        const std::string a = argv[i];
        const auto value = [&] { return i + 1 < argc ? std::string(argv[++i]) : std::string(); };
        if (a == "-l") o.language = value();
        else if (a == "-t") load.model.threads = std::atoi(value().c_str());
        else if (a == "-g") load.model.device = 1;
        else if (a == "-slow") o.fast = false;
        else if (a == "-w") o.words = true;
        else if (a == "-x") o.words = load.model.exact_times = true;
        else if (a == "-v") { vad = value(); o.vad = VadSilero; }
        else if (a == "-e") o.vad = VadEnergy;
        else if (a == "-b") o.beam = std::atoi(value().c_str());
        else if (a == "-p") { std::istringstream s(value()); for (std::string x; std::getline(s, x, '|');) o.phrases.push_back(x); }
        else if (a == "-live") live = true;
        else if (a == "-q") quiet = true;
        else files.push_back(a);
    }
    std::size_t wrong = 0, total = 0;
    double ms = 0, seconds = 0;
    std::string now, text;
    const auto show = [&](const Result& r) {
        ms += r.ms;
        seconds += r.seconds;
        text += " " + r.text;
        if (quiet) return;
        std::printf("  [%s %.2f] %.2f s in %.0f ms: %s\n", r.language.c_str(), r.language_p, r.seconds, r.ms, r.status ? r.error.c_str() : r.text.c_str());
        for (const Segment& s : r.segments)
            for (const Word& w : s.words) std::printf("    %.2f-%.2f %.2f %s\n", w.start, w.finish, w.p, w.text.c_str());
        if (r.phrase >= 0)
        {
            std::printf("    phrase: %s %.2f |", r.phrase_text.c_str(), r.phrase_score);
            for (const double v : r.phrase_scores) std::printf(" %.2f", v);
            std::puts("");
        }
    };
    Host host({[&](Event& e) {
                   if (e.kind == Event::Loaded || e.kind == Event::VadLoaded) std::printf("loaded: %s %s, %s, %d threads, %.0f ms, %.1f MB %s\n", e.facts.type.c_str(), e.facts.precision.c_str(), e.facts.device_name.c_str(), e.facts.threads, e.facts.load_ms, e.facts.bytes / 1048576, e.error.c_str());
                   if (e.kind == Event::Finished) show(e.result);
                   if (e.kind != Event::Live) return;
                   if (e.live_kind == Final) show(e.result);
                   else if (!quiet) std::printf("  live %d, %d at %.2f: %s\n", e.live_kind, e.utterance, e.start, e.live_kind == Stopped ? e.result.error.c_str() : e.text.c_str());
               },
        [](std::int32_t) { return false; },
        [](const std::string& p) -> std::unique_ptr<ByteSource> {
            auto f = std::make_unique<File>(p);
            if (!f->f) return nullptr;
            return f;
        }});
    host.execute(load);
    if (!vad.empty())
    {
        Command c;
        c.kind = Command::LoadVad;
        c.path = vad;
        host.execute(c);
    }
    std::int32_t id = 0;
    for (const std::string& f : files)
    {
        if (!quiet) std::printf("%s\n", f.c_str());
        text.clear();
        Command c;
        c.id = ++id;
        c.options = o;
        if (!live)
        {
            c.kind = Command::Run;
            c.path = f;
            c.wav = true;
            host.execute(c);
        }
        else
        {
            const std::string b = whole(f);
            SoundFormat sf;
            std::size_t from = 0, size = 0;
            std::string why;
            if (read_wav(b, sf, from, size, why) != Ok) { std::puts(why.c_str()); continue; }
            c.kind = Command::LiveStart;
            c.live.sound = sf;
            c.live.run = o;
            if (o.vad == VadNone) c.live.run.vad = VadEnergy;
            host.execute(c);
            for (std::size_t i = 0; i < size; i += 3000)
            {
                Command p;
                p.kind = Command::LiveFeed;
                p.id = id;
                p.bytes = b.substr(from + i, std::min<std::size_t>(3000, size - i));
                host.execute(p);
                host.idle();
            }
            Command e;
            e.kind = Command::LiveFinish;
            e.id = id;
            host.execute(e);
        }
        const std::string right = whole(f.substr(0, f.size() - 4) + ".txt");
        if (right.empty()) continue;
        const auto r = words(right), h = words(text);
        const std::size_t n = errors(r, h);
        wrong += n;
        total += r.size();
        if (!quiet && n) std::printf("  %zu of %zu words wrong. Right: %s\n", n, r.size(), right.c_str());
    }
    std::printf("SUM %.1f s of sound in %.0f ms: %.3f s per second. ", seconds, ms, ms / 1000 / std::max(0.001, seconds));
    if (total) std::printf("Word error rate %.1f %% (%zu of %zu)", 100.0 * static_cast<double>(wrong) / static_cast<double>(total), wrong, total);
    std::puts("");
}
