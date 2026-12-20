// GMWhisper: a thread for every model
#include "core/wh_front.h"
#include "engine/wh_host.h"
#include "native/wh_files.h"

#include <atomic>
#include <condition_variable>
#include <deque>
#include <map>
#include <mutex>
#include <set>
#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <thread>
#else
#include <pthread.h>
#ifdef __APPLE__
#include <pthread/qos.h>
#endif
#endif

namespace gwh::backend
{
    namespace
    {
        // std::thread with a larger stack (Apple and Android give a thread 0.5 or 1 MB). At normal priority on purpose: see "Threads" in docs/HANDOFF.md
        class Thread
        {
        public:
            using Body = void (*)(void*);
#ifdef _WIN32
            bool start(Body body, void* with)
            {
                thread_ = std::thread([body, with] {
                    body(with);
                });
                return true;
            }
            void join() { thread_.join(); }

        private:
            std::thread thread_;
#else
            bool start(Body body, void* with)
            {
                body_ = body;
                with_ = with;
                pthread_attr_t a;
                pthread_attr_init(&a);
                pthread_attr_setstacksize(&a, 8 * 1024 * 1024);
                started_ = pthread_create(&thread_, &a, &Thread::run, this) == 0;
                pthread_attr_destroy(&a);
                return started_;
            }
            void join()
            {
                if (started_) pthread_join(thread_, nullptr);
                started_ = false;
            }

        private:
            static void* run(void* self)
            {
                Thread& t = *static_cast<Thread*>(self);
#ifdef __APPLE__
                // on the fast cores: the slow ones would take several times longer
                pthread_set_qos_class_self_np(QOS_CLASS_USER_INITIATED, 0);
#endif
                t.body_(t.with_);
                return nullptr;
            }
            pthread_t thread_{};
            Body body_ = nullptr;
            void* with_ = nullptr;
            bool started_ = false;
#endif
        };

        struct Worker
        {
            std::int32_t model = 0;
            std::mutex lock;
            std::condition_variable news;
            std::deque<Command> work;
            std::set<std::int32_t> cancelled;
            std::atomic<std::int32_t> cancels{0};
            std::atomic<bool> closing{false}, done{false};
            Thread thread;

            bool stop(std::int32_t id)
            {
                if (closing) return true;
                if (cancels == 0) return false; // the usual case, asked thousands of times
                std::lock_guard<std::mutex> g(lock);
                return cancelled.count(id) != 0;
            }
            static void run(void* self)
            {
                Worker& w = *static_cast<Worker*>(self);
                {
                    Host host({[&w](Event& e) { if (!w.closing) front::on_event(w.model, e); }, [&w](std::int32_t id) { return w.stop(id); }, files::open});
                    for (;;)
                    {
                        Command c;
                        bool last;
                        {
                            std::unique_lock<std::mutex> g(w.lock);
                            w.news.wait(g, [&w] { return w.closing || !w.work.empty(); });
                            if (w.closing) break;
                            c = std::move(w.work.front());
                            w.work.pop_front();
                        }
                        host.execute(c);
                        {
                            std::lock_guard<std::mutex> g(w.lock);
                            last = w.work.empty();
                            if ((c.kind == Command::Run || c.kind == Command::LiveStop) && w.cancelled.erase(c.id)) w.cancels = static_cast<std::int32_t>(w.cancelled.size());
                        }
                        if (last && !w.closing) host.idle();
                    }
                }
                w.done = true;
            }
        };

        struct Workers
        {
            std::mutex lock;
            std::map<std::int32_t, Worker*> open;
            std::vector<Worker*> closed;
        };
        Workers& workers() // never destroyed, see wh_front.cpp
        {
            static Workers* w = new Workers;
            return *w;
        }
        Worker* find(std::int32_t model)
        {
            const auto i = workers().open.find(model);
            return i == workers().open.end() ? nullptr : i->second;
        }
        // Under the lock: those that have ended, or all
        void clean(bool all)
        {
            std::vector<Worker*>& c = workers().closed;
            for (std::size_t i = 0; i < c.size();)
            {
                if (!all && !c[i]->done) { ++i; continue; }
                c[i]->thread.join();
                delete c[i];
                c.erase(c.begin() + static_cast<std::ptrdiff_t>(i));
            }
        }
    }

    void start(std::int32_t model)
    {
        std::lock_guard<std::mutex> g(workers().lock);
        clean(false);
        Worker* w = new Worker;
        w->model = model;
        workers().open[model] = w;
        w->thread.start(&Worker::run, w);
    }

    void send(std::int32_t model, Command&& c)
    {
        std::lock_guard<std::mutex> g(workers().lock);
        Worker* w = find(model);
        if (!w) return;
        {
            std::lock_guard<std::mutex> h(w->lock);
            w->work.push_back(std::move(c));
        }
        w->news.notify_one();
    }

    void cancel(std::int32_t model, std::int32_t id)
    {
        std::lock_guard<std::mutex> g(workers().lock);
        Worker* w = find(model);
        if (!w) return;
        std::lock_guard<std::mutex> h(w->lock);
        w->cancelled.insert(id);
        w->cancels = static_cast<std::int32_t>(w->cancelled.size());
    }

    void close(std::int32_t model)
    {
        std::lock_guard<std::mutex> g(workers().lock);
        Worker* w = find(model);
        if (!w) return;
        workers().open.erase(model);
        {
            std::lock_guard<std::mutex> h(w->lock);
            w->closing = true;
        }
        w->news.notify_one();
        workers().closed.push_back(w);
        clean(false);
    }

    void wait_closed()
    {
        std::lock_guard<std::mutex> g(workers().lock);
        clean(true);
    }

    std::string support_problem() { return gwh::support_problem(); }
    std::string library_version() { return gwh::library_version(); }
}
