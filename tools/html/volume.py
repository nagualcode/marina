#!/usr/bin/env python3
"""The page plays the songs live; the app plays recordings of the same band. This listens to both, song by song, and writes what the page
has to change so that they are equally loud and have the same colour: html/fonte/volume.json {song: [into the tape, out of it, [dB of 25 bands]]}.

    python3 volume.py [song ...]      after tools/musica/pagina.py; build the page again afterwards (html/fonte/build.py). Needs node and ffmpeg."""
import json
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from scipy import signal

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE + '/../musica')
import banda as B
import gravar as R

OUT = HERE + '/../../html/fonte/volume.json'
SR, LONG, SKIP, EARLY = 44100, 19.0, 3.0, 6144 / 44100
F = np.array(R.BANDS, float)
EAR = np.abs(signal.freqz(B._b1, B._a1, 2 * np.pi * F / SR)[1] * signal.freqz(B._b2, B._a2, 2 * np.pi * F / SR)[1]) ** 2
MID = (F > 90) & (F < 5000)


def bands(x):
    x = x.astype(np.float64)
    n = x.shape[1]
    c = np.concatenate([[0.0], np.cumsum((np.abs(np.fft.rfft(x, axis=1)) ** 2).sum(0))])
    at = lambda q: np.interp(q * n / SR + .5, np.arange(len(c)), c)
    return 10 * np.log10(np.maximum(1e-9, (at(F * 2 ** (1 / 6)) - at(F * 2 ** (-1 / 6))) / n ** 2))


def recording(name):
    p = subprocess.run(['ffmpeg', '-v', 'error', '-i', HERE + '/../../audio/musicas/%s.ogg' % name, '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-'], capture_output=True)
    return np.frombuffer(p.stdout, np.float32).reshape(-1, 2).T


def page(name, at, cal, flat=0):
    f = tempfile.mktemp()
    subprocess.run(['node', HERE + '/tocar.mjs', name, str(at), str(LONG), f, json.dumps(dict(cal=cal, flat=flat))], check=True, stdout=subprocess.DEVNULL)
    x = np.fromfile(f, np.float32).reshape(-1, 2).T
    os.remove(f)
    return signal.resample_poly(x, 441, 320, axis=1).astype(np.float32)[:, int(SKIP * SR):int(LONG * SR)]


def smooth(d):
    return np.convolve(np.pad(d, 2, 'edge'), [.06, .2, .48, .2, .06], 'valid')


def louder(b, eq):
    p = 10 ** (b / 10) * EAR
    return 10 * np.log10((p * 10 ** (eq / 10)).sum() / p.sum())


def one(name, dur):
    ref, at = recording(name), [round(dur * .10, 2), round(dur * .55, 2)]
    n = ref.shape[1]
    want = [np.take(ref, np.arange(int((t + EARLY + SKIP) * SR), int((t + EARLY + LONG) * SR)) % int(round(dur * SR)), 1) for t in at]
    lw, bw = np.mean([R.loudness(x) for x in want]), np.mean([bands(x) for x in want], 0)
    x = [page(name, t, [1, 1], 1) for t in at]
    lh, bh = np.mean([R.loudness(y) for y in x]), np.mean([bands(y) for y in x], 0)
    d = bw - bh
    eq = np.clip(smooth(d - d[MID].mean()), -9, 9)
    eq[F > 9000] = np.minimum(eq[F > 9000], 4)
    g1, g2 = 10 ** ((lw + 1 - lh - louder(bh, eq)) / 20), 1.0
    for turn in range(3):
        x = [page(name, t, [g1, g2, [float(q) for q in eq]]) for t in at]
        lh, bh = np.mean([R.loudness(y) for y in x]), np.mean([bands(y) for y in x], 0)
        rest = bw - bh
        rest = rest - rest[MID].mean()
        if turn == 2:
            break
        g2 *= 10 ** ((lw - lh) / 20)
        step = np.clip(smooth(rest) * .8, -5, 5)
        step[F > 9000] = np.minimum(step[F > 9000], 2)
        eq = np.clip(eq + step, -11, 11)
        k = louder(bh, step)
        g1 *= 10 ** (-k / 20)
    print('%-11s %5.1f LUFS here, %5.1f there; into the tape %.2f, out %.2f; what is left %.1f dB on average, at most %.1f' % (name, lh, lw, g1, g2, np.abs(rest[MID]).mean(), np.abs(rest[(F > 60) & (F < 8000)]).max()), flush=True)
    return name, [round(float(g1), 3), round(float(g2), 3), [round(float(q), 1) for q in eq]]


if __name__ == '__main__':
    durs = json.loads(subprocess.run(['node', HERE + '/tocar.mjs', '?'], capture_output=True, text=True).stdout)
    todo = [n for n in durs if n in (sys.argv[1:] or durs)]
    done = json.load(open(OUT)) if os.path.exists(OUT) else {}
    with ThreadPoolExecutor(os.cpu_count()) as P:
        for name, v in P.map(lambda n: one(n, durs[n]), todo):
            done[name] = v
            json.dump({k: done[k] for k in durs if k in done}, open(OUT, 'w'), separators=(',', ':'))
