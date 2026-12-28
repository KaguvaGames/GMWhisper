/// The demo: tabs at the top, one page (scr_whisper_pages) below. The model is loaded once, for all pages
global.demo_lines = [];
global.demo_passed = 0;
global.demo_failed = 0;
global.demo_fails = [];
global.demo_hold = 0;       // a browser is being photographed until then
global.demo_reading = [];
global.demo_go = -1;
global.window_w = 0;
global.window_h = 0;
global.gui_w = 1280;
global.gui_h = 720;
global.microphone = undefined;    // whose recording event it is
global.autotest = environment_get_variable("GMWHISPER_AUTOTEST") != "" || os_get_config() == "Autotest";    // phones have no environment variables
global.autotest_pages = environment_get_variable("GMWHISPER_AUTOTEST") == "pages";    // without the self-test
for (var _i = 0; _i <= parameter_count(); _i++)
{
    if (string_pos("autotest", parameter_string(_i)) > 0) global.autotest = true;
    if (string_pos("autotest=pages", parameter_string(_i)) > 0) global.autotest_pages = true;
}
global.demo_show = environment_get_variable("GMWHISPER_SHOW") != "";    // makes the film of the page "Game"
exception_unhandled_handler(function(_e)
{
    demo_log("GML ERROR " + string(_e[$ "longMessage"]) + " " + string(_e));
    demo_log("done RESULT=FAIL");
    return 0;
});
demo_log("GMWhisper " + whisper_get_version() + ", whisper.cpp " + whisper_get_library_version() + ", os_type " + string(os_type));
demo_screen();

model_error = "";
global.demo_model = whisper_model_load("whisper/models/ggml-tiny-q5_1.bin", undefined, function(_i)
{
    if (_i.ready) demo_log("model: " + _i.model_type + " " + _i.precision + ", " + string(_i.threads) + " threads, " + string(round(_i.load_ms)) + " ms");
    else model_error = _i.error_message;
});
global.demo_voice_model = false;
// the calls wait in a line: this one starts when the model is there
whisper_model_load_vad(global.demo_model, "whisper/models/ggml-silero-v6.2.0.bin", function(_i) { global.demo_voice_model = _i.ready; });

global.demo_pages = [
    { title: "Talk", make: function() { return new TalkPage(); } },
    { title: "Game", make: function() { return new GamePage(); } },
    { title: "File", make: function() { return new FilePage(); } },
    { title: "Test", make: function() { return new TestPage(); } }
];
// only the self-test, without the other pages: for slow browsers
global.demo_page = environment_get_variable("GMWHISPER_AUTOTEST") == "checks" ? 3 : 0;
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest=checks", parameter_string(_i)) > 0) global.demo_page = 3;
if (global.demo_show) global.demo_page = 1;
page = global.demo_pages[global.demo_page].make();
// a build for a real phone and a person (the test scripts add this file): silent, and the microphone first
global.autotest_mic = global.autotest && file_exists("whisper/phone_mic.txt");
global.mic_events = 0;
global.mic_bytes = 0;

if (global.autotest_mic)
{
    audio_master_gain(0);
    page.destroy();
    page = new MicPage();
}
page_time = 0;
