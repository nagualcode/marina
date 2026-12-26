#!/usr/bin/env python3
"""What each thing in the picture costs, and what it gives: the same still moment, painted in many ways, in six places. It is from these numbers that the
ladders of PACE (html/fonte/game.js, SIZES) and of PaceManager (LADDER) take their order: whatever gives the least for its time is the first to go.

    python3 multiplicadores.py saida.json          about a quarter of an hour; needs playwright, Chrome, numpy and OpenCV, and html/index.html built

cost: how long a picture takes, against the one with everything (a graphics card made of processor: real ones agree on the order more than on the size).
difference: how far it is from the perfect one (more dots than the screen, brought down), in steps of Lab, as an eye at arm's length sees it."""
import os
PAGE = 'file://' + os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../html/index.html')
import sys, json, io, cv2, numpy as np
from playwright.sync_api import sync_playwright
PL=[(1,'vila'),(1,'bosque'),(2,'cratera'),(3,'montmartre'),(4,'pelourinho'),(5,'rua')]
VW,VH=720,460
ALL=dict(ms=4,fancy=1,care=1,ao=1,fine=2.4,sh=[2048,1024])
CF={'ref':dict(ALL,k=3,ms=4),'tudo':dict(ALL,k=2)}
for k in (2.5,1.7,1.4,1.15,1,.85,.7): CF['tudo k%g'%k]=dict(ALL,k=k)
CF['tudo ms8']=dict(ALL,k=2,ms=8)
CF['sem contato']=dict(ALL,k=2,ao=0); CF['sem moldes']=dict(ALL,k=2,fine=1); CF['sem mapas']=dict(ALL,k=2,sh=[1536,768]); CF['sem brinquedo']=dict(ALL,k=2,care=0,ao=0)
B=dict(ms=4,fancy=1,care=0,ao=0,fine=1,sh=[1536,768])
for k in (2,1.7,1.4,1.15,1,.85,.7): CF['base k%g'%k]=dict(B,k=k)
CF['base ms2']=dict(B,k=2,ms=2); CF['base k1 ms2']=dict(B,k=1,ms=2); CF['base sem lente larga']=dict(B,k=2,fancy=0); CF['base mapas pequenos']=dict(B,k=2,sh=[1024,512])
out={}
with sync_playwright() as p:
    b=p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--no-sandbox','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader'])
    for ch,place in PL:
        c=b.new_context(viewport={'width':VW,'height':VH},device_scale_factor=2,locale='pt-BR'); q=c.new_page(); q.on('pageerror',lambda e:print('ERRO',str(e)[:300])); q.add_init_script('window.__noq=1; { const R=window.requestAnimationFrame.bind(window); window.requestAnimationFrame=f=>window.__ice?(window.__cb=f,0):R(f); }'); q.set_default_timeout(180000)
        q.goto(PAGE); q.wait_for_function('window.__L&&__L.on&&__G.ready3')
        q.evaluate('n=>{ __L.close(); __G.G.newGame(n); }',ch); q.wait_for_timeout(1200)
        for t in range(140):
            if not q.evaluate('__G.G.busy'): break
            q.keyboard.press('Enter'); q.wait_for_timeout(100)
        q.evaluate('p=>{ for(const k of ["intro","nave","acordou"]) __G.SAVE.F[k]=1; __G.enter(p,"mapa"); }',place); q.wait_for_timeout(2500)
        for t in range(60):
            if not q.evaluate('__G.G.busy'): break
            q.keyboard.press('Enter'); q.wait_for_timeout(100)
        q.evaluate('()=>{ document.body.classList.remove("keys"); document.getElementById("hud").style.display="none"; __G.R3.size(400,256,400,256,{ms:2,care:1,ao:1,fine:1,sh:[2048,1024],fancy:1}); }')
        q.wait_for_function('()=>{ const P=__G.R3.painters, n=P.filter(k=>k.endsWith("+:true")).length; return P.includes("ao:true")&&P.includes("aob:true")&&!P.some(k=>/\\+:undefined/.test(k))&&n>5; }',timeout=170000)
        q.evaluate('()=>{ window.__ice=1; }'); q.wait_for_function('!!window.__cb'); q.evaluate('()=>{ window.__now=performance.now()+50; }')
        res={}; ref=None
        for name,o in CF.items():
            k=o['k']; w,h=round(VW*k),round(VH*k); o=dict(o,w=w,h=h,up=max(1,2/k))
            r=q.evaluate('''o=>{ const R=__G.R3, gl=R.gl, px=new Uint8Array(4), step=()=>{ const f=window.__cb; f(window.__now); }, end=()=>gl.readPixels(0,0,1,1,gl.RGBA,gl.UNSIGNED_BYTE,px); const c=Math.min(o.w,%d), d=Math.min(o.h,%d); R.size(c,d,o.w,o.h,o); __G.G.stillDirty=1; step(); end(); step(); end(); const T=[]; for(let i=0;i<3;i++){ const t=performance.now(); step(); end(); T.push(performance.now()-t); } step(); return [Math.min(...T),R.stat.t|0,R.stat.d]; }'''%(VW*2,VH*2),o)
            q.wait_for_timeout(60); im=cv2.imdecode(np.frombuffer(q.locator('#gl').screenshot(type='png'),np.uint8),1); lab=cv2.cvtColor(cv2.GaussianBlur(im,(0,0),1).astype(np.float32)/255,cv2.COLOR_BGR2LAB)
            if ref is None: ref=lab
            d=np.sqrt(((lab-ref)**2).sum(2)); res[name]=dict(ms=r[0],tri=r[1],calls=r[2],err=float(d.mean()),p99=float(np.percentile(d,99)))
        out[place]=res; c.close(); print(place,'ok',flush=True); json.dump(out,open(sys.argv[1],'w'))
    b.close()
names=[n for n in next(iter(out.values()))]
for n in names: print('%-24s cost %.2f   difference %.2f'%(n,np.mean([out[p][n]['ms']/out[p]['tudo']['ms'] for p in out]),np.mean([out[p][n]['err'] for p in out])))
