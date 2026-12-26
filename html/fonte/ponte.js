// ===== Marina — the bridge. Chapters 4 and 5 are written once, for the Godot version, and gd2js.py turns them into JavaScript. =====
// Here is what those stories ask for (the state of the game, the talking box, the band, the actors, the little things), in terms of
// this engine. In Godot a point is (x, height, y); here it is (x, y, height), and heights are written in the old measure (ZK).
const PONTE=(()=>{
  // ---------- the bits of GDScript that JavaScript does not have ----------
  const V3=(x,y,z)=>({x,y,z}), V2=(x,y)=>({x,y}), V4=(x,y,z,w)=>({x,y,z,w}), Rect2=(x,y,w,h)=>[x,y,x+w,y+h], Color=c=>c;
  const each=(a,b,f)=>{ const o={}; for(const k in a) o[k]=f(a[k],typeof b==='number'?b:b[k]); return o; };
  const _add=(a,b)=>each(a,b,(p,q)=>p+q), _sub=(a,b)=>each(a,b,(p,q)=>p-q), _mul=(a,b)=>each(a,b,(p,q)=>p*q);
  const _ok=n=>n!=null&&!n.gone, _clamp=(v,a,b)=>v<a?a:v>b?b:v, _int=v=>v===true?1:v?Math.trunc(Number(v)):0, _fmod=(a,b)=>a%b, _fposmod=(a,b)=>((a%b)+b)%b, _lerp=(a,b,t)=>a+(b-a)*t;
  const _range=(a,b,s)=>{ if(b===undefined){ b=a; a=0; } s=s||1; const o=[]; for(let i=a;s>0?i<b:i>b;i+=s) o.push(i); return o; };
  const _it=v=>typeof v==='number'?_range(v):v==null?[]:typeof v[Symbol.iterator]==='function'?v:Object.keys(v);
  const _in=(k,c)=>typeof c==='string'?c.includes(k):Array.isArray(c)?c.includes(k):c!=null&&k in c;
  const _fmt=(s,v)=>{ const L=Array.isArray(v)?v:[v]; let i=0; return s.replace(/%(%|[sdf]|\.(\d)f)/g,(m,k,d)=>k==='%'?'%':k==='d'?String(_int(L[i++])):d!=null?Number(L[i++]).toFixed(+d):String(L[i++])); };
  const _c=(o,m,...a)=>{
    if(typeof o==='string') switch(m){ case 'size': return o.length; case 'is_empty': return !o; case 'begins_with': return o.startsWith(a[0]); case 'ends_with': return o.endsWith(a[0]); case 'substr': return a[1]==null?o.slice(a[0]):o.substr(a[0],a[1]); case 'join': return a[0].join(o); case 'find': return o.indexOf(a[0]); case 'contains': return o.includes(a[0]); case 'count': return o.split(a[0]).length-1; case 'replace': return o.split(a[0]).join(a[1]); }
    if(Array.isArray(o)) switch(m){ case 'size': return o.length; case 'is_empty': return !o.length; case 'append': o.push(a[0]); return; case 'has': return o.includes(a[0]); case 'find': return o.indexOf(a[0]); case 'erase': { const i=o.indexOf(a[0]); if(i>=0) o.splice(i,1); return; } case 'clear': o.length=0; return; case 'duplicate': return o.slice(); case 'pick_random': return o[Math.floor(Math.random()*o.length)]; }
    if(typeof o==='function') return m==='call'?o(...a):(...b)=>o(...b,...a);
    if(typeof o[m]==='function') return o[m](...a);
    switch(m){ case 'get': return o[a[0]]!==undefined?o[a[0]]:a[1]===undefined?null:a[1]; case 'has': return a[0] in o; case 'size': return Object.keys(o).length; case 'is_empty': return !Object.keys(o).length; case 'keys': return Object.keys(o); case 'values': return Object.values(o); case 'erase': delete o[a[0]]; return; case 'clear': for(const k in o) delete o[k]; return; case 'merge': for(const k in a[0]) if(a[1]||!(k in o)) o[k]=a[0][k]; return; case 'duplicate': return Object.assign({},o); }
    throw new Error('ponte: '+m); };
  const Callable=()=>null, S=()=>window.__G.SAVE, W=()=>window.__G, now=()=>A.G.t;

  // ---------- the state of the game ----------
  class EstadoBase{ get flags(){ return S().F; } get inv(){ return S().inv; } get chapter(){ return A.G.ch; } get place(){ return A.G.key; } get play_time(){ return S().time; } get TOTAL_EGGS(){ return 10; }
    has_flag(k){ return !!S().F[k]; } set_flag(k,v=true){ S().F[k]=v; }
    item_count(k){ return S().inv[k]|0; } has_item(k){ return (S().inv[k]|0)>0; } give_item(k,n=1){ S().inv[k]=(S().inv[k]|0)+n; UI.inv(); } take_item(k,n=1){ if(!this.has_item(k)) return false; A.take(k,n); return true; }
    get_item_info(k){ const c=COISAS[k]||[k,'']; return {name:c[0],desc:c[1],color:'#ffd23f'}; }
    add_egg(id){ const e=S().eggs; if(e[id]) return false; e[id]=1; return true; } egg_count(){ return Object.keys(S().eggs).length; }
    inc_talk(k){ return A.talked(k); } talked(k){ return S().talk[k]|0; } mark_place_seen(k){ S().seen[k]=1; } }
  const VinylCharacter={marina_look:()=>HERLOOK()}, Ch1Places={get SUBTITLES(){ return SUBTITLES; },get_place:k=>Object.assign({},LUGAR[k],{spots:LUGAR[k].spots.map(q=>({id:q.id,pos:V3(...q.pos),r:q.r}))})};
  // the band: the same names as over there
  const SynthAudio={play_sfx:(n,k)=>AUDIO.sfx(n,k),play_note:(who,m,v)=>AUDIO.play(who,m,v==null?.6:v),play_song:id=>AUDIO.playSong(id),degree:(d,o)=>AUDIO.degree(d,o||0),freeze_song:on=>AUDIO.freeze(on),song_clock:()=>AUDIO.clock()};
  const I18n={t:s=>T_(s)}, is_inside_tree=()=>A.G.screen==='play', add_child=()=>{};
  const get_tree=()=>({create_timer:s=>{ const p=A.wait(s); p.connect=f=>p.then(()=>f()); return {timeout:p}; }});

  // ---------- an actor, as the stories see one ----------
  const hz=e=>(e.z||0)*ZK+(e.z?0:A.G.liftAt?A.G.liftAt(e.x,e.y):0);
  class Corpo{ constructor(e){ this.e=e; this.meta={}; }
    get gone(){ return this.e!==A.G.M&&!A.G.ents.includes(this.e); }
    get mode(){ return this.e.mode; } set mode(m){ const e=this.e; if(e.mode!==m){ e.mode=m; e.modeT=now(); } }
    get mood(){ return this.e.mood; } set mood(m){ this.e.mood=m==='normal'?null:m; }
    get position(){ return V3(this.e.x,hz(this.e),this.e.y); } set position(p){ const e=this.e; e.x=p.x; e.y=p.z; e.path=null; e.z=p.y>.02&&Math.abs(p.y-(A.G.liftAt?A.G.liftAt(p.x,p.z):0))>.02?p.y/ZK:0; }
    get global_position(){ return this.position; } get seed_v(){ return this.e.seed||0; }
    get visible(){ return !this.e.hidden; } set visible(v){ this.e.hidden=!v; }
    get is_moving(){ return !!this.e.moving; } set is_moving(v){ this.e.moving=!!v; }
    get target_yaw(){ const f=this.e.face; return Math.atan2(f[0],f[1]); } set target_yaw(a){ A.face(this.e,[this.e.x+Math.sin(a),this.e.y+Math.cos(a)]); }
    get height(){ const L=PPL.LOOKS[this.e.look]; return this.e===A.G.M||L&&L.size==='kid'?1.12:L?1.36:.7; }
    face_toward(p){ if(Math.hypot(p.x-this.e.x,p.z-this.e.y)>.01) A.face(this.e,[p.x,p.z]); }
    set_indicator_visible(on){ this.e.sign=on?1:0; } wear(look){ this.e.look=look; } hold_still(on){ this.e.still=on?now():0; }
    show_lift_item(c,item){ this.hide_lift_item(); const e=this.e, me=this; A.add({id:'#mao',x:e.x,y:e.y,z:(this.height+.24)/ZK,flat:1,noturn:1,vr:200,update:q=>{ q.x=e.x; q.y=e.y; q.z=(me.height+.24+hz(e)+Math.sin(now()*3)*.02)/ZK; },draw:(p,q,G)=>{ p.rz(G.t*1.1).sc(.92); TRECO['item_'+item]?TRECO['item_'+item](p,G.t,G):ITEM.draw(p,item,G.t); }}); }
    hide_lift_item(){ A.remove('#mao'); if(this.e.mode==='lift') this.mode='idle'; }
    set_meta(k,v){ this.meta[k]=v; } get_meta(k){ return this.meta[k]; } has_meta(k){ return k in this.meta; } remove_meta(k){ delete this.meta[k]; } }
  const corpos=new WeakMap(), corpo=e=>{ let c=corpos.get(e); if(!c) corpos.set(e,c=new Corpo(e)); return c; };

  // ---------- who lives where: each one becomes an actor of this engine ----------
  const BICHO={mico:()=>ALIEN4.DRAW.mico,caramelo:()=>ALIEN4.DRAW.caramelo,bemtevi:()=>ALIEN4.DRAW.bemtevi,pingo:()=>ALIEN4.DRAW.tartaruga,golfinho:()=>ALIEN4.DRAW.golfinho,tereza:()=>ALIEN5.DRAW.tereza,pombo5:()=>ALIEN5.DRAW.pombo5,mingau:()=>PPL.cat,safira:()=>PPL.cat,crab:()=>FAUNA.crab,pigeon:()=>ALIEN3.pigeon,mochibu:()=>FAUNA.mochibu};
  const rota=(e,dt,G)=>{ const d=Math.hypot(G.M.x-e.x,G.M.y-e.y); if(G.busy||d<1.5){ e.path=null; e.moving=false; if(d<1.5) A.face(e,[G.M.x,G.M.y]); return; } if(!e.path){ e.step=((e.step|0)+1)%e.stops.length; e.path=[[e.stops[e.step].x,e.stops[e.step].y]]; e.spd=.75; e.run=0; } };
  // the kitten at her heels, or papai a step behind
  const segue=(e,dt,G)=>{ if(e.hold) return; const m=G.M, d=Math.hypot(m.x-e.x,m.y-e.y), far=e.id==='dade'?1.75:1.45; if(d>far&&!G.busy&&(!e.path||G.t-(e.pt||0)>1.2)){ e.pt=G.t; const a=Math.atan2(e.y-m.y,e.x-m.x), tx=m.x+Math.cos(a)*(far-.65), ty=m.y+Math.sin(a)*(far-.65), r=W().findPath(e.x,e.y,tx,ty); if(r&&r.pts.length){ e.path=r.pts; e.spd=d>4?4.4:3; } else if(d>6){ e.x=tx; e.y=ty; } } if(G.busy&&e.path&&d<3) e.path=null; if(!e.path&&d<2.4&&!G.busy) A.face(e,[m.x,m.y]); };
  class Elenco{ constructor(){ this.L=[]; this.crabs=[]; this.cars=[]; }
    _put(id,look,x,y,face=V2(1,1),o={}){ const kind=o.kind||'person', e={id,x,y,face:[face.x,face.y],mode:o.mode||'idle',seed:o.seed!=null?o.seed:(x*3+y)%9,rad:.2,named:o.named!==false,sign:o.sign?1:0,solid:o.solid||false,kindG:kind}; if(o.z) e.z=o.z/ZK;
      const b=BICHO[look]; if(b){ e.draw=b(); e.look=look==='mingau'||look==='safira'?'mingau':null; e.kind=look==='crab'?'crab':look==='pigeon'?'pigeon':look; if(look==='safira') e.laco='#ff5f7e'; if(look==='mochibu') e.kind='pig'; } else e.look=look;
      e.noturn=o.turns===false||kind!=='person'&&o.turns!==true; e.fixo=e.mode!=='idle'||kind!=='person'||e.noturn; if(kind==='still') e.noturn=!o.turns;
      if(kind==='walker'){ e.stops=o.stops; e.update=rota; e.noturn=1; } else if(kind==='cat'){ e.heel=1; e.update=segue; e.solid=false; e.noturn=1; e.hz=e.id==='mingau'?.5:1.05; if(e.id==='mingau') e.rad=.12; }
      else if(kind==='wander'||kind==='bird'){ e.area=o.area; e.shy=o.shy; e.fast=o.fast; e.slow=o.slow; e.rad=.08; e.noturn=1; e.update=kind==='bird'?(q,dt,G)=>{ FAUNA.wander(q,dt,G); q.z=Math.max(0,Math.min(2.2,(q.z||0)+(q.flee&&G.t-q.flee<1.1?dt*3.2:-dt*2.6))); }:FAUNA.wander; }
      if(e.named&&(CONHECIDOS[A.G.ch]||[]).includes(id)) e.talk=()=>agora().interact('npc',id); else if(e.named) e.talk=()=>acena(e);
      this.L.push(e); return {id,body:e,home:V3(x,0,y)}; }
    _who(id,x,y,face,o){ const d=Object.assign({sign:true,solid:.38},o); return this._put(id,d.look||id,x,y,face,d); }
    _beast(id,look,x,y,area,o){ return this._put(id,look,x,y,V2(Math.cos(x*7),Math.sin(y*5)),Object.assign({kind:'wander',area,seed:(x*3.1+y*1.7)%9,named:false},o)); }
    _walker(id,stops){ return this._put(id,id,stops[0].x,stops[0].y,V2(1,1),{kind:'walker',stops,turns:false}); }
    _perto(id,dx,dy,o){ const M=A.G.M, q=[M.x+dx,M.y+dy]; const s=this._put(id,id,q[0],q[1],V2(1,1),o); s.body.placeNear=1; return s; }
    _cat(){ return this._perto('mingau',.7,.5,{kind:'cat'}); } _papai(){ return this._perto('dade',-.9,.7,{kind:'cat',sign:false}); }
    _flock(n,cx,cy,rx,ry,area){ for(let k=0;k<n;k++){ const a=k*2.4+((k*.618)%1)*.8, q=Math.sqrt((k+.4)/n)*(.8+((k*.377)%1)*.4); this._beast('pombo'+k,'pigeon',cx+Math.cos(a)*q*rx,cy+Math.sin(a)*q*ry,area,{shy:1.9,fast:4.2,slow:.6,kind:'bird'}); } }
    _seagulls(n,over){ const c=over||V2(12,9); this.L.push({id:'gaivotas',kind:'gulls',x:c.x,y:c.y,z:0,far:1,noShadow:1,noturn:1,draw:(p,e,G)=>{ const u=G.t*.16; p.at(-c.x,-c.y,0); [[0,0],[-.35,.25],[.32,.4]].slice(0,n).forEach(([k,h])=>{ const a=u+k; FAUNA.gull(p,c.x+Math.cos(a)*(7+h),c.y+Math.sin(a)*(5.4+h),3.3+h+Math.sin(a*2)*.3,Math.atan2(Math.cos(a)*5.4,-Math.sin(a)*7),G.t*5+k*9); }); }}); }
    _traffic(list){ for(const [what,lane,x,top] of list){ const e={id:'#carro'+this.cars.length,x,y:FAIXAS[lane][0],z:0,far:1,noturn:1,vr:320,lane,v:2.4,top,long:LONGO[what],draw:(p,q,G)=>{ if(FAIXAS[lane][1]<0) p.rz(Math.PI); TRECO[what](p,G.t,G); }}; this.cars.push(e); this.L.push(e); } if(this.cars.length) this.cars[0].update=(e,dt,G)=>dirige(this.cars,dt); } }
  // those who have nothing to tell answer in their own way
  const acena=async e=>{ const M=A.G.M; A.face(e,[M.x,M.y]); FX.heart(e.x,e.y,(e.z||0)+(e.look?2.3:1)); AUDIO.sfx(e.kind==='pig'?'oink':'pop'); if(e.mode==='idle'&&PPL.LOOKS[e.look]){ e.mode='wave'; A.wait(2.2).then(()=>{ if(e.mode==='wave') e.mode='idle'; }); } await A.wait(.3); };

  // ---------- the cars of the street of chapter 5 ----------
  const FAIXAS=[[8.2,-1],[9.6,1]], PARE=[15.55,11.05], LONGO={onibus5:1.75,van5:1,taxi5:.86,carro5a:.86,carro5b:.86,carro5c:.86}; let halt=false;
  function dirige(C,dt){ for(const c of C){ const way=FAIXAS[c.lane][1], nose=c.x*way+c.long, stop=PARE[c.lane]*way; let room=1e9; if(halt&&nose<=stop+.12) room=stop-nose; for(const o of C) if(o!==c&&o.lane===c.lane){ const tail=o.x*way-o.long; if(tail>nose-.5) room=Math.min(room,tail-nose-.5); }
      const wish=Math.min(c.top,Math.max(0,room)*1.7), k=dt*(wish<c.v?5.2:1.7); c.v+=_clamp(wish-c.v,-k,k); if(room<.04) c.v=0; c.x+=c.v*way*dt; if(c.x*way>(way>0?40:12)){ let last=way>0?-12:-40; for(const o of C) if(o!==c&&o.lane===c.lane) last=Math.min(last,o.x*way-o.long-3.2); c.x=last*way; c.v=c.top; } } }

  /*GERADO*/

  // ---------- the story that is on, and the stage it asks for ----------
  const GameState=new Estado(); for(const k of Object.getOwnPropertyNames(Estado)) if(typeof Estado[k]==='function') GameState[k]=Estado[k];     // (what the class knows by itself, asked of the one there is)
  let H=null, elenco=null; const agora=()=>H;
  // a line may carry the face that goes with it, as in the other chapters: (happy) ...
  const cara=(w,t)=>{ const m=Moods.of(t); return m==='normal'?t:'('+m+') '+t; };
  const PAG={4:['convite','chegada4','noite4','podio4','festa4','mapa4','fita4','voo4'],5:['casa5','choro5','cha5','torre5','caminho5','surpresa5','bolo5','foto5']}, arte=n=>CARDS4[n]||CARDS5[n];
  const hud={ say:(w,t)=>A.say(w,cara(w,t)), ask:(w,t,o)=>A.ask(w,cara(w,t),o), show_toast(t){ const i=t.indexOf(' — '); if(i>0) UI.toast(t.slice(0,i),t.slice(i+3)); else UI.tip(t); }, show_egg(){}, show_got(){}, allow_map(on){ UI.nomap(!on); }, is_modal_open:()=>UI.still()||!!UI.dlg, open_menu(){ UI.menu(); },
    async show_story_cards(L){ const opening=L.length>1&&(L[0].art|0)===0; for(let i=0;i<L.length;i++) await A.page(L[i].text,{title:L[i].title,art:arte(PAG[A.G.ch][L[i].art|0]),btn:opening&&i===L.length-1?'Começar':'Continuar',keep:i<L.length-1}); },
    show_end_card:(mins,eggs,all,title,text,btn)=>UI.theEnd({n:A.G.ch,title,text,mins,eggs,all,btn}), title_requested:{emit(){ A.wipe(()=>W().G.toTitle()); }} };
  const camera={ shake:(a,d)=>A.shake(a*26,d), focus_on:(v,size)=>{ A.cam(v.x,v.z,(v.y||0)/ZK,A.zoom(19/size),.9).then(()=>{ A.G.cam.hold=1e9; }); }, resume_follow:()=>A.follow() };
  const fx={ puff(p,n,col,sp,life,r){ FX.puff(p.x,p.z,p.y/ZK,n,col,{sp:(sp||.6)*.9,up:.5,life:life||.7,r:r||3.6}); }, burst(p,n,cols,sp,life){ FX.burst(p.x,p.z,p.y/ZK,n,cols,sp,life); }, glint(p,col,big){ FX.glint(p.x,p.z,p.y,col,big); }, heart(p){ FX.heart(p.x,p.z,p.y/ZK); }, note(p,col){ FX.note(p.x,p.z,p.y/ZK,col); }, splash(p,big){ FX.splash(p.x,p.z,big); } };
  // a thing of the place that shakes for a moment: it leaves the still picture and comes back to it
  function balanca(id,amp,dur){ const o=A.prop(id); if(!o||!o.S||o._S) return; const s=o._S=o.S, t0=now(); o.S=null; const d0=o.D; o.D=(p,G)=>{ const u=(G.t-t0)/dur, k=u<1?Math.sin(u*38)*amp*(1-u):0; p.push().at(o.x,o.y,0).rx(k).ry(k*.8).at(-o.x,-o.y,0); s(p,G); p.pop(); if(d0) d0(p,G); }; A.reraster(); A.wait(dur).then(()=>{ o.S=s; o.D=d0; o._S=null; A.reraster(); }); if(o.tall||/mangueira/.test(id)) for(let k=0;k<5;k++) FX.leaves(o.x,o.y,2.6,2,['#5fc44f','#86dc5f','#3f9c3c'][k%3]); }
  const props={ shake:balanca, refresh:()=>A.rebuild(), fx }, terrain={ rebuild_nav(){ A.rebuild(); }, get_ground_y:(x,z)=>A.G.liftAt(x,z) };
  const cast={ put_toy(id,what,at,turn=0,size=1,solid=0){ cast.drop_toy(id); A.add({id:'#'+id,x:at.x,y:at.z,z:(at.y||0)/ZK,solid:solid||false,noturn:1,flat:1,vr:260,draw:(p,e,G)=>{ p.rz(turn).sc(size); TRECO[what](p,G.t,G); }}); if(solid) A.rebuild(); },
    drop_toy(id){ const e=A.npc('#'+id); A.remove('#'+id); if(e&&e.solid) A.rebuild(); },
    put_mark(what,at){ if(what==='canta'||what==='quieto'){ const sing=what==='canta'; A.add({id:'#toco'+at.x,x:at.x,y:at.z,z:.42/ZK,noturn:1,flat:1,draw:(p,e,G)=>{ p.rz(-.6).ry(Math.PI/2); TRECO.tronco(p,0,G); }}); A.add({id:sing?'bemtevi':'#passaro'+at.x,x:at.x,y:at.z,z:.72/ZK,face:[-1,.3],mode:sing?'sing':'idle',seed:at.x,noturn:1,flat:1,scale:1.7,solid:.3,draw:(p,e,G)=>{ p.sc(1.7); ALIEN4.DRAW.bemtevi(p,e,G); },update:sing?canta:null}); }
      else A.add({id:'#marco'+at.x+at.z,x:at.x,y:at.z,noturn:1,flat:1,far:1,solid:.3,draw:(p,e,G)=>{ p.sc(what==='torto'||what==='reto'?.82:1.35); TRECO[what](p,G.t,G); }}); A.rebuild(); },
    async stop_traffic(){ halt=true; const C=elenco?elenco.cars:[]; for(let k=0;k<90;k++){ const clear=!C.some(c=>{ const w=FAIXAS[c.lane][1], nose=c.x*w+c.long, s=PARE[c.lane]*w; return c.x+c.long>11.3&&c.x-c.long<15.3||c.v>.3&&nose<=s+.12&&nose>s-3; }); if(clear&&k>6) return; await A.wait(.1); } }, free_traffic(){ halt=false; } };
  // the bird that knows the way sings its own name now and then
  const canta=(e,dt,G)=>{ e.st=(e.st||.6)-dt; if(e.st>0) return; e.st=3.4; const near=_clamp(1-Math.hypot(G.M.x-e.x,G.M.y-e.y)/16,.25,1); [[0,79],[.22,84],[.44,81]].forEach(([t,m])=>A.wait(t+.01).then(()=>{ if(A.npc(e.id)!==e) return; AUDIO.play('bell',m,.5*near); FX.note(e.x,e.y,(.72+.6)/ZK,'#e0a020'); })); };
  const world={ call:(n,...a)=>world[n](...a),
    // the same place a moment later: whoever left is gone, whoever was away has come, and she is still where she was
    async next_moment(){ const G=A.G, M=G.M; await UI.veil(1,.22); const pos=[M.x,M.y], face=M.face.slice(), s=G.cam.s; W().enter(G.key,null,{pos,s,moment:1}); A.face(G.M,[pos[0]+face[0],pos[1]+face[1]]); veste(); await A.wait(.05); await UI.veil(0,.3); },
    put_spot(id,at,r){ world.drop_spot(id); A.G.hots.push({id,at:[at.x,at.z,at.y/ZK],r,use:()=>H.interact('prop',id)}); }, drop_spot(id){ A.G.hots=A.G.hots.filter(h=>h.id!==id); } };

  // ---------- the challenges: listen (or look), then play it back by touching the things themselves ----------
  const VOZ=(k,i,note)=>{ let who=VOZES[k]; if(Array.isArray(who[0][0])) who=who[i]; for(const [ins,up,v] of who) AUDIO.play(ins,note+up,v); };
  function joga(k){ const J=JOGOS[k], Q=CENAS5[k], som=i=>VOZ(k,i,J.notes[i]); return MINI.recall({kind:k,n:Q.n,col:Q.col,rounds:J.rounds,names:J.names,labels:J.names,title:J.title,eye:J.eye,gap:J.gaps?(s,r)=>EIGHTH*J.gaps[r][s]:.62,hear:J.hear,play:J.play,bad:J.bad,next:J.next,good:J.good,note:som,pos:Q.pos,draw:Q.draw,stage:Q.stage,
      win:async st=>{ const g=A.G, bate=i=>{ st.lit[i]=g.t; st.last=i; }; if(k==='tambores'){ await A.wait(.35); for(let s=0;s<32;s++){ for(let i=0;i<4;i++) if(GROOVE[i][s%16]==='X'){ bate(i); som(i); } await A.wait(.145); } bate(0); som(0); await A.wait(.7); } else { for(let i=0;i<Q.n;i++){ bate(i); await A.wait(.1); } await A.wait(.7); } }}); }
  const minigames=new Proxy({},{get:(o,n)=>()=>joga(String(n).slice(5))});

  // ---------- what this engine does better in its own way ----------
  const _give=async(k,n=1)=>{ await A.give(k,n); }, segredo=(id,msg)=>{ if(GameState.add_egg(id)){ AUDIO.sfx('secret'); UI.toast(T_('Segredo encontrado!')+' '+GameState.egg_count()+'/10',msg,3.4); A.save(); } };
  class Bahia extends Ch4Story{ _give(k,n){ return _give(k,n); } _egg(id,msg){ segredo(id,msg); } }
  class Bairro extends Ch5Story{ _give(k,n){ return _give(k,n); } _whisper(id,msg){ segredo(id,msg); }
    async _crawl(v,to,speed){ if(!_ok(v)) return; const e=v.e; e.update=null; e.moving=true; A.face(e,[to.x,to.z]); e.path=[[to.x,to.z]]; e.spd=speed; e.run=0; await new Promise(res=>{ e.onArrive=res; A.wait(4).then(res); }); } }
  const StatueDance={new:()=>new ESTATUAS(SynthAudio)};
  function nova(n){ H=n===4?new Bahia():new Bairro(); Object.assign(H,{hud,minigames,props,terrain,camera,cast,world}); H.travel_cb={is_valid:()=>true,call:(p,e)=>{ A.travel(p,e); }}; if(n===4) H.race={run:s=>RAIA.run(s,{hud,LUGAR})}; halt=false; return H; }
  // the story learns who is here now
  function veste(){ const npcs={}; for(const e of A.G.ents) if(e.named) npcs[e.id]=corpo(e); H.marina=corpo(A.G.M); H.setup_scene_refs(A.G.key,npcs); }
  const gente=(key,G)=>{ elenco=new ElencoGodot(); halt=!!S().F.verde5; elenco.populate(key,S().F); return elenco.L; };
  const pontos=key=>LUGAR[key].spots.map(q=>({id:q.id,at:[q.pos[0],q.pos[2],q.pos[1]/ZK],r:q.r,stand:q.stand?[q.stand[0],q.stand[2]]:null,use:()=>H.interact('prop',q.id)}));
  // where one comes in and goes out is written over there too
  for(const k in LUGAR){ const s=WORLD.S[k], L=LUGAR[k]; if(!s) continue; for(const e in L.entries){ const a=L.entries[e], b=s.entries[e]; s.entries[e]=[a[0],a[2],b&&b[2]||'y']; } s.exits=L.exits.map(x=>({id:x.id,at:[x.pos[0],x.pos[2]],to:x.to,entry:x.entry,label:x.label})); }
  // what the two chapters have in common, for story.js to put in place
  function capitulo(n,o){ return Object.assign({EGGS:10,PARTS:[],lantern:()=>false,installed:()=>0,carrying:()=>[],island:()=>false,nomap:()=>'',cant:()=>['Hmm, não dá pra chegar lá por aqui.','Não consigo chegar até lá.'][Math.floor(Math.random()*2)],music:()=>GameState.get_music_for_place(A.G.key),hint:()=>GameState[n===4?'_get_hint_ch4':'_get_hint_ch5'](),
    ITEMS:Object.fromEntries(Object.entries(COISAS).map(([k,[name,desc]])=>[k,{name,desc:()=>desc}])),ORDER:Object.keys(COISAS),people:gente,spots:pontos,
    think:async()=>{ A.G.M.mode='idle'; await A.say('marina','(think) '+T_(GameState[n===4?'_get_hint_ch4':'_get_hint_ch5']())); },
    begin(){ nova(n); },
    fix(key,at){ if(!H||(H instanceof Bahia)!==(n===4)) nova(n); }, ready(){ veste(); },
    exit:async x=>{ if(H.leave_by(x)) return; await A.leave(x); return A.travel(x.to,x.entry); }, stay:to=>n===5&&H.stay_here(to),
    arrive:async key=>{ await H.on_arrive(key); }, opening:async()=>{ await H.play_opening(); if(n===4){ S().seen[A.G.key]=1; } }, resume:async()=>{ if(!S().F['intro'+n]) return H.play_opening(); await H.on_arrive(A.G.key); }},o); }
  return {capitulo,corpo,GameState,hud,fx,cast,world,LUGAR,MAPAS,GENTE,COISAS,CAPITULOS,SUBTITLES,JOGOS,CENAS5,TRECO,CARDS4,CARDS5,joga,get story(){ return H; },get cars(){ return elenco?elenco.cars:[]; },nova,Moods,
    // the green man waits until everybody is on the other side
    tick(dt){ const G=A.G; if(!H||G.ch!==5||!S().F.verde5||G.key!=='rua') return; const on=[G.M,A.npc('dade')].some(e=>e&&e.x>11.5&&e.x<15.1&&e.y>6.3&&e.y<12.1); H._rt=on?0:(H._rt||0)+dt; if(H._rt>(G.M.y<6.4?6:14)){ H._rt=0; H.crossing_over(); } }};
})();
