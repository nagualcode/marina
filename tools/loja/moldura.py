#!/usr/bin/env python3
"""Puts the pictures of the store on the picnic cloth, each with its caption, and gives the wide ones a hill in the corner.
python3 tools/loja/moldura.py pasta_das_fotos pasta_pronta   (the pictures: tools/loja/vitrine.sh 1080x1920 out=pasta/cel …)"""
import glob
import os
import sys

import cv2
import numpy as np
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'art_baker'))
import mesa  # noqa: E402

FONTS = os.path.join(HERE, '..', '..', 'assets', 'fonts')
W, H = 1080, 1920
CORAL, PAPER, COCOA = (238, 79, 63), (255, 252, 245), (90, 58, 70)

# picture: caption in each language, and what lies around it
CAPTIONS = {
    'livro': (['Um livro de aventuras para jogar', 'A storybook you can play', 'Un livre d’aventures à jouer', 'あそべる、旅の絵本'], [('br_bola', 60, 1690, 230, 0), ('estrela', 1010, 250, 130, 14), ('br_dino', 1010, 1800, 230, 0)]),
    'cap1': (['Siga o vento e encontre a Safira', 'Follow the wind and find Safira', 'Suis le vent et retrouve Safira', '風をおって、サフィラをさがそう'], [('laranja', 52, 330, 130, 0), ('br_carro', 1010, 1790, 250, 6), ('coroa', 40, 1800, 180, 10)]),
    'praia': (['Explore lugares cheios de segredos', 'Explore places full of secrets', 'Explore des lieux pleins de secrets', 'ひみつが|いっぱいの場所へ'], [('br_bola', 1030, 300, 180, 0), ('pic_manga', 50, 1770, 230, -20), ('estrela', 1030, 1600, 110, 8)]),
    'feira': (['Dance num planeta de sonho', 'Dance on a dream planet', 'Danse sur une planète de rêve', '夢の星で、おどろう'], [('estrela', 50, 280, 150, -10), ('paoestrela', 1020, 1790, 220, 12), ('br_pandeiro', 40, 1700, 190, 0)]),
    'cap2': (['Peça uma música aos robôs DJs', 'Ask the robot DJs for a song', 'Demande une chanson aux robots DJ', 'ロボットDJの、ダンスフロア'], [('estrela', 1030, 280, 150, 10), ('paoestrela', 50, 1790, 220, 12)]),
    'voo': (['Viaje no tempo até a Paris de 1906', 'Travel in time to Paris, 1906', 'Voyage dans le Paris de 1906', '1906年のパリへ、時間の旅'], [('relogio', 1010, 330, 250, 20), ('croissant', 60, 1770, 230, 18), ('estrela', 1040, 1700, 100, 0)]),
    'farol': (['Passeie, prove e nade na Bahia', 'Stroll, taste and swim in Bahia', 'Balade-toi, goûte et nage à Bahia', 'バイーアで、さんぽと海とアイス'], [('pic_manga', 1010, 330, 230, 24), ('medalha', 50, 1760, 240, -14), ('br_bola', 1040, 1800, 190, 0)]),
    'prova': (['Nade no ritmo da música', 'Swim to the beat of the music', 'Nage au rythme de la musique', '音楽のリズムで、およごう'], [('medalha', 1000, 330, 230, 14), ('br_bola', 50, 1780, 200, 0)]),
    'cap5': (['Descubra o que todos cochicham', 'Find out what everyone is whispering', 'Découvre ce que tous chuchotent', 'みんなの|ひそひそ話のわけは？'], [('br_dino', 1000, 300, 230, 0), ('br_carro', 60, 1790, 230, 4), ('br_pandeiro', 1040, 1770, 190, 0)]),
    'castelo': (['Construa o Castelo Impossível', 'Build the Impossible Castle', 'Construis le Château Impossible', '「ふかのうなお城」を作ろう'], [('br_dino', 60, 1780, 240, 0), ('br_carro', 1010, 330, 210, 8)]),
    'desafio': (['Escute, lembre e toque de volta', 'Listen, remember and play it back', 'Écoute, retiens et rejoue', 'きいて、おぼえて、かなでよう'], [('br_pandeiro', 1010, 320, 200, 0), ('estrela', 50, 1660, 130, 10), ('paoestrela', 1030, 1800, 190, 6)]),
    'mapa': (['Cinco capítulos, 31 lugares', 'Five chapters, 31 places', 'Cinq chapitres, 31 lieux', '五つの章、31の場所'], [('relogio', 60, 1720, 260, 12), ('croissant', 1010, 320, 190, 20)]),
}
LANGS = ['pt', 'en', 'fr', 'ja']


