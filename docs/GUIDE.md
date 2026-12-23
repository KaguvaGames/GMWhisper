# GMWhisper: guide

Contents: [How it works](#how-it-works) · [Models](#models) · [A recording](#a-recording) · [Live, from a microphone](#live-from-a-microphone) ·
[Voice commands](#voice-commands) · [Silence and noise](#silence-and-noise) · [Options](#options) · [Answers](#answers) · [All functions](#all-functions) ·
[HTML5](#html5) · [When something goes wrong](#when-something-goes-wrong)

## How it works

Load a model, give it sound, get text in a callback. Nothing here stops the game: every model works on a thread of its own (in a browser, in a
worker of its own). Callbacks run in the game's thread, between two frames, so they may do anything.

Models, jobs and listeners are numbers greater than 0. A function that makes one returns the number, or a negative `WhisperStatus`. The others return
a `WhisperStatus`, 0 (`Ok`) when all is well. `whisper_last_error()` says in words what was wrong.

Every job gets its callback **exactly once**: with the text, with an error, or with `Cancelled`. A call that was refused has no callback.

Jobs of one model run one after the other. Two models work at the same time, and share the processor.

## Models

A model is one `.bin` file in whisper.cpp's "ggml" format. Put it into the included files. [MODELS.md](MODELS.md) says which one to take and where to get it.

```gml
// Create
model = whisper_model_load("whisper/models/ggml-tiny-q5_1.bin", undefined, function(_info)
{
    if (!_info.ready) show_debug_message("no model: " + _info.error_message);
});

// Clean Up
whisper_model_free(model);
```

- You can start jobs and listeners at once. They wait for the model.
- A path is an included file or a full path. For a file that your game saved or downloaded, write `game_save_id + "model.bin"`.
- `whisper_model_load_buffer` takes a buffer instead, for a model that was packed or encrypted. It copies the bytes: delete the buffer right after.
- `WhisperModelOptions`:

| Field | Default | |
|---|---|---|
| `device` | `WhisperDevice.Processor` | `WhisperDevice.Graphics` uses Metal on iPhones, iPads and Macs with Apple chips. Elsewhere the processor does the work, and `fallback_reason` says why |
| `threads` | half of the cores, 1 to 4 | More than the fast cores of a phone makes it slower |
| `exact_word_times` | false | Word times from the model's attention. Better, a little slower, more memory |

`whisper_model_get_info(model)` gives a `WhisperModelInfo`: `ready`, `status`, `error_message`, `model_type` ("tiny"...), `multilingual`, `precision`,
`vocabulary`, `memory_bytes`, `device`, `device_name`, `fallback_reason`, `threads`, `load_ms`, `has_vad`.

## A recording

```gml
var _options = new WhisperOptions();
_options.language = "en";
_options.words = true;
job = whisper_transcribe_file(model, "speech.wav", _options, function(_r)
{
    if (_r.status != WhisperStatus.Ok) { show_debug_message(_r.error_message); return; }
    show_debug_message(_r.text);
    for (var _i = 0; _i < array_length(_r.segments); _i++)
    {
        var _s = _r.segments[_i];
        show_debug_message(string(_s.start) + " to " + string(_s.finish) + ": " + _s.text);
    }
});
```

From a buffer: `whisper_transcribe_buffer(model, buffer, offset, size in bytes, sample_rate, channels, WhisperFormat.S16, options, callback)`. Any
sample rate from 8000 to 192000 and 1 to 8 channels are turned into what Whisper wants. The buffer can be changed or deleted right after the call.

`.wav` files may have 8, 16, 24 or 32 bits or float numbers. For `.ogg` or `.mp3`, get the numbers into a buffer first.

A long recording: `whisper_job_on_progress(job, callback)` right after the start. The callback gets a `WhisperProgressInfo` with `kind`
`WhisperProgress.Percent` (`progress` from 0 to 1) or `WhisperProgress.Segment` (`segment`, a finished piece).

Subtitles: `whisper_result_to_srt(result)` makes the text of an `.srt` file. `max_letters` in the options keeps the lines short.

## Live, from a microphone

A listener gets pieces of sound and answers with events. With **GameMaker's own recording** (also in browsers), `WhisperMicrophone` does it all:

```gml
// Create
var _o = new WhisperLiveOptions();
_o.transcribe = new WhisperOptions();
_o.transcribe.language = "en";
mic = new WhisperMicrophone(model, _o, function(_e)
{
    if (_e.kind == WhisperEvent.Partial) subtitle = _e.text;      // so far; it can still change
    if (_e.kind == WhisperEvent.Final) say(_e.text);              // the finished sentence
});

// Step: press to talk
if (keyboard_check_pressed(ord("T")) && !mic.start()) show_debug_message(mic.problem);
if (keyboard_check_released(ord("T"))) mic.stop();

// Async - Audio Recording
mic.audio_event();
```

With **GMMicrophone**, which also removes echo and noise (Windows, Mac, Linux, Android, iOS):

```gml
// Create
var _o = new WhisperLiveOptions();
_o.sample_rate = 48000;                          // GMMicrophone gives 20 ms pieces: 48000 Hz, one channel, 16 bit
listener = whisper_live_start(model, _o, callback);
piece = buffer_create(1920, buffer_fixed, 2);
mic_start(-1);
mic_set_option(MIC_OPTION.PCM_TAP, 1);

// Step
for (var _k = 0; _k < 20; _k++)
{
    var _bytes = mic_pcm_next(piece, 0);
    if (_bytes <= 0) break;
    whisper_live_feed(listener, piece, 0, _bytes);
}
```

Any other sound works in the same way: `whisper_live_feed` takes pieces of any length.

| Event (`kind`) | When | What is filled |
|---|---|---|
| `SpeechStarted` | the player starts to speak | `utterance`, `start` |
| `Partial` | every `partial_ms` while they speak | `text` |
| `Final` | after `silence_ms` without speech, after `whisper_live_flush` or `whisper_live_finish` | `text`, `result` (a whole `WhisperResult`) |
| `Level` | ten times a second, only with `report_level` | `level`, `speech_probability` |
| `Stopped` | the last event | `result.status`, `result.error_message` |

- `whisper_live_flush(listener)`: the sentence ends now, and listening goes on.
- `whisper_live_finish(listener)`: the sentence ends, its `Final` comes, then `Stopped`.
- `whisper_live_stop(listener)`: ends at once, without a `Final`.
- `delay_seconds` is the sound that still waits. When it grows, the device is too slow for this model: take a smaller one, or a higher `partial_ms` (0 turns the texts in between off).

`WhisperLiveOptions`:

| Field | Default | |
|---|---|---|
| `sample_rate`, `channels`, `format` | 16000, 1, `WhisperFormat.S16` | the sound that you will feed |
| `silence_ms` | 600 | so much silence ends a sentence. Higher for people who think while they talk |
| `min_speech_ms` | 120 | shorter sounds don't count |
| `max_speech_seconds` | 20 | a longer sentence is cut into parts, 2 to 29 |
| `partial_ms` | 800 | time between two `Partial` events. 0: none |
| `report_level` | false | `Level` events, for a meter |
| `transcribe` | | a `WhisperOptions`. Its `vad` is how the listener finds speech: `Energy` when you don't say. With `None` everything counts until you flush or finish: right for press-to-talk |

Partial texts cost time: the sentence is read again each time. On a slow phone turn them off.

**Permission:** phones ask the player before they record. `WhisperMicrophone` asks on Android; on iOS the question comes by itself, with the sentence
the extension puts into the app (`NSMicrophoneUsageDescription`, Extension > iOS > Code Injection): **change it to fit your game**, the player reads it.
Without that sentence iOS closes the app as soon as it records. GMWhisper itself records nothing and sends nothing anywhere.

**Android, just after "Allow":** a microphone opened while the app is still coming back from the permission question gives pure silence (found on a
Pixel 9). `WhisperMicrophone.start()` returns false on the press that asks, so the player's next press opens it in time. If your game opens the microphone
by itself after "Allow", wait about 2 seconds, or open it again when the `Level` events stay at 0 for 1.5 seconds (the demo's microphone test does both).

**iOS, before "Allow":** the first recording asks the question, and gives pure silence until the player answers. A recording started before the answer
stays silent after "Allow" (iPhone 13): stop it and start again, for example when the `Level` events stay at 0 for 5 seconds.

## Voice commands

Give a list of phrases, and the answer says which one fits best:

```gml
var _o = new WhisperOptions();
_o.language = "en";
_o.phrases = ["open the door", "turn left", "cast a fire spell"];
whisper_transcribe_buffer(model, sound, 0, size, 16000, 1, WhisperFormat.S16, _o, function(_r)
{
    if (_r.phrase >= 0 && _r.phrase_score > 0.5) do_command(_r.phrase);
});
```

The model is asked how well it could have heard each phrase, so a command is found even when the free text has a wrong letter. `phrase_scores` has the
score of every phrase. Works live too: `result` of a `Final` event.

- Over **0.5**: sure. **0.25 to 0.5**: likely, ask the player again when it matters. Below: something else was said.
- **Two or three words are safer than one.** "Attack" alone is half a second of sound, and Whisper was made for sentences.
- Phrases that sound different are told apart better than "go left" and "go right".
- Say the language. Use a voice detection, so that noise is not matched to anything.
- At most 200 phrases of 100 letters. The time grows with their number.

`whisper_match_phrase(text, phrases)` compares letters only, and needs no model: for chat, or a text that you have already.

## Silence and noise

Whisper always writes something. Give it six seconds of fan noise, and it may answer "Thank you." A voice detection (`vad`) keeps such parts away from it:

| `vad` | How | In our tests |
|---|---|---|
| `WhisperVad.None` | everything is speech | invents text for silence, noise and music |
| `WhisperVad.Energy` | louder than the background. Costs nothing | quiet for silence, hiss, hum; music counts as speech |
| `WhisperVad.Silero` | a small neural network (0.9 MB) | quiet for all of them |

```gml
whisper_model_load_vad(model, "whisper/models/ggml-silero-v6.2.0.bin", function(_info) { });
```

Load it after the model, also while the model still loads. Then `vad = WhisperVad.Silero` works for its jobs and listeners.
`vad_threshold` (0 to 1, default 0.5): higher is stricter.

## Options

`WhisperOptions`, every field may be left out:

| Field | Default | |
|---|---|---|
| `language` | "auto" | "en", "es", or a name such as "spanish". Say it when you know it: short sentences are often taken for another language |
| `translate` | false | English text, whatever is spoken. Needs a multilingual model. Poor with tiny |
| `detect_only` | false | only finds the language: `language` and `language_probability` |
| `words` | false | fills `words` of every segment with times |
| `prompt` | "" | names and spellings that may come: "Zelgar, Mount Orim, the Order of Ash." A hint, not a rule |
| `phrases` | [] | voice commands |
| `vad`, `vad_threshold` | None, 0.5 | see above |
| `fast` | true | short sounds are read with a shorter window: several times faster, a little less exact. If the text then repeats itself, it is read again in full |
| `beam` | 1 | follow several texts at once: 5 is a little better and slower |
| `temperature` | 0 | higher: more variation, for jokes. 0 gives the same text every time |
| `retry` | true | reads again with more variation when the text looks wrong |
| `sounds` | false | keeps "[music]" and "(laughs)" |
| `max_letters` | 0 | longest segment, for subtitles |

## Answers

`WhisperResult`: `job`, `status`, `error_message`, `text`, `language`, `language_probability` (0 when you said the language), `speech` (false: nobody spoke),
`segments`, `phrase` (-1: none), `phrase_text`, `phrase_score`, `phrase_scores`, `audio_seconds`, `process_ms`.

`WhisperSegment`: `index`, `text`, `start`, `finish` (seconds), `probability`, `no_speech`, `words`. `WhisperWord`: `text`, `start`, `finish`, `probability`.

Word times are right to about 0.2 s; `exact_word_times` makes them better.

## All functions

| Function | |
|---|---|
| `whisper_get_version()` | version of GMWhisper |
| `whisper_get_library_version()` | version of whisper.cpp |
| `whisper_get_support()` | `Ok`, or `NotSupported` on a processor that is too old (see README) |
| `whisper_get_support_reason()` | why, in words |
| `whisper_last_error()` | what went wrong last |
| `whisper_get_languages()` | `.languages`, an array of `WhisperLanguage` (`code`, `name`): 100 |
| `whisper_get_stats()` | `WhisperStats`: `models`, `jobs`, `listeners` in use. For finding leaks |
| `whisper_shutdown()` | cancels and frees everything. GameMaker calls it at the end of the game |
| `whisper_model_load(path, options, callback)` | returns the model |
| `whisper_model_load_buffer(buffer, offset, size, options, callback)` | returns the model |
| `whisper_model_load_vad(model, path, callback)` | voice detection for a model |
| `whisper_model_load_vad_buffer(model, buffer, offset, size, callback)` | |
| `whisper_model_free(model)` | also while it works: its jobs get `Cancelled` |
| `whisper_model_get_info(model)` | `WhisperModelInfo` |
| `whisper_model_is_ready(model)` | |
| `whisper_transcribe_buffer(model, buffer, offset, size, sample_rate, channels, format, options, callback)` | returns the job |
| `whisper_transcribe_file(model, path, options, callback)` | returns the job |
| `whisper_job_on_progress(job, callback)` | right after the start |
| `whisper_job_cancel(job)` | its callback comes with `Cancelled`, mostly within a third of a second |
| `whisper_job_is_active(job)` | |
| `whisper_live_start(model, options, callback)` | returns the listener |
| `whisper_live_feed(listener, buffer, offset, size)` | |
| `whisper_live_flush(listener)`, `whisper_live_finish(listener)`, `whisper_live_stop(listener)` | see [Live](#live-from-a-microphone) |
| `whisper_live_is_active(listener)` | |
| `whisper_match_phrase(text, phrases)` | `WhisperMatch`: `index`, `phrase`, `score` |

In the script `GMWhisper_Tools`: `WhisperMicrophone(model, options, callback)` with `start(device)`, `stop()`, `cancel()`, `audio_event()`,
`is_recording()`, `problem`; and `whisper_result_to_srt(result)`.

For `options`, give `undefined` or a struct made with `new WhisperOptions()`, `new WhisperLiveOptions()` or `new WhisperModelOptions()`.

## HTML5

- The extension's own script is small. The speech engine (1.2 MB, about 0.4 MB packed) and the model are fetched when the first model is loaded.
  Include the four files in `whisper/web`.
- **Threads:** a page that is "cross-origin isolated" uses several processor cores. Your server must send these two headers; without them all
  works the same with one core, some times slower:

```
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: require-corp
```

- Game portals mostly don't send them. Use tiny there, and `partial_ms = 0`.
- The microphone works with `WhisperMicrophone` where the browser still has the old `navigator.getUserMedia`: Chrome and Edge do, Safari doesn't.
  The page must be served over https.
- A buffer filled by `buffer_load_async` is bigger than its file there: `buffer_get_size()` also counts the unused part of a `buffer_grow`. Give the sound's real
  size, for example from the header of the `.wav` file, or the rest is read as silence.
- `whisper_transcribe_file` fetches from the game's included files. For a file that the player picked, use `whisper_transcribe_buffer`.

## When something goes wrong

| Status | Meaning |
|---|---|
| `InvalidHandle` | not a model, job or listener, or it was freed |
| `InvalidArgument` | `whisper_last_error()` says which |
| `FileNotFound` | is it in the included files? For saved files, add `game_save_id` |
| `LoadFailed` | not a ggml Whisper model, or damaged. GGUF files of other programs are not Whisper models |
| `OutOfMemory` | take a smaller or quantized model |
| `NotSupported` | the processor is too old |
| `Cancelled` | by you, by freeing the model, or by `whisper_shutdown` |
| `BadAudio` | empty, or no `.wav` file that is known |
| `NoVoiceModel` | `WhisperVad.Silero` without `whisper_model_load_vad` |
| `Failed` | the engine stopped; the model may still work |
