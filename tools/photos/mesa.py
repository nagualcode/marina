"""Lays the things photographed by tools/photos/mesa.gd on a picnic cloth: what is seen around the book of the title screen.
python3 tools/photos/mesa.py   (writes art/tex/mesa_l.webp and art/tex/mesa_p.webp)"""
import os
import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
SRC, OUT = os.path.join(HERE, 'out', 'mesa'), os.path.join(HERE, '..', '..', 'art', 'tex')
CELL = 44.0
WHITE, HALF, BLUE = [np.array(c, np.float32) for c in ((250, 248, 240), (178, 220, 236), (112, 190, 220))]

# what, x, y, how big (dots), turned by (degrees)
WIDE = [('br_dino', 262, 96, 172, -8), ('pic_manga', 118, 168, 176, -28), ('relogio', 66, 372, 200, 14), ('croissant', 236, 292, 150, 22), ('br_bola', 178, 470, 180, 0), ('estrela', 306, 408, 104, 18),
        ('coroa', 938, 112, 158, 12), ('br_carro', 1080, 214, 200, 10), ('medalha', 922, 300, 168, -24), ('paoestrela', 1104, 410, 150, 16), ('br_pandeiro', 966, 462, 172, 0), ('laranja', 1172, 296, 96, 0)]
TALL = [('br_bola', 196, 34, 96, 0), ('estrela', 352, 40, 62, -14), ('croissant', 212, 300, 96, 24), ('br_carro', 350, 296, 124, 8), ('pic_manga', 60, 1010, 110, -20), ('coroa', 500, 1040, 100, 10), ('relogio', 280, 1130, 130, 60)]
PETALS = ['#ffd23f', '#ff8fc0', '#ffe27a', '#ffb3d6', '#8fd47a']


