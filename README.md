# GMWhisper

Speech to text in GameMaker, on the player's own device. GMWhisper runs OpenAI's Whisper models with
[whisper.cpp](https://github.com/ggml-org/whisper.cpp): no internet, no server, no account, no cost per word. Every function starts with `whisper_`.

- **Recordings to text:** a `.wav` file or a buffer, any sample rate, with the times of sentences and words. Subtitles as `.srt`.
- **Live:** feed it microphone sound, and the words come while the player speaks. It notices by itself when a sentence starts and ends.
- **Voice commands:** give a list of phrases, get the one that was said, with a score.
- **99 languages,** found by itself or chosen by you, and translation to English.
- **The game keeps drawing.** Loading and listening run on their own threads, with progress and cancelling.
- **Private:** the sound never leaves the device. GMWhisper doesn't record anything by itself: you give it the sound.

![The knight of the demo does what you say: "turn left", "jump", "cast a fire spell", "open the door"](docs/pictures/knight.jpg)

## When to use it

**A good choice for:**

- Subtitles or text from recordings and the microphone, in 99 languages, with no internet, account or cost per word.
- Voice commands from a list of phrases, when a wrong guess now and then does no harm.

**Better with something else:**

- Quick or important actions: a button is surer, since even clear phrases were sometimes heard wrong on real phones.
- Voice chat between players: use GMMicrophone, which sends the voice itself and needs no speech model.
- Blowing, clapping or humming as controls: use GMBreath, which needs no model download.

## Quick start

```gml
// Create
model = whisper_model_load("whisper/models/ggml-tiny-q5_1.bin", undefined, function(_info)
{
    if (!_info.ready) show_debug_message(_info.error_message);
});
whisper_transcribe_file(model, "speech.wav", undefined, function(_result)
{
    show_debug_message(_result.text);
});

// Clean Up
whisper_model_free(model);
```

Press to talk, with GameMaker's own recording:

```gml
// Create
mic = new WhisperMicrophone(model, undefined, function(_e)
{
    if (_e.kind == WhisperEvent.Partial) words = _e.text;        // while the player speaks
    if (_e.kind == WhisperEvent.Final) say(_e.text);             // the finished sentence
});

// Step
if (keyboard_check_pressed(ord("T")) && !mic.start()) show_debug_message(mic.problem);
if (keyboard_check_released(ord("T"))) mic.stop();

// Async - Audio Recording
mic.audio_event();
```

Voice commands:

```gml
var _o = new WhisperOptions();
_o.language = "en";
_o.phrases = ["open the door", "turn left", "cast a fire spell"];
whisper_transcribe_buffer(model, sound, 0, size, 16000, 1, WhisperFormat.S16, _o, function(_r)
{
    if (_r.phrase >= 0 && _r.phrase_score > 0.5) do_command(_r.phrase);
});
```

[docs/GUIDE.md](docs/GUIDE.md) has every function, the microphone with our extension GMMicrophone, and advice. [docs/MODELS.md](docs/MODELS.md) says which model
to take.

## Adding it to a game

1. Copy the extensions `GMWhisper` and `ExtensionCore`, and the scripts `GMWhisper_API`, `GMWhisper_Tools`, `ExtensionCore_api` and
   `ExtensionCore_exports`.
2. Put a model into the included files, and `ggml-silero-v6.2.0.bin` (0.9 MB) when you use a microphone.
3. HTML5 only: include the four files in `whisper/web` too.
4. Phones: say why you record. iOS: Game Options, "Microphone usage". Android: the permission `RECORD_AUDIO`.
5. Credits: "Uses GMWhisper by Kaguva Games" ([LICENSE](LICENSE)), and the text of [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).

## Status

Tested on 2026-12-19 and 20 (real phones on 2026-12-22) with GameMaker runtime 2024.14.4.268 and the demo's self-test. The knight's dungeon, a
new page with 2 checks more, came on 2026-12-28 and ran on Windows, macOS (185)
and HTML5 with one thread (181).

| Platform | Tested on | Checks passed / failed | tiny q5_1: seconds for one second of sound |
|---|---|---|---|
| Windows x64 | Windows 10 PC | 185 / 0 | 0.13, 4 threads; 0.05 without the game and the long sentence |
| macOS, Apple chip | Mac mini M1 | 185 / 0 | 0.06, 4 threads |
| Linux x64 | Ubuntu 24.04 in a virtual machine | 183 / 0 | 0.28, 2 threads |
| Android arm64 | Android 15 emulator on the Mac mini | 183 / 0 | 0.10 to 0.16, 2 threads |
| iOS | iOS 27 simulator on the Mac mini | 183 / 0 | the simulator says nothing about a phone |
| iOS, real phone | iPhone 13 | 183 / 0 | 0.12, 3 threads |
| Android, real phone | Pixel 9 | 183 / 0 | 0.14, 4 threads |
| HTML5, one thread (any page) | Edge on the Windows PC; with the new page on a Windows 11 laptop | 178 / 0; 181 / 0 | 0.88 |
| HTML5, with threads (page with COOP and COEP headers) | Edge on the Windows PC | 178 / 0 | 0.30, 4 threads |

Other models and what they need: [docs/MODELS.md](docs/MODELS.md).

**A person and a real microphone** (2026-12-22, the tiny model, a non-native English speaker, see [docs/TESTING.md](docs/TESTING.md)):
- **Pixel 9:** live text came while the person spoke. "The knight lights the torch and opens the door." was heard as "The night lights the torch and
  opens the door." (1 of 9 words wrong). "Cast a fire spell" came out as "Cast a fire still", "the fire spill" and "God's a fire is built": near, but
  the command was not matched clearly. A second run was disturbed by other speech in the room. The sentence test counts as passed.
- **iPhone 13:** the microphone worked and live text came, but the person's English came out far from the lines: "Cast a fire spell" was heard as
  "Guff of Fire is Bill" and "That's the first build". Whisper's command match still picked "cast a fire spell" 3 times, with scores of 0.08 to 0.32,
  under the 0.5 a game should ask for. The sentence was not judged: the test's own first window was spoiled. In a rerun the microphone gave pure
  silence for 6 minutes: iOS does that while its question is unanswered or refused, and a recording started before "Allow" stays silent after it
  (the demo's microphone test now opens it again every 5 s).
- **iPhone 13, a computer voice played through a laptop speaker** (Windows' "Microsoft David", not a person), the user tapping "Allow": all 186 checks
  passed. "The night lights the torch and opens the door." (1 of 9 words wrong), and "Cast a fire spill." found as the command "cast a fire spell"
  with a score of 0.89.
- Android gives pure silence to a microphone opened just after "Allow": see the guide. iOS gives silence until the player answers its question.

**With other extensions:** GMWhisper, GMStableDiffusion and GMPiper ran in one game on Windows and macOS: it spoke a sentence, understood it, and went on
listening while it painted. Every reading of the sentence gave the same text, before and while it painted, and all pictures came. Both ggml copies stay apart because no library shows ggml's functions. whisper.cpp's own functions (`whisper_full` and so on) can be
seen in the Linux, Android and Mac libraries: a second extension with whisper.cpp inside was not tried.
On iOS the libraries of GMWhisper and GMStableDiffusion link into one program without a shared name; that game was not run.

**Needs:** Windows, Linux and Intel Macs a processor with AVX2 (from about 2013); Android phones with a 64-bit processor from about 2018 (ARMv8.2 with dot
product), and older 32-bit ones run the slower 32-bit library; iOS 15. `whisper_get_support()` tells at run time, and nothing crashes on an older one.

**The graphics chip** is used only when you ask for it, and only on Apple devices (Metal). Everywhere else the processor does the work.

## Not tried

- **A real microphone and a real person** on a computer or in a browser: only on the Pixel 9 and the iPhone 13 (above). The other tests use recordings and computer
  voices; in the browser, Edge's fake microphone played a recording. [docs/TESTING.md](docs/TESTING.md) says what to try.
- Heat and battery on phones, and long sessions.
- The 32-bit Android library and the x86-64 one, and an Intel Mac: built, not run.
- GMMicrophone together with this extension: written against its documentation, not run.
- Safari and Firefox. Children, accents, far-away speakers, more than two languages with numbers.

## Good to know

- **Whisper makes mistakes,** more with tiny, with single words, with children, accents and music. Show the player what was understood, and let them
  correct it. Don't use it where a mistake does harm.
- **It invents text for noise and silence.** Use the voice detection (`vad`), see the guide.
- One model does one thing at a time. Two need twice the memory and share the processor.
- Building from the sources: [docs/HANDOFF.md](docs/HANDOFF.md). Tests: [docs/TESTING.md](docs/TESTING.md).

## Support

GMWhisper is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.
