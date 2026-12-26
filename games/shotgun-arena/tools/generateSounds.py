#!/usr/bin/env python3
"""Synthesizes the game's sound effects as 16-bit mono WAV files (22.05 kHz, PSX-like).

    python tools/generateSounds.py assets/audio
"""
import sys
import wave
from pathlib import Path

import numpy as np

RATE = 22050
RNG = np.random.default_rng(11)


def t(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def env(x, attack, decay):
    return np.minimum(x / max(attack, 1e-4), 1.0) * np.exp(-x / decay)


def lowpass(x, cutoff):
    a = np.exp(-2 * np.pi * cutoff / RATE)
    out = np.zeros_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = a * acc + (1 - a) * v
        out[i] = acc
    return out


def noise(x):
    return RNG.uniform(-1, 1, len(x))


def save(name, data, folder, gain=0.9):
    data = np.asarray(data)
    peak = max(np.max(np.abs(data)), 1e-6)
    pcm = (data / peak * gain * 32767).astype('<i2')
    with wave.open(str(folder / name), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(pcm.tobytes())


def shot():
    x = t(0.9)
    boom = lowpass(noise(x), 1800) * env(x, 0.001, 0.16)
    thump = np.sin(2 * np.pi * (140 * np.exp(-x * 9) + 38) * x) * env(x, 0.002, 0.22)
    crack = noise(x) * env(x, 0.0005, 0.02)
    tail = lowpass(noise(x), 500) * env(x, 0.02, 0.35) * 0.5
    return boom * 0.9 + thump * 1.2 + crack * 0.8 + tail


def pump():
    x = t(0.38)
    clack1 = noise(x) * env(x, 0.0005, 0.012) * 0.9
    slide = lowpass(noise(x), 900) * np.clip(1 - np.abs(x - 0.09) * 14, 0, 1) * 0.25
    x2 = np.clip(x - 0.2, 0, None)
    clack2 = noise(x) * env(x2, 0.0005, 0.018) * (x > 0.2)
    ring = np.sin(2 * np.pi * 1700 * x) * env(x2, 0.0005, 0.02) * (x > 0.2) * 0.3
    return clack1 + slide + clack2 + ring


def shell():
    x = t(0.3)
    click = noise(x) * env(x, 0.0005, 0.008)
    ring = np.sin(2 * np.pi * 2300 * x) * env(x, 0.0005, 0.05) * 0.5
    ring2 = np.sin(2 * np.pi * 3100 * x) * env(x, 0.0005, 0.035) * 0.3
    return click * 0.6 + ring + ring2


def empty():
    x = t(0.15)
    return noise(x) * env(x, 0.0003, 0.01) * 0.7 + np.sin(2 * np.pi * 900 * x) * env(x, 0.0003, 0.02) * 0.3


def hit():
    x = t(0.18)
    thud = np.sin(2 * np.pi * (260 * np.exp(-x * 14) + 90) * x) * env(x, 0.001, 0.05)
    tick = noise(x) * env(x, 0.0003, 0.012)
    return thud + tick * 0.6


def hitmarker():
    x = t(0.12)
    return (np.sin(2 * np.pi * 1500 * x) + 0.5 * np.sin(2 * np.pi * 2250 * x)) * env(x, 0.0005, 0.03)


def crash():
    x = t(0.6)
    body = lowpass(noise(x), 2600) * env(x, 0.001, 0.12)
    chunks = np.zeros_like(x)
    for start in (0.0, 0.05, 0.11, 0.2, 0.28):
        s = np.clip(x - start, 0, None)
        chunks += noise(x) * env(s, 0.0005, 0.02) * (x >= start) * 0.6
    return body + chunks


def step():
    x = t(0.18)
    return lowpass(noise(x), 700) * env(x, 0.002, 0.04) + np.sin(2 * np.pi * 70 * x) * env(x, 0.002, 0.05)


def land():
    x = t(0.25)
    return lowpass(noise(x), 500) * env(x, 0.002, 0.07) * 1.2 + np.sin(2 * np.pi * 55 * x) * env(x, 0.002, 0.09)


def jump():
    x = t(0.2)
    return lowpass(noise(x), 1200) * env(x, 0.01, 0.06) * 0.6


def ricochet():
    x = t(0.35)
    f = 2400 - 1600 * x / 0.35
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * env(x, 0.001, 0.08) * 0.4 + noise(x) * env(x, 0.0003, 0.01)


def pickup():
    x = t(0.35)
    return (np.sin(2 * np.pi * 660 * x) * (x < 0.12) + np.sin(2 * np.pi * 990 * x) * (x >= 0.12)) * env(x % 0.12, 0.002, 0.08)


def music():
    """A short looping fast-paced bass+drum pattern (140 BPM), 4 bars."""
    bpm = 140
    beat = 60 / bpm
    bars = 4
    total = beat * 4 * bars
    x = t(total)
    out = np.zeros_like(x)
    notes = [41.2, 41.2, 49.0, 36.7]  # E1 E1 G1 D1 per bar
    for bar in range(bars):
        for eighth in range(8):
            start = (bar * 8 + eighth) * beat / 2
            idx = int(start * RATE)
            length = int(beat / 2 * RATE * 0.9)
            tt = np.arange(length) / RATE
            f = notes[bar] * (2 if eighth % 4 == 3 else 1)
            saw = 2 * ((tt * f) % 1.0) - 1
            note = lowpass(saw, 700) * np.exp(-tt * 6)
            out[idx : idx + length] += note[: len(out) - idx] * 0.55
    for beat_i in range(bars * 4):
        idx = int(beat_i * beat * RATE)
        n = int(0.25 * RATE)
        tt = np.arange(n) / RATE
        kick = np.sin(2 * np.pi * (120 * np.exp(-tt * 28) + 42) * tt) * np.exp(-tt * 12)
        out[idx : idx + n] += kick[: len(out) - idx] * 0.9
        if beat_i % 2 == 1:
            sn = int(0.2 * RATE)
            ts = np.arange(sn) / RATE
            snare = RNG.uniform(-1, 1, sn) * np.exp(-ts * 22)
            out[idx : idx + sn] += snare[: len(out) - idx] * 0.35
    for e in range(bars * 8):
        idx = int((e + 0.5) * beat / 2 * RATE) if False else int(e * beat / 2 * RATE)
        n = int(0.05 * RATE)
        hat = RNG.uniform(-1, 1, n) * np.exp(-np.arange(n) / RATE * 90)
        out[idx : idx + n] += hat[: len(out) - idx] * (0.12 if e % 2 else 0.07)
    return out


def main(folder):
    out = Path(folder)
    out.mkdir(parents=True, exist_ok=True)
    for name, fn in [
        ('shot', shot), ('pump', pump), ('shell', shell), ('empty', empty), ('hit', hit),
        ('hitmarker', hitmarker), ('crash', crash), ('step', step), ('land', land),
        ('jump', jump), ('ricochet', ricochet), ('pickup', pickup),
    ]:
        save(name + '.wav', fn(), out)
    save('music.wav', music(), out, gain=0.6)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'assets/audio')
