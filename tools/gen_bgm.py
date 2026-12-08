#!/usr/bin/env python3
"""Generate the 3 calm looping BGM tracks (original compositions) as 16-bit mono WAV.

  bgm_lobby  : F major, 72 BPM, 8 bars 4/4  — warm chord pad + soft keys melody
  bgm_ocean  : C major (maj7 colours), 64 BPM, 8 bars 4/4 — dreamy pad, sparse melody, long echo
  bgm_forest : G major, 84 BPM, 12 bars 3/4 — pad + low waltz arpeggio + gentle melody

Sound design (no hard "ding" tones):
  * every track = warm low chord pad (detuned sines, 0.7s attack) + bass + soft melody on top
  * every note attack >= 0.06s, smooth exponential decay / release
  * 2x cascaded biquad low-pass at 1300 Hz (< 1500 Hz) over the whole mix
  * Schroeder reverb + dotted-eighth delay
  * loop is seamless: notes wrap around a circular buffer; filters/reverb are run over
    several copies of the loop and only the last (steady-state) copy is kept.

Usage: python3 tools/gen_bgm.py  ->  audio/bgm/*.wav   (pure stdlib, no numpy)
"""
import math
import os
import random
import struct
import wave

SR = 22050
OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio", "bgm")
NOTE = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
TAU = 2.0 * math.pi


def midi(name: str) -> int:
    n = NOTE[name[0]]
    i = 1
    while name[i] in "#b":
        n += 1 if name[i] == "#" else -1
        i += 1
    return n + (int(name[i:]) + 1) * 12


def hz(m: int) -> float:
    return 440.0 * 2 ** ((m - 69) / 12)


# instrument: partials [(harmonic, amp, detune_cents)], attack, decay tau (None = sustain), release
INSTR = {
    "pad":  ([(1, 1.0, -6), (1, 1.0, 6), (2, 0.12, 0)], 0.70, None, 1.10),
    "bass": ([(1, 1.0, 0), (2, 0.10, 0)], 0.08, 2.20, 0.45),
    "keys": ([(1, 1.0, 0), (2, 0.22, 2), (3, 0.05, 0)], 0.06, 1.30, 0.40),
    "arp":  ([(1, 1.0, 0), (2, 0.15, 0)], 0.07, 0.90, 0.35),
}


def render(events, total_beats, bpm):
    spb = 60.0 / bpm
    n = int(round(total_beats * spb * SR))
    buf = [0.0] * n
    for start, dur, m, vel, inst in events:
        partials, att, tau, rel = INSTR[inst]
        f0 = hz(m)
        hold = dur * spb
        length = int((hold + rel) * SR)
        s0 = int(round(start * spb * SR))
        a_n = max(1, int(att * SR))
        h_n = int(hold * SR)
        r_n = max(1, int(rel * SR))
        incs = [(TAU * f0 * k * 2 ** (c / 1200.0) / SR, a) for k, a, c in partials]
        norm = 1.0 / sum(a for _, a, _ in partials)
        dec = math.exp(-1.0 / (tau * SR)) if tau else 1.0
        env_d = 1.0
        rel_from = None
        for i in range(length):
            if i < a_n:
                e = 0.5 - 0.5 * math.cos(math.pi * i / a_n)      # rounded attack
            else:
                e = 1.0
            e *= env_d
            env_d *= dec
            if i >= h_n:
                if rel_from is None:
                    rel_from = e
                r = (i - h_n) / r_n
                e = rel_from * (1.0 - r) * (1.0 - r)
            if e < 1e-5 and i > a_n:
                if i >= h_n:
                    break
                continue
            s = 0.0
            for inc, a in incs:
                s += a * math.sin(inc * i)
            buf[(s0 + i) % n] += vel * e * s * norm
    return buf


def steady(buf, fn, copies=3):
    """Run a stateful effect over `copies` repeats of the loop and keep the last one."""
    n = len(buf)
    out = fn(buf * copies)
    return out[-n:]


def lowpass(x, fc, q=0.707):
    w = TAU * fc / SR
    alpha = math.sin(w) / (2 * q)
    cw = math.cos(w)
    b0 = (1 - cw) / 2
    b1 = 1 - cw
    b2 = b0
    a0 = 1 + alpha
    a1 = -2 * cw
    a2 = 1 - alpha
    b0, b1, b2, a1, a2 = b0 / a0, b1 / a0, b2 / a0, a1 / a0, a2 / a0
    y = [0.0] * len(x)
    x1 = x2 = y1 = y2 = 0.0
    for i, v in enumerate(x):
        o = b0 * v + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1, y2, y1 = x1, v, y1, o
        y[i] = o
    return y


def reverb(x, wet=0.28, fb=0.80, damp=0.35):
    combs = [557, 593, 641, 677]
    aps = [278, 113]
    out = [0.0] * len(x)
    for d in combs:
        line = [0.0] * d
        idx = 0
        lp = 0.0
        for i, v in enumerate(x):
            o = line[idx]
            lp = o * (1 - damp) + lp * damp
            line[idx] = v + lp * fb
            idx = (idx + 1) % d
            out[i] += o * 0.25
    for d in aps:
        line = [0.0] * d
        idx = 0
        for i, v in enumerate(out):
            b = line[idx]
            o = -v + b
            line[idx] = v + b * 0.5
            idx = (idx + 1) % d
            out[i] = o
    return [a * (1 - wet) + b * wet for a, b in zip(x, out)]


def delay(x, secs, fb, mix):
    d = int(secs * SR)
    y = list(x)
    for i in range(d, len(y)):
        y[i] += y[i - d] * fb
    return [a * (1 - mix) + b * mix for a, b in zip(x, y)]


