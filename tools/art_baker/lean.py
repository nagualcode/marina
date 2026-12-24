#!/usr/bin/env python3
"""The last step of the studio: the same picture, asked for in far fewer drawings.

A graphics driver has work to do for every drawing, however small it is, and on a phone (or in an emulator, where each call
crosses from one machine to the other) that work is what makes a game slow. So here:
  - what stands there with and without a flag of the story no longer hangs on the flag;
  - shapes that come by the thousand stay as they are, one mould drawn many times;
  - the many small groups melt into one mesh for the whole place (a "block"), already bent, turned and coloured, as round as
    a phone can show and no more;
  - moving things that the story never calls by name melt into one as well, with one film for all.

    python3 lean.py [place ...]        out/place_X -> out/lean_X, read by tools/art_import"""
import collections
import glob
import json
import os
import sys
import numpy as np
from still import VIEW
from studio import OUT, Pack

FINE = .0026             # how far a facet may fall from the round shape, in tiles (a tile is some 250 dots on a good phone)
FEW = 12000              # a group with fewer triangles than this melts into the block
HEAVY = 42000            # a group with more than this is cut in two, so that the half that is not seen costs nothing
WIDE = 60000             # points in a block: with fewer than 65536 its triangles take half the room
CALLED = {'moinho', 'laranjeira', 'mangueira'}      # moving things that the stories shake or hurry by name
PLAIN, SKIN, WALL, GLASS = 'block', 'block_skin', 'block_walls', 'block_glass'

_s = json.load(open(os.path.join(OUT, 'shapes.json')))['shapes']
_b = np.fromfile(os.path.join(OUT, 'shapes.bin'), np.uint8)


def numbers(b, r, kind=np.float32):
    size = np.dtype(kind).itemsize
    return np.frombuffer(b[r['at']:r['at'] + r['n'] * size].tobytes(), kind)


SHAPES = {s['key']: dict(kind=s['kind'], P=numbers(_b, s['P']).reshape(-1, 4).astype(np.float64), N=numbers(_b, s['N']).reshape(-1, 3).astype(np.float64),
                         I=numbers(_b, s['I'], np.int32).reshape(-1, 3)) for s in _s}


def coarser(k):
    if k.endswith('+'):
        return k[:-1]
    if k[-1].isdigit():
        n, fam = int(k[-1]), k[:-1]
        if n > 0 and fam + str(n - 1) in SHAPES:
            return fam + str(n - 1)
        if n == 1 and fam in SHAPES:
            return fam
    return ''


def cuts(k):
    """the same mould, from the finest to the coarsest"""
    out = []
    while k:
        out.append(k)
        k = coarser(k)
    return out


def miss(tris, kind):
    """how far the facets fall from the round shape, for a mould one tile wide (as in import_art.gd)"""
    n = {0: np.sqrt(tris * .75), 1: np.sqrt(tris / 12) * 4, 2: np.sqrt(tris) * .85, 3: np.sqrt(tris) * 1.15}.get(kind, np.sqrt(tris))
    return 1 - np.cos(np.pi / max(4., n))


def turn(E):
    """the matrix of each copy in the game's own axes (x, y, up), and where it stands"""
    M = np.stack([E[:, 0:3], E[:, 8:11], E[:, 4:7]], 1).astype(np.float64)
    return M, E[:, [3, 11, 7]].astype(np.float64)


def radius(shape, E):
    M, _ = turn(E)
    s, z = np.sqrt((M ** 2).sum(1)).max(1), E[:, 16:20]
    kind = SHAPES[shape]['kind']
    r = [np.ones(len(E)), z[:, 3], np.maximum(z[:, 1], z[:, 2]), np.maximum(z[:, 0], z[:, 1]), z[:, 0] + z[:, 1]][min(kind, 4)]
    return r * s


