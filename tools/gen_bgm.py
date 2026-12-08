#!/usr/bin/env python3
"""Generate the 3 calm looping BGM tracks (original compositions) as 16-bit mono WAV.

  bgm_lobby  : cozy music-box waltz-free lullaby, F major, 85 BPM, 8 bars 4/4
  bgm_ocean  : dreamy celesta/xylophone with water-drop echoes, C major (maj7 colours), 80 BPM
  bgm_forest : warm pastoral harp waltz, G major, 90 BPM, 16 bars 3/4

Only soft sine/triangle-like timbres with smooth ADSR. Everything is rendered into a circular
buffer (note tails and echoes wrap from the end back to the start), so the loop point is seamless.

Usage: python3 tools/gen_bgm.py  ->  audio/bgm/*.wav   (pure stdlib, no numpy)
"""
import math
import os
import random
import struct
import wave

SR = 22050
TABLE = 2048
OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio", "bgm")

NOTE = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def midi(name: str) -> int:
    """'C#5' / 'Bb4' / 'F#5' -> MIDI number."""
    n = NOTE[name[0]]
    i = 1
    while name[i] in "#b":
        n += 1 if name[i] == "#" else -1
        i += 1
    return n + (int(name[i:]) + 1) * 12


def freq(m: int) -> float:
    return 440.0 * 2 ** ((m - 69) / 12)


def table(partials):
    t = [0.0] * TABLE
    for k, a in partials:
        for i in range(TABLE):
            t[i] += a * math.sin(2 * math.pi * k * i / TABLE)
    peak = max(abs(v) for v in t)
    return [v / peak for v in t]


# timbre: wavetable partials, attack s, decay tau s (None = sustained), release s
INSTR = {
    "box":   (table([(1, 1.0), (2, 0.16), (3, 0.05), (4, 0.03)]), 0.006, 0.85, 0.25),
    "bell":  (table([(1, 1.0), (2, 0.10), (4, 0.08)]), 0.008, 0.75, 0.25),
    "harp":  (table([(1, 1.0), (2, 0.30), (3, 0.12), (4, 0.05), (5, 0.02)]), 0.007, 1.10, 0.30),
    "pad":   (table([(1, 1.0), (2, 0.06), (3, 0.03)]), 0.45, None, 0.70),
    "bass":  (table([(1, 1.0), (2, 0.08)]), 0.03, 1.40, 0.30),
}


def render(events, beats, bpm):
    spb = 60.0 / bpm
    n = int(round(beats * spb * SR))
    buf = [0.0] * n
    for start, dur, m, vel, inst in events:
        tab, att, tau, rel = INSTR[inst]
        f = freq(m)
        s0 = int(start * spb * SR)
        hold = dur * spb
        length = hold + rel if tau is None else min(hold + 1.6 * tau, 4.0)
        cnt = int(length * SR)
        step = f * TABLE / SR
        ph = 0.0
        a_n = max(1, int(att * SR))
        r_n = int(rel * SR)
        h_n = int(hold * SR)
        dec = 1.0 if tau is None else math.exp(-1.0 / (tau * SR))
        g = vel
        for i in range(cnt):
            if i < a_n:
                env = (i / a_n) ** 1.5
            else:
                env = 1.0
            if tau is not None:
                if i >= a_n:
                    g *= dec
                e = env * g
                if i > cnt - r_n:                   # gentle fade at the end of the tail
                    e *= (cnt - i) / r_n
            else:
                e = env * vel
                if i >= h_n:
                    e *= max(0.0, 1.0 - (i - h_n) / r_n)
            buf[(s0 + i) % n] += e * tab[int(ph) & (TABLE - 1)]
            ph += step
    return buf


def echo(buf, delay_s, fb, mix):
    n = len(buf)
    d = int(delay_s * SR)
    wet = [0.0] * n
    for _ in range(3):                                # circular feedback: let it settle around the loop
        for i in range(n):
            wet[i] = buf[(i - d) % n] + fb * wet[(i - d) % n]
    return [buf[i] + mix * wet[i] for i in range(n)]


def lowpass(buf, cutoff):
    a = 1.0 - math.exp(-2 * math.pi * cutoff / SR)
    y = 0.0
    out = [0.0] * len(buf)
    for _ in range(2):                                # second pass starts from the settled loop state
        for i, x in enumerate(buf):
            y += a * (x - y)
            out[i] = y
    return out


def write(name, buf, peak=0.55):
    m = max(abs(v) for v in buf) or 1.0
    k = peak / m
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v * k)) * 32767)) for v in buf))
    print(f"{path}: {len(buf) / SR:.2f}s")


def seq(text, start, inst, vel):
    """'C6:1 A5:.5 r:1 | ...' -> events (bar lines are ignored)."""
    ev, t = [], start
    for tok in text.replace("|", " ").split():
        name, d = tok.split(":")
        d = float(d)
        if name != "r":
            ev.append((t, d, midi(name), vel, inst))
        t += d
    return ev


def chord_notes(names):
    return [midi(x) for x in names.split()]


