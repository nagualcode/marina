"""Things that move, each as one mesh with a film of its bones."""
import numpy as np
from motion import family, follow, gather, tracks, bones, still_bone, Ride, _loop, thin, centre, radius, unfilm
from solidify import solid
from studio import un


class Film:
    """All the moments of one model, packed four numbers at a time in a picture 256 wide."""

    def __init__(self):
        self.rows, self.n = [], 0

    def add(self, a):
        a = np.asarray(a, np.float32).reshape(-1, 4)
        at = self.n
        self.rows.append(a)
        self.n += len(a)
        return at

    def picture(self):
        if not self.n:
            return np.zeros((256, 4), np.float32), 1
        a = np.concatenate(self.rows)
        h = -(-len(a) // 256)
        b = np.zeros((h * 256, 4), np.float32)
        b[:len(a)] = a
        return b, h


class Surface:
    def __init__(self):
        self.a = {k: [] for k in ('V', 'N', 'C', 'U', 'U2', 'K0', 'K1', 'K2', 'I')}
        self.n = 0

    def add(self, **k):
        m = len(k['V'])
        k['I'] = np.asarray(k['I'], np.uint32) + self.n
        for q in self.a:
            if q in k:
                self.a[q].append(np.asarray(k[q]))
        self.n += m

    def cat(self, q):
        return np.concatenate(self.a[q])


def _seen(c, r):
    q = np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]]) * max(r, .05) + c
    h = np.c_[q, np.ones(4)]
    return lambda T: np.einsum('fij,kj->fki', T, h).reshape(len(T), -1)


def sprites(S, origin, frames, fps, film, surf, box, longest, ride=None):
    """The soft lights: 13 numbers each (order, place 3, kind, wide, high, turn, thickness, rgb, strength)."""
    n = max(len(f) for f in frames)
    if not n:
        return 0
    if any(len(f) != n for f in frames):
        # some come and go: follow them by kind and colour
        keys = [[tuple(np.round(q[[4, 9, 10, 11]], 2)) for q in f] for f in frames]
        import difflib
        master, where = list(keys[0]), None
        for k in keys[1:]:
            sm = difflib.SequenceMatcher(None, master, k, autojunk=False)
            new = []
            for op, a0, a1, b0, b1 in sm.get_opcodes():
                new += master[a0:a1] if op in ('equal', 'delete') else (master[a0:a1] + k[b0:b1] if op == 'replace' else k[b0:b1])
            master = new
        X = np.zeros((len(frames), len(master), 13)); on = np.zeros((len(frames), len(master)), bool)
        for f, k in enumerate(keys):
            sm = difflib.SequenceMatcher(None, master, k, autojunk=False)
            for op, a0, a1, b0, b1 in sm.get_opcodes():
                if op == 'equal':
                    X[f, a0:a1] = frames[f][b0:b1]; on[f, a0:a1] = True
        for p in range(len(master)):
            ok = np.where(on[:, p])[0]
            for f in range(len(frames)):
                if not on[f, p]:
                    X[f, p] = X[ok[np.argmin(np.abs(ok - f))], p]; X[f, p, 12] = 0
    else:
        X = np.stack(frames)
    X = X.astype(np.float64)
    X[:, :, 1:4] -= origin
    corner = np.array([[-1, -1], [1, -1], [1, 1], [-1, 1]], np.float32)
    for p in range(X.shape[1]):
        x = X[:, p]
        q = x[:, [1, 2, 3, 12, 5, 6, 7, 8]]
        i = int(np.argmax(x[:, 12]))
        base, cnt, rate, hold = 0, 0, 0, 0
        if np.ptp(q, axis=0).max() > .002:
            w = q * np.array([1, 1, 1, .4, 1, 1, .3, .3])
            on = ride.light(q + np.r_[origin, np.zeros(5)], w, .012) if ride else None
            if on:
                T2, secs, hold = on
                T2[:, :3] -= origin
            else:
                T2, secs, hold, err = _loop(q, w, fps, longest, .012)
            T2 = thin(T2, secs, hold, lambda T: T * np.array([1, 1, 1, .4, 1, 1, .3, .3]), .012)
            base, cnt, rate = film.add(T2.reshape(-1, 4)), len(T2), len(T2) / secs
        z = q[i]
        m = max(z[4], z[5])
        box.append(q[:, :3].min(0) - m); box.append(q[:, :3].max(0) + m)
        col = np.sqrt(np.clip(x[i, 9:12], 0, 1))
        surf.add(V=np.tile(z[:3], (4, 1)), N=np.tile([0, 0, 1.], (4, 1)), C=np.tile(np.r_[col, np.clip(z[3], 0, 1)], (4, 1)), U=np.tile([base, cnt], (4, 1)), U2=corner,
                 K0=np.tile([x[i, 4], z[4], z[5], z[6]], (4, 1)), K1=np.tile([z[7], float(hold), rate, 0], (4, 1)), I=[0, 1, 2, 0, 2, 3])
    return X.shape[1]


