// GMWhisper: helpers in GML. Part of the extension: copy this script together with GMWhisper_API.

/// The player's microphone with GameMaker's own recording functions, as live text.
///     mic = new WhisperMicrophone(model, options, function(_e) { if (_e.kind == WhisperEvent.Final) show_debug_message(_e.text); });
///     mic.start();          // when the player presses a button. False: look at mic.problem
///     mic.stop();           // the last words still come, then WhisperEvent.Stopped
///     mic.audio_event();    // in the Async - Audio Recording event of one object
/// _options is a WhisperLiveOptions or undefined. Its sample_rate, channels and format are filled in here.
/// @param {Real} _model
/// @param {Struct.WhisperLiveOptions} _options
/// @param {Function} _callback gets a WhisperLiveInfo
function WhisperMicrophone(_model, _options, _callback) constructor
{
    model = _model;
    options = _options ?? new WhisperLiveOptions();
    callback = _callback;
    recorder = -1;      // GameMaker's number of the recording channel
    listener = -1;
    problem = "";
    unanswered = false; // in a browser: stopped before the player answered the browser's question

    /// Is it recording?
    static is_recording = function() { return recorder >= 0; };

    /// @param {Real} _device 0 to audio_get_recorder_count() - 1
    static start = function(_device = 0)
    {
        if (recorder >= 0) return true;
        problem = "";
        if (audio_get_recorder_count() <= _device)
        {
            problem = "GameMaker finds no microphone here";
            return false;
        }
        if (os_type == os_android && os_check_permission("android.permission.RECORD_AUDIO") != os_permission_granted)
        {
            os_request_permission("android.permission.RECORD_AUDIO");
            problem = "allow the microphone, then try again";
            return false;
        }
        var _about = audio_get_recorder_info(_device);
        options.sample_rate = _about[? "sample_rate"] ?? 16000;
        options.channels = 1;
        options.format = WhisperFormat.S16;
        ds_map_destroy(_about);
        listener = whisper_live_start(model, options, callback);
        if (listener < 0)
        {
            problem = whisper_last_error();
            return false;
        }
        recorder = audio_start_recording(_device);
        unanswered = false;
        if (recorder >= 0) return true;
        whisper_live_stop(listener);
        problem = "the microphone did not start";
        return false;
    };

    /// Stops recording. What was said is still turned into text
    static stop = function()
    {
        if (recorder < 0) return;
        __close();
        whisper_live_finish(listener);
    };

    /// Stops recording and forgets what was said
    static cancel = function()
    {
        if (recorder >= 0) __close();
        if (whisper_live_is_active(listener)) whisper_live_stop(listener);
    };

    /// @ignore GameMaker's web runner throws an error when it is stopped before the player allowed the microphone
    static __close = function()
    {
        try { audio_stop_recording(recorder); }
        catch (_e) { unanswered = true; }
        recorder = -1;
    };

    /// Call it in the Async - Audio Recording event
    static audio_event = function()
    {
        if (unanswered)     // "allow" came too late: nobody wants the sound any more
        {
            unanswered = false;
            if (recorder < 0) audio_stop_recording(0);
        }
        if (recorder < 0 || async_load[? "channel_index"] != recorder) return;
        whisper_live_feed(listener, async_load[? "buffer_id"], 0, async_load[? "data_len"]);
    };
}

/// Subtitles of a result in the .srt format, for a video or an editor
/// @param {Struct.WhisperResult} _result
/// @returns {String}
function whisper_result_to_srt(_result)
{
    static _time = function(_seconds)
    {
        var _ms = round(_seconds * 1000), _two = function(_n) { return string_replace_all(string_format(_n, 2, 0), " ", "0"); };
        return _two(_ms div 3600000) + ":" + _two((_ms div 60000) mod 60) + ":" + _two((_ms div 1000) mod 60) + "," + string_replace_all(string_format(_ms mod 1000, 3, 0), " ", "0");
    };
    var _out = "";
    for (var _i = 0; _i < array_length(_result.segments); _i++)
    {
        var _s = _result.segments[_i];
        _out += string(_i + 1) + "\n" + _time(_s.start) + " --> " + _time(_s.finish) + "\n" + _s.text + "\n\n";
    }
    return _out;
}

/// @ignore GMWhisper_API writes its texts with this: in a browser, string_byte_length and buffer_write disagree about emoji
function __whisper_put_text(_buffer, _text)
{
    if (os_browser == browser_not_a_browser)
    {
        buffer_write(_buffer, buffer_u32, string_byte_length(_text));
        buffer_write(_buffer, buffer_string, _text);
        return;
    }
    var _start = buffer_tell(_buffer);
    buffer_write(_buffer, buffer_u32, 0);
    buffer_write(_buffer, buffer_string, _text);
    buffer_poke(_buffer, _start, buffer_u32, buffer_tell(_buffer) - _start - 5);
}
