// whisper.cpp, compiled as a part of this file, with a few doors into it that its own header doesn't have
#if defined(__GNUC__) || defined(__clang__)
#pragma GCC diagnostic ignored "-Wunused-function"
#pragma GCC diagnostic ignored "-Wdeprecated-declarations"
#endif
#ifdef _MSC_VER
#pragma warning(push, 0)
#pragma warning(disable : 4456 4457 4505 4702)
#endif
#include "../../third_party/whisper/src/whisper.cpp"
#ifdef _MSC_VER
#pragma warning(pop)
#endif
#include "wh_whisper.h"

namespace gwh::door
{
    void set_audio_ctx(whisper_context* c, int n) { c->state->exp_n_audio_ctx = n; }
    int detect_language(whisper_context* c, int threads, float* p, ggml_abort_callback stop, void* with) { return whisper_lang_auto_detect_internal(c, c->state, 0, threads, p, stop, with); }
    void stop_with(whisper_context* c, ggml_abort_callback stop, void* with)
    {
        for (ggml_backend_t b : c->state->backends)
            if (ggml_backend_is_cpu(b)) ggml_backend_cpu_set_abort_callback(b, stop, with);
    }
    double weight_bytes(const whisper_context* c)
    {
        double n = 0;
        for (ggml_backend_buffer_t b : c->model.buffers) n += static_cast<double>(ggml_backend_buffer_get_size(b));
        return n;
    }
    const char* device_name(const whisper_context* c)
    {
        for (ggml_backend_t b : c->state->backends)
            if (ggml_backend_dev_t d = ggml_backend_get_device(b))
                if (ggml_backend_dev_type(d) == GGML_BACKEND_DEVICE_TYPE_GPU || ggml_backend_dev_type(d) == GGML_BACKEND_DEVICE_TYPE_IGPU) return ggml_backend_dev_description(d);
        return nullptr;
    }
    const std::string& token_text(whisper_context* c, int id) { return c->vocab.id_to_token.at(id); }
}
