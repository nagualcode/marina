#!/usr/bin/env python3
"""Hears a sound of the bank before choosing it for a song.
    python3 provar.py 75 flauta.wav                    program 75 of nostalgia.sf2, up and down a scale
    python3 provar.py trompa trompa.wav C3 E3 G3 C4    a player of banda.py, these notes
    python3 provar.py bateria bateria.wav              every drum that banda.py knows"""
import re
import sys
import numpy as np
from scipy.io import wavfile
import banda as B


def midi(s):
    m = re.match(r'^([A-G])(#|b)?(-?\d)$', s)
    return 12 * (int(m[3]) + 1) + {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}[m[1]] + {'#': 1, 'b': -1, None: 0}[m[2]]


who, path = sys.argv[1], sys.argv[2]
notes = [midi(n) for n in sys.argv[3:]] or [48, 52, 55, 59, 60, 64, 67, 71, 72, 71, 67, 64, 60]
if who == 'bateria':
    parts = [B.drum(k, 60, .3, .7) for k in B.DRUMS]
else:
    w = dict(p=int(who), tone=(1500, 6.0, 2000)) if who.isdigit() else (B.CAST.get(who) or B.GUESTS[who])
    parts = [B.voice(w, n, .45 if len(notes) > 5 else .9, .6) for n in notes]
gap = int((.5 if len(parts) > 5 else 1.0) * B.SR)
x = np.zeros(gap * len(parts) + B.SR * 4, np.float32)
for k, y in enumerate(parts):
    y = y[:len(x) - k * gap]
    x[k * gap:k * gap + len(y)] += y / max(1e-6, np.abs(y).max()) * .5
wavfile.write(path, B.SR, (np.clip(x, -1, 1) * 32767).astype(np.int16))
print(path, '%.1f s' % (len(x) / B.SR))
