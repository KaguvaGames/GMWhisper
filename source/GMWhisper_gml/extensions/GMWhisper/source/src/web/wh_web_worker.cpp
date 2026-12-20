// GMWhisper in a browser, the Web Worker's side: one model with whisper.cpp. tools/web/worker.js carries the bytes.
// Built twice: with one thread, for every page, and with threads, for pages that send the COOP and COEP headers
#include "engine/wh_host.h"

#include <emscripten.h>
#include <cstdlib>
#ifdef __EMSCRIPTEN_PTHREADS__
#include <emscripten/eventloop.h>
#include <condition_variable>
#include <deque>
#include <mutex>
#include <set>
#include <thread>
#endif

using namespace gwh;

extern "C" void gwh_worker_emit(char* bytes, std::int32_t size); // worker.js; frees them
extern "C" std::int32_t gwh_worker_stop(std::int32_t id);

namespace
{
    struct Bytes final : ByteSource // the file that worker.js fetched
    {
        const char* p;
        std::size_t n, at = 0;
        Bytes(const char* b, std::size_t size) : p(b), n(size) {}
        std::size_t read(void* to, std::size_t k) override
        {
            k = std::min(k, n - at);
            std::memcpy(to, p + at, k);
            at += k;
            return k;
        }
    };
    struct Work
    {
        char *command = nullptr, *file = nullptr;
        std::size_t size = 0, file_size = 0;
    };
    Work* g_now = nullptr;

    void emit(Event& e)
    {
        const std::string b = pack(e);
        char* p = static_cast<char*>(std::malloc(b.size()));
        std::memcpy(p, b.data(), b.size());
#ifdef __EMSCRIPTEN_PTHREADS__
        MAIN_THREAD_ASYNC_EM_ASM({ Module.emit($0, $1); }, p, static_cast<int>(b.size()));
#else
        gwh_worker_emit(p, static_cast<std::int32_t>(b.size()));
#endif
    }
    std::unique_ptr<ByteSource> open(const std::string&)
    {
        if (!g_now || !g_now->file) return nullptr;
        return std::make_unique<Bytes>(g_now->file, g_now->file_size);
    }
    void work(Host& h, Work& w)
    {
        Command c;
        const bool good = unpack(w.command, w.size, c);
        std::free(w.command);
        w.command = nullptr;
        g_now = &w;
        if (good) h.execute(c);
        g_now = nullptr;
        std::free(w.file);
    }

#ifdef __EMSCRIPTEN_PTHREADS__
    // The worker itself stays free: it starts and cleans up the threads, and takes cancels
    std::mutex g_lock;
    std::condition_variable g_news;
    std::deque<Work> g_work;
    std::set<std::int32_t> g_cancelled;

    void loop()
    {
        Host host({emit, [](std::int32_t id) { std::lock_guard<std::mutex> g(g_lock); return g_cancelled.count(id) != 0; }, open});
        for (;;)
        {
            Work w;
            {
                std::unique_lock<std::mutex> g(g_lock);
                g_news.wait(g, [] { return !g_work.empty(); });
                w = g_work.front();
                g_work.pop_front();
            }
            work(host, w);
            bool last;
            {
                std::lock_guard<std::mutex> g(g_lock);
                last = g_work.empty();
            }
            if (last) host.idle();
        }
    }
#else
    Host& host()
    {
        static Host* h = new Host({emit, [](std::int32_t id) { return gwh_worker_stop(id) != 0; }, open});
        return *h;
    }
#endif
}

// Both are from malloc and freed here. No file: `file` is 0
extern "C" EMSCRIPTEN_KEEPALIVE void gwh_worker_do(char* command, std::int32_t size, char* file, std::int32_t file_size)
{
    Work w{command, file, static_cast<std::size_t>(size), static_cast<std::size_t>(file_size)};
#ifdef __EMSCRIPTEN_PTHREADS__
    static bool started = false;
    if (!started)
    {
        // Without this the runtime ends, and all its threads with it, after the first event that a thread sends through it
        emscripten_runtime_keepalive_push();
        std::thread(loop).detach();
    }
    started = true;
    {
        std::lock_guard<std::mutex> g(g_lock);
        g_work.push_back(w);
    }
    g_news.notify_one();
#else
    work(host(), w);
#endif
}
extern "C" EMSCRIPTEN_KEEPALIVE void gwh_worker_idle()
{
#ifndef __EMSCRIPTEN_PTHREADS__
    host().idle();
#endif
}
extern "C" EMSCRIPTEN_KEEPALIVE void gwh_worker_cancel(std::int32_t id)
{
#ifdef __EMSCRIPTEN_PTHREADS__
    std::lock_guard<std::mutex> g(g_lock);
    g_cancelled.insert(id);
#else
    (void)id;
#endif
}
