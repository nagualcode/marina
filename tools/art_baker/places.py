"""Bakes the still art, the ground, the water, the light and the walking grid of every place."""
import sys, time
import numpy as np
from studio import Studio, Pack, un
import still, props, movers

PLACES = {1: ['vila', 'bosque', 'praia', 'tunel', 'colina'],
          2: ['cratera', 'feira', 'jardim', 'deserto', 'piramide'],
          3: ['sotao', 'dauphine', 'cais', 'notredame', 'torres', 'marte', 'montmartre', 'bagatelle'],
          4: ['barra', 'mercado', 'pelourinho', 'porto', 'raia', 'dunas', 'aeroporto'],
          5: ['casa', 'quarto', 'rua', 'farmacia', 'praca', 'escola']}
# what the story can change in the still drawings of a place
STILL_FLAGS = {'vila': ['final'], 'bosque': ['tronco_cortado', 'final'], 'praia': ['final'], 'colina': ['final'], 'bagatelle': ['aurora'], 'pelourinho': ['festa'], 'escola': ['surpresa5']}
LIGHT_FLAGS = {'feira': ['groove'], 'piramide': ['festa', 'portao', 'tele'], 'cratera': ['tele'], 'deserto': ['cilindro_saiu', 'rosto_acordado']}
# still things that leave when the story takes them: place, kind, where -> when they are there
GONE = {'praia': [('shell', (13.4, 13.6), '!has_concha')]}
LOG = False
LK = 1.7   # how finely the shapes are cut: 1.3 is the best the web version allows itself


def segments(t):
    """The tape cut back into the things that were drawn."""
    out, a = [], 0
    for name, i, b in t['seg']:
        out.append(((name, i), t['p'][a:b], [l for l in t['l'] if a <= l['n'] < b or (l['n'] == b and False)], t['s'][(t['s'][:, 0] >= a) & (t['s'][:, 0] < b)]))
        a = b
    return out


def words(t):
    return [dict(t=l['t'], h=l['h'], r=l['r'], m=l['m'], c=l['c'], em=l['em'], gl=l['gl'], a=l['a'], img=l['img']) for l in t['l']]


def wide(shape, r):
    """How round things are: the radius that the facets have to follow, before the matrix sizes it."""
    k = shape['kind']
    a = np.abs(r).max(0)
    return float([1.0, a[3], max(a[1], a[2]), max(a[0], a[1]), a[0] + a[1]][min(k, 4)]) if k else 1.0


def put(pack, S, rec, cond, out):
    for g, c, o, lo, hi in still.batches(S.shapes, rec):
        big = float(np.linalg.norm(rec[o][:, 2:14].reshape(-1, 3, 4)[:, :, :3], axis=1).max())
        r = rec[o][:, 18:22]
        out.append(dict(shape=S.shapes[g]['key'], cls=c, n=len(o), size=max(.004, big * wide(S.shapes[g], r)), buf=pack.add(still.encode(rec[o])), lo=lo.tolist(), hi=hi.tolist(), when=cond))


