"""Generates HexaBlock's sounds as WAV files and its music as OGG files.

Everything is synthesized here, so the audio needs no outside source or
license. The sound effects are short plain tones (square, triangle and sine
waves with short fades). The music is composed here too, by the team with
Claude, in the styles the team picked from a page of proposals: synthwave
for the menus, soft chiptune for Lines, a lo-fi beat for Merge and an
acoustic strum for Fit. Each track runs about two minutes: a quiet opening,
a theme, an answer over a second progression, the theme again and a
thinning close, on band-limited synthesizers, a soft electric piano,
plucked strings and soft drums, with a light reverb. It loops seamlessly:
the reverb and every note still ringing at its end are folded onto its
start. Replace any file in app/assets/audio with one of the same name and
no code changes. Run from the repository root:

    python tools/generate_audio.py

Standard library only, plus `oggenc` (vorbis-tools) on the PATH to encode
the music. Mono, 16-bit, 22,050 samples per second. The melodies and the
drums' noise come from seeded generators, so every run writes the same
files.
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
from itertools import repeat
from operator import add, mul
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


# The music: one track per context `main` names, the menus and each game, in
# the styles the member picked from the proposals page: synthwave for the
# menus, soft chiptune for Lines, a lo-fi beat for Merge and an acoustic
# strum for Fit. Each instrument is a small synthesizer below; every note
# is rendered once at full volume and reused, so a track renders in seconds.

BEATS_PER_BAR = 4
TABLE_SIZE = 2048
NYQUIST = RATE / 2


def frequency(midi):
    """The frequency of MIDI note [midi]; 69 is A4."""
    return 440.0 * 2 ** ((midi - 69) / 12)


def zeros(count):
    return array("d", bytes(8 * count))


_tables = {}


def wavetable(shape, freq, cutoff):
    """One cycle of a band-limited [shape] at [freq]: its harmonics, softly
    rolled off above [cutoff] and none past the Nyquist frequency, so no
    wave buzzes or aliases."""
    top = max(1, int(min(NYQUIST * 0.9, cutoff * 4) / freq))
    key = (shape, top, round(cutoff / freq, 2))
    if key in _tables:
        return _tables[key]
    partials = []
    for n in range(1, top + 1):
        soft = 1 / (1 + (n * freq / cutoff) ** 2)
        if shape == "saw":
            partials.append((n, soft / n))
        elif shape == "square" and n % 2:
            partials.append((n, soft / n))
        elif shape == "triangle" and n % 2:
            partials.append((n, soft * (-1) ** (n // 2) / n**2))
        elif shape == "round" and n <= 2:
            partials.append((n, 1.0 if n == 1 else 0.35))
        elif shape == "sine" and n == 1:
            partials.append((1, 1.0))
    cycle = [
        sum(a * math.sin(2 * math.pi * n * i / TABLE_SIZE) for n, a in partials)
        for i in range(TABLE_SIZE)
    ]
    peak = max(abs(s) for s in cycle) or 1.0
    _tables[key] = array("d", (s / peak for s in cycle))
    return _tables[key]


def tone(shape, freq, seconds, attack, tau, sustain, release, cutoff=4000,
         vibrato=0.0, detune=1.0, pump=0.0):
    """A held note of [shape]: a linear [attack], a fall toward [sustain]
    with time constant [tau], a linear [release] after [seconds]. With
    [vibrato] cents it wavers after a moment; with [pump] beats it dips at
    each beat and swells back, as a side-chained pad does."""
    freq *= detune
    table = wavetable(shape, freq, cutoff)
    count = int(RATE * (seconds + release))
    held = int(RATE * seconds)
    rise = max(1, int(RATE * attack))
    fall = math.exp(-1 / (tau * RATE))
    out = zeros(count)
    phase, step = 0.0, freq * TABLE_SIZE / RATE
    level, mask = 0.0, TABLE_SIZE - 1
    beat_samples = pump * RATE
    for i in range(count):
        if i < rise:
            level = i / rise
        elif i < held:
            level = sustain + (level - sustain) * fall
        else:
            level *= 1 - 1 / max(1, int(RATE * release) - (i - held))
        gain = level
        if pump:
            into = (i % beat_samples) / beat_samples
            gain *= 0.3 + 0.7 * min(1.0, into / 0.6)
        wobble = 1.0
        if vibrato and i > RATE * 0.15:
            wobble = 2 ** (vibrato / 1200 * math.sin(2 * math.pi * 5.2 * i / RATE))
        out[i] = table[int(phase) & mask] * gain
        phase += step * wobble
    return out


def electric_piano(freq, seconds):
    """A soft electric piano: a sine whose own frequency modulates it, bright
    when struck and mellowing as it rings."""
    count = int(RATE * (seconds + 0.12))
    out = zeros(count)
    held = int(RATE * seconds)
    w = 2 * math.pi * freq / RATE
    sin, exp = math.sin, math.exp
    for i in range(count):
        t = i / RATE
        index = 0.15 + 1.45 * exp(-t / 0.25)
        amp = min(1.0, t / 0.006) * exp(-t / 0.9)
        if i > held:
            amp *= max(0.0, 1 - (i - held) / (RATE * 0.12))
        out[i] = sin(w * i + index * sin(w * i)) * amp
    return out


def pluck(freq, seconds, damping, cutoff, seed):
    """A plucked string, after Karplus and Strong: a burst of noise fed back
    through a short delay and a gentle average, then a soft low-pass."""
    count = int(RATE * seconds)
    period = max(2, round(RATE / freq))
    rng = random.Random(seed)
    out = zeros(count)
    for i in range(min(period, count)):
        out[i] = rng.uniform(-1, 1)
    for i in range(1, min(period, count)):
        out[i] = 0.5 * (out[i] + out[i - 1])
    for i in range(period, count):
        out[i] = damping * 0.5 * (out[i - period] + out[i - period - 1])
    lowpass(out, cutoff)
    fade = int(RATE * 0.08)
    for i in range(max(0, count - fade), count):
        out[i] *= (count - i) / fade
    return out


def lowpass(samples, cutoff):
    a = 1 - math.exp(-2 * math.pi * cutoff / RATE)
    y = 0.0
    for i, x in enumerate(samples):
        y += a * (x - y)
        samples[i] = y


def bandpass(samples, centre, q):
    """An RBJ band-pass with 0 dB at [centre]."""
    w0 = 2 * math.pi * centre / RATE
    alpha = math.sin(w0) / (2 * q)
    a0, a1, a2 = 1 + alpha, -2 * math.cos(w0), 1 - alpha
    b0, b2 = alpha / a0, -alpha / a0
    a1, a2 = a1 / a0, a2 / a0
    x1 = x2 = y1 = y2 = 0.0
    for i, x in enumerate(samples):
        y = b0 * x + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1, y2, y1 = x1, x, y1, y
        samples[i] = y


def noise(seconds, seed):
    rng = random.Random(seed)
    return array("d", (rng.uniform(-1, 1) for _ in range(int(RATE * seconds))))


def decay(samples, attack, tau):
    rise = max(1, int(RATE * attack))
    fall = math.exp(-1 / (tau * RATE))
    level = 0.0
    for i in range(len(samples)):
        level = i / rise if i < rise else level * fall
        samples[i] *= level
    return samples


def kick():
    out = zeros(int(RATE * 0.45))
    phase = 0.0
    for i in range(len(out)):
        t = i / RATE
        phase += 2 * math.pi * (42 + 88 * math.exp(-t / 0.045)) / RATE
        out[i] = math.sin(phase) * math.exp(-t / 0.11)
    return out


def snare(seed):
    body = noise(0.3, seed)
    bandpass(body, 1800, 0.7)
    decay(body, 0.002, 0.06)
    ring = tone("triangle", 190, 0.12, 0.002, 0.03, 0.0, 0.02)
    for i in range(len(ring)):
        body[i] += ring[i] * 0.5
    return body


def brush(seed):
    out = noise(0.45, seed)
    bandpass(out, 2600, 0.5)
    return decay(out, 0.03, 0.12)


def hat(seed):
    out = noise(0.08, seed)
    smooth = array("d", out)
    lowpass(smooth, 6500)
    for i in range(len(out)):
        out[i] -= smooth[i]
    return decay(out, 0.001, 0.018)


_notes = {}


def cached(key, render):
    if key not in _notes:
        _notes[key] = render()
    return _notes[key]


def drum(name, hit):
    """One of four takes of drum [name], so repeated hits vary a little."""
    seed = {"kick": 1, "snare": 2, "brush": 3, "hat": 4}[name] * 10 + hit % 4
    makers = {"kick": lambda: kick(), "snare": lambda: snare(seed),
              "brush": lambda: brush(seed), "hat": lambda: hat(seed)}
    return cached(("drum", name, hit % 4), makers[name])


class Mix:
    """The track being written: a dry bus and a send to the reverb."""

    def __init__(self, seconds):
        self.dry = zeros(int(RATE * seconds))
        self.send = zeros(int(RATE * seconds))

    def add(self, sound, at, gain, wet=0.0):
        start = int(at * RATE)
        end = min(len(self.dry), start + len(sound))
        if end <= start:
            return
        part = sound[: end - start]
        self.dry[start:end] = array(
            "d", map(add, self.dry[start:end], map(mul, part, repeat(gain)))
        )
        if wet:
            self.send[start:end] = array(
                "d",
                map(add, self.send[start:end], map(mul, part, repeat(gain * wet))),
            )


def room(send):
    """A small room on the reverb send: four damped combs and two all-pass
    filters, after Schroeder and Freeverb."""
    combs = [(557, 0.8), (593, 0.79), (641, 0.78), (677, 0.77)]
    damp = 0.35
    out = zeros(len(send))
    for delay, feedback in combs:
        line = zeros(delay)
        index, stored = 0, 0.0
        for i, sample in enumerate(send):
            echoed = line[index]
            stored = echoed * (1 - damp) + stored * damp
            line[index] = sample + stored * feedback
            index = (index + 1) % delay
            out[i] += echoed * 0.25
    for delay in (278, 221):
        line = zeros(delay)
        index = 0
        for i, sample in enumerate(out):
            echoed = line[index]
            line[index] = sample + echoed * 0.5
            index = (index + 1) % delay
            out[i] = echoed - sample * 0.5
    return out


# Melody rhythms, as (beat, beats) inside a bar; an empty bar rests.
SPARSE = [[(0, 3)], [(0, 2), (2, 2)], [(1, 3)], [(0, 4)], []]
FLOWING = [
    [(0, 1.5), (1.5, 0.5), (2, 2)],
    [(0, 1), (1, 1), (2, 2)],
    [(0, 2), (2, 1), (3, 1)],
    [(0.5, 1.5), (2, 2)],
    [(0, 3), (3, 1)],
]
BOUNCY = [
    [(0, 0.5), (0.5, 0.5), (1, 1), (2, 0.5), (2.5, 0.5), (3, 1)],
    [(0, 1), (1.5, 0.5), (2, 1), (3, 0.5), (3.5, 0.5)],
    [(0, 1.5), (1.5, 0.5), (2, 2)],
    [(0, 0.5), (1, 0.5), (2, 1.5)],
]


def phrase(rng, chords, scale, rhythms, low, high):
    """Four bars of melody over [chords], one list of (beat, beats, midi)
    per bar: notes of the pentatonic [scale] between [low] and [high],
    mostly steps, a chord tone on each bar's strong beats, and a long
    chord tone to close."""
    bars, previous = [], (low + high) // 2
    for bar, (_, voicing) in enumerate(chords):
        rhythm = rng.choice(rhythms)
        if bar == len(chords) - 1:
            rhythm = [(0, 3)] if rhythm else []
        tones = {m % 12 for m in voicing}
        notes = []
        for beat, beats in rhythm:
            strong = beat in (0, 2)
            allowed = [
                m for m in range(low, high + 1)
                if (m % 12 in tones if strong else m % 12 in scale)
            ]
            weights = [
                0.3 if m == previous else 1 / (1 + abs(m - previous)) ** 2
                for m in allowed
            ]
            previous = rng.choices(allowed, weights)[0]
            notes.append((beat, beats, previous))
        bars.append(notes)
    return bars


def varied(rng, bars, chords, scale, rhythms, low, high):
    """[bars] again with their last bar written anew."""
    return bars[:3] + phrase(rng, chords, scale, rhythms, low, high)[3:]


# Each section: (progression, melody, drums 0-2, extras on). The last one
# thins out into the first, so the loop flows on.
ARRANGEMENT = [
    ("verse", "quiet", 1, False),
    ("verse", "theme", 2, False),
    ("verse", "theme again", 2, True),
    ("bridge", "answer", 2, True),
    ("bridge", "answer again", 2, False),
    ("verse", "theme", 2, True),
    ("verse", "none", 1, False),
    ("verse", "theme again", 2, True),
    ("bridge", "answer", 2, True),
    ("bridge", "answer again", 1, False),
    ("verse", "theme", 2, False),
]
OUTRO = ("verse", "quiet", 1, False)


class Bar:
    """Where one bar starts, its beat's length, and its swing: the second
    eighth of each beat falls at [swing] of the beat (0.5 is straight)."""

    def __init__(self, start, beat, swing):
        self.start, self.beat, self.swing = start, beat, swing

    def at(self, beat):
        whole = math.floor(beat)
        part = beat - whole
        return self.start + (whole + (self.swing if part == 0.5 else part)) * self.beat


def synthwave(mix, bar, chord, melody, drums, extras, index):
    bass, voicing = chord
    beat = bar.beat
    for b in range(4):
        if drums == 2 or b % 2 == 0:
            mix.add(drum("kick", index * 4 + b), bar.at(b), 0.5 if drums == 2 else 0.42)
    if drums == 2:
        for b in (1, 3):
            mix.add(drum("snare", index * 2 + b), bar.at(b), 0.24, 0.4)
    for e in range(8):
        at = bar.at(e / 2)
        if e % 2:
            mix.add(drum("hat", index * 8 + e), at, 0.07)
        midi = bass + (12 if e % 2 else 0)
        mix.add(cached(("synth bass", midi, round(beat, 3)), lambda: tone(
            "saw", frequency(midi), beat * 0.45, 0.005, 0.18, 0.0, 0.05, cutoff=380)),
            at, 0.14)
        if extras:
            note = voicing[(e + index) % len(voicing)] + 12
            mix.add(cached(("synth arp", note, round(beat, 3)), lambda: tone(
                "saw", frequency(note), beat * 0.3, 0.005, 0.18, 0.0, 0.05,
                cutoff=1800)), at, 0.03, 0.15)
    for midi in voicing:
        for detune in (0.9954, 1.0046):
            mix.add(cached(("synth pad", midi, detune, round(beat, 3)), lambda: tone(
                "saw", frequency(midi), beat * 4, 0.4, 2.0, 1.0, 0.6, cutoff=950,
                detune=detune, pump=beat)), bar.start, 0.02, 0.3)
    for b, beats, midi in melody:
        mix.add(cached(("synth lead", midi, beats, round(beat, 3)), lambda: tone(
            "square", frequency(midi), beats * beat, 0.01, 1.5, 0.6, 0.07,
            cutoff=1500, vibrato=5)), bar.at(b), 0.05, 0.18)


def chiptune(mix, bar, chord, melody, drums, extras, index):
    bass, voicing = chord
    beat = bar.beat
    mix.add(drum("kick", index * 2), bar.at(0), 0.55 if drums == 2 else 0.45)
    if drums == 2:
        mix.add(drum("kick", index * 2 + 1), bar.at(2), 0.55)
        for b in (1, 3):
            mix.add(drum("snare", index * 2 + b), bar.at(b), 0.14, 0.1)
    for e in range(8):
        at = bar.at(e / 2)
        if e % 2:
            mix.add(drum("hat", index * 8 + e), at, 0.07)
        midi = bass + (12 if e % 2 else 0)
        mix.add(cached(("chip bass", midi, round(beat, 3)), lambda: tone(
            "triangle", frequency(midi), beat * 0.4, 0.005, 0.5, 0.6, 0.03)), at, 0.18)
        note = voicing[e % len(voicing)] + 12
        mix.add(cached(("chip arp", note, round(beat, 3)), lambda: tone(
            "square", frequency(note), beat * 0.3, 0.01, 1.5, 0.8, 0.07,
            cutoff=1300)), at, 0.028 if extras else 0.02, 0.18)
    for b, beats, midi in melody:
        mix.add(cached(("chip lead", midi, beats, round(beat, 3)), lambda: tone(
            "square", frequency(midi), beats * beat * 0.9, 0.01, 1.5, 0.7, 0.07,
            cutoff=1700, vibrato=5)), bar.at(b), 0.06, 0.18)


def lofi(mix, bar, chord, melody, drums, extras, index):
    bass, voicing = chord
    beat = bar.beat
    mix.add(drum("kick", index * 2), bar.at(0), 0.8 if drums == 2 else 0.6)
    if drums == 2:
        mix.add(drum("kick", index * 2 + 1), bar.at(2.5), 0.45)
        for b in (1, 3):
            mix.add(drum("snare", index * 2 + b), bar.at(b), 0.3, 0.25)
    for e in range(8):
        mix.add(drum("hat", index * 8 + e), bar.at(e / 2), 0.07 if e % 2 else 0.12)
    for k, midi in enumerate(voicing):
        mix.add(cached(("keys", midi, round(beat * 3.3, 3)), lambda: electric_piano(
            frequency(midi), beat * 3.3)), bar.at(0) + k * 0.014, 0.06, 0.22)
    if index % 2 and extras:
        for midi in voicing[1:]:
            mix.add(cached(("keys", midi, round(beat * 1.2, 3)), lambda: electric_piano(
                frequency(midi), beat * 1.2)), bar.at(2.5), 0.035, 0.22)
    for at, midi, beats, gain in ((0, bass, 1.4, 0.3), (2.5, bass + 7, 0.9, 0.2)):
        mix.add(cached(("lofi bass", midi, beats, round(beat, 3)), lambda: tone(
            "round", frequency(midi), beats * beat, 0.02, 1.2, 0.0, 0.06)), bar.at(at), gain)
    for b, beats, midi in melody:
        mix.add(cached(("keys", midi, round(beats * beat, 3)), lambda: electric_piano(
            frequency(midi), beats * beat)), bar.at(b), 0.1, 0.22)


STRUM = [(0, False), (1, False), (1.5, True), (2.5, True), (3, False), (3.5, True)]


def acoustic(mix, bar, chord, melody, drums, extras, index):
    bass, voicing = chord
    beat = bar.beat
    if drums == 2:
        for b in (0, 2):
            mix.add(drum("kick", index * 2 + b), bar.at(b), 0.55)
    for b in (1, 3):
        mix.add(drum("brush", index * 2 + b), bar.at(b), 0.18 if drums == 2 else 0.12, 0.3)
    for at, up in STRUM:
        strings = voicing[-3:][::-1] if up else voicing
        for k, midi in enumerate(strings):
            mix.add(cached(("string", midi), lambda: pluck(
                frequency(midi), 1.1, 0.995, 3600, midi)),
                bar.at(at) + k * 0.016, 0.035 if up else 0.055, 0.2)
    for at, midi, gain in ((0, bass, 0.28), (2, bass + 7, 0.2)):
        mix.add(cached(("bass string", midi), lambda: pluck(
            frequency(midi), 1.2, 0.992, 900, midi + 1)), bar.at(at), gain)
    for b, beats, midi in melody:
        mix.add(cached(("whistle", midi, round(beats * beat, 3)), lambda: tone(
            "sine", frequency(midi), beats * beat, 0.07, 2.5, 0.8, 0.12,
            vibrato=7)), bar.at(b), 0.055, 0.3)


C, CS, D, DS, E, F, FS, G, GS, A, AS, B = range(12)

# name, bpm, swing, sections, scale, rhythms, melody range, verse, bridge,
# the bar's instruments, seed.
TRACKS = [
    # The menus: synthwave, the neon look in sound, in A minor.
    ("menu", 96, 0.5, 11, [A, C, D, E, G], FLOWING, (64, 79),
     [(45, [57, 60, 64, 67]), (41, [57, 60, 64, 65]),
      (36, [55, 60, 64, 67]), (43, [55, 59, 62, 67])],
     [(41, [57, 60, 64, 65]), (43, [55, 59, 62, 67]),
      (40, [55, 59, 62, 64]), (45, [57, 60, 64, 67])],
     synthwave, 13),
    # Lines: soft chiptune for quick, bright moves, in C major.
    ("lines", 112, 0.5, 12, [C, D, E, G, A], BOUNCY, (67, 81),
     [(36, [60, 64, 67]), (45, [57, 60, 64]), (41, [57, 60, 65]), (43, [55, 59, 62])],
     [(41, [57, 60, 65]), (43, [55, 59, 62]), (40, [55, 59, 64]), (45, [57, 60, 64])],
     chiptune, 9),
    # Merge: a lo-fi beat for long, thoughtful sessions, in C major.
    ("merge", 80, 0.62, 9, [C, D, E, G, A], FLOWING, (67, 79),
     [(38, [53, 57, 60, 64]), (43, [53, 57, 59, 64]),
      (36, [52, 55, 59, 62]), (45, [55, 59, 60, 64])],
     [(41, [52, 57, 60, 64]), (40, [55, 59, 62, 64]),
      (38, [53, 57, 60, 64]), (43, [53, 57, 59, 64])],
     lofi, 5),
    # Fit: an acoustic strum, friendly and unhurried, in D major.
    ("fit", 92, 0.55, 11, [D, E, FS, A, B], SPARSE + FLOWING[:3], (69, 81),
     [(38, [50, 54, 57, 62, 66]), (35, [47, 54, 59, 62, 66]),
      (43, [50, 55, 59, 62, 67]), (45, [52, 57, 61, 64, 69])],
     [(43, [50, 55, 59, 62, 67]), (45, [52, 57, 61, 64, 69]),
      (42, [49, 54, 57, 61, 66]), (35, [47, 54, 59, 62, 66])],
     acoustic, 43),
]


# How loud every track sounds through a phone speaker: about -31 dBFS once
# the bass a small speaker cannot play is taken away.
HEARD_LEVEL = 0.028


def heard_level(track):
    """The track's average level as a phone's small speaker plays it: below
    about 350 Hz such a speaker gives almost nothing, so a bass-heavy track
    sounds quieter than its plain level says, and a guitar louder. Matching
    this level, rather than the plain one, makes the four tracks sound
    equally loud on a phone."""
    w0 = 2 * math.pi * 350 / RATE
    alpha = math.sin(w0) / (2 * 0.707)
    cos = math.cos(w0)
    a0 = 1 + alpha
    b0, b1, a1, a2 = (1 + cos) / 2 / a0, -(1 + cos) / a0, -2 * cos / a0, (1 - alpha) / a0
    heard = array("d", track)
    for _ in range(2):
        x1 = x2 = y1 = y2 = 0.0
        for i, x in enumerate(heard):
            y = b0 * x + b1 * x1 + b0 * x2 - a1 * y1 - a2 * y2
            x2, x1, y2, y1 = x1, x, y1, y
            heard[i] = y
    return math.sqrt(sum(s * s for s in heard) / len(heard))


def compose(name, bpm, swing, sections, scale, rhythms, span, verse, bridge,
             play, seed):
    """[name]'s track: [sections] four-bar sections of the arrangement, the
    last thinning into the first; the reverb and every note still ringing
    at the end are folded onto the start, so the loop has no seam."""
    rng = random.Random(seed)
    low, high = span
    quiet = phrase(rng, verse, scale, SPARSE, low, high)
    theme = phrase(rng, verse, scale, rhythms, low, high)
    answer = phrase(rng, bridge, scale, rhythms, low, high)
    melodies = {
        "quiet": quiet,
        "theme": theme,
        "theme again": varied(rng, theme, verse, scale, rhythms, low, high),
        "answer": answer,
        "answer again": varied(rng, answer, bridge, scale, rhythms, low, high),
        "none": [[], [], [], []],
    }
    progressions = {"verse": verse, "bridge": bridge}
    plan = ARRANGEMENT[: sections - 1] + [OUTRO]
    beat = 60 / bpm
    bar_seconds = beat * BEATS_PER_BAR
    length = int(RATE * bar_seconds * 4 * len(plan))
    tail = int(RATE * 6)
    mix = Mix((length + tail) / RATE)
    for section, (chords, melody, drums, extras) in enumerate(plan):
        for k, chord in enumerate(progressions[chords]):
            index = section * 4 + k
            bar = Bar(index * bar_seconds, beat, swing)
            play(mix, bar, chord, melodies[melody][k], drums, extras, index)
    wet = room(mix.send)
    track = array("d", map(add, mix.dry, wet))
    for i in range(tail):
        track[i] += track[length + i]
    del track[length:]
    # As loud as the other tracks through a phone's small speaker, under the
    # sound effects; rare peaks are rounded off rather than clipped.
    gain = HEARD_LEVEL / heard_level(track)
    scaled = (s * gain for s in track)
    return name, [s if abs(s) < 0.7 else math.copysign(0.7 + 0.3 * math.tanh((abs(s) - 0.7) / 0.3), s) for s in scaled]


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
