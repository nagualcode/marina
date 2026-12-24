#!/usr/bin/env python3
"""Records single notes of the band for what cannot be written beforehand: the interface and the challenges.
    python3 notas.py pasta      one WAV for each note: <player>_<midi>.wav (drums: <name>.wav)"""
import json
import os
import sys
import wave
import numpy as np
from scipy import signal
import banda as B

RATE = 32000             # as the bank itself
# player: lowest, highest, how far apart (the game bends the nearest one), how long it is held, how long it may ring
NOTES = {
    'rub': (57, 96, 3, .9, 1.1), 'wood': (45, 87, 3, .3, .4), 'bell': (57, 99, 3, 1.0, 2.4), 'kal': (48, 93, 3, 1.0, 1.3), 'pan': (45, 84, 4, 1.0, 1.7),
    'ep': (48, 90, 3, 1.4, 2.0), 'harp': (54, 86, 4, 1.4, 1.8), 'pno': (48, 84, 4, 1.2, 1.6), 'vibe': (57, 86, 4, 1.4, 2.0), 'wah': (52, 72, 4, .13, .3), 'reed': (52, 80, 4, .5, .7),
    'sax': (50, 78, 4, .45, .7), 'cbaixo': (31, 50, 4, .5, .9),          # the talk between the instruments, in the square of chapter 5
    'vox': (48, 72, 4, .9, 1.4), 'str': (45, 74, 4, 1.4, 2.1), 'fbass': (28, 50, 4, .3, .45), 'flute': (62, 92, 4, .3, .5),
}
HITS = {'kick2': 36, 'snare': 60, 'clap': 60, 'hat': 60, 'ohat': 60, 'prato': 60, 'rim': 60, 'shaker': 60, 'tom': 43, 'conga': 60, 'drip': 79, 'whisper': 60, 'swish': 60}


def save(path, x):
    x = signal.resample_poly(x, 320, 441)
    q = np.clip(np.round(x * 32767.0), -32767, 32767).astype('<i2')
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(q.tobytes())


def finish(x, long):
    n = min(len(x), int(long * B.SR))
    x = x[:n].copy()
    m = min(n, int(.12 * B.SR))
    x[-m:] *= np.linspace(1, 0, m) ** 2
    return B.lowpass(x, 9000, 1)


if __name__ == '__main__':
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    all_ = {}
    for who, (lo, hi, step, held, ring) in NOTES.items():
        w = {'sax': B.GUESTS['tenor'], 'cbaixo': B.CAST['bass']}.get(who) or B.CAST[who]
        for m in range(lo, hi + 1, step):
            all_['%s_%d' % (who, m)] = finish(B.voice(w, m, held, .55) * B.gain({'cbaixo': 'bass'}.get(who, who), '', m), ring)
    for who, m in HITS.items():
        all_[who] = finish(B.drum(who, m, 1.6 if who == 'whisper' else .3, .7) * B.gain(who, '', m), 2.0)
    # each player uses the whole of the sixteen bits; how loud it really is goes in a table
    level = {}
    for k, v in all_.items():
        who = k.rsplit('_', 1)[0]
        level[who] = max(level.get(who, 0.0), float(np.abs(v).max()) / .92)
    for k, v in all_.items():
        save('%s/%s.wav' % (out, k), v / level[k.rsplit('_', 1)[0]])
    json.dump({k: round(v, 4) for k, v in level.items()}, open(out + '/forca.json', 'w'))
    print(len(all_), 'notes', {k: round(v, 2) for k, v in level.items()})
