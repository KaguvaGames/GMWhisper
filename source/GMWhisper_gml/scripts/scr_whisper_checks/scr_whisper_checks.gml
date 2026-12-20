// The self-test: every function, with recordings whose text is known, broken data, and calls in the wrong order.

/// Words without capitals and punctuation
function check_words(_text)
{
    var _out = [], _word = "", _t = string_lower(_text) + " ";
    for (var _i = 1; _i <= string_length(_t); _i++)
    {
        var _c = string_char_at(_t, _i);
        if (string_pos(_c, " ,.;:!?-\"¿¡\n") > 0)
        {
            if (_word != "") array_push(_out, _word);
            _word = "";
        }
        else _word += _c;
    }
    return _out;
}

/// How many words are wrong, missing or too many (word error rate = this / the number of words that were said)
function check_errors(_said, _heard)
{
    var _a = check_words(_said), _b = check_words(_heard), _row = array_create(array_length(_b) + 1, 0);
    for (var _k = 0; _k <= array_length(_b); _k++) _row[_k] = _k;
    for (var _i = 1; _i <= array_length(_a); _i++)
    {
        var _corner = _row[0];
        _row[0] = _i;
        for (var _k = 1; _k <= array_length(_b); _k++)
        {
            var _up = _row[_k];
            _row[_k] = min(_up + 1, _row[_k - 1] + 1, _corner + (_a[_i - 1] == _b[_k - 1] ? 0 : 1));
            _corner = _up;
        }
    }
    return _row[array_length(_b)];
}

#macro JFK_TEXT "And so, my fellow Americans, ask not what your country can do for you, ask what you can do for your country."

