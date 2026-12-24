#!/usr/bin/env python3
"""Records the songbook with the sounds of nostalgia.sf2, one seamless loop for each song.

    ./gravar.sh                    everything
    ./gravar.sh vila praia         only these

The notes come from exportar.mjs, the players from banda.py. What comes out goes round for ever: the last echoes of a song
already sound over its first notes."""
import json
import os
import subprocess
import sys
import numpy as np
from scipy import signal
import banda as B

SR = B.SR
TAIL = 7.0
LEVEL = -18.0            # how loud every song ends up (LUFS)
FADE, AFTER = 256, 8192  # the way from the last bar to the first (see save)
MESA = B.HERE + '/mesa.json'  # where the faders of each song ended up: the page (html) plays the same scores live and needs them
EARLY = 6144             # it is taken a little before the first note, where nothing is being struck


# the room where each song is played: how long it answers (seconds), how dark (Hz)
ROOM = (2.1, 4200)
PLACE = {'tunel': (3.4, 2600), 'notredame': (4.2, 3600), 'torres': (2.6, 4600), 'deserto': (3.0, 4200), 'bosque': (2.8, 3000), 'sotao': (1.5, 3200)}


def hall(sec, dark, seed=3):
    """a warm wooden room: a few walls close by, then a tail that loses its treble first"""
    n = int(sec * SR)
    rng = np.random.default_rng(seed)
    t = np.arange(n) / SR
    out = []
    for side in range(2):
        x = rng.standard_normal(n).astype(np.float32)
        low = signal.sosfilt(signal.butter(1, dark * 0.45 / (SR / 2), output='sos'), x) * 10 ** (-3.0 * t / sec)
        high = signal.sosfilt(signal.butter(1, [dark * 0.45 / (SR / 2), dark / (SR / 2)], 'band', output='sos'), x) * 10 ** (-3.0 * t / (sec * 0.55))
        y = (low * 1.5 + high) * np.minimum(t / 0.018, 1.0)
        for ms, g in [(11.3, .5), (17.9, .42), (23.1, .36), (31.7, .3), (41.9, .24)]:
            k = int((ms + side * 1.7) * SR / 1000)
            y[k:k + 2] += g * 0.55 * (1 if rng.random() > .5 else -1)
        y = signal.sosfilt(signal.butter(1, 170 / (SR / 2), 'high', output='sos'), y)
        out.append(y / np.sqrt((y ** 2).sum()))
    return np.array(out, np.float32)


def moving(x, d):
    """reads x a little late, by d samples that change all the time"""
    p = np.arange(len(x)) - d
    i = np.floor(p).astype(np.int64)
    f = (p - i).astype(np.float32)
    i = np.clip(i, 0, len(x) - 2)
    return x[i] * (1 - f) + x[i + 1] * f


