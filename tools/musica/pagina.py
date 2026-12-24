#!/usr/bin/env python3
"""The band packed for the page (html/index.html). A page of a few megabytes cannot carry seventy minutes of recordings, so it carries
the musicians instead: the samples of nostalgia.sf2 that the songs use, squeezed to 3.2 bits each, and the tables of banda.py (who plays
what, how loud, where they sit). The page reads the same scores (partituras/) and plays them live (html/fonte/audio.js).

    python3 pagina.py            writes html/fonte/banda.bin and html/fonte/banda.json

Run it again after a new song, a new player or another level at the desk."""
import collections
import glob
import json
import os
import subprocess
import sys
import tempfile
import numpy as np
import banda as B
import gravar as R
import notas as N
from sf2 import seconds

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = HERE + '/../../html/fonte/'

# ---------- the squeezer (the arithmetic of QOA, qoaformat.org, without its frames) ----------
SF = np.array([1, 7, 21, 45, 84, 138, 211, 304, 421, 562, 731, 928, 1157, 1419, 1715, 2048], np.int64)
REC = np.array([65536, 9363, 3121, 1457, 781, 475, 311, 216, 156, 117, 90, 71, 57, 47, 39, 32], np.int64)
QUANT = np.array([7, 7, 7, 5, 5, 3, 3, 1, 0, 0, 2, 2, 4, 4, 6, 6, 6], np.int64)
STEP = np.array([[int(np.copysign(np.floor(abs(s * q) + .5), q)) for q in (.75, -.75, 2.5, -2.5, 4.5, -4.5, 7.0, -7.0)] for s in SF], np.int64)