def master(buf, bpm, echo_fb, echo_mix, rev_wet):
    buf = steady(buf, lambda b: delay(b, 60.0 / bpm * 0.75, echo_fb, echo_mix))
    buf = steady(buf, lambda b: reverb(b, rev_wet))
    buf = steady(buf, lambda b: lowpass(lowpass(b, 1300), 1300))
    return buf


def write(name, buf, peak=0.70):
    p = max(abs(v) for v in buf) or 1.0
    g = peak / p
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v * g)) * 32767)) for v in buf))
    print("wrote", path, "%.1fs" % (len(buf) / SR))


def melody(text, inst="keys", vel=0.30, start=0.0, rng=None):
    """'A4:1 C5:1 -:2' (beats) -> events. '-' = rest."""
    ev = []
    t = start
    for tok in text.split():
        name, d = tok.split(":")
        d = float(d)
        if name != "-":
            v = vel * (rng.uniform(0.9, 1.05) if rng else 1.0)
            ev.append((t, d * 0.95, midi(name), v, inst))
        t += d
    return ev


def chords(prog, beats_per_bar, pad_vel=0.10, bass_vel=0.30):
    ev = []
    for bar, (bass, notes) in enumerate(prog):
        t = bar * beats_per_bar
        for nm in notes.split():
            ev.append((t, beats_per_bar, midi(nm), pad_vel, "pad"))
        ev.append((t, beats_per_bar * 0.9, midi(bass), bass_vel, "bass"))
    return ev


# ───────────────────────── 1) lobby ─────────────────────────
def lobby():
    bpm, bpb = 72, 4
    prog = [("F2", "F3 A3 C4 E4"), ("D2", "D3 F3 A3 C4"), ("Bb1", "Bb2 D3 F3 A3"), ("C2", "C3 E3 G3 Bb3"),
            ("F2", "F3 A3 C4 E4"), ("A1", "A2 C3 E3 G3"), ("Bb1", "Bb2 D3 F3 A3"), ("C2", "C3 F3 G3 Bb3")]
    mel = ("A4:1 C5:1 F5:1.5 E5:0.5  D5:2 C5:1 A4:1  Bb4:1 D5:1 F5:1 D5:1  C5:3 -:1 "
           "A4:1 C5:1 F5:1 G5:1  A5:2 G5:1 E5:1  F5:1 D5:1 Bb4:1 C5:1  C5:1.5 Bb4:0.5 G4:2")
    rng = random.Random(1)
    ev = chords(prog, bpb) + melody(mel, vel=0.30, rng=rng)
    buf = render(ev, len(prog) * bpb, bpm)
    write("bgm_lobby", master(buf, bpm, 0.25, 0.18, 0.28))


# ───────────────────────── 2) ocean ─────────────────────────
def ocean():
    bpm, bpb = 64, 4
    prog = [("C2", "C3 G3 B3 E4"), ("A1", "A2 E3 G3 C4"), ("F1", "F2 C3 E3 A3"), ("G1", "G2 D3 E3 A3"),
            ("C2", "C3 G3 B3 E4"), ("E2", "E3 G3 B3 D4"), ("F1", "F2 C3 E3 A3"), ("G1", "F3 A3 C4 D4")]
    mel = ("E5:1.5 D5:0.5 G4:2  C5:1.5 E5:0.5 A4:2  A4:1 C5:1 E5:2  D5:3 -:1 "
           "E5:1 G5:1 E5:1 D5:1  B4:2 G4:2  A4:1 C5:1 F5:1 E5:1  D5:2 -:2")
    rng = random.Random(2)
    ev = chords(prog, bpb, pad_vel=0.12, bass_vel=0.26) + melody(mel, vel=0.26, rng=rng)
    buf = render(ev, len(prog) * bpb, bpm)
    write("bgm_ocean", master(buf, bpm, 0.40, 0.30, 0.35))


# ───────────────────────── 3) forest ─────────────────────────
def forest():
    bpm, bpb = 84, 3
    prog = [("G2", "G3 B3 D4"), ("E2", "E3 G3 B3"), ("C2", "C3 E3 G3"), ("D2", "D3 F#3 A3"),
            ("G2", "G3 B3 D4"), ("B1", "B2 D3 F#3"), ("C2", "C3 E3 G3"), ("D2", "D3 F#3 A3"),
            ("E2", "E3 G3 B3"), ("C2", "C3 E3 G3"), ("A1", "A2 C3 E3"), ("D2", "D3 F#3 C4")]
    mel = ("D5:1.5 B4:0.5 G4:1  E5:2 D5:1  C5:1 E5:1 G5:1  F#5:2 A4:1 "
           "B4:1.5 C5:0.5 D5:1  D5:1 B4:1 F#4:1  E5:1 G5:1 E5:1  D5:3 "
           "G5:1.5 F#5:0.5 E5:1  E5:1 D5:1 C5:1  C5:1.5 B4:0.5 A4:1  A4:2 -:1")
    rng = random.Random(3)
    ev = chords(prog, bpb, pad_vel=0.09, bass_vel=0.28) + melody(mel, vel=0.28, rng=rng)
    for bar, (_, notes) in enumerate(prog):                       # soft low waltz "oom-pah-pah"
        tones = notes.split()
        for beat, nm in ((1, tones[1]), (2, tones[2])):
            ev.append((bar * bpb + beat, 0.8, midi(nm), 0.10 * rng.uniform(0.9, 1.05), "arp"))
    buf = render(ev, len(prog) * bpb, bpm)
    write("bgm_forest", master(buf, bpm, 0.22, 0.15, 0.28))


if __name__ == "__main__":
    lobby()
    ocean()
    forest()
