"""Makes all game sounds from scratch (own work, no recordings).

    python3 tools/sound/make_sounds.py
"""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 32000
OUT = Path(__file__).resolve().parents[2] / "assets" / "sounds"
TAU = 2 * math.pi


def silence(seconds):
    return [0.0] * int(seconds * RATE)


def envelope(t, length, attack=0.01, release=0.05):
    return max(0.0, min(1.0, t / attack, (length - t) / release))


def tone(length, pitch, partials=((1, 1.0),), attack=0.01, release=0.05, decay=0.0):
    """pitch: number or function of the time from 0 to 1."""
    out, phase = [], 0.0
    for i in range(int(length * RATE)):
        t = i / RATE
        phase += TAU * (pitch(t / length) if callable(pitch) else pitch) / RATE
        value = sum(level * math.sin(phase * number) for number, level in partials)
        out.append(value * envelope(t, length, attack, release) * math.exp(-decay * t))
    return out


def noise(length, seed, attack=0.005, release=0.05, decay=0.0):
    rng = random.Random(seed)
    return [
        rng.uniform(-1, 1) * envelope(i / RATE, length, attack, release) * math.exp(-decay * i / RATE)
        for i in range(int(length * RATE))
    ]


def band(samples, center, q=1.0):
    """Band-pass filter; center: number or function of the position from 0 to 1."""
    low = mid = 0.0
    out = []
    for i, value in enumerate(samples):
        frequency = center(i / len(samples)) if callable(center) else center
        f = 2 * math.sin(math.pi * min(frequency, RATE / 7) / RATE)
        low += f * mid
        high = value - low - mid / q
        mid += f * high
        out.append(mid / q)
    return out


def mix(length, *parts):
    """parts: (start in seconds, level, samples)"""
    out = silence(length)
    for start, level, samples in parts:
        offset = int(start * RATE)
        for i, value in enumerate(samples):
            if offset + i < len(out):
                out[offset + i] += level * value
    return out


def glide(*points):
    """Smooth pitch curve through (position, frequency) points."""
    def at(x):
        for (x0, f0), (x1, f1) in zip(points, points[1:]):
            if x <= x1:
                s = (x - x0) / (x1 - x0)
                s = s * s * (3 - 2 * s)
                return f0 * (f1 / f0) ** s
        return points[-1][1]
    return at


def voice(length, pitch, formants, rough=0.0, seed=1, attack=0.03, release=0.08):
    """A cartoon voice: a buzzing tone through two or three mouth resonances."""
    rng = random.Random(seed)
    buzz = []
    phase = 0.0
    wobble = 0.0
    for i in range(int(length * RATE)):
        x = i / (length * RATE)
        wobble += 0.004 * (rng.uniform(-1, 1) - wobble * 0.2)
        phase += (pitch(x) if callable(pitch) else pitch) * (1 + rough * wobble * 6) / RATE
        saw = 2 * (phase % 1) - 1
        buzz.append((saw + rough * 0.5 * rng.uniform(-1, 1)) * envelope(i / RATE, length, attack, release))
    layers = [band(buzz, frequency, 5) for frequency, _ in formants]
    return [sum(level * layer[i] for (_, level), layer in zip(formants, layers)) for i in range(len(buzz))]


def knock(pitch, seed, level=1.0):
    return mix(0.12, (0, level, tone(0.12, pitch, ((1, 1), (2.7, 0.4)), 0.002, 0.04, 45)),
               (0, level * 0.5, band(noise(0.04, seed, 0.001, 0.02, 90), pitch * 3)))


MARIMBA = ((1, 1.0), (3.9, 0.22), (9.2, 0.05))


def note(pitch, length=0.5):
    return tone(length, pitch, MARIMBA, 0.003, 0.1, 7)


def bubble(pitch, length=0.11):
    return tone(length, glide((0, pitch), (1, pitch * 2.1)), ((1, 1), (2, 0.12)), 0.008, 0.05)


def crunch(seed):
    rng = random.Random(seed)
    grains = [(rng.uniform(0, 0.1), rng.uniform(0.4, 1), band(noise(0.03, seed + k, 0.001, 0.02, 60), rng.uniform(900, 2600)))
              for k in range(9)]
    return mix(0.2, (0, 0.9, tone(0.12, glide((0, 210), (1, 90)), ((1, 1), (2, 0.3)), 0.003, 0.06)), *grains)


