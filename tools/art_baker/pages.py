"""What is on the screens: the illustrated pages of the story, a little model of each place for the map, and the sets
of the challenges, piece by piece (which piece is there when the game says that number k is lit)."""
import os, sys
import numpy as np
from studio import HERE, Studio, Pack, un
from motion import family, unfilm
import movers, props

LK, FPS, SECS = 2.0, 30, 26
CARDS = {'colina': 'ART3.hill', 'janela': 'ART3.window1', 'sono': 'ART3.asleep', 'voo': 'ART3.fly', 'manha': 'ART3.bed', 'ferias': 'CARDS3.ferias', 'chuva': 'CARDS3.chuva',
         'vortice': 'CARDS3.vortice', 'conta': 'CARDS3.conta', 'aurora': 'CARDS3.aurora', 'abraco': 'CARDS3.abraco', 'escada': 'escada',
         'convite': 'convite', 'chegada4': 'chegada4', 'noite4': 'noite4', 'podio4': 'podio4', 'festa4': 'festa4', 'mapa4': 'mapa4', 'fita4': 'fita4', 'voo4': 'voo4'}
FIVE = ['casa5', 'choro5', 'cha5', 'torre5', 'caminho5', 'surpresa5', 'bolo5', 'foto5']
BOOK = ['capa', 'natal']           # the cover, and the page of who made it
CARDS.update({k: k for k in FIVE + BOOK})
CHAPTER = {'sono': 2, 'voo': 2, 'manha': 2, 'ferias': 3, 'chuva': 3, 'vortice': 3, 'conta': 3, 'aurora': 3, 'abraco': 3, 'escada': 3,
           'convite': 4, 'chegada4': 4, 'noite4': 4, 'podio4': 4, 'festa4': 4, 'mapa4': 4, 'fita4': 4, 'voo4': 4}
CHAPTER.update({k: 5 for k in FIVE + BOOK})
PLACES = {1: ['vila', 'bosque', 'praia', 'tunel', 'colina'], 2: ['cratera', 'feira', 'jardim', 'deserto', 'piramide'], 3: ['dauphine', 'cais', 'notredame', 'torres', 'marte', 'montmartre', 'bagatelle'],
          4: ['barra', 'mercado', 'pelourinho', 'porto', 'dunas', 'aeroporto'], 5: ['casa', 'quarto', 'rua', 'farmacia', 'praca', 'escola']}
# the name of the challenge in the Godot game, its chapter, the place where it happens, what opens it
SETS = {'musicbox': (1, 'vila', 'MINI.musicbox()'), 'cook': (1, 'vila', 'MINI.cook()'), 'frogs': (1, 'bosque', 'MINI.frogs()'), 'chimes': (1, 'colina', 'MINI.chimesPlay()'), 'luminhos': (1, 'bosque', None),
        'rhythm': (2, 'feira', None), 'dance': (2, 'feira', 'MINI2.dance()'), 'breathe': (2, 'jardim', None), 'crank': (2, 'cratera', None), 'dunes': (2, 'deserto', None), 'floor': (2, 'piramide', None),
        'trunk': (3, 'sotao', None), 'bochas': (3, 'dauphine', None), 'bell_chimes': (3, 'torres', 'MINI3.bells()'), 'rings': (3, 'marte', None), 'paints': (3, 'montmartre', None), 'varnish': (3, 'bagatelle', None),
        'watch': (3, 'bagatelle', None),
        'cocos': (4, 'barra', None), 'frutas': (4, 'mercado', None), 'capoeira': (4, 'pelourinho', None), 'tambores': (4, 'pelourinho', None),
        'movel5': (5, 'quarto', None), 'jam': (5, 'praca', None), 'ervas': (5, 'farmacia', None), 'blocos': (5, 'quarto', None)}

# sets that show more of their sides on an upright screen than the web version did
WIDER = {'bell_chimes': 4.7, 'musicbox': 3.9}


