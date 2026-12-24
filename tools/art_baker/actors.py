"""People and animals: one mesh each, a set of bones, a film for every pose, and faces that change on their own."""
import sys
import numpy as np
from studio import Studio, Pack, un
from motion import family, unfilm, follow, gather, tracks, bones, _loop, thin, centre
from solidify import solid
import movers

LK = 1.8
C = lambda secs=6, fps=30, **k: dict(n=int(secs * fps * 2.05), fps=fps, longest=secs, set=k.pop('set', {}), **k)
M = lambda mode, secs=4, **k: C(secs, set=dict(mode=mode, **k))
WALK = C(1.4, 60, v=1.935)
FOLK = dict(idle=C(6), walk=WALK, wave=M('wave', 3), sit=M('sit', 6), work=M('work', 4), dance=M('dance', 3.7), hug=M('hug', 5), scared=M('scared', 3))
HER = dict(idle=C(12, spring=1, fidget=1, warm=30 * 20), walk=C(1.4, 60, v=1.935, spring=1, warm=240), run=C(1.0, 90, v=4.4, spring=1, warm=300, set=dict(run=1)), wave=M('wave', 3), sit=M('sit', 6), work=M('work', 4),
           dance=M('dance', 3.7), hug=M('hug', 5), scared=M('scared', 3), lift=M('lift', 4), hold=M('hold', 4), push=M('push', 3), play=M('play', 3), listen=M('listen', 4), chop=M('chop', 2), kite=M('kite', 6), sleep=M('sleep', 6), pump=M('pump', 2), roll=M('roll', 4))
for k, c in HER.items():
    c.setdefault('spring', 1)
TALK = dict(set=dict(talk=1, talkK=None, blinkK=None))


def beast(walk=1.2, talk=False, secs=8, **more):
    d = dict(idle=C(secs, set=dict(blinkK=None)))
    if walk:
        d['walk'] = C(2.5, 60, v=walk, set=dict(blinkK=None))
    if talk:
        d['talk'] = C(4, set=dict(talk=1, talkK=None, blinkK=None))
    d.update(more)
    return d


