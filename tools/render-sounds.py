#!/usr/bin/env python3
"""Synthesize the startup and shutdown sounds (numpy + ffmpeg, no samples).

  tools/render-sounds.py [DIR]     write startup.ogg and shutdown.ogg (default: sounds/)

startup.ogg follows the intro video: the neon blocks, the outlines, the pencil
hatching and the closing sheen. shutdown.ogg follows the shutdown animation
(shutdown/): a rising, spinning pull, the collapse, and one dying chord.
"""
import subprocess, sys
from pathlib import Path
import numpy as np

SR = 48000
rng = np.random.default_rng(52)


def hz(n):
    return 440 * 2 ** ((n - 69) / 12)


def band(x, lo, hi):
    """Band-pass by FFT, with soft edges."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    m = 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4)
    return np.fft.irfft(np.fft.rfft(x) * m, len(x))


def put(mix, at, sound, gain=1.0, pan=0.0):
    i = int(at * SR)
    n = min(len(sound), mix.shape[0] - i)
    if n > 0:
        a = (pan + 1) * np.pi / 4
        mix[i:i + n, 0] += sound[:n] * gain * np.cos(a) * 1.414
        mix[i:i + n, 1] += sound[:n] * gain * np.sin(a) * 1.414


def bell(n, dur=2.6, bright=1.0):
    t = np.arange(int(dur * SR)) / SR
    f = hz(n)
    out = sum(g * np.sin(2 * np.pi * f * k * t) * np.exp(-t * d)
              for k, g, d in ((1, 1, 2.0), (2.0, .45 * bright, 3.2), (3.01, .22 * bright, 5), (5.4, .10 * bright, 9)))
    return out * np.minimum(t / .004, 1) * np.minimum((dur - t) / .05, 1)


def pluck(n, dur=.9):
    t = np.arange(int(dur * SR)) / SR
    f = hz(n)
    out = sum(np.sin(2 * np.pi * f * k * t) / k ** 1.4 * np.exp(-t * (4 + 2.4 * k)) for k in range(1, 7))
    return out * np.minimum(t / .003, 1)


def pad(notes, dur, attack, release):
    t = np.arange(int(dur * SR)) / SR
    env = np.minimum(t / attack, 1) ** 1.5 * np.clip((dur - t) / release, 0, 1) ** 1.5
    out = np.zeros((len(t), 2))
    for n in notes:
        for c in (0, 1):
            for det in (-.06, .05):
                ph = rng.random() * 6.28
                f = hz(n + det * (1 if c else -1))
                out[:, c] += np.sin(2 * np.pi * f * t + ph) + .28 * np.sin(4 * np.pi * f * t + ph) + .10 * np.sin(6 * np.pi * f * t)
    return out * env[:, None] / len(notes) / 2


def scratch(dur, lo=2200, hi=7500):
    """One pencil stroke: grainy noise that swells and lifts off."""
    n = int(dur * SR)
    t = np.linspace(0, 1, n)
    grain = np.interp(np.arange(n), np.arange(0, n + 90, 90), rng.random(n // 90 + 2)[:len(np.arange(0, n + 90, 90))])
    x = band(rng.normal(0, 1, n), lo, hi) * (.35 + .65 * grain)
    return x * np.sin(np.pi * t ** .7) ** 1.2


def whoosh(dur, f0, f1):
    """Noise with a moving resonance, plus a faint gliding tone."""
    n = int(dur * SR)
    t = np.linspace(0, 1, n)
    x = rng.normal(0, 1, n)
    out = np.zeros(n)
    centers = np.geomspace(min(f0, f1), max(f0, f1), 10)
    where = np.log(f0) + (np.log(f1) - np.log(f0)) * t
    for c in centers:
        out += band(x, c * .8, c * 1.25) * np.exp(-((where - np.log(c)) / .28) ** 2)
    tone = np.sin(2 * np.pi * np.cumsum(np.exp(where) * .5) / SR) * .10
    return (out + tone) * np.sin(np.pi * t ** .8) ** 1.4


def room(mix, wet=.28, length=1.9):
    n = int(length * SR)
    t = np.arange(n) / SR
    out = mix.copy()
    for c in (0, 1):
        ir = band(rng.normal(0, 1, n), 250, 6500) * np.exp(-t * 3.4)
        ir /= np.sqrt((ir ** 2).sum())
        m = len(mix) + n
        out[:, c] += np.fft.irfft(np.fft.rfft(mix[:, c], m) * np.fft.rfft(ir, m), m)[:len(mix)] * wet
    return out


def save(mix, path, peak):
    mix = np.tanh(mix / np.abs(mix).max() * 1.3)
    mix *= peak / np.abs(mix).max()
    fade = int(.12 * SR)
    mix[-fade:] *= np.linspace(1, 0, fade)[:, None] ** 2
    pcm = (mix * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "6", "-metadata", "title=" + path.stem, str(path)], input=pcm, check=True)
    print(path, f"{len(mix) / SR:.2f}s")


def startup(path):
    mix = np.zeros((int(7.0 * SR), 2))
    w = whoosh(1.15, 260, 3800)                                    # the neon blocks fly in
    for k, p in enumerate(np.linspace(-.8, .8, 5)):
        i = np.zeros(len(w)); a, b = k * len(w) // 5, (k + 1) * len(w) // 5
        i[a:b] = 1
        put(mix, .02, w * np.convolve(i, np.ones(2400) / 2400, "same"), .55, p)
    put(mix, .0, pad([38, 45], 1.8, .5, 1.0)[:, 0], .5)
    scale = [62, 66, 69, 71, 74, 76, 78, 81, 83, 86]               # D major pentatonic-ish
    for k, at in enumerate(np.linspace(.8, 2.35, 10)):              # the outlines
        put(mix, at, pluck(scale[k]), .20 + .012 * k, np.sin(k * 2.1) * .6)
    for at in np.sort(rng.uniform(.75, 2.2, 22)):
        put(mix, at, scratch(rng.uniform(.06, .16)), .13, rng.uniform(-.8, .8))
    for k, at in enumerate(np.arange(1.95, 3.8, .135)):             # the hatching, back and forth
        put(mix, at + rng.uniform(-.015, .015), scratch(.15, 1500 if k % 2 else 2100, 6000), .20, -.5 if k % 2 else .5)
    p = pad([50, 57, 62, 66, 69], 4.9, 2.3, 2.3)
    mix[int(1.7 * SR):int(1.7 * SR) + len(p)] += p[:len(mix) - int(1.7 * SR)] * 1.15
    for k, n in enumerate([74, 78, 81, 86, 90]):                    # the sheen
        put(mix, 4.02 + k * .115, bell(n), .26 - .02 * k, -.6 + .3 * k)
    put(mix, 4.62, bell(62, 2.3, .6), .34)
    put(mix, 4.62, bell(50, 2.3, .4), .30)
    save(room(mix), path, .62)


def shutdown(path):
    mix = np.zeros((int(3.6 * SR), 2))
    end = 2.15                                                      # the vortex collapses
    n = int(end * SR)
    t = np.arange(n) / SR
    k = t / end
    # Suction: noise and a tone that climb and spin from side to side, faster and faster.
    spin = np.sin(2 * np.pi * (.6 * t + 5.5 * k ** 3.2))
    pull = band(rng.normal(0, 1, n), 180, 900) * (1 - k) + band(rng.normal(0, 1, n), 900, 5200) * k ** 1.5
    tone = np.sin(2 * np.pi * np.cumsum(70 * 2 ** (3.6 * k ** 2)) / SR) + .4 * np.sin(2 * np.pi * np.cumsum(105 * 2 ** (3.6 * k ** 2)) / SR)
    swell = (.10 + .90 * k ** 1.8) * np.minimum((end - t) / .03, 1) * np.minimum(t / .08, 1)
    for c, side in ((0, -1), (1, 1)):
        mix[:n, c] += (pull * .55 + tone * .22) * swell * (1 + .6 * side * spin * k ** .5)
    for at in np.linspace(.12, 1.0, 9):                              # the paper tears
        put(mix, at + rng.uniform(-.03, .03), scratch(rng.uniform(.07, .16), 1300, 6500), .22, rng.uniform(-.8, .8))
    # Collapse: a deep drop, a flash of glass and one chord that dies away.
    d = np.arange(int(1.1 * SR)) / SR
    put(mix, end, np.sin(2 * np.pi * np.cumsum(38 + 90 * np.exp(-d / .07)) / SR) * np.exp(-d * 4.2), 1.15)
    put(mix, end, band(rng.normal(0, 1, len(d)), 2500, 9000) * np.exp(-d * 11), .35)
    for j, note in enumerate([50, 62, 69, 74]):
        put(mix, end + .02 * j, bell(note, 1.35, .6), .26, -.45 + .3 * j)
    save(room(mix, .22, 1.0), path, .58)


out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "sounds"
out.mkdir(parents=True, exist_ok=True)
startup(out / "startup.ogg")
shutdown(out / "shutdown.ogg")