# ───────────────────────── 1) lobby: music box, 85 BPM ─────────────────────────
def lobby():
    bpm, beats = 85, 32
    ev = seq("C6:1 A5:.5 F5:.5 A5:1 C6:1 | E5:1.5 G5:.5 A5:2 | D6:1 C6:.5 Bb5:.5 A5:1 F5:1 | G5:3 r:1 |"
             "F5:1 A5:.5 D6:.5 C6:1 A5:1 | Bb5:1 D6:.5 F6:.5 D6:2 | C6:1 Bb5:.5 G5:.5 E5:1 G5:1 | F5:3 r:1",
             0, "box", 0.55)
    chords = [(0, 4, "F3 C4 F4 A4"), (4, 4, "A2 E4 A4 C5"), (8, 4, "Bb2 F4 Bb4 D5"), (12, 4, "C3 G4 C5 E5"),
              (16, 4, "D3 A4 D5 F5"), (20, 4, "Bb2 F4 Bb4 D5"), (24, 2, "G2 D4 G4 Bb4"), (26, 2, "C3 G4 C5 E5"),
              (28, 4, "F3 C4 F4 A4")]
    for st, ln, names in chords:
        root, *arp = chord_notes(names)
        ev.append((st, ln, root, 0.30, "bass"))
        pattern = [arp[0], arp[1], arp[2], arp[1]]
        for k in range(int(ln * 2)):                  # soft music-box eighth-note arpeggio
            ev.append((st + k * 0.5, 0.5, pattern[k % 4], 0.20, "box"))
        for m in arp:
            ev.append((st, ln, m - 12, 0.05, "pad"))
    buf = render(ev, beats, bpm)
    buf = echo(buf, 60 / bpm * 0.75, 0.25, 0.18)
    write("bgm_lobby", lowpass(buf, 4200))


# ───────────────────────── 2) ocean: aquarium celesta, 80 BPM ─────────────────────────
def ocean():
    bpm, beats = 80, 32
    ev = seq("E6:1.5 C6:.5 A5:1 G5:1 | B5:1.5 G5:.5 E5:2 | F5:1 A5:1 C6:1 E6:1 | D6:3 r:1 |"
             "E6:1.5 G6:.5 E6:1 C6:1 | B5:1 D6:1 G5:2 | A5:1 C6:1 B5:1 D6:1 | C6:3 r:1",
             0, "bell", 0.50)
    chords = [(0, 4, "F2 F4 A4 C5 E5"), (4, 4, "E2 E4 G4 B4 D5"), (8, 4, "D2 D4 F4 A4 C5"),
              (12, 4, "G2 G4 B4 D5 E5"), (16, 4, "F2 F4 A4 C5 E5"), (20, 4, "E2 E4 G4 B4 D5"),
              (24, 2, "D2 D4 F4 A4 C5"), (26, 2, "G2 G4 B4 D5 F5"), (28, 4, "C3 C4 E4 G4 B4")]
    rng = random.Random(7)
    for st, ln, names in chords:
        root, *tones = chord_notes(names)
        ev.append((st, ln, root, 0.26, "bass"))
        for m in tones[:3]:
            ev.append((st, ln, m, 0.06, "pad"))
        up = [m + 12 for m in tones]                  # rippling arpeggio, an octave above the pad
        for k in range(int(ln * 2)):
            ev.append((st + k * 0.5, 0.5, up[k % len(up)], 0.13, "bell"))
        for _ in range(int(ln // 2)):                 # a few high "water drop" pings on off-beats
            b = st + rng.choice([o for o in (0.75, 1.75, 2.75, 3.25) if o < ln])
            ev.append((b, 0.25, rng.choice(tones) + 24, 0.08, "bell"))
    buf = render(ev, beats, bpm)
    buf = echo(buf, 60 / bpm * 0.75, 0.38, 0.35)
    write("bgm_ocean", lowpass(buf, 3800))


# ───────────────────────── 3) forest: harp waltz, 90 BPM ─────────────────────────
def forest():
    bpm, beats = 90, 48
    ev = seq("D5:2 B4:1 | E5:2 G5:1 | F#5:1.5 E5:.5 D5:1 | B4:3 |"
             "G5:2 E5:1 | E5:1 D5:1 C5:1 | C5:1 A4:.5 D5:1.5 | G4:2 r:1 |"
             "B5:2 A5:1 | G5:2 E5:1 | G5:1.5 E5:.5 C5:1 | A5:2 F#5:1 |"
             "G5:1.5 B5:.5 D6:1 | C6:2 G5:1 | A5:1.5 F#5:1.5 | G5:2 r:1",
             0, "harp", 0.55)
    bars = ["G", "C", "D", "G", "Em", "C", "Am/D", "G", "G", "Em", "C", "D", "G", "C", "Am/D", "G"]
    shapes = {"G": "G2 D3 G3 B3", "C": "C3 G3 C4 E4", "D": "D3 A3 D4 F#4", "Em": "E2 B2 E3 G3",
              "Am": "A2 E3 A3 C4"}
    for b, name in enumerate(bars):
        st = b * 3
        parts = name.split("/")
        span = 3 / len(parts)
        for j, c in enumerate(parts):
            root, fifth, octv, third = chord_notes(shapes[c])
            t0 = st + j * span
            ev.append((t0, span, root, 0.32, "harp"))
            roll = [fifth, octv, third + 12, octv, fifth, third + 12]   # rolling harp eighths
            for k in range(1, int(span * 2)):
                ev.append((t0 + k * 0.5, 0.5, roll[(k - 1) % 6] + 12, 0.17, "harp"))
            for m in (octv, third + 12, fifth + 12):
                ev.append((t0, span, m, 0.045, "pad"))
    buf = render(ev, beats, bpm)
    buf = echo(buf, 60 / bpm, 0.22, 0.15)
    write("bgm_forest", lowpass(buf, 4500))


if __name__ == "__main__":
    lobby()
    ocean()
    forest()
