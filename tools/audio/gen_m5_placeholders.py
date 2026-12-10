#!/usr/bin/env python3
"""Generate M5 placeholder audio (stdlib only): 22050 Hz mono 16-bit WAV.

Loops carry a `smpl` chunk so Godot's WAV importer (loop_mode=0, detect from WAV) loops them.
"""
import math
import random
import struct
from pathlib import Path

SR = 22050
OUT = Path(__file__).resolve().parents[2] / "assets" / "audio" / "placeholder"
rng = random.Random(1984)


def write(name: str, samples: list, peak_db: float, loop: bool) -> None:
    peak = max(abs(s) for s in samples) or 1.0
    g = (10 ** (peak_db / 20)) / peak
    data = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s * g)) * 32767)) for s in samples)
    n = len(samples)
    fmt = struct.pack("<HHIIHH", 1, 1, SR, SR * 2, 2, 16)
    body = b"fmt " + struct.pack("<I", len(fmt)) + fmt
    body += b"data" + struct.pack("<I", len(data)) + data
    if loop:
        smpl = struct.pack("<IIIIIIIII", 0, 0, int(1e9 / SR), 60, 0, 0, 0, 1, 0)
        smpl += struct.pack("<IIIIII", 0, 0, 0, n - 1, 0, 0)
        body += b"smpl" + struct.pack("<I", len(smpl)) + smpl
    (OUT / name).write_bytes(b"RIFF" + struct.pack("<I", 4 + len(body)) + b"WAVE" + body)
    print(name, round(n / SR, 3), "s", (OUT / name).stat().st_size, "bytes")


def circ_noise(n: int, alpha: float) -> list:
    """Low-passed noise made circular by crossfading the tail into the head."""
    m = n + SR
    raw, lp = [], 0.0
    for _ in range(m):
        lp += alpha * (rng.uniform(-1, 1) - lp)
        raw.append(lp)
    out = raw[:n]
    for i in range(SR):
        w = i / SR
        out[i] = raw[i] * w + raw[n + i] * (1 - w)
    return out


def wind_waves() -> None:
    n = 8 * SR
    a = circ_noise(n, 0.03)
    b = circ_noise(n, 0.12)
    out = []
    for i in range(n):
        t = i / n
        gust = 0.6 + 0.4 * math.sin(2 * math.pi * 2 * t + 1.0)
        swell = 0.5 - 0.5 * math.cos(2 * math.pi * t)  # one wave per loop
        swell2 = 0.5 - 0.5 * math.cos(2 * math.pi * 2 * t + 2.0)
        out.append(a[i] * 5 * gust + b[i] * 1.2 * (0.6 * swell + 0.4 * swell2) ** 2)
    write("amb_wind_waves_loop.wav", out, -6.0, True)


def hum() -> None:
    n = SR * 2  # 2 s = 100 cycles of 50 Hz (441 samples/cycle)
    out = []
    for i in range(n):
        t = i / SR
        s = (math.sin(2 * math.pi * 50 * t) + 0.55 * math.sin(2 * math.pi * 100 * t + 0.4)
             + 0.3 * math.sin(2 * math.pi * 150 * t + 1.1) + 0.15 * math.sin(2 * math.pi * 250 * t + 2.0))
        buzz = 0.06 * math.sin(2 * math.pi * 100 * t) * math.sin(2 * math.pi * 1000 * t)
        out.append(s + buzz)
    write("amb_transformer_hum_loop.wav", out, -12.0, True)


def relay_tick() -> None:
    n = SR
    out = [0.0] * n
    for j in range(int(0.03 * SR)):
        t = j / SR
        out[j] = (math.exp(-t / 0.002) * rng.uniform(-1, 1)
                  + 0.6 * math.exp(-t / 0.006) * math.sin(2 * math.pi * 1800 * t)) 
    for j in range(int(0.012 * SR), int(0.04 * SR)):  # second contact, softer
        t = (j - 0.012 * SR) / SR
        out[j] += 0.4 * math.exp(-t / 0.003) * rng.uniform(-1, 1)
    write("sfx_relay_tick.wav", out, -6.0, True)


def radio_tick() -> None:
    n = int(0.04 * SR)
    out = [math.exp(-(j / SR) / 0.0025) * rng.uniform(-1, 1) for j in range(n)]
    lp, f = 0.0, []
    for s in out:  # soften: it is a detent, not a hiss
        lp += 0.5 * (s - lp)
        f.append(lp)
    write("sfx_radio_tick.wav", f, -6.0, False)


if __name__ == "__main__":
    wind_waves()
    hum()
    relay_tick()
    radio_tick()