def squeeze(list_):
    """every sample at the same time, all sixteen steps at the same time"""
    n = [len(x) for x in list_]
    T = (max(n) + 19) // 20
    X = np.zeros((len(list_), T * 20), np.int64)
    for k, x in enumerate(list_):
        X[k, :n[k]] = x
    S = len(list_)
    h = np.zeros((S, 4), np.int64)
    w = np.tile(np.array([0, 0, -(1 << 13), 1 << 14], np.int64), (S, 1))
    out = np.zeros((S, T), np.uint64)
    back = np.zeros((S, T * 20), np.int64)
    sf, rec = SF[None, :], REC[None, :]
    rows = np.arange(16)[None, :]
    for t in range(T):
        H, W = np.repeat(h[:, None], 16, 1), np.repeat(w[:, None], 16, 1)
        bits = np.repeat(np.arange(16, dtype=np.uint64)[None], S, 0)
        rank = np.zeros((S, 16), np.float64)
        rebuilt = np.zeros((S, 16, 20), np.int64)
        for i in range(20):
            s = X[:, t * 20 + i][:, None]
            guess = (H * W).sum(2) >> 13
            r = s - guess
            q = (r * rec + (1 << 15)) >> 16
            q = np.clip(q + np.sign(r) - np.sign(q), -8, 8)
            c = QUANT[q + 8]
            d = STEP[rows, c]
            y = np.clip(guess + d, -32768, 32767)
            heavy = np.maximum(0, ((W * W).sum(2) >> 18) - 0x8ff)
            rank += (s - y).astype(np.float64) ** 2 + heavy.astype(np.float64) ** 2
            W += np.where(H < 0, -(d >> 4)[..., None], (d >> 4)[..., None])
            H = np.concatenate([H[:, :, 1:], y[..., None]], 2)
            bits = (bits << np.uint64(3)) | c.astype(np.uint64)
            rebuilt[:, :, i] = y
        best = rank.argmin(1)
        a = np.arange(S)
        h, w = H[a, best], W[a, best]
        out[:, t] = bits[a, best]
        back[:, t * 20:t * 20 + 20] = rebuilt[a, best]
    return [out[k, :(n[k] + 19) // 20].astype('>u8').tobytes() for k in range(S)], [back[k, :n[k]] for k in range(S)]


class Shelf:
    """the samples that somebody asked for, each once"""
    def __init__(self):
        self.at, self.pcm, self.loop, self.rate, self.name = {}, [], [], [], []

    def take(self, g):
        a, b, l0, l1 = B.BANK.shape(g)
        key = (a, b, l0, l1)
        if key not in self.at:
            self.at[key] = len(self.pcm)
            s = B.BANK.samples[g['sampleID']]
            self.pcm.append(B.BANK.pcm[a:l1 if l0 >= 0 else b])
            self.loop.append(l0 - a if l0 >= 0 else -1)
            self.rate.append(s['rate'])
            self.name.append(s['name'])
        return self.at[key]


def cents(g):
    """note -> how far from the speed of the recording: [cents at note 0, cents for each semitone]"""
    s = B.BANK.samples[g['sampleID']]
    return round(-B.BANK.root(g) * g['scaleTuning'] + 100 * g.get('coarseTune', 0) + g.get('fineTune', 0) + s['corr'] - B.tuning(s['name']), 2)


def main():
    notes = tempfile.mkdtemp()
    subprocess.run(['node', HERE + '/exportar.mjs', notes], check=True, stdout=subprocess.DEVNULL)
    songs = [json.load(open(f)) for f in sorted(glob.glob(notes + '/*.json'))]
    shelf, prog, kits, who, gains = Shelf(), {}, {}, {}, {}
    used = collections.defaultdict(set)                # program -> notes

    def cast(part, song):
        w = B.player(part, song)
        name = next((k for k, x in list(B.GUESTS.items()) + list(B.CAST.items()) if x is w))
        who[name] = w
        gains[part + '|' + name] = (part, song)
        return name, w

    def touch(w, note):
        if 'strings' in w:
            return
        for p, up in [(w['p'], w.get('key', 0))] + [(q[0], q[1]) for q in w.get('also', [])]:
            used[p].add(max(0, min(127, note + up)))
    drums, seated = set(), set()
    for s in songs:
        for _, ins, n, _, _ in s['events']:
            if ins == 'tone':
                continue
            seated.add(ins)
            if ins in B.CAST:
                touch(cast(ins, s['id'])[1], n)
            else:
                drums.add(ins)
    # the interface and the challenges
    for k, (lo, hi, _, _, _) in N.NOTES.items():
        for n in range(lo - 5, hi + 9):
            touch(cast({'cbaixo': 'bass'}.get(k, k), 'cratera' if k == 'sax' else '')[1], n)
    drums |= set(N.HITS)
    for p, notes_ in sorted(used.items()):
        zones = []
        for n in sorted(notes_):
            g = B.BANK.voices(0, p, n)[0]
            z = [shelf.take(g), cents(g), g['scaleTuning'], round(seconds(g['decayVolEnv']), 3) if g['sustainVolEnv'] > 0 else 0, g['sustainVolEnv'] / 10.0, round(seconds(g['releaseVolEnv']), 3)]
            if zones and zones[-1][2:] == z:
                zones[-1][1] = n
            else:
                zones.append([n, n] + z)
        zones[0][0], zones[-1][1] = 0, 127
        for a, b in zip(zones, zones[1:]):
            a[1] = b[0] - 1
        prog[p] = zones
    kit = {}
    for ins in sorted(drums):
        w = B.DRUMS.get(ins)
        if w is None:
            continue
        if 'p' in w:
            gs = [B.BANK.voices(0, w['p'], 40)[0]]
            kit[ins] = dict(tone=w['tone'], ring=w['ring'], skin=w['skin'], z=[[shelf.take(gs[0]), cents(gs[0]), gs[0]['scaleTuning'], 0]])
            assert all(shelf.take(B.BANK.voices(0, w['p'], n)[0]) == kit[ins]['z'][0][0] for n in range(33, 51))
        else:
            z = []
            for g in B.BANK.voices(128, *w['k'])[:1]:          # drum() plays only the first of the layers
                dec = (seconds(g['decayVolEnv']) if g['sustainVolEnv'] > 0 else w['ring'] * 2) if g['sampleModes'] == 1 else 0
                z.append([shelf.take(g), cents(g), g['scaleTuning'], round(dec, 3)])
            kit[ins] = dict(tone=w['tone'], ring=w['ring'], key=w['k'][1], z=z, **({'tuned': w['tuned']} if 'tuned' in w else {}))
    # two sounds of the drawer that the calculated ones borrow
    more = {'scratch': [shelf.take(B.BANK.voices(0, 55, 60)[0]), cents(B.BANK.voices(0, 55, 60)[0])], 'wind': [shelf.take(B.BANK.voices(0, 122, 64)[0]), cents(B.BANK.voices(0, 122, 64)[0])]}
    book = {}
    for key, (part, song) in gains.items():
        B.gain(part, song, 60)
        L = B._gain[(part, id(B.player(part, song)))]
        book[key] = [[n for n, _ in L], [round(g, 3) for _, g in L]]
    for ins in sorted(drums):
        B.gain(ins, '', 60)
        L = B._gain[(ins, id(B.DRUMS.get(ins)) if ins in B.DRUMS else next(k[1] for k in B._gain if k[0] == ins))]
        book[ins] = [[n for n, _ in L], [round(g, 3) for _, g in L]]
    # the numbers of the samples: each uses the whole of the sixteen bits
    top = [max(1e-6, float(np.abs(x).max())) for x in shelf.pcm]
    raw = [np.clip(np.round(x / t * 32000), -32768, 32767).astype(np.int64) for x, t in zip(shelf.pcm, top)]
    data, back = squeeze(raw)
    worst = [(round(10 * np.log10((r.astype(float) ** 2).sum() / max(1.0, ((r - b).astype(float) ** 2).sum())), 1), n) for r, b, n in zip(raw, back, shelf.name)]
    print('samples', len(raw), 'seconds', round(sum(len(x) / r for x, r in zip(raw, shelf.rate)), 1), 'bytes', sum(map(len, data)), 'signal to noise from', min(worst), 'to', max(worst))
    tables = dict(
        smp=[[len(x), l, r, round(t * 32768 / 32000, 5)] for x, l, r, t in zip(raw, shelf.loop, shelf.rate, top)],
        prog=prog, kit=kit, more=more, who={k: {a: b for a, b in w.items() if a != 'key' or b} for k, w in who.items()},
        guests={s['id']: {p: q for p, q in B.SONGS.get(s['id'], {}).items()} for s in songs if B.SONGS.get(s['id'])},
        gain=book, seat={k: v for k, v in B.SEAT.items() if k in seated}, place=R.PLACE, room=R.ROOM,
        note={k: [v[3], v[4]] for k, v in N.NOTES.items()})
    tables['songs'] = {s['id']: [s['key'], int(bool(s['minor'])), s['dur']] for s in songs}
    tables['desk'] = json.load(open(R.MESA))
    open(OUT + 'banda.bin', 'wb').write(b''.join(data))
    json.dump(tables, open(OUT + 'banda.json', 'w'), separators=(',', ':'))
    print('tables', os.path.getsize(OUT + 'banda.json'), 'names', shelf.name)


if __name__ == '__main__':
    main()
