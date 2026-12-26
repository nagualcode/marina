// ===== Marina — the basics: the grid seen at a slant, colours, small helpers, the grounds of each place =====
const TAU=Math.PI*2, WHITE='#fffdf8', INK='#5b3b44';
// a television: nobody touches it, its remote control has four arrows, and it has less strength than a telephone
const TV=/\bTV\b|SmartTV|SMART-TV|HbbTV|Web0S|webOS\.TV|NetCast|VIDAA|BRAVIA|GoogleTV|AppleTV|CrKey|Viera|Roku|\bAFT[A-Z0-9]+\b/i.test(navigator.userAgent);
const HW=32, HH=20, ZH=22, ER=HH/HW, ZK0=ZH/Math.sqrt(2048-800);   // ZK0: from the old measure of height to tiles
const P2=(x,y,z)=>[(x-y)*HW,(x+y)*HH-(z||0)*ZH];
const RGB=c=>{ if(Array.isArray(c)) return c; const n=parseInt(c.slice(1),16); return [(n>>16)&255,(n>>8)&255,n&255]; };
const HEX=a=>'#'+a.map(v=>Math.max(0,Math.min(255,Math.round(v))).toString(16).padStart(2,'0')).join('');
const blend=(a,b,t)=>{ a=RGB(a); b=RGB(b); return HEX([a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t]); };
// the same mixes are asked for in every frame: each is worked out once (512 steps from one colour to the other, finer than the eye)
const MIXED=new Map(), mix=(a,b,t)=>{ if(typeof a!=='string'||typeof b!=='string') return blend(a,b,t); let m=MIXED.get(a); if(!m) MIXED.set(a,m=new Map()); let n=m.get(b); if(!n) m.set(b,n=new Map()); const k=Math.round(t*512); let r=n.get(k); if(r===undefined) n.set(k,r=blend(a,b,k/512)); return r; };
const shade=(c,k)=>k<1?mix(c,'#3a2230',1-k):mix(c,'#ffffff',k-1);
const RGBA=(c,a)=>{ const v=RGB(c); return `rgba(${v[0]},${v[1]},${v[2]},${a})`; };
function seeded(seed){ let s=seed>>>0||1; return ()=>{ s=(s*16807)%2147483647; return s/2147483647; }; }
function rrect(P,x,y,w,h,r){ r=Math.min(r,w/2,h/2); P.moveTo(x+r,y); P.arcTo(x+w,y,x+w,y+h,r); P.arcTo(x+w,y+h,x,y+h,r); P.arcTo(x,y+h,x,y,r); P.arcTo(x,y,x+w,y,r); P.closePath(); }
// what Marina wears now: a story may give a name, or a way to find it out
const HERLOOK=()=>{ const L=STORY.LOOK; return (typeof L==='function'?L():L)||'marina'; };
const MAP={isWater:ch=>ch==='w'||ch==='o'||ch==='l'};
const GROUND={ // fill, blotch, edge (step shadow)
  s:['#f7e4b0','#efd69a','#d6b777'], d:['#e4b47c','#d9a66c','#b88450'], m:['#86c56d','#77b85f','#4f9148'], g:['#93df66','#82d257','#58ad3d'],
  a:['#efc062','#e3af50','#b98433'], r:['#cfc8bd','#c0b8ac','#8f877c'], n:['#ffffff','#e9f3fb','#bfd6e8'], p:['#f1e8d8','#e5dac7','#bfb29a'], i:['#d9f2fc','#c4e8f8','#9ccde6']};
const BIOME={
  praia:{rockOver:1,sea:'#74e3e4',sea2:'#33b9dc',soil:['#f0cf8f','#ddb06a','#c08f4e'],water:'#5fd6ea',deep:'#35b7d9',path:'#fff0c4',pathEdge:'#e2c487',halo:'rgba(255,255,255,.3)'},
  vila:{sea:'#86daf3',sea2:'#56b9e9',soil:['#e5ad70','#cb8a4d','#a6693b'],water:'#5cc4f0',deep:'#43a9de',path:'#f6e0ac',pathEdge:'#d8b675',halo:'rgba(255,255,255,.22)',
    ground:{g:['#9be06b','#8cd45d','#62b043'],m:['#86cf62','#79c457','#55a240'],p:['#efe4d0','#e4d7bf','#c4b394']}},
  bosque:{sea:'#6fb6c0',sea2:'#3f8b9e',soil:['#b58b5e','#93704a','#6f5238'],water:'#58b9c9',deep:'#3c97ab',path:'#eedcaa',pathEdge:'#c3a46a',halo:'rgba(230,255,240,.18)',
    ground:{m:['#6cbb58','#60ad4e','#3e8a3b'],g:['#86cf62','#79c457','#52a042'],f:['#86cf62','#79c457','#52a042']}},
  tunel:{sea:'#100b16',sea2:'#08050c',soil:['#4c4252','#3b3242','#2a2231'],water:'#2f5a78',deep:'#22445e',path:'#8f8577',pathEdge:'#6c6358',halo:'rgba(0,0,0,0)',
    ground:{r:['#776b78','#6c606d','#4a4050'],d:['#6a5c5e','#615355','#433739']}},
  colina:{rockOver:1,sea:'#a9dcf7',sea2:'#e7f5ff',soil:['#d6ae80','#b48b64','#8c6a4e'],water:'#5cc4f0',deep:'#43a9de',path:'#f7e6b8',pathEdge:'#d4b67c',halo:'rgba(255,255,255,.35)',
    ground:{m:['#a2dd6e','#94d061','#68a646'],g:['#b0e57a','#a2d96c','#73ae4c'],r:['#d6cfc4','#c9c1b5','#9a9184']}}};
