// What src/web/wh_web_worker.cpp calls (em++ --js-library)
mergeInto(LibraryManager.library, {
    gwh_worker_emit: function (p, n) { Module.emit(p, n); },
    gwh_worker_stop: function (id) { return Module.stopped ? Module.stopped(id) : 0; }
});
