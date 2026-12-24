"""Reads a SoundFont 2 bank and plays single notes of it: the samples, their loops and their envelopes, as the file says."""
import struct
import numpy as np

GEN = {0: 'startAddrsOffset', 1: 'endAddrsOffset', 2: 'startloopAddrsOffset', 3: 'endloopAddrsOffset', 4: 'startAddrsCoarseOffset',
       5: 'modLfoToPitch', 6: 'vibLfoToPitch', 7: 'modEnvToPitch', 8: 'initialFilterFc', 9: 'initialFilterQ', 10: 'modLfoToFilterFc',
       11: 'modEnvToFilterFc', 12: 'endAddrsCoarseOffset', 13: 'modLfoToVolume', 15: 'chorusEffectsSend', 16: 'reverbEffectsSend',
       17: 'pan', 21: 'delayModLFO', 22: 'freqModLFO', 23: 'delayVibLFO', 24: 'freqVibLFO', 25: 'delayModEnv', 26: 'attackModEnv',
       27: 'holdModEnv', 28: 'decayModEnv', 29: 'sustainModEnv', 30: 'releaseModEnv', 33: 'delayVolEnv', 34: 'attackVolEnv',
       35: 'holdVolEnv', 36: 'decayVolEnv', 37: 'sustainVolEnv', 38: 'releaseVolEnv', 41: 'instrument', 43: 'keyRange', 44: 'velRange',
       45: 'startloopAddrsCoarseOffset', 46: 'keynum', 47: 'velocity', 48: 'initialAttenuation', 50: 'endloopAddrsCoarseOffset',
       51: 'coarseTune', 52: 'fineTune', 53: 'sampleID', 54: 'sampleModes', 56: 'scaleTuning', 57: 'exclusiveClass', 58: 'overridingRootKey'}
ALONE = {'instrument', 'keyRange', 'velRange', 'sampleID', 'sampleModes', 'overridingRootKey', 'exclusiveClass', 'keynum', 'velocity'}
DEFAULT = {'initialFilterFc': 13500, 'delayVolEnv': -12000, 'attackVolEnv': -12000, 'holdVolEnv': -12000, 'decayVolEnv': -12000,
           'sustainVolEnv': 0, 'releaseVolEnv': -12000, 'scaleTuning': 100, 'sampleModes': 0}


def _text(b):
    return b.split(b'\0')[0].decode('latin1').strip()


class Bank:
    def __init__(self, path):
        d = open(path, 'rb').read()
        if d[:4] != b'RIFF' or d[8:12] != b'sfbk':
            raise ValueError('not a SoundFont 2 file: ' + path)
        self.info, ck, p = {}, {}, 12
        while p + 8 <= len(d):
            i, n = d[p:p + 4], struct.unpack('<I', d[p + 4:p + 8])[0]
            if i == b'LIST':
                kind, q, e = d[p + 8:p + 12], p + 12, p + 8 + n
                while q + 8 <= e:
                    j, m = d[q:q + 4], struct.unpack('<I', d[q + 4:q + 8])[0]
                    (self.info if kind == b'INFO' else ck)[j.decode()] = d[q + 8:q + 8 + m]
                    q += 8 + m + (m & 1)
            p += 8 + n + (n & 1)
        self.pcm = np.frombuffer(ck['smpl'], '<i2').astype(np.float32) / 32768.0

        def recs(name, fmt):
            s, x = struct.calcsize(fmt), ck[name]
            return [struct.unpack(fmt, x[k:k + s]) for k in range(0, len(x) - s + 1, s)]
        self.samples = [dict(name=_text(r[0]), start=r[1], end=r[2], ls=r[3], le=r[4], rate=r[5], key=r[6], corr=r[7]) for r in recs('shdr', '<20sIIIIIBbHH')][:-1]

        def zones(hdr, fmt, bi, bag, gen):
            H, B, G, out = recs(hdr, fmt), recs(bag, '<HH'), ck[gen], []
            for k in range(len(H) - 1):
                z = []
                for bg in range(H[k][bi], H[k + 1][bi]):
                    g = {}
                    for x in range(B[bg][0], B[bg + 1][0]):
                        op, raw = struct.unpack('<H2s', G[x * 4:x * 4 + 4])
                        name = GEN.get(op, str(op))
                        g[name] = (raw[0], raw[1]) if op in (43, 44) else struct.unpack('<H' if op in (41, 53, 54, 57, 58, 46, 47) else '<h', raw)[0]
                    z.append(g)
                out.append((H[k], z))
            return out
        self.insts = [dict(name=_text(h[0]), zones=z) for h, z in zones('inst', '<20sH', 1, 'ibag', 'igen')]
        self.presets = {(h[2], h[1]): dict(name=_text(h[0]), zones=z) for h, z in zones('phdr', '<20sHHHIII', 3, 'pbag', 'pgen')}

    @staticmethod
    def _split(zones, last):
        """the zone without its last generator, when it comes first, holds for all the others"""
        glob = zones[0] if zones and last not in zones[0] else {}
        return glob, [z for z in zones if last in z]

    @staticmethod
    def _in(z, name, v):
        return z.get(name, (0, 127))[0] <= v <= z.get(name, (0, 127))[1]

    def voices(self, bank, prog, key, vel=100):
        """what sounds for a key: one dictionary of generators for each layer"""
        out = []
        pg, pz = self._split(self.presets[(bank, prog)]['zones'], 'instrument')
        for p in pz:
            p = {**pg, **p}
            if not (self._in(p, 'keyRange', key) and self._in(p, 'velRange', vel)):
                continue
            ig, iz = self._split(self.insts[p['instrument']]['zones'], 'sampleID')
            for i in iz:
                i = {**ig, **i}
                if not (self._in(i, 'keyRange', key) and self._in(i, 'velRange', vel)):
                    continue
                g = {**DEFAULT, **i}
                for k, v in p.items():
                    if k not in ALONE:
                        g[k] = g.get(k, 0) + v
                g['inst'] = p['instrument']
                out.append(g)
        return out

    def root(self, g):
        r = g.get('overridingRootKey', -1)
        return r if 0 <= r <= 127 else self.samples[g['sampleID']]['key']

    def shape(self, g):
        """start, end, loop start and loop end of a voice inside the big sample, loops only when it has one"""
        s = self.samples[g['sampleID']]
        a = s['start'] + g.get('startAddrsOffset', 0) + 32768 * g.get('startAddrsCoarseOffset', 0)
        b = s['end'] + g.get('endAddrsOffset', 0) + 32768 * g.get('endAddrsCoarseOffset', 0)
        l0 = s['ls'] + g.get('startloopAddrsOffset', 0) + 32768 * g.get('startloopAddrsCoarseOffset', 0)
        l1 = s['le'] + g.get('endloopAddrsOffset', 0) + 32768 * g.get('endloopAddrsCoarseOffset', 0)
        if g.get('sampleModes', 0) not in (1, 3) or not (a <= l0 < l1 <= b):
            l0 = l1 = -1
        return a, b, l0, l1


def seconds(tc):
    return 2.0 ** (max(-12000, min(8000, tc)) / 1200.0)
