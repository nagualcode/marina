// ===== the little world around the drawings: what they ask of the game, and nothing else =====
// The page has its whole game here; the app has Godot. Both draw with the same hand, so the drawings find the same names in both.
const G={t:0,dt:.016,ch:1,key:'',S:null,L:null,M:null,ents:[],props:[],decks:[],hots:[],trails:[],lights:[],gust:1,mini:null,stage:null,busy:0,bounds:null,cam:{s:1},lay:{vw:390,vh:844}};
const A={G,F:{}}, window={__G:{A,G}};
/*GAME*/
const STORY={LOOK:'marina',tod(key){ const f=A.F, c=G.ch;
  if(c===1){ if(key==='tunel') return {tint:null,cave:1}; if(f.final&&key==='vila') return {tint:'#8f93d8',glow:1,night:1}; return {tint:null}; }
  if(c===3) return key==='montmartre'?{night:1}:key==='bagatelle'&&f.aurora&&!f.cap3?{lux:'aurora'}:{tint:null};
  if(c===4) return key==='pelourinho'&&f.festa?{night:1}:{tint:null}; if(c===5) return key==='escola'&&!f.surpresa5?{night:1}:{tint:null}; return {tint:null}; }};
const MUNDO=(()=>{
  // things that the story shakes, turns or hurries by name
  let MEXE={}; const mexe=(nome,t,a,b)=>{ const q=MEXE[nome]||(MEXE[nome]={t:0,a:0,b:0}); if(t!=null) q.t=t; if(a!=null){ q.a=a; q.b=b; } };
  // a place and everything that stands in it (the first half of enter(), in game.js)
  // leve: only the map of it, without cutting the land out (to walk on it, to know its light)
  function open(ch,key,leve){ MEXE={}; G.ch=ch; const s=WORLD.level(key); G.S=s; G.key=key; G.L=s.L; G.bounds=TERR.bounds(s.L); G.lights=[]; G.mini=null; G.stage=null;
    if(!s.space){ const I=TERR.grid(s.L), wet=(x,y)=>[[0,0],[.8,0],[-.8,0],[0,.8],[0,-.8]].some(([a,b])=>I.wet(Math.floor(x+a),Math.floor(y+b))); s.props=s.props.flatMap(p=>(p.t==='tree'&&wet(p.at[0],p.at[1]))?[]:[p]); }
    if(s.space){ const I=TERR.grid(s.L), D=[[0,0]]; for(let k=0;k<8;k++){ const c=Math.cos(k*Math.PI/4), n=Math.sin(k*Math.PI/4); D.push([c*.6,n*.6],[c*1.2,n*1.2]); } const ok=(x,y)=>D.every(d=>'gm'.includes(I.at(Math.floor(x+d[0]),Math.floor(y+d[1]))));
      const C=[]; for(let i=-12;i<=12;i++) for(let j=-12;j<=12;j++) C.push([i*.25,j*.25]); C.sort((p,q)=>Math.hypot(...p)-Math.hypot(...q));
      s.props=s.props.flatMap(p=>{ if(p.t!=='tree'&&p.t!=='tree2') return [p]; const d=C.find(d=>ok(p.at[0]+d[0],p.at[1]+d[1])); return d?[{...p,at:[p.at[0]+d[0],p.at[1]+d[1]]}]:[]; }); }
    G.props=s.props.map(p=>PROP.make(p,s,G)).filter(x=>x); G.props.sort((a,b)=>(a.key||0)-(b.key||0)); G.decks=G.props.filter(p=>p.deck);
    G.M=G.M||ent({id:'marina',look:'marina'}); const M=G.M; M.x=s.W/2; M.y=s.H/2; G.ents=[M]; G.trails=s.exits.map(x=>trailFor(s,x)).filter(x=>x); s._trails=G.trails; G.leve=!!leve; if(!leve){ LAND.build(s,G.trails,G.props); AMB.reset(G); } return s; }
  // how the story stands. A few things remember more than a flag: the oranges that were picked, how high the castle of sand is
  // agora: the place is already on the screen, so that a gate or a chest is seen to open
  function sinais(o,agora){ const era=A.F, F={intro:1}; for(const k in o) if(o[k]) F[k]=k==='bau'?2:1; if(G.key==='piramide'&&F.festa) F.pista_ok=1; A.F=F;
    G.floor=G.key==='piramide'&&!F.pista_ok?[0,1,1,1,0,0,1,0,1]:null; if(!agora){ G.gateT=null; G.chestT=null; } else { if(F.portao&&!era.portao) G.gateT=G.t; if(F.bau&&!era.bau) G.chestT=G.t; }
    for(const p of G.props){ if(p.fruit&&(p.id||p.t)==='laranjeira') p.fruit.forEach(f=>{ f.off=!!F.laranjas_colhidas; }); if((p.id||p.t)==='castelo') p.lvl=F.castelo3?3:F.castelo2?2:F.castelo1?1:0; } }
  // the still part changes with these; the app draws it once for each, so that it only has to show one and hide the other
  const SINAIS={vila:['final'],bosque:['tronco_cortado','final'],praia:['final','has_concha'],colina:['final'],bagatelle:['aurora'],pelourinho:['festa'],escola:['surpresa5']};
  const foi=o=>o.t==='shell'&&A.F.has_concha&&Math.abs(o.x-13.4)+Math.abs(o.y-13.6)<.1;
  // the breeze in what hangs: chimes, the rope bridge of the hill (it swings with the gusts that hold her)
  function vento(dt){ const c=G.key==='colina'; for(const q of MINI.CH){ q.v+=(-q.a*30-q.v*1.6)*dt+(c?(Math.random()-.5)*G.wind(21,8)*6*dt:0); q.a=Math.max(-.6,Math.min(.6,q.a+q.v*dt)); } G.bridgeSway=c?Math.sin(G.t*3.1)*(.06+Math.max(0,(G.gust-1)/2.4)*.32):0; }
  // the still part, thing by thing: mark tells where each one begins
  function still(p,mark){ const s=G.S; LAND.scatter(p,s); if(mark) mark('scatter',-1); PROP.extras(p,s); if(mark) mark('extras',-1); G.props.forEach((o,i)=>{ if(o.S&&!foi(o)){ p.reset(); o.S(p,G); if(mark) mark('prop',i); } }); if(s.under3){ p.reset(); s.under3(p,G); if(mark) mark('under',-1); } }
  // what moves: mark tells where each one begins
  function moving(p,mark){ G.props.forEach((o,i)=>{ if(!o.D) return; if(mark) mark('prop',i); p.reset(); const q=MEXE[o.id||o.t]; if(!q){ o.D(p,G); return; } const t=G.t; G.t=t+(q.t||0); if(q.a||q.b) p.at(o.x||0,o.y||0,0).rx(q.a||0).ry(q.b||0).at(-(o.x||0),-(o.y||0),0); o.D(p,G); G.t=t; }); }
  const prop=n=>G.props.find(o=>(o.id||o.t)===n);
  // the light of the hour, the haze, the wind and every lamp that is on (chapter 5: she goes to school in the afternoon, and the sun knows it).
  // solta: some of the lamps go about, or dance
  function lampadas(){ const s=G.S, L=[]; if(STORY.tod(G.key).night||s.cave||s.space) for(const o of G.props){ const Ls=o.lampsNow?o.lampsNow(G):(o.lamps||[]).concat(o.lampsIf?o.lampsIf():[]); for(const z of Ls){ const c=R3.col(z[3]), m=z[5]||1; L.push([z[0],z[1],z[2],z[4],c[0]*m,c[1]*m,c[2]*m]); } } return L; }
  function luz(){ const s=G.S, tod=STORY.tod(G.key), k=tod.lux?tod.lux:tod.night?(LUX[G.key+'_n']?G.key+'_n':'noite'):LUX[G.key]?G.key:'day', q=LUX[k],
      tarde=!!s.city&&!!A.F.uniforme5&&!A.F.cap5, v=(a,x,y,z)=>tarde?[a[0]*x,a[1]*y,a[2]*z]:a, danca=G.props.some(o=>!!o.lampsNow);
    return {name:k,night:!!tod.night,solta:!!s.cave||danca,sun:v(q.sun,1.25,.9,.74),sunC:v(q.sunC,1.06,.84,.62),sky:v(q.sky,.96,.86,.96),gnd:q.gnd,fogC:q.fogC,fog:q.fog,cloud:q.cloud,bloom:q.bloom,vig:q.vig,tint:q.tint||[1,1,1,0],wind:[s.wind?s.wind.low[0]:1,s.wind?s.wind.low[1]:0,s.cave?0:.62,s.cave?0:1.1],lamps:lampadas(),dance:danca}; }
  // where she can walk, in half tiles, as the story stands now (people are not counted here)
  function grade(){ const s=G.S, R=2, W=s.W*R, H=s.H*R, ok=new Uint8Array(W*H), I=TERR.grid(s.L);
    for(let j=0;j<H;j++) for(let i=0;i<W;i++){ const ch=I.at(Math.floor((i+.5)/R),Math.floor((j+.5)/R)); ok[j*W+i]=ch!=='.'&&!MAP.isWater(ch)?1:0; }
    const dseg=(px,py,a,b)=>{ const vx=b[0]-a[0], vy=b[1]-a[1], l2=vx*vx+vy*vy||1, u=Math.max(0,Math.min(1,((px-a[0])*vx+(py-a[1])*vy)/l2)); return Math.hypot(px-a[0]-vx*u,py-a[1]-vy*u); };
    // only the half tiles a strip can reach are asked about
    const perto=(P,w,v)=>{ for(let n=1;n<P.length;n++){ const a=P[n-1], b=P[n], i0=Math.max(0,Math.floor((Math.min(a[0],b[0])-w)*R)-1), i1=Math.min(W-1,Math.ceil((Math.max(a[0],b[0])+w)*R)+1), j0=Math.max(0,Math.floor((Math.min(a[1],b[1])-w)*R)-1), j1=Math.min(H-1,Math.ceil((Math.max(a[1],b[1])+w)*R)+1); for(let j=j0;j<=j1;j++) for(let i=i0;i<=i1;i++) if(dseg((i+.5)/R,(j+.5)/R,a,b)<w) ok[j*W+i]=v; } };
    if(s.walk) for(let j=0;j<H;j++) for(let i=0;i<W;i++) if(!s.walk.some(q=>TERR.inArea(q,(i+.5)/R,(j+.5)/R))) ok[j*W+i]=0;
    if(s.space){ const v=(x,y)=>I.at(Math.floor(x),Math.floor(y))==='.'; for(let j=0;j<H;j++) for(let i=0;i<W;i++){ const x=(i+.5)/R, y=(j+.5)/R; if([[1,0],[-1,0],[0,1],[0,-1]].some(q=>v(x+q[0]*.35,y+q[1]*.35)&&!v(x-q[0],y-q[1]))) ok[j*W+i]=0; } }
    for(const p of G.props) for(const z of (p.walks||[])){ if(z.when&&!z.when()) continue; perto(z.pts,z.w/2,1); }
    for(const p of G.props) for(const f of ((p.dynBlocks?p.blocks.concat(p.dynBlocks()):p.blocks)||[])){ if(f.when&&!f.when()) continue; if(f.pts) perto(f.pts,(f.w||.3)/2,0); else { const i0=Math.max(0,Math.floor((f[0]-.12)*R)-1), i1=Math.min(W-1,Math.ceil((f[2]+.12)*R)+1), j0=Math.max(0,Math.floor((f[1]-.12)*R)-1), j1=Math.min(H-1,Math.ceil((f[3]+.12)*R)+1); for(let j=j0;j<=j1;j++) for(let i=i0;i<=i1;i++){ const x=(i+.5)/R, y=(j+.5)/R; if(x>f[0]-.12&&x<f[2]+.12&&y>f[1]-.12&&y<f[3]+.12) ok[j*W+i]=0; } } }
    return ok; }
  // how high one stands on bridges, stairs and terraces: r looks to a tile
  function alturas(r){ if(!G.decks.length) return null; const W=G.S.W*r+1, N=G.S.H*r+1, a=new Float32Array(W*N); for(let j=0;j<N;j++) for(let i=0;i<W;i++) for(const o of G.decks){ const q=o.deck(i/r,j/r); if(q){ a[j*W+i]=q[0]; break; } } return {R:r,W,H:N,z:a}; }
  // the place in a few numbers
  function fatos(){ const s=G.S, L=G.leve?{}:LAND.F, city=!!s.city; return {W:s.W,H:s.H,cave:!!s.cave,space:!!s.space,sky:!!s.sky,flat:!!s.flat,city,wz:s.wz==null?null:s.wz,still:s.still||0,bounds:G.bounds,trails:G.trails.map(t=>({ax:t.ax,ay:t.ay,b0:t.b0,c:t.c,w:t.w,to:t.x.to})),dep:L.dep,sea:L.seaZ,br:L.br,x0:L.x0,y0:L.y0,x1:L.x1,y1:L.y1,nx:L.nx,ny:L.ny,cnt:LAND.cnt,sinais:SINAIS[G.key]||[]}; }
  return {G,A,open,sinais,SINAIS,vento,still,moving,mexe,prop,lampadas,luz,grade,alturas,fatos,chao:()=>LAND.F,tintas:()=>LAND.U}; })();
