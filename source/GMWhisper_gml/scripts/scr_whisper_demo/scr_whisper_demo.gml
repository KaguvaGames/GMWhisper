// GMWhisper demo: files, sounds, screen helpers, the log and the autotest.

// ---- files and sounds -----------------------------------------------------------------------------------------------

/// Reads an included file: _callback(buffer), or -1 when it isn't there. At once, or in a browser when it has arrived. Delete the buffer
function demo_read(_path, _callback)
{
    if (os_browser == browser_not_a_browser)
    {
        _callback(file_exists(_path) ? buffer_load(_path) : -1);
        return;
    }
    var _b = buffer_create(1, buffer_grow, 1);
    array_push(global.demo_reading, { number: buffer_load_async(_b, _path, 0, -1), buffer: _b, callback: _callback });
}

/// obj_whisper_app's Save/Load event
function demo_read_event()
{
    for (var _i = 0; _i < array_length(global.demo_reading); _i++)
    {
        var _r = global.demo_reading[_i];
        if (_r.number != async_load[? "id"]) continue;
        array_delete(global.demo_reading, _i, 1);
        if (!async_load[? "status"])
        {
            buffer_delete(_r.buffer);
            _r.buffer = -1;
        }
        _r.callback(_r.buffer);
        return;
    }
}

/// One of the demo's recordings (16-bit mono): plays it, and gives it to a listener at the same pace, as a microphone would
function DemoSound(_name) constructor
{
    name = _name;
    rate = 0;
    samples = 0;
    pcm = -1;
    sound = -1;
    voice = -1;
    time = 0;
    sent = 0;
    playing = false;

    demo_read("whisper/sounds/" + _name + ".wav", method(self, function(_b)
    {
        if (_b < 0) return;
        rate = buffer_peek(_b, 24, buffer_u32);
        // The demo's own files: 44 bytes, then the samples. Not buffer_get_size(): in a browser a grow buffer is bigger than its file
        samples = min(buffer_peek(_b, 40, buffer_u32), buffer_get_size(_b) - 44) div 2;
        pcm = buffer_create(samples * 2, buffer_fixed, 2);
        buffer_copy(_b, 44, samples * 2, pcm, 0);
        buffer_set_used_size(pcm, samples * 2);
        buffer_delete(_b);
        if (os_browser == browser_not_a_browser) sound = audio_create_buffer_sound(pcm, buffer_s16, rate, 0, samples * 2, audio_mono);
        else
        {
            // 8-bit samples: GameMaker's HTML5 runner (2024.14) plays 16-bit ones moved down and cut off
            var _small = buffer_create(samples, buffer_fixed, 1);
            for (var _i = 0; _i < samples; _i++) buffer_write(_small, buffer_u8, 128 + round(buffer_peek(pcm, _i * 2, buffer_s16) / 258.1));
            sound = audio_create_buffer_sound(_small, buffer_u8, rate, 0, samples, audio_mono);
        }
    }));

    static is_ready = function() { return pcm >= 0; };
    static seconds = function() { return samples / max(1, rate); };
    static start = function(_loud = true)
    {
        stop();
        if (sound >= 0 && _loud) voice = audio_play_sound(sound, 10, false);
        time = 0;
        sent = 0;
        playing = pcm >= 0;
    };
    static stop = function()
    {
        if (voice >= 0) audio_stop_sound(voice);
        voice = -1;
        playing = false;
    };
    /// Every frame: gives the listener what was heard since the last one. True when all of it was sent
    static feed = function(_listener, _seconds = min(delta_time / 1000000, 0.1))
    {
        if (!playing) return true;
        time += _seconds;
        var _to = min(floor(time * rate), samples);
        if (_to > sent && _listener >= 0) whisper_live_feed(_listener, pcm, sent * 2, (_to - sent) * 2);
        sent = _to;
        if (sent >= samples) playing = false;
        return !playing;
    };
}

// ---- the screen: it has the shape of the window, and is 720 units wide or high, so letters are readable on a phone --------

