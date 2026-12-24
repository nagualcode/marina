"""The band: who plays each part of the songbook, with which sound of nostalgia.sf2, where they sit and how loud they are.
Every instrument here is a sound of the bank, shaped the way a sound engineer would: a softer or brighter tone with the
strength of the hand, a vibrato that comes late, a felt over the strings. Only brushes, drops and wind are made of noise."""
import json
import os
import numpy as np
from scipy import signal
from sf2 import Bank, seconds

SR = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
BANK = Bank(HERE + '/nostalgia.sf2')
LOUD = json.load(open(HERE + '/forca.json'))          # how loud a note of each part should be (half strength), pitch by pitch


def hz(m):
    return 440.0 * 2.0 ** ((m - 69) / 12.0)


# ---------- the samples, ready to be read at any speed ----------
_src = {}


def _source(g, long):
    """a sample four times finer, its loop unrolled for as long as it is needed (in samples of its own)"""
    a, b, l0, l1 = BANK.shape(g)
    key = (a, b, l0, l1)
    have = _src.get(key)
    if have is not None and (l0 < 0 or len(have) >= 4 * long):
        return have
    if l0 >= 0:
        n = max(long, l1 - a + 8)
        times = int(np.ceil((n - (l0 - a)) / (l1 - l0))) + 1
        x = np.concatenate([BANK.pcm[a:l0], np.tile(BANK.pcm[l0:l1], times)])[:n + 64]
    else:
        x = np.concatenate([BANK.pcm[a:b], np.zeros(64, np.float32)])
    _src[key] = signal.resample_poly(x, 4, 1).astype(np.float32)
    return _src[key]


def tuning(name):
    return TUNE.get(name, 0.0)


# how far each sample is from the note it claims, in cents (measured by medir.py)
TUNE = {}
_t = HERE + '/afinacao.json'
if os.path.exists(_t):
    TUNE = json.load(open(_t))


def read(g, note, dur, vib=0.0, vib_hz=5.0, vib_in=0.4, glide=0.0, glide_t=0.05, cents=0.0):
    """dur seconds of a voice at a pitch; vib in cents, glide in semitones from which it comes"""
    s = BANK.samples[g['sampleID']]
    ct = (note - BANK.root(g)) * g['scaleTuning'] + 100 * g.get('coarseTune', 0) + g.get('fineTune', 0) + s['corr'] + cents - tuning(s['name'])
    n = int(dur * SR)
    k = 2.0 ** (ct / 1200.0) * s['rate'] / SR
    if vib or glide:
        t = np.arange(n) / SR
        c = np.zeros(n)
        if vib:
            c += vib * np.clip((t - vib_in * 0.5) / vib_in, 0.0, 1.0) * np.sin(2 * np.pi * vib_hz * t)
        if glide:
            c += 100.0 * glide * np.exp(-t / glide_t * 3.0)
        pos = np.cumsum(k * 2.0 ** (c / 1200.0))
        pos -= pos[0]
    else:
        pos = np.arange(n) * k
    x = _source(g, int(pos[-1]) + 80 if n else 80)
    if k > 1.15:                      # read faster than it was recorded: what would fold back is taken out first
        key = ('lp', g['sampleID'], round(k * 4))
        if key not in _src or len(_src[key]) < len(x):
            _src[key] = signal.sosfiltfilt(signal.butter(6, 0.92 / 4.0 / k, output='sos'), x).astype(np.float32)
        x = _src[key]
    p = pos * 4.0
    i = p.astype(np.int64)
    end = len(x) - 2
    f = (p - i).astype(np.float32)
    over = i >= end
    i = np.minimum(i, end)
    y = x[i] * (1.0 - f) + x[i + 1] * f
    y[over] = 0.0
    return y


def envelope(n, d, attack, decay, sustain, release, hold=0.0):
    """attack straight, the rest falling in decibels; d: when the finger lets go (None: never)"""
    t = np.arange(n, dtype=np.float32) / SR
    e = np.minimum(t / max(attack, 0.001), 1.0)
    if decay > 0.0:
        fall = np.maximum(-100.0 / decay * np.maximum(t - attack - hold, 0.0), 20.0 * np.log10(max(sustain, 1e-5)))
        e = e * 10.0 ** (fall / 20.0)
    if d is not None:
        e = e * 10.0 ** (-np.maximum(t - d, 0.0) * 60.0 / release / 20.0)
    m = min(n, int(0.012 * SR))
    if m:
        e[-m:] *= np.linspace(1.0, 0.0, m, dtype=np.float32)
    return e


