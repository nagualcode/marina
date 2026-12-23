"""Turns recorded shapes into plain triangles (what bend() does on the graphics card, done here once)."""
import numpy as np

HP = np.pi / 2


def bend(shape, S):
    """Points and normals of a mould with these measures, before its matrix."""
    P, A, k = shape['P'][:, :3].astype(np.float64), shape['N'].astype(np.float64), shape['kind']
    if k == 0:
        return P, A
    if k == 1:
        return P * (S[:3] - S[3]) + A * S[3], A
    if k in (2, 3):
        a, b, h = (S[1], S[2], S[0]) if k == 2 else (S[0], S[1], max(S[2], 1e-4))
        al = np.arcsin(np.clip((a - b) / h, -.95, .95))
        lo = P[:, 0] < .5
        l = np.where(lo, -HP + (al + HP) * P[:, 1], al + (HP - al) * P[:, 1])
        c, s = np.cos(l), np.sin(l)
        n = np.stack([A[:, 0] * c, A[:, 1] * c, s], 1)
        if k == 2:
            r = np.where(lo, S[1], S[2])
            p = n * r[:, None]
            p[:, 2] += P[:, 0] * S[0]
        else:
            r = np.maximum(np.where(lo, S[0], S[1]) - S[3], 0)
            w = r * P[:, 2] + c * S[3] * P[:, 2]
            p = np.stack([A[:, 0] * w, A[:, 1] * w, np.where(lo, S[3], S[2] - S[3]) + s * S[3]], 1)
            f = P[:, 2] < .5
            n[f] = np.stack([np.zeros(f.sum()), np.zeros(f.sum()), P[f, 0] * 2 - 1], 1)
        return p, n
    t = S[3] + P[:, 0] * S[2]
    rd = np.stack([np.cos(t), np.sin(t), np.zeros(len(t))], 1)
    n = rd * np.cos(P[:, 1])[:, None]
    n[:, 2] += np.sin(P[:, 1])
    return rd * S[0] + n * S[1], n


def normals(M, n):
    a, b, c = M[:, 0], M[:, 1], M[:, 2]
    N = np.outer(n[:, 0], np.cross(b, c)) + np.outer(n[:, 1], np.cross(c, a)) + np.outer(n[:, 2], np.cross(a, b))
    if np.dot(a, np.cross(b, c)) < 0:
        N = -N
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)


def solid(shape, row):
    """row: 26 numbers. Returns world points, normals, local points, second-colour mask, triangles."""
    M = row[2:14].reshape(3, 4)
    p, n = bend(shape, row[18:22])
    return p @ M[:, :3].T + M[:, 3], normals(M[:, :3], n), p, shape['P'][:, 3] > .5, shape['I'].reshape(-1, 3)
