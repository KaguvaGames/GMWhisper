# Hand-over notes

## How it is built

- `src/core`: commands and events, sound, texts, and `wh_front`, the game's side: it knows all models, jobs and listeners, checks every call, and makes sure
  that each gets its last callback exactly once. No whisper.cpp here.
- `src/engine`: the working side. `wh_host` takes commands and sends events, `wh_live` is the listener, `wh_whisper` compiles whisper.cpp and opens the few
  doors that its own header doesn't have.
- `src/native`: the GML functions, a thread per model (`wh_thread`), files.
- `src/web`: the same two halves on the two sides of a Web Worker. Commands and events are the same bytes that a test could write to a file.
- `scripts/GMWhisper_API`, `code_gen` and the function list come from extgen: edit `spec.gmidl` (made by `tools/make_spec.py`), then `bash tools/extgen.sh`. It also runs the
  patches after extgen. Never edit the generated files.
- `tools/gen_project.py` writes the demo project's `.yy` files from what is on disk.

## Building

| | |
|---|---|
| First | `bash tools/fetch_whisper.sh` downloads whisper.cpp (pinned, with its checksum) |
| Windows | `tools/windows/wh_build.ps1` |
| Mac | `tools/mac/wh_dylib.sh`: two builds, because ggml chooses its files for one processor |
| iOS | `tools/mac/wh_ios_lib.sh` |
| Linux | `tools/linux_run.sh build` (an Ubuntu 22.04 area, so that it also loads there) |
| Android | `tools/windows/wh_android_libs.ps1` |
| HTML5 | `tools/web/build_wasm.sh` |

## Decisions

- **No Vulkan.** Tiny and base are fast enough on a processor, the library would grow from 1 MB to over 50 MB, and drivers would be one more thing that can fail. Metal costs
  little, so it is there, off until the game asks.
- **`fast`** gives Whisper a window as long as the sound (at least 384 of 1500 steps, 128 more than needed) instead of 30 s. Shorter ones made it repeat words. When the text goes round
  in circles, it is read again with the full window.
- **Voice commands** don't use whisper.cpp's grammar: each phrase is scored by the model as if it had been said (`wh_host`), then mixed with how alike the letters are. Noise
  scored too high without the letters.
- **Partial texts** read the whole sentence again. Whisper has no other way.

## Threads: normal priority, on purpose

An early version ran ggml's threads below normal priority, to protect the game's frame rate. ggml's threads wait for each other at every step of the model, so one that gets
no processor time stops all of them. Measured on a Mac mini M1, 7 s of speech with tiny and 4 threads:

| | idle | 4 other busy programs | 8 other busy programs |
|---|---|---|---|
| low priority | 0.80 s | 1.6 s | over 30 s |
| normal priority | 0.17 s | 0.4 to 0.55 s | 0.3 to 0.7 s |
| normal, and waiting threads call `sched_yield` | 0.17 s | 0.5 to 1.1 s | 13 to 15 s |

So ggml is used as it comes. A game that needs more room asks for fewer `threads`.

The threaded browser build has one change, made by `tools/web/build_wasm.sh` in a copy of `ggml-cpu.c`: ggml starts and ends its threads for every
calculation, which is one for each piece of a word. In a browser that needs messages between workers, so this build keeps one set of threads.

## Two copies of ggml in one game

GMStableDiffusion has a ggml too, another version. Nothing of ours is visible outside:

- Windows: a DLL shows only its exports. Linux and Android: hidden names, `--exclude-libs,ALL`, `-Bsymbolic`.
- Mac: hidden names. Objective-C classes have no hiding, so the Metal class is called `GMWhisperMetalClass`.
- iOS links everything into one program, where hiding alone is not enough: `_ggml_metallib_start` and `_end` come from assembler and were open, which
  stops the linker when both extensions are there. `wh_ios_lib.sh` links each processor's half into one object (`ld -r`) with a list of the names that may be seen.

`tools/test_together.py` makes a game with GMWhisper, GMStableDiffusion and GMPiper.

## Traps that cost time

- `gmwhisper.wasm` and `GMWhisper.wasm` are one file on a Mac or Windows disk.
- ggml's CPU folder has files with the same name (`quants.c`) for every processor: objects need names made from the path.
- whisper.cpp's loader reads three numbers past the end of a good file. Only more than that means "cut short".
- GML: `self` inside a struct literal is the new struct, not the one around it. Keep it in a variable first.
- GML: a `static` function exists only after its line has run: lists of them go to the end of the constructor.
- The browser's worker can't hear a message while it computes without threads. Cancelling works by a small `blob:` address that the page takes away; the worker asks for it now and then.
- Threads in the browser: the worker has no `main`, so emscripten ended its runtime, and every thread, after the first event that a thread sent through it. Nothing
  was printed; the model loaded and then never answered. `emscripten_runtime_keepalive_push()` before the first thread keeps it alive.
- iOS simulator: Metal crashes in ggml's shaders, so the processor is used there. `draw_rectangle` after `draw_circle` is full of holes there.
- A save file needs `game_save_id + name` as its path.

## Open

See "Not tried" in the [README](../README.md). Then:

- whisper.cpp 1.9.6 is pinned in `tools/fetch_whisper.sh`. A new version: change it there, build the bench, compare the wrong words with the table in [MODELS.md](MODELS.md).