def bend(kind, P, A, S):
    """shape.gdshaderinc, worked out here once and for all: (copies, points, 3)"""
    P, A, S = P[None], A[None], S[:, None].astype(np.float64)
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    n = np.broadcast_to(A, (S.shape[0], A.shape[1], 3))
    if kind == 0:
        return np.broadcast_to(P[..., :3], n.shape), n
    if kind == 1:
        return P[..., :3] * (S[..., :3] - S[..., 3:4]) + A * S[..., 3:4], n
    up = np.zeros(3) + [0, 0, 1]
    half = np.pi / 2
    if kind == 2:
        al = np.arcsin(np.clip((S[..., 1] - S[..., 2]) / S[..., 0], -.95, .95))
        l = np.where(x < .5, -half + (al + half) * y, al + (half - al) * y)
        r = np.where(x < .5, S[..., 1], S[..., 2])
        n = np.stack([A[..., 0] * np.cos(l), A[..., 1] * np.cos(l), np.sin(l)], -1)
        return n * r[..., None] + up * (x * S[..., 0])[..., None], n
    if kind == 3:
        al = np.arcsin(np.clip((S[..., 0] - S[..., 1]) / np.maximum(S[..., 2], .0001), -.95, .95))
        l = np.where(x < .5, -half + (al + half) * y, al + (half - al) * y)
        r = np.maximum(np.where(x < .5, S[..., 0], S[..., 1]) - S[..., 3], 0)
        w = r * z + np.cos(l) * S[..., 3] * z
        p = np.stack([A[..., 0] * w, A[..., 1] * w, np.where(x < .5, S[..., 3], S[..., 2] - S[..., 3]) + np.sin(l) * S[..., 3]], -1)
        n = np.stack([A[..., 0] * np.cos(l), A[..., 1] * np.cos(l), np.sin(l)], -1)
        flat = np.broadcast_to(z < .5, l.shape)
        return p, np.where(flat[..., None], up * np.broadcast_to(x * 2 - 1, l.shape)[..., None], n)
    t = S[..., 3] + x * S[..., 2]
    rd = np.stack([np.cos(t), np.sin(t), np.zeros_like(t)], -1)
    n = rd * np.cos(y)[..., None] + up * np.broadcast_to(np.sin(y), t.shape)[..., None]
    return rd * S[..., :1] + n * S[..., 1:2], n


def what(E):
    """what each copy carries (unpack_copy in shape.gdshaderinc): colour as written (0..1), its own light, shine, sway, pattern"""
    q = E[:, 12:16].astype(np.float64)
    h = np.floor(q[:, :3] / 256)
    c = (q[:, :3] - h * 256) / 255
    g1 = np.floor(h[:, 1] / 4)
    g0 = h[:, 1] - g1 * 4
    w = np.floor(q[:, 3] / 2)
    pat = np.floor(w / 64)
    em = (g1 + 2 * h[:, 2] + 16 * (q[:, 3] - w * 2)) / 31 * 2
    return c, em, (h[:, 0] + 8 * g0) / 31, w - pat * 64, pat.astype(int)


def records(j, b):
    """every copy of every shape: {(shape, class, when): [rows]}, those that do not change with a flag freed from it"""
    R = collections.defaultdict(list)
    for d in j['draws']:
        R[d['shape'], d['cls'], d['when']].append(numbers(b, d['buf']).reshape(-1, 20))
    R = {k: np.concatenate(v) for k, v in R.items()}
    for (s, c, w) in [k for k in R if k[2] and not k[2].startswith('!')]:
        if (s, c, '!' + w) not in R:
            continue
        A, B = R[s, c, w], R[s, c, '!' + w]
        names = lambda X: [r.round(4).tobytes() for r in X]
        a, d = names(A), names(B)
        both = collections.Counter(a) & collections.Counter(d)

        def sift(X, n):
            left, same, only = both.copy(), [], []
            for i, q in enumerate(n):
                (same if left[q] > 0 else only).append(i)
                left[q] -= left[q] > 0
            return same, only
        sa, oa = sift(A, a)
        sb, ob = sift(B, d)
        if not sa:
            continue
        R[s, c, ''] = np.concatenate([R[s, c, ''], A[sa]]) if (s, c, '') in R else A[sa]
        R[s, c, w], R[s, c, '!' + w] = A[oa], B[ob]
    return {k: v for k, v in R.items() if len(v)}


