"""Finds out what moves: follows every part of a drawing through time, tells the still ones from the moving ones,
gathers those that move together into bones, and looks for the shortest loop of each."""
import difflib
import numpy as np

FAM = {}


def family(key):
    """The same mould at any fineness."""
    for a in ('sph', 'cap', 'cyl', 'box', 'tor'):
        if key.startswith(a) and key[len(a):].isdigit():
            return a
    if key == 'cube':
        return 'box'
    return key.rstrip('+')


def unfilm(r, un):
    p, s = un(r['p']).reshape(-1, 26), un(r['s']).reshape(-1, 13)
    a = np.cumsum([0] + r['np']); b = np.cumsum([0] + r['ns'])
    return [p[a[i]:a[i + 1]] for i in range(len(r['np']))], [s[b[i]:b[i + 1]] for i in range(len(r['ns']))]


def follow(frames, names, by_color=False):
    """frames: list of (n_i, 26). Returns master list of parts, and an index table (frame, part) -> row or -1."""
    if by_color:
        keys = [[(names[int(q[0])], int(q[1])) + tuple(np.round(np.sqrt(np.maximum(q[14:17], 0)), 2)) for q in f] for f in frames]
    else:
        keys = [[(names[int(q[0])], int(q[1] > .5)) for q in f] for f in frames]
    master = list(keys[0])
    where = [list(range(len(master)))]
    for f, k in enumerate(keys[1:], 1):
        if k == master:
            where.append(list(range(len(master))))
            continue
        sm = difflib.SequenceMatcher(None, master, k, autojunk=False)
        new, w, remap = [], [], {}
        for op, a0, a1, b0, b1 in sm.get_opcodes():
            if op == 'equal':
                for d in range(a1 - a0):
                    remap[a0 + d] = len(new); new.append(master[a0 + d]); w.append(b0 + d)
            else:
                for d in range(a0, a1):
                    remap[d] = len(new); new.append(master[d]); w.append(-1)
                for d in range(b0, b1):
                    new.append(k[d]); w.append(d)
        if len(new) != len(master):
            inv = {v: u for u, v in remap.items()}
            where = [[old[inv[j]] if j in inv else -1 for j in range(len(new))] for old in where]
        master = new
        where.append(w)
    return master, np.array(where, dtype=int)


def gather(frames, where):
    """(frames, parts, 26) with rows of zeros where a part is away."""
    F, P = where.shape
    X = np.zeros((F, P, 26), np.float64)
    for f in range(F):
        ok = where[f] >= 0
        X[f, ok] = frames[f][where[f][ok]]
    return X, where >= 0


# ---------- bones ----------
def affine(M):
    """(…,12) -> (…,4,4)"""
    A = np.zeros(M.shape[:-1] + (4, 4))
    A[..., :3, :] = M.reshape(M.shape[:-1] + (3, 4))
    A[..., 3, 3] = 1
    return A


def tracks(shapes, X, on):
    """For every part: a still pose to model it in, and how it goes from there at every moment, as 3x4 matrices.
    A part whose measures change (a limb that reaches) is followed by the matrix that fits it best."""
    from solidify import bend
    F, P = on.shape
    M = affine(X[:, :, 2:14])
    det = np.abs(np.linalg.det(M[:, :, :3, :3]))
    det[~on] = 0
    grow = np.array([on[:, p].any() and np.ptp(X[on[:, p], p, 18:22], axis=0).max() > 1e-4 for p in range(P)])
    ref = np.zeros(P, int)
    A = np.zeros((F, P, 3, 4))
    worst = 0
    for p in range(P):
        size = det[:, p] * np.maximum(1e-9, np.abs(X[:, p, 18:22]).max(1) if grow[p] else 1)
        r = ref[p] = int(np.argmax(size > size.max() * .98))   # the first moment it is (nearly) at its biggest
        c = (M[r, p] @ np.append(centre(shapes, X[r, p]), 1))[:3]
        if grow[p]:
            sh = shapes[int(X[r, p, 0])]
            q, _ = bend(sh, X[r, p, 18:22])
            H = np.c_[q @ M[r, p, :3, :3].T + M[r, p, :3, 3], np.ones(len(q))]
            Hi = np.linalg.pinv(H)
            for f in range(F):
                if on[f, p]:
                    sh2 = shapes[int(X[f, p, 0])]
                    q2, _ = bend(sh if sh2['kind'] == sh['kind'] else sh2, X[f, p, 18:22])
                    w = q2 @ M[f, p, :3, :3].T + M[f, p, :3, 3]
                    T = (Hi @ w).T
                    worst = max(worst, np.abs(H @ T.T - w).max())
                    A[f, p] = T
        else:
            inv = np.linalg.inv(M[r, p] + np.diag([1e-12] * 3 + [0]))
            A[on[:, p], p] = (M[on[:, p], p] @ inv)[:, :3]
        # when it is away it is a speck where it last was
        last = None
        for f in list(range(F)) + list(range(F)):
            if on[f, p]:
                last = A[f, p] @ np.append(c, 1)
            elif last is not None:
                A[f, p] = 0
                A[f, p, :, 3] = last
    return A, ref, grow, worst


