"""Generates HexaBlock's placeholder sounds and music as WAV files.

Every file is synthesized here from plain tones (square, triangle and sine
waves with short fades), so the audio needs no outside source or license.
They are placeholders: replace any file in app/assets/audio with a sound of
the same name and no code changes. Run from the repository root:

    python tools/generate_audio.py

Standard library only. Mono, 16-bit, 22,050 samples per second.
"""

import math
import struct
import wave
from pathlib import Path

RATE = 22050
ROOT = Path(__file__).resolve().parent.parent / "app" / "assets" / "audio"


def note(name):
    """The frequency of a note such as 'A4' or 'C#5'."""
    names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    pitch, octave = name[:-1], int(name[-1])
    semitones = names.index(pitch) - 9 + (octave - 4) * 12
    return 440.0 * 2 ** (semitones / 12)


def wave_at(shape, phase):
    """One sample, from -1 to 1, of a wave of [shape] at [phase] cycles."""
    cycle = phase % 1.0
    if shape == "square":
        return 1.0 if cycle < 0.5 else -1.0
    if shape == "triangle":
        return 4 * abs(cycle - 0.5) - 1
    return math.sin(2 * math.pi * cycle)


def tone(freq, seconds, shape="square", volume=0.3, slide_to=None):
    """A tone with a 5 ms fade in and a fade out over its last quarter."""
    count = int(RATE * seconds)
    end = slide_to or freq
    samples, phase = [], 0.0
    for i in range(count):
        t = i / count
        phase += (freq + (end - freq) * t) / RATE
        fade = min(1.0, i / (RATE * 0.005)) * min(1.0, (1 - t) * 4)
        samples.append(wave_at(shape, phase) * volume * fade)
    return samples


def silence(seconds):
    return [0.0] * int(RATE * seconds)


def sequence(*parts):
    out = []
    for part in parts:
        out.extend(part)
    return out


def mix(*tracks):
    length = max(len(track) for track in tracks)
    return [sum(track[i] for track in tracks if i < len(track)) for i in range(length)]


def save(relative, samples):
    path = ROOT / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        clipped = (max(-1.0, min(1.0, s)) for s in samples)
        out.writeframes(b"".join(struct.pack("<h", int(s * 32767)) for s in clipped))


def arpeggio(names, step, shape="square", volume=0.25):
    return sequence(*(tone(note(n), step, shape, volume) for n in names))


# One file per SoundCue value, named as the value.
EFFECTS = {
    "place": tone(note("E5"), 0.07, "triangle", 0.4),
    "clear": arpeggio(["C5", "E5", "G5"], 0.06),
    "combo": arpeggio(["C5", "E5", "G5", "C6", "E6"], 0.06),
    "refill": arpeggio(["G4", "C5"], 0.05, "triangle", 0.3),
    "slide": tone(note("C4"), 0.09, "triangle", 0.3, slide_to=note("G4")),
    "merge": arpeggio(["A4", "A5"], 0.06, "square", 0.25),
    "spawn": tone(note("C6"), 0.06, "sine", 0.35),
    "rejected": tone(note("A2"), 0.15, "square", 0.2, slide_to=note("F2")),
    "restore": tone(note("G5"), 0.04, "triangle", 0.3),
    "victory": sequence(
        arpeggio(["C5", "E5", "G5"], 0.12), tone(note("C6"), 0.45, "square", 0.25)
    ),
    "defeat": sequence(
        arpeggio(["G4", "E4", "C4"], 0.16, "triangle", 0.35),
        tone(note("A3"), 0.5, "triangle", 0.35),
    ),
}


def loop(melody, bass, beat):
    """A loop of a melody over a bass line, one note per [beat] seconds."""
    lead = sequence(
        *(tone(note(n), beat, "square", 0.08) if n else silence(beat) for n in melody)
    )
    low = sequence(*(tone(note(n), beat * 2, "triangle", 0.18) for n in bass))
    return mix(lead, low)


# One track per context `main` names: the menus and each game.
MUSIC = {
    "menu": loop(
        ["E5", "G5", "A5", "G5", "E5", "D5", "C5", "D5"] * 4,
        ["C3", "A2", "F2", "G2"] * 4,
        0.25,
    ),
    "lines": loop(
        ["C5", "E5", "G5", "E5", "A5", "G5", "E5", "D5"] * 4,
        ["C3", "C3", "A2", "G2"] * 4,
        0.2,
    ),
    "merge": loop(
        ["A4", None, "C5", "E5", "D5", None, "C5", "B4"] * 4,
        ["A2", "F2", "C3", "E2"] * 4,
        0.22,
    ),
    "fit": loop(
        ["D5", "F5", "A5", "F5", "E5", "G5", "C6", "G5"] * 4,
        ["D3", "A2", "C3", "G2"] * 4,
        0.24,
    ),
}


def main():
    for name, samples in EFFECTS.items():
        save(f"sfx/{name}.wav", samples)
    for name, samples in MUSIC.items():
        save(f"music/{name}.wav", samples)
    print(f"wrote {len(EFFECTS)} effects and {len(MUSIC)} tracks under {ROOT}")


if __name__ == "__main__":
    main()