MOODS = [None, 'happy', 'happy2', 'sad', 'angry', 'surprised', 'scared', 'think', 'sleep']
# name in the Godot game -> where to find them and what they do
CAST = {
    # chapter 1
    'marina': dict(ch=1, at='vila', look='marina', clips=HER, face='folk', lamp=1), 'vovo': dict(ch=1, at='vila', id='vovo', clips=FOLK, face='folk'),
    'tito': dict(ch=1, at='vila', id='tito', clips=dict(FOLK, kite=M('kite', 6)), face='folk'), 'lia': dict(ch=1, at='vila', id='lia', clips=FOLK, face='folk'),
    'broa': dict(ch=1, at='vila', id='broa', clips=FOLK, face='folk'), 'prego': dict(ch=1, at='vila', id='prego', clips=FOLK, face='folk'),
    'cepilho': dict(ch=1, at='vila', id='cepilho', clips=FOLK, face='folk'), 'flor': dict(ch=1, at='vila', id='flor', clips=FOLK, face='folk'),
    'mochibu': dict(ch=1, at='vila', id='mochibu', clips=FOLK, face='pig'), 'mingau': dict(ch=1, at='vila', fn='PPL.cat', clips=dict(idle=C(8), walk=C(2, 60, v=1.6), scared=M('scared', 3), sleep=M('sleep', 6), stand=M('stand', 6)), face='cat'),
    'hen': dict(ch=1, at='vila', id='hen0', clips=beast(1.0, flee=C(1.2, 60, v=2.4, each=1, set=dict(flee=1e9)))), 'dog': dict(ch=1, at='vila', id='biscoito', clips=dict(sleep=M('sleep', 6), idle=M('awake', 6), roll=M('roll', 2.4, modeT=1e9))),
    'sparrow': dict(ch=1, at='vila', id='pardal0', clips=dict(idle=C(1), walk=C(1, 60, v=1.0), fly=C(1, 60, set=dict(z=1.0)))),
    'fox': dict(ch=1, at='bosque', id='raposo', clips=beast(0, True, sly=M('sly', 6))), 'tortoise': dict(ch=1, at='bosque', id='tartaruga', clips=dict(sleep=M('sleep', 8), idle=M('idle', 8), swim=C(5, set=dict(mode='idle', swim=1)), talk=C(4, set=dict(mode='idle', talk=1)))),
    'frog': dict(ch=1, at='bosque', id='sapo0', clips=dict(idle=C(6), sing=C(3, set=dict(sing=1.0)))), 'hedgehog': dict(ch=1, at='bosque', id='ourico', clips=beast(.8)),
    'anzol': dict(ch=1, at='praia', id='anzol', clips=FOLK, face='folk'), 'mare': dict(ch=1, at='praia', id='mare', clips=FOLK, face='folk'), 'crab': dict(ch=1, at='praia', id='siri0', clips=beast(1.0)),
    'bat': dict(ch=1, at='tunel', id='morcego0', clips=dict(idle=C(1), fly=C(1, 60, set=dict(fly=1)))), 'zeca': dict(ch=1, at='colina', id='zeca', clips=FOLK, face='folk'), 'goat': dict(ch=1, at='colina', id='cabra0', clips=beast(1.0)),
    'sopro': dict(ch=1, at='colina', id='sopro', clips=beast(0, True)),
    # chapter 2
    'marina2': dict(ch=2, at='cratera', look='marina2', clips=HER, face='folk'), 'bolinha': dict(ch=2, at='cratera', id='bolinha', clips=beast(0, True)),
    'parafuso': dict(ch=2, at='feira', id='parafuso', clips=beast(1.2, True, work=M('work', 4))), 'grave': dict(ch=2, at='feira', id='grave', clips=beast(0, True, play=C(4, set=dict(bass=1)))), 'tumtum': dict(ch=2, at='feira', id='tumtum', clips=beast(0, True)),
    'quitute': dict(ch=2, at='feira', id='quitute', clips=beast(0, True)), 'tuti': dict(ch=2, at='feira', id='tuti', clips=dict(FOLK, kite=M('kite', 6)), face='folk'), 'lili': dict(ch=2, at='feira', id='lili', clips=FOLK, face='folk'),
    'vodisco': dict(ch=2, at='feira', id='vodisco', clips=FOLK, face='folk'), 'bebe': dict(ch=2, at='jardim', id='bebe', clips=beast(0, True)), 'pernalta': dict(ch=2, at='jardim', id='pernalta', clips=beast(1.6, True)),
    'duna': dict(ch=2, at='deserto', id='duna', clips=FOLK, face='folk'), 'beetle': dict(ch=2, at='deserto', id='besouro0', clips=beast(.9)), 'lux': dict(ch=2, at='piramide', id='lux', clips=beast(0, True)), 'volt': dict(ch=2, at='piramide', id='volt', clips=beast(0, True)),
    # chapter 3
    'marina3': dict(ch=3, at='dauphine', look='marina3', clips=HER, face='folk'), 'marina4': dict(ch=3, at='dauphine', look='marina4', clips=HER, face='folk'),
    'basset': dict(ch=3, at='dauphine', id='baguete', clips=beast(1.0, True)), 'pigeon': dict(ch=3, at='dauphine', id='pombo0', clips=beast(.8, fly=C(1, 60, set=dict(z=1.0)))),
    'filomena': dict(ch=3, at='torres', id='filomena', clips=dict(idle=M('idle', 8), sleep=M('sleep', 8), talk=C(4, set=dict(mode='idle', talk=1)))),
    'cuigno': dict(ch=3, at='bagatelle', id='cuigno', clips=beast(1.0, True)), 'pavao': dict(ch=3, at='bagatelle', id='pavao', clips=beast(.8, fan=C(6, set=dict(fan=1.0)))),
}
# chapter 4: summer in Bahia. She swims, she drums, she learns the sway of capoeira
HER4 = {k: HER[k] for k in ('idle', 'walk', 'run', 'wave', 'sit', 'dance', 'hug', 'scared', 'lift', 'hold', 'push', 'play', 'listen')}
HER4.update(drum=M('drum', 2), ginga=M('ginga', 3), work=HER['work'])
for k, c in HER4.items():
    c.setdefault('spring', 1)