def level(x, how=0.75, start=0.05):
    """samples made of several players beat against each other, faster on the high notes: a hand on the fader keeps them even"""
    w = int(0.05 * SR)
    if len(x) < 4 * w:
        return x
    e = np.sqrt(np.convolve(x ** 2, np.hanning(w) / np.hanning(w).sum(), 'same')) + 1e-6
    a = min(int(start * SR) + w, len(x) - 1)
    ref = np.median(e[a:])
    g = np.clip((ref / e) ** how, 0.35, 2.8)
    g[:a] = g[a]
    return (x * g).astype(np.float32)


def lowpass(x, f, order=1, q=None):
    f = min(f, SR * 0.46)
    if q:
        w = 2 * np.pi * f / SR
        al = np.sin(w) / (2 * q)
        c = np.cos(w)
        b = np.array([(1 - c) / 2, 1 - c, (1 - c) / 2]) / (1 + al)
        a = np.array([1, -2 * c / (1 + al), (1 - al) / (1 + al)])
        return signal.lfilter(b, a, x).astype(np.float32)
    return signal.sosfilt(signal.butter(order, f / (SR / 2), output='sos'), x).astype(np.float32)


def highpass(x, f, order=1):
    return signal.sosfilt(signal.butter(order, f / (SR / 2), 'high', output='sos'), x).astype(np.float32)


def bandpass(x, f, q):
    w = 2 * np.pi * min(f, SR * 0.45) / SR
    al = np.sin(w) / (2 * q)
    return signal.lfilter([al / (1 + al), 0, -al / (1 + al)], [1, -2 * np.cos(w) / (1 + al), (1 - al) / (1 + al)], x).astype(np.float32)


