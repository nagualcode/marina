// ===== Marina — the game: places, walking, talking, the camera, the screens =====
(()=>{
const $=id=>document.getElementById(id);
const stage=$('stage'), cv=$('cv'), ctx=cv.getContext('2d'), glc=$('gl'), wipeC=$('wipe'), wctx=wipeC.getContext('2d');
const clamp=(v,a,b)=>v<a?a:v>b?b:v, lerp=(a,b,t)=>a+(b-a)*t, FONT='"M PLUS Rounded 1c",system-ui,sans-serif';
const store={get(k,d){ try{ const v=localStorage.getItem(k); return v==null?d:JSON.parse(v); }catch(e){ return d; } },set(k,v){ try{ localStorage.setItem(k,JSON.stringify(v)); }catch(e){} },del(k){ try{ localStorage.removeItem(k); }catch(e){} }};
// each chapter keeps its own adventure in the browser
const CHS={1:{key:'marina_cap1_v1'},2:{key:'marina_cap2_v1'},3:{key:'marina_cap3_v1'},4:{key:'marina_cap4_v1'},5:{key:'marina_cap5_v1'}}; let CH=1, KEY=CHS[1].key;
const fresh=()=>({v:1,ch:CH,sec:STORY.START,pos:null,inv:{},F:{},eggs:{},time:0,seen:{},talk:{}});
let SAVE=store.get(KEY,null);
const G={screen:'title',t:0,last:performance.now(),lay:{vw:1,vh:1,dpr:1,s:1,ox:0,oy:0},cam:{cx:0,cy:0,s:1,hold:0},S:null,key:null,ents:[],props:[],hots:[],fx:[],bubbles:[],timers:[],busy:0,mini:null,M:null,grid:null,save:()=>persist(true)};
const VP={w:0,h:0,I:{l:0,r:0,t:0,b:0}}; let cvDirty=true;
function useChapter(n){ n=n||1; if(STORY.ch!==n&&STORY.use) STORY.use(n); CH=n; G.ch=n; KEY=CHS[n].key; SAVE=store.get(KEY,null); }
const persist=(force)=>{ if(!SAVE||G.noSave) return; if(G.busy&&force!==true) return; if(G.M&&G.key&&!G.inRide&&G.grid&&walkable(G.M.x,G.M.y)){ SAVE.sec=G.key; SAVE.pos=[+G.M.x.toFixed(2),+G.M.y.toFixed(2)]; } SAVE.when=Date.now(); store.set(KEY,SAVE); };
// what the book of the opening says about a chapter: how many secrets, whether it was played to its end, and when
const peek=n=>{ const s=n===CH&&SAVE||store.get(CHS[n].key,null); return s&&s.F&&Object.keys(s.F).length?{eggs:Object.keys(s.eggs||{}).length,done:!!s.F['cap'+n],when:s.when||1}:null; };
const paint=col=>{ document.body.style.background=col; const m=document.querySelector('meta[name="theme-color"]'); if(m) m.setAttribute('content',col); };

// ---------- the stage always fits the visible screen ----------
function rawInsets(){ const c=getComputedStyle($('safe')); return {l:parseFloat(c.paddingLeft)||0,r:parseFloat(c.paddingRight)||0,t:parseFloat(c.paddingTop)||0,b:parseFloat(c.paddingBottom)||0}; }
function screenSize(){ const vv=window.visualViewport, de=document.documentElement; let sw=window.innerWidth, sh=window.innerHeight; if(vv&&Math.abs((vv.scale||1)-1)<.01){ sw=Math.min(sw,vv.width); sh=Math.min(sh,vv.height); } if(!(sw>0&&sh>0)){ sw=de.clientWidth; sh=de.clientHeight; } return [Math.floor(sw),Math.floor(sh)]; }
// The ladder of PACE, from the finest picture to the lightest. Every step gives up what was worth the least for the time it takes (tools/html/multiplicadores.py
// measures it: how much of a picture's time each thing costs, how far from the perfect one the picture gets without it). In that order: painting more dots
// than the screen has, half of the dots of a very dense screen, the roundest moulds; only then the shade where things touch, the plastic that mirrors the
// sky and the wide soft shadows; and at last the dots that the eye does miss.
// d: dots for each point of the page; over: how many times those of the screen; mp: at most; ms: samples; care: the finest painters; ao: contact; fine: moulds; sh: maps of shadows
const HI=[2048,1024], MD=[1536,768], LO=[1024,512], SIZES=R3.MOB?[
  {d:2.5,mp:3.4e6,ms:4,care:1,ao:1,fine:1.7,sh:[1536,1024]},{d:2.1,mp:2.2e6,ms:4,care:1,ao:1,fine:1.4,sh:[1536,1024]},{d:2.25,mp:2.2e6,ms:4,sh:LO,wide:1},{d:1.9,mp:1.55e6,ms:4,sh:LO},{d:1.6,mp:1.05e6,ms:2,sh:LO},{d:1.4,mp:.8e6,ms:2,sh:LO},{d:1.18,mp:.57e6,ms:2,sh:LO},{d:1,mp:.42e6,ms:2,sh:LO},{d:.85,mp:.3e6,ms:2,sh:LO}]:[
  {d:3,over:1.5,mp:8.3e6,ms:4,care:1,ao:1,fine:2.4,sh:HI},{d:2,over:1.25,mp:5.2e6,ms:4,care:1,ao:1,fine:2.4,sh:HI},{d:1.6,mp:3.2e6,ms:4,care:1,ao:1,fine:2,sh:HI},{d:1.35,mp:2.1e6,ms:4,care:1,ao:1,fine:1.6,sh:HI},{d:1.15,mp:1.5e6,ms:4,care:1,ao:1,fine:1.2,sh:MD},{d:1.2,mp:1.45e6,ms:4,sh:MD,wide:1},{d:1,mp:1.02e6,ms:4,sh:MD},{d:.88,mp:.72e6,ms:2,sh:LO},{d:.75,mp:.5e6,ms:2,sh:LO}], START=3;
// what each step costs, as measured: a part that is always there, and the dots, dearer with the finest painters
function sizes(sw,sh,raw){ const out=[]; let start=0; SIZES.forEach((o,i)=>{ const k=Math.min(raw*(o.over||1),o.d,Math.sqrt(o.mp/(sw*sh))), w=Math.max(1,Math.round(sw*k)), h=Math.max(1,Math.round(sh*k)), c=.08+.7*w*h/1e6*(o.care?1:.65), p=out[out.length-1]; if(!p||p.c>c*1.06) out.push({w,h,ms:o.ms,fancy:o.care||o.wide?1:0,care:o.care,ao:o.ao,fine:o.fine,sh:o.sh,k:k*k,c,i}); if(i===START) start=out.length-1; }); return [out,start]; }
// the picture in its present size. The canvas never has more dots than the screen: a picture that has is brought down to it, and that is what makes its edges clean
function dress(){ const l=PACE.at; if(!l||!ok3) return; const raw=window.devicePixelRatio||1, k=Math.min(raw,R3.MOB?[3,3,3,2.4,2,2,1.6,1.4,1.2][l.i]:2,Math.sqrt((R3.MOB?(l.i<4?2.9e6:1.6e6):4.4e6)/(VP.w*VP.h))), a=Math.min(l.w,Math.round(VP.w*Math.min(raw,Math.sqrt(5.3e6/(VP.w*VP.h))))); l.up=Math.max(1,VP.w*k/l.w); R3.size(a,Math.round(l.h*a/l.w),l.w,l.h,l); if(G.S&&R3.coarse()) G.stillDirty=1; AMB.quality(l.i>6?2:l.i>4?1:0); }
function layout(){ if(!up) return; const [sw,sh]=screenSize(), raw=window.devicePixelRatio||1, fresh=sw!==VP.w||sh!==VP.h||raw!==VP.raw; VP.w=sw; VP.h=sh; VP.raw=raw; VP.I=rawInsets(); G.lay.inset=VP.I; const st=stage.style; st.width=sw+'px'; st.height=sh+'px'; for(const k of ['l','t','r','b']) st.setProperty('--i'+k,VP.I[k]+'px');
  const cl=stage.classList; cl.toggle('small',sh<=420); cl.toggle('lying',sh<=520&&sw>sh*1.25); cl.toggle('tiny',sh<=340); cl.toggle('narrow',sw<=(sw>sh*1.25?720:640)); cl.toggle('tall',sh>sw*1.05); G.lay.u=clamp(Math.min(sh/760,sw/(sh>sw?640:1180)),1,1.8); st.setProperty('--u',G.lay.u.toFixed(3));
  const uiDpr=Math.min(raw,2), pw=Math.round(sw*uiDpr), ph=Math.round(sh*uiDpr); if(cv.width!==pw||cv.height!==ph){ cv.width=pw; cv.height=ph; cvDirty=true; ICE=0; }
  if(fresh||!PACE.at){ const [list,start]=sizes(sw,sh,raw), was=PACE.at; let from=start, known=-1; if(!was&&!window.__noq){ const g=store.get('marina_gfx2',null); if(g&&g.c>0){ known=0; list.forEach((l,i)=>{ if(Math.abs(l.c-g.c)<Math.abs(list[known].c-g.c)) known=i; }); from=known; } } PACE.levels(list,from,!!was,known); } dress();
  Object.assign(G.lay,{vw:sw,vh:sh,dpr:uiDpr}); if(G.S){ limits(); if(!G.uz||G.uz===1) G.cam.s=clamp(G.cam.s,G.smin,G.smax); clampCam(); applyCam(); } UI.fit(); }
let layT=0; const relayout=()=>{ layout(); clearTimeout(layT); layT=setTimeout(layout,350); };
addEventListener('resize',relayout); addEventListener('orientationchange',relayout); if(window.visualViewport) visualViewport.addEventListener('resize',relayout);
setInterval(()=>{ if(!up||document.hidden) return; const [w,h]=screenSize(); if(w!==VP.w||h!==VP.h||Math.abs(stage.getBoundingClientRect().width-w)>1) layout(); },1000);
if(window.ResizeObserver) new ResizeObserver(relayout).observe(document.documentElement);
for(const ev of ['gesturestart','gesturechange','gestureend']) document.addEventListener(ev,e=>e.preventDefault(),{passive:false});
document.addEventListener('touchmove',e=>{ if(e.cancelable&&!e.target.closest('.scroll')) e.preventDefault(); },{passive:false});
document.addEventListener('dblclick',e=>e.preventDefault(),{passive:false});

// ---------- the camera: it follows Marina and frames what matters around her; two fingers zoom, one finger looks around ----------
// how big things are by default: on an upright phone the width decides, on a lying one the height does
const sPlay=()=>VP.h>VP.w*1.05?clamp(VP.w/375*1.86,1.6,3.6):clamp(VP.h/375*1.56,1.34,3.6);
function limits(){ const b=G.bounds; G.smin=Math.max(sPlay()*.34,Math.min(VP.w/(b.x1-b.x0+60),VP.h/(b.y1-b.y0+60))); if(G.S.city) G.smin=Math.max(G.smin,VP.w/((b.x1-b.x0)*1.5),VP.h/((b.y1-b.y0)*1.3)); G.smax=Math.max(G.smin,sPlay()*2.1); }
function clampCam(){ const C=G.cam, b=G.bounds, s=C.s=clamp(C.s,G.smin,G.smax), hw=VP.w/2/s*.42, hh=VP.h/2/s*.42; C.cx=b.x0+hw>b.x1-hw?(b.x0+b.x1)/2:clamp(C.cx,b.x0+hw,b.x1-hw); C.cy=b.y0+hh>b.y1-hh?(b.y0+b.y1)/2:clamp(C.cy,b.y0+hh,b.y1-hh); }
// far enough away that the perspective stays gentle at any zoom
const camDist=()=>5.6*Math.max(VP.w,VP.h)/2/(G.cam.s*S3);
function applyCam(sx){ const C=G.cam, l=G.lay; l.s=C.s; C.z=C.s/sPlay(); R3.camera(C.cx,C.cy,C.s,l.vw,l.vh,camDist(),sx||0); let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9; for(const [a,b] of [[0,0],[1,0],[0,1],[1,1]]){ const w=R3.unproject(a*l.vw,b*l.vh,0), p=P2(w[0],w[1],0); x0=Math.min(x0,p[0]); x1=Math.max(x1,p[0]); y0=Math.min(y0,p[1]); y1=Math.max(y1,p[1]); } l.view={x0,y0,x1,y1}; }
// terraces and stairs: how high the ground is under a point, in tiles; a finger touches whatever level it sees first
const liftAt=(x,y)=>{ if(G.lifts) for(const o of G.lifts){ const q=o.deck(x,y); if(q) return q[0]; } return 0; }; G.liftAt=liftAt;
const toScr=(x,y,z)=>R3.project(x,y,(z||0)*ZK+liftAt(x,y)), flatW=(X,Y)=>R3.unproject(X,Y,0), toWorld=(X,Y)=>{ if(G.lifts) for(let z=G.liftMax;z>.03;z-=.07){ const w=R3.unproject(X,Y,z); if(liftAt(w[0],w[1])>=z-.05) return w; } return flatW(X,Y); };
function focus(x,y,z){ const p=P2(x,y,(z==null?.8:z)+liftAt(x,y)/ZK); G.cam.cx=p[0]; G.cam.cy=p[1]; clampCam(); applyCam(); }
// the heuristic: closer when she stops or talks, wider when she goes far, and never so close that the nearest things to do fall out of the picture
function frameUp(){ const M=G.M, b=sPlay(); let k=1, ax=0, ay=0, w=0; if(!M) return {s:b,ax,ay}; const far=M.path?M.path.reduce((s,p,i)=>s+Math.hypot(p[0]-(i?M.path[i-1][0]:M.x),p[1]-(i?M.path[i-1][1]:M.y)),0):0;
  if(G.track&&G.track!==M) k=.92; else if(UI.dlg) k=1.16; else { if(far>5) k=.9; else if(!M.moving) k=1.03;
    // the two or three nearest interactive things pull the picture gently towards them
    const L=[]; for(const h of G.hots){ if(h.when&&!h.when()) continue; const a=h.ent?[h.ent.x,h.ent.y]:h.at, d=Math.hypot(a[0]-M.x,a[1]-M.y); if(d<5.2&&d>.4) L.push([d,a,h]); } L.sort((p,q)=>p[0]-q[0]); for(const [d,a,h] of L.slice(0,3)){ const q=(1-d/5.2)*(h.exit?1.5:1); ax+=(a[0]-M.x)*q; ay+=(a[1]-M.y)*q; w+=1; }
    if(w){ ax=ax/w*.34; ay=ay/w*.34; const [d,a]=L[0], sx=Math.abs((a[0]-M.x)-(a[1]-M.y))*HW, sy=Math.abs((a[0]-M.x)+(a[1]-M.y))*HH; const need=Math.min(VP.w*.4/Math.max(1,sx),VP.h*.36/Math.max(1,sy)); if(need<b*k) k=Math.max(.84,need/b); } }
  return {s:b*k*(G.uz||1),ax,ay}; }
function camStep(dt){ const C=G.cam; if(G.camTo){ const A0=G.camTo, u=Math.min(1,(G.t-A0.t0)/A0.dur), e=u*u*(3-2*u); C.cx=lerp(A0.x0,A0.x1,e); C.cy=lerp(A0.y0,A0.y1,e); C.s=lerp(A0.s0,A0.s1,e); if(u>=1){ G.camTo=null; A0.res&&A0.res(); } clampCam(); applyCam(); return; }
  if(G.vel){ C.cx-=G.vel.x*dt/C.s; C.cy-=G.vel.y*dt/C.s; const k=Math.exp(-dt*4.4); G.vel.x*=k; G.vel.y*=k; if(Math.hypot(G.vel.x,G.vel.y)<12) G.vel=null; clampCam(); applyCam(); return; }
  const T=G.track||G.M; if(T&&(!GS||GS.k==='follow'||GS.k==='tap')&&G.t>C.hold){ const F=G.mini?{s:C.s,ax:0,ay:0}:frameUp(); const q=G.fr||(G.fr={ax:0,ay:0}), kf=1-Math.exp(-dt*1.6); q.ax+=(F.ax-q.ax)*kf; q.ay+=(F.ay-q.ay)*kf; const la=T.moving?.95:0; let x=T.x+q.ax+(T.moving?T.face[0]*la:0), y=T.y+q.ay+(T.moving?T.face[1]*la:0); const who=UI.dlg&&UI.dlg.ent; if(who&&who!==G.M&&!who.hidden&&Math.hypot(who.x-T.x,who.y-T.y)<5){ x=(T.x+who.x)/2; y=(T.y+who.y)/2; }
    const p=P2(x,y,(T.z||0)+.95+liftAt(T.x,T.y)/ZK), k=1-Math.exp(-dt*(T.moving?3.4:2.4)); const dh=UI.dlg?(UI.sizeOf($('dlg'))[1]+20)*.5/C.s:0; G.dlgOff=(G.dlgOff||0)+(dh-(G.dlgOff||0))*Math.min(1,dt*4); C.cx+=(p[0]-C.cx)*k; C.cy+=(p[1]+G.dlgOff-C.cy)*k; if(!G.mini) C.s*=Math.exp(Math.log(F.s/C.s)*(1-Math.exp(-dt*1.15))); clampCam(); applyCam(); } }
// glide to a point and zoom (cutscenes)
A.cam=(x,y,z,s,dur)=>new Promise(res=>{ const p=P2(x,y,z||0), C=G.cam; G.camTo={x0:C.cx,y0:C.cy,s0:C.s,x1:p[0],y1:p[1],s1:clamp(s||C.s,G.smin,G.smax),t0:G.t,dur:dur||.8,res}; G.cam.hold=G.t+(dur||.8)+.2; });
A.follow=(e)=>{ G.track=e||null; G.cam.hold=0; };
A.zoom=k=>sPlay()*(k||1);

// ---------- the still part of a place (ground, houses, trees): built when she arrives or when something changes ----------
function restill(same){ const s=G.S; if(!s) return; G.stillDirty=0; R3.record(p=>{ LAND.scatter(p,s); PROP.extras(p,s); for(const o of G.props) if(o.S) o.S(p,G); if(s.under3) s.under3(p,G); },same===1); if(same!==1) R3.setScene({key:G.key,cx:s.W/2,cy:s.H/2,hs:Math.hypot(s.W,s.H)*.6,shadow:LAND.shadow}); }

// ---------- the trails that leave a place: a tongue of land carries the path on, past the edge of the screen ----------
function trailFor(s,x){ if(x.ride||x.noTrail||s.cave||s.flat||s.sky&&!s.space) return null; const ex=x.at[0], ey=x.at[1], d={'-x':ex,'+x':s.W-ex,'-y':ey,'+y':s.H-ey}; let dir=null, best=1.9; for(const k in d) if(d[k]<best){ best=d[k]; dir=k; } if(!dir) return null;
  const ax=dir[1]==='x'?(dir[0]==='-'?-1:1):0, ay=dir[1]==='y'?(dir[0]==='-'?-1:1):0, I=TERR.grid(s.L);
  // walk out from the exit until the land ends: there is the coast
  let i=Math.floor(ex), j=Math.floor(ey), n=0; while(n++<9&&I.land(i,j)){ i+=ax; j+=ay; } const b0=ax?(ax>0?i:i+1):(ay>0?j:j+1);
  const ti=ax>0?b0-1:ax<0?b0:Math.floor(ex), tj=ay>0?b0-1:ay<0?b0:Math.floor(ey), g=((I.T[Math.max(0,Math.min(I.H-1,tj))]||[])[Math.max(0,Math.min(I.W-1,ti))])||'g';
  return {x,ax,ay,b0,c:ax?ey:ex,w:1.15,len:150,g:g==='?'?'g':g,seed:(s.id*131+Math.round(ex*7+ey*13))|0}; }
// any part of the road that leaves the place counts as the way out: the tongue of land and the last steps before it
// (0: where the exit is; how far from the middle of the way), and only beyond its sign: on this side of the sign she just walks
const outOf=(x,a,b)=>{ const dx=a-x.at[0], dy=b-x.at[1], o=x.out; return [dx*o[0]+dy*o[1],Math.abs(dx*o[1]-dy*o[0])]; };
function roadAt(w,X,Y){ for(const h of G.hots){ const x=h.exit; if(!x||h.sign||h.when&&!h.when()) continue; const q=outOf(x,w[0],w[1]); if(x.road){ if(q[0]>x.gate&&q[1]<clamp(1.35+q[0]*.5,1.15,2.3)) return h; continue; } if(X==null) continue;
    // a door, the mouth of a cave: what is drawn over it counts too
    const a=toScr(x.at[0],x.at[1],0), b=toScr(x.at[0],x.at[1],.8/ZK), r=clamp(27*G.lay.s,30,56); if(q[0]>x.gate&&Math.min(Math.hypot(X-a[0],Y-a[1]),Math.hypot(X-b[0],Y-b[1]))<r) return h; } return null; }
function outs(s){ for(const x of s.exits){ const T=G.trails.find(t=>t.x===x); if(T) x.out=[T.ax,T.ay]; else { const f=s.entries[x.to]||s.entries.mapa, dx=x.at[0]-f[0], dy=x.at[1]-f[1]; x.out=Math.abs(dx)>Math.abs(dy)?[Math.sign(dx)||1,0]:[0,Math.sign(dy)||1]; } x.road=!!T; x.gate=T?-.6:-1; const b=G.hots.find(h=>h.sign&&h.exit===x); x.post=b?outOf(x,b.at[0],b.at[1])[0]:null; if(T&&b) x.gate=Math.min(-.3,x.post+.25); } }
// she walks a few steps out along the trail before the place changes
A.leave=x=>new Promise(res=>{ const T=G.trails&&G.trails.find(t=>t.x===x), M=G.M; if(!T) return res(); M.path=[[T.ax?T.b0+T.ax*1.9:T.c,T.ay?T.b0+T.ay*1.9:T.c]]; M.run=0; G.timers.push({t:G.t+.6,res}); });

// ---------- where she can walk: a grid of half tiles ----------
function buildGrid(){ const s=G.S, R=2, W=s.W*R, H=s.H*R, ok=new Uint8Array(W*H), I=TERR.grid(s.L);
  for(let j=0;j<H;j++) for(let i=0;i<W;i++){ const x=(i+.5)/R, y=(j+.5)/R, ch=I.at(Math.floor(x),Math.floor(y)); ok[j*W+i]=ch!=='.'&&!MAP.isWater(ch)?1:0; }
  const each=(f)=>{ for(let j=0;j<H;j++) for(let i=0;i<W;i++) f(i,j,(i+.5)/R,(j+.5)/R); };
  const dseg=(px,py,a,b)=>{ const vx=b[0]-a[0], vy=b[1]-a[1], l2=vx*vx+vy*vy||1, u=clamp(((px-a[0])*vx+(py-a[1])*vy)/l2,0,1); return Math.hypot(px-a[0]-vx*u,py-a[1]-vy*u); };
  if(s.walk) each((i,j,x,y)=>{ if(!s.walk.some(A=>TERR.inArea(A,x,y))) ok[j*W+i]=0; });
  if(s.space){ const v=(x,y)=>I.at(Math.floor(x),Math.floor(y))==='.'; each((i,j,x,y)=>{ if([[1,0],[-1,0],[0,1],[0,-1]].some(([a,b])=>v(x+a*.35,y+b*.35)&&!v(x-a,y-b))) ok[j*W+i]=0; }); }
  for(const p of G.props){ for(const z of (p.walks||[])){ if(z.when&&!z.when()) continue; each((i,j,x,y)=>{ for(let n=1;n<z.pts.length;n++) if(dseg(x,y,z.pts[n-1],z.pts[n])<z.w/2){ ok[j*W+i]=1; break; } }); } }
  for(const p of G.props){ for(const f of ((p.dynBlocks?p.blocks.concat(p.dynBlocks()):p.blocks)||[])){ if(f.when&&!f.when()) continue; if(f.pts) each((i,j,x,y)=>{ for(let n=1;n<f.pts.length;n++) if(dseg(x,y,f.pts[n-1],f.pts[n])<(f.w||.3)/2){ ok[j*W+i]=0; break; } });
      else each((i,j,x,y)=>{ if(x>f[0]-.12&&x<f[2]+.12&&y>f[1]-.12&&y<f[3]+.12) ok[j*W+i]=0; }); } }
  for(const e of G.ents) if(e.solid&&!e.wander) each((i,j,x,y)=>{ if(Math.hypot(x-e.x,y-e.y)<(e.solid===true?.38:e.solid)) ok[j*W+i]=0; });
  G.grid={R,W,H,ok}; }
const walkable=(x,y)=>{ const g=G.grid, i=Math.floor(x*g.R), j=Math.floor(y*g.R); return i>=0&&j>=0&&i<g.W&&j<g.H&&g.ok[j*g.W+i]===1; };
function nearestOk(x,y,maxR){ const g=G.grid; let best=null, bd=1e9; const R=g.R, ci=Math.floor(x*R), cj=Math.floor(y*R), m=Math.ceil((maxR||3)*R);
  for(let j=cj-m;j<=cj+m;j++) for(let i=ci-m;i<=ci+m;i++){ if(i<0||j<0||i>=g.W||j>=g.H||!g.ok[j*g.W+i]) continue; const d=Math.hypot((i+.5)/R-x,(j+.5)/R-y); if(d<bd){ bd=d; best=[(i+.5)/R,(j+.5)/R]; } } return best; }
// A* over the half-tile grid (8 ways, no cutting corners) with reusable typed arrays & flat binary heap (zero-GC)
let _pfCap=0, _pfG=null, _pfF=null, _pfC=null, _pfHF=new Float32Array(2048), _pfHI=new Int32Array(2048);
function findPath(sx,sy,tx,ty){ const g=G.grid, R=g.R, W=g.W, H=g.H, ok=g.ok, N=W*H; let s=nearestOk(sx,sy,2), t=nearestOk(tx,ty,3); if(!s||!t) return null;
  if(N>_pfCap){ _pfCap=N; _pfG=new Float32Array(N); _pfF=new Int32Array(N); _pfC=new Uint8Array(N); }
  const gs=_pfG, from=_pfF, closed=_pfC; gs.fill(1e9,0,N); from.fill(-1,0,N); closed.fill(0,0,N);
  const si=Math.floor(s[0]*R)+Math.floor(s[1]*R)*W, ti=Math.floor(t[0]*R)+Math.floor(t[1]*R)*W, tix=ti%W, tiy=ti/W|0;
  let hn=0;
  const hx=i=>{ const dx=Math.abs(i%W-tix), dy=Math.abs((i/W|0)-tiy); return (dx+dy)-.585786*(dx<dy?dx:dy); };
  const push=(i,f)=>{ if(hn>=_pfHF.length){ const nF=new Float32Array(_pfHF.length*2), nI=new Int32Array(_pfHI.length*2); nF.set(_pfHF); nI.set(_pfHI); _pfHF=nF; _pfHI=nI; } let k=hn++; _pfHF[k]=f; _pfHI[k]=i; while(k>0){ const p=(k-1)>>1; if(_pfHF[p]<=f) break; _pfHF[k]=_pfHF[p]; _pfHI[k]=_pfHI[p]; k=p; } _pfHF[k]=f; _pfHI[k]=i; };
  const pop=()=>{ const top=_pfHI[0], fl=_pfHF[--hn], il=_pfHI[hn]; if(hn>0){ let k=0; for(;;){ const a=2*k+1, b=a+1; if(a>=hn) break; const m=(b<hn&&_pfHF[b]<_pfHF[a])?b:a; if(fl<=_pfHF[m]) break; _pfHF[k]=_pfHF[m]; _pfHI[k]=_pfHI[m]; k=m; } _pfHF[k]=fl; _pfHI[k]=il; } return top; };
  gs[si]=0; push(si,hx(si)); let best=si, bh=hx(si), n=0;
  while(hn&&n++<20000){ const i=pop(); if(closed[i]) continue; closed[i]=1; if(i===ti){ best=i; break; } const h=hx(i); if(h<bh){ bh=h; best=i; } const x=i%W, y=i/W|0;
    for(let dy=-1;dy<=1;dy++) for(let dx=-1;dx<=1;dx++){ if(!dx&&!dy) continue; const nx=x+dx, ny=y+dy; if(nx<0||ny<0||nx>=W||ny>=H) continue; const j=ny*W+nx; if(!ok[j]||closed[j]) continue; if(dx&&dy&&(!ok[y*W+nx]||!ok[ny*W+x])) continue;
      const ng=gs[i]+(dx&&dy?1.414214:1); if(ng<gs[j]){ gs[j]=ng; from[j]=i; push(j,ng+hx(j)); } } }
  const cells=[]; for(let i=best;i!==-1;i=from[i]) cells.push(i); cells.reverse(); const pts=cells.map(i=>[(i%W+.5)/R,((i/W|0)+.5)/R]); if(best===ti) pts[pts.length-1]=[tx,ty].every(Number.isFinite)&&walkable(tx,ty)?[tx,ty]:t;
  // pull the string: keep only the corners that are needed
  const los=(a,b)=>{ const d=Math.hypot(b[0]-a[0],b[1]-a[1]), n2=Math.ceil(d/.15); for(let k=1;k<n2;k++){ const u=k/n2, x=a[0]+(b[0]-a[0])*u, y=a[1]+(b[1]-a[1])*u; if(!walkable(x,y)||!walkable(x+.14,y)||!walkable(x-.14,y)||!walkable(x,y+.14)||!walkable(x,y-.14)) return false; } return true; };
  const out=[[sx,sy]]; let k=0; while(k<pts.length-1){ let m=pts.length-1; while(m>k+1&&!los(out[out.length-1],pts[m])) m--; out.push(pts[m]); k=m; } out.shift(); return {pts:out,reached:best===ti}; }

// ---------- people and creatures ----------
function ent(o){ return Object.assign({x:0,y:0,z:0,path:null,spd:2.4,run:0,face:[1,1],view:'front',flip:false,ph:0,mode:'idle',moving:false,talk:0,seen:0},o); }
function setFace(e,dx,dy){ const sx=dx-dy, sy=dx+dy; if(Math.abs(sx)+Math.abs(sy)<1e-5) return; e.view=sy>=-.05?'front':'back'; e.flip=sx<0; const l=Math.hypot(dx,dy)||1; e.face=[dx/l,dy/l]; }
const faceTo=(e,p)=>{ if(e&&p) setFace(e,p[0]-e.x,p[1]-e.y); };
function walkTo(e,x,y,cb,o){ o=o||{}; const r=findPath(e.x,e.y,x,y); if(!r||!r.pts.length){ e.path=null; cb&&cb(false); return false; } e.path=r.pts; e.reached=r.reached; e.onArrive=()=>cb&&cb(r.reached); const len=r.pts.reduce((s,p,i)=>s+Math.hypot(p[0]-(i?r.pts[i-1][0]:e.x),p[1]-(i?r.pts[i-1][1]:e.y)),0); e.run=e===G.M&&!o.walk&&len>7?1:0; return true; }
function stroll(e,dt){ if(e===G.M||e.fixo||!(e.talk||e.look)||e.look==='mingau'||e.update||e.z||e.flat||e.swim||e.noturn||e.hidden) return;
  if(G.busy||G.pending||G.mini||e.busy||Math.hypot(G.M.x-e.x,G.M.y-e.y)<2.2){ if(e.stroll){ e.path=null; e.stroll=0; e.spd=e.spd0; } return; }
  if(e.path) return; if(e.stroll){ e.stroll=0; e.spd=e.spd0; } if(!e.home||Math.hypot(e.x-e.home[0],e.y-e.home[1])>1.6) e.home=[e.x,e.y];
  e.rest=(e.rest==null?3+Math.random()*8:e.rest)-dt; if(e.rest>0) return; e.rest=5+Math.random()*9;
  const a=Math.random()*6.283, away=Math.hypot(e.x-e.home[0],e.y-e.home[1])>.4, t=away?e.home:[e.home[0]+Math.cos(a)*.85,e.home[1]+Math.sin(a)*.85];
  if(away||(walkable(t[0],t[1])&&walkable((e.x+t[0])/2+Math.cos(a)*.2,(e.y+t[1])/2+Math.sin(a)*.2))){ e.path=[[t[0],t[1]]]; e.spd0=e.spd; e.spd=.65; e.ph=e.ph||0; e.run=0; e.stroll=1; e.onArrive=null; } }
function move(e,dt){ if(!e.path){ if(e.keys) return; e.moving=false; e.spdNow=0; return; } const p=e.path[0], dx=p[0]-e.x, dy=p[1]-e.y, d=Math.hypot(dx,dy), vmax=e.spd*(e.run?1.75:1); e.spdNow=Math.min(vmax,(e.spdNow||0)+dt*vmax*5); const v=e.spdNow;
  if(d<=v*dt+1e-4){ e.x=p[0]; e.y=p[1]; e.path.shift(); if(!e.path.length){ e.path=null; e.moving=false; e.spdNow=0; const cb=e.onArrive; e.onArrive=null; cb&&cb(); return; } }
  else { e.x+=dx/d*v*dt; e.y+=dy/d*v*dt; setFace(e,dx,dy); } e.moving=true; e.ph+=v*dt*(e.run?1.25:1.55); e.dist=(e.dist||0)+v*dt; }
// Marina is walked by the player and by the scripts
A.walk=(e,x,y,o)=>new Promise(res=>{ if(!walkTo(e,x,y,ok=>res(ok),o||{walk:1})) res(false); });
A.face=(e,p)=>faceTo(typeof e==='string'?A.npc(e):e,Array.isArray(p)?p:[p.x,p.y]);
A.npc=id=>G.ents.find(e=>e.id===id);
A.wait=s=>new Promise(res=>G.timers.push({t:G.t+s,res}));
A.mode=(e,m,dur)=>{ e=typeof e==='string'?A.npc(e):e; e.mode=m; e.modeT=G.t; return dur?A.wait(dur).then(()=>{ if(e.mode===m) e.mode='idle'; }):Promise.resolve(); };

// ---------- the scene ----------
function drawEnt(p,e){ if(e.hidden) return; let z=(e.z||0)*ZK, y=e.y; if(G.decks.length&&!e.z) for(const o of G.decks){ const q=o.deck(e.x,e.y); if(q){ z+=q[0]; y+=q[1]; break; } } p.push().at(e.x,y,z); (e.draw||PPL.draw)(p,e,e.still?Object.create(G,{t:{value:e.still}}):G); p.pop(); }
// a small star over the heads of those who have something to say
function signs(p){ if(UI.dlg||G.mini||G.stage||document.body.classList.contains('cine')) return; for(const e of G.ents){ if(!e.sign||e.hidden||e===G.M||!inView(e.x,e.y,60)) continue; const L=PPL.LOOKS[e.look], h=(L?({kid:1.42,adult:1.66,big:1.68,old:1.6}[L.size]||1.6)*(L.tall||1):(e.signH||.95))+((L&&L.hat)?.12:0), z=e.z?e.z*ZK:liftAt(e.x,e.y); p.push().at(e.x,e.y,z+h+Math.sin(G.t*2.6+e.x)*.035).rz(-Math.PI/4+Math.sin(G.t*1.7+e.y)*.35); p.glow(0,0,.02,.2,'#ffe27a',.5); p.push().rx(Math.PI/2).c('#ffd23f',.95,.22).geo('star5',0,0,-.028,.115,.115,.058).pop().pop(); } }
// 0: out of the picture, 1: in it, 2: draw it and take its measure as well (always at first, later once in a while)
let RN=0, RI=0; const worth=o=>{ const v=o._rm||(o._rm=R3.reach(RI++)); return v[4]<40||(RN+v[5]&15)===0?2:R3.sees(v,o.x,o.y)?1:0; };
const inView=(x,y,m)=>{ const p=P2(x,y,0), V=G.lay.view, q=m||150; return p[0]>V.x0-q&&p[0]<V.x1+q&&p[1]>V.y0-q&&p[1]<V.y1+q; };

// ---------- frame ----------
// ICE: while a page, the map or the pause menu is open the world holds its breath. Its last picture stays on the flat canvas and the 3D one rests
let ICE=0;
function frame(now){ requestAnimationFrame(frame); const t0=performance.now(); if(document.hidden){ G.last=now; PACE.rest(); return; }
  const cold=G.screen==='play'&&UI.still(); if(!PACE.tick(now,cold||!!WP||G.screen!=='play')) return;
  const dt=Math.min(.05,(now-G.last)/1000)*(window.__speed||1); G.last=now; if(!cold||!ICE) G.t+=dt;
  if((G.fc=(G.fc||0)+1)%30===0){ const z=screenSize(); if(z[0]!==VP.w||z[1]!==VP.h) layout(); }
  const on=G.screen==='play'; if(on&&!cold) update(dt); if(!on) LIVRO.frame(dt); UI.frame(dt); PILOT.frame(dt/(window.__speed||1)); if(on&&!(cold&&ICE)) render(cold); drawWipe(now); if(on&&!cold) PACE.busy(performance.now()-t0); }
function update(dt){ if(!G.S) return; G.dt=dt; if(SAVE&&G.screen==='play') SAVE.time+=dt; MINI.tick(dt,G);
  for(let i=G.timers.length-1;i>=0;i--) if(G.t>=G.timers[i].t){ const q=G.timers.splice(i,1)[0]; q.res(); }
  if(G.mini&&G.mini.update) G.mini.update(dt);
  if(G.S.space&&typeof MINI2!=='undefined') MINI2.tick(dt,G); if(G.ch===5) PONTE.tick(dt);
  if(G.M&&G.screen==='play') PILOT.walk(dt);
  for(const e of G.ents){ stroll(e,dt); move(e,dt); if(e.update) e.update(e,dt,G); if(e.spring) PPL.springs(e,dt,G); if(e===G.M) PPL.idle(e,dt,G);
    // people look at Marina when she comes close, and go back to what they were doing when she leaves
    if(e.look&&e!==G.M&&!e.moving&&!e.noturn&&!e.busy&&e.look!=='mingau'){ const d=Math.hypot(G.M.x-e.x,G.M.y-e.y); if(d<2.4){ if(!e.watch){ e.watch=1; e.face0=e.face.slice(); e.flip0=e.flip; e.view0=e.view; } faceTo(e,[G.M.x,G.M.y]); } else if(e.watch){ e.watch=0; e.flip=e.flip0; e.view=e.view0; } } }
  if(GS&&GS.k==='tap'&&performance.now()-GS.tm0>240&&!G.busy&&!G.mini&&!GS.hot) GS.k='follow'; if(GS&&GS.k==='follow') followFinger();
  if(G.screen==='play'){ camStep(dt); hints(dt); }
  FX.update(dt); if(SAVE&&G.screen==='play'&&(G.saveT=(G.saveT||0)+dt)>8&&!G.busy){ G.saveT=0; persist(); }
}
// the wind: a steady breeze with gusts rolling across the place (trees, laundry, kites, chimes and Marina's braids all read it)
G.wind=(x,y)=>{ if(!G.S) return .3; const W=G.S.wind?G.S.wind.low:[1,0], t=G.t, a=(x*W[0]+y*W[1])*.42-t*1.3, g=Math.pow(Math.max(0,Math.sin(a)),6)*(.55+.45*Math.sin(t*.21)); return (G.S.cave?0:.28+.12*Math.sin(t*.7+x*.3)+g*(G.S.key==='colina'?1.4:.9))*(G.gust||1); };
// the light of a place and of the hour: sun, sky, the bounce of the ground, a breath of haze
const LUX={ day:{sun:[-.35,.72,1.05],sunC:[.92,.80,.60],sky:[.37,.43,.53],gnd:[.33,.27,.22],fogC:[.62,.82,.95],fog:[1.2,.02,.14,.71],cloud:.26,bloom:.34,vig:.34,tint:[1,1,1,0]},
  bosque:{sun:[-.42,.66,1.0],sunC:[.86,.84,.52],sky:[.30,.42,.42],gnd:[.24,.29,.17],fogC:[.45,.66,.6],fog:[1.1,.03,.24,.72],cloud:.4,bloom:.4,vig:.42},
  praia:{sun:[-.3,.62,1.15],sunC:[.98,.86,.62],sky:[.42,.48,.56],gnd:[.42,.34,.24],fogC:[.62,.88,.95],fog:[1.2,.02,.14,.68],cloud:.16,bloom:.4,vig:.28},
  dauphine:{sun:[-.42,.66,.86],sunC:[1.0,.77,.50],sky:[.40,.43,.52],gnd:[.36,.29,.22],fogC:[.93,.84,.70],fog:[1.0,.045,.62,.72],cloud:.12,bloom:.4,vig:.3,tint:[1.03,1,.95,.4]},
  sotao:{sun:[-.42,.62,.95],sunC:[.80,.62,.42],sky:[.34,.29,.33],gnd:[.30,.20,.15],fogC:[.3,.18,.14],fog:[1.1,.02,.2,.80],cloud:0,bloom:.5,vig:.5,tint:[1.03,.98,.92,.5]},
  cais:{sun:[-.40,.64,.98],sunC:[.98,.84,.62],sky:[.40,.47,.58],gnd:[.34,.31,.27],fogC:[.86,.88,.86],fog:[1.0,.04,.55,.70],cloud:.14,bloom:.36,vig:.3},
  notredame:{sun:[-.34,.74,.92],sunC:[.96,.80,.60],sky:[.40,.45,.57],gnd:[.36,.31,.27],fogC:[.88,.86,.84],fog:[1.0,.04,.6,.68],cloud:.14,bloom:.36,vig:.32},
  torres:{sun:[-.62,.62,.60],sunC:[1.10,.66,.42],sky:[.44,.38,.50],gnd:[.40,.27,.24],fogC:[.96,.70,.54],fog:[1.35,.05,.72,.72],cloud:0,bloom:.46,vig:.34,tint:[1.04,.97,.92,.6]},
  marte:{sun:[-.38,.66,1.0],sunC:[1.0,.86,.62],sky:[.42,.48,.58],gnd:[.36,.33,.24],fogC:[.86,.90,.90],fog:[1.05,.035,.5,.68],cloud:.2,bloom:.38,vig:.28},
  montmartre_n:{sun:[-.5,.5,.9],sunC:[.30,.33,.62],sky:[.25,.29,.56],gnd:[.24,.17,.20],fogC:[.16,.20,.42],fog:[1.0,.04,.62,.92],cloud:0,bloom:.72,vig:.46,tint:[1,.98,1.04,.4]},
  bagatelle:{sun:[-.46,.64,.84],sunC:[.98,.80,.56],sky:[.42,.47,.55],gnd:[.33,.31,.20],fogC:[.90,.90,.82],fog:[1.0,.045,.55,.68],cloud:.16,bloom:.4,vig:.3},
  aurora:{sun:[-.72,.55,.52],sunC:[1.12,.66,.44],sky:[.44,.41,.58],gnd:[.36,.26,.26],fogC:[.98,.76,.68],fog:[.9,.05,.66,.70],cloud:.06,bloom:.48,vig:.34,tint:[1.04,.97,.97,.6]},
  ceu:{sun:[-.74,.58,.44],sunC:[1.18,.62,.42],sky:[.45,.42,.62],gnd:[.40,.29,.30],fogC:[.99,.76,.70],fog:[.9,.045,.74,.66],cloud:0,bloom:.5,vig:.32,tint:[1.05,.96,.98,.7]},
  barra:{sun:[-.36,.64,1.1],sunC:[1.0,.86,.60],sky:[.42,.49,.57],gnd:[.42,.35,.25],fogC:[.64,.90,.95],fog:[1.2,.02,.16,.68],cloud:.18,bloom:.4,vig:.28,tint:[1.02,1,.97,.4]},
  mercado:{sun:[-.40,.62,.98],sunC:[1.02,.84,.58],sky:[.41,.47,.55],gnd:[.40,.32,.23],fogC:[.80,.90,.90],fog:[1.05,.035,.42,.68],cloud:.16,bloom:.38,vig:.28,tint:[1.03,1,.95,.4]},
  pelourinho:{sun:[-.44,.62,.90],sunC:[1.05,.82,.56],sky:[.41,.45,.54],gnd:[.40,.31,.24],fogC:[.92,.86,.76],fog:[1.0,.04,.52,.70],cloud:.12,bloom:.4,vig:.3,tint:[1.03,1,.95,.4]},
  pelourinho_n:{sun:[-.5,.5,.9],sunC:[.150,.185,.40],sky:[.125,.155,.34],gnd:[.17,.10,.115],fogC:[.17,.19,.42],fog:[1.0,.04,.58,.92],cloud:0,bloom:.74,vig:.44,tint:[1.02,.98,1.03,.4]},
  porto:{sun:[-.32,.62,1.14],sunC:[1.0,.87,.62],sky:[.43,.49,.57],gnd:[.44,.36,.25],fogC:[.64,.90,.95],fog:[1.2,.02,.14,.68],cloud:.14,bloom:.4,vig:.26},
  raia:{sun:[-.34,.60,1.1],sunC:[1.02,.88,.64],sky:[.44,.51,.60],gnd:[.38,.40,.38],fogC:[.66,.92,.97],fog:[1.2,.02,.18,.66],cloud:.16,bloom:.42,vig:.26},
  dunas:{sun:[-.56,.60,.78],sunC:[1.06,.80,.52],sky:[.42,.46,.58],gnd:[.46,.38,.30],fogC:[.97,.93,.84],fog:[1.05,.035,.5,.68],cloud:.12,bloom:.42,vig:.26,tint:[1.04,.99,.94,.5]},
  // chapter 5: indoors the sun comes through the windows and the lamps do the rest; out in the street it is ten in the morning
  casa:{sun:[-.42,.66,1.0],sunC:[.94,.78,.56],sky:[.46,.42,.44],gnd:[.38,.28,.20],fogC:[.24,.16,.22],fog:[1.1,.02,.2,.80],cloud:0,bloom:.42,vig:.36,tint:[1.02,1.0,.96,.3]},
  quarto:{sun:[-.40,.64,1.05],sunC:[.90,.80,.62],sky:[.46,.47,.56],gnd:[.36,.30,.26],fogC:[.20,.18,.32],fog:[1.1,.02,.2,.80],cloud:0,bloom:.42,vig:.36},
  farmacia:{sun:[-.42,.66,1.05],sunC:[.90,.84,.66],sky:[.46,.52,.50],gnd:[.32,.32,.26],fogC:[.14,.22,.22],fog:[1.1,.02,.2,.80],cloud:0,bloom:.4,vig:.36},
  escola:{sun:[-.42,.66,1.05],sunC:[1.0,.82,.56],sky:[.50,.46,.50],gnd:[.40,.30,.24],fogC:[.18,.16,.30],fog:[1.1,.02,.2,.80],cloud:0,bloom:.5,vig:.34,tint:[1.02,1.0,.97,.3]},
  escola_n:{sun:[-.42,.66,1.05],sunC:[.20,.24,.46],sky:[.16,.18,.34],gnd:[.12,.11,.20],fogC:[.08,.08,.18],fog:[1.1,.02,.3,.80],cloud:0,bloom:.5,vig:.55,tint:[.94,.98,1.08,.3]},
  rua:{sun:[-.42,.62,1.0],sunC:[1.0,.83,.60],sky:[.42,.48,.57],gnd:[.38,.33,.27],fogC:[.86,.90,.90],fog:[1.05,.035,.46,.68],cloud:.2,bloom:.38,vig:.28},
  praca:{sun:[-.42,.62,1.0],sunC:[1.0,.82,.58],sky:[.43,.48,.56],gnd:[.38,.34,.25],fogC:[.90,.90,.84],fog:[1.05,.035,.46,.68],cloud:.2,bloom:.4,vig:.28},
  aeroporto:{sun:[-.40,.62,1.0],sunC:[1.0,.84,.60],sky:[.43,.49,.57],gnd:[.36,.34,.25],fogC:[.84,.92,.92],fog:[1.05,.035,.46,.68],cloud:.2,bloom:.38,vig:.26},
  colina:{sun:[-.55,.6,.82],sunC:[1.02,.78,.50],sky:[.40,.44,.56],gnd:[.36,.29,.25],fogC:[.96,.93,.9],fog:[1.1,.03,.3,.7],cloud:.12,bloom:.42,vig:.26,tint:[1.04,.99,.92,.6]},
  tunel:{sun:[-.3,.6,1.1],sunC:[.05,.05,.085],sky:[.115,.11,.175],gnd:[.07,.06,.085],fogC:[.02,.015,.03],fog:[1.1,.05,.7,1.0],cloud:0,bloom:.6,vig:.7},
  noite:{sun:[-.45,.5,1.0],sunC:[.20,.27,.52],sky:[.17,.21,.42],gnd:[.17,.12,.14],fogC:[.12,.14,.32],fog:[1.1,.03,.4,.86],cloud:0,bloom:.62,vig:.5},
  cratera:{sun:[-.55,.5,.85],sunC:[.74,.58,.70],sky:[.27,.25,.50],gnd:[.24,.17,.33],fogC:[.3,.16,.42],fog:[1.15,.03,.34,.74],cloud:0,bloom:.5,vig:.5},
  feira:{sun:[-.55,.55,.85],sunC:[.82,.62,.54],sky:[.29,.25,.46],gnd:[.28,.18,.28],fogC:[.34,.14,.36],fog:[1.15,.03,.32,.74],cloud:0,bloom:.52,vig:.48},
  jardim:{sun:[-.55,.5,.85],sunC:[.72,.66,.70],sky:[.24,.28,.54],gnd:[.19,.20,.38],fogC:[.2,.18,.46],fog:[1.15,.03,.32,.74],cloud:0,bloom:.5,vig:.48},
  deserto:{sun:[-.7,.45,.62],sunC:[1.02,.66,.50],sky:[.32,.24,.44],gnd:[.34,.19,.22],fogC:[.5,.2,.32],fog:[1.15,.03,.34,.72],cloud:0,bloom:.48,vig:.44},
  piramide:{sun:[-.4,.6,1.0],sunC:[.36,.30,.58],sky:[.27,.20,.48],gnd:[.22,.12,.33],fogC:[.18,.06,.32],fog:[1.15,.03,.4,.84],cloud:0,bloom:.7,vig:.55}};
function luxFor(){ const S=G.S, tod=STORY.tod(G.key), k=tod.lux?tod.lux:tod.night?(LUX[G.key+'_n']?G.key+'_n':'noite'):LUX[G.key]?G.key:'day', L=LUX[k], E=R3.env, D=R3.cam.D; for(const q of ['sun','sunC','sky','gnd','fogC','cloud','bloom','vig']) E[q]=L[q]; E.tint=L.tint||[1,1,1,0]; E.fog=[D*1.0+7*L.fog[0],L.fog[1],L.fog[2],L.fog[3]]; const maj=Math.max(VP.w,VP.h)/2/(G.cam.s*S3); E.foc=[D,maj*.62,1.15/maj,SE*.85]; E.dof=.92; E.wind=[S.wind?S.wind.low[0]:1,S.wind?S.wind.low[1]:0,S.cave?0:.62*(G.gust||1),S.cave?0:1.1*(G.gust||1)]; E.t=G.t;
  // lamps: the nearest ones to the middle of the picture, and the lantern in her hand
  const lit=[], M=G.M, c=R3.cam.T; if(tod.night||S.cave||S.space) for(const o of G.props){ const Ls=o.lampsNow?o.lampsNow(G):(o.lamps||[]).concat(o.lampsIf?o.lampsIf():[]); for(const q of Ls) lit.push(q); } for(const q of G.lights||[]){ const r=typeof q.r==='function'?q.r(G):q.r; if(r>0) lit.push([q.x(),q.y(),(q.z||1)*ZK,q.col||'#ffd890',r/30*(q.k||1)]); }
  if(S.cave&&M&&!M.hidden){ const on=STORY.lantern(); lit.push([M.x+.25,M.y+.25,.75,on?'#fff0a0':'#8f9ad0',on?4.6+Math.sin(G.t*9)*.12:1.8,on?1.5:.6]); } const tr=G.track; if(S.cave&&tr&&tr!==M) lit.push([tr.x,tr.y,1,'#fff0a0',5.2,1.5]);
  lit.sort((a,b)=>Math.hypot(a[0]-c[0],a[1]-c[1])-Math.hypot(b[0]-c[0],b[1]-c[1])); E.lights=lit.slice(0,10).map(q=>{ const k=R3.col(q[3]), m=q[5]||1; return [q[0],q[1],q[2],q[4],k[0]*m,k[1]*m,k[2]*m]; }); E.noGhost=0; if(G.stage) STAGE.light(G,E); }
const over=on=>{ if(over.on!==on){ over.on=on; cv.style.opacity=on?'':'0'; } }; // an empty canvas is not even shown
function render(cold){ if(!G.S||!G.bounds) return; const l=G.lay, d=l.dpr, S=G.S;
  const need2d=G.bubbles.length>0||!!(G.mini&&G.mini.draw)||!!window.__dbgGrid;
  if(window.__norender){ if(G.stage) STAGE.place(G); return; }
  const sx=G.shake&&G.t-G.shake.t<G.shake.d?Math.sin(G.t*47)*G.shake.a*(1-(G.t-G.shake.t)/G.shake.d):0; if(sx||G._sx) applyCam(sx); G._sx=sx; if(G.stillDirty) restill(); else if(G.zoomT&&!GS&&G.t-G.zoomT>.3){ G.zoomT=0; if(R3.coarse()) restill(1); } luxFor(); // (once the fingers have finished zooming, everything is cut again to the size it now has)
 
  const p=R3.begin(); RN++; const lite=PACE.lite&&!G.stage; for(const o of G.props) if(o.D&&(o.r>280||inView(o.x,o.y,(o.r||60)+110))){ const w=worth(o); if(w===1&&lite){ if(RN+o._rm[5]&1&&R3.again(o,0,0,0)) continue; R3.mark(); G.dt*=2; o.D(p,G); G.dt*=.5; R3.keep(o,0,0,0); } else if(w){ if(w>1) R3.mark(); o.D(p,G); if(w>1) R3.learn(o._rm,o.x,o.y); } }
  for(const e of G.ents) if(e!==G.M&&!e.hidden&&(e.far||inView(e.x,e.y,e.vr||150))){ const w=worth(e), z=(e.z||0)*ZK; if(w===1&&lite){ if(RN+e._rm[5]&1&&R3.again(e,e.x,e.y,z)) continue; R3.mark(); G.dt*=2; drawEnt(p,e); G.dt*=.5; R3.keep(e,e.x,e.y,z); } else if(w){ if(w>1) R3.mark(); drawEnt(p,e); if(w>1) R3.learn(e._rm,e.x,e.y); } } signs(p); PILOT.draw3(p); if(G.M&&!G.M.hidden) R3.ghost(()=>drawEnt(p,G.M));
  FX.draw(p,G); AMB.draw(p,G); if(S.space) MINI2.over(p,G); if(G.ch===3) MINI3.over(p,G); if(G.mini&&G.mini.d3) G.mini.d3(p,G); UI.got3(p,G); if(G.stage) STAGE.draw(p,G); R3.frame();
  if(cvDirty||need2d||cold||ICE){ ctx.setTransform(1,0,0,1,0,0); ctx.clearRect(0,0,cv.width,cv.height); cvDirty=need2d; if(cold) ctx.drawImage(glc,0,0,cv.width,cv.height); }
  if(!!cold!==!!ICE){ ICE=cold?1:0; stage.classList.toggle('still',!!cold); } over(need2d||!!cold);
  if(need2d){ ctx.setTransform(d,0,0,d,0,0);
    if(window.__dbgGrid&&G.grid){ const g=G.grid; for(let j=0;j<g.H;j++) for(let i=0;i<g.W;i++){ const q=toScr((i+.5)/g.R,(j+.5)/g.R,0); ctx.fillStyle=g.ok[j*g.W+i]?'rgba(0,200,0,.5)':'rgba(255,0,0,.55)'; ctx.fillRect(q[0]-2,q[1]-1.2,4,2.4); } for(const h of G.hots){ const a=h.ent?[h.ent.x,h.ent.y,(h.ent.z||0)+(h.hz||1)]:h.at; const q=toScr(a[0],a[1],a[2]||0); ctx.strokeStyle='#00f'; ctx.lineWidth=1.5; ctx.beginPath(); ctx.arc(q[0],q[1],hitR(h,q[2]),0,TAU); ctx.stroke(); } }
    FX.screen(ctx,G); if(G.mini&&G.mini.draw) G.mini.draw(ctx,G); } }

// ---------- when nothing has been touched for a while, the things that can be used give a small, quiet glint ----------
function hints(dt){ const M=G.M; if(G.busy||G.mini||UI.modal()||M.moving||GS||G.pending||WP){ G.idle=0; return; } G.idle=(G.idle||0)+dt; if(G.idle<7) return; G.hintT=(G.hintT==null?0:G.hintT)-dt; if(G.hintT>0) return; G.hintT=5.2;
  const L=[]; for(const h of G.hots){ if(h.when&&!h.when()||h.nohint) continue; const a=h.ent?[h.ent.x,h.ent.y,(h.ent.z||0)+(h.hz||1.05)*1.75+.55]:[h.at[0],h.at[1],(h.at[2]||0)+.5], q=toScr(a[0],a[1],a[2]); if(h.ent&&h.ent.hidden||q[0]<14||q[1]<14||q[0]>VP.w-14||q[1]>VP.h-14) continue; L.push({a,d:Math.hypot(a[0]-M.x,a[1]-M.y),h}); }
  L.sort((p,q)=>p.d-q.d); L.slice(0,9).forEach((o,i)=>{ const go=()=>{ if(!G.idle||G.busy) return; if(o.h.exit){ const T=G.trails.find(t=>t.x===o.h.exit); for(let k=0;k<3;k++) G.timers.push({t:G.t+k*.22,res:()=>FX.glint(o.a[0]+(T?T.ax*k*.8:0),o.a[1]+(T?T.ay*k*.8:0),.3,'#fff6d0')}); } else FX.glint(o.a[0],o.a[1],o.a[2]*ZK,'#fff2b8'); }; G.timers.push({t:G.t+i*.16,res:go}); }); }

// ---------- one finger walks and looks around; two fingers zoom ----------
const PT=new Map(); let GS=null;
function zoomAt(mx,my,k,dx,dy){ const C=G.cam, a=flatW(mx-dx,my-dy), p=P2(a[0],a[1],0); C.s=clamp(C.s*k,G.smin,G.smax); applyCam(); const b=flatW(mx,my), q=P2(b[0],b[1],0); C.cx+=p[0]-q[0]; C.cy+=p[1]-q[1]; clampCam(); applyCam(); G.uz=clamp(C.s/sPlay(),.4,2); G.zoomT=G.t; C.hold=G.t+1e9; }
// a finger that stays down leads the way: she keeps walking towards it
function followFinger(){ const g=GS, M=G.M; if(G.busy||G.mini||!g||g.x==null) return; if(G.t-(g.ft||0)<.16) return; g.ft=G.t; const w=toWorld(g.x,g.y), t=nearestOk(w[0],w[1],2.2); if(!t||Math.hypot(t[0]-M.x,t[1]-M.y)<.3) return; G.pending=null; G.cam.hold=0; walkTo(M,t[0],t[1],null); if(Math.hypot(t[0]-M.x,t[1]-M.y)>4.2) M.run=1; }
// closer and further with the keys: she stays in the middle
function zoomKeys(k){ const C=G.cam; C.s=clamp(C.s*k,G.smin,G.smax); G.uz=clamp((G.uz||1)*k,.4,2); clampCam(); applyCam(); G.zoomT=G.t; }
const blocked=()=>!!WP||UI.modal();
// a finger that has just closed a talk or a menu is nobody's until it is lifted
cv.addEventListener('pointerdown',e=>{ AUDIO.resume(); if(G.screen!=='play'||blocked()) return; e.preventDefault(); if(!G.mini&&performance.now()-UI.shutAt<340) return; if(e.isPrimary){ PT.clear(); GS=null; } const x=e.clientX, y=e.clientY; if(G.mini&&G.mini.down){ G.mini.down(x,y,e.pointerId); try{ cv.setPointerCapture(e.pointerId); }catch(err){} return; } PT.set(e.pointerId,{x,y}); try{ cv.setPointerCapture(e.pointerId); }catch(err){}
  G.vel=null; G.idle=0; G.hintT=0; if(PT.size===1){ const now=performance.now(); GS={k:'tap',x0:x,y0:y,x,y,vx:0,vy:0,tm:now,tm0:now,hot:hits(x,y).length>0||!!roadAt(toWorld(x,y),x,y)}; } else if(PT.size===2){ const [a,b]=[...PT.values()]; GS={k:'pinch',d:Math.hypot(a.x-b.x,a.y-b.y)||1}; } });
cv.addEventListener('pointermove',e=>{ if(G.mini&&G.mini.move){ G.mini.move(e.clientX,e.clientY,e.pointerId); return; } const p=PT.get(e.pointerId); if(!p||!GS) return; const x=e.clientX, y=e.clientY, dx=x-p.x, dy=y-p.y; p.x=x; p.y=y; const C=G.cam;
  if(GS.k==='pinch'){ if(PT.size<2) return; const [a,b]=[...PT.values()], d=Math.hypot(a.x-b.x,a.y-b.y)||1, mx=(a.x+b.x)/2, my=(a.y+b.y)/2, zz=d/GS.d; GS.d=d; zoomAt(mx,my,zz,mx-(GS.mx==null?mx:GS.mx),my-(GS.my==null?my:GS.my)); GS.mx=mx; GS.my=my; return; }
  GS.x=x; GS.y=y; if(GS.k==='tap'&&Math.hypot(x-GS.x0,y-GS.y0)>16&&!G.mini) GS.k='pan';
  if(GS.k==='pan'){ C.cx-=dx/C.s; C.cy-=dy/C.s; clampCam(); applyCam(); const now=performance.now(), dm=Math.max(4,now-GS.tm); GS.vx=GS.vx*.5+dx/dm*500; GS.vy=GS.vy*.5+dy/dm*500; GS.tm=now; C.hold=G.t+1e9; } });
const lift=e=>{ if(G.mini&&G.mini.up) G.mini.up(e.clientX,e.clientY,e.pointerId); if(!PT.delete(e.pointerId)||!GS) return; const g=GS; if(g.k==='pinch'&&PT.size===1){ GS={k:'pan',vx:0,vy:0,tm:performance.now()}; return; } if(PT.size) return; GS=null;
  if(g.k==='tap'){ if(e.type==='pointerup') tap(e.clientX,e.clientY); return; } if(g.k==='follow') return; if(g.k==='pan'&&performance.now()-g.tm<90&&Math.hypot(g.vx,g.vy)>120) G.vel={x:g.vx,y:g.vy}; };
cv.addEventListener('pointerup',lift); cv.addEventListener('pointercancel',lift); cv.addEventListener('lostpointercapture',e=>{ if(PT.delete(e.pointerId)&&!PT.size) GS=null; });
addEventListener('orientationchange',()=>{ PT.clear(); GS=null; });
cv.addEventListener('wheel',e=>{ if(G.screen!=='play'||blocked()) return; e.preventDefault(); zoomAt(e.clientX,e.clientY,Math.exp(-e.deltaY*(e.ctrlKey?.01:.0015)),0,0); },{passive:false});
// what a tap lands on: the mini game, a person or a thing that can be used, Marina herself, or the ground
const hitR=(h,f)=>clamp((h.r||26)*G.lay.s*(f||1)*.95,30,74);
function hits(x,y){ const out=[]; for(const h of G.hots){ if(h.when&&!h.when()||h.ent&&h.ent.hidden||h.exit&&!h.sign) continue; const a=h.ent?[h.ent.x,h.ent.y,(h.ent.z||0)+(h.hz||1)]:h.at, q=toScr(a[0],a[1],a[2]||0), r=hitR(h,q[2]); let d=Math.hypot(x-q[0],y-q[1]);
    if(h.ent&&!h.ent.flat){ const f=toScr(h.ent.x,h.ent.y,(h.ent.z||0)+.1), hd=toScr(h.ent.x,h.ent.y,(h.ent.z||0)+(h.hz||1)*1.9), ty=clamp(y,Math.min(hd[1],f[1]),Math.max(hd[1],f[1])); d=Math.min(d,Math.hypot((x-f[0])*1.05,y-ty)*1.12); }   // the whole body of a person answers
    if(d<r) out.push({h,d:d/r-(h.ent?.12:0),k:a[0]+a[1]}); }
  out.sort((p,q)=>p.d-q.d||q.k-p.k); return out; }
function tap(x,y){ if(G.mini&&G.mini.tap){ G.mini.tap(x,y); return; } if(G.busy) return; G.cam.hold=0; const M=G.M, H=hits(x,y), w=toWorld(x,y);
  const q0=toScr(M.x,M.y,.2), q1=toScr(M.x,M.y,2.3), onHer=Math.abs(x-q0[0])<Math.max(18,15*G.lay.s)&&y<q0[1]+8&&y>q1[1]-6;
  if(H.length&&(!onHer||H[0].d<.45)){ interact(H[0].h); return; }
  if(onHer&&!M.moving){ run(STORY.think); return; }
  const rd=roadAt(w,x,y); if(rd){ interact(rd); return; }
  const t=nearestOk(clamp(w[0],-.5,G.S.W+.5),clamp(w[1],-.5,G.S.H+.5),3); if(!t||Math.hypot(t[0]-w[0],t[1]-w[1])>3.4){ FX.ring(w[0],w[1],false); AUDIO.sfx('tick'); return; }
  FX.ring(t[0],t[1],true); G.pending=null; walkTo(M,t[0],t[1],null); AUDIO.sfx('step'); }
// walk up to something, look at it, then use it
function standFor(h){ if(h.stand) return h.stand; const a=h.ent?[h.ent.x,h.ent.y]:h.at, M=G.M, dx=M.x-a[0], dy=M.y-a[1], l=Math.hypot(dx,dy)||1, R=h.reach||(h.ent?.95:1);
  const I=TERR.grid(G.S.L), firm=(x,y)=>[[0,0],[.5,0],[-.5,0],[0,.5],[0,-.5]].every(([u,v])=>I.land(Math.floor(x+u),Math.floor(y+v)));
  // two people who talk stand side by side on the screen: nobody hides behind a tall hat (and the place has to be within reach)
  if(h.ent){ const C=[]; for(let i=-7;i<=7;i++){ const k=i*.4, g=Math.atan2(dy,dx)+k, s=(Math.cos(g)+Math.sin(g))*.707, p=[a[0]+Math.cos(g)*R,a[1]+Math.sin(g)*R]; if(walkable(p[0],p[1])&&firm(p[0],p[1])) C.push([Math.abs(k)*.5+(s<0?1.7:1.2)*Math.max(0,Math.abs(s)-.4),p]); } C.sort((a,b)=>a[0]-b[0]); for(const [,p] of C.slice(0,3)){ const r=findPath(M.x,M.y,p[0],p[1]); if(r&&r.reached||Math.hypot(M.x-p[0],M.y-p[1])<.3) return p; } }
  for(const strict of [1,0]) for(const k of [0,.5,-.5,1,-1,1.6,-1.6,2.4,-2.4,3.1]){ const ang=Math.atan2(dy,dx)+k, p=[a[0]+Math.cos(ang)*R,a[1]+Math.sin(ang)*R]; if(walkable(p[0],p[1])&&(!strict||firm(p[0],p[1]))) return p; } return nearestOk(a[0],a[1],2.5)||[M.x,M.y]; }
function interact(h){ const st=standFor(h), M=G.M, a=h.ent?[h.ent.x,h.ent.y]:h.at; G.pending=h; FX.spark(a[0],a[1],(a[2]||0)+(h.ent?1.2:.4));
  const go=()=>{ if(G.pending!==h) return; G.pending=null; faceTo(M,a); if(h.ent&&!h.ent.noturn) faceTo(h.ent,[M.x,M.y]); run(()=>h.use(h.ent)); };
  if(Math.hypot(M.x-st[0],M.y-st[1])<.25) go(); else walkTo(M,st[0],st[1],ok=>{ if(ok||Math.hypot(M.x-st[0],M.y-st[1])<1.2) go(); else { G.pending=null; run(async()=>{ await A.say('marina',STORY.cant()); }); } }); }
// a little scene interrupts the walk; if Marina was on her way to something, she carries on once the scene is over
function run(fn){ if(!fn) return; const pend=G.M.path&&G.pending?G.pending:null, key=G.key; G.busy++; G.M.path=null; UI.bag(false); let p; try{ p=Promise.resolve(fn()); }catch(e){ p=Promise.reject(e); }
  return p.catch(e=>{ console.error(e); }).finally(()=>{ G.busy=Math.max(0,G.busy-1); if(!G.busy){ UI.bag(true); persist();
    if(pend&&G.pending===pend){ G.pending=null; if(G.key===key&&G.hots.includes(pend)&&(!pend.when||pend.when())&&!G.mini&&!UI.dlg) setTimeout(()=>{ if(!G.busy&&!G.pending&&!G.M.path) interact(pend); },120); } } }); }
A.run=run;

// ---------- places ----------
function enter(key,entry,o){ o=o||{}; const s=WORLD.level(key), at0=o.pos||s.entries[entry]||s.entries.mapa; STORY.fix(key,at0); G.S=s; G.key=key; G.L=s.L; G.w=s.w; G.bounds=TERR.bounds(s.L); G.fx=[]; G.bubbles=[]; G.lights=[]; G.track=null; G.mini=null; G.stage=null; G.pending=null; if(!G.inRide) SAVE.sec=key;
  if(!s.space){ const I=TERR.grid(s.L), wet=(x,y)=>[[0,0],[.8,0],[-.8,0],[0,.8],[0,-.8]].some(([a,b])=>I.wet(Math.floor(x+a),Math.floor(y+b)));
    s.props=s.props.flatMap(p=>(p.t==='tree'&&wet(p.at[0],p.at[1]))?[]:[p]); }
  if(s.space){ const I=TERR.grid(s.L), D=[[0,0]]; for(let k=0;k<8;k++){ const c=Math.cos(k*Math.PI/4), n=Math.sin(k*Math.PI/4); D.push([c*.6,n*.6],[c*1.2,n*1.2]); }
    const ok=(x,y)=>D.every(d=>'gm'.includes(I.at(Math.floor(x+d[0]),Math.floor(y+d[1]))));
    const C=[]; for(let i=-12;i<=12;i++) for(let j=-12;j<=12;j++) C.push([i*.25,j*.25]); C.sort((p,q)=>Math.hypot(...p)-Math.hypot(...q));
    s.props=s.props.flatMap(p=>{ if(p.t!=='tree'&&p.t!=='tree2') return [p]; const d=C.find(d=>ok(p.at[0]+d[0],p.at[1]+d[1])); return d?[{...p,at:[p.at[0]+d[0],p.at[1]+d[1]]}]:[]; }); }
  G.props=s.props.map(p=>PROP.make(p,s,G)).filter(Boolean); G.props.sort((a,b)=>a.key-b.key); G.decks=G.props.filter(p=>p.deck); { const Q=G.decks.filter(p=>p.lift); G.lifts=Q.length?Q:null; G.liftMax=Math.max(0,...Q.map(p=>p.lift)); }
  const M=G.M||(G.M=ent({id:'marina',look:'marina',spd:2.5,rad:.22,spring:1})); M.look=HERLOOK(); M.path=null; M.hidden=!!o.hideM; M.mode='idle'; M.z=0;
  G.ents=[M].concat(STORY.people(key,G).map(ent),FAUNA.spawn(key,G).map(ent),ALIEN.spawn(key).map(ent),ALIEN3.spawn(key).map(ent)); for(const e of G.ents){ if(e.spring) PPL.springs(e,0,G,true); if(e.face&&e!==M) setFace(e,e.face[0],e.face[1]); if(e.mode==='work'||e.mode==='sit'||e.mode==='kite') e.home=e.mode; }
  if(G.ch<4) for(const e of G.ents) if(e.talk&&e.sign==null&&e!==M&&PPL.LOOKS[e.look]) e.sign=1;
  G.hots=STORY.spots(key,G); for(const n of G.ents) if(n.talk) G.hots.push({id:n.id,ent:n,r:n.hr||26,hz:n.hz||1.05,use:n.talk,when:n.canTalk});
  for(const x of s.exits) G.hots.push({id:'exit:'+x.to,at:[x.at[0],x.at[1],.3],r:34,reach:.2,stand:x.at,exit:x,use:()=>STORY.exit(x)});
  for(const x of s.exits){ let b=null, bd=4.2; for(const q of s.props){ if(q.t!=='sign'&&q.t!=='sign2'&&q.t!=='csign') continue; const d=Math.hypot(q.at[0]-x.at[0],q.at[1]-x.at[1]); if(d<bd){ bd=d; b=q; } } if(b) G.hots.push({id:'placa:'+x.to,sign:1,at:[b.at[0],b.at[1],1.35],r:24,stand:x.at,exit:x,nohint:1,use:()=>STORY.exit(x)}); }
  if(STORY.ready) STORY.ready(); buildGrid(); let e=at0; M.x=e[0]; M.y=e[1]; if(!walkable(M.x,M.y)){ const q=nearestOk(M.x,M.y,3); if(q){ M.x=q[0]; M.y=q[1]; } }
  if(o.pos&&!STORY.island(key,M.x,M.y)){ const h=s.entries.mapa, p=findPath(M.x,M.y,h[0],h[1]); if(!p||!p.reached){ e=h; M.x=h[0]; M.y=h[1]; } } const dir=e[2]||'y'; setFace(M,dir.includes('x')?(dir[0]==='-'?-1:1):0,dir.includes('y')?(dir[0]==='-'?-1:1):0);
  if(!G.inRide){ SAVE.sec=key; SAVE.pos=[+M.x.toFixed(2),+M.y.toFixed(2)]; } G.trails=s.exits.map(x=>trailFor(s,x)).filter(Boolean); outs(s); PILOT.arrived();
  for(const n of G.ents) if(n.placeNear){ const q=nearestOk(M.x-.7,M.y+.6,2)||nearestOk(M.x,M.y,2)||[M.x,M.y]; n.x=q[0]; n.y=q[1]; n.path=null; if(o.hideM){ n.hidden=true; n.hold=1; } }
  const tin=!o.pos&&entry&&G.trails.find(t=>t.x.to===entry); if(tin&&!o.noWalkIn){ const x0=M.x, y0=M.y; M.x=tin.ax?tin.b0+tin.ax*1.5:tin.c; M.y=tin.ay?tin.b0+tin.ay*1.5:tin.c;
    // she stops when the sign is behind her, and the way back too
    let sx=x0, sy=y0; const X=tin.x, far=X.post==null?2.3:Math.max(2.3,.4-X.post); while(-outOf(X,sx,sy)[0]<far&&walkable(sx-X.out[0]*.1,sy-X.out[1]*.1)){ sx-=X.out[0]*.1; sy-=X.out[1]*.1; } M.path=[[sx,sy]]; M.run=0; }
  G.bounds=TERR.bounds(s.L); s._trails=G.trails; LAND.build(s,G.trails,G.props); G.idle=0; G.uz=o.moment?G.uz||1:1; G.fr=null; G.dlgOff=0;
  G.cam.s=o.s||G.cam.s0||sPlay()*(G.uz||1); limits(); focus(M.x,M.y,.95); G.cam.hold=0; G.zoomT=0; restill(); AMB.reset(G); paint(s.cave?'#08050c':s.space?(BIOME[s.biome].sky||['#120c2e'])[0]:s.sky?'#8fd0f6':BIOME[s.biome].sea2); PACE.rest(1200);
  if(o.setup) o.setup(); AUDIO.playSong(STORY.music(key)); UI.hud(true); persist(); }
G.enter=enter; A.rebuild=()=>{ buildGrid(); G.stillDirty=1; }; A.reraster=()=>{ G.stillDirty=1; }; A.ground=()=>{ LAND.build(G.S,G.trails,G.props); G.stillDirty=1; };
A.travel=(key,entry,o)=>new Promise(res=>{ const M=G.M, q=toScr(M.x,M.y,.6); wipe(()=>{ enter(key,entry,o); },STORY.wipeCol(key),q[0],q[1],()=>{ res(); if(!(o&&o.quiet)) run(()=>STORY.arrive(key,entry)); }); });
A.pos=()=>[G.M.x,G.M.y]; A.here=()=>G.key; A.ents=()=>G.ents; A.props=()=>G.props; A.prop=id=>G.props.find(p=>p.id===id);
A.add=o=>{ const e=ent(o); G.ents.push(e); if(e.talk) G.hots.push({id:e.id,ent:e,r:e.hr||26,hz:e.hz||1.05,use:e.talk,when:e.canTalk}); return e; };
A.remove=id=>{ G.ents=G.ents.filter(e=>e.id!==id); G.hots=G.hots.filter(h=>h.id!==id); };
A.shake=(a,d)=>{ G.shake={t:G.t,a:a||3,d:d||.4}; };
A.light=L=>{ (G.lights||(G.lights=[])).push(L); };
A.toScr=toScr; A.walkable=walkable;

// ---------- flags, things in the bag, secrets ----------
A.F=new Proxy({},{get:(t,k)=>SAVE?SAVE.F[k]:undefined,set:(t,k,v)=>{ if(SAVE) SAVE.F[k]=v; return true; }});
A.has=(k,n)=>((SAVE.inv[k]|0)>=(n||1)); A.count=k=>SAVE.inv[k]|0;
A.give=async(k,n,o)=>{ n=n||1; SAVE.inv[k]=(SAVE.inv[k]|0)+n; UI.inv(); persist(); if(!(o&&o.quiet)) await UI.got(k,n); };
A.take=(k,n)=>{ SAVE.inv[k]=Math.max(0,(SAVE.inv[k]|0)-(n||1)); if(!SAVE.inv[k]) delete SAVE.inv[k]; UI.inv(); persist(); };
A.egg=async(id)=>{ if(SAVE.eggs[id]) return false; SAVE.eggs[id]=1; persist(); AUDIO.sfx('secret'); UI.toast('Segredo encontrado!',T_('{n} de {m}',{n:Object.keys(SAVE.eggs).length,m:STORY.EGGS})); return true; };
A.talked=id=>(SAVE.talk[id]=(SAVE.talk[id]|0)+1);
A.save=()=>persist(true); A.G=G;

// ---------- the circle of paper that closes over the screen and opens somewhere else ----------
let WP=null;
function wipe(fn,col,x,y,after){ if(WP) return; WP={fn,after,col,x:x==null?VP.w/2:x,y:y==null?VP.h/2:y,t0:performance.now(),ph:0}; wipeC.classList.add('on'); }
function drawWipe(now){ if(!WP) return; const d=Math.min(2,G.lay.dpr), W=VP.w, H=VP.h, pw=Math.round(W*d), ph=Math.round(H*d); if(wipeC.width!==pw||wipeC.height!==ph){ wipeC.width=pw; wipeC.height=ph; } const c=wctx, far=(x,y)=>Math.max(Math.hypot(x,y),Math.hypot(W-x,y),Math.hypot(x,H-y),Math.hypot(W-x,H-y))+4;
  c.setTransform(d,0,0,d,0,0); c.globalCompositeOperation='source-over'; c.clearRect(0,0,W,H); c.fillStyle=WP.col;
  if(WP.ph===0){ const u=Math.min(1,(now-WP.t0)/340), e=u*u*(3-2*u); c.beginPath(); c.arc(WP.x,WP.y,far(WP.x,WP.y)*e,0,TAU); c.fill(); if(u>=1){ c.fillRect(0,0,W,H); const f=WP.fn; WP.fn=null; WP.ph=1; try{ f(); }catch(e){ console.error(e); } WP.t0=performance.now()+120; WP.x=VP.w/2; WP.y=VP.h/2; if(G.M&&G.screen==='play'){ const q=toScr(G.M.x,G.M.y,.6); WP.x=q[0]; WP.y=q[1]; } } }
  else { const u=clamp((now-WP.t0)/440,0,1), e=u*u*(3-2*u); c.fillRect(0,0,W,H); c.globalCompositeOperation='destination-out'; c.beginPath(); c.arc(WP.x,WP.y,far(WP.x,WP.y)*e,0,TAU); c.fill(); c.globalCompositeOperation='source-over'; if(u>=1){ const a=WP.after; WP=null; wipeC.classList.remove('on'); wipeC.width=wipeC.height=1; a&&a(); } } }
A.wipe=(fn,col)=>new Promise(res=>wipe(fn,col||'#232a5c',null,null,res));

// ---------- starting, continuing ----------
G.newGame=(n)=>{ if(!ready3()) return; useChapter(n||CH); if(STORY.begin) STORY.begin(); SAVE=fresh(); SAVE.seen[STORY.START]=1; persist(); G.screen='play'; enter(STORY.START,'start'); run(STORY.opening); };
G.cont=(n)=>{ if(!ready3()) return; useChapter(n||CH); if(!SAVE) return G.newGame(CH); if(STORY.begin) STORY.begin(); G.screen='play'; const ok=!!WORLD.S[SAVE.sec]; enter(ok?SAVE.sec:STORY.START,ok?null:'start',ok?{pos:SAVE.pos}:null); run(()=>STORY.resume()); };
G.hasSave=(n)=>{ const s=(!n||n===CH)?SAVE:store.get(CHS[n].key,null); return !!(s&&s.F&&Object.keys(s.F).length); };
G.toTitle=()=>{ persist(); const n=G.ch; G.screen='title'; G.busy=0; G.pending=null; UI.hud(false); if(G.M) G.M.path=null; LIVRO.open(n); };
G.goto=(key)=>wipe(()=>{ enter(key,'mapa'); },STORY.wipeCol(key),null,null,()=>run(()=>STORY.arrive(key,'mapa')));
G.SAVE=()=>SAVE; G.wipeBusy=()=>!!WP; document.addEventListener('visibilitychange',()=>{ if(document.hidden&&G.screen==='play') persist(); });
// starting: the name of the game and the marks of the paws, only until the book of photographs is on the table; the toys and the
// graphics card get ready afterwards, while one looks at it (and whoever goes into a chapter before that waits with the kitten)
let ok3=false, up=false, no3=false; const splash=$('boot'), clearSplash=()=>{ if(!splash) return; splash.classList.add('off'); setTimeout(()=>splash.remove(),350); };
const boot=()=>{ useChapter(1); layout(); LIVRO.open(0); LIVRO.frame(.016); requestAnimationFrame(()=>{ clearSplash(); setTimeout(ready3,window.__noq?0:120); }); };
function ready3(){ if(ok3||no3) return ok3; ok3=R3.init(glc); if(!ok3){ no3=true; clearSplash(); UI.no3d(); return false; }
  PACE.init({mob:R3.MOB,on:dress,held:l=>store.set('marina_gfx2',{c:l.c})}); store.del('marina_gfx'); layout();
  R3.onRestore.push(()=>{ LIVRO.restore(); if(!G.S) return; ICE=0; layout(); LAND.build(G.S,G.trails,G.props); G.stillDirty=1; UI.repaint&&UI.repaint(); });
  // a phone may take the graphics away while the page sleeps; if it never gives them back, open the page again (the game is saved)
  glc.addEventListener('webglcontextlost',()=>{ persist(true); let n=0; const iv=setInterval(()=>{ if(document.hidden) return; if(!R3.gl||!R3.gl.isContextLost()) clearInterval(iv); else if(++n>7){ clearInterval(iv); location.reload(); } },1000); });
  return true; }
for(const ev of ['pointerdown','keydown']) document.addEventListener(ev,()=>{ AUDIO.resume(); LIVRO.wake(); },{capture:true,once:true});
// some telephones only let a page sing when the finger leaves the glass, and take its voice away after a call
for(const ev of ['pointerup','touchend','click','keydown']) document.addEventListener(ev,()=>AUDIO.resume(),{capture:true,passive:true});
const start=()=>{ I18N.mark(); R3.tr=T_; R3.onSheet=()=>{ G.stillDirty=1; }; up=true; requestAnimationFrame(t=>{ G.last=t; frame(t); });
  // another language: the signs of the place are painted again, and so is whatever is open
  I18N.after.push(()=>{ if(ok3) R3.relabel(); G.stillDirty=1; ICE=0; UI.relang(); });
  // the letters, and the photographs that are seen first
  let went=0; const go=()=>{ if(!went++) boot(); }, wide=innerWidth>innerHeight, look=k=>{ const im=$('foto_'+k); return im&&im.decode?im.decode().catch(()=>{}):null; }; Promise.all([I18N.fonts(),look('capa'),look(wide?'mesa_l':'mesa_p')]).then(go); setTimeout(go,1800); };
requestAnimationFrame(()=>setTimeout(start,0));
window.__G={get ready3(){ return ok3; },prepare:ready3,peek,outOf,nearestOk,zoomKeys,G,A,STORY,WORLD,UI,FX,LAND,PROP,PPL,FAUNA,MINI,MINI2,MINI3,ALIEN,ALIEN3,CITY,MONUM,PROP3,interact,get SAVE(){ return SAVE; },get WP(){ return WP; },enter,toScr,toWorld,findPath,walkable,tap,run,hits,persist,AUDIO,ART3,PROP2:(typeof PROP2!=="undefined"?PROP2:null),R3,BAHIA,PROP4,ALIEN4,URB:(typeof URB!=='undefined'?URB:null),PROP5:(typeof PROP5!=='undefined'?PROP5:null),ALIEN5:(typeof ALIEN5!=='undefined'?ALIEN5:null),ITEM_:ITEM,restill,sPlay,roadAt,hitR,PACE,layout,get ICE(){ return ICE; }};
})();
