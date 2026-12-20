"""Makes a test project with GMWhisper, GMStableDiffusion (which has another ggml inside) and GMPiper in one game:

    python tools/test_together.py <GMStableDiffusion repo> <GMPiper repo> <new project folder> <sdxs-512-q8.gguf, or "">

GMPiper says a sentence, GMWhisper reads it again and again, and GMStableDiffusion paints three pictures at the same time. The log has
the self-test's name, so the run scripts of tools/ work with the new project in the place of source/GMWhisper_gml. Without a picture
model, GMStableDiffusion only has to refuse a wrong one. Nothing in the repositories changes."""
import os, re, shutil, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ME = os.path.join(ROOT, "source", "GMWhisper_gml")
SD, PIPER, OUT, MODEL = os.path.join(sys.argv[1], "source", "GMStableDiffusion_gml"), os.path.join(sys.argv[2], "source", "GMPiper_gml"), sys.argv[3], sys.argv[4]
VOICE = "en_US-joe-medium"

CREATE = '''file_text_close(file_text_open_write("gmwhisper_autotest_log.txt"));
tell = function(_s)
{
    show_debug_message("TOGETHER " + _s);
    var _f = file_text_open_append("gmwhisper_autotest_log.txt");
    file_text_write_string(_f, _s);
    file_text_writeln(_f);
    file_text_close(_f);
};
has_model = @HAS@;
sentence = "The old lighthouse on the rocks needs three new lamps and some paint.";
heard = 0;
first = "";
right = 0;
pictures = 0;
painted = 0;
during = 0;         // texts that came while a picture was painted
rounds = 3;
stage = 0;
started = current_time;
sound = buffer_create(2, buffer_fixed, 1);
samples = 0;
tell("GMWhisper " + whisper_get_version() + " (whisper.cpp " + whisper_get_library_version() + "), GMStableDiffusion " + sd_get_version() + ", GMPiper " + piper_get_version());
painter = sd_model_load(has_model ? "sdxs-512-q8.gguf" : "whisper/models/ggml-tiny-q5_1.bin", undefined, function(_e)
{
    tell("painter: " + string(_e.success) + " " + _e.message);
    if (has_model) paint();
});
ear = whisper_model_load("whisper/models/ggml-tiny-q5_1.bin", undefined, function(_i) { tell("ear: " + string(_i.ready) + " " + _i.error_message); });
eye = -1;
if (os_type == os_macosx) { var _o = new WhisperModelOptions(); _o.device = WhisperDevice.Graphics; eye = whisper_model_load("whisper/models/ggml-tiny-q5_1.bin", _o, function(_i) { tell("ear on the graphics chip: " + string(_i.ready) + " " + _i.device_name + _i.error_message); }); }
paint = function()
{
    var _o = new SDImageOptions();
    _o.prompt = "a small red potion, game icon, plain white background";
    _o.steps = 1;
    _o.cfg_scale = 1;
    _o.width = 512;
    _o.height = 512;
    sd_generate(painter, _o, function(_r)
    {
        pictures++;
        if (_r.success) painted++;
        tell("picture " + string(_r.success) + " " + _r.message);
        if (_r.success && pictures == rounds)
        {
            var _s = sd_image_to_sprite(_r.images[0], false);
            sprite_save(_s, 0, "gmwhisper_autotest_picture.png");
            sprite_delete(_s);
        }
        sd_result_free(_r);
        if (pictures < rounds) paint();
    });
};
listen = function()
{
    var _o = new WhisperOptions();
    _o.language = "en";
    whisper_transcribe_buffer(eye >= 0 && heard % 2 == 1 ? eye : ear, sound, 0, samples * 2, 22050, 1, WhisperFormat.S16, _o, function(_r)
    {
        heard++;
        // Piper speaks a little differently every time, and tiny may hear "White House" for "lighthouse". What counts here: the same sound
        // gives the same text every time, whatever the other two do
        if (heard == 1) first = _r.text;
        if (_r.text == first && string_pos("three new lamps and some paint", _r.text) > 0) right++;
        else tell("wrong text: " + _r.text + _r.error_message);
        if (has_model && pictures < rounds) during++;
        if (heard == 1) tell("heard: " + _r.text);
        if (heard < 12 || (has_model && pictures < rounds)) listen();
    });
};
voice = piper_voice_load("piper/@VOICE@.onnx", undefined, function(_i) { tell("voice: " + string(_i.ready) + " " + _i.error_message); });
piper_speak(voice, sentence, undefined, function(_e)
{
    if (_e.event == PiperEventType.Audio) return;
    buffer_delete(sound);
    sound = piper_utterance_to_buffer(_e.utterance);
    samples = buffer_get_size(sound) div 2;
    tell("spoken: " + string(samples / 22050) + " s " + _e.error_message);
    piper_utterance_free(_e.utterance);
    listen();
});
'''
STEP = '''if (stage == 0 && ((heard >= 12 && (!has_model || pictures >= rounds)) || current_time - started > 600000))
{
    stage = 1;
    var _ok = heard >= 12 && right == heard && (!has_model || (painted == rounds && during > 0));
    tell(string(right) + " of " + string(heard) + " texts the same, " + string(during) + " while it painted, " + string(painted) + " of " + string(pictures) + " pictures");
    whisper_shutdown();
    sd_model_free(painter);
    piper_voice_free(voice);
    tell("done RESULT=" + (_ok ? "PASS" : "FAIL"));
    alarm[0] = 60;
}
'''


