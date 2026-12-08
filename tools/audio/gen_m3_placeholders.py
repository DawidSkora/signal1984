#!/usr/bin/env python3
"""Generate M3 placeholder audio (stdlib only): 22050 Hz mono 16-bit WAV."""
import math
import random
import struct
import wave
from pathlib import Path

SR = 22050
OUT = Path(__file__).resolve().parents[2] / "assets" / "audio" / "placeholder"
rng = random.Random(1984)


def write(name: str, samples: list) -> None:
    with wave.open(str(OUT / name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples))
    print(name, round(len(samples) / SR, 2), "s")


def hiss(n: int, amp: float) -> list:
    out, lp = [], 0.0
    for _ in range(n):
        lp += 0.6 * (rng.uniform(-1, 1) - lp)
        out.append(lp * amp)
    return out


def speech(dur: float, amp: float, base: float, seed: int) -> list:
    """Syllable-like bursts: voiced tone with vibrato and formant-ish harmonics."""
    r = random.Random(seed)
    n = int(dur * SR)
    out = [0.0] * n
    t = 0.0
    while t < dur - 0.1:
        syl = r.uniform(0.08, 0.22)
        f0 = base * r.uniform(0.8, 1.3)
        i0, i1 = int(t * SR), min(n, int((t + syl) * SR))
        for i in range(i0, i1):
            p = (i - i0) / max(1, i1 - i0)
            env = math.sin(math.pi * p) ** 0.7
            ts = i / SR
            f = f0 * (1 + 0.04 * math.sin(2 * math.pi * 5.5 * ts))
            s = (math.sin(2 * math.pi * f * ts) + 0.5 * math.sin(4 * math.pi * f * ts)
                 + 0.3 * math.sin(2 * math.pi * f * 5 * ts))
            out[i] = s * env * amp / 1.8
        t += syl + (r.uniform(0.2, 0.6) if r.random() < 0.2 else r.uniform(0.02, 0.08))
    return out


def mix(a: list, b: list) -> list:
    return [x + y for x, y in zip(a, b)]


def tape() -> None:
    content = mix(hiss(30 * SR, 0.05), speech(30.0, 0.5, 130.0, 7))
    quiet = hiss(20 * SR, 0.015)
    clue = mix(hiss(3 * SR, 0.015), speech(3.0, 0.22, 190.0, 21))
    write("tape_n01_placeholder.wav", content + quiet + clue)


def laugh() -> None:
    n = 4 * SR
    out = []
    for i in range(n):
        t = i / SR
        env = 0.5 if t < 2.6 else max(0.0, 0.5 * (1 - (t - 2.6) / 1.4))
        s = rng.uniform(-1, 1) * env * 0.7
        if 2.7 <= t < 3.7:
            k = (t - 2.7)
            gate = max(0.0, math.sin(2 * math.pi * 7 * k)) ** 0.5
            f = 900 + 500 * math.sin(2 * math.pi * 3 * k) + 300 * k
            s += 0.45 * gate * math.sin(2 * math.pi * f * t) * (1 - k)
        out.append(s)
    write("sfx_night_static_laugh.wav", out)


def teletype() -> None:
    n = 2 * SR
    out = [0.0] * n
    t = 0.05
    while t < 1.9:
        i0 = int(t * SR)
        f = rng.uniform(1500, 3200)
        for j in range(int(0.02 * SR)):
            if i0 + j < n:
                d = math.exp(-j / (0.004 * SR))
                out[i0 + j] += d * (0.6 * rng.uniform(-1, 1) + 0.4 * math.sin(2 * math.pi * f * j / SR))
        t += rng.uniform(0.045, 0.09)
    write("sfx_teletype_print.wav", out)


def power_on() -> None:
    n = SR
    out = []
    for i in range(n):
        t = i / SR
        s = 0.0
        if t < 0.15:
            s += math.exp(-t / 0.03) * (0.7 * rng.uniform(-1, 1) + 0.5 * math.sin(2 * math.pi * 90 * t))
        if t >= 0.12:
            k = t - 0.12
            f = 50 + 70 * k
            amp = min(1.0, k / 0.6) * (1 - max(0.0, (t - 0.9) / 0.1)) * 0.4
            s += amp * (math.sin(2 * math.pi * f * t) + 0.4 * math.sin(4 * math.pi * f * t))
        out.append(s)
    write("sfx_power_on.wav", out)


if __name__ == "__main__":
    tape()
    laugh()
    teletype()
    power_on()