def melt(groups, walls):
    """blocks of small things already in their places, the near ones first (glass: the far ones first)"""
    parts = collections.defaultdict(list)
    for (shape, cls, _), E in groups:
        kind, r = SHAPES[shape]['kind'], radius(shape, E)
        pick = np.array([shape] * len(E), object)
        for q in cuts(shape)[1:]:
            pick[r * miss(len(SHAPES[q]['I']), kind) <= FINE] = q
        for q in set(pick):
            e = E[pick == q]
            m = SHAPES[q]
            p, n = bend(kind, m['P'], m['N'], e[:, 16:20])
            M, t = turn(e)
            w = np.einsum('nij,nkj->nki', M, p) + t[:, None]
            cof = np.stack([np.cross(M[:, :, 1], M[:, :, 2]), np.cross(M[:, :, 2], M[:, :, 0]), np.cross(M[:, :, 0], M[:, :, 1])], 2)
            N = np.einsum('nij,nkj->nki', cof, n)
            det = np.linalg.det(M)
            N[det < 0] *= -1
            N /= np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9)
            c, em, g, sw, pat = what(e)
            k = p.shape[1]
            C = np.repeat(np.concatenate([c, g[:, None]], 1)[:, None], k, 1)
            if kind == 0:                 # the points of a second colour, which travels in the place of the sizes
                two = m['P'][:, 3] > .5
                C[:, two, :3] = np.sqrt(np.clip(e[:, None, 16:19], 0, 1))
            glass = (cls & 3) == 2
            hang = np.where(sw >= 32, 1, 0)
            s2 = np.where(sw >= 32, sw - 32, sw) / 31 * 2
            sway = np.zeros((len(e), k)) if glass else (s2 ** 2)[:, None] * np.where(hang[:, None] > 0, p[..., 2] ** 2, 1.)
            through = sw / 63 if glass else np.ones(len(e))
            K0 = np.stack([np.repeat(em[:, None] / 2, k, 1), np.repeat(pat[:, None] / 15, k, 1), np.repeat(through[:, None], k, 1), np.clip(sway, 0, 1)], -1)
            a = M[:, :, 0]
            R = a[:, :2] / np.maximum((a ** 2).sum(1), 1e-6)[:, None]
            K1 = np.concatenate([p, np.repeat(np.arctan2(R[:, 1], R[:, 0])[:, None, None], k, 1)], 2)
            K2 = np.repeat(np.concatenate([e[:, 16:19], np.linalg.norm(R, axis=1)[:, None]], 1)[:, None], k, 1)
            I = m['I'] if m['I'].max() < 65536 else m['I'].astype(np.int64)
            for i in range(len(e)):
                if glass:
                    surf = GLASS
                elif pat[i] not in (0, 9):
                    surf = WALL if walls else SKIN
                else:
                    surf = PLAIN
                tri = I if det[i] > 0 else I[:, [1, 0, 2]]           # a mirrored copy shows its outside too
                mid = (w[i].min(0) + w[i].max(0)) / 2
                parts[surf].append((float(mid @ VIEW), w[i], N[i], C[i], K0[i], K1[i], K2[i], tri))
    out = []
    for surf, L in parts.items():
        mid = np.array([(q[1].min(0) + q[1].max(0)) / 2 for q in L])
        for i in halves(mid, np.array([float(len(q[1])) for q in L]), WIDE):
            Q = sorted((L[k] for k in i), key=lambda q: q[0] if surf == GLASS else -q[0])
            at = np.cumsum([0] + [len(q[1]) for q in Q[:-1]])
            byte = lambda k: np.clip(np.round(np.concatenate([q[k] for q in Q]) * 255), 0, 255).astype(np.uint8)
            out.append(dict(mat=surf, V=(np.round(np.concatenate([q[1] for q in Q]) * 2048) / 2048).astype(np.float32), N=np.concatenate([q[2] for q in Q]).astype(np.float32), C=byte(3), K0=byte(4),
                            K1=np.concatenate([q[5] for q in Q]).astype(np.float32), K2=np.concatenate([q[6] for q in Q]).astype(np.float32), I=np.concatenate([q[7] + a for q, a in zip(Q, at)]).astype(np.int32)))
    order = [PLAIN, SKIN, WALL, GLASS]
    return sorted(out, key=lambda q: order.index(q['mat']))


def halves(P, weight, top):
    """cuts a crowd along its longer side until no part is too heavy"""
    def cut(i):
        if weight[i].sum() <= top or len(i) < 24:
            return [i]
        p = P[i, :2]
        side = p.max(0) - p.min(0)
        ax = int(side.argmax())
        if side[ax] < 9.:
            return [i]
        o = i[np.argsort(p[:, ax], kind='stable')]
        m = int(np.searchsorted(np.cumsum(weight[o]), weight[o].sum() / 2))
        return cut(o[:m]) + cut(o[m:])
    return cut(np.arange(len(P)))


