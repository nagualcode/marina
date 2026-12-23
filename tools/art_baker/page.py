"""Builds the "studio" page: the HTML game with a tape recorder inside its 3D engine.

Every drawing of the game goes through R3's pen. The recorder writes down each soft shape the pen lays down
(which mould, where, how big, which colour and material) instead of sending it to the graphics card, so that
the very same code that draws the HTML version also makes the art of the Godot version.
"""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))


def patched(html):
    def sub(a, b, n=1):
        nonlocal html
        assert html.count(a) == n, (html.count(a), a[:90])
        html = html.replace(a, b)

    # 1) the tape: k, glass, 12 of the matrix, rgb, light of its own, 4 of the size, shine, sway, pattern, see-through
    sub("function put(k,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,m10,m11,a,b,c,d){ const q=out.bin(k)",
        "function put(k,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,m10,m11,a,b,c,d){ if(TP){ TP.push(k,TG+10*SEC,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,m10,m11,cr,cg,cb,em,a,b,c,d,glo,sw,pat,al); return; } const q=out.bin(k)")
    sub("  let out=new Tray();", "  let out=new Tray(), TP=null, TG=0, TS=null, TL=null, SEC=0;")
    sub("spr(kind,x,y,z,w,h,c,a,o){ const q=out.sp",
        "spr(kind,x,y,z,w,h,c,a,o){ if(TP){ const k=c?col(c):Z3; TS.push(TP.length/26,T[0]*x+T[1]*y+T[2]*z+T[3],T[4]*x+T[5]*y+T[6]*z+T[7],T[8]*x+T[9]*y+T[10]*z+T[11],kind,w*kS,(h==null?w:h)*kS,o&&o.rot||0,o&&o.k||0,k[0],k[1],k[2],a==null?1:a); return pen; } const q=out.sp")
    sub("label(t,x,y,z,h,c,o){ const L=label(t,o)",
        "label(t,x,y,z,h,c,o){ if(TP){ const q=col(c||'#5b3b44'), L=label(t,o); let img=null; if(o&&o.draw){ const e=document.createElement('canvas'); e.width=Math.ceil(o.w); e.height=Math.ceil(o.h); o.draw(e.getContext('2d'),e.width,e.height); img=e.toDataURL('image/png'); } TL.push({n:TP.length/26,t:String(t),h,r:L.w/L.h,m:[T[0],T[1],T[2],T[0]*x+T[1]*y+T[2]*z+T[3],T[4],T[5],T[6],T[4]*x+T[5]*y+T[6]*z+T[7],T[8],T[9],T[10],T[8]*x+T[9]*y+T[10]*z+T[11]],c:[q[0],q[1],q[2]],em:o&&o.em||0,gl:o&&o.gl!=null?o.gl:.3,a:o&&o.a!=null?o.a:1,px:o&&o.px||44,img}); return pen; } const L=label(t,o)")
    sub("const glass=fn=>{ const o=out;", "const glass=fn=>{ if(TP){ const g=TG; TG=1; fn(pen); TG=g; return; } const o=out;")
    # 2) the studio's own doors into the engine
    sub("  const api={init,coarse,",
        "  // fn draws; lk says how finely the shapes are cut (1.3 is the finest the game uses in its places)\n"
        "  function tape(fn,lk){ const o0=out, k0=LK, l0=LKr; TP=[]; TS=[]; TL=[]; TG=0; SEC=0; LK=lk||1.3; pen.reset(); try{ fn(pen); } finally { LK=k0; LKr=l0; pen.reset(); out=o0; } const r={p:TP,s:TS,l:TL}; TP=TS=TL=null; return r; }\n"
        "  const tapeAt=()=>TP?TP.length/26:0;\n"
        "  const api={tape,tapeAt,sec:n=>{ SEC=n; },GEO,KEY,VAR,LOW,need,detail,cells,init,coarse,")
    sub("  return {build,shadow,scatter,get F(){ return F; }", "  return {build,shadow,scatter,get U(){ return U; },get cnt(){ return {nFull,nTop,nW,nSea}; },get F(){ return F; }")
    sub("  return {reset,draw,quality(q){ Q=q|0; }};", "  return {get S(){ return S; },reset,draw,quality(q){ Q=q|0; }};")
    sub("window.__G={G,A,", "window.__G={shade,mix,PROP2,ART3,STAGE,LUX,luxFor,trailFor,buildGrid,camDist,sPlay,ent,setFace,TITLE,AMB,ITEM,G,A,")
    sub("STAGE.open(Object.assign({fn:(p,g)=>o.draw(p,g,st)},o.stage));", "STAGE.open(Object.assign({fn:(p,g)=>o.draw(p,g,st),rc:{o,st}},o.stage));")
    sub("const SET={ vila(p){", "const SET=window.MAPSET={ vila(p){")
    # 3) faces: eyes, brows and mouths are written down apart, so that any mood goes with any pose
    #    1 eyes, 2 brows, 3 mouth, 4 the cheeks (they tell where the head is), 5 the lantern
    sub("for(const s of [-1,1]){ p.push().rz(s*ey).ry(-eyeZ);", "for(const s of [-1,1]){ R3.sec(1); p.push().rz(s*ey).ry(-eyeZ);")
    sub("      // brows\n      if(L.brows||m){", "      R3.sec(2);\n      if(L.brows||m){")
    sub("p.push().rz(s*.68).ry(.27).c(mix(L.skin,L.cheek||'#ff8f86',.62),.25).sph(.949,0,0,.075,.17,.115).pop(); }", "R3.sec(4); p.push().rz(s*.68).ry(.27).c(mix(L.skin,L.cheek||'#ff8f86',.62),.25).sph(.949,0,0,.075,.17,.115).pop(); R3.sec(0); }")
    sub("    const mz=-.4, tk=o.talk||0;", "    R3.sec(3); const mz=-.4, tk=o.talk||0;")
    sub("    if(L.glasses){ p.c('#5a4636',.8);", "    R3.sec(0); if(L.glasses){ p.c('#5a4636',.8);")
    sub("{ const q=onFace(0,-.42,1.02); p.c('#7a2430',.5);", "{ R3.sec(3); const q=onFace(0,-.42,1.02); p.c('#7a2430',.5);")
    sub("else p.push().ry(.42).sph(1.0,0,0,.05,.13,.03+.09*tk).pop(); }", "else p.push().ry(.42).sph(1.0,0,0,.05,.13,.03+.09*tk).pop(); R3.sec(0); }")
    sub("P.blink=bl<.1||P.sleep; P.talk=e.talk>0?max(0,sin(t*24))*.9+.1:0;", "P.blink=e.blinkK!=null?e.blinkK:(bl<.1||P.sleep); P.talk=e.talkK!=null?e.talkK:e.talk>0?max(0,sin(t*24))*.9+.1:0;")
    sub("if(e.lamp) lantern(p,e,G);", "if(e.lamp){ R3.sec(5); lantern(p,e,G); R3.sec(0); }")
    # the kitten
    sub("const bl=((t*.8+(e.seed||0))%3.2)<.1||sl||o.mood==='happy2', md=o.mood; for(const s of [-1,1]){ p.push().rz(s*.4);", "const bl=e.blinkK!=null?e.blinkK:((t*.8+(e.seed||0))%3.2)<.1||sl||o.mood==='happy2', md=o.mood||e.mood; for(const s of [-1,1]){ R3.sec(1); p.push().rz(s*.4);")
    sub("p.pop(); p.push().rz(s*.72).ry(.26).c('#ffc4c8',.25)", "p.pop(); R3.sec(4); p.push().rz(s*.72).ry(.26).c('#ffc4c8',.25)")
    sub("p.c('#e6dcd8',.3); for(const h of [-.06,.06])", "R3.sec(0); p.c('#e6dcd8',.3); for(const h of [-.06,.06])")
    sub("const tk=o.talk||(e.talk>0?max(0,sin(t*24)):0); if(tk>.15||e.mode==='meow'&&sin(t*3)>.2) p.c('#9a3a48',.6).push().ry(.44).sph(.98,0,0,.05,.1,.05+.08*(tk||.8)).pop();", "const tk=e.talkK!=null?e.talkK:o.talk||(e.talk>0?max(0,sin(t*24)):0); R3.sec(3); if(tk>.15||e.mode==='meow'&&sin(t*3)>.2) p.c('#9a3a48',.6).push().ry(.44).sph(.98,0,0,.05,.1,.05+.08*(tk||.8)).pop(); R3.sec(0);")
    # the piglet
    sub("p.push().rz(s*.42); if(o.blink) p.c('#3a2a2a',.4)", "R3.sec(1); p.push().rz(s*.42); if(o.blink) p.c('#3a2a2a',.4)")
    sub("p.pop(); p.push().rz(s*.78).ry(.2).c('#ff8fa6',.25).sph(.99,0,0,.06,.17,.11).pop(); }", "p.pop(); R3.sec(4); p.push().rz(s*.78).ry(.2).c('#ff8fa6',.25).sph(.99,0,0,.06,.17,.11).pop(); R3.sec(0); }")
    sub("const tk=o.talk||0; p.c('#8a3a48',.5).push().ry(.62).sph(1.0,0,0,.05,.12,.03+.08*tk).pop(); }", "const tk=o.talk||0; R3.sec(3); p.c('#8a3a48',.5).push().ry(.62).sph(1.0,0,0,.05,.12,.03+.08*tk).pop(); R3.sec(0); }")
    return html


def main(src, dst):
    html = open(src, encoding='utf8').read()
    html = patched(html)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    open(dst, 'w', encoding='utf8').write(html)
    print('studio page', len(html))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
