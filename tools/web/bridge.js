/* GMWhisper for HTML5: the C++ of the native platforms compiled to WebAssembly, plus this glue.
 * Made by tools/web/make_web.py: edit tools/web/bridge.js or the C++ sources, not GMWhisper.js.
 *
 * - GameMaker's functions pass numbers, strings and ArrayBuffers (buffer_get_address). Numbers go straight in, strings and
 *   buffers are copied into WebAssembly's memory and results out of it.
 * - This module only checks the calls and keeps the callbacks. whisper.cpp runs in a Web Worker for each model
 *   (whisper/web/, fetched with the first model): the game goes on.
 */
var GMWhisper_wasm = (function () {
    'use strict';
    var RET = 65536; // bytes copied back for a returned struct
    var E = null, u8 = null, dv = null, error = '';
    var args = 0, argsSize = 0, ret = 0, text = 0, textSize = 0;
    var queued = []; // [ArrayBuffer, size] for each buffer of the coming call
    var enc = new TextEncoder(), dec = new TextDecoder('utf-8');

    function mem() {
        if (u8 === null || u8.buffer !== E.memory.buffer) { u8 = new Uint8Array(E.memory.buffer); dv = new DataView(E.memory.buffer); }
        return u8;
    }
    function string(p) {
        var m = mem(), e = p;
        while (m[e] !== 0) e++;
        return e === p ? '' : dec.decode(m.subarray(p, e));
    }
    function put(b) { var p = E.malloc(Math.max(1, b.length)); mem().set(b, p); return p; }
    function putText(s) { var b = enc.encode(s), p = E.malloc(b.length + 1); mem().set(b, p); u8[p + b.length] = 0; return p; }
    function i32(p) { mem(); return dv.getInt32(p, true); }
    function set32(p, v) { mem(); dv.setInt32(p, v, true); }
    function clock() { return typeof performance !== 'undefined' ? performance.now() : Date.now(); }

    // The folder this file is in (GameMaker's html5game folder): the included files are beside it
    var folder = (function () {
        var d = document, src = d.currentScript && d.currentScript.src;
        if (!src) { var all = d.getElementsByTagName('script'); for (var i = 0; i < all.length; i++) if (/GMWhisper\.js/.test(all[i].src)) src = all[i].src; }
        return src ? src.replace(/[?#].*$/, '').replace(/[^\/]*$/, '') : new URL('html5game/', d.baseURI).href;
    })();

    // ---- the workers ----------------------------------------------------------------------------------------------
    // whisper/web/gmwhisper.js + .wasm are fetched with the first model, so they cost nothing at the start of the game.
    // Threads need a page with the COOP and COEP headers, which game portals don't send: then another build is used
    var workers = {}; // model -> { worker, waiting, flags, closed }
    var scripts = {}; // name -> promise of a blob: address
    function fetchScript(name) {
        if (!scripts[name]) scripts[name] = fetch(folder + 'whisper/web/' + name + '.js').then(function (r) {
            if (!r.ok) throw new Error(r.status);
            return r.blob();
        }).then(function (b) { return URL.createObjectURL(new Blob([b], { type: 'text/javascript' })); }).catch(function (e) { delete scripts[name]; throw e; });
        return scripts[name];
    }
    function open(model) {
        var w = workers[model] = { worker: null, waiting: [], flags: {}, closed: false };
        var single = function () { return fetchScript('gmwhisper'); };
        var url = self.crossOriginIsolated && !threadsOff() ? fetchScript('gmwhisper_threads').catch(single) : single();
        url.then(function (u) {
            if (w.closed) return;
            var k = new Worker(u);
            k.onmessage = function (e) {
                if (w.closed) return;
                if (e.data.event) return event(model, w, e.data.event);
                broken(model, e.data.memory ? -5 : -8, e.data.broken);
            };
            k.onerror = function (e) { if (!w.closed) broken(model, -8, 'the worker stopped (' + (e.message || 'it could not start') + ')'); };
            w.worker = k;
            k.postMessage({ folder: folder, script: u });
            w.waiting.forEach(function (m) { k.postMessage(m); });
            w.waiting = [];
        }).catch(function () { if (!w.closed) broken(model, -4, 'whisper/web/gmwhisper.js could not be loaded: add the folder whisper/web to the included files'); });
    }
    function threadsOff() { return typeof window !== 'undefined' && window.GMWHISPER_ONE_THREAD; } // for tests
    function event(model, w, b) {
        var p = put(b);
        E.gwh_page_event(model, p, b.length);
        E.free(p);
        // a job that is done needs no flag any more. The first three numbers of an event: kind, id, status; then the live kind
        var v = new DataView(b.buffer, b.byteOffset), kind = v.getInt32(0, true), id = v.getInt32(4, true);
        if (kind === 5 || (kind === 6 && v.getInt32(12, true) === 5)) drop(w, id);
    }
    function drop(w, id) { if (w.flags[id]) { URL.revokeObjectURL(w.flags[id]); delete w.flags[id]; } }
    function broken(model, status, why) { var p = putText(why); E.gwh_page_broken(model, status, p); E.free(p); }
    // SIMD: a module with one such instruction
    var can = null;
    function able() {
        if (can === null) try {
            can = typeof Worker !== 'undefined' && typeof Blob !== 'undefined' && WebAssembly.validate(new Uint8Array([0, 97, 115, 109, 1, 0, 0, 0, 1, 5, 1, 96, 0, 1, 123, 3, 2, 1, 0, 10, 10, 1, 8, 0, 65, 0, 253, 15, 253, 98, 11]));
        } catch (e) { can = false; }
        return can ? 1 : 0;
    }

    var known = {
        gwh_page_open: open,
        gwh_page_send: function (model, id, p, n, path) {
            var w = workers[model];
            if (!w) return;
            var m = { id: id, command: mem().slice(p, p + n), path: string(path), flag: '' };
            if (id) m.flag = w.flags[id] = URL.createObjectURL(new Blob(['1']));
            if (w.worker) w.worker.postMessage(m, [m.command.buffer]); else w.waiting.push(m);
        },
        gwh_page_cancel: function (model, id) {
            var w = workers[model];
            if (!w) return;
            drop(w, id);
            if (w.worker) w.worker.postMessage({ cancel: id }); else w.waiting.push({ cancel: id });
        },
        gwh_page_close: function (model) {
            var w = workers[model];
            if (!w) return;
            delete workers[model];
            w.closed = true;
            for (var id in w.flags) drop(w, id);
            if (w.worker) w.worker.terminate();
        },
        gwh_page_can: able,
        emscripten_notify_memory_growth: function () { u8 = null; },
        emscripten_get_now: clock,
        clock_time_get: function (id, precision, out) { mem(); dv.setBigUint64(out, BigInt(Math.round(clock() * 1e6)), true); return 0; },
        proc_exit: function (c) { throw new Error('GMWhisper: the WebAssembly module stopped with code ' + c); }
    };
    // Everything else the C library names (files, environment...) is never used: 52 is "not supported"
    function imports(module) {
        var o = {};
        WebAssembly.Module.imports(module).forEach(function (i) {
            if (!o[i.module]) o[i.module] = {};
            if (i.kind === 'function') o[i.module][i.name] = known[i.name] || function () { return 52; };
        });
        return o;
    }
    function start(instance) {
        E = instance.exports;
        if (E._initialize) E._initialize();
        ret = E.malloc(RET + 64);
    }
    function bytes(b64) {
        var s = atob(b64), b = new Uint8Array(s.length);
        for (var i = 0; i < s.length; i++) b[i] = s.charCodeAt(i);
        return b;
    }
    // Raw deflate (RFC 1951). The browser's own DecompressionStream can't be waited for, and the game starts right away
    function inflate(src, size) {
        var out = new Uint8Array(size), o = 0, i = 0, hold = 0, have = 0;
        function bits(n) {
            while (have < n) { hold |= src[i++] << have; have += 8; }
            var v = hold & ((1 << n) - 1);
            hold >>>= n; have -= n;
            return v;
        }
        function tree(lengths) {
            var count = new Uint16Array(16), next = new Uint16Array(16), symbols = new Uint16Array(lengths.length), k;
            for (k = 0; k < lengths.length; k++) count[lengths[k]]++;
            count[0] = 0;
            for (k = 1; k < 16; k++) next[k] = next[k - 1] + count[k - 1];
            for (k = 0; k < lengths.length; k++) if (lengths[k]) symbols[next[lengths[k]]++] = k;
            return { count: count, symbols: symbols };
        }
        function symbol(t) {
            var code = 0, first = 0, index = 0;
            for (var n = 1; n < 16; n++) {
                if (have === 0) { hold = src[i++]; have = 8; }
                code |= hold & 1; hold >>>= 1; have--;
                var c = t.count[n];
                if (code - c < first) return t.symbols[index + code - first];
                index += c; first = (first + c) << 1; code <<= 1;
            }
            throw new Error('damaged data');
        }
        var lenBase = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258];
        var lenBits = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0];
        var order = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15];
        var last, type, lit, dist, k;
        do {
            last = bits(1); type = bits(2);
            if (type === 0) {
                hold = have = 0;
                var n = src[i] | src[i + 1] << 8; i += 4;
                out.set(src.subarray(i, i + n), o); o += n; i += n;
                continue;
            }
            if (type === 1) {
                var f = new Uint8Array(288);
                f.fill(8, 0, 144); f.fill(9, 144, 256); f.fill(7, 256, 280); f.fill(8, 280, 288);
                lit = tree(f); dist = tree(new Uint8Array(30).fill(5));
            } else {
                var nl = bits(5) + 257, nd = bits(5) + 1, nc = bits(4) + 4, cl = new Uint8Array(19), all = new Uint8Array(nl + nd);
                for (k = 0; k < nc; k++) cl[order[k]] = bits(3);
                var ct = tree(cl);
                for (k = 0; k < nl + nd;) {
                    var s = symbol(ct);
                    if (s < 16) all[k++] = s;
                    else { var v = s === 16 ? all[k - 1] : 0, r = s === 16 ? 3 + bits(2) : s === 17 ? 3 + bits(3) : 11 + bits(7); while (r--) all[k++] = v; }
                }
                lit = tree(all.subarray(0, nl)); dist = tree(all.subarray(nl));
            }
            for (;;) {
                var y = symbol(lit);
                if (y < 256) { out[o++] = y; continue; }
                if (y === 256) break;
                var len = lenBase[y - 257] + bits(lenBits[y - 257]), d = symbol(dist);
                var eb = d < 4 ? 0 : (d >> 1) - 1, back = d < 4 ? d + 1 : ((2 + (d & 1)) << eb) + 1 + bits(eb);
                while (len--) { out[o] = out[o - back]; o++; }
            }
        } while (!last);
        if (o !== size) throw new Error('damaged data');
        return out;
    }
    function failed(e) { error = String(e); console.error('GMWhisper: WebAssembly did not start (' + error + '). It needs a browser of 2023 or later.'); }
    function begin(b64, size) {
        if (typeof WebAssembly === 'undefined') { failed('no WebAssembly'); return; }
        var code;
        try { code = inflate(bytes(b64), size); } catch (e) { failed(e); return; }
        try {
            var m = new WebAssembly.Module(code);
            start(new WebAssembly.Instance(m, imports(m)));
        } catch (e) {
            // Some browsers refuse to compile on the main thread: whisper_get_support() turns to Ok a moment later
            WebAssembly.compile(code).then(function (m) { return WebAssembly.instantiate(m, imports(m)).then(start); }).catch(failed);
        }
    }

    return {
        load: begin,
        // GameMaker's numbers; an instance id or another reference is an object here: { type, value }
        num: function (v) { return typeof v === 'number' ? v : v !== null && typeof v === 'object' && typeof v.value === 'number' ? v.value : Number(v); },
        ready: function () { return E !== null; },
        exports: function () { return E; },
        queue: function (ab, size) {
            if (E === null) return 0;
            queued.push([ab, Math.min(size, ab.byteLength), 0]);
            return 1;
        },
        // f(args, length[, result, length]): a packed call. The game's buffers are copied in, and out again when f writes to them
        packed: function (f, writes, ab, n, rab, rn) {
            if (argsSize < n || args === 0) { if (args) E.free(args); argsSize = Math.max(n * 2, 4096); args = E.malloc(argsSize); }
            mem().set(new Uint8Array(ab, 0, n), args);
            var list = queued;
            queued = [];
            list.forEach(function (q) { q[2] = put(new Uint8Array(q[0], 0, q[1])); E.__EXT_NATIVE__GMWhisper_queue_buffer(q[2], q[1]); });
            var v = rab ? f(args, n, ret, rn) : f(args, n);
            if (rab) this.result(rab, rn);
            list.forEach(function (q) { if (writes) new Uint8Array(q[0], 0, q[1]).set(mem().subarray(q[2], q[2] + q[1])); E.free(q[2]); });
            return v;
        },
        ret: function () { return ret; },
        result: function (ab, n) { n = Math.min(n, RET, ab.byteLength); new Uint8Array(ab, 0, n).set(mem().subarray(ret, ret + n)); },
        string: string,
        text: function (s, slot) {
            // two at a time
            var b = enc.encode(s === undefined || s === null ? '' : String(s)), need = 2 * (b.length + 64);
            if (textSize < need || text === 0) {
                if (slot) throw new Error('GMWhisper: text buffer');
                if (text) E.free(text);
                textSize = need * 2 + 8192; text = E.malloc(textSize);
            }
            var p = text + slot * (textSize >> 1), m = mem();
            m.set(b, p); m[p + b.length] = 0;
            return p;
        }
    };
})();

