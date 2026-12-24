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
    # chapter 4: what the story puts here and there
    'fitas3': "p.c('#8a5a36',.4).cyl(0,0,-.05,.055,.045,1.05,.012).c('#ffcf4a',.7).sph(0,0,1.02,.055); ['#ff5f7e','#ffd23f','#4fc3e8'].forEach((c,k)=>{ const w=Math.sin(t*(Math.PI*2)/3.25+k*1.3)*.1; p.c(c,.45).tor(0,0,.62+k*.13,.058,.026); for(const s of [-1,1]){ const a=.5+s*.42+k*.3; p.cap(Math.cos(a)*.06,Math.sin(a)*.06,.62+k*.13,Math.cos(a)*(.16+w*.4),Math.sin(a)*.16,.42+k*.12,.024,.02).cap(Math.cos(a)*(.16+w*.4),Math.sin(a)*.16,.42+k*.12,Math.cos(a)*(.18+w),Math.sin(a)*(.2+w*.6),.2+k*.11,.02,.012); } });",
    'fitas1': "p.c('#8a5a36',.4).cyl(0,0,-.05,.055,.045,1.05,.012).c('#ffcf4a',.7).sph(0,0,1.02,.055); { const w=Math.sin(t*(Math.PI*2)/3.25)*.1; p.c('#7fd05a',.45).tor(0,0,.75,.058,.026); for(const s of [-1,1]){ const a=.8+s*.42; p.cap(Math.cos(a)*.06,Math.sin(a)*.06,.75,Math.cos(a)*(.16+w*.4),Math.sin(a)*.16,.54,.024,.02).cap(Math.cos(a)*(.16+w*.4),Math.sin(a)*.16,.54,Math.cos(a)*(.18+w),Math.sin(a)*(.2+w*.6),.31,.02,.012); } }",
    'torto': "w.BAHIA.coqueiro(p,4,1.05,{a:Math.PI*.75,lean:1.55,m:11});",
    'reto': "w.BAHIA.coqueiro(p,7,1.05,{a:0,lean:.02});",
    'rede': "p.c('#e9dcc0',.4).lod(-1); for(let k=0;k<7;k++){ const a=k*.9; p.cap(-.34,-.3+k*.1,.02+.05*(k%2),.34,-.3+k*.1,.02+.05*((k+1)%2),.014); p.cap(-.3+k*.1,-.34,.04,-.3+k*.1,.34,.04,.014); } p.lod(0).c('#ff7f5a',.5); for(let k=0;k<5;k++) p.sph(-.32+k*.16,-.36,.05,.045);",
    'estrela': "p.push().at(0,0,.0).rz(t*(Math.PI*2)/3.25).push().rx(Math.PI/2).c('#ffd23f',.95,.3).geo('star5',0,0,-.05,.2,.2,.1).pop().pop(); p.glow(0,0,.02,.36,'#ffe27a',.5);",
    'bolha': "p.c('#dff8ff',.95,.2); w.R3.glass(o=>o.c('#bfeefb',.98,.12).al(.4).sph(0,0,0,.24).al(1)); p.c('#ffffff',.6,.9).sph(-.08,.1,.1,.035);",
    'corrente': "p.lod(-1); for(let k=0;k<3;k++){ const u=(t/1.625+k/3)%1, y=(k-1)*.24; p.c('#eafcff',.7,.4).box(-.9+u*1.6,y,0,.62*Math.sin(u*Math.PI)+.04,.05,.02,.008); } p.lod(0);",
    'agua_viva': "const b=Math.sin(t*(Math.PI*2)/2.6)*.05; p.c('#ffb0dc',.9,.12).geo('dome',0,0,.02+b,.24,.24,.2+b).c('#ff8fc8',.7,.1).tor(0,0,.03+b,.225,.03); p.c('#ffffff',.7,.2); for(const s of [-1,1]) p.sph(.15,.15+s*.07,.12+b,.02,.02,.03); p.c('#2a1712',1); for(const s of [-1,1]) p.sph(.165,.165+s*.075,.11+b,.018,.018,.026);",
    'tronco': "const b=Math.sin(t*(Math.PI*2)/3.25)*.03; p.push().at(0,0,b).rx(b).c('#a57a54',.35).pat(2).push().at(-.5,0,0).ry(Math.PI/2).cyl(0,0,0,.15,.13,1.0,.03).pop().cap(.1,.05,.08,.2,.16,.3,.05,.03).pat(0).c('#e8cfa4',.4).push().at(.5,0,0).ry(Math.PI/2).cyl(0,0,-.005,.115,.115,.02,.004).pop().c('#7cc262',.35).pat(1).sph(-.22,0,.12,.14,.1,.05).pat(0).pop();",
    'jangada': "w.BAHIA.saveiro(p,t,{c:'#2f7fa8'});",
    'aviao': "w.BAHIA.aviao(p,{t:t,spin:20,gear:0});",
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
    for ch in (1, 2, 3, 4):
        S.state(ch, {'intro': 1})
        for k in S.js('Object.keys(__G.STORY.ITEMS)'):
            if not only or 'items' in only or 'item_' + k in only:
                thing('item_' + k, "ITEM.draw(p,'%s',t);" % k)
    for ch, L in PLACES.items():
        L = [k for k in L if not only or 'air' in only or 'air_' + k in only]
        if not L:
            continue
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