def model(S, names, frames, spr, origin, fps=30, longest=12., keep_still=False, tol=.004):
    """frames/spr: what was drawn at each moment. Returns (rows that never move, model or None)."""
    origin = np.asarray(origin, np.float64)
    master, where = follow(frames, names)
    film, box, ride = Film(), [], None
    solid_s, glass_s, spr_s = Surface(), Surface(), Surface()
    rest = np.zeros((0, 26), np.float32)
    stat = dict(parts=len(master), bones=0, hold=0)
    if len(master):
        X, on = gather(frames, where)
        away = on.any(0)
        X, on = X[:, away], on[:, away]
        A, ref, grow, worst = tracks(S.shapes, X, on)
        own, B, c, r = bones(S.shapes, X, A, ref, tol)
        P = X.shape[1]
        tint = np.array([np.ptp(X[on[:, p]][:, p, 14:18], axis=0).max() > .02 for p in range(P)])
        calm = np.array([on[:, p].all() and not tint[p] and still_bone(B[own[p]], c[p], r[p]) for p in range(P)])
        if not keep_still:
            rest = np.array([X[0, p] for p in range(P) if calm[p]], np.float32).reshape(-1, 26)
        O = np.eye(4); O[:3, 3] = origin
        Oi = np.eye(4); Oi[:3, 3] = -origin
        at = {}
        todo = []
        for b in sorted({int(own[p]) for p in range(P) if keep_still or not calm[p]}):
            q = [k for k in range(P) if own[k] == b]
            mid = np.mean(c[q], 0)
            todo.append((max(np.linalg.norm(c[k] - mid) + r[k] for k in q), b, mid))
        ride = Ride(fps, longest)
        for rad, b, mid in sorted(todo, key=lambda q: (-q[0], q[1])):       # what carries comes before what is carried
            if still_bone(B[b], mid, rad):
                at[b] = (0, 0, 0, 0)
                continue
            T2, secs, hold = ride.add(B[b], mid, rad)
            T2 = thin(T2, secs, hold, _seen(mid, rad))
            M = np.zeros((len(T2), 4, 4)); M[:, :3] = T2; M[:, 3, 3] = 1
            M = Oi @ M @ O          # seen from the thing's own place
            at[b] = (film.add(M[:, :3].reshape(-1, 4)), len(T2), len(T2) / secs, float(hold))
            stat['bones'] += 1; stat['hold'] += int(hold)
        for p in range(P):
            if calm[p] and not keep_still:
                continue
            b = own[p]
            base, cnt, rate, hold = at[b]
            row = X[ref[p], p]
            v, n, l, two, I = solid(S.shapes[int(row[0])], row)
            v = v - origin
            col = np.tile(np.sqrt(np.clip(row[14:17], 0, 1)), (len(v), 1))
            if two.any():
                col[two] = np.sqrt(np.clip(row[18:21], 0, 1))
            K1 = np.zeros((len(v), 4))
            if tint[p]:
                q = X[:, p, 14:18].copy()
                for f in range(len(q)):
                    if not on[f, p]:
                        q[f] = q[f - 1] if f else row[14:18]
                T2, secs, h2, err = _loop(q, q, fps, longest, .02)
                T2 = thin(T2, secs, h2, lambda T: T, .02)
                K1[:] = [film.add(T2), len(T2), len(T2) / secs, float(h2)]
            sw = row[23]
            amp = np.full(len(v), sw) if sw > 0 else -sw * l[:, 2] ** 2
            m = len(v)
            dst = glass_s if row[1] > .5 else solid_s
            dst.add(V=v, N=n, C=np.c_[col, np.full(m, np.clip(row[22], 0, 1))], U=np.tile([base, cnt], (m, 1)), U2=np.tile([rate, hold], (m, 1)),
                    K0=np.c_[np.full(m, min(row[17] / 2, 1)), np.full(m, row[24] / 15), np.full(m, row[25]), np.clip(amp / 2, 0, 1)], K1=K1, K2=np.c_[l, np.zeros(m)], I=I)
            # how far it goes
            if cnt:
                h = np.c_[v + origin, np.ones(m)]
                pick = h[::max(1, m // 24)]
                w = np.einsum('fij,kj->fki', B[b][::3], pick)[..., :3] - origin
                box.append(w.min((0, 1))); box.append(w.max((0, 1)))
            else:
                box.append(v.min(0)); box.append(v.max(0))
        stat['stretch'] = round(float(worst), 3)
    sprites(S, origin, spr, fps, film, spr_s, box, longest, ride)
    out = []
    for name, s in (('mover', solid_s), ('mover_glass', glass_s), ('sprite', spr_s)):
        if s.n:
            out.append((name, s))
    if not out:
        return rest, None, stat
    pic, h = film.picture()
    return rest, dict(surfaces=out, film=pic, high=h, lo=np.min(box, 0), hi=np.max(box, 0), origin=origin), stat


def store(pack, m, info):
    """Writes a model into the pack; info goes along."""
    d = dict(info, origin=m['origin'].tolist(), lo=m['lo'].tolist(), hi=m['hi'].tolist(), high=int(m['high']), film=pack.add(m['film'].astype(np.float32)), surfaces=[])
    for name, s in m['surfaces']:
        q = dict(mat=name, n=s.n, V=pack.add(s.cat('V').astype(np.float32)), N=pack.add(s.cat('N').astype(np.float32)), C=pack.add(np.round(np.clip(s.cat('C'), 0, 1) * 255).astype(np.uint8)),
                 U=pack.add(s.cat('U').astype(np.float32)), U2=pack.add(s.cat('U2').astype(np.float32)), I=pack.add(s.cat('I').astype(np.uint32)))
        if name == 'sprite':
            q['K0f'] = pack.add(s.cat('K0').astype(np.float32)); q['K1'] = pack.add(s.cat('K1').astype(np.float32))
        else:
            q['K0'] = pack.add(np.round(np.clip(s.cat('K0'), 0, 1) * 255).astype(np.uint8))
            k1, k2, k0 = s.cat('K1'), s.cat('K2'), s.cat('K0')
            if np.abs(k1).max() > 0:
                q['K1'] = pack.add(k1.astype(np.float32))
            pat = np.round(k0[:, 1] * 15).astype(int)
            if np.isin(pat, (1, 2, 4, 5, 6, 7)).any():
                q['K2'] = pack.add(k2.astype(np.float32))
        d['surfaces'].append(q)
    return d
