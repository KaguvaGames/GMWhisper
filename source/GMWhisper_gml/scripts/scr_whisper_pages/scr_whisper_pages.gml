// The demo's pages. Each has update(), draw(x, y, w, h) and destroy().

// ---- Talk: the player speaks and the text appears -------------------------------------------------------------------------

function TalkPage() constructor
{
    static languages = [["auto", "Any language"], ["en", "English"], ["es", "Español"], ["fr", "Français"], ["de", "Deutsch"]];
    language = 0;
    translate = false;
    hold = true;        // press to talk, or the microphone stays open
    down = false;
    microphone = undefined;
    listener = -1;      // of the recording that plays instead of a microphone
    sound = new DemoSound("en_kristin");
    lines = [];
    partial = "";
    level = 0;
    message = "Hold the button and speak, or let a recording speak.";
    shot = 0;
    ended = false;

    static options = function()
    {
        var _o = new WhisperLiveOptions();
        _o.report_level = true;
        _o.partial_ms = 700;
        _o.transcribe = new WhisperOptions();
        _o.transcribe.language = languages[language][0];
        _o.transcribe.translate = translate;
        // the voice model finds speech; without it, loudness does
        _o.transcribe.vad = global.demo_voice_model ? WhisperVad.Silero : WhisperVad.Energy;
        return _o;
    };
    static heard = function(_e)
    {
        switch (_e.kind)
        {
            case WhisperEvent.Level: level = _e.level; break;
            case WhisperEvent.SpeechStarted: partial = "..."; break;
            case WhisperEvent.Partial: partial = _e.text; break;
            case WhisperEvent.Final:
                partial = "";
                if (_e.text != "") array_push(lines, "[" + _e.result.language + "]  " + _e.text);
                if (array_length(lines) > 6) array_delete(lines, 0, 1);
                message = string_format(_e.result.audio_seconds, 1, 1) + " s of speech, read in " + string_format(_e.result.process_ms / 1000, 1, 2) + " s";
                break;
            case WhisperEvent.Stopped:
                partial = "";
                level = 0;
                if (_e.result.status != WhisperStatus.Ok && _e.result.status != WhisperStatus.Cancelled) message = _e.result.error_message;
                else if (message == "Listening...") message = "Nothing was said.";
                ended = true;
                break;
        }
    };
    static open = function()
    {
        microphone = new WhisperMicrophone(global.demo_model, options(), method(self, heard));
        global.microphone = microphone;
        message = microphone.start() ? "Listening..." : microphone.problem;
    };
    static close = function()
    {
        if (microphone != undefined) microphone.stop();
    };
    static play = function()
    {
        listener = whisper_live_start(global.demo_model, new_rate(options(), sound.rate), method(self, heard));
        sound.start();
    };
    static new_rate = function(_o, _rate)
    {
        _o.sample_rate = _rate;
        return _o;
    };

    static update = function()
    {
        if (sound.playing && sound.feed(listener)) whisper_live_finish(listener);
        if (hold && down && !mouse_check_button(mb_left))
        {
            down = false;
            close();
        }
        if (global.autotest && shot == 0 && sound.is_ready() && global.demo_voice_model)
        {
            shot = 1;
            play();
        }
        if (shot == 1 && array_length(lines) > 0)
        {
            demo_screenshot("talking");
            shot = 2;
        }
        else if (shot > 0 && shot < 12 && ended) shot = max(shot, 2) + 1;     // some frames, so that the picture has the last text
        else if (shot == 12)
        {
            shot = 13;
            demo_log("talk: " + string(lines));
            check("Talk page heard the recording", array_length(lines) > 0 && check_errors("We walked through the forest for two days. At night we heard wolves, and in the morning the river was frozen.", string_join_ext(" ", lines)) <= 6, lines);
            demo_screenshot("talk");
            demo_next();
        }
    };
    static draw = function(_x, _y, _w, _h)
    {
        var _wide = _w > _h, _side = _wide ? 380 : _w, _top = _y, _on = microphone != undefined && microphone.is_recording();
        // the buttons: at the left of a wide screen, above on a tall one
        var _half = (_side - 12) / 2;
        if (demo_button(_x, _y, _half, 66, languages[language][1])) language = (language + 1) mod array_length(languages);
        if (demo_button(_x + _half + 12, _y, _half, 66, "To English", translate)) translate = !translate;
        _y += 78;
        if (demo_button(_x, _y, _half, 66, hold ? "Hold to talk" : "Hands free") && !_on) hold = !hold;
        if (demo_button(_x + _half + 12, _y, _half, 66, "A recording", sound.playing) && !_on && !sound.playing) play();
        _y += 78;
        if (demo_button(_x, _y, _side, 130, _on ? "Listening" : "TALK", _on, fnt_whisper_big))
        {
            if (_on) close();
            else if (whisper_model_is_ready(global.demo_model))
            {
                down = hold;
                open();
            }
        }
        _y += 142;
        demo_bar(_x, _y, _side, 18, level, partial != "" ? #4CD07D : #5B6577);
        _y += 30;
        _y = demo_text(_x, _y, _side, message, c_ltgray);
        if (_wide)
        {
            _x += _side + 30;
            _y = _top;
            _w -= _side + 30;
        }
        for (var _i = 0; _i < array_length(lines); _i++) _y = demo_text(_x, _y, _w, lines[_i]);
        if (partial != "") demo_text(_x, _y, _w, partial, #F2C14E);
    };
    static destroy = function()
    {
        sound.stop();
        if (microphone != undefined) microphone.cancel();
        if (whisper_live_is_active(listener)) whisper_live_stop(listener);
        global.microphone = undefined;
    };
}

// ---- Game: a knight who does what the player says ---------------------------------------------------------------------------

function GamePage() constructor
{
    // what can be said, and what the knight does
    static commands = ["turn left", "turn right", "jump", "attack", "open the door", "cast a fire spell", "go back"];
    place = 1;          // 0 the torch, 1 the middle, 2 the door
    knight = new Knight();
    won = false;
    said = "";
    took = 0;           // how long the model needed for the last words, in ms
    scores = [];
    best = -1;
    message = "Three tasks: light the torch at the left, beat the slime, open the door at the right.";
    microphone = undefined;
    listener = -1;
    down = false;
    level = 0;
    levels = array_create(64, 0);
    // the recordings play the game in the autotest and in the film
    bot = ["turn_left", "cast_a_fire_spell", "go_back", "attack", "turn_right", "jump", "open_the_door"];
    bot_sounds = [];
    bot_at = 0;
    bot_wait = 0;
    if (global.autotest || global.demo_show) for (var _i = 0; _i < array_length(bot); _i++) array_push(bot_sounds, new DemoSound(bot[_i]));
    ended = 0;
    picture = 0;        // of the film
    keep = false;
    pause = 1.6;
    diary = "";

    static obey = function(_command)
    {
        var _lit = knight.burns || (knight.casting > 0 && place == 0), _slime = knight.slime > 0.5 && !knight.hit;
        switch (_command)
        {
            case 0: place = 0; knight.go(0, -1); break;
            case 1: place = 2; knight.go(2, 1); break;
            case 6: place = 1; knight.go(1, 1); break;
            case 2: knight.hop(); break;
            case 3:
                knight.strike();
                if (place == 1 && _slime) message = "The slime is gone!";
                break;
            case 5:
                knight.magic();
                if (place == 0) message = "The torch burns!";
                break;
            case 4:
                if (place != 2) message = "The door is at the right.";
                else if (!_lit || _slime) message = "The door stays shut: " + (_lit ? "the slime holds it" : "it is too dark to see the lock") + ".";
                else { won = true; knight.open_door(); message = "The door opens. Well said!"; }
                break;
        }
    };
    static heard = function(_e)
    {
        if (_e.kind == WhisperEvent.Level) level = _e.level;
        if (_e.kind == WhisperEvent.Stopped) bot_wait = 0.6;
        if (_e.kind != WhisperEvent.Final) return;
        var _r = _e.result;
        said = _r.text;
        took = _r.process_ms;
        scores = _r.phrase_scores;
        // above 0.5 it is sure, below 0.2 it was something else. Between them a game can ask again
        best = _r.phrase_score >= 0.25 ? _r.phrase : -1;
        if (best >= 0) obey(best);
        else message = "The knight doesn't understand.";
        if (global.autotest) check("Game page: " + bot[bot_at], _r.phrase >= 0 && commands[_r.phrase] == string_replace_all(bot[bot_at], "_", " "), _r.text + " " + string(_r.phrase_scores));
    };
    static options = function(_rate)
    {
        var _o = new WhisperLiveOptions();
        _o.sample_rate = _rate;
        _o.report_level = true;
        _o.partial_ms = 0;              // only whole commands
        _o.silence_ms = 400;            // short: the knight acts at once
        _o.transcribe = new WhisperOptions();
        _o.transcribe.language = "en";
        _o.transcribe.phrases = commands;
        _o.transcribe.vad = global.demo_voice_model ? WhisperVad.Silero : WhisperVad.Energy;
        return _o;
    };
    static listens = function() { return (microphone != undefined && microphone.is_recording()) || (bot_at < array_length(bot_sounds) && bot_sounds[bot_at].playing); };
    static update = function()
    {
        if (global.demo_show) { film(); return; }
        var _t = min(delta_time / 1000000, 0.1);
        knight.update(_t, listens());
        knight.heard_sounds = [];
        remember(_t);
        if (down && !mouse_check_button(mb_left))
        {
            down = false;
            if (microphone != undefined) microphone.stop();
        }
        if (!global.autotest || ended == 2) return;
        bot_wait -= _t;
        var _s = bot_sounds[min(bot_at, array_length(bot) - 1)];
        if (_s.playing)
        {
            if (_s.feed(listener)) whisper_live_finish(listener);
            return;
        }
        if (listener >= 0 && whisper_live_is_active(listener)) return;
        if (listener >= 0 && (bot_wait > 0 || !knight.still())) return;
        if (listener >= 0)
        {
            listener = -1;
            bot_at++;
            if (bot_at == 2) { check("Game page: the torch burns", knight.burns); demo_screenshot("game"); }
            if (bot_at == 4) check("Game page: the slime is gone", knight.slime < 0.1);
            if (bot_at < array_length(bot)) return;
            ended = 1;
        }
        if (ended == 1)
        {
            ended = 2;
            check("Game page: the door is open", won && knight.door > 0.9, message);
            surface_getpixel(knight.canvas, 5, 5);          // first what the graphics card still has to do
            var _t0 = get_timer();
            repeat (5) knight.draw_canvas(knight.wide);
            surface_getpixel(knight.canvas, 5, 5);
            demo_log("the dungeon: " + string((get_timer() - _t0) / 5000) + " ms a picture, " + string(knight.wide) + " wide");
            demo_screenshot("game_won");
            demo_next();
            return;
        }
        if (!_s.is_ready()) return;
        listener = whisper_live_start(global.demo_model, options(_s.rate), method(self, heard));
        _s.start();
    };
    static remember = function(_t)
    {
        array_delete(levels, 0, 1);
        array_push(levels, listens() ? level : 0);
    };
    /// The film: GMWHISPER_SHOW=1 writes 30 pictures a second to the folder show, and when which sound began to show/sounds.txt. While the model
    /// thinks no picture is made (the page says how long that took)
    static film = function()
    {
        keep = false;
        if (!whisper_model_is_ready(global.demo_model) || !global.demo_voice_model) return;
        var _s = bot_sounds[min(bot_at, array_length(bot) - 1)];
        if (!_s.is_ready() || (listener >= 0 && !_s.playing && whisper_live_is_active(listener))) return;
        var _t = 1 / 30;
        knight.update(_t, _s.playing);
        remember(_t);
        for (var _i = 0; _i < array_length(knight.heard_sounds); _i++) diary += string(picture) + " " + knight.heard_sounds[_i] + "\n";
        knight.heard_sounds = [];
        keep = true;
        if (_s.playing) { if (_s.feed(listener, _t)) whisper_live_finish(listener); return; }
        if (!knight.still()) { pause = 0.7; return; }
        pause -= _t;
        if (pause > 0) return;
        if (listener >= 0)
        {
            listener = -1;
            bot_at++;
            pause = bot_at < array_length(bot) ? 0 : 2.2;
            return;
        }
        if (bot_at >= array_length(bot))
        {
            var _f = file_text_open_write("show/sounds.txt");
            file_text_write_string(_f, diary);
            file_text_close(_f);
            keep = false;
            game_end();
            return;
        }
        listener = whisper_live_start(global.demo_model, options(_s.rate), method(self, heard));
        said = "";
        best = -1;
        scores = [];
        diary += string(picture + 1) + " " + bot[bot_at] + "\n";
        _s.start(false);
    };
    static draw = function(_x, _y, _w, _h)
    {
        var _film = global.demo_show, _full_y = _film ? 0 : 82, _wide = global.gui_w > global.gui_h, _on = microphone != undefined && microphone.is_recording();
        var _low = _wide ? 176 : 420;                   // the panel below
        knight.draw(0, _full_y, global.gui_w, global.gui_h - _full_y - (_wide ? 0 : _low));
        draw_set_colour(c_black);
        draw_set_alpha(0.55);
        demo_box(0, global.gui_h - _low, global.gui_w, global.gui_h);
        if (!_film) demo_box(0, _y - 8, global.gui_w, _y + (_wide ? 40 : 76));
        draw_set_alpha(1);
        if (!_film) demo_text(_x, _y, _w, message, won ? #4CD07D : c_white);
        _x = 24;
        _w = global.gui_w - 48;
        _y = global.gui_h - _low + 16;
        // the voice
        var _side = _wide ? 330 : _w, _talks = listens();
        if (!_film && demo_button(_x, _y, _side, 62, _on ? "Listening" : "HOLD + SPEAK", _on) && !_on)
        {
            microphone = new WhisperMicrophone(global.demo_model, options(16000), method(self, heard));
            global.microphone = microphone;
            down = microphone.start();
            if (!down) message = microphone.problem;
        }
        var _vy = _film ? _y + 46 : _y + 92, _tall = _film ? 44 : 24, _n = array_length(levels);
        for (var _i = 0; _i < _n; _i++)
        {
            var _k = max(1.5, power(levels[_i], 0.6) * _tall * 1.6);
            draw_set_colour(_talks ? #7FD4FF : #55606F);
            demo_box(_x + _i * _side / _n, _vy - _k, _x + (_i + 0.55) * _side / _n, _vy + _k);
        }
        draw_set_colour(c_white);
        // what was heard: in a film it is large
        var _words = _talks ? "..." : (said == "" ? "" : "\"" + string_trim(said) + "\"");
        if (_film)
        {
            draw_set_halign(fa_center);
            draw_set_colour(c_ltgray);
            draw_text_transformed(_x + _side / 2, _y + 104, _talks ? "listening" : (said == "" ? "" : "understood in " + string_format(took / 1000, 1, 2) + " s, offline"), 0.8, 0.8, 0);
            draw_set_halign(fa_left);
            draw_set_font(fnt_whisper_big);
            draw_set_colour(best >= 0 ? #7CE8A0 : c_white);
            draw_text(_x + _side + 40, _y - 8, _words);
            draw_set_font(fnt_whisper);
            draw_set_colour(c_white);
        }
        else demo_text(_wide ? _x + _side + 40 : _x, _wide ? _y - 4 : _y + 124, _wide ? _w - _side - 40 : _w, "Heard: " + _words, c_ltgray);
        // what can be said, and how well each fitted
        var _px = _wide ? _x + _side + 40 : _x, _pw = _wide ? _w - _side - 40 : _w, _per = _wide ? 4 : 2, _top = _wide ? _y + 54 : _y + 176, _step = _wide ? 50 : 54;
        for (var _i = 0; _i < array_length(commands); _i++)
        {
            var _cw = _pw / _per, _cx = _px + (_i mod _per) * _cw, _cy = _top + (_i div _per) * _step, _good = _i == best && !_talks;
            draw_set_colour(_good ? #1F7A45 : #252A34);
            draw_roundrect_ext(_cx, _cy, _cx + _cw - 12, _cy + 42, 14, 14, false);
            if (_i < array_length(scores) && !_talks) demo_bar(_cx + 12, _cy + 35, _cw - 36, 4, scores[_i], #4CD07D);
            draw_set_colour(_good ? c_white : #B8C0CE);
            draw_text_transformed(_cx + 14, _cy + 3, commands[_i], 0.86, 0.86, 0);
        }
        draw_set_colour(c_white);
        if (_film && keep)
        {
            screen_save("show/" + string_replace_all(string_format(picture, 4, 0), " ", "0") + ".png");
            picture++;
        }
    };
    static destroy = function()
    {
        if (microphone != undefined) microphone.cancel();
        if (whisper_live_is_active(listener)) whisper_live_stop(listener);
        for (var _i = 0; _i < array_length(bot_sounds); _i++) bot_sounds[_i].stop();
        global.microphone = undefined;
        knight.destroy();
    };
}

// ---- File: a recording as text, word by word --------------------------------------------------------------------------------

function FilePage() constructor
{
    static names = ["jfk", "en_joe", "es_davefx"];
    static titles = ["Kennedy, 1961", "English", "Español"];
    sounds = [];
    for (var _i = 0; _i < array_length(names); _i++) array_push(sounds, new DemoSound(names[_i]));
    chosen = -1;
    translate = false;
    job = -1;
    progress = 0;
    result = undefined;
    message = "Choose a recording.";
    at = 0;
    auto = 0;

    static read = function(_i)
    {
        if (whisper_job_is_active(job)) whisper_job_cancel(job);
        for (var _k = 0; _k < array_length(sounds); _k++) sounds[_k].stop();
        chosen = _i;
        result = undefined;
        progress = 0;
        message = "";
        var _o = new WhisperOptions();
        _o.words = true;
        _o.translate = translate;
        job = whisper_transcribe_file(global.demo_model, "whisper/sounds/" + names[_i] + ".wav", _o, method(self, done));
        if (job < 0) message = whisper_last_error();
        else whisper_job_on_progress(job, method(self, function(_p) { if (_p.kind == WhisperProgress.Percent) progress = _p.progress; }));
    };
    static done = function(_r)
    {
        if (_r.job != job) return;
        if (_r.status != WhisperStatus.Ok)
        {
            message = _r.error_message;
            return;
        }
        result = _r;
        at = 0;
        sounds[chosen].start();
        message = "Language " + _r.language + " (" + string(round(_r.language_probability * 100)) + "%), " + string_format(_r.audio_seconds, 1, 1) + " s of sound read in " + string_format(_r.process_ms / 1000, 1, 2) + " s";
    };
    static update = function()
    {
        if (chosen >= 0 && result != undefined && sounds[chosen].playing)
        {
            sounds[chosen].feed(-1);
            at = sounds[chosen].time;
        }
        if (!global.autotest || auto == 3) return;
        if (auto == 0 && whisper_model_is_ready(global.demo_model)) { auto = 1; read(0); }
        if (auto == 1 && result != undefined && at > 2.6) { auto = 2; demo_screenshot("file"); translate = true; read(2); }
        if (auto == 2 && result != undefined && at > 1)
        {
            auto = 3;
            check("File page: Spanish was translated", result.language == "es" && string_pos("ighthouse", result.text) + string_pos("lamp", result.text) + string_pos("captain", string_lower(result.text)) > 0, result.text);
            demo_screenshot("file_translated");
            demo_next();
        }
    };
    static draw = function(_x, _y, _w, _h)
    {
        var _n = array_length(names) + 1, _b = (_w - 12 * (_n - 1)) / _n;
        for (var _i = 0; _i < _n - 1; _i++) if (demo_button(_x + _i * (_b + 12), _y, _b, 76, titles[_i], _i == chosen)) read(_i);
        if (demo_button(_x + (_n - 1) * (_b + 12), _y, _b, 76, "To English", translate))
        {
            translate = !translate;
            if (chosen >= 0) read(chosen);
        }
        _y += 92;
        if (whisper_job_is_active(job)) demo_bar(_x, _y, _w, 14, max(0.03, progress), #4CD07D);
        _y = demo_text(_x, _y + 24, _w, message, c_ltgray);
        if (result == undefined) return;
        // every word, and the one that is being said
        draw_set_font(fnt_whisper_big);
        var _cx = _x, _space = string_width(" ");
        for (var _i = 0; _i < array_length(result.segments); _i++)
        {
            var _words = result.segments[_i].words;
            for (var _k = 0; _k < array_length(_words); _k++)
            {
                var _word = _words[_k], _ww = string_width(_word.text);
                if (_cx + _ww > _x + _w && _cx > _x) { _cx = _x; _y += 56; }
                draw_set_colour(sounds[chosen].playing && at >= _word.start && at < _word.finish ? #F2C14E : (_word.probability < 0.5 ? #8D97A8 : c_white));
                draw_text(_cx, _y, _word.text);
                _cx += _ww + _space;
            }
        }
        draw_set_colour(c_white);
        demo_text(_x, _y + 70, _w, "Grey words: the model was less sure.", c_gray);
    };
    static destroy = function()
    {
        for (var _k = 0; _k < array_length(sounds); _k++) sounds[_k].stop();
        if (whisper_job_is_active(job)) whisper_job_cancel(job);
    };
}

// ---- Test: the self-test ------------------------------------------------------------------------------------------------------

function TestPage() constructor
{
    checks = undefined;
    finished = false;
    static update = function()
    {
        if (checks == undefined)
        {
            if (!global.autotest) return;
            if (global.autotest_pages) { demo_next(); global.autotest = false; return; }
            checks = new WhisperChecks();
        }
        if (finished) return;
        checks.update();
        if (!checks.done) return;
        finished = true;
        if (global.autotest) { demo_screenshot("tests"); demo_next(); }
    };
    static draw = function(_x, _y, _w, _h)
    {
        if (checks == undefined)
        {
            _y = demo_text(_x, _y, _w, "Every function is tried with known recordings, broken files and calls in the wrong order, and the speed of this device is measured. It takes one to five minutes.", c_ltgray);
            if (demo_button(_x, _y + 10, 360, 90, "Start") && whisper_model_is_ready(global.demo_model)) checks = new WhisperChecks();
            return;
        }
        _y = demo_text(_x, _y, _w, (finished ? "Finished: " : "Step " + string(checks.step) + " of " + string(array_length(checks.steps)) + ": ") + string(global.demo_passed) + " passed, " + string(global.demo_failed) + " failed",
            global.demo_failed > 0 ? c_red : (finished ? #4CD07D : c_white));
        var _rows = max(1, floor((global.gui_h - _y - 10) / 34)), _n = array_length(global.demo_lines);
        for (var _i = max(0, _n - _rows); _i < _n; _i++)
        {
            var _l = global.demo_lines[_i];
            draw_set_colour(string_pos("FAIL", _l) == 1 ? c_red : c_ltgray);
            draw_text(_x, _y, string_copy(_l, 1, floor(_w / 13)));
            _y += 34;
        }
        draw_set_colour(c_white);
    };
    static destroy = function() { if (checks != undefined) checks.destroy(); };
}

/// Real phones only (the test builds for a person add the file whisper/phone_mic.txt): before the self-test, a person says two
/// things into the microphone. Nothing is recorded or kept: only the texts go into the log
function MicPage() constructor
{
    static prompts = [
        { say: "The knight lights the torch and opens the door.", command: -1 },
        { say: "Cast a fire spell", command: 5 }
    ];
    static commands = ["turn left", "turn right", "jump", "attack", "open the door", "cast a fire spell", "go back"];
    step = -1;          // -1 waits for the model and the microphone, then the prompts, then the end
    asked = false;
    allowed = false;
    waited = 0;         // seconds in the current state
    microphone = undefined;
    level = 0;
    loudest = 0;
    likeliest = 0;      // the voice model's highest "this is speech" so far
    granted = -1;       // seconds since the microphone was allowed: Android gives pure silence to a microphone opened at once
    reopened = 0;
    partial = "";
    heard = "";
    best = "";
    best_wrong = 999;
    passed = false;
    sounded = 0;
    message = "Loading the model...";
    finished = false;
    ended = false;

    static listen = function()
    {
        var _o = new WhisperLiveOptions();
        _o.report_level = true;
        _o.partial_ms = 700;
        _o.transcribe = new WhisperOptions();
        _o.transcribe.language = "en";
        _o.transcribe.vad = WhisperVad.Silero;
        if (prompts[step].command >= 0) _o.transcribe.phrases = commands;
        heard = "";
        best = "";
        best_wrong = 999;
        passed = false;
        sounded = 0;
        partial = "";
        ended = false;
        waited = 0;
        loudest = 0;
        microphone = new WhisperMicrophone(global.demo_model, _o, method(self, on_event));
        global.microphone = microphone;
        if (!microphone.start())
        {
            check("the microphone starts", false, microphone.problem);
            finish();
            return;
        }
        message = "Listening...";
        demo_log("mic: say \"" + prompts[step].say + "\"");
    };
    static on_event = function(_e)
    {
        if (microphone == undefined || _e.listener != microphone.listener) return;     // an older listener's last event
        if (_e.kind != WhisperEvent.Level) demo_log("mic event " + string(_e.kind) + (_e.kind == WhisperEvent.Stopped ? ", status " + string(_e.result.status) + " " + string(_e.result.error_message) : "") + (_e.kind == WhisperEvent.Partial ? ": " + _e.text : ""));
        switch (_e.kind)
        {
            case WhisperEvent.Level: level = _e.level; loudest = max(loudest, _e.level); likeliest = max(likeliest, _e.speech_probability); break;
            case WhisperEvent.Partial: partial = _e.text; break;
            case WhisperEvent.Final:
                partial = "";
                if (_e.text == "") break;
                heard = string_trim(heard + " " + _e.text);
                // each utterance is judged on its own: the best one counts, as a game reacts to one utterance
                var _p = prompts[step], _wrong = check_errors(_p.say, _e.text);
                if (_p.command < 0) passed = passed || _wrong <= 3;
                else passed = passed || (_e.result.phrase == _p.command && _e.result.phrase_score > 0.5);   // the guide's rule for commands
                if (_wrong < best_wrong) { best_wrong = _wrong; best = _e.text; }
                demo_log("mic heard: " + _e.text + " (" + string(_wrong) + " words wrong" + (_p.command >= 0 ? ", phrase " + string(_e.result.phrase) + " score " + string_format(_e.result.phrase_score, 1, 2) : "") + ", " + string_format(_e.result.audio_seconds, 1, 1) + " s of speech, read in " + string_format(_e.result.process_ms / 1000, 1, 2) + " s)");
                break;
            case WhisperEvent.Stopped: ended = true; break;
        }
    };
    static judge = function()
    {
        var _p = prompts[step];
        demo_log("mic result: best \"" + best + "\", " + string(best_wrong) + " of " + string(array_length(check_words(_p.say))) + " words wrong; all: \"" + heard + "\"");
        if (_p.command < 0) check("a person's sentence through the microphone (one utterance, at most 3 of 9 words wrong)", passed, heard);
        else check("a person's command through the microphone (phrase found with a score over 0.5)", passed, heard);
    };
    static finish = function()
    {
        if (finished) return;
        finished = true;
        if (microphone != undefined) microphone.cancel();
        global.microphone = undefined;
        demo_log("mic: loudest level " + string_format(loudest, 1, 3));
        global.demo_go = 0;     // then the self-test, as always
    };
    static update = function()
    {
        if (finished) return;
        waited += delta_time / 1000000;
        if (step == -1)
        {
            if (!whisper_model_is_ready(global.demo_model) || !global.demo_voice_model) return;
            if (os_type == os_android && os_check_permission("android.permission.RECORD_AUDIO") != os_permission_granted)
            {
                if (!asked)
                {
                    asked = true;
                    waited = 0;
                    message = "Please allow the microphone.";
                    demo_log("mic: asking for the microphone");
                    os_request_permission("android.permission.RECORD_AUDIO");
                }
                if (waited < 120) return;
                check("the person allowed the microphone", false, "not allowed after 2 minutes, or \"Don't allow\"");
                finish();
                return;
            }
            if (granted < 0)
            {
                check("the person allowed the microphone", true);
                granted = 0;
            }
            granted += delta_time / 1000000;
            if (granted < 2) return;
            step = 0;
            listen();
            return;
        }
        // the next prompt once the text is long enough, after 60 s, or when the person stopped talking for a while
        // Android: a microphone opened while the app comes back from the permission question stays silent. Open it again
        // iOS: a recording started before the player answered its question stays silent even after "Allow": open it again every 5 s
        var _again = os_type == os_android ? (waited > 1.5 && reopened < 3) : (os_type == os_ios && waited > 5 && reopened < 12);
        if (microphone != undefined && microphone.is_recording() && heard == "" && loudest <= 0 && _again)
        {
            reopened++;
            demo_log("mic: pure silence, opening the microphone again (" + string(reopened) + ")");
            microphone.cancel();
            listen();
            return;
        }
        if (floor(waited / 5) != floor((waited - delta_time / 1000000) / 5) || (waited >= 1 && waited - delta_time / 1000000 < 1))
        {
            var _about = audio_get_recorder_count() > 0 ? audio_get_recorder_info(0) : -1;
            demo_log("mic " + string(floor(waited)) + " s: " + string(global.mic_events) + " recording events, " + string(global.mic_bytes) + " bytes, sound level now " + string_format(level, 1, 2) + ", loudest " + string_format(loudest, 1, 2) + " (0.2 = -50 dB, 1 = -10 dB), speech up to " + string_format(likeliest, 1, 2)
                + (_about >= 0 ? ", recorder " + string(_about[? "name"]) + " " + string(_about[? "sample_rate"]) + " Hz" : ", no recorder"));
            if (_about >= 0) ds_map_destroy(_about);
        }
        if (os_type == os_ios && loudest <= 0 && waited < 120) sounded = waited;     // iOS: the 60 s start when sound comes (after "Allow")
        if (microphone != undefined && microphone.is_recording() && (passed || waited - sounded > 60)) microphone.stop();
        if (!ended) return;
        if (loudest <= 0) demo_log("mic: no sound came in (on an iPhone: was the microphone allowed?)");
        judge();
        step++;
        if (step >= array_length(prompts)) finish();
        else listen();
    };
    static draw = function(_x, _y, _w, _h)
    {
        demo_text(_x, _y, _w, "Microphone test for a person", c_ltgray);
        _y += 50;
        if (step >= 0 && step < array_length(prompts))
        {
            _y = demo_text(_x, _y, _w, "Say out loud:", c_ltgray);
            _y = demo_text(_x, _y, _w, prompts[step].say, c_white, fnt_whisper_big) + 10;
            demo_bar(_x, _y, min(_w, 600), 22, level * 4, partial != "" ? #4CD07D : #5B6577);
            _y += 40;
            _y = demo_text(_x, _y, _w, message + "  " + string(max(0, 60 - floor(waited - sounded))) + " s", c_ltgray);
            if (heard != "") _y = demo_text(_x, _y, _w, heard);
            if (partial != "") demo_text(_x, _y, _w, partial, #F2C14E);
        }
        else demo_text(_x, _y, _w, message, c_yellow);
    };
    static destroy = function() { finish(); };
}