def crowd(pack, shape, cls, when, E):
    """a group that stays one mould drawn many times"""
    M, t = turn(E)
    k = SHAPES[shape]
    lo, hi = [], []
    r = radius(shape, E)
    for i in range(0, len(E), 256):
        p, _ = bend(k['kind'], k['P'], k['N'], E[i:i + 256, 16:20])
        w = np.einsum('nij,nkj->nki', M[i:i + 256], p) + t[i:i + 256, None]
        lo.append(w.min(1))
        hi.append(w.max(1))
    lo, hi = np.concatenate(lo), np.concatenate(hi)
    out = []
    for i in halves((lo + hi) / 2, np.full(len(E), float(len(k['I']))), HEAVY):
        o = i[np.argsort(-((lo + hi) / 2)[i] @ VIEW, kind='stable')]
        out.append(dict(shape=shape, cls=int(cls), n=len(o), size=max(.004, float(r[o].max())), buf=pack.add(E[o].astype(np.float32)), lo=lo[o].min(0).tolist(), hi=hi[o].max(0).tolist(), when=when))
    return out


# ---------- what moves ----------
def together(pack, b, L, when, nr):
    """several moving things in one: their films one after the other, each point told where its own begins"""
    film, high, surf = [], 0, collections.defaultdict(list)
    lo, hi = np.full(3, 1e9), np.full(3, -1e9)
    for m in L:
        o = np.array(m['origin'], np.float32)
        F = numbers(b, m['film']).reshape(-1, 4).copy()
        base = high * 256
        moved = np.zeros(len(F), bool)
        for s in m['surfaces']:
            U = numbers(b, s['U']).reshape(-1, 2).copy()
            live = U[:, 1] > .5
            V = numbers(b, s['V']).reshape(-1, 3).copy()
            V[~live] += o
            stride = 2 if s['mat'] == 'sprite' else 3
            for a, n in {(int(x), int(y)) for x, y in np.round(U[live])}:
                if moved[a]:
                    continue
                if stride == 2:
                    F[a:a + n * 2:2, :3] += o
                    moved[a:a + n * 2:2] = True
                else:
                    for c in range(3):
                        F[a + c:a + n * 3:3, 3] += o[c]
                    moved[a:a + n * 3] = True
            U[live, 0] += base
            q = dict(V=V, N=numbers(b, s['N']).reshape(-1, 3), C=numbers(b, s['C'], np.uint8).reshape(-1, 4), U=U, U2=numbers(b, s['U2']).reshape(-1, 2), I=numbers(b, s['I'], np.int32))
            if 'K0' in s:
                q['K0'] = numbers(b, s['K0'], np.uint8).reshape(-1, 4)
            if 'K0f' in s:
                q['K0f'] = numbers(b, s['K0f']).reshape(-1, 4)
            if 'K1' in s:
                K = numbers(b, s['K1']).reshape(-1, 4).copy()
                if s['mat'] != 'sprite':
                    K[K[:, 1] > .5, 0] += base
                q['K1'] = K
            if 'K2' in s:
                q['K2'] = numbers(b, s['K2']).reshape(-1, 4)
            surf[s['mat']].append(q)
        film.append(F)
        high += m['high']
        lo, hi = np.minimum(lo, np.array(m['lo']) + o), np.maximum(hi, np.array(m['hi']) + o)
    S = []
    for mat in ('mover', 'mover_glass', 'sprite'):
        if mat not in surf:
            continue
        Q = surf[mat]
        many = [len(q['V']) for q in Q]
        at = np.cumsum([0] + many[:-1])
        s = dict(mat=mat, n=int(sum(many)))
        for k in ('V', 'N', 'C', 'U', 'U2', 'K0', 'K0f', 'K1', 'K2'):
            have = [q[k] for q in Q if k in q]
            if have:
                s[k] = pack.add(np.concatenate([q[k] if k in q else np.zeros((n, have[0].shape[1]), have[0].dtype) for q, n in zip(Q, many)]))
        s['I'] = pack.add(np.concatenate([q['I'] + a for q, a in zip(Q, at)]).astype(np.int32))
        S.append(s)
    return dict(name='juntos', when=when, nr=nr, origin=[0, 0, 0], lo=lo.tolist(), hi=hi.tolist(), high=high, film=pack.add(np.concatenate(film).astype(np.float32)), surfaces=S)