def lowpass_moving(x, freqs, q=0.5):
    """freqs: one value for every 512 samples"""
    out = np.empty_like(x)
    zi = np.zeros((x.shape[0], 2))
    for k in range(0, x.shape[1], 512):
        w = 2 * np.pi * min(freqs[min(k // 512, len(freqs) - 1)], SR * 0.46) / SR
        al, c = np.sin(w) / (2 * q), np.cos(w)
        out[:, k:k + 512], zi = signal.lfilter(np.array([(1 - c) / 2, 1 - c, (1 - c) / 2]) / (1 + al), [1, -2 * c / (1 + al), (1 - al) / (1 + al)], x[:, k:k + 512], zi=zi)
    return out


def shelf(x, f, db, q=0.707):
    a = 10 ** (db / 40)
    w = 2 * np.pi * f / SR
    al, c, s = np.sin(w) / (2 * q), np.cos(w), 2 * np.sqrt(a) * np.sin(w) / (2 * q)
    b = [a * ((a + 1) + (a - 1) * c + s), -2 * a * ((a - 1) + (a + 1) * c), a * ((a + 1) + (a - 1) * c - s)]
    aa = [(a + 1) - (a - 1) * c + s, 2 * ((a - 1) - (a + 1) * c), (a + 1) - (a - 1) * c - s]
    return signal.lfilter(np.array(b) / aa[0], np.array(aa) / aa[0], x)


def loudness(x):
    """integrated loudness as broadcasters measure it"""
    y = B.ear(x)[:, :x.shape[1]] ** 2
    w, h = int(0.4 * SR), int(0.1 * SR)
    c = np.concatenate([[0.0], np.cumsum(y.sum(0))])
    m = (c[w::h] - c[:-w:h][:len(c[w::h])]) / w
    m = m[m > 10 ** ((-70 + 0.691) / 10)]
    m = m[m > m.mean() * 0.1]
    return -0.691 + 10 * np.log10(m.mean())


# ---------- the desk: every player inside a window, whatever the song ----------
# how loud each part may be where it plays, against the whole song (dB, by the ear's curve): not above, not below
WINDOW = {
    'sax': (-9, -3.5), 'flute': (-11, -5), 'reed': (-11, -5), 'lead': (-11, -5), 'vox': (-12, -5), 'brass': (-12, -5), 'vibe': (-13, -6), 'pno': (-11, -4.5), 'ep': (-15, -8),
    'harpa': (-14, -7), 'harp': (-14, -7), 'cravo': (-14, -7), 'bell': (-18, -9), 'kal': (-18, -9), 'rub': (-17, -9), 'pan': (-16, -8), 'celesta': (-17, -8), 'str': (-15, -7), 'pad': (-18, -10), 'organ': (-17, -8),
    'bass': (-11, -6.5), 'fbass': (-11, -6), 'sbass': (-11, -6), 'sub': (-13, -8),
    'kick2': (-12, -6.5), 'boom': (-12, -6.5), 'kick': (-17, -10), 'snare': (-14, -8), 'clap': (-17, -10), 'hat': (-25, -17), 'ohat': (-24, -16), 'shaker': (-25, -17), 'ride': (-24, -16.5),
    'brush': (-24, -15), 'swish': (-24, -15), 'conga': (-17, -10), 'bongo': (-19, -12), 'surdo': (-11, -5), 'agogo': (-19, -11.5), 'wood': (-21, -13), 'cowbell': (-21, -14), 'cow8': (-20, -13),
    'prato': (-21, -13), 'tom': (-17, -9), 'rim': (-22, -15), 'tri': (-25, -17), 'pand': (-24, -15), 'drip': (-25, -16), 'whisper': (-27, -17), 'hit': (-15, -8), 'scratch': (-18, -11),
    'disco': (-11, -5), 'gtr': (-18, -10), 'clav': (-18, -10), 'wah': (-15, -7), 'seq': (-19, -11),
}
ALONE = {'notredame': {'organ': 0}, 'dunas': {}, 'piramide0': None}          # who is meant to stand out there (or a song left as it is)


def heard(x):
    """how loud a part is while it plays: the pauses do not count"""
    y = B.ear(x)[:len(x)] ** 2
    w, h = int(0.4 * SR), int(0.1 * SR)
    c = np.concatenate([[0.0], np.cumsum(y, dtype=np.float64)])
    m = (c[w::h] - c[:-w:h][:len(c[w::h])]) / w
    m = m[m > m.max() * 10 ** -2.0] if len(m) and m.max() > 1e-12 else m
    return -0.691 + 10 * np.log10(max(1e-12, m.mean() if len(m) else 0.0))


def desk(ch, name, report=None):
    """moves the faders of the parts that jump out of their window or drown under it. Returns the gains"""
    rule = ALONE.get(name, {})
    if rule is None:
        return {}
    own = {k: heard(x) for k, x in ch.items()}
    g = {k: 0.0 for k in ch}
    for turn in range(3):
        whole = heard(sum(x * 10 ** (g[k] / 20) for k, x in ch.items()))
        for k in ch:
            lo, hi = WINDOW.get(k, (-18, -6))
            if k in rule:
                hi += 6
            at = own[k] + g[k] - whole
            if at > hi:
                g[k] -= (at - hi) * 0.85
            elif at < lo:
                g[k] += (lo - at) * 0.85
            g[k] = float(np.clip(g[k], -10, 13))
    if report is not None:
        whole = heard(sum(x * 10 ** (g[k] / 20) for k, x in ch.items()))
        report['desk'] = {k: (round(own[k] - heard(sum(ch.values())), 1), round(own[k] + g[k] - whole, 1)) for k in ch}
        report['faders'] = {k: round(v, 1) for k, v in g.items() if abs(v) > .05}
    return {k: 10 ** (v / 20) for k, v in g.items()}


# ---------- one colour for the whole record: what each song has too much or too little of, against the same curve ----------
BANDS = np.array([50, 63, 80, 100, 125, 160, 200, 250, 315, 400, 500, 630, 800, 1000, 1250, 1600, 2000, 2500, 3150, 4000, 5000, 6300, 8000, 10000, 12500])
CURVE = np.interp(np.log2(BANDS), np.log2([50, 80, 125, 250, 500, 1000, 2000, 4000, 8000, 12500]), [-3.0, 0.5, 1.5, 0.0, -2.0, -5.5, -10.5, -16.0, -24.0, -33.0])


def colour(x):
    """energy in each third of an octave, in dB, the average at zero"""
    n = x.shape[1]
    Y = (np.abs(np.fft.rfft(x, axis=1)) ** 2).sum(0)
    f = np.fft.rfftfreq(n, 1 / SR)
    c = np.concatenate([[0.0], np.cumsum(Y)])
    at = lambda q: c[np.clip((q * n / SR).astype(int), 0, len(c) - 1)]
    e = 10 * np.log10(np.maximum(1e-12, at(BANDS * 2 ** (1 / 6)) - at(BANDS * 2 ** (-1 / 6))))
    w = (BANDS > 90) & (BANDS < 5000)
    return e - (e[w] - CURVE[w]).mean()


# a mine is darker than a dance floor, but not by much: how far the top may lean from the curve (dB from 2 kHz up)
LEAN = {'tunel': -3.0, 'notredame': -2.0, 'noite': -2.0, 'sotao': -1.0, 'ninar': -1.5, 'balada': -1.5, 'jardim': -1.0, 'piramide': 1.5, 'feira': 1.0, 'feira0': 1.0, 'olodum': 1.0, 'surpresa': 1.0, 'prova': 1.0}


def same_colour(x, name='', how=0.62, most=4.5):
    """a wide, gentle equaliser, drawn for this song. The song is a loop, so the filter goes round with it"""
    d = CURVE + LEAN.get(name, 0.0) * np.interp(np.log2(BANDS), [9.0, 11.0], [0.0, 1.0]) - colour(x)
    d = np.convolve(np.pad(d, 2, 'edge'), [.1, .22, .36, .22, .1], 'valid') * how
    d[BANDS < 60] = np.minimum(d[BANDS < 60], 1.0)          # nothing is dug out of where there is nothing
    d[BANDS > 8500] = np.minimum(d[BANDS > 8500], 3.0)
    d = np.clip(d, -most, most)
    f = np.fft.rfftfreq(x.shape[1], 1 / SR)
    g = 10 ** (np.interp(np.log2(np.maximum(f, 1.0)), np.log2(BANDS), d) / 20)
    return np.fft.irfft(np.fft.rfft(x, axis=1) * g, x.shape[1], axis=1).astype(np.float32), d


def duck(kicks, n, pump):
    """the pads step back for the kick, as in the web version"""
    rate = 500
    g = np.ones(int(n / SR * rate) + 2)
    hit = np.zeros_like(g, bool)
    for t in kicks:
        hit[min(len(g) - 1, int(t * rate))] = True
    v, down = 1.0, 0
    for k in range(len(g)):
        if hit[k]:
            down = int(0.08 * rate)
        if down > 0:
            v += ((0.42 if pump else 0.62) - v) * (1 - np.exp(-1 / rate / 0.012))
            down -= 1
        else:
            v += (1.0 - v) * (1 - np.exp(-1 / rate / (0.11 if pump else 0.17)))
        g[k] = v
    return np.interp(np.arange(n) / SR, np.arange(len(g)) / rate, g).astype(np.float32)


def record(song, report=None):
    name, dur = song['id'], song['dur']
    N = int(round(dur * SR))
    M = N + int(TAIL * SR)
    ch, last, cache, kicks, tone = {}, {}, {}, [], []
    for t, ins, note, d, v in song['events']:
        if ins == 'tone':
            tone.append((t, note, d))
            continue
        if ins in ('kick', 'kick2'):
            kicks.append(t)
        come = 0.0
        w = B.player(ins, name) if ins in B.CAST else None
        if w is not None and ('slide' in w or 'glide' in w):
            L = last.get(ins)
            tied = L is not None and t >= L[0] and t - L[0] < L[2] + (0.3 if 'slide' in w else 0.09)
            come = float(np.clip(L[1] - note, -12, 12)) if tied else (0.0 if 'slide' in w else -w['glide'])
            last[ins] = (t, note, d)
        lev = 0.3 if v < 0.24 else (0.5 if v < 0.5 else 0.85)
        if ins in B.CAST:
            key = (ins, note, round(d, 2), lev, come)
            y = cache.get(key)
            if y is None:
                y = cache[key] = B.voice(w, note, d, lev, come)
        else:
            key = (ins, note, round(d, 1) if ins == 'whisper' else 0, lev)
            y = cache.get(key)
            if y is None:
                y = cache[key] = B.drum(ins, note, d, lev)
        a = int(t * SR)
        x = ch.get(ins)
        if x is None:
            x = ch[ins] = np.zeros(M, np.float32)
        m = min(len(y), M - a)
        x[a:a + m] += y[:m] * (v * B.gain(ins, name, note))
    # what is still sounding when the song comes round again
    for x in ch.values():
        x[:M - N] += x[N:]
    ch = {k: x[:N] for k, x in ch.items()}
    for k, g in desk(ch, name, report).items():
        ch[k] = ch[k] * g
    pre = min(N, int(8 * SR))         # everything below remembers what came before: it hears the end of the loop first
    P = N + pre
    roll = lambda x: np.concatenate([x[..., N - pre:], x], -1)
    dry, send, echo, soft = np.zeros((2, P), np.float32), np.zeros(P, np.float32), np.zeros(P, np.float32), np.zeros(P, np.float32)
    for ins, x in ch.items():
        p, s, e, breathe = B.SEAT.get(ins, (0, .2, 0, 0))
        x = roll(x)
        if breathe:
            soft += x
            continue
        a = (p + 1) * np.pi / 4
        dry[0] += x * np.cos(a) * 1.414
        dry[1] += x * np.sin(a) * 1.414
        send += x * s
        echo += x * e
    if soft.any():
        soft *= np.concatenate([duck([t + dur for t in kicks if t > dur - 8] and [t - (dur - pre / SR) for t in kicks if t > dur - pre / SR] + [t + pre / SR for t in kicks], P, song.get('pump'))])
        dry += soft * 0.8
        send += soft * 0.42
        t = np.arange(P) / SR
        for k, (base, deep, rate) in enumerate([(.0113, .003, .29), (.0171, .0038, .21)]):
            rate = max(1, round(rate * dur)) / dur         # a whole number of turns in the loop
            dry[k] += moving(soft, (base + deep * np.sin(2 * np.pi * rate * (t - pre / SR))) * SR) * 0.62
    if echo.any():
        T = int(0.75 * 60.0 / song['bpm'] * SR)
        y = echo
        for k in range(1, 6):
            y = B.lowpass(np.concatenate([np.zeros(T, np.float32), y[:-T]]), 1500, 2)
            dry[k % 2] += y * 0.55 * 1.2
            dry[1 - k % 2] += y * 0.55 * 0.7
            send += y * 0.3
            y = y * 0.34
    ir = hall(*PLACE.get(name, ROOM))
    for k in range(2):
        dry[k] += signal.fftconvolve(send, ir[k])[:P] * 0.5
    # the tape: rounded off, a slow wobble, a touch of saturation
    top = np.full(P // 512 + 1, (float(song.get('tone') or 3200) if tone else np.clip(float(song.get('tone') or 3200), 5200, 9500)) * 1.3)
    if tone:
        v = top[0]
        tone.sort()
        goal, slow, j = v, .1, 0
        for k in range(len(top)):
            now = k * 512 / SR - pre / SR
            while j < len(tone) and tone[j][0] <= now:
                goal, slow = tone[j][1] * 1.3, max(.02, tone[j][2] / 3)
                j += 1
            v += (goal - v) * (1 - np.exp(-512 / SR / slow))
            top[k] = v
    x = lowpass_moving(dry, top)
    x = np.array([B.lowpass(x[k], max(9000.0, float(song.get('air') or 5600)) * 1.25, 1) for k in range(2)])
    t = np.arange(P) / SR - pre / SR
    f1, f2 = max(1, round(.43 * dur)) / dur, max(1, round(4.7 * dur)) / dur
    wob = (.004 + .0012 * np.sin(2 * np.pi * f1 * t) + .00005 * np.sin(2 * np.pi * f2 * t)) * SR
    x = np.array([moving(x[k], wob) for k in range(2)])
    x = shelf(x, 2500, -4.0)
    x = B.highpass(x[0], 32), B.highpass(x[1], 32)
    x = np.array(x)
    x *= 10 ** ((-17.0 - loudness(x[:, pre:])) / 20)          # into the tape at the same strength, whatever the song
    x = np.tanh(1.25 * x) / 1.25
    # a hand on the fader: only what jumps out of the whole is held back
    e = np.sqrt(signal.lfilter([1 - np.exp(-1 / SR / .09)], [1, -np.exp(-1 / SR / .09)], (x ** 2).mean(0)))
    over = np.maximum(0.0, 20 * np.log10(np.maximum(e, 1e-5)) + 13.0)
    x = x * 10 ** (-over * 0.5 / 20)
    x = x[:, pre:]
    if ALONE.get(name, 0) is not None:
        x, d = same_colour(x, name)
        if report is not None:
            report['eq'] = [round(float(q), 1) for q in d]
    x *= 10 ** ((LEVEL - loudness(x)) / 20)
    peak = np.abs(x).max()
    if peak > 0.84:
        x = np.tanh(x / 0.84 * 1.05) * 0.84
    if report is not None:
        report.update(lufs=round(float(loudness(x)), 1), peak=round(float(20 * np.log10(np.abs(x).max())), 1), secs=round(dur, 1))
    return x.astype(np.float32)


def blocks(path):
    """where each block of sound of an .ogg ends"""
    b, at, part, packs = open(path, 'rb').read(), 0, b'', []
    while at < len(b):
        n = b[at + 26]
        table, at = b[at + 27:at + 27 + n], at + 27 + n
        for k in table:
            part += b[at:at + k]
            at += k
            if k < 255:
                packs.append(part)
                part = b''
    size = 1 << (packs[0][28] & 15), 1 << (packs[0][28] >> 4)
    was, end, out = 0, 0, []
    for q in packs[3:]:
        now = size[q[0] >> 1 & 1]
        end += (was + now) // 4 if was else 0
        was = now
        out.append(end)
    return out


def save(x, path, quality=2.0):
    """Coding leaves a little noise at both ends of a file, and there it would tick every time round. So the song goes on for a
    moment after its last bar, and begins out of nothing: when the last bar ends the engine crosses one into the other. It only
    does so with what is left of one block, so the turn has to fall where a block begins: a moment before the first note, where
    nothing is being struck. How long the loop is goes written in the file (LOOPSTART and LOOPLENGTH, in samples)."""
    N, early = x.shape[1], EARLY
    for turn in range(48):
        if turn and turn % 8 == 0:  # drums on every side of it: look a little further away
            early = int(EARLY * (.75, 1.5, .5, 2.0, 1.25)[turn // 8 - 1])
        y = np.roll(x, early, 1)
        y = np.concatenate([y, y[:, :AFTER]], 1)
        y[:, :FADE] *= np.arange(FADE, dtype=np.float32) / FADE
        p = subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', '-c:a', 'libvorbis', '-q:a', str(quality), '-map_metadata', '-1',
                            '-metadata', 'LOOPSTART=0', '-metadata', 'LOOPLENGTH=%d' % N, path], input=y.T.tobytes())
        if p.returncode:
            raise SystemExit('ffmpeg could not write ' + path)
        left = next(e for e in blocks(path) if e > N) - N
        if left >= FADE:
            return early
        early -= left
    raise SystemExit('no clean way round for ' + path)


if __name__ == '__main__':
    scores, out = sys.argv[1], sys.argv[2]
    names = sys.argv[3:] or sorted(f[:-5] for f in os.listdir(scores) if f.endswith('.json'))
    os.makedirs(out, exist_ok=True)
    for n in names:
        r = {}
        x = record(json.load(open('%s/%s.json' % (scores, n))), r)
        early = save(x, '%s/%s.ogg' % (out, n))
        faders = json.load(open(MESA)) if os.path.exists(MESA) else {}
        faders[n] = r.get('faders', {})
        json.dump(faders, open(MESA, 'w'), separators=(',', ':'))
        if os.environ.get('MESA'):
            print('   ', ' '.join('%s %+.0f>%+.0f' % (k, a, b) for k, (a, b) in sorted(r.get('desk', {}).items(), key=lambda q: -q[1][1])))
            print('    eq', r.get('eq'))
        print('%-12s %6.1f s  %5.1f LUFS  pico %5.1f dB  %4d KB  volta %d antes' % (n, r['secs'], r['lufs'], r['peak'], os.path.getsize('%s/%s.ogg' % (out, n)) // 1024, early), flush=True)
