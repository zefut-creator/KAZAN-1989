#!/usr/bin/env python3
"""Generate original, loopable audio assets for KAZAN: 1989 using only Python stdlib."""
import math
import bisect
import os
import random
import wave
from array import array

RATE = 44100
OUT = os.path.join("assets", "audio")
os.makedirs(OUT, exist_ok=True)

def write_track(path, seconds, sample_fn):
    target = os.path.join(OUT, path)
    with wave.open(target, "wb") as out:
        out.setnchannels(2)
        out.setsampwidth(2)
        out.setframerate(RATE)
        # Small chunks keep peak memory low while preserving full-quality PCM.
        chunk = 44100
        for first in range(0, RATE * seconds, chunk):
            count = min(chunk, RATE * seconds - first)
            pcm = array("h")
            for offset in range(count):
                frame = first + offset
                left, right = sample_fn(frame, seconds)
                pcm.append(int(max(-0.98, min(0.98, left)) * 32767))
                pcm.append(int(max(-0.98, min(0.98, right)) * 32767))
            if pcm.itemsize != 2:
                raise RuntimeError("Expected 16-bit samples")
            if os.sys.byteorder != "little":
                pcm.byteswap()
            out.writeframesraw(pcm.tobytes())
    print(f"Created {target}: {os.path.getsize(target) / 1048576:.1f} MiB")

# Slow, original noir score: evolving minor chords, muted pulse, distant bell notes.
CHORDS = [
    (55.00, 65.41, 82.41, 110.00),
    (49.00, 58.27, 73.42, 98.00),
    (43.65, 58.27, 69.30, 87.31),
    (46.25, 55.00, 69.30, 92.50),
]
BELLS = [
    (8, 293.66), (23, 261.63), (39, 220.00), (52, 246.94),
    (68, 196.00), (83, 220.00), (99, 293.66), (117, 261.63),
    (133, 220.00), (151, 246.94), (166, 196.00),
]
BELL_STARTS = [item[0] for item in BELLS]
def soundtrack(frame, total):
    t = frame / RATE
    section = min(3, int(t / 45))
    local = t - section * 45
    fade = min(1.0, local / 7.0, (45.0 - local) / 7.0)
    chord = CHORDS[section]
    bed = 0.0
    for index, freq in enumerate(chord):
        phase = section * 0.7 + index * 1.9
        wobble = 0.18 * math.sin(2 * math.pi * 0.035 * local + phase)
        bed += math.sin(2 * math.pi * (freq + wobble) * local + phase) / (index + 1)
        bed += 0.28 * math.sin(2 * math.pi * (freq * 2.003) * local + phase * 1.3) / (index + 1)
    value = bed * fade * 0.055
    # Soft, irregular low pulse like a distant industrial machine.
    pulse_phase = (t * 0.72) % 1.0
    pulse = max(0.0, 1.0 - pulse_phase / 0.18)
    value += pulse * math.sin(2 * math.pi * 55 * t) * 0.055
    # Sparse bell tones, each with a long natural decay.
    bell_index = bisect.bisect_right(BELL_STARTS, t) - 1
    if bell_index >= 0:
        start, freq = BELLS[bell_index]
        age = t - start
        if age < 9.0:
            env = math.exp(-age * 0.55) * (1.0 - math.exp(-age * 2.0))
            value += (math.sin(2 * math.pi * freq * age)
                      + 0.34 * math.sin(2 * math.pi * freq * 2.01 * age)
                      + 0.12 * math.sin(2 * math.pi * freq * 3.98 * age)) * env * 0.12
    # Quiet tape hiss and a wide, slowly shifting stereo image.
    hiss = math.sin(frame * 0.01731) * 0.003 + math.sin(frame * 0.07117) * 0.0015
    fade_in = min(1.0, t / 5.0)
    fade_out = min(1.0, (total - t) / 5.0)
    envelope = max(0.0, min(fade_in, fade_out))
    left = (value + hiss) * envelope
    right = (value * 0.97 + math.sin(frame * 0.0137) * 0.003) * envelope
    return left, right

# Two-minute rain/city bed: layered rain noise, drops, wind and passing distant traffic.
def city_ambience(frame, total):
    t = frame / RATE
    # Deterministic decorrelated pseudo-noise; no external samples or libraries.
    x = (frame * 1103515245 + 12345) & 0x7fffffff
    noise = ((x / 1073741824.0) - 1.0)
    slow = math.sin(2 * math.pi * 0.17 * t + 0.7) * 0.022
    mid = math.sin(2 * math.pi * 0.71 * t + math.sin(t * 0.11)) * 0.008
    rain = noise * 0.028 + math.sin(frame * 0.00091) * 0.018 + math.sin(frame * 0.0063) * 0.012
    drops = 0.0
    for sec in (17.0, 49.0, 82.0, 105.0):
        age = t - sec
        if 0.0 < age < 14.0:
            swell = math.exp(-((age - 7.0) / 4.0) ** 2)
            drops += swell * (math.sin(2 * math.pi * 38 * t) * 0.018
                              + math.sin(2 * math.pi * 62 * t) * 0.008)
    # Sparse close droplets on pavement.
    drop_phase = (frame * 48271 % 9973) / 9973.0
    transient = 0.0
    if drop_phase > 0.997:
        transient = math.sin(frame * 0.19) * 0.035
    envelope = min(1.0, t / 3.0, (total - t) / 3.0)
    base = (rain + slow + mid + drops + transient) * max(0.0, envelope)
    stereo = math.sin(t * 0.31) * 0.002
    return base + stereo, base - stereo

write_track("01_kazan_noir_theme.wav", 180, soundtrack)
write_track("02_kazan_rain_city.wav", 120, city_ambience)
