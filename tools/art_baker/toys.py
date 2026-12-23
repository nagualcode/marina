"""Small things: what goes in the bag, the sign over a head, clouds, the suitcase; and what floats in the air of each place."""
import sys
import numpy as np
from studio import Studio, Pack, un
from motion import family, unfilm
import movers
from places import PLACES

LK = 2.2
TOYS = {
    'sinal': "p.glow(0,0,.02,.2,'#ffe27a',.55); p.push().rx(Math.PI/2).c('#ffd23f',.95,.22).geo('star5',0,0,-.028,.115,.115,.058).pop();",
    'nuvem': "p.c('#ffffff',.12,.16).lod(-1); for(const [a,b,d,r] of [[0,0,0,.62],[.62,-.3,-.06,.46],[-.6,.32,-.06,.48],[.18,-.12,.3,.4],[1.05,-.62,-.12,.3],[-1.05,.6,-.12,.3]]) p.sph(a,b,d,r,r,r*.78);",
    'nota': "p.c('#3f7fbf',.75,.2).sph(-.03,0,0,.055,.035,.042).cap(.02,0,.01,.02,0,.2,.012).cap(.02,0,.2,.1,0,.155,.018,.01);",
    'mala': "PROP3.suitcase(p);",
    'papagaio': "PPL.parrot(p,t);",
    'gaivota': "FAUNA.gull(p,0,0,0,0,t*5);",
    'baleia': "let D=null; ALIEN.spawn('deserto').forEach(e=>{ if(e.id==='baleia') D=e; }); D.up=1; D.draw(p,D,G);",
    # the little solid effects: white and one tile wide, coloured and sized by whoever throws them
    'fx_estrela': "p.pat(9).c('#ffffff',.7,.45).geo('star5',0,0,-.3,1,1,.6).pat(0);",
    'fx_bola': "p.lod(-1).pat(9).c('#ffffff',.15,.12).sph(0,0,0,1).pat(0).lod(0);",
    'fx_lasca': "p.c('#ffffff',.4).box(0,0,-.015,.1,.05,.03,.008);",
    'fx_folha': "p.c('#ffffff',.4).geo('leaf',0,0,0,1,1,.188);",
    'fx_gota': "p.c('#ffffff',.95,.2).sph(0,0,0,.038,.038,.05);",
    'fx_coracao': "p.push().basis(0,-1,0,0,0,1,1,0,0).c('#ffffff',.85,.15).geo('heart',0,0,-.35,1,1,.7).pop();",
    'fx_nota': "p.c('#ffffff',.75,.2).sph(-.03,0,0,.055,.035,.042).cap(.02,0,.01,.02,0,.2,.012).cap(.02,0,.2,.1,0,.155,.018,.01);",
    'fx_brisa': "p.lod(-1).c('#ffffff',.2,.35); let q=null; for(let i=0;i<=6;i++){ const v=i/6, c=[-v,0,Math.sin(v*4)*.07]; if(q) p.cap(...q,...c,.018*(1-v*.9),.018*(1-Math.min(1,v+.16)*.9)); q=c; } p.lod(0);",
    'coracao': "p.push().basis(0,-1,0,0,0,1,1,0,0).c('#ff5f7e',.85,.15).geo('heart',0,0,-.045,.13,.13,.09).pop();",
}


LIVING = {'baleia': (2, 'deserto')}


def main(page, only):
    S = Studio(page)
    names = [family(s['key']) for s in S.shapes]

    def thing(name, code, n=360, still=True):
        fr, sp = unfilm(S.js('a=>BK.filmThing(...a)', [code, n, 30, LK]), un)
        rest, m, st = movers.model(S, names, fr, sp, [0, 0, 0], 30, longest=6, keep_still=still)
        pack = Pack()
        pack.save('toy_' + name, movers.store(pack, m, dict(name=name)))
        print('%-16s %s verts %d' % (name, st, sum(s.n for _, s in m['surfaces'])))
    S.state(1, {'intro': 1})
    S.go('vila')
    if not only or 'toys' in only:
        for k, code in TOYS.items():
            if k in LIVING:
                S.state(LIVING[k][0], {'intro': 1})
                S.go(LIVING[k][1])
            thing(k, code)
            if k in LIVING:
                S.state(1, {'intro': 1})
                S.go('vila')
        for ch in (1, 2, 3) if 'items' in only or not only else ():
            S.state(ch, {'intro': 1})
            for k in S.js('Object.keys(__G.STORY.ITEMS)'):
                thing('item_' + k, "ITEM.draw(p,'%s',t);" % k)
    for ch, L in PLACES.items():
        if only and 'air' not in only:
            break
        S.state(ch, {'intro': 1})
        for key in L:
            S.go(key)
            r = S.js('a=>BK.air(...a)', [30 * 26, 30, 1.2])
            fr, sp = unfilm(r, un)
            pack = Pack()
            rest, m, st = movers.model(S, names, fr, sp, [0, 0, 0], 30, longest=12.5, keep_still=True, tol=.01)
            info = dict(clouds=r['clouds'], model=movers.store(pack, m, dict(name='ar')) if m else None)
            pack.save('air_' + key, info)
            print('air %-10s clouds %d %s film %d KB' % (key, len(r['clouds']), st, m['high'] * 4 if m else 0))
    if S.errs:
        print('ERRORS', S.errs[:4])
    S.close()


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
