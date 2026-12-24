// ===== FX — little effects, solid ones: footprints, round puffs of dust, stars, leaves, splashes, hearts, notes; and speech bubbles =====
const FX=(()=>{
  const OUT='#5a2f3a', FNT='"M PLUS Rounded 1c",sans-serif', R=Math.random, sin=Math.sin, cos=Math.cos, PI=Math.PI;
  let G=null; const add=f=>{ if(!G) G=window.__G&&window.__G.G; if(!G) return f; f.t=0; f.zb=G.liftAt?G.liftAt(f.x,f.y):0; if(G.fx.length<260) G.fx.push(f); return f; };
  const ring=(x,y,ok)=>add({k:'ring',x,y,life:.55,ok});
  const spark=(x,y,z)=>{ for(let k=0;k<6;k++){ const a=k/6*TAU; add({k:'star',x,y,z,vx:cos(a)*.6,vy:sin(a)*.6,vz:.4,life:.5,col:k%2?'#ffd23f':'#fffdf8'}); } };
  const burst=(x,y,z,n,col,sp,life)=>{ for(let k=0;k<n;k++){ const a=R()*TAU, s=(sp||1)*(.4+R()*.6); add({k:'star',x,y,z,vx:cos(a)*s,vy:sin(a)*s,vz:.6+R()*.8,life:(life||.7)*(.7+R()*.5),col:Array.isArray(col)?col[k%col.length]:col}); } };
  const puff=(x,y,z,n,col,o)=>{ o=o||{}; for(let k=0;k<n;k++){ const a=R()*TAU, s=(o.sp||.5)*(.5+R()*.7); add({k:'puff',x,y,z,vx:cos(a)*s,vy:sin(a)*s,vz:(o.up||.4)*(.6+R()*.6),r:(o.r||3.6)*(.7+R()*.6),life:(o.life||.7)*(.8+R()*.4),col:col||'#ffffff'}); } };
  const chips=(x,y,z,n,col)=>{ for(let k=0;k<n;k++) add({k:'chip',x,y,z,vx:(R()-.5)*1.6,vy:(R()-.5)*1.6,vz:1.4+R()*1.6,life:.8,col:col||'#e6c89a',rot:R()*6}); };
  const leaves=(x,y,z,n,col)=>{ for(let k=0;k<n;k++) add({k:'leaf',x:x+(R()-.5)*1.4,y:y+(R()-.5)*1.4,z:z+R(),vx:(R()-.3)*.4,vy:(R()-.5)*.3,vz:0,life:2+R(),col:col||(A.G&&A.G.S&&A.G.S.city?['#ee9434','#ffc04c','#c8642a','#e8cf62']:['#5fc44f','#86dc5f','#3f9c3c'])[k%(A.G&&A.G.S&&A.G.S.city?4:3)],ph:R()*6}); };
  const splash=(x,y,big)=>{ for(let k=0;k<3;k++) add({k:'ripple',x,y,life:1,t0:k*.15}); for(let k=0;k<(big?18:10);k++) add({k:'drop',x,y,z:-.2,vx:(R()-.5)*1.4,vy:(R()-.5)*1.4,vz:1.6+R()*1.6,life:1.2}); };
  const heart=(x,y,z)=>add({k:'heart',x,y,z,life:1.1});
  const note=(x,y,z,col)=>{ for(let k=0;k<2;k++) add({k:'note',x,y,z,dx:(k-.5)*10,life:1.2,t0:k*.18,col:col||'#3f7fbf'}); };
  const wind=(x,y,n)=>{ for(let k=0;k<(n||1);k++) add({k:'wind',x:x+(R()-.5)*6,y:y+(R()-.5)*6,z:.6+R()*2,life:1.2+R()*.6,len:.7+R()*.7}); };
  // a discreet glint on something that can be used, when she has been standing still for a while
  const glint=(x,y,z,col,big)=>add({k:'glint',x,y,z,life:1.5,col:col||'#fff6d0',s:big?1.25:1});
  function update(dt){ G=G||window.__G&&window.__G.G; if(!G) return; const M=G.M;
    // her steps: prints in the sand, little puffs on earth paths
    if(M&&M.moving&&G.S&&!M.hidden){ const ch=TERR.grid(G.S.L).at(Math.floor(M.x),Math.floor(M.y)); M._st=(M._st||0)+dt*(M.run?1.6:1); if(M._st>.27){ M._st=0; M._ft=!M._ft; if(ch==='s') add({k:'print',x:M.x+M.face[1]*(M._ft?.08:-.08),y:M.y-M.face[0]*(M._ft?.08:-.08),life:7}); if(ch==='d'||ch==='r'||M.run) add({k:'puff',x:M.x-M.face[0]*.2,y:M.y-M.face[1]*.2,z:.05,vx:0,vy:0,vz:.25,r:2.4,life:.45,col:'#fffaf0'}); } }
    let fw=0; for(let i=0;i<G.fx.length;i++){ const f=G.fx[i]; f.t+=dt; if(f.t<f.life+(f.t0||0)) G.fx[fw++]=f; } G.fx.length=fw;
    let bw=0; for(let i=0;i<G.bubbles.length;i++){ const b=G.bubbles[i]; b.t+=dt; if(b.t<b.dur) G.bubbles[bw++]=b; } G.bubbles.length=bw; }
  function draw(p,G0){ G=G0; const Q=PI/4; p.pat(9); for(const f of G.fx){ const tt=f.t-(f.t0||0), u=tt/f.life; if(u<0) continue; const zb=f.zb||0, z0=(f.z||0)*ZK+zb;
      switch(f.k){
        case 'ring': p.spr(3,f.x,f.y,.02+zb,.12+u*.34,null,f.ok?'#fffdf0':'#ff8a8a',(1-u)*.95,{k:.72}); if(f.ok) p.spr(5,f.x,f.y,.021+zb,.3*(1-u*.5),null,'#fff3c0',(1-u)*.35); break;
        case 'print': p.spr(0,f.x,f.y,.012+zb,.075,.055,'#7a5a2a',Math.min(1,(1-u)*2)*.55); break;
        case 'ripple': p.spr(3,f.x,f.y,-.128,.1+u*.62,null,'#ffffff',(1-u)*.85,{k:.86}); break;
        case 'star': { const s=.085*(1-u)*(u<.12?u/.12:1); p.push().at(f.x+f.vx*tt,f.y+f.vy*tt,z0+f.vz*tt*ZK).rz(Q).ry(1.0).rz(tt*5+f.vx*9).c(f.col,.7,.45).geo('star5',0,0,-s*.3,s,s,s*.6).pop(); break; }
        case 'puff': { const e=1-(1-u)*(1-u), r=f.r/45*(.7+u*.6)*Math.min(1,(1-u)*2.2); p.c(f.col,.15,.12).sph(f.x+f.vx*e,f.y+f.vy*e,z0+f.vz*e*1.4*ZK,r); break; }
        case 'chip': { const z=z0+(f.vz*tt-5.5*tt*tt)*ZK; if(z<zb) break; p.push().at(f.x+f.vx*tt,f.y+f.vy*tt,z).rz(f.rot).rx(tt*14).c(f.col,.4).box(0,0,-.015,.1,.05,.03,.008).pop(); break; }
        case 'leaf': { const z=Math.max(.02,z0-tt*.42), s=.085*Math.min(1,(1-u)*3); p.push().at(f.x+f.vx*tt+sin(tt*3+f.ph)*.15,f.y+f.vy*tt,z).rz(tt*1.4+f.ph).rx(z>.03?sin(tt*4+f.ph)*.8:0).c(f.col,.4).geo('leaf',0,0,0,s,s,.016).pop(); break; }
        case 'drop': { const z=z0+(f.vz*tt-4.9*tt*tt)*ZK; if(z<-.16) break; p.c('#dff6ff',.95,.2).sph(f.x+f.vx*tt,f.y+f.vy*tt,z,.038,.038,.05); break; }
        case 'heart': { const s=(.6+sin(Math.min(1,u*5)*PI/2)*.6)*.13*Math.min(1,(1-u)*4); p.push().at(f.x,f.y,z0+u*.55).rz(Q+sin(u*9)*.25).basis(0,-1,0,0,0,1,1,0,0).c('#ff5f7e',.85,.15).geo('heart',0,0,-s*.35,s,s,s*.7).pop(); break; }
        case 'note': { const s=Math.min(1,u*6)*Math.min(1,(1-u)*4)*1.1; p.push().at(f.x,f.y,z0+u*.75).rz(-Q).at(f.dx/45+sin(u*7+f.dx)*.05,0,0).sc(s).c(f.col,.75,.2).push().rx(0).sph(-.03,0,0,.055,.035,.042).pop().cap(.02,0,.01,.02,0,.2,.012).cap(.02,0,.2,.1,0,.155,.018,.01).pop(); break; }
        case 'wind': { const W=G.S&&G.S.wind?G.S.wind.low:[1,0], l=Math.hypot(W[0],W[1])||1, a=sin(u*PI), x=f.x+W[0]*tt*3, y=f.y+W[1]*tt*3; let q=null; p.c('#ffffff',.2,.35); for(let i=0;i<=6;i++){ const v=i/6, c=[x-W[0]/l*f.len*v,y-W[1]/l*f.len*v,z0+sin(tt*3+v*4)*.07]; if(q) p.lod(-1).cap(...q,...c,.018*a*(1-v*.9),.018*a*(1-Math.min(1,v+.16)*.9)); q=c; } p.lod(0); break; }
        case 'glint': { const a=sin(Math.min(1,u*1.15)*PI), s=(.15+.1*a)*f.s; if(a>0) p.spr(4,f.x,f.y,f.z+zb,s,null,f.col,a*.95,{rot:u*.7}).glow(f.x,f.y,f.z+zb,.17*f.s,f.col,a*.3); break; } } } p.pat(0); }
  // ---------- speech bubbles over heads (in screen pixels) ----------
  function bubble(c,X,Y,text,a){ c.save(); c.globalAlpha=a; c.font='800 13.5px '+FNT; const U=G.lay.u||1, lines=wrap(c,text,168), w=Math.max(...lines.map(l=>c.measureText(l).width))+22, h=lines.length*17+12, W=G.lay.vw; const x=Math.round(Math.max(X-(X-8)/U,Math.min(X+(W-8-X)/U-w,X-w/2))), y=Math.max(Y-(Y-8)/U,Math.round(Y-h-10)), k=(.9+.1*a)*U; c.translate(X,Y); c.scale(k,k); c.translate(-X,-Y);
    c.shadowColor='rgba(50,30,40,.28)'; c.shadowBlur=10; c.shadowOffsetY=3; c.fillStyle='#fffdf8'; c.beginPath(); rrect(c,x,y,w,h,13); c.moveTo(X-7,y+h-1); c.lineTo(X,y+h+8); c.lineTo(X+6,y+h-1); c.closePath(); c.fill(); c.shadowColor='transparent'; c.fillStyle='#5b3b44'; c.textAlign='center'; c.textBaseline='top'; lines.forEach((l,i)=>c.fillText(l,x+w/2,y+7+i*17)); c.restore(); }
  const wrap=I18N.wrap;
  function screen(c,G0){ G=G0; for(const b of G.bubbles){ const e=b.ent; if(!e||e.hidden&&!e.barkHidden) continue; const h=e.bh||(e.look&&PPL.LOOKS[e.look]&&PPL.LOOKS[e.look].size==='kid'?2.05:2.45); const q=window.__G.toScr(e.x,e.y,(e.z||0)+h); const a=Math.min(1,b.t*6,(b.dur-b.t)*4); bubble(c,q[0],q[1],b.text,Math.max(0,a)); } }
  const bark=(ent,text,dur)=>{ if(!G) G=window.__G&&window.__G.G; if(!G||!ent) return; G.bubbles=G.bubbles.filter(b=>b.ent!==ent); G.bubbles.push({ent,text:T_(text),t:0,dur:dur||2.4}); };
  return {update,draw,screen,ring,spark,burst,puff,chips,leaves,splash,heart,note,wind,glint,bark,add,wrap};
})();
