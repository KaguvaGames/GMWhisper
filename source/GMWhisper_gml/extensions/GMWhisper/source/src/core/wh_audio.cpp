#include "wh_audio.h"

#include <algorithm>
#include <cmath>
#include <numeric>

namespace gwh
{
    namespace
    {
        constexpr double kPi = 3.14159265358979323846;

        double bessel(double x) // I0, for the Kaiser window
        {
            double sum = 1, term = 1;
            for (int k = 1; k < 40 && term > sum * 1e-12; ++k) { term *= (x / (2 * k)) * (x / (2 * k)); sum += term; }
            return sum;
        }
        float number(const unsigned char* p, std::int32_t format)
        {
            switch (format)
            {
            case S16: return static_cast<float>(static_cast<std::int16_t>(p[0] | p[1] << 8)) / 32768.0f;
            case U8: return (static_cast<float>(p[0]) - 128.0f) / 128.0f;
            case S24: return static_cast<float>(static_cast<std::int32_t>(static_cast<std::uint32_t>(p[0]) << 8 | static_cast<std::uint32_t>(p[1]) << 16 | static_cast<std::uint32_t>(p[2]) << 24)) / 2147483648.0f;
            case S32: { std::int32_t v; std::memcpy(&v, p, 4); return static_cast<float>(v) / 2147483648.0f; }
            default: { float v; std::memcpy(&v, p, 4); return std::isfinite(v) ? std::clamp(v, -8.0f, 8.0f) : 0.0f; }
            }
        }
    }

    std::size_t sample_bytes(std::int32_t format) { return format == U8 ? 1 : format == S16 ? 2 : format == S24 ? 3 : 4; }

    void Resampler::start(std::int32_t rate)
    {
        rate_ = rate;
        wait_.clear();
        next_ = base_ = 0;
        const std::int32_t g = std::gcd(rate, kRate);
        up_ = kRate / g;
        down_ = rate / g;
        if (up_ == down_) return;
        // up_ rows of the same low-pass filter, each shifted by 1 / up_ of an input sample
        const double cut = std::min(1.0, static_cast<double>(kRate) / rate) * 0.94;
        half_ = static_cast<std::int32_t>(std::ceil(16 / cut));
        kernel_.resize(static_cast<std::size_t>(up_) * (2 * half_));
        for (std::int32_t row = 0; row < up_; ++row)
        {
            double sum = 0;
            float* k = &kernel_[static_cast<std::size_t>(row) * (2 * half_)];
            for (std::int32_t i = 0; i < 2 * half_; ++i)
            {
                const double t = i - half_ + 1 - static_cast<double>(row) / up_, w = t / half_;
                const double s = std::fabs(t) < 1e-9 ? cut : std::sin(kPi * cut * t) / (kPi * t);
                const double v = std::fabs(w) >= 1 ? 0 : s * bessel(8 * std::sqrt(1 - w * w)) / bessel(8);
                k[i] = static_cast<float>(v);
                sum += v;
            }
            for (std::int32_t i = 0; i < 2 * half_; ++i) k[i] = static_cast<float>(k[i] / sum);
        }
        wait_.assign(static_cast<std::size_t>(half_ - 1), 0.0f); // silence before the beginning
        base_ = -(half_ - 1);
    }

    void Resampler::run(std::vector<float>& out)
    {
        for (;;)
        {
            const std::int64_t at = next_ * down_ / up_, first = at - half_ + 1 - base_;
            if (first + 2 * half_ > static_cast<std::int64_t>(wait_.size())) break;
            const float *k = &kernel_[static_cast<std::size_t>(next_ * down_ % up_) * (2 * half_)], *x = &wait_[static_cast<std::size_t>(first)];
            float v = 0;
            for (std::int32_t i = 0; i < 2 * half_; ++i) v += k[i] * x[i];
            out.push_back(v);
            ++next_;
        }
        const std::int64_t done = next_ * down_ / up_ - half_ + 1 - base_;
        if (done > 4096)
        {
            const std::int64_t n = std::min<std::int64_t>(done, static_cast<std::int64_t>(wait_.size()));
            wait_.erase(wait_.begin(), wait_.begin() + n);
            base_ += n;
        }
    }

    void Resampler::push(const float* in, std::size_t n, std::vector<float>& out)
    {
        if (up_ == down_) { out.insert(out.end(), in, in + n); return; }
        // in parts: the numbers that were used are thrown away in between
        for (std::size_t i = 0; i < n; i += 16384)
        {
            wait_.insert(wait_.end(), in + i, in + std::min(n, i + 16384));
            run(out);
        }
    }

    void Resampler::finish(std::vector<float>& out)
    {
        if (up_ == down_) return;
        const std::int64_t total = (base_ + static_cast<std::int64_t>(wait_.size())) * up_ / down_; // as long as the input was
        wait_.insert(wait_.end(), static_cast<std::size_t>(half_ + 1), 0.0f);
        std::vector<float> last;
        const std::int64_t before = next_;
        run(last);
        const std::int64_t keep = std::clamp<std::int64_t>(total - before, 0, static_cast<std::int64_t>(last.size()));
        out.insert(out.end(), last.begin(), last.begin() + keep);
    }

    void SoundReader::start(const SoundFormat& f)
    {
        f_ = f;
        rest_.clear();
        resampler_.start(f.rate);
    }

