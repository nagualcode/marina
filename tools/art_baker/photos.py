"""Trims the photographs taken by tools/art_import/photos.tscn: half the size with every dot averaged, the edges with
their own colour (the pictures come with the colour already multiplied by how solid it is)."""
import glob, os
import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
DST = os.path.join(HERE, '..', '..', 'art', 'photos')
SIZE = {'item': 224, 'mini': 320, 'face': 200}

if __name__ == '__main__':
    os.makedirs(DST, exist_ok=True)
    for f in sorted(glob.glob(os.path.join(HERE, 'out', 'photos', '*.png'))):
        name = os.path.basename(f)[:-4]
        n = SIZE[name.split('_')[0]]
        a = cv2.imread(f, cv2.IMREAD_UNCHANGED).astype(np.float32) / 255
        a = cv2.resize(a, (n, n), interpolation=cv2.INTER_AREA)
        if name.startswith('mini_'):
            # the ground under a model ends in a soft curve, not where the picture ends
            yy, xx = np.mgrid[0:n, 0:n] / n
            u = np.clip(1 - ((xx - .5) / .40) ** 2, 0, 1)
            edge = .72 + .165 * np.sqrt(u)
            a *= np.clip((edge - yy) * n * .5 + .5, 0, 1)[..., None]
        a[a[..., 3] < 3 / 255] = 0
        al = a[..., 3:4]
        c = np.where(al > 1 / 255, a[..., :3] / np.maximum(al, 1 / 255), 0)
        # the colour runs on a little under what cannot be seen, so that a smaller copy keeps clean edges
        w = (al > 1 / 255).astype(np.float32)
        for _ in range(4):
            k = cv2.blur(np.concatenate([c * w, w], 2), (3, 3))
            grown = k[..., :3] / np.maximum(k[..., 3:4], 1e-6)
            c = np.where(w > 0, c, np.where(k[..., 3:4] > 0, grown, 0))
            w = np.maximum(w, (k[..., 3:4] > 0).astype(np.float32))
        cv2.imwrite(os.path.join(DST, name + '.png'), np.round(np.clip(np.concatenate([c, al], 2), 0, 1) * 255).astype(np.uint8))
    print(len(os.listdir(DST)), 'photographs')
