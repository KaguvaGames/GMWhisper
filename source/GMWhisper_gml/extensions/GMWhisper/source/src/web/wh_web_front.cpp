// GMWhisper in a browser, the page's side: checks the calls like everywhere else, and sends the work to a Web Worker for each
// model (wh_web_worker.cpp) as bytes. tools/web/bridge.js carries them
#include "core/wh_front.h"

#define IMPORT(name) __attribute__((import_module("env"), import_name(#name)))
#define EXPORT extern "C" __attribute__((used, visibility("default")))

extern "C" IMPORT(gwh_page_open) void gwh_page_open(std::int32_t model);
extern "C" IMPORT(gwh_page_send) void gwh_page_send(std::int32_t model, std::int32_t id, const char* bytes, std::int32_t size, const char* path);
extern "C" IMPORT(gwh_page_cancel) void gwh_page_cancel(std::int32_t model, std::int32_t id);
extern "C" IMPORT(gwh_page_close) void gwh_page_close(std::int32_t model);
extern "C" IMPORT(gwh_page_can) std::int32_t gwh_page_can(); // fast WebAssembly and workers

namespace gwh::backend
{
    void start(std::int32_t model) { gwh_page_open(model); }
    void send(std::int32_t model, Command&& c)
    {
        const std::string b = pack(c);
        // only a job or a listener can be cancelled
        gwh_page_send(model, c.kind == Command::Run || c.kind == Command::LiveStart ? c.id : 0, b.data(), static_cast<std::int32_t>(b.size()), c.path.c_str());
    }
    void cancel(std::int32_t model, std::int32_t id) { gwh_page_cancel(model, id); }
    void close(std::int32_t model) { gwh_page_close(model); }
    void wait_closed() {}
    std::string support_problem() { return gwh_page_can() ? "" : "this browser is too old: GMWhisper needs WebAssembly with SIMD (browsers since 2023)"; }
    std::string library_version() { return WHISPER_VERSION; }
}

EXPORT void gwh_page_event(std::int32_t model, const char* bytes, std::int32_t size)
{
    gwh::Event e;
    if (gwh::unpack(bytes, static_cast<std::size_t>(size), e)) gwh::front::on_event(model, e);
}
EXPORT void gwh_page_broken(std::int32_t model, std::int32_t status, const char* why) { gwh::front::on_broken(model, status, why); }
