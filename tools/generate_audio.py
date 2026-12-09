"""Generates HexaBlock's sounds as WAV files and its music as OGG files.

Everything is synthesized here, so the audio needs no outside source or
license. The sound effects are short plain tones (square, triangle and sine
waves with short fades). The music is composed here too, by the team with
Claude: for each context, about two minutes of slow chords on soft pads, a
gentle bass and a sparse bell-like melody built from a pentatonic scale,
with a light reverb, so it can play for half an hour without tiring the
ear. Each track loops seamlessly: the reverb and the last chord's release
at its end are folded onto its start. Replace any file in app/assets/audio
with one of the same name and no code changes. Run from the repository
root:

    python tools/generate_audio.py

Standard library only, plus `oggenc` (vorbis-tools) on the PATH to encode
the music. Mono, 16-bit, 22,050 samples per second. The melodies come from
a seeded random generator, so every run writes the same tracks.
"""

import math
import random
import shutil
import struct
import subprocess
import tempfile
import wave
from array import array
from concurrent.futures import ProcessPoolExecutor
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
    write_wav(path, samples)


def write_wav(path, samples):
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


# The music: one track per context `main` names, the menus and each game.

BEATS_PER_BAR = 4


def frequency(midi):
    """The frequency of MIDI note [midi]; 69 is A4."""
    return 440.0 * 2 ** ((midi - 69) / 12)


def chord(*pitch_classes):
    """A chord of [pitch_classes] (C is 0), its root first."""
    return pitch_classes


def add_keys(out, start, seconds, midi, volume):
    """A soft bell-like note: a sine with a touch of its octave, struck
    gently and fading out, ringing a little past [seconds]."""
    freq = frequency(midi)
    ring = seconds + 0.6
    count = int(RATE * ring)
    begin = int(RATE * start)
    step = 2 * math.pi * freq / RATE
    sin = math.sin
    for i in range(count):
        t = i / RATE
        attack = min(1.0, t / 0.012)
        release = min(1.0, (ring - t) / 0.25)
        body = math.exp(-t / 0.9)
        sample = sin(step * i) + 0.16 * sin(2 * step * i) * math.exp(-t / 0.3)
        out[begin + i] += sample * volume * attack * release * body


def add_pad(out, start, seconds, midi, volume):
    """A warm held note: two slightly detuned sines and a soft octave,
    swelling in and out, breathing slowly."""
    freq = frequency(midi)
    release = 1.8
    count = int(RATE * (seconds + release))
    begin = int(RATE * start)
    low = 2 * math.pi * freq * 0.9985 / RATE
    high = 2 * math.pi * freq * 1.0015 / RATE
    sin = math.sin
    for i in range(count):
        t = i / RATE
        swell = min(1.0, t / 1.4)
        fade = 1.0 if t < seconds else max(0.0, 1 - (t - seconds) / release)
        breath = 1 - 0.12 * (1 - math.cos(2 * math.pi * 0.11 * (start + t)))
        sample = sin(low * i) + sin(high * i) + 0.18 * sin(2 * low * i)
        out[begin + i] += sample * volume * swell * fade * breath


def add_bass(out, start, seconds, midi, volume):
    """A round bass note: a sine with its octave, so a phone's small speaker
    still carries it, rising softly and fading."""
    freq = frequency(midi)
    count = int(RATE * (seconds + 0.3))
    begin = int(RATE * start)
    step = 2 * math.pi * freq / RATE
    sin = math.sin
    for i in range(count):
        t = i / RATE
        attack = min(1.0, t / 0.04)
        body = math.exp(-t / 1.6)
        release = min(1.0, (seconds + 0.3 - t) / 0.3)
        sample = sin(step * i) + 0.45 * sin(2 * step * i)
        out[begin + i] += sample * volume * attack * body * release


