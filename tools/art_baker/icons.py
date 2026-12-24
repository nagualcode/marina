#!/usr/bin/env python3
"""Puts the icon of the app and the banner of Android TV together from what tools/art_import/icons.tscn and tools/loja/arte.tscn photographed.
python3 tools/art_baker/icons.py   ->  assets/icons/{icon,adaptive_fg,adaptive_bg}.png and tools/ci/tv/banner_*.png"""
import os
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'out', 'icons')
OUT = os.path.join(HERE, '..', '..', 'assets', 'icons')
BIG = 1024


def load(n):
    return Image.open(os.path.join(SRC, n + '.png'))


def person(n):
    """what the studio saw through a transparent window comes multiplied by its own strength: undone here"""
    im = load(n).convert('RGBA')
    r, g, b, a = im.split()
    import numpy as np
    q = np.asarray(im).astype('float32')
    k = np.maximum(q[..., 3:], 1.0) / 255.0
    q[..., :3] = np.minimum(255.0, q[..., :3] / k)
    im = Image.fromarray(q.astype('uint8'), 'RGBA')
    return im.crop(im.getchannel('A').point(lambda v: 255 if v > 8 else 0).getbbox())


def put(canvas, im, height, x, foot, shade=0.34):
    """a person on the canvas, with a soft shade behind; x: the middle, foot: the lowest line"""
    im = im.resize((round(im.width * height / im.height), round(height)), Image.LANCZOS)
    at = (round(x - im.width / 2), round(foot - im.height))
    s = Image.new('RGBA', canvas.size, (0, 0, 0, 0))
    a = im.getchannel('A').point(lambda v: int(v * shade))
    s.paste(Image.merge('RGBA', [Image.new('L', im.size, c) for c in (52, 34, 60)] + [a]), (at[0] + round(height * .012), at[1] + round(height * .03)))
    canvas.alpha_composite(s.filter(ImageFilter.GaussianBlur(height * .03)))
    canvas.alpha_composite(im, (max(0, at[0]), max(0, at[1])), (max(0, -at[0]), max(0, -at[1])))


def backdrop():
    im = load('fundo0').convert('RGB')                      # sky, clouds, a fir and the green hill
    side = round(im.height * .82)
    im = im.crop((round(im.width * .012), 0, round(im.width * .012) + side, side)).resize((BIG, BIG), Image.LANCZOS)
    im = im.filter(ImageFilter.GaussianBlur(2.4))           # those in front are what matters
    return ImageEnhance.Color(im).enhance(1.06).convert('RGBA')


def crowd(canvas, k, mid, foot):
    """k: how big, 1 fills the canvas"""
    put(canvas, person('marina'), BIG * .86 * k, mid - BIG * .07 * k, foot)
    put(canvas, person('mingau'), BIG * .47 * k, mid + BIG * .27 * k, foot + BIG * .02 * k)


back = backdrop()
# the plain icon: a card with round corners
icon = back.copy()
crowd(icon, 1.04, BIG * .5, BIG * 1.03)
os.makedirs(os.path.join(HERE, '..', 'loja', 'pronto'), exist_ok=True)
icon.resize((512, 512), Image.LANCZOS).save(os.path.join(HERE, '..', 'loja', 'pronto', 'icone-512.png'))     # the store cuts the corners itself
os.makedirs(os.path.join(HERE, '..', 'apple', 'icones'), exist_ok=True)
icon.convert('RGB').save(os.path.join(HERE, '..', 'apple', 'icones', 'ios-1024.png'), optimize=True)          # so does the iPhone, and it wants no transparency at all
rim = Image.new('L', (BIG, BIG), 0)
ImageDraw.Draw(rim).rounded_rectangle((0, 0, BIG - 1, BIG - 1), BIG * .22, fill=255)
icon.putalpha(ImageChops.multiply(icon.getchannel('A'), rim))
icon.resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, 'icon.png'))
# the Mac draws nothing around it: the picture brings its own round corners, the air on every side and the shade below
mac, card = Image.new('RGBA', (BIG, BIG), (0, 0, 0, 0)), icon.resize((824, 824), Image.LANCZOS)
dark = Image.new('RGBA', (BIG, BIG), (0, 0, 0, 0))
dark.paste(Image.merge('RGBA', [Image.new('L', card.size, 0)] * 3 + [card.getchannel('A').point(lambda v: int(v * .34))]), (100, 112))
mac.alpha_composite(dark.filter(ImageFilter.GaussianBlur(14)))
mac.alpha_composite(card, (100, 100))
mac.save(os.path.join(HERE, '..', 'apple', 'icones', 'mac-1024.png'), optimize=True)
# the two layers Android moves by itself: everything that matters stays in the middle two thirds
back.convert('RGB').resize((432, 432), Image.LANCZOS).save(os.path.join(OUT, 'adaptive_bg.png'))
fg = Image.new('RGBA', (BIG, BIG), (0, 0, 0, 0))
crowd(fg, .76, BIG * .5, BIG * .9)
# (the straight cut at the waist falls outside of any shape Android gives it)
fg.resize((432, 432), Image.LANCZOS).save(os.path.join(OUT, 'adaptive_fg.png'))
# the banner of the television (tools/loja/arte.tscn -- out=tools/art_baker/out/icons): 320 x 180, and twice as large for sharper ones
b = load('tv_pt').convert('RGB')
for w, h in ((320, 180), (640, 360)):
    b.resize((w, h), Image.LANCZOS).save(os.path.join(HERE, '..', 'ci', 'tv', 'banner_%dx%d.png' % (w, h)))
print('icon, adaptive_fg, adaptive_bg, banner')