const TERR=(()=>{
  const ORDER='sdmgarnpi', grp=ch=>ch==='f'||ch==='G'?'g':ch, wetc=ch=>ch==='w'||ch==='o', DEP0=1.25, depth=L=>L&&L.dep||DEP0;
  function grid(L){ if(L._tg) return L._tg; const W=L.W, H=L.H, at=(i,j)=>(i<0||j<0||i>=W||j>=H)?'.':(L.map[j][i]||'.'); const T=[]; for(let j=0;j<H;j++){ T.push([]); for(let i=0;i<W;i++){ const ch=at(i,j); T[j].push(ch==='.'?null:wetc(ch)?'?':grp(ch)); } }
    for(let pass=0;pass<W+H;pass++){ let left=0; for(let j=0;j<H;j++) for(let i=0;i<W;i++){ if(T[j][i]!=='?') continue; let best=null; for(const [di,dj] of [[1,0],[-1,0],[0,1],[0,-1]]){ const v=(T[j+dj]||[])[i+di]; if(v&&v!=='?'&&(best==null||ORDER.indexOf(v)>ORDER.indexOf(best))) best=v; } if(best) T[j][i]=best.toUpperCase(); else left++; }
      for(let j=0;j<H;j++) for(let i=0;i<W;i++) if(T[j][i]&&T[j][i]!=='?'&&T[j][i]===T[j][i].toUpperCase()&&T[j][i]!==T[j][i].toLowerCase()) T[j][i]=T[j][i].toLowerCase(); if(!left) break; }
    for(let j=0;j<H;j++) for(let i=0;i<W;i++) if(T[j][i]==='?') T[j][i]='g';
    return (L._tg={W,H,at,T,land:(i,j)=>at(i,j)!=='.',wet:(i,j)=>wetc(at(i,j))}); }
  // shapes with clean edges: r a rectangle (rad: how round its corners), c an ellipse, poly any figure; hole: another shape left out
  function areaBox(A){ if(A.r) return A.r; if(A.c) return [A.c[0]-A.c[2],A.c[1]-(A.c[3]||A.c[2]),A.c[0]+A.c[2],A.c[1]+(A.c[3]||A.c[2])]; const X=A.poly.map(p=>p[0]), Y=A.poly.map(p=>p[1]); return [Math.min(...X),Math.min(...Y),Math.max(...X),Math.max(...Y)]; }
  const inPoly=(P,x,y)=>{ let v=false; for(let i=0,j=P.length-1;i<P.length;j=i++){ const a=P[i], b=P[j]; if((a[1]>y)!==(b[1]>y)&&x<(b[0]-a[0])*(y-a[1])/(b[1]-a[1])+a[0]) v=!v; } return v; };
  function inArea(A,x,y){ if(A.hole&&inArea(A.hole,x,y)) return false; if(A.c) return Math.hypot((x-A.c[0])/A.c[2],(y-A.c[1])/(A.c[3]||A.c[2]))<=1; if(A.r){ const [a,b,c,d]=A.r, r=A.rad||0; if(x<a||y<b||x>c||y>d) return false; const u=Math.max(a+r-x,x-c+r,0), v=Math.max(b+r-y,y-d+r,0); return Math.hypot(u,v)<=r+1e-6||!(u&&v); } return inPoly(A.poly,x,y); }
  function bounds(L){ if(L.frame){ let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9; for(const q of L.frame){ const p=P2(q[0],q[1],(q[2]||0)/ZK0); x0=Math.min(x0,p[0]); x1=Math.max(x1,p[0]); y0=Math.min(y0,p[1]); y1=Math.max(y1,p[1]); } return {x0,x1,y0,y1}; } const I=grid(L); let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9; for(let j=0;j<I.H;j++) for(let i=0;i<I.W;i++) if(I.land(i,j)) for(const [a,b] of [[i,j],[i+1,j],[i,j+1],[i+1,j+1]]){ const p=P2(a,b,0); x0=Math.min(x0,p[0]); x1=Math.max(x1,p[0]); y0=Math.min(y0,p[1]); y1=Math.max(y1,p[1]); }
    return {x0:x0-20,x1:x1+20,y0:y0-(L.head==null?50:L.head),y1:y1+depth(L)*ZH+12}; }
  return {grid,bounds,depth,inArea,inPoly,areaBox}; })();
