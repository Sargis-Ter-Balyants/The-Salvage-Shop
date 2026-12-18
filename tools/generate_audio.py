"""Render the game's original Foley, workshop air, and music to mono PCM."""
import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "assets" / "audio"
RATE = 22050
TAU = math.tau


def render(name, duration, sound):
    rng = random.Random(name)
    source = (sound(i / RATE, rng) for i in range(round(duration * RATE)))
    frames = b"".join(struct.pack("<h", round(max(-1, min(1, x)) * 32767)) for x in source)
    with wave.open(str(ROOT / f"{name}.wav"), "wb") as out:
        out.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        out.writeframes(frames)


def strike(t, f, damping=26):
    if t < 0:
        return 0
    attack = min(1, t * 450)
    partial = math.sin(TAU * f * t)
    partial += 0.24 * math.sin(TAU * f * 2.68 * t) * math.exp(-19 * t)
    return attack * partial * math.exp(-damping * t)


def rub(t, rng, duration, rate):
    edge = min(1, t * 65, max(0, duration - t) * 30)
    return edge * rng.uniform(-1, 1) * (0.55 + 0.45 * math.sin(TAU * rate * t))


def bell_sequence(notes, spacing, gain=0.28):
    return lambda t, _: gain * sum(strike(t - spacing * i, f, 9) for i, f in enumerate(notes))


def music(t, _):
    chords = ((48, 55, 64), (45, 52, 60), (41, 53, 57), (43, 50, 62),
              (48, 55, 67), (45, 52, 64), (41, 53, 60), (43, 55, 62))
    melody = (76, 72, 74, 71, 76, 79, 77, 74, 72, 67, 69, 71, 72, 76, 74, 67)
    bar = int(t / 2.8) % len(chords)
    beat = int(t / 0.7)
    def freq(note):
        return 440 * 2 ** ((note - 69) / 12)
    voice = 0.0
    for ago in range(6):
        index = beat - ago
        local = t - index * 0.7
        chord = chords[(index // 4) % len(chords)]
        voice += strike(local, freq(chord[(0, 2, 1, 2)[index % 4]]), 3.3) * 0.11
        if index % 2 == 0:
            voice += strike(local - 0.14, freq(melody[(index // 2) % len(melody)]), 5.1) * 0.076
    tone = math.sin(TAU * freq(chords[bar][0] - 12) * t) * 0.031
    return voice + tone * math.sin(math.pi * (t % 2.8) / 2.8) ** 2


ROOT.mkdir(exist_ok=True, parents=True)
render("press", 0.11, lambda t, r: 0.22 * strike(t, 490, 42) + 0.11 * rub(t, r, 0.08, 13))
render("coin", 0.55, bell_sequence((987, 1318, 1976), 0.064, 0.24))
render("drawer", 0.37, lambda t, r: 0.26 * rub(t, r, 0.34, 21) + 0.17 * strike(t - 0.28, 110))
render("wood", 0.34, lambda t, r: 0.30 * strike(t, 128, 37) + 0.16 * strike(t, 79, 25))
render("tool", 0.21, lambda t, r: 0.21 * strike(t, 320) + 0.11 * strike(t - 0.025, 660))
render("screw", 0.45, lambda t, r: 0.21 * rub(t, r, 0.41, 31) + 0.14 * strike(t - 0.32, 690))
render("metal", 0.30, lambda t, r: 0.28 * strike(t, 1027) + 0.17 * strike(t, 419, 36))
render("gear", 0.38, lambda t, r: sum(0.10 * strike(t - i * 0.034, 615 + i * 27, 58) for i in range(8)))
render("brush", 0.26, lambda t, r: 0.35 * rub(t, r, 0.25, 18))
render("polish", 0.34, lambda t, r: 0.16 * rub(t, r, 0.33, 34) + 0.07 * strike(t, 266, 9))
render("static", 0.45, lambda t, r: 0.23 * rub(t, r, 0.44, 44) + 0.07 * strike(t - 0.25, 380))
render("tick", 0.10, lambda t, r: 0.13 * strike(t, 1040, 68) + 0.15 * strike(t, 203, 84))
render("complete", 1.18, bell_sequence((523, 659, 784, 1046), 0.085))
render("discovery", 1.31, bell_sequence((698, 880, 1046, 1396), 0.11, 0.23))
render("collection", 1.35, bell_sequence((392, 523, 659, 784, 1047), 0.09, 0.22))
render("expansion", 1.36, bell_sequence((261, 392, 523, 659, 783), 0.11, 0.26))
render("air", 8, lambda t, r: (0.018 * r.uniform(-1, 1) + 0.015 * math.sin(TAU * 55 * t)) *
       (0.55 + 0.40 * math.sin(TAU * t / 8)))
render("theme", 22.4, music)
