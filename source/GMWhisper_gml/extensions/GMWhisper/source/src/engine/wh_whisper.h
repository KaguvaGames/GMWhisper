#pragma once
#include "whisper.h"
#include "ggml-cpu.h"
#include <string>
namespace gwh::door
{
    void set_audio_ctx(whisper_context* c, int n); // 1500: 30 seconds
    int detect_language(whisper_context* c, int threads, float* p, ggml_abort_callback stop, void* with);
    // Asked between two steps of a calculation. whisper.cpp itself only asks before and after one, which takes seconds on a slow device
    void stop_with(whisper_context* c, ggml_abort_callback stop, void* with);
    double weight_bytes(const whisper_context* c);
    const char* device_name(const whisper_context* c); // the graphics chip, or null
    const std::string& token_text(whisper_context* c, int id);
}