SWIM = {k: HER[k] for k in ('idle', 'walk', 'run', 'wave', 'lift', 'dance', 'hug', 'scared')}
SWIM.update(swim=M('swim', 2.6, spring=1), float=M('float', 3, spring=1))
CAST.update(marina5=dict(ch=4, at='barra', look='marina5', clips=HER4, face='folk'), marina6=dict(ch=4, at='porto', look='marina6', clips=SWIM, face='folk'), marina7=dict(ch=4, at='pelourinho', look='marina7', clips=HER4, face='folk'),
            mico=dict(ch=4, at='barra', id='mico', clips=beast(0, True)), caramelo=dict(ch=4, at='pelourinho', id='caramelo', clips=beast(1.6, True)), bemtevi=dict(ch=4, at='dunas', id='bemtevi', clips=beast(0, True, sing=M('sing', 5), fly=C(1, 60, set=dict(z=1.0)))),
            pingo=dict(ch=4, at='porto', id='tartaruga', clips=beast(0, True, swim=M('swim', 4))), golfinho=dict(ch=4, at='raia', id='golfinho', clips=dict(idle=C(3.4))))
FOLK4 = {k: FOLK[k] for k in ('idle', 'walk', 'wave', 'work', 'dance', 'hug', 'scared')}
DRUM = dict(FOLK4, drum=M('drum', 2))
GINGA = dict(FOLK4, ginga=M('ginga', 3))
for n, at, c in [('otto', 'barra', dict(FOLK4, photo=M('photo', 4))), ('dani', 'barra', FOLK4), ('nono', 'barra', FOLK4), ('zefa', 'mercado', FOLK4), ('bento', 'mercado', FOLK4), ('valdir', 'mercado', FOLK4), ('juca', 'mercado', FOLK4), ('jacira', 'pelourinho', FOLK4),
                 ('tiao', 'pelourinho', DRUM), ('nina', 'pelourinho', DRUM), ('dudu', 'pelourinho', DRUM), ('caco', 'pelourinho', DRUM), ('andorinha', 'pelourinho', dict(FOLK4, play=M('play', 3))), ('grilo', 'pelourinho', GINGA), ('pitanga', 'pelourinho', GINGA),
                 ('nara', 'porto', FOLK4), ('iara', 'porto', dict(FOLK4, swim=M('swim', 2.6), float=M('float', 3), lift=M('lift', 4))), ('kaue', 'porto', dict(FOLK4, swim=M('swim', 2.6), float=M('float', 3), lift=M('lift', 4))), ('rosa4', 'aeroporto', FOLK4), ('bia', 'mercado', dict(idle=FOLK['idle'], walk=WALK, wave=FOLK['wave'])), ('raul', 'mercado', dict(idle=FOLK['idle'], walk=WALK, wave=FOLK['wave']))]:
    CAST[n] = dict(ch=4, at=at, look=n, clips=c, face='folk')