def make():
    rng = random.Random(7)
    sounds = {}
    # The die rolls for 1.1 seconds, bounces and lies still.
    hits, t = [], 0.02
    while t < 1.02:
        hits.append((t, 0.35 + 0.35 * rng.random(), knock(rng.uniform(420, 760), int(t * 1000))))
        t += 0.055 + 0.09 * t + 0.03 * rng.random()
    sounds["die"] = mix(1.45, *hits, (1.1, 1.0, knock(330, 1)), (1.29, 0.55, knock(390, 2)))
    sounds["flip"] = mix(0.5, (0, 1.3, band(noise(0.3, 3, 0.12, 0.15), glide((0, 500), (0.6, 1900), (1, 900)), 1.4)), (0.36, 0.5, knock(300, 4)))
    boing = lambda f: tone(0.32, lambda x: f * (1 + 0.16 * math.sin(TAU * 4.5 * x) * (1 - x)) * (1 - 0.18 * x), ((1, 1), (2, 0.35), (3, 0.12)), 0.006, 0.12, 4)
    sounds["oops"] = mix(0.75, (0, 0.9, boing(392)), (0.27, 1, boing(262)))
    sounds["bite"] = crunch(20)
    sounds["swallow"] = mix(1.0, (0, 1, tone(0.2, glide((0, 330), (0.7, 120), (1, 150)), ((1, 1), (2, 0.3)), 0.01, 0.05)), (0.17, 0.8, bubble(170, 0.13)),
                            (0.55, 0.9, voice(0.34, glide((0, 105), (0.4, 88), (1, 70)), ((420, 1), (900, 0.5)), 0.8, 5)))
    giggles = [(0.02 + 0.15 * k, 1 - 0.08 * k, voice(0.11, glide((0, 520 - 22 * k), (1, 400 - 20 * k)), ((750, 1), (1700, 0.6), (2600, 0.2)), 0.15, k, 0.012, 0.05)) for k in range(5)]
    sounds["laugh"] = mix(0.95, *giggles)
    sounds["toothache"] = mix(0.95, (0, 1, voice(0.85, glide((0, 330), (0.25, 430), (1, 210)), ((760, 1), (1150, 0.7), (2500, 0.15)), 0.12, 9, 0.04, 0.3)))
    sounds["choose"] = mix(0.45, (0, 0.8, note(523, 0.3)), (0.09, 0.9, note(784, 0.34)))
    sounds["count"] = note(392, 0.5)
    song = [(0, 523), (0.14, 659), (0.28, 784), (0.42, 1047), (0.7, 784), (0.84, 1047)]
    parts = [(s, 0.8, note(f, 0.7)) for s, f in song] + [(0.84, 0.5, note(f, 1.2)) for f in (523, 659, 1319)]
    for k in range(7):
        parts.append((0.5 + 0.21 * k + 0.05 * rng.random(), 0.32, voice(0.3, glide((0, 300 + 45 * (k % 4)), (0.5, 480 + 50 * (k % 3)), (1, 380)), ((700, 1), (1200, 0.7)), 0.2, 30 + k, 0.04, 0.12)))
    for k in range(26):
        parts.append((0.6 + 0.055 * k + 0.02 * rng.random(), 0.25, band(noise(0.03, 100 + k, 0.001, 0.02, 80), rng.uniform(1100, 1900))))
    sounds["cheer"] = mix(2.4, *parts)
    # Animals: cheerful, never scary.
    sounds["animals/lion"] = voice(0.95, glide((0, 110), (0.3, 165), (1, 88)), ((480, 1), (850, 0.7), (1900, 0.15)), 1.0, 11, 0.12, 0.35)
    sounds["animals/elephant"] = mix(0.95, (0, 1, voice(0.9, glide((0, 330), (0.2, 520), (0.65, 600), (1, 430)), ((900, 1), (1500, 0.9), (2600, 0.4)), 0.45, 12, 0.05, 0.2)))
    sounds["animals/shark"] = mix(0.95, *[(0.02 + 0.07 * k, 0.6, bubble(rng.uniform(260, 620))) for k in range(7)], (0.58, 0.8, crunch(40)))
    sounds["animals/octopus"] = mix(0.95, *[(0.02 + 0.17 * k, 1, tone(0.16, glide((0, f), (0.5, f * 0.62), (1, f * 1.5)), ((1, 1), (2, 0.25)), 0.012, 0.06)) for k, f in enumerate((300, 240, 340, 220, 390))])
    sounds["animals/parrot"] = mix(0.95, (0, 1, voice(0.2, glide((0, 900), (0.4, 1350), (1, 800)), ((1500, 1), (2700, 0.7)), 0.5, 13, 0.01, 0.06)), (0.27, 1, voice(0.42, glide((0, 800), (0.25, 1300), (1, 650)), ((1400, 1), (2600, 0.7)), 0.6, 14, 0.015, 0.14)))
    flutter = [(0.045 * k, 0.7, band(noise(0.04, 60 + k, 0.012, 0.02), 700 + 40 * (k % 2))) for k in range(17)]
    sounds["animals/butterfly"] = mix(1.15, *flutter, *[(0.08 + 0.13 * k, 0.3, note(f, 0.45)) for k, f in enumerate((1047, 1319, 1175, 1568, 2093))])
    return sounds


def save(name, samples):
    # Same average loudness for every sound, with a limit on the peaks.
    window = RATE // 20
    loudest = max(math.sqrt(sum(v * v for v in samples[i:i + window]) / window) for i in range(0, max(1, len(samples) - window), window // 2))
    gain = min(0.17 / loudest, 0.65 / max(abs(v) for v in samples))
    data = [v * gain for v in samples]
    for i in range(min(64, len(data))):
        data[i] *= i / 64
        data[-1 - i] *= i / 64
    path = OUT / f"{name}.wav"
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(b"".join(struct.pack("<h", int(v * 32767)) for v in data))
    crossings = sum(1 for a, b in zip(data, data[1:]) if a < 0 <= b)
    print(f"{name:20s} {len(data) / RATE:.2f} s  peak {max(map(abs, data)):.2f}  about {crossings * RATE / len(data):5.0f} Hz")


if __name__ == "__main__":
    for sound_name, sound in make().items():
        save(sound_name, sound)
