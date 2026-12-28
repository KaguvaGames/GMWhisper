"""Makes the sounds of the demo's page "Game" out of nothing: fire, sword, squish, jump, door (16-bit mono WAV, 22050 Hz). Ours, free to use.

    python tools/make_game_sounds.py        needs numpy
"""
import os
import wave
import numpy as np

R = 22050
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "source", "GMWhisper_gml", "datafiles", "whisper", "sounds")
rng = np.random.default_rng(7)


def t(sec): return np.arange(int(R * sec)) / R


def band(x, low, high):
    f = np.fft.rfft(x)
    hz = np.fft.rfftfreq(len(x), 1 / R)
    return np.fft.irfft(f * np.exp(-(low / (hz + 1)) ** 4) * np.exp(-(hz / high) ** 4), len(x))


def save(name, x, peak):
    x = x / np.abs(x).max() * peak
    n = int(R * 0.004)
    x[:n] *= np.linspace(0, 1, n)
    x[-n * 4:] *= np.linspace(1, 0, n * 4)
    with wave.open(os.path.join(OUT, "fx_" + name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    print(name, round(len(x) / R, 2), "s")


def sweep(a, b, x): return np.sin(2 * np.pi * np.cumsum(a * (b / a) ** (x / x[-1])) / R)


a = t(1.3)      # a whoosh, then the torch catches and crackles
crack = (rng.random(len(a)) > 0.9985) * rng.random(len(a)) * np.clip(a - 0.45, 0, 0.3) * 60
save("fire", band(rng.normal(size=len(a)), 90, 900) * (np.exp(-((a - 0.45) / 0.22) ** 2) + 0.35 * np.exp(-((a - 0.75) / 0.3) ** 2)) * 6 + band(crack, 500, 6000), 0.6)
a = t(0.42)     # the blade cuts the air
save("sword", band(rng.normal(size=len(a)), 900, 5000) * np.exp(-((a - 0.16) / 0.055) ** 2) + 0.05 * sweep(2600, 3100, a) * np.exp(-a * 9) * (a > 0.16), 0.5)
a = t(0.6)      # a wet squish
save("squish", sweep(330, 60, a) * np.exp(-a * 7) * (1 + 0.8 * np.sin(2 * np.pi * 23 * a)) + 0.5 * band(rng.normal(size=len(a)), 300, 1600) * np.exp(-a * 12), 0.6)
a = t(0.35)     # hop
save("jump", sweep(190, 520, a) * np.exp(-a * 8), 0.4)
a = t(1.7)      # the lock, the hinges, the wood
hinge = np.sign(sweep(95, 140, a)) * (0.5 + 0.5 * np.sin(2 * np.pi * 7 * a)) * np.exp(-((a - 0.85) / 0.4) ** 2)
lock = band(rng.normal(size=len(a)), 700, 3500) * (np.exp(-a * 60) + np.exp(-np.abs(a - 0.13) * 70) * 1.3)
save("door", band(hinge, 180, 1700) * 0.5 + lock * 0.6 + band(rng.normal(size=len(a)), 40, 220) * np.exp(-((a - 0.9) / 0.4) ** 2) * 2, 0.55)
