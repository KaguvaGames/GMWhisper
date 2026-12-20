// GMWhisper: sound into what Whisper listens to (16000 numbers a second, one channel), and telling speech from silence
#pragma once

#include "wh_types.h"

namespace gwh
{
    std::size_t sample_bytes(std::int32_t format);

    // Any sample rate -> 16000, piece by piece. A windowed sinc: what is too high to be kept is taken out, not folded back
    class Resampler
    {
    public:
        void start(std::int32_t rate);
        void push(const float* in, std::size_t n, std::vector<float>& out);
        void finish(std::vector<float>& out); // the last few numbers, which waited for what comes after them

    private:
        std::int32_t rate_ = kRate, up_ = 1, down_ = 1, half_ = 0;
        std::vector<float> kernel_, wait_;
        std::int64_t next_ = 0, base_ = 0; // the next output, and the input number of wait_[0]
        void run(std::vector<float>& out);
    };

    // Raw bytes from a game's buffer -> Resampler. Keeps the bytes of a frame that is not complete yet
    class SoundReader
    {
    public:
        void start(const SoundFormat& f);
        void push(const char* p, std::size_t n, std::vector<float>& out);
        void finish(std::vector<float>& out) { resampler_.finish(out); }

    private:
        SoundFormat f_;
        std::string rest_;
        Resampler resampler_;
    };

    // Finds the sound in a .wav file. Returns Ok, or BadAudio and the reason
    std::int32_t read_wav(const std::string& file, SoundFormat& f, std::size_t& from, std::size_t& size, std::string& why);

    constexpr std::size_t kFrame = 512; // 32 ms: the pieces that both voice detections look at

    // Speech is what is clearly louder than the background, which is followed all the time
    class EnergyVad
    {
    public:
        void reset() { floor_ = -60; seen_ = 0; low_ = 0; }
        double operator()(const float* frame); // 0 - 1
        void set_floor(double db) { floor_ = db; seen_ = 100; }
        static double loudness(const float* frame); // dB, without the rumble below ~100 Hz

    private:
        double floor_ = -60;
        int seen_ = 0;
        double low_ = 0;
    };

    struct Span { std::size_t from, to; }; // sample numbers
    // Probabilities per frame -> where the speech is, with a little before and after it
    std::vector<Span> spans(const std::vector<double>& p, double threshold, std::size_t samples);
}