    void SoundReader::push(const char* p, std::size_t n, std::vector<float>& out)
    {
        const std::size_t one = sample_bytes(f_.format), frame = one * static_cast<std::size_t>(f_.channels);
        std::vector<float> mono;
        mono.reserve(n / frame + 1);
        const auto mix = [&](const char* q) {
            float v = 0;
            for (std::int32_t c = 0; c < f_.channels; ++c) v += number(reinterpret_cast<const unsigned char*>(q) + one * static_cast<std::size_t>(c), f_.format);
            mono.push_back(v / static_cast<float>(f_.channels));
        };
        if (!rest_.empty())
        {
            const std::size_t need = std::min(n, frame - rest_.size());
            rest_.append(p, need);
            p += need;
            n -= need;
            if (rest_.size() < frame) return;
            mix(rest_.data());
            rest_.clear();
        }
        for (; n >= frame; p += frame, n -= frame) mix(p);
        rest_.assign(p, n);
        resampler_.push(mono.data(), mono.size(), out);
    }

    std::int32_t read_wav(const std::string& s, SoundFormat& f, std::size_t& from, std::size_t& size, std::string& why)
    {
        const auto u16 = [&](std::size_t i) { return static_cast<std::uint32_t>(static_cast<unsigned char>(s[i]) | static_cast<unsigned char>(s[i + 1]) << 8); };
        const auto u32 = [&](std::size_t i) { return u16(i) | u16(i + 2) << 16; };
        const auto bad = [&](const std::string& w) { why = w; return static_cast<std::int32_t>(BadAudio); };
        if (s.size() < 12 || s.compare(0, 4, "RIFF") != 0 || s.compare(8, 4, "WAVE") != 0) return bad("this is not a .wav file");
        bool known = false;
        for (std::size_t i = 12; i + 8 <= s.size();)
        {
            const std::size_t n = u32(i + 4), body = i + 8, there = std::min(n, s.size() - body);
            if (s.compare(i, 4, "fmt ") == 0)
            {
                if (there < 16) return bad("the .wav file is damaged: its format is cut short");
                std::uint32_t tag = u16(body);
                const std::uint32_t bits = u16(body + 14);
                if (tag == 0xFFFE && there >= 26) tag = u16(body + 24);
                f.channels = static_cast<std::int32_t>(u16(body + 2));
                f.rate = static_cast<std::int32_t>(std::min<std::uint32_t>(u32(body + 4), 0x7FFFFFFF));
                if (tag == 1 && bits == 8) f.format = U8;
                else if (tag == 1 && bits == 16) f.format = S16;
                else if (tag == 1 && bits == 24) f.format = S24;
                else if (tag == 1 && bits == 32) f.format = S32;
                else if (tag == 3 && bits == 32) f.format = F32;
                else return bad("a .wav file of kind " + std::to_string(tag) + " with " + std::to_string(bits) + " bits is not supported: use 16 bit PCM");
                if (f.channels < 1 || f.channels > 8) return bad("the .wav file has " + std::to_string(f.channels) + " channels, 1 to 8 work");
                if (f.rate < 4000 || f.rate > 384000) return bad("the .wav file has a sample rate of " + std::to_string(f.rate));
                known = true;
            }
            else if (s.compare(i, 4, "data") == 0)
            {
                if (!known) return bad("the .wav file is damaged: no format before the sound");
                from = body;
                size = there; // a recorder that was stopped hard leaves a wrong length: what is there counts
                return Ok;
            }
            if (n > s.size() - body) break;
            i = body + n + (n & 1);
        }
        return bad("there is no sound in the .wav file");
    }

    double EnergyVad::loudness(const float* x)
    {
        // minus a slow average: no direct current and little rumble
        double sum = 0, slow = x[0];
        for (std::size_t i = 0; i < kFrame; ++i)
        {
            slow += 0.04 * (x[i] - slow);
            const double v = x[i] - slow;
            sum += v * v;
        }
        return 10 * std::log10(sum / kFrame + 1e-10);
    }

    double EnergyVad::operator()(const float* frame)
    {
        const double db = loudness(frame);
        // the background: goes down quickly, up slowly (about 3 dB a second), faster in the first moments
        if (seen_ < 8) floor_ = seen_ == 0 ? std::min(db, -35.0) : std::min(floor_ + 1, std::max(db, -75.0));
        else floor_ = db < floor_ ? std::max(-75.0, floor_ + 0.3 * (db - floor_)) : std::min(floor_ + 0.1, db);
        ++seen_;
        const double over = db - std::max(floor_, -62.0); // 6 dB over it: 0, 18 dB: 1
        return std::clamp((over - 6) / 12, 0.0, 1.0);
    }

    std::vector<Span> spans(const std::vector<double>& p, double threshold, std::size_t samples)
    {
        std::vector<Span> out;
        const std::size_t frames = p.size(), before = 8, after = 10, least = 3, join = 16; // frames of 32 ms
        std::size_t i = 0;
        while (i < frames)
        {
            if (p[i] < threshold) { ++i; continue; }
            std::size_t end = i + 1, loud = 1;
            for (std::size_t k = i + 1; k < frames && k - end < join; ++k)
                if (p[k] >= threshold - 0.15) { end = k + 1; ++loud; }
            if (loud >= least)
            {
                const std::size_t a = (i > before ? i - before : 0) * kFrame, b = std::min(samples, (end + after) * kFrame);
                if (!out.empty() && a <= out.back().to) out.back().to = std::max(out.back().to, b);
                else out.push_back({a, b});
            }
            i = end + 1;
        }
        return out;
    }
}