# chapter 5: at home, in the street, at school. A trio, five friends, a baby who cries, laughs and crawls; and the kitten dressed for a party
HER5 = {k: HER[k] for k in ('idle', 'walk', 'run', 'wave', 'sit', 'work', 'dance', 'hug', 'scared', 'lift', 'hold', 'push', 'play', 'listen')}
CAST.update(marina8=dict(ch=5, at='casa', look='marina8', clips=HER5, face='folk'), marina9=dict(ch=5, at='casa', look='marina9', clips={k: HER5[k] for k in ('idle', 'walk', 'run', 'wave', 'hug', 'scared', 'lift', 'hold', 'dance')}, face='folk'),
            marina10=dict(ch=5, at='casa', look='marina10', clips=dict({k: HER5[k] for k in ('idle', 'walk', 'run', 'wave', 'hug', 'scared', 'lift', 'hold', 'dance', 'listen')}, sopra=M('sopra', 3, spring=1)), face='folk'),
            pombo5=dict(ch=5, at='praca', id='pombo5', clips=dict(idle=C(4, set=dict(blinkK=None)), livre=M('livre', 4), dance=M('dance', 2), talk=C(4, set=dict(talk=1, talkK=None, blinkK=None)))),
            tereza=dict(ch=5, at='casa', id='tereza', clips=dict(idle=C(8, set=dict(blinkK=None)), walk=C(2.5, 60, v=.55, set=dict(blinkK=None)), cry=M('cry', 2.4), laugh=M('laugh', 1.7), sleep=M('sleep', 6), talk=C(4, set=dict(talk=1, talkK=None, blinkK=None)))),
            safira=dict(ch=5, at='casa', fn='PPL.cat', clips=dict(idle=C(8, set=dict(laco='#ff5f7e')), walk=C(2, 60, v=1.6, set=dict(laco='#ff5f7e')), sleep=M('sleep', 6, laco='#ff5f7e'), stand=M('stand', 6, laco='#ff5f7e')), face='cat'))
FOLK5 = dict(FOLK4, chiu=M('chiu', 3))
KID5 = dict({k: FOLK5[k] for k in ('idle', 'walk', 'wave', 'dance', 'hug', 'chiu')}, lift=M('lift', 4))
for n, c in [('dade', dict(FOLK5, piano=M('piano', 4), hold=M('hold', 4))), ('lise', dict(FOLK5, hold=M('hold', 4))), ('basilio', dict(FOLK5, sit=FOLK['sit'])), ('cida', FOLK5), ('nestor', FOLK5), ('milton', FOLK5), ('luisa', FOLK5),
             ('lola', dict(FOLK5, solo=M('solo', 3))), ('dodo', dict(FOLK5, baixo=M('baixo', 3))), ('nico', dict(FOLK5, drum=M('drum', 2))), ('bel', KID5), ('alice', KID5), ('cecilia', KID5), ('yumi', KID5), ('dora', KID5)]:
    CAST[n] = dict(ch=5, at='casa', look=n, clips=c, face='folk')
for n, at in [('celeste', 'sotao'), ('celestinha', 'sotao'), ('santos0', 'sotao'), ('danca1', 'sotao'), ('danca2', 'sotao'), ('danca3', 'sotao'), ('margot', 'dauphine'), ('gaspard', 'dauphine'), ('anatole', 'dauphine'), ('aristides', 'dauphine'), ('dama1', 'dauphine'), ('senhor1', 'dauphine'),
              ('odette', 'cais'), ('maurice', 'cais'), ('loire', 'cais'), ('jeanne', 'cais'), ('senhor2', 'cais'), ('dama2', 'cais'), ('violeta', 'notredame'), ('anselmo', 'notredame'), ('guarda', 'notredame'), ('felix', 'marte'), ('hipolito', 'marte'), ('lulu', 'marte'), ('pipo', 'marte'),
              ('berta', 'montmartre'), ('claude', 'montmartre'), ('mimi', 'montmartre'), ('santos', 'bagatelle'), ('chapin', 'bagatelle')]:
    CAST[n] = dict(ch=3, at=at, look=n, clips=dict(FOLK, play=M('play', 3)) if n == 'claude' else FOLK, face='folk')
# those that are all light and air, or have only one thing to do: plain moving things, one for each state
SPIRITS = {'luminho': (1, 'bosque', 'lum0', dict(idle={})), 'duck': (1, 'bosque', 'pato3', dict(idle={})), 'owl': (1, 'bosque', 'coruja', dict(idle={}, peek=dict(peek=1e9))), 'cart': (1, 'tunel', 'trolinho', dict(idle={})),
           'slug': (2, 'cratera', 'lesma0', dict(idle={})), 'jelly': (2, 'cratera', 'jelly0', dict(idle={})), 'bus': (2, 'feira', 'onibus', dict(idle={})), 'bubble': (2, 'feira', 'bolha0', dict(idle={})), 'calmo': (2, 'jardim', 'calmo', dict(idle={}, talk=dict(talk=1))), 'firefly': (2, 'piramide', 'vaga0', dict(idle={}))}