def main(page, only):
    S = Studio(page)
    names = [family(s['key']) for s in S.shapes]
    want = lambda k, n: not only or k in only or n in only
    now = [None]
    for f in ('cards.js', 'cards5.js'):
        S.js('s=>BK.learnPages(s)', open(os.path.join(HERE, f), encoding='utf8').read())

    def at(ch, key):
        if now[0] != (ch, key):
            now[0] = (ch, key)
            S.state(ch, {'intro': 1})
            S.go(key)

    for name, code in CARDS.items():
        if not want('cards', name):
            continue
        at(CHAPTER.get(name, 1), {1: 'vila', 2: 'cratera', 3: 'sotao', 4: 'barra', 5: 'casa'}[CHAPTER.get(name, 1)])
        r = S.js('a=>BK.filmPage(...a)', [code, 1.5, FPS * SECS, FPS, 1.5])
        fr, sp = unfilm(r, un)
        rest, m, st = movers.model(S, names, fr, sp, [0, 0, 0], FPS, longest=12.5, keep_still=True, tol=.006)
        pack = Pack()
        pack.save('page_' + name, dict(kind='card', sky=r['sky'], stars=r['stars'], o=r['o'], model=movers.store(pack, m, dict(name=name))))
        print('card %-10s %s film %d KB verts %d sky %s %s' % (name, st, m['high'] * 4, sum(s.n for _, s in m['surfaces']), r['sky'], {k: v for k, v in r['o'].items() if k in ('y', 'el', 'D', 'env')}))
    for ch, L in PLACES.items():
        for key in L:
            if not want('minis', key):
                continue
            at(ch, key)
            fr, sp = unfilm(S.js('a=>BK.filmThing(...a)', ["(window.MAPSET.%s||ALIEN.SET.%s||ALIEN3.SET.%s)(p);" % (key, key, key), 60, 30, LK]), un)
            rest, m, st = movers.model(S, names, fr, sp, [0, 0, 0], 30, longest=1.5, keep_still=True)
            pack = Pack()
            pack.save('page_mini_' + key, dict(kind='mini', model=movers.store(pack, m, dict(name=key))))
            print('mini %-10s verts %d lo %s hi %s' % (key, sum(s.n for _, s in m['surfaces']), m['lo'].round(2), m['hi'].round(2)))
    for name, (ch, place, code) in SETS.items():
        if not want('sets', name):
            continue
        at(ch, place)
        if code is None:
            S.js('s=>BK.learn(s)', open(os.path.join(HERE, 'sets.js'), encoding='utf8').read())
            info = S.js('n=>BK.newSet(n)', name)
        else:
            info = S.js('a=>BK.openSet(...a)', [code, False])
        if not info:
            print('set', name, 'did not open')
            continue
        info['w'] = WIDER.get(name, info['w'])
        n = FPS * SECS
        lit = ['l%d' % k for k in range(info['n'])]
        films = [tuple(unfilm(S.js('a=>BK.filmSet(...a)', [k, n, FPS, 1.4]), un)) for k in [None] + list(range(info['n']))]
        rests, models = props.sort_out(S, names, films, lit or ['x'], [()] + [(l,) for l in lit], name, [0, 0, 0], True)
        S.js('()=>BK.closeSet()')
        pack = Pack()
        out = [movers.store(pack, m, dict(name=name, when=c)) for _, c, m in models]
        pack.save('page_set_' + name, dict(info, kind='set', models=out))
        print('set %-10s n %d models %s verts %d pos %s col %s tilt %.2f mid %.2f w %.1f h %.1f' % (name, info['n'], [m['when'] for m in out], sum(s['n'] for m in out for s in m['surfaces']), info['pos'], info['col'], info['tilt'], info['mid'], info['w'], info['h']))
        now[0] = None
    if S.errs:
        print('ERRORS', S.errs[:6])
    S.close()


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
