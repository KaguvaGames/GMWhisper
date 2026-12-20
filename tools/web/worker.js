/* GMWhisper's Web Worker: one for each model. Made by tools/web/build_wasm.sh from tools/web/worker.js and emscripten's glue.
 * GMWhisper.js starts it and sends { folder, script } first, then { id, command, path, flag } and { cancel: id }. */
(function () {
    'use strict';
    if (self.name && self.name.indexOf('em-pthread') === 0) return; // one of emscripten's threads, which load this file too
    var early = [], mod = null, folder = '', chain = [], busy = false, dead = false, flags = {}, checked = 0;

    function broken(e) {
        if (dead) return;
        dead = true;
        var s = String(e && e.message || e), memory = /memory|allocat|OOM/i.test(s);
        postMessage({ broken: memory ? 'not enough memory in this browser: use a smaller model' : 'the worker stopped (' + s.slice(0, 200) + ')', memory: memory });
    }
    // With one thread nothing can reach the worker while it listens, so it asks: every job has a small blob: address, and the
    // page takes that away to cancel it
    function stopped(id) {
        var now = Date.now(), f = flags[id];
        if (!f) return 0;
        if (f.gone) return 1;
        if (now < checked) return 0;
        try {
            var x = new XMLHttpRequest();
            x.open('GET', f.url, false);
            x.send();
            if (x.status !== 200 && x.status !== 0) f.gone = true;
        } catch (e) { f.gone = true; }
        // asking takes time, a lot on a busy computer: never more than a twenty-fifth of the work
        var done = Date.now();
        checked = done + Math.max(150, (done - now) * 25);
        return f.gone ? 1 : 0;
    }
    function bytes(u) { var p = mod._malloc(Math.max(1, u.length)); if (!p) throw new Error('out of memory'); mod.HEAPU8.set(u, p); return p; }

    async function pump() {
        if (busy || dead) return;
        busy = true;
        try {
            while (chain.length) {
                var m = chain.shift(), file = null;
                if (m.flag) flags[m.id] = { url: m.flag, gone: false };
                if (m.path) {
                    var url = /^(https?:|blob:|data:)/.test(m.path) ? m.path : folder + m.path.replace(/^\/+/, '');
                    // the runner gives an included file its name in lower case
                    var r = await fetch(url).catch(function () { return null; });
                    if ((!r || !r.ok) && url !== folder + m.path.toLowerCase()) r = await fetch(folder + m.path.toLowerCase()).catch(function () { return null; });
                    if (r && r.ok) file = new Uint8Array(await r.arrayBuffer());
                }
                var p = bytes(m.command), q = file ? bytes(file) : 0, n = file ? file.length : 0;
                file = null;
                mod._gwh_worker_do(p, m.command.length, q, n);
                await new Promise(function (done) { setTimeout(done, 0); }); // messages that wait come in now
                if (!chain.length) mod._gwh_worker_idle();
            }
        } catch (e) { broken(e); }
        busy = false;
    }
    onmessage = function (e) {
        var m = e.data;
        if (m.folder !== undefined) {
            folder = m.folder;
            GMWhisperModule({
                locateFile: function (f) { return folder + 'whisper/web/' + f; },
                mainScriptUrlOrBlob: m.script,
                print: function () { }, printErr: function (s) { if (/abort|error|fail/i.test(s)) console.warn('GMWhisper: ' + s); },
                onAbort: broken,
                emit: function (p, n) { var b = mod.HEAPU8.slice(p, p + n); mod._free(p); postMessage({ event: b }, [b.buffer]); },
                stopped: stopped
            }).then(function (x) { mod = x; early.forEach(function (id) { mod._gwh_worker_cancel(id); }); pump(); }, broken);
            return;
        }
        if (m.cancel !== undefined) { if (mod) mod._gwh_worker_cancel(m.cancel); else early.push(m.cancel); if (flags[m.cancel]) flags[m.cancel].gone = true; chain.forEach(function (c) { if (c.id === m.cancel) c.flag = 'blob:gone'; }); return; }
        chain.push(m);
        if (mod) pump();
    };
})();