def rig(S, names, name, spec, log=True):
    who = {k: spec[k] for k in ('look', 'id', 'fn') if k in spec}
    base = dict(who, set=dict(lamp=5) if spec.get('lamp') else {})
    frames, cut = [], {}
    for cn, c in spec['clips'].items():
        clip = {k: c[k] for k in ('set', 'v', 'warm', 'n', 'fps', 'spring', 'fidget') if k in c}
        fr, sp = unfilm(S.js('a=>BK.filmActor(...a)', [base, clip, LK]), un)
        fr = [f[(f[:, 1] < 10) | (f[:, 1] >= 40)] for f in fr] if spec.get('face') else fr
        cut[cn] = (len(frames), len(frames) + len(fr), c['fps'], c['longest'])
        frames += fr
    master, where = follow(frames, names, True)
    X, on = gather(frames, where)
    keep = on.any(0)
    X, on = X[:, keep], on[:, keep]
    sec = np.floor(X[:, :, 1] / 10).max(0).astype(int)
    X[:, :, 1] %= 10
    A, ref, grow, worst = tracks(S.shapes, X, on)
    own, B, c, r = bones(S.shapes, X, A, ref, .003)
    nb = len(B)
    film = movers.Film()
    clips = {}
    mids = np.array([np.mean(c[own == b], 0) for b in range(nb)])
    rads = np.array([max(np.linalg.norm(c[k] - mids[b]) + r[k] for k in np.where(own == b)[0]) for b in range(nb)])
    box = []
    for cn, (a, z, fps, longest) in cut.items():
        T = B[:, a:z].transpose(1, 0, 2, 3).reshape(z - a, nb * 3, 4)     # moments, bones*3, 4
        h = []
        for b in range(nb):
            q = np.c_[np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]]) * max(rads[b], .03) + mids[b], np.ones(4)]
            h.append(q)
        h = np.array(h)
        see = lambda T: np.einsum('fbij,bkj->fbki', T.reshape(len(T), nb, 3, 4), h).reshape(len(T), -1)
        T2, secs, hold, err = _loop(T, see(T), fps, longest, .0016, nb)
        if hold:                      # a body never jumps: glide anyway, melting the end into the beginning
            pass
        T2 = thin(T2, secs, False, see, .0032 if cn in ('idle', 'sit', 'sleep', 'stand', 'hold', 'listen', 'lift', 'roll') else .011)
        clips[cn] = [film.add(T2.reshape(-1, 4)), len(T2), round(len(T2) / secs, 4), round(err, 4), spec['clips'][cn].get('v', 0)]
        w = see(T2).reshape(len(T2), nb, 4, 3)
        box.append(w.min((0, 1, 2)) - .1); box.append(w.max((0, 1, 2)) + .1)
    surf = {0: movers.Surface(), 1: movers.Surface()}

    def lay(row, bone, slot):
        v, n, l, two, I = solid(S.shapes[int(row[0])], row)
        m = len(v)
        col = np.tile(np.sqrt(np.clip(row[14:17], 0, 1)), (m, 1))
        if two.any():
            col[two] = np.sqrt(np.clip(row[18:21], 0, 1))
        surf[int(row[1] > .5)].add(V=v, N=n, C=np.c_[col, np.full(m, np.clip(row[22], 0, 1))], U=np.tile([bone, slot], (m, 1)), U2=np.zeros((m, 2)),
                                   K0=np.c_[np.full(m, min(row[17] / 2, 1)), np.full(m, row[24] / 15), np.full(m, row[25]), np.zeros(m)], K1=np.zeros((m, 4)), K2=np.c_[l, np.zeros(m)], I=I)
    for p in range(X.shape[1]):
        lay(X[ref[p], p], own[p], 5 * 16 + 1 if sec[p] == 5 else 0)
    face = {}
    if spec.get('face'):
        # the face, mood by mood, on the head of the very first moment
        head = own[np.where(sec == 4)[0][0]]
        idle = spec['clips']['idle']
        clip0 = {k: idle[k] for k in ('v', 'warm', 'fps', 'spring', 'fidget') if k in idle}
        T0 = np.eye(4); T0[:3] = B[head][0]
        T0i = np.linalg.inv(T0)
        asks = [('mood', m, dict(mood=m)) for m in (MOODS if spec['face'] == 'folk' else [None, 'scared'] if spec['face'] == 'cat' else [None])]
        asks += [('blink', 1, dict(blinkK=1))] + [('talk', i + 1, dict(talkK=t)) for i, t in enumerate((.35, .65, 1.))]
        kinds = {1: [], 2: [], 3: []}
        table = {}
        for what, val, st in asks:
            q = unfilm(S.js('a=>BK.filmActor(...a)', [base, dict(clip0, n=1, set=dict(idle.get('set', {}), **st)), LK]), un)[0][0]
            got = {}
            for s in (1, 2, 3):
                rows = q[np.floor(q[:, 1] / 10) == s].copy()
                rows[:, 1] %= 10
                for i, old in enumerate(kinds[s]):
                    if old.shape == rows.shape and np.abs(old - rows).max(initial=0) < 2e-3:
                        got[s] = i
                        break
                else:
                    got[s] = len(kinds[s]); kinds[s].append(rows)
            table['%s:%s' % (what, val)] = [got[1], got[2], got[3]]
        for s, L in kinds.items():
            for i, rows in enumerate(L):
                for row in rows:
                    row = row.astype(np.float64)
                    m = np.eye(4); m[:3] = row[2:14].reshape(3, 4)
                    row[2:14] = (T0i @ m)[:3].ravel()
                    lay(row, head, s * 16 + i)
        face = table
        face['head'] = (T0i @ np.append(np.mean(c[sec == 4], 0), 1))[:3].round(4).tolist()
    pic, high = film.picture()
    m = dict(surfaces=[(('rig', 'rig_glass')[k], s) for k, s in surf.items() if s.n], film=pic, high=high, lo=np.min(box, 0), hi=np.max(box, 0), origin=np.zeros(3))
    if log:
        print('%-10s parts %3d bones %2d verts %6d film %4d KB  stretch %.3f  %s' % (name, X.shape[1], nb, sum(s.n for s in surf.values()), high * 4, worst, ' '.join('%s:%d@%.1f%s' % (k, v[1], v[2], '!' if v[3] > .03 else '') for k, v in clips.items())))
    return m, dict(name=name, bones=nb, clips=clips, face=face)