def cloth(w, h, seed):
    r = np.random.default_rng(seed)
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    # the cloth is not quite flat: the squares follow its folds, and so does the light
    small = [cv2.resize(r.normal(0, 1, (h // d + 3, w // d + 3)).astype(np.float32), (w, h), interpolation=cv2.INTER_CUBIC) for d in (170, 90)]
    lift = cv2.GaussianBlur(small[0] * 9.0 + small[1] * 3.0, (0, 0), 16)
    gx, gy = cv2.Sobel(lift, cv2.CV_32F, 1, 0, ksize=5) / 128, cv2.Sobel(lift, cv2.CV_32F, 0, 1, ksize=5) / 128
    a = np.deg2rad(8)
    u = (x * np.cos(a) + y * np.sin(a) + gx * 26 + lift * .5) / CELL
    v = (-x * np.sin(a) + y * np.cos(a) + gy * 26 + lift * .4) / CELL

    def band(q):                      # one thread white, one blue, with a soft edge
        t = np.abs((q % 2.0) - 1.0)
        return np.clip((t - .5) * CELL * .7 + .5, 0, 1)
    a1, a2 = band(u)[..., None], band(v)[..., None]
    c = WHITE * (1 - a1) * (1 - a2) + HALF * (a1 * (1 - a2) + a2 * (1 - a1)) + BLUE * a1 * a2
    weave = .5 * np.sin(u * CELL * 2 * np.pi / 3.2) * np.where(np.sin(v * CELL * np.pi / 3.2) > 0, 1, -1) + .5 * np.sin(v * CELL * 2 * np.pi / 3.2)
    light = 1.0 + np.clip(-(gx * .8 + gy) * .55, -.16, .12) + weave * .012 + r.normal(0, .006, (h, w)).astype(np.float32)
    return c * light[..., None]


def put(c, a, x, y, high):
    """a: picture with its transparency; high: how far from the cloth, for the shade"""
    h, w = a.shape[:2]
    x0, y0 = int(round(x - w / 2)), int(round(y - h / 2))
    H, W = c.shape[:2]
    m = np.zeros((H, W), np.float32)
    full = np.zeros((H, W, 4), np.float32)
    ax, ay, bx, by = max(0, x0), max(0, y0), min(W, x0 + w), min(H, y0 + h)
    if ax >= bx or ay >= by:
        return c
    full[ay:by, ax:bx] = a[ay - y0:by - y0, ax - x0:bx - x0]
    solid = np.clip(full[..., 3] * 1.6 - .6, 0, 1)          # the glow of a thing throws no shade
    for d, blur, k in ((high, high * .8, .30), (high * .3, high * .3, .34)):
        m = cv2.warpAffine(solid, np.float32([[1, 0, d * .7], [0, 1, d]]), (W, H))
        m = cv2.GaussianBlur(m, (0, 0), max(1.0, blur)) * k
        c = c * (1 - m[..., None]) + c * np.float32((.42, .50, .72)) * m[..., None]
    return c * (1 - full[..., 3:]) + full[..., :3] * 255


def thing(name, size, turn):
    a = cv2.imread(os.path.join(SRC, name + '.png'), cv2.IMREAD_UNCHANGED)[..., [2, 1, 0, 3]].astype(np.float32) / 255
    a[..., :3] *= a[..., 3:]                                 # multiplied by how solid it is, so that the edges stay clean
    if name in ('estrela', 'paoestrela'):                    # by daylight nobody sees the light they give
        a *= np.clip((a[..., 3:] - .3) / .4, 0, 1)
    ys, xs = np.nonzero(a[..., 3] > .5)
    a = a[max(0, ys.min() - 40):ys.max() + 40, max(0, xs.min() - 40):xs.max() + 40]
    h, w = a.shape[:2]
    n = int(np.hypot(h, w)) + 2
    k = size / max(h, w)
    M = cv2.getRotationMatrix2D((w / 2, h / 2), turn, k)
    m = int(n * k) + 2
    M[:, 2] += (m / 2 - w / 2, m / 2 - h / 2)
    a = cv2.GaussianBlur(a, (0, 0), max(.01, .42 / k)) if k < .6 else a
    return cv2.warpAffine(a, M, (m, m), flags=cv2.INTER_AREA if k < 1 else cv2.INTER_CUBIC)


def petal(col, s, turn):
    n = int(s * 3)
    a = np.zeros((n * 4, n * 4, 4), np.float32)
    rgb = [int(col[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    cv2.ellipse(a, (n * 2, n * 2), (int(s * 4), int(s * 2.3)), turn, 0, 360, (*rgb, 1.0), -1, cv2.LINE_AA)
    cv2.ellipse(a, (n * 2 - int(s), n * 2 - int(s * .8)), (int(s * 1.6), int(s * .6)), turn, 0, 360, (*[min(1, q * 1.12 + .06) for q in rgb], 1.0), -1, cv2.LINE_AA)
    return cv2.resize(a, (n, n), interpolation=cv2.INTER_AREA)


def lay(w, h, things, seed, many=34, k=1.0):
    """the cloth with everything on it, as floats; k: how much bigger than in the game"""
    c, r = cloth(int(round(w / k)), int(round(h / k)), seed), np.random.default_rng(seed + 1)
    if k != 1.0:
        c = cv2.resize(c, (w, h), interpolation=cv2.INTER_CUBIC)
    for q in range(many):
        c = put(c, petal(PETALS[q % 5], r.uniform(5, 9) * k, int(r.uniform(0, 360))), r.uniform(0, w), r.uniform(0, h), 2.5 * k)
    for what, x, y, size, turn in things:
        c = put(c, thing(what, size, turn), x, y, size * .07)
    return c


if __name__ == '__main__':
    for name, (w, h), things, seed in (('mesa_l', (1200, 556), WIDE, 4), ('mesa_p', (556, 1200), TALL, 9)):
        c = np.clip(lay(w, h, things, seed) + .5, 0, 255).astype(np.uint8)[..., ::-1]
        path = os.path.join(OUT, name + '.webp')
        cv2.imwrite(path, c, [cv2.IMWRITE_WEBP_QUALITY, 86])
        print(name, w, h, os.path.getsize(path) // 1024, 'KB')