def swept(x, freqs, q=0.8, kind='low'):
    """a filter that moves: freqs has a value for every 64 samples"""
    out = np.empty_like(x)
    zi = np.zeros(2)
    for k in range(0, len(x), 64):
        w = 2 * np.pi * min(freqs[min(k // 64, len(freqs) - 1)], SR * 0.45) / SR
        al = np.sin(w) / (2 * q)
        c = np.cos(w)
        b = np.array([(1 - c) / 2, 1 - c, (1 - c) / 2]) if kind == 'low' else np.array([al, 0, -al])
        out[k:k + 64], zi = signal.lfilter(b / (1 + al), [1, -2 * c / (1 + al), (1 - al) / (1 + al)], x[k:k + 64], zi=zi)
    return out


_rng = np.random.default_rng(7)
NOISE = _rng.standard_normal(SR * 12).astype(np.float32) * 0.33

# ---------- who plays what ----------
# p: program of the bank (or (bank, program)); key: played this many semitones higher; tone: (low, times the pitch, times the
# strength) where the sound is rounded off; a, r: attack and release when they differ from the bank's; damp: the finger stops
# the string; ring: how long it may ring; vib: cents, speed, delay; also: other voices [program, semitones, cents, level]
CAST = {
    'pno': dict(p=0, tone=(900, 5.0, 2600), damp=0.35, ring=4.0),
    'vibe': dict(p=11, tone=(700, 3.1, 900), damp=0.9, ring=4.0, trem=(4.9, 0.22)),
    'bell': dict(p=10, tone=(1500, 7.0, 3000), ring=3.2),
    'kal': dict(p=10, tone=(500, 2.6, 500), ring=1.6, fall=1.7, a=0.004),
    'rub': dict(p=10, tone=(420, 3.4, 700), ring=1.5, fall=1.15, a=0.003),
    'wood': dict(p=113, key=0, tone=(900, 5.0, 1200), ring=0.5),
    'pan': dict(p=114, tone=(1400, 6.0, 2400), ring=2.4),
    'harp': dict(p=24, tone=(1100, 7.0, 2600), ring=3.0),
    'cravo': dict(p=6, tone=(1800, 9.0, 3000), damp=0.5, ring=2.6),
    'ep': dict(p=4, tone=(900, 4.6, 2400), damp=0.3, ring=4.0, trem=(5.4, 0.10)),
    'bass': dict(p=32, key=12, tone=(260, 5.5, 700), damp=0.12, ring=2.4, fall=3.4, a=0.004, also=[(87, 0, 0, 0.55)]),       # the bank's bass, with the belly of the fretless one under it
    'fbass': dict(p=36, tone=(420, 7.0, 1900), a=0.003, r=0.09),
    'sub': dict(p=87, tone=(120, 3.0, 200), a=0.03, r=0.35),
    'sax': dict(p=60, tone=(700, 4.6, 1500), a=0.035, r=0.16, vib=(11, 5.0, 0.55), glide=0.5, also=[(73, 12, 0, 0.10)]),
    'flute': dict(p=73, tone=(1100, 4.5, 1500), a=0.035, r=0.18, vib=(10, 5.2, 0.45), breath=0.05),
    'reed': dict(even=1, p=21, tone=(1200, 5.5, 1800), a=0.03, r=0.12, vib=(3, 5.6, 0.3)),
    'lead': dict(even=1, p=80, tone=(700, 4.6, 1200), a=0.012, r=0.28, vib=(12, 5.4, 0.45), slide=0.09),
    'seq': dict(p=80, tone=(420, 3.2, 2400), pluck=0.16, a=0.003, r=0.1),
    'clav': dict(p=7, tone=(3600, 0.0, 1200), hp=320, a=0.001, r=0.05, short=0.16),
    'organ': dict(even=1, p=17, tone=(1500, 4.0, 900), a=0.012, r=0.1, trem=(6.2, 0.10)),
    'wah': dict(p=27, tone=(4200, 0.0, 0), wah=(380, 2100, 620), a=0.002, r=0.1),
    'vox': dict(even=1, p=52, tone=(1300, 4.0, 900), a=0.09, r=0.5, vib=(9, 5.0, 0.3), also=[(53, 0, 7, 0.16)]),
    'str': dict(even=1, p=48, tone=(1500, 5.0, 1200), a=0.24, r=0.8, vib=(5, 5.3, 0.5)),
    'pad': dict(even=1, p=52, tone=(520, 2.4, 500), a=0.9, r=1.6, also=[(48, 0, -8, 0.30), (48, 0, 9, 0.30)]),
    'brass': dict(p=61, tone=(650, 4.4, 1600), a=0.03, r=0.18),
    # Paris: a concert harp (the bank has none, so its strings are drawn one partial at a time) and a celesta
    'harpa': dict(strings=1),
    'celesta': dict(p=8, tone=(1500, 6.5, 2600), ring=2.4, fall=2.0, a=0.002),
    # the street, the dance floor, the block party
    'gtr': dict(p=27, tone=(1500, 5.0, 2600), hp=200, a=0.002, r=0.06),
    'hit': dict(p=55, tone=(1500, 4.0, 2800), hp=120, ring=0.75),
    'sbass': dict(p=38, tone=(260, 4.0, 1300), a=0.003, r=0.08),
    'agogo': dict(p=113, tone=(2600, 8.0, 3400), hp=500, ring=0.85),
    'disco': dict(even=1, p=62, tone=(1500, 4.2, 2600), a=0.006, r=0.12, also=[(81, 0, 9, 0.6), (81, 12, -7, 0.22), (48, 0, 0, 0.3)]),
}
# another player for the same part, for a whole song
GUESTS = {
    'gaita': dict(p=22, tone=(900, 4.4, 1500), a=0.03, r=0.14, vib=(9, 5.2, 0.4), glide=0.35),
    'corne': dict(even=1, p=68, tone=(800, 4.0, 900), a=0.05, r=0.2, vib=(8, 5.0, 0.5), glide=0.3),
    'surdina': dict(p=56, tone=(1900, 2.2, 700), hp=420, a=0.03, r=0.14, vib=(10, 5.0, 0.5), glide=0.4),
    'pungi': dict(even=1, p=107, tone=(900, 3.8, 900), a=0.03, r=0.18, vib=(12, 5.2, 0.45), glide=0.5),
    'violino': dict(even=1, p=48, tone=(1500, 5.2, 1400), a=0.06, r=0.25, vib=(13, 5.6, 0.3), glide=0.3),
    'metais': dict(p=61, tone=(700, 4.6, 1900), a=0.02, r=0.12, vib=(5, 5.2, 0.5), glide=0.3),
    'sintetica': dict(even=1, p=53, tone=(900, 4.2, 1200), a=0.04, r=0.3, vib=(9, 5.2, 0.4), glide=0.4),
    'robo': dict(even=1, p=53, tone=(2600, 3.0, 1500), a=0.02, r=0.16, also=[(80, 0, 6, 0.18), (52, 0, -5, 0.6)]),
    'pan_flauta': dict(p=75, tone=(1100, 5.0, 1300), a=0.03, r=0.26, vib=(12, 5.0, 0.45), breath=0.09),
    'trompa': dict(p=60, tone=(600, 4.2, 1300), a=0.05, r=0.3, vib=(5, 5.0, 0.6)),
    'musette': dict(even=1, p=23, tone=(1300, 5.6, 1800), a=0.03, r=0.12, vib=(3, 5.6, 0.3), also=[(23, 0, 13, 0.7), (21, 0, -11, 0.45)]),
    'realejo': dict(p=18, tone=(1500, 4.4, 900), a=0.02, r=0.08, also=[(73, 12, 5, 0.5), (75, 0, -6, 0.6)]),
    'catedral': dict(p=19, tone=(1500, 4.6, 600), a=0.09, r=0.9),
    'harpa': dict(strings=1),
    'pizz': dict(p=45, tone=(1400, 7.0, 2000), ring=1.1),
    # the jazz of chapter 5. The bank's saxophones are a plain brass sample: the body of the horn is put back with three resonances and some air
    'tenor': dict(p=66, tone=(1000, 3.6, 1500), a=0.045, r=0.14, vib=(15, 5.0, 0.45), glide=0.7, breath=0.11, forms=[(520, 1.3, 5.0), (1250, 2.2, 5.5), (2700, 2.6, 5.0)]),
    'clarinete': dict(p=71, tone=(900, 3.4, 1100), a=0.03, r=0.12, vib=(5, 5.0, 0.6), glide=0.3, breath=0.03, forms=[(1500, 1.6, 3.5)]),
    'trompete': dict(p=56, tone=(1100, 3.6, 1700), a=0.028, r=0.13, vib=(9, 5.2, 0.45), glide=0.4),
    'bigband': dict(p=61, tone=(900, 4.6, 2300), a=0.018, r=0.1, vib=(6, 5.2, 0.5), glide=0.35, also=[(56, 0, 6, 0.35)]),
    'sinte': dict(even=1, p=62, tone=(1500, 4.2, 2600), a=0.006, r=0.12, also=[(81, 0, 9, 0.6), (81, 12, -7, 0.22)]),
    'oboe': dict(even=1, p=68, tone=(1000, 4.4, 1300), a=0.045, r=0.16, vib=(8, 5.1, 0.45), glide=0.3),
    'cello': dict(even=1, p=42, tone=(700, 4.4, 1200), a=0.09, r=0.35, vib=(13, 5.3, 0.35), glide=0.3),
}
SONGS = {
    'title': dict(),
    'vila': dict(),
    'festa': dict(sax='gaita', brass='trompa'),
    'bosque': dict(sax='trompa', flute='pan_flauta'),
    'praia': dict(sax='gaita'),
    'tunel': dict(sax='corne', reed='musette'),
    'colina': dict(sax='pan_flauta'),
    'cratera': dict(sax='tenor', vox='robo'),
    'feira': dict(sax='tenor', brass='bigband'), 'feira0': dict(),
    'jardim': dict(harp='cravo', sax='trompa'),
    'deserto': dict(sax='pungi'),
    'piramide': dict(vox='robo', str='violino'), 'piramide0': dict(),
    'voo': dict(vox='sintetica'),
    # Paris: no accordion any more. A harp, an oboe, a cello, a horn far away
    'sotao': dict(harp='harpa', reed='oboe'),
    'dauphine': dict(harp='harpa', reed='oboe', sax='cello'),
    'cais': dict(harp='harpa', reed='oboe', sax='cello'),
    'notredame': dict(harp='harpa', organ='catedral', brass='trompa'),
    'torres': dict(harp='harpa', sax='corne', reed='oboe'),
    'marte': dict(harp='harpa', organ='realejo', reed='oboe', brass='trompa'),
    'montmartre': dict(harp='harpa', reed='oboe', sax='cello', brass='trompa'),
    'bagatelle': dict(harp='harpa', reed='oboe', sax='cello', brass='trompa'),
    'aurora': dict(harp='harpa', sax='cello', brass='trompa', reed='oboe'),
    'voo3': dict(harp='harpa', sax='cello', brass='trompa', reed='oboe'),
    'barra': dict(sax='gaita'),
    'mercado': dict(sax='trompa'),
    'pelourinho': dict(sax='trompa', flute='pan_flauta'),
    'olodum': dict(brass='metais', sax='trompa'),
    'casa': dict(sax='clarinete'),
    'quarto': dict(sax='clarinete'),
    'rua': dict(sax='surdina'),
    'farmacia': dict(sax='tenor'),
    'praca': dict(sax='tenor'), 'praca0': dict(),
    'balada': dict(sax='tenor'),
    'surpresa': dict(brass='bigband', sax='tenor'),
    'ninar': dict(sax='clarinete'),
    'porto': dict(sax='trompa'),
    'prova': dict(brass='metais'),
    'dunas': dict(sax='pan_flauta'),
    'aeroporto': dict(sax='corne'),
    'noite': dict(flute='pan_flauta'),
    'voo4': dict(sax='gaita', str='violino'),
}
# the drums: which key of which kit, how it is rounded, how long it may sound
DRUMS = {
    'kick': dict(k=(0, 36), tone=700, ring=0.5), 'kick2': dict(k=(16, 36), tone=2600, ring=0.6), 'snare': dict(k=(16, 38), tone=5200, ring=0.5),
    'clap': dict(k=(0, 39), tone=5200, ring=0.4), 'hat': dict(k=(0, 42), tone=9500, ring=0.2), 'ohat': dict(k=(0, 46), tone=9000, ring=0.5),
    'prato': dict(k=(0, 49), tone=7500, ring=2.2), 'ride': dict(k=(0, 51), tone=6500, ring=1.0), 'shaker': dict(k=(0, 82), tone=8500, ring=0.25),
    'brush': dict(k=(0, 69), tone=4200, ring=0.25), 'conga': dict(k=(0, 63), tone=3800, ring=0.6, tuned=60), 'bongo': dict(k=(0, 60), tone=4600, ring=0.4, tuned=67),
    'clave': dict(k=(0, 75), tone=5200, ring=0.3), 'tom': dict(k=(0, 41), tone=1600, ring=0.8, tuned=43), 'rim': dict(k=(0, 85), tone=3600, ring=0.2),
    'cowbell': dict(k=(0, 56), tone=4000, ring=0.4),
    # Bahia: the surdos are the timpani of the bank with a hand on the skin (they are tuned, so the drums sing the bass notes of the song)
    'surdo': dict(p=47, tone=780, ring=0.9, skin=0.24), 'pand': dict(k=(0, 54), tone=8200, ring=0.16),
}
# where they sit (left -1, right 1), how much goes to the hall and to the echo, and whether they breathe with the kick
SEAT = {
    'pad': (0, .35, 0, 1), 'sub': (0, 0, 0, 0), 'kick': (0, .04, 0, 0), 'rub': (.12, .35, .3, 0), 'wood': (-.15, .2, 0, 0), 'bell': (.18, .5, .32, 0),
    'harpa': (-.24, .5, .1, 0), 'celesta': (.24, .5, .2, 0), 'gtr': (.34, .16, 0, 0), 'hit': (0, .34, 0, 0), 'sbass': (0, .03, 0, 0), 'agogo': (.3, .24, 0, 0),
    'disco': (0, .3, 0, 1), 'scratch': (-.2, .1, .1, 0), 'boom': (0, .03, 0, 0), 'cow8': (.22, .1, 0, 0),
    'pan': (-.08, .3, .25, 0), 'ep': (-.14, .35, .2, 1), 'harp': (.22, .4, .15, 0), 'kal': (-.2, .4, .3, 0), 'flute': (.05, .48, .25, 0), 'reed': (-.10, .3, 0, 0),
    'lead': (0, .42, .4, 0), 'seq': (.15, .3, .35, 0), 'fbass': (0, .03, 0, 0), 'clav': (.25, .12, 0, 0), 'organ': (-.2, .32, 0, 1), 'wah': (.3, .22, 0, 0),
    'vox': (0, .45, .22, 1), 'str': (0, .45, 0, 1), 'brass': (.1, .3, 0, 0), 'sax': (.06, .4, .15, 0), 'pno': (-.12, .28, 0, 0), 'vibe': (.16, .42, .18, 0),
    'bass': (0, .06, 0, 0), 'brush': (.22, .16, 0, 0), 'swish': (.22, .16, 0, 0), 'ride': (.32, .18, 0, 0), 'kick2': (0, .02, 0, 0), 'snare': (.05, .18, 0, 0),
    'clap': (0, .25, 0, 0), 'hat': (.3, .05, 0, 0), 'ohat': (.3, .05, 0, 0), 'shaker': (-.35, .06, 0, 0), 'conga': (-.25, .2, 0, 0), 'bongo': (.3, .2, 0, 0),
    'surdo': (0, .14, 0, 0), 'tri': (.36, .2, 0, 0), 'pand': (.28, .16, 0, 0), 'clave': (.4, .2, 0, 0), 'cowbell': (.2, .1, 0, 0), 'tom': (0, .3, 0, 0), 'drip': (0, .6, .4, 0), 'rim': (.2, .1, 0, 0), 'whisper': (0, .6, 0, 0), 'prato': (.25, .3, 0, 0),
}
SUSTAINED = {'sub', 'fbass', 'sbass', 'gtr', 'sax', 'flute', 'reed', 'lead', 'organ', 'wah', 'vox', 'str', 'pad', 'brass', 'seq', 'clav'}


def player(part, song=''):
    who = SONGS.get(song, {}).get(part)
    return GUESTS.get(who) or CAST.get(who) or CAST[part]


def harp_string(note, v):
    """one string of a harp, plucked: the partials are there or not depending on where the finger pulls it, and the high ones leave first"""
    f = hz(note)
    long = float(np.interp(note, [36, 60, 84, 100], [2.6, 1.7, 0.75, 0.4]))
    n = int(min(5.0, long * 3.2) * SR)
    t = np.arange(n) / SR
    y = np.zeros(n)
    for k in range(1, 25):
        fk = f * k * np.sqrt(1 + 0.00006 * k * k)
        if fk > 11000:
            break
        a = np.sin(np.pi * k * 0.31) / k ** (1.55 - 0.35 * min(v, 1.0))
        y += a * np.sin(2 * np.pi * fk * t + k) * np.exp(-t / (long / (1 + 0.42 * (k - 1))))
    y += 0.05 * NOISE[:n] * np.exp(-t / 0.004)
    return (y * np.minimum(t / 0.0015, 1.0) * np.minimum((n - np.arange(n)) / (0.05 * SR), 1.0)).astype(np.float32)


def peak(x, f, q, db):
    """a resonance"""
    a, w = 10 ** (db / 40), 2 * np.pi * f / SR
    al, c = np.sin(w) / (2 * q), np.cos(w)
    return signal.lfilter(np.array([1 + al * a, -2 * c, 1 - al * a]) / (1 + al / a), [1, -2 * c / (1 + al / a), (1 - al / a) / (1 + al / a)], x)


def _tone(w, note, v):
    lo, times, more = w['tone']
    return lo + times * hz(note) + more * min(v, 1.0)


def voice(w, note, d, v, come=0.0):
    """one note of a player: note, how long the finger stays (seconds), how strong, and the semitones it slides from"""
    if 'strings' in w:
        return harp_string(note, v)
    held = 'ring' not in w
    vib = w.get('vib')
    parts = [(w['p'], w.get('key', 0), 0.0, 1.0)] + list(w.get('also', []))
    total = None
    for prog, up, cents, loud in parts:
        for g in BANK.voices(0, prog, max(0, min(127, note + up))):
            rel = w.get('r', min(0.6, seconds(g['releaseVolEnv']) * 0.6))
            if held:
                dd = min(d, w['short']) if 'short' in w else d
                n = dd + rel * 1.3 + 0.02
                e = envelope(int(n * SR), dd, w.get('a', 0.01), 0.0, 1.0, rel)
            else:
                n = min(w['ring'], d + w['damp'] * 1.4) if 'damp' in w else w['ring']
                dec = w['fall'] * 100.0 / 60.0 if 'fall' in w else (seconds(g['decayVolEnv']) if g['sustainVolEnv'] > 0 else 0.0)
                e = envelope(int(n * SR), d if 'damp' in w else None, w.get('a', 0.002), dec, 10 ** (-g['sustainVolEnv'] / 200.0), w.get('damp', 1.0) if 'damp' in w else 1.0)
            y = read(g, note + up, n, *(vib if vib and d > 0.3 else (0.0, 5.0, 0.4)), glide=come, glide_t=w.get('slide', 0.05), cents=cents)
            if w.get('even'):
                y = level(y)
            m = min(len(y), len(e))
            y = y[:m] * e[:m] * loud
            if total is None:
                total = y
            else:
                if len(total) < m:
                    total = np.pad(total, (0, m - len(total)))
                total[:m] += y
            break
    y = total
    f = _tone(w, note, v)
    if 'pluck' in w:                  # a filter that shuts by itself
        t = np.arange(0, len(y), 64) / SR
        y = swept(y, hz(note) * 1.3 + 300 + (f - hz(note) * 1.3) * np.exp(-t / 0.075), 2.6)
        y *= envelope(len(y), None, 0.002, w['pluck'] * 10.0, 1e-5, 1.0)
    elif 'wah' in w:
        t = np.arange(0, len(y), 64) / SR
        a, b, c = w['wah']
        y = swept(y, np.where(t < 0.06, a + (b - a) * t / 0.06, c + (b - c) * np.exp(-(t - 0.06) / 0.1)), 3.6, 'band') * 2.2 + lowpass(y, 500) * 0.25
    else:
        y = lowpass(y, f, 2)
    if 'hp' in w:
        y = highpass(y, w['hp'])
    for q in w.get('forms', []):
        y = peak(y, *q)
    if 'breath' in w:
        n = len(y)
        air = bandpass(NOISE[:n], min(8000, hz(note) * 2.2), 1.6) * np.minimum(np.arange(n) / (0.03 * SR), 1.0)
        y = y + air * np.abs(signal.lfilter([0.002], [1, -0.998], np.abs(y))) * w['breath'] * 6.0
    if 'trem' in w:
        rate, deep = w['trem']
        y = y * (1.0 - deep * (0.5 - 0.5 * np.cos(2 * np.pi * rate * np.arange(len(y)) / SR))).astype(np.float32)
    return y.astype(np.float32)


def drum(ins, note, d, v):
    if ins == 'swish':
        n = int(0.7 * SR)
        t = np.arange(n) / SR
        x = swept(NOISE[3000:3000 + n], 1900 + 1700 * np.minimum(np.arange(0, n, 64) / SR / 0.16, 1.0), 0.6, 'band')
        return (x * np.minimum(t / 0.08, 1.0) * np.exp(-np.maximum(t - 0.1, 0) / 0.1)).astype(np.float32)
    if ins == 'scratch':              # a hand on a record: the same moment of an orchestra, back and forth
        src = read(BANK.voices(0, 55, 60)[0], 60, 0.6)
        n = int({60: 0.24, 62: 0.34, 64: 0.15}.get(note, 0.24) * SR)
        t = np.arange(n) / n
        turns = {60: 1.0, 62: 2.0, 64: 0.5}.get(note, 1.0)
        at = (0.02 + 0.11 * (0.5 - 0.5 * np.cos(2 * np.pi * turns * t))) * SR
        i = at.astype(int)
        x = src[i] + (src[i + 1] - src[i]) * (at - i) + 0.25 * NOISE[i * 2] * np.abs(np.gradient(at))
        return bandpass(x.astype(np.float32), 1500, 0.55).astype(np.float32) * np.sin(np.pi * np.minimum(1.0, t * 1.02)) ** 0.4
    if ins == 'boom':                 # the big round kick of the first drum machines
        n = int(0.62 * SR)
        t = np.arange(n) / SR
        f = 47.0 + 95.0 * np.exp(-t / 0.022)
        return (np.tanh(1.6 * np.sin(2 * np.pi * np.cumsum(f) / SR)) * np.minimum(t / 0.0015, 1.0) * np.exp(-t / 0.20)).astype(np.float32)
    if ins == 'cow8':                 # and their cowbell
        n = int(0.30 * SR)
        t = np.arange(n) / SR
        x = np.sign(np.sin(2 * np.pi * 540 * t)) + 0.8 * np.sign(np.sin(2 * np.pi * 800 * t))
        return bandpass((x * (0.6 * np.exp(-t / 0.018) + 0.4 * np.exp(-t / 0.085))).astype(np.float32), 1500, 0.8).astype(np.float32)
    if ins == 'drip':
        n = int(0.3 * SR)
        t = np.arange(n) / SR
        f = hz(note) * (1.0 + 0.9 * np.minimum(t / 0.05, 1.0))
        return (np.sin(2 * np.pi * np.cumsum(f) / SR) * np.minimum(t / 0.003, 1.0) * np.exp(-t / 0.045)).astype(np.float32)
    if ins == 'whisper':
        n = int((max(1.0, d) + 0.4) * SR)
        t = np.arange(n) / SR
        L = max(1.0, d)
        g = BANK.voices(0, 122, 64)[0]
        x = read(g, 64, n / SR)[:n] * 0.6 + NOISE[:n] * 0.5
        fr = np.interp(np.arange(0, n, 64) / SR, [0, L * 0.6, L], [500, 1800, 900])
        return (swept(x, fr, 3.0, 'band') * np.interp(t, [0, L * 0.4, L], [0, 1, 0])).astype(np.float32)
    if ins == 'tri':                  # the triangle of the baião: open on 60, held in the hand on 72
        n = int((0.55 if note < 66 else 0.09) * SR)
        t = np.arange(n) / SR
        fall = 0.17 if note < 66 else 0.018
        x = sum(a * np.sin(2 * np.pi * f * t + k) * np.exp(-t / (fall * q)) for k, (f, a, q) in enumerate([(2570, .5, 1.3), (4630, .8, 1.0), (6890, 1.0, .8), (9240, .6, .6), (11480, .35, .45)]))
        return (x * np.minimum(t / 0.0008, 1.0) * np.minimum((n - np.arange(n)) / (0.01 * SR), 1.0)).astype(np.float32)
    w = DRUMS[ins]
    if 'p' in w:                      # a drum with a pitch of its own
        g = BANK.voices(0, w['p'], note)[0]
        y = read(g, note, w['ring'])
        t = np.arange(len(y)) / SR
        y = y * np.exp(-t / w['skin'])
        y[-int(0.01 * SR):] *= np.linspace(1, 0, int(0.01 * SR), dtype=np.float32)
        return lowpass(y.astype(np.float32), w['tone'] * (0.6 + 0.8 * min(v, 1.0)), 1)
    kit, key = w['k']
    total = None
    for g in BANK.voices(128, kit, key):
        up = (note - w['tuned']) if 'tuned' in w else 0
        y = read(g, key + up, w['ring'])
        if g['sampleModes'] == 1:
            y = y * envelope(len(y), None, 0.001, seconds(g['decayVolEnv']) if g['sustainVolEnv'] > 0 else w['ring'] * 2, 1e-4, 1.0)
        total = y if total is None else total
    m = int(0.01 * SR)
    total[-m:] *= np.linspace(1, 0, m, dtype=np.float32)
    return lowpass(total, w['tone'] * (0.7 + 0.5 * min(v, 1.0)), 2)


# ---------- the ear: K-weighting, as loudness meters hear ----------
_b1, _a1 = np.array([1.53512485958697, -2.69169618940638, 1.19839281085285]), np.array([1.0, -1.69065929318241, 0.73248077421585])
_b2, _a2 = np.array([1.0, -2.0, 1.0]), np.array([1.0, -1.99004745483398, 0.99007225036621])


def ear(x):
    pad = [(0, max(0, 9600))] if x.ndim == 1 else [(0, 0), (0, 9600)]
    y = signal.lfilter(_b1, _a1, np.pad(x, pad))
    return signal.lfilter(_b2, _a2, y)


def strength(x):
    """mean square of the loudest fifth of a second"""
    y = ear(x) ** 2
    w = int(0.2 * SR)
    c = np.concatenate([[0.0], np.cumsum(y)])
    return float((c[w:] - c[:-w]).max() / w) if len(y) >= w else float(y.sum() / w)


_gain = {}


def gain(part, song, note):
    """what a note must be multiplied by, so that at half strength it is as loud as the book asks"""
    w = player(part, song) if part in CAST else DRUMS.get(part, {'k': part})
    marks = LOUD[part]
    k = (part, id(w))
    if k not in _gain:
        L = []
        for n, want in marks:
            y = (voice(w, n, 0.9 if part not in ('str', 'pad', 'vox', 'organ') else 2.5, 0.5) if part in CAST else drum(part, n, 0.3 if part != 'whisper' else 4.0, 0.5))
            L.append((n, 0.5 * np.log10(want / max(strength(y), 1e-9))))
        _gain[k] = L
    L = _gain[k]
    return 10.0 ** float(np.interp(note, [a for a, _ in L], [b for _, b in L])) * 2.0        # the book counts at half strength