FACES = {'latin': 'mplus_latin.ttf', 'cjk': 'mplus_cjk.ttf'}
HAS = {k: TTFont(os.path.join(FONTS, f)).getBestCmap() for k, f in FACES.items()}


class Letters:
    """the two fonts of the game as one: each letter from the one that has it"""

    def __init__(self, lang, px):
        self.order = ['cjk', 'latin'] if lang == 'ja' else ['latin', 'cjk']
        self.f = {k: ImageFont.truetype(os.path.join(FONTS, n), px) for k, n in FACES.items()}

    def runs(self, text):
        out = []
        for c in text:
            k = next((q for q in self.order if ord(c) in HAS[q]), None)
            if k is None:
                raise SystemExit('no letter for %r in %r' % (c, text))
            if out and out[-1][0] == k:
                out[-1][1] += c
            else:
                out.append([k, c])
        return out

    def getlength(self, text):
        return sum(self.f[k].getlength(t) for k, t in self.runs(text))

    def draw(self, d, middle, text, fill):
        x = middle[0] - self.getlength(text) / 2
        up, down = self.f[self.order[0]].getmetrics()
        for k, t in self.runs(text):
            d.text((x, middle[1] + (up - down) / 2), t, font=self.f[k], fill=fill, anchor='ls')
            x += self.f[k].getlength(t)


def font(lang, px):
    return Letters(lang, px)


