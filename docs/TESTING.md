# Testing

The demo tests itself: start it with the environment variable `GMWHISPER_AUTOTEST=1`, with the configuration `Autotest` (phones), or with
`?autotest=1` (browser). It goes through its three pages, runs about 180 checks, writes `gmwhisper_autotest_log.txt` and pictures into its save folder, and
closes. The last line is `done RESULT=PASS` or `done RESULT=FAIL`. `GMWHISPER_AUTOTEST=pages` leaves the checks out. `checks` (`?autotest=checks`) runs only them.

The self-test uses no microphone: all sound comes from recordings.

**With a person, on a real phone:** `tools/windows/wh_android.ps1 -Autotest -PhoneMic` (Android) and `PHONE_MIC=1 SKIP_LIB=1 bash tools/mac/wh_ios_build.sh`
(iPhone) add the file `whisper/phone_mic.txt`. The app then starts silent with a microphone page: it asks for the microphone, shows two lines to say
("The knight lights the torch and opens the door.", then the command "Cast a fire spell", up to 60 s each), logs what it heard and every whisper event,
and then runs the self-test. Each utterance is judged on its own: the sentence passes with at most 3 of 9 words wrong, the command when the result's
`phrase` is it with `phrase_score` over 0.5. Nothing is recorded or kept; only the texts go into the log.

| Group | Checks |
|---|---|
| Library | versions, languages, counters, `whisper_match_phrase` with accents, an emoji, nothing |
| Wrong handles and options | each function with a handle that doesn't exist; every option out of its range. A refused call never has a callback |
| Wrong models | no file, noise, 7 bytes, impossible sizes, a model cut short, freed while it loads |
| Recordings | text, word times, segments, language, length; from a file and from buffers in four formats and rates; the buffer is cleared right after the call |
| Options | beam, prompt, `max_letters`, temperature, translate, language found and given |
| Silence | silence, hiss, hum and music give no text with Silero; the first three also with the loudness detection |
| Commands | seven spoken commands, and a speech that is none |
| Long sound | 44 s: the pieces come while it works, and are the same as in the result |
| Cancel | in the middle, before it began, by freeing the model, by `whisper_shutdown`; the next job works |
| Live | the order of the events, partial texts, levels, press-to-talk, two listeners, stop, finish |
| `.wav` | 32-bit float with an unknown chunk, cut in the middle, only a header (not in browsers) |
| Pages | live text, the command game with seven commands, a file with word times and a translation |

| Platform | Command (from the repository, Git Bash) |
|---|---|
| Once | `bash tools/fetch_whisper.sh` |
| Windows | `powershell -File tools/windows/wh_build.ps1`, then `tools/windows/wh_run.ps1` |
| macOS | `bash tools/mac/wh_run_mac.sh` on a Mac |
| Linux | `GM_LINUX=<your script> bash tools/linux_run.sh` |
| HTML5 | `bash tools/web/build_wasm.sh`, then `bash tools/web/run_web.sh`. `SERVE=threads` before the second serves it with threads. `tools/web/run_web_pc.sh` runs it in the browser of another computer; with `PLAN=tools/web/plan_mic_speech.json` and Edge's fake microphone it speaks a recording into the Talk page |
| Android | `tools/windows/wh_android_libs.ps1`, then `tools/windows/wh_android.ps1 -Autotest`; `tools/mac/wh_android_run.sh` runs the APK on an emulator |
| iOS | `bash tools/mac/wh_ios_sim.sh` on a Mac: the simulator. `tools/mac/wh_ios_build.sh` links for a real device without signing |
| With two other extensions | `python tools/test_together.py <GMStableDiffusion> <GMPiper> <new folder> <sdxs-512-q8.gguf>` makes a project with all three |

`tools/bench` is the engine without GameMaker: it reads `.wav` files with any model and options, and counts wrong words. Build it with
`cmake -S source/GMWhisper_gml/extensions/GMWhisper/source -B <folder> -DCMAKE_BUILD_TYPE=Release -DGMW_BENCH=ON`; without `Release` it is two times slower.

## For a person to try

1. Talk page: hold TALK, say a sentence. The words should come while you speak, and the final text soon after you let go.
2. "Hold to talk" off: speak, wait, speak. Each sentence should become its own line; silence and typing on a keyboard should give no text.
3. Choose your language, then "Any language".
4. Game page: hold the button and say the commands. Try them with music on, from two metres away, and by a child.
5. On a phone: refuse the microphone once, then allow it. Switch to another app while you talk, and come back.
