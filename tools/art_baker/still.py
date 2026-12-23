"""The still part of a place: thousands of soft shapes sorted into a few batches the graphics card can draw at once."""
import numpy as np

CE, SE = np.sqrt(1 - .625 ** 2), .625
VIEW = np.array([CE / np.sqrt(2), CE / np.sqrt(2), SE])   # towards the eye, in the game's own axes (z up)


def reach(shapes, k, iS):
    """Half sizes and middle of a shape before its matrix."""
    s = shapes[k]
    if s['kind'] == 0:
        lo, hi = s['P'][:, :3].min(0), s['P'][:, :3].max(0)
        return np.tile((lo + hi) / 2, (len(iS), 1)), np.tile((hi - lo) / 2, (len(iS), 1))
    n = len(iS)
    c, h = np.zeros((n, 3)), np.zeros((n, 3))
    if s['kind'] == 1:
        h[:] = iS[:, :3]
    elif s['kind'] == 2:
        r = np.maximum(iS[:, 1], iS[:, 2]); c[:, 2] = iS[:, 0] / 2; h[:, 0] = h[:, 1] = r; h[:, 2] = iS[:, 0] / 2 + r
    elif s['kind'] == 3:
        r = np.maximum(iS[:, 0], iS[:, 1]); c[:, 2] = iS[:, 2] / 2; h[:, 0] = h[:, 1] = r; h[:, 2] = iS[:, 2] / 2
    else:
        r = iS[:, 0] + iS[:, 1]; h[:, 0] = h[:, 1] = r; h[:, 2] = iS[:, 1]
    return c, h


def boxes(shapes, rec):
    """World boxes (lo, hi) of every record."""
    k = rec[:, 0].astype(int)
    lo, hi = np.zeros((len(rec), 3)), np.zeros((len(rec), 3))
    for g in np.unique(k):
        i = np.where(k == g)[0]
        c, h = reach(shapes, g, rec[i, 18:22])
        M = rec[i, 2:14].reshape(-1, 3, 4)
        m = np.einsum('nij,nj->ni', M[:, :, :3], c) + M[:, :, 3]
        e = np.einsum('nij,nj->ni', np.abs(M[:, :, :3]), h)
        lo[i], hi[i] = m - e, m + e
    return lo, hi


def q(v, n, top):
    return np.clip(np.round(np.asarray(v, np.float64) / top * ((1 << n) - 1)), 0, (1 << n) - 1).astype(np.int64)


def encode(rec):
    """20 floats per shape, the way MultiMesh wants them: the matrix, four packed numbers, the size.
    The packed numbers are whole and below 2048, so that they survive the trip as 16-bit floats."""
    n = len(rec)
    b = np.zeros((n, 20), np.float32)
    b[:, 0:4] = rec[:, 2:6]          # x
    b[:, 4:8] = rec[:, 10:14]        # up
    b[:, 8:12] = rec[:, 6:10]        # y -> z
    c = np.clip(rec[:, 14:17], 0, 1) ** .5
    R, G, B = (q(c[:, i], 8, 1.) for i in range(3))
    em = q(np.sqrt(np.clip(rec[:, 17], 0, 4)), 5, 2.)
    gl = q(rec[:, 22], 5, 1.)
    sw = rec[:, 23]
    glass = rec[:, 1] > .5
    s5 = q(np.sqrt(np.clip(np.abs(sw), 0, 4)), 5, 2.)
    s6 = np.where(sw < 0, 32, 0) + s5
    s6 = np.where(glass, q(rec[:, 25], 6, 1.), s6)
    pat = np.clip(np.round(rec[:, 24]), 0, 15).astype(np.int64)
    # 20 loose bits: shine 5, light 5, sway (or how much one sees through) 6, pattern 4
    b[:, 12] = R + 256 * (gl & 7)
    b[:, 13] = G + 256 * ((gl >> 3) | ((em & 1) << 2))
    b[:, 14] = B + 256 * ((em >> 1) & 7)
    b[:, 15] = (em >> 4) | (s6 << 1) | (pat << 7)
    b[:, 16:20] = rec[:, 18:22]
    return b


def split(idx, P, weight, top):
    """Halves a batch along its longer side until every piece is light enough."""
    if len(idx) * weight <= top or len(idx) < 24:
        return [idx]
    p = P[idx, :2]
    ax = int(np.argmax(p.max(0) - p.min(0)))
    if (p.max(0) - p.min(0))[ax] < 5.:
        return [idx]
    o = idx[np.argsort(p[:, ax], kind='stable')]
    m = len(o) // 2
    return split(o[:m], P, weight, top) + split(o[m:], P, weight, top)


def batches(shapes, rec, top=26000):
    """[(shape, class, order, lo, hi)] — class 0 solid, 1 walls of Paris, 2 glass; +4 when it throws no shadow."""
    if not len(rec):
        return []
    lo, hi = boxes(shapes, rec)
    k = rec[:, 0].astype(int)
    cls = np.where(rec[:, 1] > .5, 2, np.where(rec[:, 24] > 9.5, 1, 0)) + np.where((rec[:, 24] > 8.5) & (rec[:, 24] < 9.5), 4, 0)
    P = (lo + hi) / 2
    out = []
    for g in np.unique(k):
        for c in np.unique(cls[k == g]):
            idx = np.where((k == g) & (cls == c))[0]
            for part in split(idx, P, len(shapes[g]['P']), top):
                d = P[part] @ VIEW
                o = part[np.argsort(-d if (c & 3) != 2 else d, kind='stable')]   # near first, but glass from far to near
                out.append((int(g), int(c), o, lo[o].min(0), hi[o].max(0)))
    return out