def bake(S, ch, key):
    pack = Pack()
    S.state(ch, {'intro': 1})
    S.go(key)
    info = S.js('BK.info()')
    t0 = S.tape(S.js('k=>BK.still(k)', LK))
    base = segments(t0)
    draws = []
    vary = {}
    for f in STILL_FLAGS.get(key, []):
        S.state(ch, {'intro': 1, f: 1})
        S.go(key)
        s2 = segments(S.tape(S.js('k=>BK.still(k)', LK)))
        l2 = S.js('BK.light()')
        info.setdefault('lights', {})[f] = l2
        assert len(s2) == len(base), (key, f, len(s2), len(base))
        for i, (a, b) in enumerate(zip(base, s2)):
            assert a[0] == b[0]
            if a[1].shape != b[1].shape or not np.allclose(a[1], b[1], atol=1e-5):
                vary.setdefault(i, []).append((f, b))
    S.state(ch, {'intro': 1})
    S.go(key)
    info['lights'] = dict({'': S.js('BK.light()')}, **info.get('lights', {}))
    gone = {}
    for kind, at, cond in GONE.get(key, []):
        nr = [q['i'] for q in info['props'] if q['t'] == kind and abs(q['x'] - at[0]) + abs(q['y'] - at[1]) < .1][0]
        gone[[s[0] for s in base].index(('prop', nr))] = cond
    same = np.concatenate([s[1] for i, s in enumerate(base) if i not in vary and i not in gone] or [np.zeros((0, 26), np.float32)])
    for i, cond in gone.items():
        put(pack, S, base[i][1], cond, draws)
    put(pack, S, same, '', draws)
    for i, L in vary.items():
        fl = [f for f, _ in L]
        put(pack, S, base[i][1], '!' + '&!'.join(fl), draws)
        for f, b in L:
            put(pack, S, b[1], f, draws)
    rests, models = props.bake(S, info, key, LK, LOG)
    for c, rows in rests:
        put(pack, S, rows, c, draws)
    info['models'] = []
    seen = {}
    for name, c, m in models:
        k = seen[(name, c)] = seen.get((name, c), -1) + 1
        info['models'].append(movers.store(pack, m, dict(name=name, when=c, nr=k)))
    S.go(key)
    S.js('()=>{ __G.G.t=3; __G.G.dt=.016; }')
    info['draws'] = draws
    info['words'] = words(t0)
    info['sprites'] = pack.add(t0['s'].astype(np.float32)) if len(t0['s']) else None
    for f in LIGHT_FLAGS.get(key, []):
        S.state(ch, {'intro': 1, f: 1})
        S.go(key)
        info['lights'][f] = S.js('BK.light()')
        info['lights'][f]['film'] = S.js('BK.lampFilm(32,8)')
    if key in LIGHT_FLAGS:
        S.state(ch, {'intro': 1})
        S.go(key)
    info['grid'] = S.js('BK.grid()')
    info['grid']['ok'] = pack.add(un(info['grid']['ok'], np.uint8))
    if key == 'vila':
        S.state(ch, {'intro': 1, 'ponte_ok': 1}); S.go(key)
    h = S.js('BK.heights(4)')
    if key == 'vila':
        S.state(ch, {'intro': 1}); S.go(key)
    info['heights'] = dict(h, z=pack.add(un(h['z']))) if h else None
    L = S.js('BK.land()')
    land = {k: L[k] for k in ('cnt', 'nx', 'ny', 'x0', 'y0', 'x1', 'y1', 'dep', 'sea', 'flow', 'br', 'U')}
    land['v'] = pack.add(un(L['v'])); land['i'] = pack.add(un(L['i'], np.uint32))
    land['w'] = pack.add(un(L['w'])); land['iw'] = pack.add(un(L['iw'], np.uint32))
    for k in ('u0', 'u1', 'u2'):
        land[k] = pack.add(un(L[k], np.uint8))
    info['land'] = land
    size = pack.save('place_' + key, info)
    nv = {s['key']: len(s['P']) for s in S.shapes}
    print('%-10s shapes %5d models %2d batches %3d verts %7d words %2d ground %5d tris  file %d KB %s' % (
        key, len(t0['p']), len(info['models']), len(draws), sum(d['n'] * nv[d['shape']] for d in draws), len(t0['l']), land['i']['n'] // 3, size // 1024, 'vary %s' % {base[i][0][1]: [f for f, _ in L] for i, L in vary.items()} if vary else ''))


def shapes(S):
    pack = Pack()
    L = []
    for s in S.shapes:
        L.append(dict(key=s['key'], kind=s['kind'], low=S.shapes[s['low']]['key'] if s['low'] >= 0 else '',
                      P=pack.add(s['P'].astype(np.float32)), N=pack.add(s['N'].astype(np.float32)), I=pack.add(s['I'])))
    n = S.js('BK.noise()')
    pack.save('shapes', dict(shapes=L, det=pack.add(un(n['det'], np.uint8)), cel=pack.add(un(n['cel'], np.uint8))))
    print('shapes', len(L), 'verts', sum(len(s['P']) for s in S.shapes))


if __name__ == '__main__':
    S = Studio(sys.argv[1])
    only = [a for a in sys.argv[2:] if a[0] != '-']
    LOG = '-v' in sys.argv
    shapes(S)
    for ch, L in PLACES.items():
        for k in L:
            if not only or k in only:
                bake(S, ch, k)
    if S.errs:
        print('ERRORS', S.errs[:5])
    S.close()