def reverb(dry, wet=0.3):
    """A small room: four damped combs and two all-pass filters, after
    Schroeder and Freeverb, mixed under the dry signal."""
    combs = [(557, 0.8), (593, 0.79), (641, 0.78), (677, 0.77)]
    damp = 0.35
    out = array("d", dry)
    room = array("d", bytes(8 * len(dry)))
    for delay, feedback in combs:
        line = array("d", bytes(8 * delay))
        index, stored = 0, 0.0
        for i, sample in enumerate(dry):
            echoed = line[index]
            stored = echoed * (1 - damp) + stored * damp
            line[index] = sample + stored * feedback
            index = (index + 1) % delay
            room[i] += echoed
    for delay in (278, 221):
        line = array("d", bytes(8 * delay))
        index = 0
        for i, sample in enumerate(room):
            echoed = line[index]
            line[index] = sample + echoed * 0.5
            index = (index + 1) % delay
            room[i] = echoed - sample * 0.5
    for i, sample in enumerate(room):
        out[i] += sample * wet * 0.25
    return out


# Gentle rhythms, as (beat, beats) inside a bar; an empty bar rests.
SPARSE = [[(0, 3)], [(0, 2), (2, 2)], [(1, 3)], [(0, 4)], []]
FLOWING = [
    [(0, 1.5), (1.5, 0.5), (2, 2)],
    [(0, 1), (1, 1), (2, 2)],
    [(0, 2), (2, 1), (3, 1)],
    [(0.5, 1.5), (2, 2)],
    [(0, 3), (3, 1)],
]


def phrase(rng, chords, scale, rhythms, low, high):
    """Four bars of melody over [chords]: notes of the pentatonic [scale]
    between [low] and [high], mostly steps, a chord tone on the bar's
    strong beats, and a long chord tone to close."""
    notes, previous = [], (low + high) // 2
    for bar, harmony in enumerate(chords):
        rhythm = rng.choice(rhythms)
        if bar == len(chords) - 1:
            rhythm = [(0, 4)] if rhythm else []
        for beat, beats in rhythm:
            strong = beat in (0, 2)
            allowed = [
                m for m in range(low, high + 1)
                if m % 12 in (harmony if strong else scale + list(harmony))
                and (m % 12 in scale or m % 12 in harmony[:3])
            ]
            weights = [
                0.3 if m == previous else 1 / (1 + abs(m - previous)) ** 2
                for m in allowed
            ]
            previous = rng.choices(allowed, weights)[0]
            notes.append((bar * BEATS_PER_BAR + beat, beats, previous))
    return notes


def varied(rng, notes, chords, scale, rhythms, low, high):
    """[notes] again with their last bar written anew."""
    last = (len(chords) - 1) * BEATS_PER_BAR
    ending = phrase(rng, chords, scale, rhythms, low, high)
    return [n for n in notes if n[0] < last] + [n for n in ending if n[0] >= last]


def compose(name, bpm, scale, verse, bridge, seed):
    """[name]'s track: eight four-bar sections over the [verse] and
    [bridge] progressions, its melodies drawn from [seed]."""
    rng = random.Random(seed)
    beat = 60 / bpm
    low, high = 64, 79
    plan = [verse, verse, verse, verse, bridge, bridge, verse, verse]
    quiet = phrase(rng, verse, scale, SPARSE, low, high)
    theme = phrase(rng, verse, scale, FLOWING, low, high)
    answer = phrase(rng, bridge, scale, FLOWING, low, high)
    melodies = [
        quiet,
        varied(rng, quiet, verse, scale, SPARSE, low, high),
        theme,
        varied(rng, theme, verse, scale, FLOWING, low, high),
        answer,
        varied(rng, answer, bridge, scale, FLOWING, low, high),
        theme,
        [n for n in quiet if n[0] < 2 * BEATS_PER_BAR],
    ]
    bar_seconds = beat * BEATS_PER_BAR
    length = int(RATE * bar_seconds * 4 * len(plan))
    tail = int(RATE * 6)
    out = array("d", bytes(8 * (length + tail)))
    for section, (chords, melody) in enumerate(zip(plan, melodies)):
        section_start = section * 4 * bar_seconds
        for bar, harmony in enumerate(chords):
            start = section_start + bar * bar_seconds
            for pitch_class in harmony:
                midi = 53 + (pitch_class - 53) % 12
                add_pad(out, start, bar_seconds, midi, 0.035)
            root = 40 + (harmony[0] - 40) % 12
            add_bass(out, start, bar_seconds * 0.5, root, 0.16)
            fifth = root + 7 if root + 7 <= 52 else root - 5
            add_bass(out, start + bar_seconds * 0.5, bar_seconds * 0.5, fifth, 0.1)
            if section in (2, 3, 5, 6):
                for offbeat in range(BEATS_PER_BAR):
                    tone_class = harmony[(bar + offbeat) % len(harmony)]
                    midi = 76 + (tone_class - 76) % 12
                    add_keys(out, start + (offbeat + 0.5) * beat, beat * 0.5, midi, 0.025)
        for at, beats, midi in melody:
            add_keys(out, section_start + at * beat, beats * beat, midi, 0.12)
    wet = reverb(out)
    for i in range(tail):
        wet[i] += wet[length + i]
    del wet[length:]
    # Softer than the sound effects: about -21 dBFS on average.
    level = math.sqrt(sum(s * s for s in wet) / len(wet))
    return name, [s * 0.09 / level for s in wet]


