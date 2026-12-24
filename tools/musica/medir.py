#!/usr/bin/env python3
"""Measures how far each sample of the bank is from the note it claims, and writes afinacao.json (cents), which banda.py
takes away. Only needed when nostalgia.sf2 changes."""
import json
import os
import numpy as np
import banda as B

B.TUNE.clear()
SR, N = B.SR, 1 << 19
out, seen = {}, {}
for (bank, prog), p in sorted(B.BANK.presets.items()):
    if bank or prog in (55, 103, 113, 116, 118, 119, 122, 127):       # hits, cymbals, sea: no note in them
        continue
    for key in (48, 60, 72, 84):
        for g in B.BANK.voices(0, prog, key):
            s = B.BANK.samples[g['sampleID']]
            k = (g['sampleID'], B.BANK.root(g))
            if k in seen:
                continue
            L = []
            for note in (key, key + 5, key + 9):
                y = B.read(g, note, 1.6)[int(.06 * SR):]
                live = np.abs(y) > 1e-4
                y = y[:np.nonzero(live)[0][-1] + 1] if live.any() else y
                Y = np.abs(np.fft.rfft(y * np.hanning(len(y)), N))
                f = 440 * 2 ** ((note - 69) / 12)
                for h in (1, 2, 3, 4, 5, 6, 8):
                    a, b = int(f * h * 0.965 * N / SR), int(f * h * 1.036 * N / SR)
                    if b - a < 5 or b >= len(Y) - 2:
                        continue
                    i = a + int(Y[a:b].argmax())
                    if i in (a, b - 1):
                        continue
                    u, v, w = np.log(Y[i - 1:i + 2] + 1e-12)
                    q = i + 0.5 * (u - w) / (u - 2 * v + w)
                    # the brightest partials speak louder, and a stretched partial (strings, bells) less than the first
                    L.append((1200 * np.log2(q * SR / N / (f * h)), Y[i] ** 1.2 / h))
            c, w = np.array(L).T
            m = (c * w).sum() / w.sum()
            keep = np.abs(c - np.median(c)) < 14
            m = (c[keep] * w[keep]).sum() / w[keep].sum()
            seen[k] = m
            out.setdefault(s['name'], []).append(m)
            print('%3d %-20s root %3d  %+6.1f cents   (%s)' % (prog, s['name'], k[1], m, ' '.join('%+.0f' % q for q in c[:7])))
out['Whistle'] = [-7.0]          # it warbles by itself, half a semitone wide: this is its middle
json.dump({k: round(float(np.mean(v)), 1) for k, v in out.items()}, open(os.path.dirname(os.path.abspath(__file__)) + '/afinacao.json', 'w'), indent=1, ensure_ascii=False)