def lines(text, lang, f, wide):
    """one line if it fits, else two: where the bar is, or as even as can be"""
    parts = text.split('|')
    text = ''.join(parts)
    if f.getlength(text) <= wide:
        return [text]
    if len(parts) == 2:
        return parts
    cuts = [i for i, c in enumerate(text) if (c == ' ' if lang != 'ja' else c in '、「')]
    best = min(cuts or [len(text) // 2], key=lambda i: abs(f.getlength(text[:i]) - f.getlength(text[i:])))
    return [text[:best + (lang == 'ja' and text[best] == '、')].strip(), text[best + (lang == 'ja' and text[best] == '、'):].strip()]


def label(text, lang):
    """a slip of paper with the words, a little crooked"""
    for px in range(80, 40, -2):
        f = font(lang, px)
        L = lines(text, lang, f, 860)
        if max(f.getlength(q) for q in L) <= 880:
            break
    step = px * 1.22
    w, h = int(max(f.getlength(q) for q in L) + 96), int(step * len(L) + 54)
    k = 3
    im = Image.new('RGBA', ((w + 60) * k, (h + 60) * k), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((30 * k, 30 * k, (30 + w) * k, (30 + h) * k), 42 * k, fill=PAPER + (255,))
    F = font(lang, px * k)
    for i, q in enumerate(L):
        F.draw(d, ((30 + w / 2) * k, (30 + 27 + step * (i + .5)) * k), q, CORAL + (255,))
    im = im.rotate(1.1, resample=Image.BICUBIC)
    return im.resize((w + 60, h + 60), Image.LANCZOS)


def shade(size, box, radius, blur, k):
    m = Image.new('L', size, 0)
    ImageDraw.Draw(m).rounded_rectangle(box, radius, fill=int(255 * k))
    return np.asarray(m.filter(ImageFilter.GaussianBlur(blur)), np.float32)[..., None] / 255


def phone(path, name, lang, out, cloths={}):
    words, things = CAPTIONS[name]
    if name not in cloths:
        cloths[name] = mesa.lay(W, H, things, 20 + list(CAPTIONS).index(name), 30, 1.9)
    c = cloths[name].copy()
    top, low = 306, 44
    h = H - top - low
    w = int(round(h * 9 / 16))
    x = (W - w) // 2
    m = shade((W, H), (x - 6, top + 16, x + w + 6, top + h + 30), 50, 22, .42)
    c = c * (1 - m) + c * np.float32((.42, .50, .72)) * m
    im = Image.fromarray(np.clip(c, 0, 255).astype(np.uint8))
    k = 2
    frame = Image.new('L', (W * k, H * k), 0)
    ImageDraw.Draw(frame).rounded_rectangle(((x - 11) * k, (top - 11) * k, (x + w + 11) * k, (top + h + 11) * k), 54 * k, fill=255)
    im.paste(Image.new('RGB', (W, H), (255, 254, 250)), (0, 0), frame.resize((W, H), Image.LANCZOS))
    hole = Image.new('L', (W * k, H * k), 0)
    ImageDraw.Draw(hole).rounded_rectangle((x * k, top * k, (x + w) * k, (top + h) * k), 44 * k, fill=255)
    shot = Image.new('RGB', (W, H))
    shot.paste(Image.open(path).convert('RGB').resize((w, h), Image.LANCZOS), (x, top))
    im.paste(shot, (0, 0), hole.resize((W, H), Image.LANCZOS))
    t = label(words[LANGS.index(lang)], lang)
    at = ((W - t.width) // 2, max(2, (top - 11 - t.height) // 2 + 4))
    s = Image.new('RGBA', im.size, (0, 0, 0, 0))
    s.paste(Image.merge('RGBA', [Image.new('L', t.size, q) for q in (40, 60, 100)] + [t.getchannel('A').point(lambda v: int(v * .42))]), (at[0] + 3, at[1] + 11))
    im = Image.alpha_composite(im.convert('RGBA'), s.filter(ImageFilter.GaussianBlur(9)))
    im.alpha_composite(t, at)
    im.convert('RGB').save(out, quality=93, subsampling=0)


def corner(path, out):
    """a nearer hill where the green one ends"""
    a = cv2.imread(path).astype(np.float32)
    h, w = a.shape[:2]
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    cx, cy, rx, ry = -.03 * w, 1.20 * h, .30 * w, .44 * h
    r = np.sqrt(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2)
    on = np.clip((1 - r) * rx * .9 + .5, 0, 1)[..., None]
    t = np.clip((y - (cy - ry)) / (h - (cy - ry)), 0, 1)[..., None]
    hill = np.float32((86, 214, 160)) * (1 - t) + np.float32((52, 184, 118)) * t      # blue, green, red
    hill = hill * (1 - .16 * np.clip((r - .82) / .18, 0, 1)[..., None])
    cv2.imwrite(out, np.clip(a * (1 - on) + hill * on + .5, 0, 255).astype(np.uint8))


if __name__ == '__main__':
    src, dst = sys.argv[1], sys.argv[2]
    for f in sorted(glob.glob(os.path.join(src, 'arte', '*.png'))):
        kind, lang = os.path.basename(f)[:-4].rsplit('_', 1)
        folder = os.path.join(dst, lang)
        os.makedirs(folder, exist_ok=True)
        corner(f, os.path.join(folder, {'destaque': 'imagem-de-destaque-1024x500.png', 'tv': 'faixa-da-tv-1280x720.png'}[kind]))
    order = ['livro', 'cap1', 'praia', 'feira', 'voo', 'farol', 'cap5', 'desafio']
    for f in sorted(glob.glob(os.path.join(src, 'cel', '*.png'))):
        name, lang = os.path.basename(f)[:-4].rsplit('_', 1)
        folder = os.path.join(dst, lang, 'celular' if name in order else os.path.join('celular', 'reserva'))
        os.makedirs(folder, exist_ok=True)
        phone(f, name, lang, os.path.join(folder, ('%d-%s.jpg' % (order.index(name) + 1, name)) if name in order else name + '.jpg'))
    for kind, folder in (('tab', 'tablet'), ('tv', 'televisao')):
        for f in sorted(glob.glob(os.path.join(src, kind, '*.png'))):
            name, lang = os.path.basename(f)[:-4].rsplit('_', 1)
            os.makedirs(os.path.join(dst, lang, folder), exist_ok=True)
            Image.open(f).convert('RGB').save(os.path.join(dst, lang, folder, name + '.jpg'), quality=93, subsampling=0)
