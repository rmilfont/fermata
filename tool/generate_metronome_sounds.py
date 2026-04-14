#!/usr/bin/env python3
"""Gera WAVs monoaurais 44,1 kHz para os 4 perfis de som do metrônomo."""
from __future__ import annotations

import math
import os
import random
import struct
import wave

SR = 44100
OUT_DIR = os.path.join(os.path.dirname(__file__), "..", "assets", "sounds")


def write_wav(path: str, samples: list[float]) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        for v in samples:
            s = int(max(-32767, min(32767, v)))
            w.writeframes(struct.pack("<h", s))


def classic_click() -> list[float]:
    ms = 38
    n = int(SR * ms / 1000)
    out: list[float] = []
    rng = random.Random(42)
    for i in range(n):
        t = i / SR
        env = math.exp(-t * 135.0)
        sine = math.sin(2 * math.pi * 3150.0 * t)
        noise = (rng.random() * 2.0 - 1.0) * 0.35
        v = env * (sine * 0.82 + noise * 0.28)
        out.append(v * 30000)
    return out


def woodblock() -> list[float]:
    ms = 55
    n = int(SR * ms / 1000)
    out: list[float] = []
    for i in range(n):
        t = i / SR
        env = math.exp(-t * 58.0)
        v = env * (
            0.55 * math.sin(2 * math.pi * 420.0 * t)
            + 0.35 * math.sin(2 * math.pi * 1260.0 * t)
        )
        out.append(v * 28000)
    return out


def electronic() -> list[float]:
    ms = 90
    n = int(SR * ms / 1000)
    f = 988.0  # B5 — tom claro tipo “bipe”
    out: list[float] = []
    for i in range(n):
        t = i / SR
        # Envelope trapezoidal suave
        a = min(1.0, t * 400.0)
        d = max(0.0, 1.0 - (t - 0.012) / 0.07)
        env = min(a, d)
        v = env * math.sin(2 * math.pi * f * t)
        out.append(v * 26000)
    return out


def vocal_beat() -> list[float]:
    """Formantes aproximados (vocal “uh”) — curto, sem precisar de TTS."""
    ms = 110
    n = int(SR * ms / 1000)
    out: list[float] = []
    for i in range(n):
        t = i / SR
        env = math.exp(-t * 32.0) * min(1.0, t * 220.0)
        v = env * (
            0.45 * math.sin(2 * math.pi * 180.0 * t)
            + 0.4 * math.sin(2 * math.pi * 520.0 * t)
            + 0.2 * math.sin(2 * math.pi * 2400.0 * t)
        )
        out.append(v * 24000)
    return out


def main() -> None:
    random.seed(42)
    specs = [
        ("click_classic.wav", classic_click),
        ("click_wood.wav", woodblock),
        ("click_electronic.wav", electronic),
        ("click_vocal.wav", vocal_beat),
    ]
    for name, fn in specs:
        path = os.path.join(OUT_DIR, name)
        write_wav(path, fn())
        print("wrote", path)


if __name__ == "__main__":
    main()