def entries(text, key):
    a = text.index('"%s":[' % key)
    a = text.index("\n", a) + 1
    return a, text.index("\n  ],", a) + 1


def add(yyp, source, key, want):
    t, other = open(yyp, encoding="utf-8").read(), open(source, encoding="utf-8").read()
    a, b = entries(other, key)
    lines = [l for l in other[a:b].splitlines(True) if re.search(want, l)]
    a, b = entries(t, key)
    open(yyp, "w", encoding="utf-8", newline="\n").write(t[:b] + "".join(lines) + t[b:])
    print(key, len(lines), "added")


def main():
    if os.path.exists(OUT):
        sys.exit(OUT + " exists")
    skip = shutil.ignore_patterns("out", "third_party", "_xcbuild*")
    shutil.copytree(ME, OUT, ignore=skip)
    for where, parts in ((SD, ["extensions/GMStableDiffusion", "scripts/GMStableDiffusion_API", "scripts/GMStableDiffusion_Tools"]),
                         (PIPER, ["extensions/GMPiper", "extensions/GMONNXRuntime", "scripts/GMPiper_API", "scripts/GMPiper_Tools", "scripts/GMPiper_web"])):
        for p in parts:
            if os.path.isdir(os.path.join(where, p)):
                shutil.copytree(os.path.join(where, p), os.path.join(OUT, p), ignore=skip)
    os.makedirs(os.path.join(OUT, "datafiles", "piper"))
    for n in (VOICE + ".onnx", VOICE + ".onnx.json"):
        shutil.copy(os.path.join(PIPER, "datafiles", "piper", n), os.path.join(OUT, "datafiles", "piper", n))
    yyp = os.path.join(OUT, "GMWhisper.yyp")
    add(yyp, os.path.join(SD, "GMStableDiffusion.yyp"), "resources", r'"name":"GMStableDiffusion')
    add(yyp, os.path.join(SD, "GMStableDiffusion.yyp"), "Folders", r'"folders/GMStableDiffusion\.yy"')
    add(yyp, os.path.join(PIPER, "GMPiper.yyp"), "resources", r'"name":"(GMPiper|GMONNXRuntime)')
    add(yyp, os.path.join(PIPER, "GMPiper.yyp"), "Folders", r'"folders/GMPiper\.yy"')
    add(yyp, os.path.join(PIPER, "GMPiper.yyp"), "IncludedFiles", VOICE)
    if MODEL:
        shutil.copy(MODEL, os.path.join(OUT, "datafiles", "sdxs-512-q8.gguf"))
        t = open(yyp, encoding="utf-8").read()
        a, b = entries(t, "IncludedFiles")
        line = re.sub(r'ggml-tiny-q5_1\.bin', 'sdxs-512-q8.gguf', next(l for l in t[a:b].splitlines(True) if "ggml-tiny-q5_1.bin" in l)).replace("datafiles/whisper/models", "datafiles")
        open(yyp, "w", encoding="utf-8", newline="\n").write(t[:b] + line + t[b:])
    app = os.path.join(OUT, "objects", "obj_whisper_app")
    write = lambda n, s: open(os.path.join(app, n), "w", encoding="utf-8", newline="\n").write(s)
    write("Create_0.gml", CREATE.replace("@HAS@", "true" if MODEL else "false").replace("@VOICE@", VOICE))
    write("Step_0.gml", STEP.replace("alarm[0] = 60;", "game_end();"))
    write("Draw_64.gml", 'draw_text(20, 20, string(heard) + " texts, " + string(pictures) + " pictures");\n')
    for n in ("Other_72.gml", "Other_73.gml", "CleanUp_0.gml"):
        if os.path.exists(os.path.join(app, n)):
            write(n, "")


main()
