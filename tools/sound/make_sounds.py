"""Makes all game sounds from scratch (own work, no recordings).

Every animal has its own instrument: lion tuba, elephant trombone, shark double bass,
octopus marimba, parrot flute, butterfly bells.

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


def play(notes, harmonics, attack=0.02, release=0.08, decay=0.0, damping=0.0, vibrato=0.0, breath=0.0):
    """Plays (start, length, pitch) notes on one instrument.

    pitch: number or glide. damping: how much faster the high harmonics fade.
    Two slightly different voices together sound warmer than one.
    """
    end = max(start + length for start, length, _ in notes)
    out = silence(end + 0.02)
    for start, length, pitch in notes:
        for detune, level in ((0.9985, 0.5), (1.0015, 0.5)):
            phase = 0.0
            offset = int(start * RATE)
            for i in range(int(length * RATE)):
                t = i / RATE
                frequency = (pitch(t / length) if callable(pitch) else pitch) * detune
                frequency *= 1 + vibrato * math.sin(TAU * 5.2 * t) * min(1, t / 0.25)
                phase += TAU * frequency / RATE
                opening = min(1.0, t / (attack * 3))
                value = 0.0
                for number, strength in enumerate(harmonics, 1):
                    # Nothing above 3.5 kHz: that is what sounds tinny on a phone.
                    fade = max(0.0, min(1.0, (3500 - frequency * number) / 1200))
                    if fade > 0:
                        value += strength * fade * opening ** (0.35 * (number - 1)) * math.exp(-damping * number * t) * math.sin(phase * number)
                out[offset + i] += level * value * envelope(t, length, attack, release) * math.exp(-decay * t)
        if breath:
            air = band(noise(length, int(start * 999) + 5, attack, release), pitch(0.5) if callable(pitch) else pitch, 2)
            for i, value in enumerate(air):
                out[int(start * RATE) + i] += breath * value
    return out


def room(samples, level=0.22):
    """A little echo, as if played in a small wooden room."""
    out = samples + silence(0.25)
    dull = 0.0
    dry = list(out)
    for delay, strength in ((0.031, 1.0), (0.047, 0.8), (0.071, 0.6), (0.103, 0.45), (0.149, 0.3)):
        offset = int(delay * RATE)
        dull = 0.0
        for i in range(offset, len(out)):
            dull += 0.25 * (dry[i - offset] - dull)
            out[i] += level * strength * dull
    return out


BRASS = [1, 0.8, 0.6, 0.42, 0.28, 0.18, 0.11, 0.07, 0.04]
REED = [1, 0.12, 0.55, 0.1, 0.28, 0.06, 0.12]
FLUTE = [1, 0.3, 0.1, 0.03]
BASS = [1, 0.75, 0.5, 0.3, 0.2, 0.12, 0.08]
WOOD = [1, 0.08, 0.05, 0.2]
BELL = [1, 0.25, 0.1, 0.12]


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
    sounds["swallow"] = room(mix(0.95, (0, 1, tone(0.2, glide((0, 330), (0.7, 120), (1, 150)), ((1, 1), (2, 0.3)), 0.01, 0.05)), (0.17, 0.8, bubble(170, 0.13)),
                                 (0.55, 0.8, play([(0, 0.26, glide((0, 116), (0.3, 104), (1, 78)))], BRASS, 0.02, 0.1))), 0.12)
    sounds["laugh"] = room(play([(0.13 * k, 0.11, glide((0, f), (1, f * 0.9))) for k, f in enumerate((523, 440, 494, 415, 440, 370))], REED, 0.01, 0.04))
    sounds["toothache"] = room(play([(0, 0.32, glide((0, 294), (1, 277))), (0.34, 0.75, glide((0, 262), (0.4, 247), (1, 196)))], BRASS[:6], 0.04, 0.2, vibrato=0.018))
    sounds["choose"] = mix(0.45, (0, 0.8, note(523, 0.3)), (0.09, 0.9, note(784, 0.34)))
    sounds["count"] = note(392, 0.5)
    song = [(0, 523), (0.14, 659), (0.28, 784), (0.42, 1047), (0.7, 784), (0.84, 1047)]
    parts = [(s, 0.6, note(f, 0.7)) for s, f in song]
    parts.append((0, 0.55, play([(0, 0.13, 262), (0.14, 0.13, 330), (0.28, 0.13, 392), (0.42, 0.26, 523), (0.7, 0.13, 392), (0.84, 1.1, 523)], BRASS, 0.02, 0.25, vibrato=0.006)))
    parts += [(0.84, 0.35, play([(0, 1.1, f)], BRASS[:6], 0.03, 0.4)) for f in (330, 392)]
    for k in range(26):
        parts.append((0.6 + 0.055 * k + 0.02 * rng.random(), 0.25, band(noise(0.03, 100 + k, 0.001, 0.02, 80), rng.uniform(1100, 1900))))
    sounds["cheer"] = mix(2.4, *parts)
    # Every animal has its own instrument and tune, all in the same key.
    sounds["animals/lion"] = room(play([(0, 0.15, 131), (0.18, 0.11, 131), (0.32, 0.72, 175)], BRASS, 0.035, 0.2, vibrato=0.006))
    sounds["animals/elephant"] = room(play([(0, 0.5, glide((0, 175), (0.7, 262), (1, 262))), (0.53, 0.12, 220), (0.68, 0.5, glide((0, 262), (0.35, 349), (1, 349)))], BRASS[:7], 0.03, 0.14, vibrato=0.012))
    sounds["animals/shark"] = room(mix(1.3, (0, 1, play([(0, 0.2, 110), (0.2, 0.2, 131), (0.4, 0.2, 147), (0.6, 0.2, 165)], BASS, 0.006, 0.05, 4, 2)),
                                       (0.82, 1, play([(0, 0.4, 175), (0, 0.4, 262), (0, 0.4, 349)], BASS, 0.006, 0.15, 5, 2))))
    sounds["animals/octopus"] = room(mix(1.2, (0, 1, play([(0, 0.3, 262), (0.12, 0.3, 349), (0.32, 0.3, 294), (0.44, 0.3, 392), (0.64, 0.3, 330), (0.76, 0.44, 440)], WOOD, 0.004, 0.1, 9, 3)),
                                         (0.2, 0.18, bubble(230)), (0.52, 0.18, bubble(280))))
    sounds["animals/parrot"] = room(play([(0, 0.1, 698), (0.11, 0.1, 880), (0.22, 0.1, 698), (0.33, 0.1, 880), (0.48, 0.55, glide((0, 698), (0.18, 1047), (0.7, 1047), (1, 932)))], FLUTE, 0.018, 0.07, vibrato=0.01, breath=0.12))
    sounds["animals/butterfly"] = room(play([(0.11 * k, 0.55, f) for k, f in enumerate((698, 880, 1047, 880, 1175, 1397))], BELL, 0.006, 0.2, 5, 2), 0.3)
    return sounds


def save(name, samples):
    # Same loudness for every sound, measured without the low tones that a phone hardly plays.
    heard, low = [], 0.0
    for value in samples:
        low += 0.055 * (value - low)
        heard.append(value - low)
    window = RATE // 20
    loudest = max(math.sqrt(sum(v * v for v in heard[i:i + window]) / window) for i in range(0, max(1, len(heard) - window), window // 2))
    gain = min(0.13 / loudest, 0.65 / max(abs(v) for v in samples))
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
