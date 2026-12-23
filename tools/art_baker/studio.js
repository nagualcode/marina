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
  async function state(ch,F,inv){ const w=g(); w.G.noSave=1; if(window.shut) await shut(); w.G.mini=null; w.G.stage=null; w.G.newGame(ch); w.UI.cardClose&&w.UI.cardClose(); await sl(30); const S=w.SAVE; S.F={intro:1}; S.inv={}; S.eggs={}; Object.assign(S.F,F||{}); Object.assign(S.inv,inv||{}); w.G.busy=0; w.G.pending=null; w.A.cinema&&w.A.cinema(0); }
  function go(key,entry,o){ const w=g(); w.enter(key,entry||'mapa',o||{noWalkIn:1}); w.G.busy=0; return w.G.S; }
  // ---------- the still part of the place she is in, thing by thing ----------
  function still(lk){ const w=g(), H=w.G, s=H.S, seg=[], r=R(), mark=(name,i)=>seg.push([name,i==null?-1:i,r.tapeAt()]); const t=r.tape(p=>{ w.LAND.scatter(p,s); mark('scatter'); w.PROP.extras(p,s); mark('extras'); H.props.forEach((o,i)=>{ if(o.S){ p.reset(); o.S(p,H); mark('prop',i); } }); if(s.under3){ p.reset(); s.under3(p,H); mark('under'); } },lk); return Object.assign(tapeOut(t),{seg}); }
  const plain=v=>{ if(v==null||typeof v==='number'||typeof v==='string'||typeof v==='boolean') return v; if(Array.isArray(v)) return v.map(plain); if(typeof v==='object'){ const o={}; for(const k in v){ const q=v[k]; if(typeof q!=='function') o[k]=plain(q); } return o; } return null; };
  function info(){ const w=g(), H=w.G, s=H.S; return {key:H.key,W:s.W,H:s.H,id:s.id,name:s.name,biome:s.biome,music:s.music,cave:!!s.cave,space:!!s.space,sky:!!s.sky,flat:!!s.flat,city:!!s.city,night:!!s.night,fly:!!s.fly,wind:s.wind||null,wz:s.wz||null,still:s.still||0,
    exits:plain(s.exits),entries:plain(s.entries),bounds:plain(H.bounds),trails:H.trails.map(t=>({ax:t.ax,ay:t.ay,b0:t.b0,c:t.c,w:t.w,to:t.x.to})),
    props:H.props.map((o,i)=>({i,t:o.t,id:o.id||null,at:plain(o.at),x:o.x,y:o.y,r:o.r||0,key:o.key,S:!!o.S,D:!!o.D,lamps:plain(o.lamps||[]),lampsIf:!!o.lampsIf,lampsNow:!!o.lampsNow,fp:plain(o.fp||null),blocks:plain(o.blocks||null),walks:plain(o.walks||null),dyn:!!o.dynBlocks,deck:!!o.deck,lift:o.lift||0})),
    ents:H.ents.map(e=>({id:e.id||null,look:e.look||null,x:e.x,y:e.y,z:e.z||0,face:plain(e.face),mode:e.mode,mood:e.mood||null,talk:!!e.talk,hidden:!!e.hidden,draw:e.draw?String(e.draw.name||'fn'):null,hz:e.hz||0,flat:!!e.flat})),
    hots:H.hots.map(h=>({id:h.id||null,ent:h.ent?h.ent.id:null,at:plain(h.at||null),r:h.r||0,hz:h.hz||0,exit:h.exit?h.exit.to:null,stand:plain(h.stand||null),on:h.when?!!h.when():true}))}; }
  function grid(){ const q=G().grid; return {R:q.R,W:q.W,H:q.H,ok:b64(q.ok)}; }
  // ---------- the ground, the rivers, the sea ----------
  function land(){ const L=g().LAND, F=L.F, U=L.U, c=L.cnt, u={}; for(const k in U) u[k]=typeof U[k]==='number'?U[k]:Array.from(U[k]); return {v:f32(F.data.v),i:b64(new Uint32Array(F.data.i)),w:f32(F.data.w),iw:b64(new Uint32Array(F.data.iw)),cnt:c,nx:F.nx,ny:F.ny,x0:F.x0,y0:F.y0,x1:F.x1,y1:F.y1,dep:F.dep,sea:F.seaZ,flow:Array.from(F.flow),br:F.br,u0:b64(F.u0),u1:b64(F.u1),u2:b64(F.u2),U:u}; }
  // the light of the hour, the haze, the wind and every lamp that is on
  function light(){ const w=g(), H=w.G, r=R(), s=H.S, L0=H.M.hidden; w.luxFor(); const E=r.env, tod=w.STORY.tod(H.key), k=tod.lux?tod.lux:tod.night?(w.LUX[H.key+'_n']?H.key+'_n':'noite'):w.LUX[H.key]?H.key:'day', q=w.LUX[k]; const lamps=[]; if(tod.night||s.cave||s.space) for(const o of H.props){ const Ls=o.lampsNow?o.lampsNow(H):(o.lamps||[]).concat(o.lampsIf?o.lampsIf():[]); for(const z of Ls){ const c=r.col(z[3]), m=z[5]||1; lamps.push([z[0],z[1],z[2],z[4],c[0]*m,c[1]*m,c[2]*m]); } } for(const z of H.lights||[]){ const rr=typeof z.r==='function'?z.r(H):z.r; if(rr>0){ const c=r.col(z.col||'#ffd890'), m=rr/30*(z.k||1); lamps.push([z.x(),z.y(),(z.z||1)*((z.z||1)*22/(32*Math.SQRT2*Math.sqrt(1-.625*.625))),4,c[0]*m,c[1]*m,c[2]*m]); } }
    return {name:k,night:!!tod.night,sun:q.sun,sunC:q.sunC,sky:q.sky,gnd:q.gnd,fogC:q.fogC,fog:q.fog,cloud:q.cloud,bloom:q.bloom,vig:q.vig,tint:q.tint||[1,1,1,0],wind:Array.from(E.wind),lamps}; }
  return {b64,f32,tapeOut,light,shapes,noise,state,go,still,info,grid,land,plain};
})();