function demo_screen()
{
    var _w = os_browser == browser_not_a_browser ? window_get_width() : browser_width, _h = os_browser == browser_not_a_browser ? window_get_height() : browser_height;
    if (_w < 8 || _h < 8) return;
    if (os_browser != browser_not_a_browser && (window_get_width() != _w || window_get_height() != _h)) window_set_size(_w, _h);
    var _scale = min(_w, _h) / 720;
    global.gui_w = round(_w / _scale);
    global.gui_h = round(_h / _scale);
    if (_w == global.window_w && _h == global.window_h) return;
    global.window_w = _w;
    global.window_h = _h;
    surface_resize(application_surface, _w, _h);
    display_set_gui_size(global.gui_w, global.gui_h);
}

/// Text in a column of _w units. Returns where the next line starts
function demo_text(_x, _y, _w, _str, _col = c_white, _font = fnt_whisper)
{
    draw_set_font(_font);
    var _line = _font == fnt_whisper ? 34 : 54;
    draw_set_colour(_col);
    draw_text_ext(_x, _y, _str, _line, _w);
    draw_set_colour(c_white);
    var _h = string_height_ext(_str, _line, _w);
    draw_set_font(fnt_whisper);
    return _y + max(_line, _h) + 6;
}

/// A button; true in the frame it is pressed
function demo_button(_x, _y, _w, _h, _label, _on = false, _font = fnt_whisper)
{
    var _over = point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? #2F6FD0 : #30353F);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 16, 16, false);
    draw_set_font(_font);
    draw_set_colour(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text_ext(_x + _w / 2, _y + _h / 2, _label, 30, _w - 12);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(fnt_whisper);
    return _over && mouse_check_button_pressed(mb_left) && !global.autotest;
}

function demo_bar(_x, _y, _w, _h, _value, _col)
{
    draw_set_colour(#30353F);
    demo_box(_x, _y, _x + _w, _y + _h);
    draw_set_colour(_col);
    if (_value > 0) demo_box(_x, _y, _x + _w * clamp(_value, 0, 1), _y + _h);
    draw_set_colour(c_white);
}

// ---- the log and the autotest -----------------------------------------------------------------------------------------

function demo_log(_str)
{
    show_debug_message("GMWhisper " + _str);
    array_push(global.demo_lines, _str);
    if (os_browser != browser_not_a_browser) return;    // there the test script reads the console
    var _name = "gmwhisper_autotest_log.txt", _f = array_length(global.demo_lines) == 1 ? file_text_open_write(_name) : file_text_open_append(_name);
    if (_f < 0) return;
    file_text_write_string(_f, _str);
    file_text_writeln(_f);
    file_text_close(_f);
}

function demo_screenshot(_tag)
{
    // in a browser the test script takes the picture when it sees the line in the console
    if (os_browser == browser_not_a_browser) screen_save("gmwhisper_autotest_" + _tag + ".png");
    else global.demo_hold = current_time + 4000;
    demo_log("screenshot " + _tag);
}

function check(_name, _good, _detail = "")
{
    if (_good) global.demo_passed++;
    else global.demo_failed++;
    var _line = (_good ? "PASS " : "FAIL ") + _name + (_good || _detail == "" ? "" : ": " + string(_detail));
    demo_log(_line);
    if (!_good) array_push(global.demo_fails, _line);
    return _good;
}
function check_eq(_name, _got, _want) { return check(_name, _got == _want, "got " + string(_got) + ", want " + string(_want)); }

/// Autotest: the next page, or the end
function demo_next()
{
    var _n = global.demo_page + 1;
    if (_n < array_length(global.demo_pages))
    {
        global.demo_go = _n;
        return;
    }
    global.autotest = false;
    for (var _i = 0; _i < array_length(global.demo_fails); _i++) demo_log("again: " + global.demo_fails[_i]);    // phone logs lose early lines
    demo_log("done RESULT=" + (global.demo_failed == 0 ? "PASS" : "FAIL") + " passed=" + string(global.demo_passed) + " failed=" + string(global.demo_failed));
    if (os_browser == browser_not_a_browser) game_end();
}

/// A filled rectangle. Not draw_rectangle: in the iOS simulator, one that follows a circle is full of holes
function demo_box(_x1, _y1, _x2, _y2)
{
    var _y = (_y1 + _y2) / 2;
    if (_x2 > _x1 && _y2 > _y1) draw_line_width(_x1, _y, _x2, _y, _y2 - _y1);
}
