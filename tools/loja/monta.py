#!/usr/bin/env python3
"""Joins the scenes recorded by tools/loja/cena.sh into the films of the store: the pictures end to end, the songs one into the other.
python3 tools/loja/monta.py pasta_das_cenas pasta_pronta [1920x1080 …]"""
import os
import subprocess
import sys
import wave

import numpy as np

# the order of the scenes; those with an asterisk have words, one recording for each language
FILMS = {
    '1920x1080': ('video', ['livro*', 'vila', 'pista', 'voo', 'festa', 'praca', 'desafio*', 'fim*']),
    '1080x1920': ('video-vertical', ['livro*', 'praia', 'feira', 'rua', 'desafio*', 'pista', 'fim*']),
}
RATE, IN, OUT = 48000, .06, .45          # seconds: how a song comes in, and how it leaves under the next one


def frames(path):
    q = subprocess.check_output(['ffprobe', '-v', 'error', '-select_streams', 'v', '-count_packets', '-show_entries', 'stream=nb_read_packets', '-of', 'csv=p=0', path])
    return int(q.decode().strip().strip(','))


def sound(path):
    with wave.open(path) as f:
        return np.frombuffer(f.readframes(f.getnframes()), np.int16).reshape(-1, 2).astype(np.float32) / 32768


def join(src, dst, size, lang):
    name, order = FILMS[size]
    clips = [os.path.join(src, size, q.rstrip('*') + '_' + (lang if q.endswith('*') else 'pt')) for q in order]
    if not all(os.path.exists(c + '.mp4') for c in clips):
        print('falta', size, lang, [c for c in clips if not os.path.exists(c + '.mp4')])
        return
    n = [frames(c + '.mp4') for c in clips]
    mix = np.zeros((int(sum(n) / 30 * RATE) + RATE, 2), np.float32)
    at = 0
    for k, c in enumerate(clips):
        a = sound(c + '.wav')
        stay = int(n[k] / 30 * RATE)
        a = a[:stay + int(OUT * RATE)]
        i, o = int(IN * RATE), len(a) - stay
        a[:i] *= np.sin(np.linspace(0, np.pi / 2, i))[:, None]
        if k == len(clips) - 1:
            o = int(1.2 * RATE)
            a = a[:stay]
        if o > 0:
            a[-o:] *= np.cos(np.linspace(0, np.pi / 2, o))[:, None]
        mix[at:at + len(a)] += a
        at += stay
    mix = mix[:at]
    folder = os.path.join(dst, lang)
    os.makedirs(folder, exist_ok=True)
    tmp = os.path.join(folder, name)
    with open(tmp + '.txt', 'w') as f:
        f.writelines("file '%s'\n" % os.path.abspath(c + '.mp4') for c in clips)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', tmp + '.txt', '-f', 'f32le', '-ar', str(RATE), '-ac', '2', '-i', '-',
                    '-map', '0:v', '-map', '1:a', '-c:v', 'copy', '-af', 'loudnorm=I=-15:TP=-1.5:LRA=11', '-ar', '48000', '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', tmp + '.parte.mp4'],
                   input=mix.tobytes(), check=True)
    os.replace(tmp + '.parte.mp4', tmp + '.mp4')
    os.remove(tmp + '.txt')
    print('%s %s: %.1f s, %.1f MB' % (name, lang, sum(n) / 30, os.path.getsize(tmp + '.mp4') / 1e6))


if __name__ == '__main__':
    for size in sys.argv[3:] or FILMS:
        for lang in ('pt', 'en', 'fr', 'ja'):
            join(sys.argv[1], sys.argv[2], size, lang)