/// A step is a method. One that waits for callbacks calls expect(n), and each callback calls arrived()
function WhisperChecks() constructor
{
    step = 0;
    done = false;
    waiting = 0;
    since = current_time;
    started = current_time;
    slowest = 0;            // frame, while watch is true
    watch = false;
    model = global.demo_model;
    jfk = new DemoSound("jfk");
    joe = new DemoSound("en_joe");
    spanish = new DemoSound("es_davefx");
    commands = [];
    command_names = ["attack", "open_the_door", "jump", "turn_left", "turn_right", "go_back", "cast_a_fire_spell"];
    for (var _i = 0; _i < array_length(command_names); _i++) array_push(commands, new DemoSound(command_names[_i]));
    junk = [];              // buffers to delete at the end
    spare = -1;             // a second model
    live = undefined;
    long_sound = -1;

    static update = function()
    {
        if (watch) slowest = max(slowest, delta_time / 1000);
        if (live != undefined) live_update();
        if (waiting > 0)
        {
            if (current_time - since < 900000) return;
            check("step " + string(step) + " answers in time", false, string(waiting) + " callbacks are missing");
            waiting = 0;
        }
        if (step >= array_length(steps))
        {
            if (!done) demo_log("self-test took " + string((current_time - started) / 1000) + " s");
            done = true;
            return;
        }
        since = current_time;
        var _f = steps[step];
        step++;
        _f();
    };
    static expect = function(_n = 1) { waiting += _n; };
    static arrived = function()
    {
        waiting--;
        since = current_time;
        if (waiting < 0) check("no callback comes twice", false);
    };
    static keep = function(_buffer)
    {
        array_push(junk, _buffer);
        return _buffer;
    };
    static make_options = function(_fields)
    {
        var _o = new WhisperOptions(), _n = variable_struct_get_names(_fields);
        for (var _i = 0; _i < array_length(_n); _i++) _o[$ _n[_i]] = _fields[$ _n[_i]];
        return _o;
    };
    static transcribe = function(_sound, _options, _callback)
    {
        expect();
        var _job = whisper_transcribe_buffer(model, _sound.pcm, 0, _sound.samples * 2, _sound.rate, 1, WhisperFormat.S16, _options, _callback);
        if (_job > 0) return _job;
        check("transcribe starts", false, whisper_last_error());
        arrived();
        return _job;
    };
    static english = function()
    {
        var _o = new WhisperOptions();
        _o.language = "en";
        return _o;
    };

    // -----------------------------------------------------------------------------------------------------------------
    static step_wait = function()   // the sounds and the models
    {
        var _ready = whisper_model_is_ready(model) && global.demo_voice_model && jfk.is_ready() && joe.is_ready() && spanish.is_ready() && whisper_get_stats().jobs == 0;
        for (var _i = 0; _i < array_length(commands); _i++) _ready = _ready && commands[_i].is_ready();
        if (!_ready && current_time - started < 60000) step--;
        else check("the models and the sounds are there", _ready, whisper_last_error());
    };
    static step_library = function()
    {
        check_eq("whisper_get_version", whisper_get_version(), "1.0.0");
        check_eq("whisper_get_library_version", whisper_get_library_version(), "1.9.6");
        check_eq("whisper_get_support", whisper_get_support(), WhisperStatus.Ok);
        check_eq("whisper_get_support_reason", whisper_get_support_reason(), "");
        var _l = whisper_get_languages().languages, _es = "";
        check_eq("whisper_get_languages: 100", array_length(_l), 100);
        for (var _i = 0; _i < array_length(_l); _i++) if (_l[_i].code == "es") _es = _l[_i].name;
        check_eq("whisper_get_languages: es", _es, "spanish");
        var _s = whisper_get_stats();
        check("whisper_get_stats", _s.models == 1 && _s.jobs == 0 && _s.listeners == 0, _s);
    };
    static step_match = function()
    {
        var _p = ["open the door", "attack", "cúrame", "fuego 🔥 azul"];
        var _m = whisper_match_phrase("Open the door!", _p);
        check("whisper_match_phrase: the same", _m.index == 0 && _m.score > 0.99 && _m.phrase == _p[0], _m);
        _m = whisper_match_phrase("a tack", _p);
        check("whisper_match_phrase: nearly", _m.index == 1 && _m.score > 0.5 && _m.score < 1, _m);
        _m = whisper_match_phrase("CURAME", _p);
        check("whisper_match_phrase: accents", _m.index == 2 && _m.score > 0.99, _m);
        _m = whisper_match_phrase("fuego azul", _p);
        check("whisper_match_phrase: an emoji", _m.index == 3 && _m.phrase == _p[3], _m);
        _m = whisper_match_phrase("", _p);
        check("whisper_match_phrase: no text", _m.index == -1 && _m.score == 0, _m);
        _m = whisper_match_phrase("hello", []);
        check("whisper_match_phrase: no phrases", _m.index == -1, _m);
    };
    static step_wrong_handles = function()
    {
        var _no = function() { check("a call that was refused has no callback", false); };
        check_eq("free of nothing", whisper_model_free(999), WhisperStatus.InvalidHandle);
        check_eq("cancel of nothing", whisper_job_cancel(999), WhisperStatus.InvalidHandle);
        check_eq("progress of nothing", whisper_job_on_progress(999, _no), WhisperStatus.InvalidHandle);
        check_eq("feed of nothing", whisper_live_feed(999, jfk.pcm, 0, 100), WhisperStatus.InvalidHandle);
        check_eq("flush of nothing", whisper_live_flush(-1), WhisperStatus.InvalidHandle);
        check_eq("finish of nothing", whisper_live_finish(0), WhisperStatus.InvalidHandle);
        check_eq("stop of nothing", whisper_live_stop(999), WhisperStatus.InvalidHandle);
        check("nothing is active", !whisper_job_is_active(999) && !whisper_live_is_active(999) && !whisper_model_is_ready(999));
        check_eq("facts of nothing", whisper_model_get_info(999).status, WhisperStatus.InvalidHandle);
        check_eq("transcribe without a model", whisper_transcribe_buffer(999, jfk.pcm, 0, 100, 16000, 1, WhisperFormat.S16, undefined, _no), WhisperStatus.InvalidHandle);
        check_eq("a file without a model", whisper_transcribe_file(999, "whisper/sounds/jfk.wav", undefined, _no), WhisperStatus.InvalidHandle);
        check_eq("listen without a model", whisper_live_start(999, undefined, _no), WhisperStatus.InvalidHandle);
        check_eq("a voice model for nothing", whisper_model_load_vad(999, "x.bin", _no), WhisperStatus.InvalidHandle);
        check("whisper_last_error tells why", string_pos("999", whisper_last_error()) > 0, whisper_last_error());
        check_eq("no file name", whisper_model_load("", undefined, _no), WhisperStatus.InvalidArgument);
    };
    static wrong_model = function(_name, _status, _buffer, _size)
    {
        expect();
        var _me = self, _f = method({ about: _name, want: _status, checks: _me }, function(_i)
        {
            check("wrong model, " + about, _i.status == want && !_i.ready && _i.error_message != "", string(_i.status) + " " + _i.error_message);
            check_eq("wrong model, " + about + ", can be freed", whisper_model_free(_i.model), WhisperStatus.Ok);
            checks.arrived();
        });
        if (_buffer < 0) whisper_model_load("whisper/models/no_such_file.bin", undefined, _f);
        else if (whisper_model_load_buffer(_buffer, 0, _size, undefined, _f) <= 0) check(_name + " starts", false, whisper_last_error());
    };
    static step_wrong_models = function()
    {
        wrong_model("no file", WhisperStatus.FileNotFound, -1, 0);
        var _b = keep(buffer_create(4096, buffer_fixed, 1));
        for (var _i = 0; _i < 4096; _i++) buffer_poke(_b, _i, buffer_u8, (_i * 73 + 11) & 255);
        wrong_model("noise", WhisperStatus.LoadFailed, _b, 4096);
        wrong_model("7 bytes", WhisperStatus.LoadFailed, _b, 7);
        // looks like a model, with sizes that can't be
        var _h = keep(buffer_create(4096, buffer_fixed, 1));
        buffer_fill(_h, 0, buffer_u8, 127, 4096);
        buffer_poke(_h, 0, buffer_u32, 0x67676d6c);
        wrong_model("huge numbers", WhisperStatus.LoadFailed, _h, 4096);
        var _no = function() { check("a refused load has no callback", false); };
        check_eq("more bytes than the buffer has", whisper_model_load_buffer(_b, 4000, 200, undefined, _no), WhisperStatus.InvalidArgument);
        check_eq("a negative offset", whisper_model_load_buffer(_b, -1, 200, undefined, _no), WhisperStatus.InvalidArgument);
        // a model that ends too early, and the same one whole, from a buffer
        expect();
        demo_read("whisper/models/ggml-tiny-q5_1.bin", method(self, function(_m)
        {
            if (!check("the model as a buffer", _m >= 0)) { arrived(); return; }
            keep(_m);
            wrong_model("cut short", WhisperStatus.LoadFailed, _m, 9000000);
            expect();
            var _o = new WhisperModelOptions();
            _o.threads = 2;
            spare = whisper_model_load_buffer(_m, 0, buffer_get_size(_m), _o, method(self, function(_i)
            {
                check("a model from a buffer", _i.ready && _i.model == spare, _i.error_message);
                if (os_browser == browser_not_a_browser) check_eq("the threads that were asked for", _i.threads, 2);
                arrived();
            }));
            // a job can be given to a model that still loads
            expect();
            whisper_transcribe_buffer(spare, jfk.pcm, 0, jfk.samples * 2, jfk.rate, 1, WhisperFormat.S16, undefined, method(self, function(_r)
            {
                check("a job that waited for its model", _r.status == WhisperStatus.Ok && check_errors(JFK_TEXT, _r.text) <= 2, _r.error_message + _r.text);
                arrived();
            }));
            arrived();
        }));
    };
    static step_facts = function()
    {
        var _i = whisper_model_get_info(model);
        check("facts of the model", _i.ready && _i.model_type == "tiny" && _i.multilingual && _i.precision == "q5_1" && _i.vocabulary == 51865 && _i.device == WhisperDevice.Processor, _i);
        check("its size", _i.memory_bytes > 25000000 && _i.memory_bytes < 40000000, _i.memory_bytes);
        check("it has a voice model", _i.has_vad);
        check("the spare one has none", !whisper_model_get_info(spare).has_vad);
        // the graphics chip, if there is one, and the reason if not
        expect();
        var _o = new WhisperModelOptions();
        _o.device = WhisperDevice.Graphics;
        whisper_model_load("whisper/models/ggml-tiny-q5_1.bin", _o, method(self, function(_i)
        {
            demo_log("graphics: " + _i.device_name + " " + _i.fallback_reason);
            check("a model for the graphics chip, or a reason", _i.ready && ((_i.device == WhisperDevice.Graphics) != (_i.fallback_reason != "")), _i);
            var _me = self;
            whisper_transcribe_buffer(_i.model, jfk.pcm, 0, jfk.samples * 2, jfk.rate, 1, WhisperFormat.S16, undefined, method({ checks: _me, number: _i.model }, function(_r)
            {
                check("it reads the recording", check_errors(JFK_TEXT, _r.text) <= 2, _r.text);
                demo_log("graphics: " + string(round(_r.process_ms)) + " ms");
                whisper_model_free(number);
                checks.arrived();
            }));
        }));
    };
    static step_file = function()
    {
        expect();
        slowest = 0;
        watch = true;
        var _o = new WhisperOptions();
        _o.words = true;
        var _job = whisper_transcribe_file(model, "whisper/sounds/jfk.wav", _o, method(self, function(_r)
        {
            watch = false;
            check_eq("a file: status", _r.status, WhisperStatus.Ok);
            check("a file: the text", check_errors(JFK_TEXT, _r.text) == 0, _r.text);
            check("a file: the language", _r.language == "en" && _r.language_probability > 0.7, _r.language + " " + string(_r.language_probability));
            check("a file: the length", abs(_r.audio_seconds - 11) < 0.01 && _r.process_ms > 0 && _r.speech, _r.audio_seconds);
            check("a file: the job is over", !whisper_job_is_active(_r.job));
            demo_log("slowest frame while it listened: " + string(round(slowest)) + " ms");
            var _good = array_length(_r.segments) > 0, _count = 0, _last = 0, _ask = [];
            for (var _i = 0; _i < array_length(_r.segments); _i++)
            {
                var _s = _r.segments[_i];
                _good = _good && _s.index == _i && _s.finish > _s.start && _s.finish <= 11.001 && _s.text != "";
                for (var _k = 0; _k < array_length(_s.words); _k++)
                {
                    var _w = _s.words[_k];
                    _count++;
                    if (_w.start < _last || _w.finish < _w.start || _w.finish > 11.01 || _w.probability <= 0 || _w.probability > 1) _good = false;
                    _last = _w.start;
                    if (string_pos("ask", string_lower(_w.text)) == 1) array_push(_ask, _w.start);
                }
            }
            check("a file: times go forward", _good, _r.segments);
            check_eq("a file: 22 words", _count, 22);
            check("a file: the second 'ask' is at 8.2 s", array_length(_ask) == 2 && abs(_ask[1] - 8.2) < 0.8, _ask);
            arrived();
        }));
        check("a job is active", whisper_job_is_active(_job) && whisper_get_stats().jobs == 1);
        expect();
        whisper_transcribe_file(model, "whisper/sounds/nothing.wav", undefined, method(self, function(_r)
        {
            check("a file that isn't there", _r.status == WhisperStatus.FileNotFound && _r.error_message != "", _r.error_message);
            arrived();
        }));
        expect();
        whisper_transcribe_file(model, "whisper/models/ggml-silero-v6.2.0.bin", undefined, method(self, function(_r)
        {
            check("a file that is no recording", _r.status == WhisperStatus.BadAudio, _r.error_message);
            arrived();
        }));
    };
    /// The jfk recording in another format
    static convert = function(_rate, _channels, _format)
    {
        var _n = floor(jfk.samples * _rate / jfk.rate), _size = _format == WhisperFormat.F32 ? 4 : (_format == WhisperFormat.U8 ? 1 : 2);
        var _b = keep(buffer_create(_n * _channels * _size, buffer_fixed, 1)), _ratio = jfk.rate / _rate;
        for (var _i = 0; _i < _n; _i++)
        {
            var _at = _i * _ratio, _k = min(floor(_at), jfk.samples - 2);
            var _v = lerp(buffer_peek(jfk.pcm, _k * 2, buffer_s16), buffer_peek(jfk.pcm, _k * 2 + 2, buffer_s16), _at - _k);
            for (var _c = 0; _c < _channels; _c++)
            {
                var _p = (_i * _channels + _c) * _size;
                if (_format == WhisperFormat.F32) buffer_poke(_b, _p, buffer_f32, _v / 32768);
                else if (_format == WhisperFormat.U8) buffer_poke(_b, _p, buffer_u8, clamp(round(_v / 256) + 128, 0, 255));
                else buffer_poke(_b, _p, buffer_s16, round(_v));
            }
        }
        return _b;
    };
    static step_formats = function()
    {
        var _me = self, _list = [[48000, 2, WhisperFormat.F32], [44100, 1, WhisperFormat.S16], [8000, 1, WhisperFormat.U8]];
        for (var _i = 0; _i < array_length(_list); _i++)
        {
            var _f = _list[_i], _b = convert(_f[0], _f[1], _f[2]);
            expect();
            whisper_transcribe_buffer(model, _b, 0, buffer_get_size(_b), _f[0], _f[1], _f[2], undefined, method({ about: _f, checks: _me }, function(_r)
            {
                check(string(about[0]) + " Hz, " + string(about[1]) + " channels, format " + string(about[2]), check_errors(JFK_TEXT, _r.text) <= 2 && abs(_r.audio_seconds - 11) < 0.02, _r.text + _r.error_message);
                checks.arrived();
            }));
            buffer_fill(_b, 0, buffer_u8, 0, buffer_get_size(_b));    // the call copied the sound: it can be changed at once
        }
    };
    static step_options = function()
    {
        transcribe(jfk, make_options({ fast: false, language: "English" }), method(self, function(_r) { check("fast = false, a language by its name", _r.language == "en" && check_errors(JFK_TEXT, _r.text) == 0, _r.text); arrived(); }));
        transcribe(jfk, make_options({ beam: 3, language: "en" }), method(self, function(_r) { check("beam 3", check_errors(JFK_TEXT, _r.text) <= 1, _r.text); arrived(); }));
        transcribe(jfk, make_options({ max_letters: 24, language: "en" }), method(self, function(_r)
        {
            var _long = 0;
            for (var _i = 0; _i < array_length(_r.segments); _i++) _long = max(_long, string_length(_r.segments[_i].text));
            check("max_letters 24", array_length(_r.segments) >= 4 && _long <= 34, string(array_length(_r.segments)) + " pieces, the longest has " + string(_long));
            arrived();
        }));
        transcribe(joe, make_options({ language: "en", prompt: "The old lighthouse, the keeper, the captain 🚢." }), method(self, function(_r)
        {
            check("a prompt", _r.status == WhisperStatus.Ok && string_pos("captain", string_lower(_r.text)) > 0, _r.text);
            demo_log("with a prompt: " + _r.text);
            arrived();
        }));
        transcribe(jfk, make_options({ language: "en", temperature: 0.4, retry: false, sounds: true }), method(self, function(_r) { check("temperature, retry, sounds", _r.status == WhisperStatus.Ok && _r.text != "", _r.text); arrived(); }));
    };
    static step_language = function()
    {
        transcribe(spanish, make_options({ detect_only: true }), method(self, function(_r) { check("detect_only: Spanish", _r.language == "es" && _r.language_probability > 0.5 && _r.text == "" && array_length(_r.segments) == 0, _r.language + " " + _r.text); arrived(); }));
        transcribe(spanish, undefined, method(self, function(_r) { check("Spanish, found by itself", _r.language == "es" && string_pos("lámparas", _r.text) + string_pos("capitán", _r.text) > 0, _r.text); demo_log("es: " + _r.text); arrived(); }));
        transcribe(spanish, make_options({ translate: true, language: "es" }), method(self, function(_r) { check("Spanish to English", string_pos("the", string_lower(_r.text)) > 0, _r.text); demo_log("translated: " + _r.text); arrived(); }));
    };
    static wrong_option = function(_about, _fields, _callback)
    {
        check_eq("wrong option: " + _about, whisper_transcribe_buffer(model, jfk.pcm, 0, 32000, 16000, 1, WhisperFormat.S16, make_options(_fields), _callback), WhisperStatus.InvalidArgument);
    };
    static step_wrong_options = function()
    {
        var _no = function() { check("wrong options have no callback", false); };
        wrong_option("language", { language: "klingon" }, _no);
        wrong_option("vad", { vad: 9 }, _no);
        wrong_option("vad_threshold", { vad_threshold: 2 }, _no);
        wrong_option("beam", { beam: 100 }, _no);
        wrong_option("temperature", { temperature: -1 }, _no);
        wrong_option("max_letters", { max_letters: -5 }, _no);
        wrong_option("an empty phrase", { phrases: ["jump", " ? "] }, _no);
        wrong_option("too many phrases", { phrases: array_create(201, "jump") }, _no);
        wrong_option("a long phrase", { phrases: [string_repeat("very ", 100)] }, _no);
        check_eq("sample rate 100", whisper_transcribe_buffer(model, jfk.pcm, 0, 3200, 100, 1, WhisperFormat.S16, undefined, _no), WhisperStatus.InvalidArgument);
        check_eq("0 channels", whisper_transcribe_buffer(model, jfk.pcm, 0, 3200, 16000, 0, WhisperFormat.S16, undefined, _no), WhisperStatus.InvalidArgument);
        check_eq("format 7", whisper_transcribe_buffer(model, jfk.pcm, 0, 3200, 16000, 1, 7, undefined, _no), WhisperStatus.InvalidArgument);
        check_eq("past the end", whisper_transcribe_buffer(model, jfk.pcm, 100, jfk.samples * 2, 16000, 1, WhisperFormat.S16, undefined, _no), WhisperStatus.InvalidArgument);
        check_eq("no sound", whisper_transcribe_buffer(model, jfk.pcm, 0, 0, 16000, 1, WhisperFormat.S16, undefined, _no), WhisperStatus.BadAudio);
        check_eq("no path", whisper_transcribe_file(model, "", undefined, _no), WhisperStatus.BadAudio);
        // these are only known when the model is asked
        expect();
        whisper_transcribe_buffer(spare, jfk.pcm, 0, 32000, 16000, 1, WhisperFormat.S16, make_options({ vad: WhisperVad.Silero }), method(self, function(_r) { check_eq("Silero without a voice model", _r.status, WhisperStatus.NoVoiceModel); arrived(); }));
        // a whole recording first: the model is busy, so the two voice models after it really come at the same time
        expect();
        whisper_transcribe_buffer(spare, jfk.pcm, 0, jfk.samples * 2, jfk.rate, 1, WhisperFormat.S16, undefined, method(self, function(_r) { check("a job before a voice model", _r.status == WhisperStatus.Ok, _r.error_message); arrived(); }));
        expect();
        whisper_model_load_vad(spare, "whisper/sounds/jfk.wav", method(self, function(_i)
        {
            check("a wrong voice model", _i.status == WhisperStatus.LoadFailed && !_i.has_vad && _i.error_message != "", _i.error_message);
            check_eq("a voice model that isn't there starts", whisper_model_load_vad(spare, "whisper/nothing.bin", method(self, function(_i) { check_eq("a voice model that isn't there", _i.status, WhisperStatus.FileNotFound); arrived(); })), WhisperStatus.Ok);
        }));
        check_eq("a second voice model at the same time", whisper_model_load_vad(spare, "x.bin", _no), WhisperStatus.InvalidArgument);
        transcribe({ pcm: jfk.pcm, samples: 40, rate: 16000 }, undefined, method(self, function(_r) { check("2.5 ms of sound", _r.status == WhisperStatus.Ok, _r.error_message); arrived(); }));
    };
    static step_silence = function()
    {
        var _me = self, _n = 16000 * 6, _names = ["silence", "hiss", "a hum", "music"], _tones = [262, 330, 392, 523, 392, 330, 294, 349, 440, 587, 440, 349];
        var _f = function(_r)
        {
            check(about, _r.status == WhisperStatus.Ok && !_r.speech && _r.text == "" && _r.phrase == -1, _r.text + _r.error_message);
            checks.arrived();
        };
        random_set_seed(4);
        for (var _k = 0; _k < 4; _k++)
        {
            var _b = keep(buffer_create(_n * 2, buffer_fixed, 2));
            for (var _i = 0; _i < _n; _i++)
            {
                var _t = _i / 16000, _v = 0;
                if (_k == 1) _v = random_range(-0.02, 0.02);
                if (_k == 2) _v = 0.1 * sin(2 * pi * 50 * _t) + random_range(-0.004, 0.004);
                if (_k == 3) _v = 0.2 * exp(-3 * frac(_t * 3)) * sin(2 * pi * _tones[floor(_t * 3) mod 12] * _t) + 0.1 * sin(2 * pi * _tones[floor(_t * 0.75) mod 12] / 4 * _t);
                buffer_poke(_b, _i * 2, buffer_s16, round(_v * 32767));
            }
            transcribe({ pcm: _b, samples: _n, rate: 16000 }, make_options({ vad: WhisperVad.Silero, phrases: ["stop", "go"] }), method({ about: _names[_k] + " has no words (Silero)", checks: _me }, _f));
            if (_k < 3) transcribe({ pcm: _b, samples: _n, rate: 16000 }, make_options({ vad: WhisperVad.Energy }), method({ about: _names[_k] + " has no words (loudness)", checks: _me }, _f));
        }
        // speech with silence around it: the times are those of the whole recording
        var _w = keep(buffer_create(16000 * 2 * 17, buffer_fixed, 2));
        buffer_fill(_w, 0, buffer_u8, 0, 16000 * 2 * 17);
        buffer_copy(jfk.pcm, 0, jfk.samples * 2, _w, 16000 * 2 * 4);
        for (var _k = 1; _k <= 2; _k++) transcribe({ pcm: _w, samples: 16000 * 17, rate: 16000 }, make_options({ vad: _k, language: "en" }), method({ checks: _me, how: _k }, function(_r)
        {
            var _l = array_length(_r.segments);
            check("4 s of silence before speech, vad " + string(how), _l > 0 && _r.segments[0].start >= 3.5 && _r.segments[_l - 1].finish <= 16.5 && check_errors(JFK_TEXT, _r.text) <= 3, _r);
            checks.arrived();
        }));
    };
    static step_phrases = function()
    {
        var _me = self, _list = [];
        for (var _i = 0; _i < array_length(command_names); _i++) array_push(_list, string_replace_all(command_names[_i], "_", " "));
        for (var _i = 0; _i < array_length(commands); _i++)
            transcribe(commands[_i], make_options({ phrases: _list, language: "en" }), method({ want: _i, list: _list, checks: _me }, function(_r)
            {
                check("the command: " + list[want], _r.phrase == want && _r.phrase_text == list[want] && array_length(_r.phrase_scores) == array_length(list) && _r.phrase_score == _r.phrase_scores[want], _r.text + " " + string(_r.phrase_scores));
                checks.arrived();
            }));
        transcribe(jfk, make_options({ phrases: _list, language: "en", vad: WhisperVad.Silero }), method(self, function(_r) { check("a speech is no command", _r.phrase_score < 0.25, _r.phrase_text + " " + string(_r.phrase_score)); arrived(); }));
    };
    static step_progress = function()
    {
        // 44 s: more than Whisper looks at in one go, so there are pieces before the end
        long_sound = keep(buffer_create(jfk.samples * 8, buffer_fixed, 2));
        for (var _i = 0; _i < 4; _i++) buffer_copy(jfk.pcm, 0, jfk.samples * 2, long_sound, _i * jfk.samples * 2);
        pieces = [];
        percents = [];
        var _job = transcribe({ pcm: long_sound, samples: jfk.samples * 4, rate: 16000 }, english(), method(self, function(_r)
        {
            long_ms = _r.process_ms;
            check("44 s: the text", check_errors(JFK_TEXT + " " + JFK_TEXT + " " + JFK_TEXT + " " + JFK_TEXT, _r.text) <= 12, _r.text);
            check("44 s: every piece came before the end", array_length(pieces) == array_length(_r.segments) && array_length(pieces) >= 2, string(array_length(pieces)) + " of " + string(array_length(_r.segments)));
            var _same = true, _rising = array_length(percents) > 0;
            for (var _i = 0; _i < min(array_length(pieces), array_length(_r.segments)); _i++) if (pieces[_i] != _r.segments[_i].text) _same = false;
            for (var _i = 1; _i < array_length(percents); _i++) if (percents[_i] < percents[_i - 1]) _rising = false;
            check("44 s: the same pieces", _same);
            check("44 s: the progress goes up", _rising, percents);
            arrived();
        }));
        check_eq("whisper_job_on_progress", whisper_job_on_progress(_job, method(self, function(_p)
        {
            if (_p.kind == WhisperProgress.Segment) array_push(pieces, _p.segment.text);
            else array_push(percents, _p.progress);
        })), WhisperStatus.Ok);
    };
    static step_cancel = function()
    {
        expect();
        cancel_job = whisper_transcribe_buffer(model, long_sound, 0, jfk.samples * 8, 16000, 1, WhisperFormat.S16, make_options({ language: "en", fast: false }), method(self, function(_r)
        {
            check("cancelled: no text", _r.status == WhisperStatus.Cancelled && _r.text == "", _r.status);
            check("cancelled: soon", current_time - cancel_at < max(1500, long_ms * 0.3), string(current_time - cancel_at) + " ms, the whole job takes " + string(long_ms));
            demo_log("a cancel took " + string(current_time - cancel_at) + " ms");
            arrived();
        }));
        // one that waits behind it, cancelled before it starts
        expect();
        var _second = whisper_transcribe_buffer(model, long_sound, 0, jfk.samples * 8, 16000, 1, WhisperFormat.S16, undefined, method(self, function(_r) { check_eq("cancelled before it began", _r.status, WhisperStatus.Cancelled); arrived(); }));
        check_eq("cancel a job that waits", whisper_job_cancel(_second), WhisperStatus.Ok);
        cancel_at = current_time;
        expect();
        call_later(0.5, time_source_units_seconds, method(self, function()
        {
            cancel_at = current_time;
            check_eq("cancel a job that runs", whisper_job_cancel(cancel_job), WhisperStatus.Ok);
            // and the model still works
            transcribe(jfk, english(), method(self, function(_r) { check("after a cancel", check_errors(JFK_TEXT, _r.text) <= 2, _r.text); arrived(); }));
            arrived();
        }));
    };
    static step_free_while_busy = function()
    {
        expect(4);
        var _f = method(self, function(_r) { check("freed while it worked: the job is told", _r.status == WhisperStatus.Cancelled, _r.status); arrived(); });
        whisper_transcribe_buffer(spare, long_sound, 0, jfk.samples * 8, 16000, 1, WhisperFormat.S16, undefined, _f);
        whisper_transcribe_buffer(spare, long_sound, 0, jfk.samples * 8, 16000, 1, WhisperFormat.S16, undefined, _f);
        whisper_live_start(spare, undefined, method(self, function(_e)
        {
            check("freed while it listened", _e.kind == WhisperEvent.Stopped && _e.result.status == WhisperStatus.Cancelled, _e.kind);
            arrived();
        }));
        call_later(0.3, time_source_units_seconds, method(self, function()
        {
            var _t = get_timer();
            check_eq("free a busy model", whisper_model_free(spare), WhisperStatus.Ok);
            check("the game doesn't wait for it", get_timer() - _t < 60000, get_timer() - _t);
            check_eq("free it again", whisper_model_free(spare), WhisperStatus.InvalidHandle);
            var _s = whisper_get_stats();
            check("nothing is left of it", _s.models == 1 && _s.jobs == 0 && _s.listeners == 0, _s);
            arrived();
        }));
        // loading and freeing at once
        expect();
        var _m = whisper_model_load("whisper/models/ggml-tiny-q5_1.bin", undefined, method(self, function(_i) { check("freed while it loaded", !_i.ready && _i.status == WhisperStatus.Cancelled, _i.status); arrived(); }));
        whisper_model_free(_m);
    };
    static step_queue = function()
    {
        var _me = self;
        order = [];
        for (var _i = 0; _i < 3; _i++) transcribe(commands[_i], english(), method({ number: _i, checks: _me }, function(_r)
        {
            array_push(checks.order, number);
            if (number == 2) check("jobs answer in their order", array_equals(checks.order, [0, 1, 2]), checks.order);
            checks.arrived();
        }));
    };
    static step_wav_files = function()
    {
        if (os_browser != browser_not_a_browser) return;    // a file that a game saves can't be fetched
        // 44100 Hz stereo float in a "WAVE_FORMAT_EXTENSIBLE" file, with a chunk that nobody needs
        var _n = 44100, _b = keep(buffer_create(_n * 8 + 200, buffer_grow, 1));
        var _u = function(_b, _t) { for (var _i = 1; _i <= 4; _i++) buffer_write(_b, buffer_u8, ord(string_char_at(_t, _i))); };
        _u(_b, "RIFF"); buffer_write(_b, buffer_u32, _n * 8 + 80); _u(_b, "WAVE");
        _u(_b, "JUNK"); buffer_write(_b, buffer_u32, 3); buffer_write(_b, buffer_u32, 0);
        _u(_b, "fmt "); buffer_write(_b, buffer_u32, 40); buffer_write(_b, buffer_u16, 65534); buffer_write(_b, buffer_u16, 2); buffer_write(_b, buffer_u32, 44100);
        buffer_write(_b, buffer_u32, 44100 * 8); buffer_write(_b, buffer_u16, 8); buffer_write(_b, buffer_u16, 32); buffer_write(_b, buffer_u16, 22); buffer_write(_b, buffer_u16, 32);
        buffer_write(_b, buffer_u32, 3); buffer_write(_b, buffer_u32, 3); buffer_write(_b, buffer_u32, 0x00100000); buffer_write(_b, buffer_u32, 0xAA000080); buffer_write(_b, buffer_u32, 0x719B3800);
        _u(_b, "data"); buffer_write(_b, buffer_u32, _n * 8);
        var _head = buffer_tell(_b);
        repeat (_n * 2) buffer_write(_b, buffer_f32, 0);
        buffer_save_ext(_b, "wh_float.wav", 0, _head + _n * 8);
        buffer_save_ext(_b, "wh_cut.wav", 0, _head + _n * 4);
        buffer_save_ext(_b, "wh_head.wav", 0, 30);
        var _me = self, _tries = [["wh_float.wav", WhisperStatus.Ok, 1], ["wh_cut.wav", WhisperStatus.Ok, 0.5], ["wh_head.wav", WhisperStatus.BadAudio, 0]];
        for (var _i = 0; _i < 3; _i++)
        {
            expect();
            whisper_transcribe_file(model, game_save_id + _tries[_i][0], make_options({ vad: WhisperVad.Energy }), method({ want: _tries[_i], checks: _me }, function(_r)
            {
                check("a .wav file: " + want[0], _r.status == want[1] && abs(_r.audio_seconds - want[2]) < 0.01, string(_r.status) + " " + _r.error_message + " " + string(_r.audio_seconds));
                file_delete(want[0]);
                checks.arrived();
            }));
        }
    };

    // ---- live ---------------------------------------------------------------------------------------------------------
    /// Feeds a sound in pieces of 30 ms, faster than it was spoken. _finish(listener) at its end, _callback(what happened, last event) after the last event
    static live_begin = function(_sound, _options, _finish, _callback)
    {
        live = { sound: _sound, sent: 0, finish: _finish, events: [], texts: [], good: true, speaking: false, callback: _callback, listener: -1 };
        _options.sample_rate = _sound.rate;
        expect();
        live.listener = whisper_live_start(model, _options, method(self, function(_e)
        {
            var _l = live;
            array_push(_l.events, _e.kind);
            if (_e.kind == WhisperEvent.SpeechStarted) { if (_l.speaking) _l.good = false; _l.speaking = true; }
            if ((_e.kind == WhisperEvent.Partial || _e.kind == WhisperEvent.Final) && !_l.speaking) _l.good = false;
            if (_e.kind == WhisperEvent.Final) { _l.speaking = false; array_push(_l.texts, _e.text); }
            if (_e.kind != WhisperEvent.Stopped) return;
            live = undefined;
            var _f = _l.callback;
            _f(_l, _e);
            arrived();
        }));
        check("a listener starts", live.listener > 0 && whisper_live_is_active(live.listener), whisper_last_error());
    };
    static live_update = function()
    {
        var _l = live;
        if (_l.sent < 0) return;
        since = current_time;
        repeat (2)
        {
            var _n = min(floor(_l.sound.rate * 0.03), _l.sound.samples - _l.sent);
            if (_n > 0) whisper_live_feed(_l.listener, _l.sound.pcm, _l.sent * 2, _n * 2);
            _l.sent += _n;
        }
        if (_l.sent < _l.sound.samples) return;
        _l.sent = -1;
        var _f = _l.finish;
        _f(_l.listener);
    };
    static count = function(_array, _value)
    {
        var _n = 0;
        for (var _i = 0; _i < array_length(_array); _i++) if (_array[_i] == _value) _n++;
        return _n;
    };
    static live_options = function(_vad)
    {
        var _o = new WhisperLiveOptions();
        _o.transcribe = english();
        _o.transcribe.vad = _vad;
        return _o;
    };
    static step_live = function()
    {
        var _o = live_options(WhisperVad.Silero);
        _o.report_level = true;
        _o.silence_ms = 900;
        _o.partial_ms = 500;
        live_begin(jfk, _o, function(_n) { whisper_live_finish(_n); }, method(self, function(_l, _e)
        {
            var _text = "";
            for (var _i = 0; _i < array_length(_l.texts); _i++) _text += _l.texts[_i] + " ";
            demo_log("live: " + _text);
            check("live: the text", check_errors(JFK_TEXT, _text) <= 6, _text);
            check("live: the events come in order", _l.good, _l.events);
            check("live: levels", count(_l.events, WhisperEvent.Level) > 50, count(_l.events, WhisperEvent.Level));
            check("live: as many ends as starts", count(_l.events, WhisperEvent.SpeechStarted) == count(_l.events, WhisperEvent.Final), _l.events);
            demo_log("live: " + string(count(_l.events, WhisperEvent.Partial)) + " texts so far, " + string(array_length(_l.texts)) + " finished");
            check("live: it finished", _e.result.status == WhisperStatus.Ok && !whisper_live_is_active(_e.listener));
        }));
    };
    static step_live_stop = function()
    {
        live_begin(joe, live_options(WhisperVad.Energy), function(_n) { whisper_live_stop(_n); }, method(self, function(_l, _e)
        {
            check_eq("live: stopped in the middle", _e.result.status, WhisperStatus.Cancelled);
            check("live: a stopped listener takes nothing", whisper_live_feed(_e.listener, joe.pcm, 0, 100) == WhisperStatus.InvalidHandle);
        }));
    };
    static step_live_two = function()
    {
        // press to talk: no voice detection, the game says when it is over. A second listener on the same model
        var _o = live_options(WhisperVad.None);
        _o.partial_ms = 0;
        _o.transcribe.phrases = ["attack", "open the door"];
        expect();
        var _second = whisper_live_start(model, undefined, method(self, function(_e)
        {
            if (_e.kind != WhisperEvent.Stopped) return;
            check_eq("live: a second listener", _e.result.status, WhisperStatus.Ok);
            arrived();
        }));
        live_begin(commands[1], _o, method({ second: _second }, function(_n)
        {
            check_eq("whisper_live_flush", whisper_live_flush(_n), WhisperStatus.Ok);
            whisper_live_finish(_n);
            whisper_live_finish(second);
            check_eq("finish twice", whisper_live_finish(_n), WhisperStatus.InvalidHandle);
        }), method(self, function(_l, _e)
        {
            check("live: press to talk", array_length(_l.texts) >= 1 && string_pos("door", _l.texts[0]) > 0 && count(_l.events, WhisperEvent.Partial) == 0, _l.texts);
        }));
    };
    static wrong_live = function(_about, _fields, _callback)
    {
        var _o = new WhisperLiveOptions(), _n = variable_struct_get_names(_fields);
        for (var _i = 0; _i < array_length(_n); _i++) _o[$ _n[_i]] = _fields[$ _n[_i]];
        check_eq("wrong live option: " + _about, whisper_live_start(model, _o, _callback), WhisperStatus.InvalidArgument);
    };
    static step_live_wrong = function()
    {
        var _no = function(_e) { check("a listener that was refused has no callback", false); };
        wrong_live("sample_rate", { sample_rate: 1 }, _no);
        wrong_live("channels", { channels: 20 }, _no);
        wrong_live("silence_ms", { silence_ms: 1 }, _no);
        wrong_live("max_speech_seconds", { max_speech_seconds: 60 }, _no);
        wrong_live("partial_ms", { partial_ms: -1 }, _no);
        wrong_live("min_speech_ms", { min_speech_ms: 9000 }, _no);
        wrong_live("language", { transcribe: make_options({ language: "xx" }) }, _no);
        expect();
        var _l = whisper_live_start(model, undefined, method(self, function(_e) { check("a listener that heard nothing", _e.kind == WhisperEvent.Stopped && _e.result.status == WhisperStatus.Ok, _e); arrived(); }));
        check_eq("feed past the end", whisper_live_feed(_l, jfk.pcm, jfk.samples * 2 - 10, 100), WhisperStatus.InvalidArgument);
        check_eq("feed nothing", whisper_live_feed(_l, jfk.pcm, 0, 0), WhisperStatus.Ok);
        check_eq("feed half a sample", whisper_live_feed(_l, jfk.pcm, 0, 3), WhisperStatus.Ok);
        whisper_live_finish(_l);
    };
    /// GameMaker's recorder is not used here: the test gives the sound. Nothing is recorded
    static step_microphone = function()
    {
        heard = "";
        expect();
        var _m = new WhisperMicrophone(model, live_options(WhisperVad.Silero), method(self, function(_e)
        {
            if (_e.kind == WhisperEvent.Final) heard += _e.text + " ";
            if (_e.kind != WhisperEvent.Stopped) return;
            check("WhisperMicrophone", string_pos("door", heard) > 0, heard);
            arrived();
        }));
        check("a microphone that doesn't exist", !_m.start(99) && _m.problem != "", _m.problem);
        _m.options.sample_rate = commands[1].rate;
        _m.listener = whisper_live_start(model, _m.options, _m.callback);
        check("WhisperMicrophone: the listener", _m.listener > 0, whisper_last_error());
        whisper_live_feed(_m.listener, commands[1].pcm, 0, commands[1].samples * 2);
        whisper_live_finish(_m.listener);
    };
    static step_tools = function()
    {
        var _a = new WhisperSegment(), _r = new WhisperResult();
        _a.text = "Hello.";
        _a.start = 3661.5;
        _a.finish = 3662.042;
        _r.segments = [_a];
        check_eq("whisper_result_to_srt", whisper_result_to_srt(_r), "1\n01:01:01,500 --> 01:01:02,042\nHello.\n\n");
    };
    static step_speed = function()
    {
        var _me = self;
        totals = { wrong: 0, words: 0, ms: 0, seconds: 0, left: 3 };
        var _list = [[jfk, JFK_TEXT], [joe, "Good morning, captain. The old lighthouse on the rocks needs three new lamps, some paint, and a keeper who does not sleep."],
            [commands[6], "Cast a fire spell."]];
        for (var _i = 0; _i < 3; _i++) transcribe(_list[_i][0], english(), method({ want: _list[_i][1], checks: _me }, function(_r)
        {
            var _s = checks.totals;
            _s.wrong += check_errors(want, _r.text);
            _s.words += array_length(check_words(want));
            _s.ms += _r.process_ms;
            _s.seconds += _r.audio_seconds;
            _s.left--;
            if (_s.left == 0)
            {
                demo_log("SPEED tiny q5_1: " + string_format(_s.ms / 1000 / _s.seconds, 1, 3) + " s for a second of sound, " + string(_s.wrong) + " of " + string(_s.words) + " words wrong, "
                    + string(whisper_model_get_info(checks.model).threads) + " threads");
                check("most words are right", _s.wrong <= _s.words * 0.15, _s);
            }
            checks.arrived();
        }));
    };
    static step_shutdown = function()
    {
        // with work to do: it must end, and tell everybody
        expect(2);
        whisper_transcribe_buffer(model, long_sound, 0, jfk.samples * 8, 16000, 1, WhisperFormat.S16, undefined, method(self, function(_r) { check_eq("shutdown tells the job", _r.status, WhisperStatus.Cancelled); arrived(); }));
        whisper_live_start(model, undefined, method(self, function(_e) { check_eq("shutdown tells the listener", _e.kind, WhisperEvent.Stopped); arrived(); }));
        var _t = get_timer();
        check_eq("whisper_shutdown", whisper_shutdown(), WhisperStatus.Ok);
        check("whisper_shutdown doesn't take long", get_timer() - _t < 3000000, get_timer() - _t);
        var _s = whisper_get_stats();
        check("after it there is nothing", _s.models == 0 && _s.jobs == 0 && _s.listeners == 0, _s);
    };
    static step_again = function()
    {
        // and everything works again
        expect(2);
        global.demo_model = whisper_model_load("whisper/models/ggml-tiny-q5_1.bin", undefined, method(self, function(_i) { check("a model after whisper_shutdown", _i.ready, _i.error_message); arrived(); }));
        model = global.demo_model;
        transcribe(jfk, undefined, method(self, function(_r)
        {
            check("it reads again", check_errors(JFK_TEXT, _r.text) <= 2, _r.text);
            whisper_model_load_vad(model, "whisper/models/ggml-silero-v6.2.0.bin", method(self, function(_i) { check("its voice model", _i.has_vad && _i.ready, _i.error_message); arrived(); }));
            arrived();
        }));
    };
    static destroy = function()
    {
        for (var _i = 0; _i < array_length(junk); _i++) buffer_delete(junk[_i]);
        junk = [];
    };

    // last: a static exists only after its line has run
    steps = [
        step_wait, step_library, step_match, step_wrong_handles, step_wrong_models, step_facts, step_file, step_formats, step_options,
        step_language, step_wrong_options, step_silence, step_phrases, step_progress, step_cancel, step_free_while_busy, step_queue, step_wav_files,
        step_live, step_live_stop, step_live_two, step_live_wrong, step_microphone, step_tools, step_speed, step_shutdown, step_again
    ];
    for (var _i = 0; _i < array_length(steps); _i++) steps[_i] = method(self, steps[_i]);
}
