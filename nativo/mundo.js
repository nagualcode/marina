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
  // a place and everything that stands in it (the first half of enter(), in game.js)
  function open(ch,key){ G.ch=ch; const s=WORLD.level(key); G.S=s; G.key=key; G.L=s.L; G.bounds=TERR.bounds(s.L); G.lights=[]; G.mini=null; G.stage=null;
    if(!s.space){ const I=TERR.grid(s.L), wet=(x,y)=>[[0,0],[.8,0],[-.8,0],[0,.8],[0,-.8]].some(([a,b])=>I.wet(Math.floor(x+a),Math.floor(y+b))); s.props=s.props.flatMap(p=>(p.t==='tree'&&wet(p.at[0],p.at[1]))?[]:[p]); }
    if(s.space){ const I=TERR.grid(s.L), D=[[0,0]]; for(let k=0;k<8;k++){ const c=Math.cos(k*Math.PI/4), n=Math.sin(k*Math.PI/4); D.push([c*.6,n*.6],[c*1.2,n*1.2]); } const ok=(x,y)=>D.every(d=>'gm'.includes(I.at(Math.floor(x+d[0]),Math.floor(y+d[1]))));
      const C=[]; for(let i=-12;i<=12;i++) for(let j=-12;j<=12;j++) C.push([i*.25,j*.25]); C.sort((p,q)=>Math.hypot(...p)-Math.hypot(...q));
      s.props=s.props.flatMap(p=>{ if(p.t!=='tree'&&p.t!=='tree2') return [p]; const d=C.find(d=>ok(p.at[0]+d[0],p.at[1]+d[1])); return d?[{...p,at:[p.at[0]+d[0],p.at[1]+d[1]]}]:[]; }); }
    G.props=s.props.map(p=>PROP.make(p,s,G)).filter(x=>x); G.props.sort((a,b)=>(a.key||0)-(b.key||0)); G.decks=G.props.filter(p=>p.deck);
    G.M=G.M||ent({id:'marina',look:'marina'}); const M=G.M; M.x=s.W/2; M.y=s.H/2; G.ents=[M]; G.trails=s.exits.map(x=>trailFor(s,x)).filter(x=>x); s._trails=G.trails; LAND.build(s,G.trails,G.props); AMB.reset(G); return s; }
  // the still part, thing by thing: mark tells where each one begins
  function still(p,mark){ const s=G.S; LAND.scatter(p,s); if(mark) mark('scatter',-1); PROP.extras(p,s); if(mark) mark('extras',-1); G.props.forEach((o,i)=>{ if(o.S){ p.reset(); o.S(p,G); if(mark) mark('prop',i); } }); if(s.under3){ p.reset(); s.under3(p,G); if(mark) mark('under',-1); } }
  // what moves
  function moving(p){ for(const o of G.props) if(o.D){ p.reset(); o.D(p,G); } }
  return {G,A,open,still,moving}; })();