def centre(shapes, row):
    s = shapes[int(row[0])]
    if s['kind'] == 0:
        return (s['P'][:, :3].min(0) + s['P'][:, :3].max(0)) / 2
    if s['kind'] == 2:
        return np.array([0, 0, row[18] / 2])
    if s['kind'] == 3:
        return np.array([0, 0, row[20] / 2])
    return np.zeros(3)


def radius(shapes, row):
    from still import reach
    c, h = reach(shapes, int(row[0]), row[None, 18:22])
    M = row[2:14].reshape(3, 4)
    return np.linalg.norm(np.abs(M[:, :3]) @ h[0])


def bones(shapes, X, A, ref, tol=.004):
    """Parts that move as one share a bone. Returns the bone of each part and the matrices of each bone."""
    F, P = A.shape[:2]
    c = np.stack([(X[ref[p], p, 2:14].reshape(3, 4) @ np.append(centre(shapes, X[ref[p], p]), 1)) for p in range(P)])
    r = np.array([radius(shapes, X[ref[p], p]) for p in range(P)])
    own, B = np.full(P, -1), []
    for p in np.argsort(-r):
        # four points of the part, seen through each bone and through its own matrix
        q = np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]]) * max(r[p], .02) + c[p]
        h = np.c_[q, np.ones(4)]
        mine = np.einsum('fij,kj->fki', A[:, p], h)
        for b, T in enumerate(B):
            if np.abs(np.einsum('fij,kj->fki', T, h) - mine).max() < tol:
                own[p] = b
                break
        else:
            own[p] = len(B)
            B.append(A[:, p])
    return own, np.array(B), c, r


def still_bone(T, c, r):
    q = np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]]) * max(r, .02) + c
    h = np.c_[q, np.ones(4)]
    w = np.einsum('fij,kj->fki', T, h)
    return np.ptp(w, axis=0).max() < .0025


def _speck(T):
    """Moments at which a part is (nearly) too small to be seen: it may jump then, nobody will notice."""
    k = np.abs(np.linalg.det(T[:, :, :3])) ** (1 / 3)
    return k < .16 * k.max()


def loop(T, c, r, fps, longest=12., tol=.006):
    """T: (F, …) numbers through time (matrices as seen from the middle of the part). The shortest stretch that repeats;
    if nothing does, the best one, with its end melted into its beginning. Returns frames, seconds, whether to hold."""
    F = T.shape[0]
    q = np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]]) * max(r, .05) + c
    h = np.c_[q, np.ones(4)]
    w = np.einsum('fij,kj->fki', T, h).reshape(F, -1)
    return _loop(T, w, fps, longest, tol, 1, _speck(T))


def _loop(T, w, fps, longest, tol, groups=1, away=None):
    F = len(w)
    step = np.abs(np.diff(w, axis=0)).max(1)
    jump = step > max(.12, 7 * np.percentile(step, 80) + 1e-6)
    if away is not None:
        jump &= ~(away[1:] | away[:-1])
    hold = bool(jump.any())
    top = min(int(longest * fps), F // 2)
    best, L = 1e9, top
    lens = np.arange(max(6, int(.3 * fps)), top + 1)
    m = F - top
    # how far from repeating is the part that repeats worst?
    gap = lambda n: np.sqrt(((w[n:n + m] - w[:m]) ** 2).reshape(m, groups, -1).mean(2)).mean(0).max()
    errs = np.array([gap(n) for n in lens]) if len(lens) else np.array([9.])
    good = np.where(errs < tol * (3 if hold else 1))[0]
    if len(good):
        # the bottom of the first dip, not its edge
        i = good[0]
        while i + 1 < len(errs) and errs[i + 1] < errs[i]:
            i += 1
        L = int(lens[i]); err = errs[i]
    else:
        lo = lens >= .45 * top
        i = np.where(lo)[0][np.argmin(errs[lo])]
        L = int(lens[i]); err = errs[i]
    T2 = T[:L].copy()
    if err > tol * .5 and not hold:
        b = max(3, int(L * .3))
        if b + L < F:
            T2 = T[b:b + L].copy()
            for i in range(L - b, L):
                k = (i - (L - b) + 1) / (b + 1)
                k = k * k * (3 - 2 * k)
                T2[i] = T[b + i] * (1 - k) + T[i] * k
    return T2, L / fps, hold, float(err)


def thin(T2, secs, hold, seen, tol=.0035):
    """As few moments as it takes: seen(T) gives what the eye would see, to measure the difference."""
    L = len(T2)
    if hold or L < 8:
        return T2
    full = seen(T2)
    best = T2
    for n in sorted(set(int(np.ceil(L / d)) for d in (1.5, 2, 3, 4, 6, 8, 10, 12))):
        if n < 4:
            continue
        at = np.arange(n) * L / n
        i = at.astype(int); k = (at - i).reshape((-1,) + (1,) * (T2.ndim - 1))
        S = T2[i] * (1 - k) + T2[(i + 1) % L] * k
        u = np.arange(L) * n / L
        j = u.astype(int); g = (u - j).reshape((-1,) + (1,) * (T2.ndim - 1))
        back = S[j % n] * (1 - g) + S[(j + 1) % n] * g
        if np.abs(seen(back) - full).max() < tol:
            return S
    return best