C, CS, D, DS, E, F, FS, G, GS, A, AS, B = range(12)

TRACKS = [
    # The menus: warm and open, in C major.
    ("menu", 72, [C, D, E, G, A],
     [chord(C, E, G, B), chord(A, C, E, G), chord(F, A, C, E), chord(G, B, D, E)],
     [chord(F, A, C, E), chord(G, B, D, E), chord(E, G, B, D), chord(A, C, E, G)],
     11),
    # Lines: unhurried, in F major.
    ("lines", 76, [F, G, A, C, D],
     [chord(F, A, C, E), chord(D, F, A, C), chord(AS, D, F, A), chord(C, E, G, A)],
     [chord(G, AS, D, F), chord(C, E, G, A), chord(A, C, E, G), chord(D, F, A, C)],
     23),
    # Merge: calm and a little wistful, in A minor.
    ("merge", 70, [A, C, D, E, G],
     [chord(A, C, E, G), chord(F, A, C, E), chord(C, E, G, B), chord(G, B, D, E)],
     [chord(D, F, A, C), chord(A, C, E, G), chord(F, A, C, E), chord(E, G, B, D)],
     37),
    # Fit: slow and dreamy for thinking, in D major.
    ("fit", 66, [D, E, FS, A, B],
     [chord(D, FS, A, CS), chord(B, D, FS, A), chord(G, B, D, FS), chord(A, CS, E, FS)],
     [chord(E, G, B, D), chord(A, CS, E, FS), chord(FS, A, CS, E), chord(B, D, FS, A)],
     41),
]


def encode(name, samples):
    """Writes [samples] as music/[name].ogg through a temporary WAV."""
    with tempfile.TemporaryDirectory() as folder:
        wav = Path(folder) / f"{name}.wav"
        write_wav(wav, samples)
        target = ROOT / "music" / f"{name}.ogg"
        target.parent.mkdir(parents=True, exist_ok=True)
        subprocess.run(
            # A fixed stream serial, so a run writes the same bytes.
            ["oggenc", "--quiet", "-q", "3", "--serial", "1", "-o", str(target), str(wav)],
            check=True,
        )


def build(track):
    return compose(*track)


def main():
    for name, samples in EFFECTS.items():
        save(f"sfx/{name}.wav", samples)
    if shutil.which("oggenc") is None:
        raise SystemExit(
            f"wrote {len(EFFECTS)} effects; oggenc (vorbis-tools) is needed "
            "to encode the music"
        )
    with ProcessPoolExecutor() as pool:
        for name, samples in pool.map(build, TRACKS):
            encode(name, samples)
    print(f"wrote {len(EFFECTS)} effects and {len(TRACKS)} tracks under {ROOT}")


if __name__ == "__main__":
    main()