def main(page, only):
    S = Studio(page)
    names = [family(s['key']) for s in S.shapes]
    now = None
    for name, spec in CAST.items():
        if only and name not in only:
            continue
        if now != (spec['ch'], spec['at']):
            now = (spec['ch'], spec['at']); S.state(spec['ch'], {'intro': 1}); S.go(spec['at'])
        pack = Pack()
        m, info = rig(S, names, name, spec)
        pack.save('actor_' + name, movers.store(pack, m, dict(info, kind='rig')))
    for name, (ch, at, ident, states) in SPIRITS.items():
        if only and name not in only:
            continue
        if now != (ch, at):
            now = (ch, at); S.state(ch, {'intro': 1}); S.go(at)
        pack = Pack(); L = []
        for sn, st in states.items():
            fr, sp = unfilm(S.js('a=>BK.filmActor(...a)', [dict(id=ident), dict(n=720, fps=30, set=dict(st, blinkK=None, talkK=None)), LK]), un)
            rest, m, stat = movers.model(S, names, fr, sp, [0, 0, 0], 30, keep_still=True)
            L.append(movers.store(pack, m, dict(name=sn)))
            print('%-10s %-6s %s' % (name, sn, stat))
        pack.save('actor_' + name, dict(kind='spirit', name=name, states=L))
    if S.errs:
        print('ERRORS', S.errs[:5])
    S.close()


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
