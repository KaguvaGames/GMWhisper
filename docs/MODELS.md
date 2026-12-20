# Models

A model is one `.bin` file in whisper.cpp's "ggml" format. All of them are at <https://huggingface.co/ggerganov/whisper.cpp>, made by OpenAI under
the **MIT License**: you may use and ship them in commercial games. Give their licence text with the game (it is in
[LICENSE-THIRD-PARTY.txt](../LICENSE-THIRD-PARTY.txt)).

The demo ships `ggml-tiny-q5_1.bin`. The others are downloads.

| File | Download | Languages | For |
|---|---|---|---|
| `ggml-tiny-q5_1.bin` | 32 MB | 99 | voice commands, phones, browsers |
| `ggml-tiny.en-q5_1.bin` | 32 MB | English | the same, only English |
| `ggml-base-q5_1.bin` | 60 MB | 99 | the best choice for most games on a computer or a newer phone |
| `ggml-base.en-q5_1.bin` | 60 MB | English | the same, only English |
| `ggml-small-q5_1.bin` | 190 MB | 99 | free speech in languages other than English |
| `ggml-medium-q5_0.bin` | 539 MB | 99 | tools, not games |
| `ggml-large-v3-turbo-q5_0.bin` | 574 MB | 99 | tools with a graphics chip (Mac) |

"q5_1" means that the numbers are packed into five bits: about half the size and memory, nearly the same text. The files without it work too.
Models that end in `.en` know only English; `translate` and other languages are refused or ignored there.

`ggml-silero-v6.2.0.bin` (0.9 MB, MIT License, <https://huggingface.co/ggml-org/whisper-vad>) is not a speech model: it tells speech from noise. The
demo ships it. Take it along whenever a microphone is used.

## Measured

Word errors: 104 English words (a speech by Kennedy, and sentences spoken by GMPiper's voices) and 42 Spanish ones (GMPiper). That is a small test with clear
voices: it shows which model is better, not what your players will get. Counted on a Mac mini M1 with Metal.

| Model | Wrong words, English | Wrong words, Spanish | Memory while it reads |
|---|---|---|---|
| tiny q5_1 | 5.8% | 26.2% | about 150 MB |
| tiny.en q5_1 | 5.8% | - | about 125 MB |
| base q5_1 | 6.7% | 2.4% | about 170 MB |
| small q5_1 | 4.8% | 2.4% | about 360 MB |

Memory is the whole test program's peak, on the processor. In a game with tiny, `memory_bytes` says 30 MB for the model itself; the rest is work space.

On the processor of a quiet Mac mini M1, with the optimised build (22 seconds of English in four sounds; seconds of work for one second of sound):

| Model | 1 thread | 2 threads | 4 threads | Metal |
|---|---|---|---|---|
| tiny q5_1 | 0.06 | 0.03 | 0.025 | 0.013 |
| base q5_1 | 0.13 | 0.07 | 0.05 | 0.02 |
| small q5_1 | 0.51 | 0.27 | 0.22 | 0.06 |

Below 1 it keeps up with a speaker; live text reads the same words several times, so aim for 0.3 or less there. More threads than fast cores make it slower.

**One sound can take much longer than another of the same length.** With `fast` on, a text that repeats itself is read a second time in full. Kennedy's
sentence needed that with tiny: 0.09 s for each second instead of 0.025. The second reading had no wrong words.

A build without `-DCMAKE_BUILD_TYPE=Release` is two times slower. The presets and scripts of this repository set it.

The same bench on a Windows PC (Core i7-7700HQ, nothing else running), tiny q5_1: 0.13 with 1 thread, 0.07 with 2, 0.05 with 4; Kennedy's sentence 0.44, 0.23 and
0.15. A busy computer is much slower: the self-test there once needed 0.71.

Tiny in the demo's self-test on other machines (it includes the sentence that is read twice): Linux in a virtual machine
on that PC (2 threads) 0.28, Android emulator on the M1 (2 threads) 0.10. No phone was measured. In Edge on that
Windows PC: 0.91 with one thread, 0.30 with four (the page needs the COOP and COEP headers for threads).

## Which one?

- **A list of commands:** tiny with `phrases`.
- **A player who talks to a character, in English:** base.
- **Other languages:** base, better small. Tiny makes many mistakes there: in our Spanish sentences about every fourth word was wrong.
- **The Web:** tiny. The player downloads it before the first word.

Fine-tuned models of other people work when they were converted with whisper.cpp's `convert-h5-to-ggml.py`. Look at their licence.
Distilled models ("distil-whisper") work for short sounds.

GGUF files, OpenAI's `.pt` files and "faster-whisper" folders don't work.
