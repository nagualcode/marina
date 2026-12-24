// The studio's assistant: runs inside the page and hands the art over, piece by piece.
window.BK=(()=>{
  const g=()=>window.__G, G=()=>g().G, R=()=>g().R3;
  const b64=t=>{ const u=new Uint8Array(t.buffer,t.byteOffset,t.byteLength); let s=''; for(let i=0;i<u.length;i+=32768) s+=String.fromCharCode.apply(null,u.subarray(i,i+32768)); return btoa(s); };
  const f32=a=>b64(a instanceof Float32Array?a:new Float32Array(a));
  const tapeOut=t=>({n:t.p.length/26,p:f32(t.p),s:f32(t.s),l:t.l});
  // every mould of the workshop
  function shapes(){ const r=R(), out=[]; r.GEO.forEach((g0,k)=>{ const m=g0.P&&g0.N?g0:g0.mk(); out.push({key:g0.key,kind:g0.kind,low:r.LOW[k]==null?-1:r.LOW[k],P:f32(m.P),N:f32(m.N),I:b64(new Uint32Array(m.I))}); }); return out; }
  function noise(){ const r=R(), D=r.detail(), C=r.cells(D); return {det:b64(D),cel:b64(C)}; }
  // a clean page of the story: chapter, flags, bag
  async function state(ch,F,inv){ const w=g(); w.G.noSave=1; if(window.shut) await shut(); w.G.mini=null; w.G.stage=null; w.G.newGame(ch); w.UI.cardClose&&w.UI.cardClose(); await sl(30); const S=w.SAVE; S.F={intro:1}; S.inv={}; S.eggs={}; Object.assign(S.F,F||{}); Object.assign(S.inv,inv||{}); w.G.busy=0; w.G.pending=null; w.G.shipHidden=0; w.G.fruitHidden=0; w.G.boatHidden=0; w.G.carHidden=0; w.G.aeroHidden=0; w.A.cinema&&w.A.cinema(0); }
  function go(key,entry,o){ const w=g(); w.enter(key,entry||'mapa',o||{noWalkIn:1}); w.G.busy=0; return w.G.S; }
  // ---------- the still part of the place she is in, thing by thing ----------
  function still(lk){ const w=g(), H=w.G, s=H.S, seg=[], r=R(), mark=(name,i)=>seg.push([name,i==null?-1:i,r.tapeAt()]); const t=r.tape(p=>{ w.LAND.scatter(p,s); mark('scatter'); w.PROP.extras(p,s); mark('extras'); H.props.forEach((o,i)=>{ if(o.S){ p.reset(); o.S(p,H); mark('prop',i); } }); if(s.under3){ p.reset(); s.under3(p,H); mark('under'); } },lk); return Object.assign(tapeOut(t),{seg}); }
  const plain=v=>{ if(v==null||typeof v==='number'||typeof v==='string'||typeof v==='boolean') return v; if(Array.isArray(v)) return v.map(plain); if(typeof v==='object'){ const o={}; for(const k in v){ const q=v[k]; if(typeof q!=='function') o[k]=plain(q); } return o; } return null; };
  function info(){ const w=g(), H=w.G, s=H.S; return {key:H.key,W:s.W,H:s.H,id:s.id,name:s.name,biome:s.biome,music:s.music,cave:!!s.cave,space:!!s.space,sky:!!s.sky,flat:!!s.flat,city:!!s.city,night:!!s.night,fly:!!s.fly,wind:s.wind||null,wz:s.wz||null,still:s.still||0,
    exits:plain(s.exits),entries:plain(s.entries),bounds:plain(H.bounds),trails:H.trails.map(t=>({ax:t.ax,ay:t.ay,b0:t.b0,c:t.c,w:t.w,to:t.x.to})),
    props:H.props.map((o,i)=>({i,t:o.t,id:o.id||null,at:plain(o.at),x:o.x,y:o.y,r:o.r||0,key:o.key,S:!!o.S,D:!!o.D,lamps:plain(o.lamps||[]),lampsIf:!!o.lampsIf,lampsNow:!!o.lampsNow,fp:plain(o.fp||null),blocks:plain(o.blocks||null),walks:plain(o.walks||null),dyn:!!o.dynBlocks,deck:!!o.deck,lift:o.lift||0})),
    ents:H.ents.map(e=>({id:e.id||null,look:e.look||null,x:e.x,y:e.y,z:e.z||0,face:plain(e.face),mode:e.mode,mood:e.mood||null,talk:!!e.talk,hidden:!!e.hidden,draw:e.draw?String(e.draw.name||'fn'):null,hz:e.hz||0,flat:!!e.flat})),
    hots:H.hots.map(h=>({id:h.id||null,ent:h.ent?h.ent.id:null,at:plain(h.at||null),r:h.r||0,hz:h.hz||0,exit:h.exit?h.exit.to:null,stand:plain(h.stand||null),on:h.when?!!h.when():true}))}; }
  // where she can walk, without the people; and what each flag of the story changes there (cell*2 + 1 if it opens)
  function grid(){ const w=g(), H=w.G, E=H.ents, F=w.SAVE.F, more={}; H.ents=[]; const L=asks(()=>w.buildGrid()).filter(f=>f!=='intro'); w.buildGrid(); const q=H.grid, base=q.ok.slice(); for(const f of L){ const old=F[f]; F[f]=f==='bau'?2:1; w.buildGrid(); const d=[]; H.grid.ok.forEach((v,i)=>{ if(v!==base[i]) d.push(i*2+v); }); if(old===undefined) delete F[f]; else F[f]=old; if(d.length) more[f]=d; } H.ents=E; w.buildGrid(); return {R:q.R,W:q.W,H:q.H,ok:b64(base),more}; }
  // how high one stands on bridges, stairs and terraces: r looks to a tile
  function heights(r){ const H=G(); if(!H.decks.length) return null; const W=H.S.W*r+1, N=H.S.H*r+1, a=new Float32Array(W*N); for(let j=0;j<N;j++) for(let i=0;i<W;i++) for(const o of H.decks){ const q=o.deck(i/r,j/r); if(q){ a[j*W+i]=q[0]; break; } } return {R:r,W,H:N,z:f32(a)}; }
  // lamps that change with the music: a few moments of a short loop
  function lampFilm(n,fps){ const H=G(), out=[]; for(let i=0;i<n;i++){ H.t=20+i/fps; H.dt=1/fps; out.push(light().lamps); } return out; }
  // ---------- the ground, the rivers, the sea ----------
  function land(){ const L=g().LAND, F=L.F, U=L.U, c=L.cnt, u={}; for(const k in U) u[k]=typeof U[k]==='number'?U[k]:Array.from(U[k]); return {v:f32(F.data.v),i:b64(new Uint32Array(F.data.i)),w:f32(F.data.w),iw:b64(new Uint32Array(F.data.iw)),cnt:c,nx:F.nx,ny:F.ny,x0:F.x0,y0:F.y0,x1:F.x1,y1:F.y1,dep:F.dep,sea:F.seaZ,flow:Array.from(F.flow),br:F.br,u0:b64(F.u0),u1:b64(F.u1),u2:b64(F.u2),U:u}; }
  // the light of the hour, the haze, the wind and every lamp that is on
  function light(){ const w=g(), H=w.G, r=R(), s=H.S, L0=H.M.hidden; w.luxFor(); const E=r.env, tod=w.STORY.tod(H.key), k=tod.lux?tod.lux:tod.night?(w.LUX[H.key+'_n']?H.key+'_n':'noite'):w.LUX[H.key]?H.key:'day', q=w.LUX[k]; const lamps=[]; if(tod.night||s.cave||s.space) for(const o of H.props){ const Ls=o.lampsNow?o.lampsNow(H):(o.lamps||[]).concat(o.lampsIf?o.lampsIf():[]); for(const z of Ls){ const c=r.col(z[3]), m=z[5]||1; lamps.push([z[0],z[1],z[2],z[4],c[0]*m,c[1]*m,c[2]*m]); } } for(const z of H.lights||[]){ const rr=typeof z.r==='function'?z.r(H):z.r; if(rr>0){ const c=r.col(z.col||'#ffd890'), m=rr/30*(z.k||1); lamps.push([z.x(),z.y(),(z.z||1)*((z.z||1)*22/(32*Math.SQRT2*Math.sqrt(1-.625*.625))),4,c[0]*m,c[1]*m,c[2]*m]); } }
    return {name:k,night:!!tod.night,sun:q.sun,sunC:q.sunC,sky:q.sky,gnd:q.gnd,fogC:q.fogC,fog:q.fog,cloud:q.cloud,bloom:q.bloom,vig:q.vig,tint:q.tint||[1,1,1,0],wind:Array.from(E.wind),lamps}; }
  // ---------- moving things: one tape for each moment ----------
  function film(fn,ts,lk){ const r=R(), H=G(), P=[], S=[], L=[], np=[], ns=[]; let last=null; for(const t of ts){ H.dt=last==null?1/30:t-last; last=t; H.t=t; const q=r.tape(fn,lk); np.push(q.p.length/26); ns.push(q.s.length/13); for(const v of q.p) P.push(v); for(const v of q.s) S.push(v); L.push(q.l); } return {np,ns,p:f32(P),s:f32(S),l:L}; }
  const times=(t0,n,fps)=>{ const a=[]; for(let i=0;i<n;i++) a.push(t0+i/fps); return a; };
  // which flags of the story does a drawing look at?
  function asks(fn){ const A=g().A, F0=A.F, seen={}; A.F=new Proxy({},{get:(t,k)=>{ if(typeof k==='string') seen[k]=1; return F0[k]; },set:(t,k,v)=>{ F0[k]=v; return true; }}); try{ fn(); } finally { A.F=F0; } return Object.keys(seen); }
  const asksProp=i=>{ const H=G(), o=H.props[i]; return asks(()=>{ film(p=>o.D(p,H),[10,10.4,11.3,12.9],1); }); };
  // with: flags on for the while; does: a line of code about the thing (o) before it is filmed; each: another before every moment
  function filmProp(i,t0,n,fps,lk,on,does,each){ const w=g(), H=w.G, o=H.props[i], F=w.SAVE.F, old={}; for(const f of on||[]){ old[f]=F[f]; F[f]=f==='bau'?2:1; } if(does) new Function('o','G','A',does)(o,H,w.A); const step=each?new Function('o','G','A','MINI',each):null; try{ return film(p=>{ if(step) step(o,H,w.A,w.MINI); o.D(p,H); },times(t0,n,fps),lk); } finally { for(const f of on||[]){ if(old[f]===undefined) delete F[f]; else F[f]=old[f]; } } }
  // ---------- people and animals ----------
  // spec: {look} or {fn:'PPL.cat'} or {id} (someone who lives in the place she is in); set: how they are
  function actor(spec){ const w=g(), H=w.G, e={x:0,y:0,z:0,face:[1,0],yaw:0,ph:0,mode:'idle',seed:1,talk:0,run:0,view:'front',blinkK:0,talkK:0}; let draw=w.PPL.draw; if(spec.look) e.look=spec.look;
    if(spec.id){ const o=H.ents.find(q=>q.id===spec.id); if(!o) throw new Error('nobody here called '+spec.id); if(o.draw) draw=o.draw; for(const k in o) if(!(k in e)&&typeof o[k]!=='function'&&typeof o[k]!=='object') e[k]=o[k]; if(o.look) e.look=o.look; delete e.id; }
    if(spec.fn) draw=spec.fn.split('.').reduce((a,k)=>a[k],w); Object.assign(e,spec.set||{}); return {e,draw}; }
  // clip: {set, v: how fast they walk, warm: moments thrown away, n, fps, spring, fidget}
  function filmActor(spec,clip,lk){ const w=g(), H=w.G, {e,draw}=actor(spec); Object.assign(e,clip.set||{}); const fps=clip.fps||30, dt=1/fps, warm=clip.warm==null?60:clip.warm, n=clip.n, t0=20-warm*dt; if(clip.v) e.moving=true;
    const step=t=>{ H.t=t; H.dt=dt; if(clip.v){ e.ph+=clip.v*dt*(e.run?1.25:1.55); e.dist=(e.dist||0)+clip.v*dt; e.x+=clip.v*dt; } if(clip.spring) w.PPL.springs(e,dt,H,t===t0); if(clip.fidget) w.PPL.idle(e,dt,Object.assign(Object.create(H),{busy:0,mini:null})); };
    for(let i=0;i<warm;i++){ step(t0+i*dt); R().tape(p=>draw(p,e,H),1); } const ts=[]; for(let i=0;i<n;i++) ts.push(t0+(warm+i)*dt); let k=0; return film(p=>{ step(ts[k++]); draw(p,e,H); },ts,lk); }
  // what floats in the air of the place (the clouds apart: they only drift)
  function air(n,fps,lk){ const w=g(), H=w.G, A=w.AMB; A.reset(H); const C=A.S.cloud; A.S.cloud=[]; const M=H.M; H.M=null; try{ const r=film(p=>A.draw(p,H),times(10,n,fps),lk); r.clouds=C.map(c=>[c.x,c.y,c.z,c.s,c.ph]); return r; } finally { H.M=M; A.S.cloud=C; } }
  // any other thing: a line of code that draws it with the pen p at the time t
  function filmThing(code,n,fps,lk){ const w=g(), H=w.G, f=new Function('p','t','w','G','R3','ITEM','PROP3','PPL','ART3','with(w){ '+code+' }'.replace('with(w)','')); return film(p=>f(p,H.t,w,H,w.R3,w.ITEM,w.PROP3,w.PPL,w.ART3),times(10,n,fps),lk); }
  // ---------- the illustrated pages: what they draw in 3D, and the sky they paint behind ----------
  let pg=null;
  const blank=log=>new Proxy({},{get:(o,k)=>k==='createLinearGradient'||k==='createRadialGradient'?()=>({addColorStop:(a,c)=>{ if(log.sky.length<3) log.sky.push([a,String(c)]); }}):k==='measureText'?()=>({width:9}):k==='arc'?(x,y,r)=>{ log.arc++; }:k in o?o[k]:()=>{},set:(o,k,v)=>{ o[k]=v; return true; }});
  // code: a function (canvas, wide, high, t) that photographs a little set
  function filmPage(code,asp,n,fps,lk){ const w=g(), r=R(), keep=r.snap, log={sky:[],arc:0,o:null}, f=own&&own[code]||new Function('w','with(w){ return ('+code+'); }')(w), c=blank(log); let fn=null; r.snap=(x,dx,dy,dw,dh,q,o)=>{ fn=q; log.o=plain(o); return true; };
    try{ const out=film(p=>{ fn=null; f(c,asp,1,w.G.t); if(fn) fn(p,q=>r.glass(()=>q(p))); },times(10,n,fps),lk); return Object.assign(out,{sky:log.sky,stars:log.arc>8,o:log.o}); } finally { r.snap=keep; } }
  // how each one who speaks is framed for a portrait: dots to a unit, where the feet fall (in parts of the picture), the height of the eye, which way they are turned
  async function portraits(){ const w=g(), r=R(), keep=r.snap, out={}; for(const ch of [1,2,3,4]){ await state(ch,{},{}); const W0=w.STORY.WHO; for(const k in W0){ if(out[k]||!W0[k].port) continue; let q=null, a=null; const p=new Proxy({},{get:(_,n)=>n==='rz'?v=>{ if(a==null) a=v; return p; }:()=>p}); r.snap=(x,dx,dy,dw,dh,fn,o)=>{ q=o; try{ fn(p,f=>{}); }catch(e){} return true; }; const L=W0[k].look||k; try{ if(W0[k].port==='ppl') w.PPL.portrait({},1,1,L,{t:1}); else if(typeof W0[k].port==='function') W0[k].port({},1,1,{t:1}); else w.FAUNA.portrait({},1,1,W0[k].port,{t:1}); }catch(e){ out[k]=String(e); } r.snap=keep; if(q) out[k]=[q.s,q.x,q.y,q.el,a,String(W0[k].port).slice(0,12),L]; else out[k]=out[k]||String(W0[k].port).slice(0,80); } } return out; }
  // ---------- the sets of the challenges: opened for real, then filmed piece by piece ----------
  let set=null;
  async function openSet(code,wide){ const w=g(), STAGE=w.STAGE, keep=STAGE.open; set=null; w.G.busy=0; w.G.mini=null; w.G.stage=null; w.G.lay.vw=wide?900:390; w.G.lay.vh=wide?420:844; STAGE.open=o=>{ set=o; w.G.stage=o; return o; }; try{ const q=new Function('w','with(w){ return ('+code+'); }')(w); if(q&&q.catch) q.catch(()=>{}); await sl(60); } finally { STAGE.open=keep; } if(!set) return null; const v=k=>typeof set[k]==='function'?set[k](!wide):set[k]; const rc=set.rc; return {w:v('w'),h:v('h'),d:v('d')||0,mid:v('mid')||0,tilt:v('tilt')||0,lamp:set.lamp||0,day:set.day||0,veil:set.veil||null,n:rc?rc.o.n:0,pos:rc?[...Array(rc.o.n)].map((_,i)=>plain(rc.o.pos(i,rc.st))):null,col:rc?plain(rc.o.col):null}; }
  // the sets that only this version has (sets.js)
  let extra=null;
  const learn=src=>{ extra=new Function('w','with(w){ return ('+src+'); }')(g()); return Object.keys(extra); };
  let own=null;
  const learnPages=src=>{ own=Object.assign(own||{},new Function('w','with(w){ return ('+src+'); }')(Object.assign({TAU:Math.PI*2},g()))); return Object.keys(own); };
  function newSet(name){ const o=extra[name], w=g(), st={lit:Array(o.n).fill(-9),cnt:0,vis:0,round:0,seq:[],mode:'play',step:0,next:-1,ok:-9,bad:-9,t0:0,win:-9}; w.G.busy=0; w.G.mini=null; w.G.lay.vw=390; w.G.lay.vh=844; set=Object.assign({fn:(p,q)=>o.draw(p,q,st),rc:{o,st}},o.stage); const v=k=>set[k]||0; return {w:v('w'),h:v('h'),d:v('d'),mid:v('mid'),tilt:v('tilt'),lamp:v('lamp'),day:v('day'),veil:set.veil||null,n:o.n,pos:[...Array(o.n)].map((_,i)=>plain(o.pos(i))),col:plain(o.col)}; }
  function filmSet(lit,n,fps,lk){ const w=g(), H=w.G, S=set, st=S.rc&&S.rc.st, port=H.lay; return film(p=>{ if(st){ st.next=-1; st.lit.fill(-9); st.last=lit; st.cnt=0; st.vis=0; if(lit!=null&&lit>=0) st.lit[lit]=H.t-.14; } const sw=Math.sin(H.t*Math.PI*2/(26/30)); w.MINI.CH.forEach((q,i)=>{ q.v=0; q.a=i===lit?.3*sw:0; q.hit=i===lit?H.t-.14:-9; }); w.PROP3.BELL.forEach((q,i)=>{ q.v=0; q.a=i===lit?.42*sw:0; q.hit=i===lit?H.t-.14:-9; }); S.px=100; S.u=1; H.stage=S; S.fn(p,H); },times(10,n,fps),lk); }
  function closeSet(){ const w=g(); w.G.mini=null; w.G.stage=null; set=null; w.G.busy=0; }
  return {b64,f32,portraits,learnPages,learn,newSet,filmPage,openSet,filmSet,closeSet,tapeOut,heights,lampFilm,air,filmThing,actor,filmActor,film,times,filmProp,asksProp,asks,light,shapes,noise,state,go,still,info,grid,land,plain};
})();