def alone(pack, b, m):
    m = dict(m, film=pack.add(numbers(b, m['film'])))
    kinds = {'C': np.uint8, 'K0': np.uint8, 'I': np.int32}
    m['surfaces'] = [{k: (pack.add(numbers(b, v, kinds.get(k, np.float32))) if isinstance(v, dict) else v) for k, v in s.items()} for s in m['surfaces']]
    return m


def models(pack, j, b):
    out, W = [], collections.defaultdict(list)
    for m in j['models']:
        if m['name'] in CALLED:
            out.append(alone(pack, b, m))
        else:
            W[m['when']].append(m)
    for w, L in W.items():
        mid = np.array([(np.array(m['lo']) + m['hi']) / 2 + m['origin'] for m in L])
        weight = np.array([float(sum(s['I']['n'] // 3 for s in m['surfaces'])) for m in L])
        idx = [np.arange(len(L))]
        while True:                      # two or three neighbourhoods when there is a lot to move
            big = [i for i in idx if weight[i].sum() > HEAVY and len(i) > 1 and np.ptp(mid[i, :2], 0).max() > 7]
            if not big:
                break
            i = big[0]
            ax = int(np.ptp(mid[i, :2], 0).argmax())
            o = i[np.argsort(mid[i, ax], kind='stable')]
            c = np.cumsum(weight[o])
            m = min(max(1, int(np.searchsorted(c, c[-1] / 2) + .5)), len(o) - 1)
            idx = [q for q in idx if q is not i] + [o[:m], o[m:]]
        for i in idx:
            part = [L[k] for k in i]
            out.append(alone(pack, b, part[0]) if len(part) == 1 else together(pack, b, part, w, len(out)))
    return out


def lean(key):
    j = json.load(open(os.path.join(OUT, 'place_%s.json' % key), encoding='utf8'))
    b = np.fromfile(os.path.join(OUT, 'place_%s.bin' % key), np.uint8)
    pack = Pack()
    R = records(j, b)
    weigh = lambda s, E: len(SHAPES[s]['I']) * len(E)
    draws, few = [], collections.defaultdict(list)
    for (s, c, w), E in list(R.items()):
        back = np.linalg.det(turn(E)[0]) < 0
        if back.any():                       # mirrored copies: only in a block can their triangles be turned round
            few[w].append(((s, c, w), E[back]))
            E = E[~back]
            if not len(E):
                continue
        fine = [s]
        r = radius(s, E)
        for q in cuts(s)[1:]:                # as light as it can be anywhere in the group
            if (r * miss(len(SHAPES[q]['I']), SHAPES[q]['kind']) <= FINE).all():
                fine.append(q)
        s = fine[-1]
        if (c & 3) == 2 or weigh(s, E) < FEW:
            few[w].append(((s, c, w), E))
        else:
            draws += crowd(pack, s, c, w, E)
    walls = any((what(E)[4] > 9).any() for E in R.values())
    blocks = []
    tri = vert = 0
    for w, L in few.items():
        for q in melt(L, walls):
            tri, vert = tri + len(q['I']), vert + len(q['V'])
            s = dict(when=w, mat=q['mat'], n=len(q['V']), lo=q['V'].min(0).tolist(), hi=q['V'].max(0).tolist())
            for k in ('V', 'N', 'C', 'K0', 'I') + (('K1', 'K2') if q['mat'] != PLAIN else ()):
                s[k] = pack.add(q[k])
            blocks.append(s)
    M = models(pack, j, b)
    size = pack.save('lean_' + key, dict(draws=draws, blocks=blocks, models=M))
    print('%-10s groups %3d -> %2d and %d blocks (%dk triangles, %dk points); moving %2d -> %2d; file %d KB' % (
        key, len(j['draws']), len(draws), len(blocks), tri // 1000, vert // 1000, len(j['models']), len(M), size // 1024))


if __name__ == '__main__':
    for k in sys.argv[1:] or sorted(os.path.basename(p)[6:-5] for p in glob.glob(os.path.join(OUT, 'place_*.json'))):
        lean(k)
