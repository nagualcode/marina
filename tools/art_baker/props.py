"""The moving things of a place, in every state the story can leave them in."""
import itertools
import numpy as np
from motion import family, unfilm, follow, gather
from studio import un
import movers

FPS, SECS, WARM = 30, 24, 75   # the first moments are thrown away: things are still settling
# states that are not flags of the story but something the thing itself remembers: name -> what to do to it
STATES = {'laranjeira': [('laranjas_colhidas', 'o.fruit.forEach(f=>f.off=true)')],
          'castelo': [('castelo1', 'o.lvl=1'), ('castelo2', 'o.lvl=2'), ('castelo3', 'o.lvl=3')]}
EACH = {'pontecorda': 'MINI.tick(G.dt,G)'}
# these stay in one piece, so that a script can shake or push them
WHOLE = {'laranjeira', 'castelo', 'pontecorda', 'alavanca', 'nave', 'portao', 'barco', 'aero', 'garrafa', 'bau', 'sinos'}
SKIP_FLAGS = {'intro'}


def variants(ident, flags):
    if ident in STATES:
        L = [n for n, _ in STATES[ident]]
        code = dict(STATES[ident])
        if len(L) == 1:
            return L, [((), None), ((L[0],), code[L[0]])]
        return L, [((), 'o.lvl=0')] + [(tuple(L[:k + 1]), code[L[k]]) for k in range(len(L))]
    L = flags
    out = [((), None)] + [((f,), None) for f in L]
    if len(L) == 2:
        out.append((tuple(L), None))
    elif len(L) > 2:
        out.append((tuple(L), None))
    return L, out


def condition(L, tried, there):
    """The shortest sentence about the flags that is true exactly in the states where the part was seen."""
    def ok(c):
        return all(holds(c, set(t)) == h for t, h in zip(tried, there))
    cand = ['']
    lit = [x for f in L for x in (f, '!' + f)]
    cand += lit
    cand += ['&'.join(c) for c in itertools.combinations(lit, 2)]
    cand += ['|'.join('!' + f for f in L), '|'.join(L)]
    cand += ['&'.join(c) for n in range(3, len(L) + 1) for c in itertools.combinations(lit, n)]
    cand += ['|'.join(c) for n in range(2, len(L)) for c in itertools.combinations(L, n)]
    for c in cand:
        if ok(c):
            return c
    raise ValueError((L, tried, there))


def holds(c, on):
    if not c:
        return True
    return any(all((x[1:] not in on) if x[0] == '!' else (x in on) for x in a.split('&')) for a in c.split('|'))


def sort_out(S, names, films, L, tried, ident, origin, keep_still, log=False, n=FPS * SECS):
    """films: (parts, lights) of the same thing in several states of the story. Tells apart what is always there from
    what comes and goes. -> [(condition, still rows)], [(name, condition, model)]"""
    rests, models = [], []
    # who is there in each state? parts are told apart by where they are at a few moments
    look = [0, 97, 251, 430, 611]
    parts = []      # [signature, [there in state 0, 1, ...], (state, column)]
    for v, (fr, _) in enumerate(films):
        master, where = follow(fr, names)
        if not master:
            films[v] = films[v] + (None, None)
            continue
        X, on = gather(fr, where)
        films[v] = films[v] + (X, on)
        for p in range(X.shape[1]):
            k = [f for f in range(0, n, 16) if on[f, p]]
            sig = np.r_[X[look, p][:, 2:23].ravel() * np.repeat(on[look, p], 21), on[look, p]]
            for q in parts:
                if q[0].shape == sig.shape and not q[1][v] and np.abs(q[0] - sig).max() < 6e-3 and names[int(films[q[2][0]][2][:, q[2][1], 0].max())] == names[int(X[:, p, 0].max())]:
                    q[1][v] = True
                    break
            else:
                there = [False] * len(tried); there[v] = True
                parts.append([sig, there, (v, p)])
    groups = {}
    for sig, there, src in parts:
        groups.setdefault(condition(L, tried, there), []).append(src)
    # the soft lights: all of a state together, or shared when they are the same
    lights = {}
    for v, q in enumerate(films):
        sp = q[1]
        if max(len(f) for f in sp) == 0:
            continue
        for c, (w, there) in lights.items():
            if len(films[w][1][0]) == len(sp[0]) and all(films[w][1][f].shape == sp[f].shape and np.abs(films[w][1][f][:, 1:] - sp[f][:, 1:]).max(initial=0) < 5e-3 for f in look):
                there[v] = True
                break
        else:
            there = [False] * len(tried); there[v] = True
            lights[v] = (v, there)
    lit = {}
    for v, there in lights.values():
        lit[condition(L, tried, there)] = v
    for c in sorted(set(groups) | set(lit)):
        src = groups.get(c, [])
        fr = [np.array([films[v][2][f, p] for v, p in src if films[v][3][f, p]]).reshape(-1, 26) for f in range(n)] if src else [np.zeros((0, 26))] * n
        sp = films[lit[c]][1] if c in lit else [np.zeros((0, 13))] * n
        rest, m, st = movers.model(S, names, fr, sp, origin, FPS, keep_still=keep_still)
        if len(rest):
            rests.append((c, rest))
        if m:
            models.append((ident, c, m))
        if log:
            print('   %-12s %-22s parts %3d still %3d bones %3d (hold %d) film %4d KB  verts %5d %s' % (ident, c or 'always', st['parts'], len(rest), st['bones'], st['hold'], (m['high'] * 4) if m else 0, sum(s.n for _, s in m['surfaces']) if m else 0, 'stretch %.3f' % st['stretch'] if st.get('stretch') else ''))
    return rests, models


def bake(S, info, key, LK, log=False):
    """-> [(condition, still rows)], [(name, condition, model)]"""
    names = [family(s['key']) for s in S.shapes]
    rests, models = [], []
    n = FPS * SECS
    for o in info['props']:
        if not o['D']:
            continue
        ident = o['id'] or o['t']
        flags = [f for f in S.js('i=>BK.asksProp(i)', o['i']) if f not in SKIP_FLAGS]
        L, V = variants(ident, flags)
        films = []
        for on, does in V:
            real = [f for f in on if ident not in STATES]
            r = S.js('a=>BK.filmProp(...a)', [o['i'], 10, n + WARM, FPS, LK, real, does, EACH.get(ident)])
            films.append(tuple(q[WARM:] for q in unfilm(r, un)))
            if r['l'][0]:
                info.setdefault('moving_words', []).append(dict(prop=ident, words=r['l'][0]))
        origin = [o['at'][0], o['at'][1], 0] if o.get('at') else [o['x'] or 0, o['y'] or 0, 0]
        r, m = sort_out(S, names, films, L, [v[0] for v in V], ident, origin, ident in WHOLE, log)
        rests += r
        models += m
    return rests, models
