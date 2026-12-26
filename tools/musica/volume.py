#!/usr/bin/env python3
"""How loud each song is and what colour it has: finds, for every one of them, the five numbers of the desk (a gain, and four broad knobs in dB: lows, body,
voice, air) with which the band, playing live in its light studio, sounds as the great studio (gravar.py) made it. Writes html/fonte/volume.json, that the
page and the app both read (embalar.mjs).

    python3 volume.py [song ...]              then: node embalar.mjs, and html/fonte/build.py
    python3 volume.py --referencia pasta      listens to recordings made by gravar.sh and notes how they sound (referencia.json); for a new song

Needs node, g++ and numpy/scipy (and ffmpeg, for the reference)."""
import glob
import json
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from scipy import signal

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = HERE + '/../../'
sys.path.insert(0, HERE)
import banda as B
import gravar as R

OUT, REF = ROOT + 'html/fonte/volume.json', HERE + '/referencia.json'
SR = 44100
F = np.array(R.BANDS, float)
EAR = np.abs(signal.freqz(B._b1, B._a1, 2 * np.pi * F / SR)[1] * signal.freqz(B._b2, B._a2, 2 * np.pi * F / SR)[1]) ** 2


def bands(x):
    """how strong each third of an octave is, all through (dB)"""
    n = 1 << 15
    p = sum((np.abs(np.fft.rfft(x[:, i:i + n] * np.hanning(n), axis=1)) ** 2).sum(0) for i in range(0, x.shape[1] - n, n))
    c = np.concatenate([[0.0], np.cumsum(p)])
    at = lambda q: np.interp(q * n / SR + .5, np.arange(len(c)), c)
    return 10 * np.log10(np.maximum(1e-9, at(F * 2 ** (1 / 6)) - at(F * 2 ** (-1 / 6))))


def knob(f, db, kind, q=.7, sr=32000):
    """the same sums as in banda.hpp"""
    w = 2 * np.pi * f / sr
    c = np.cos(w)
    A = 10 ** (db / 40)
    if kind == 'bell':
        al = np.sin(w) / (2 * q)
        b, a = [1 + al * A, -2 * c, 1 - al * A], [1 + al / A, -2 * c, 1 - al / A]
    else:
        g = -1 if kind == 'high' else 1
        s = 2 * np.sqrt(A) * np.sin(w) * np.sqrt(.5)
        b = [A * (A + 1 - g * (A - 1) * c + s), g * 2 * A * (A - 1 - g * (A + 1) * c), A * (A + 1 - g * (A - 1) * c - s)]
        a = [A + 1 + g * (A - 1) * c + s, -g * 2 * (A - 1 + g * (A + 1) * c), A + 1 + g * (A - 1) * c - s]
    return 20 * np.log10(np.abs(signal.freqz(b, a, 2 * np.pi * np.minimum(F, sr * .49) / sr)[1]))


ONE = np.stack([knob(170, 1, 'low'), knob(480, 1, 'bell'), knob(1900, 1, 'bell'), knob(5200, 1, 'high')], 1)
KEEP = (F > 55) & (F < 11000)


def reference(folder):
    done = json.load(open(REF)) if os.path.exists(REF) else {}
    for f in sorted(glob.glob(folder + '/*.ogg')):
        p = subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-'], capture_output=True)
        x = np.frombuffer(p.stdout, np.float32).reshape(-1, 2).T
        done[os.path.basename(f)[:-4]] = [round(float(R.loudness(x)), 2), [round(float(v), 1) for v in bands(x)]]
    json.dump(done, open(REF, 'w'), separators=(',', ':'))
    print(len(done), 'songs')


def play(prog, name, dur, cal):
    f = tempfile.mktemp()
    subprocess.run([prog, ROOT + 'audio/banda.bin', name, str(dur), f, '1'] + [str(v) for v in cal], check=True, stdout=subprocess.DEVNULL)
    x = np.fromfile(f, np.float32).reshape(-1, 2).T
    os.remove(f)
    return signal.resample_poly(x, 441, 320, axis=1).astype(np.float32)


def one(prog, name, dur, ref):
    lw, bw = ref[0], np.array(ref[1])
    cal = np.zeros(5)
    cal[0] = .7
    weight = np.sqrt(np.clip(10 ** ((bw - bw.max()) / 10) * EAR, 1e-3, 1)) ** .5 * KEEP
    for turn in range(5):
        x = play(prog, name, dur, cal)
        lh, bh = float(R.loudness(x)), bands(x)
        d = bw - bh
        d = d - (d * weight).sum() / weight.sum()
        if turn == 4:
            break
        M = np.concatenate([ONE, np.ones((len(F), 1))], 1) * weight[:, None]
        k = np.linalg.lstsq(np.concatenate([M, np.diag([.12, .12, .12, .12, 0])]), np.concatenate([d * weight, np.zeros(5)]), rcond=None)[0][:4]
        was = cal[1:].copy()
        cal[1:] = np.clip(cal[1:] + k * .9, -15, 7)
        p = 10 ** (bh / 10) * EAR
        more = 10 * np.log10((p * 10 ** (ONE @ (cal[1:] - was) / 10)).sum() / p.sum())
        cal[0] = np.clip(cal[0] * 10 ** ((lw - lh - more) * 1.15 / 20), .1, 4)
    top = float(np.abs(x).max())
    print('%-11s %6.1f LUFS here, %6.1f there; gain %.2f, knobs %s dB; what is left %.1f dB; loudest %.2f' % (name, lh, lw, cal[0], ' '.join('%+.1f' % v for v in cal[1:]), (np.abs(d) * weight).sum() / weight.sum(), top), flush=True)
    return name, [round(float(cal[0]), 3)] + [round(float(v), 1) for v in cal[1:]]


if __name__ == '__main__':
    if len(sys.argv) > 2 and sys.argv[1] == '--referencia':
        reference(sys.argv[2])
        sys.exit()
    prog = tempfile.mktemp()
    subprocess.run(['g++', '-std=c++17', '-O3', '-ffast-math', '-w', '-o', prog, ROOT + 'nativo/src/prova_banda.cpp', ROOT + 'nativo/src/banda.cpp'], check=True)
    refs, done = json.load(open(REF)), json.load(open(OUT)) if os.path.exists(OUT) else {}
    durs = json.loads(subprocess.run(['node', ROOT + 'tools/html/tocar.mjs', '?'], capture_output=True, text=True).stdout)
    with ThreadPoolExecutor(os.cpu_count()) as P:
        for name, v in P.map(lambda n: one(prog, n, durs[n], refs[n]), [n for n in durs if n in (sys.argv[1:] or durs)]):
            done[name] = v
    json.dump({k: done[k] for k in durs if k in done}, open(OUT, 'w'), separators=(',', ':'))
    os.remove(prog)
