// ===== Marina — the game without a finger: the arrows of a keyboard, a joystick, the remote control of a television =====
// It knows which hand is playing, leads Marina with the arrows and moves a golden ring between the things that can be chosen on
// whatever is open. The challenges that only know a finger get a small golden hand that the arrows move about.
// A remote control has four arrows and a thumb that presses one at a time, so for it there is something between two arrows: whoever walks to
// the right and presses down goes down and to the right for as long as the key is held; down once more, and it is straight down. The opposite
// arrow always turns her round at once. (The same rules as in the app: scripts/core/pilot.gd.)
const PILOT=(()=>{
  const $=id=>document.getElementById(id), WAY={left:[-1,0],right:[1,0],up:[0,-1],down:[0,1]}, FIRST=.42, NEXT=.14, SETTLE=.34, AT_HAND=.95, SOON=.5;
  const CODE={ArrowLeft:'left',ArrowRight:'right',ArrowUp:'up',ArrowDown:'down',KeyA:'left',KeyD:'right',KeyW:'up',KeyS:'down',Space:'act',Enter:'act',NumpadEnter:'act',Escape:'back',Backspace:'back',KeyM:'map',KeyI:'bag',Tab:'bag',NumpadAdd:'in',NumpadSubtract:'out'}, SIGN={'+':'in','=':'in','-':'out','_':'out'};
  // televisions say little about a key: some only its name, others only its number (Back is 461 for LG and HbbTV, 10009 for Samsung)
  const NAME={ArrowLeft:'left',ArrowRight:'right',ArrowUp:'up',ArrowDown:'down',Enter:'act',Select:'act',Escape:'back',GoBack:'back',BrowserBack:'back',XF86Back:'back'}, NUM={37:'left',38:'up',39:'right',40:'down',13:'act',27:'back',8:'back',166:'back',461:'back',10009:'back'}, FAR={GoBack:1,XF86Back:1,461:1,10009:1};
  const wayOf=e=>CODE[e.code]||NAME[e.key]||SIGN[e.key]||(e.code||e.key&&e.key!=='Unidentified'?null:NUM[e.keyCode])||(e.keyCode===461||e.keyCode===10009?'back':null);
  const PAD={0:'act',1:'back',8:'back',9:'back',3:'map',2:'bag',5:'in',7:'in',4:'out',6:'out',12:'up',13:'down',14:'left',15:'right'};
  // what the game says to a finger, and what it says to the keys instead
  const WORDS={'Toque no chão para a Marina andar. Toque nas pessoas e nas coisas para interagir.':'Use as *setas* para a Marina andar. Quando aparecer uma *estrelinha*, aperte *{act}* para interagir. *{back}* abre o menu.',
    'Toque no chão para a Marina andar. Toque nas pessoas e nas coisas para interagir. Toque na Safira para uma dica.':'Use as *setas* para a Marina andar. Quando aparecer uma *estrelinha*, aperte *{act}* para interagir. *{back}* abre o menu.',
    'Toque num lugar que você já visitou para ir até lá.':'Escolha com as setas um lugar que você já visitou.','Toque nos luminhos, bem de levinho':'Escolha um luminho, bem de levinho',
    'Para ver mais de perto ou mais de longe, abra ou feche *dois dedos* na tela.':'Para ver mais de perto ou mais de longe, use *{in}* e *{out}*.'};
  const NAMES={keyboard:{pt:['Espaço','Esc','+','−'],en:['Space','Esc','+','−'],fr:['Espace','Échap','+','−'],ja:['スペース','Esc','+','−']},joystick:{pt:['A','B','R','L']},remote:{pt:['OK','Voltar'],en:['OK','Back'],fr:['OK','Retour'],ja:['OK','もどる']}};
  let by=TV, remote=TV, device=TV?'remote':'keyboard', t=0, held=null, wait=0, chosen=null, marks={}, scr=null, ring=null, hand=null, shown=null, pop=0, hit=0, nx=0, ny=0, near=null, idle=0, keysWait=-1, bag=false, exitLeft=null, tN=0, star=null, H=null;
  // the arrows that are down, the newest last; where they lead; when the last one was let go; how many were pressed so far. When a key is let go
  // and nobody says so (a window that loses the keyboard) it must not go on pushing for ever: the next arrow makes it be forgotten
  let arrows=[], course=[0,0], letGo=-9, presses=0;
  const between=(a,w)=>{ const k=a[0]*w[0]+a[1]*w[1]; return k>0?w:[w[0]+a[0]-w[0]*k,w[1]+a[1]-w[1]*k]; }, sum=()=>{ course=[0,0]; for(const w of arrows){ course[0]+=WAY[w][0]; course[1]+=WAY[w][1]; } }, AGAINST={left:'right',right:'left',up:'down',down:'up'};
  function arrow(w,on){ if(on){ presses++; if(device==='remote'){ course=between(arrows.length||t-letGo<SOON?course:[0,0],WAY[w]); arrows=[w]; } else { arrows=arrows.filter(q=>q!==w&&q!==AGAINST[w]); arrows.push(w); sum(); } } else if(arrows.includes(w)){ arrows=arrows.filter(q=>q!==w); if(arrows.length) sum(); else letGo=t; } }
  function handsOff(){ arrows=[]; letGo=-9; down.clear(); held=null; }
  const down=new Set(), pad={b:{},v:[0,0],zoom:0,way:null}, G=()=>A.G, W=()=>window.__G;
  const words=s=>by&&WORDS[s]||s, fill=s=>{ if(s.indexOf('{')<0) return s; const q=NAMES[device], n=q[I18N.lang]||q.pt; return s.replace('{act}',n[0]).replace('{back}',n[1]).replace('{in}',n[2]).replace('{out}',n[3]); };
  function setBy(v){ if(by===v) return; by=v; document.body.classList.toggle('keys',v); if(!v){ near=null; held=null; bag=false; } if(UI.rehand) UI.rehand(); }
  // ---------- who has the keys now, and what can be chosen there ----------
  const boxOf=el=>{ const r=el.getBoundingClientRect(); return [r.left,r.top,r.width,r.height]; };
  function buttons(sel,main){ const L=[...document.querySelectorAll(sel)].filter(b=>!b.disabled&&b.offsetWidth>0), k=main?Math.max(0,L.findIndex(b=>b.matches(main))):0; return L.map((b,i)=>({id:(b.id||sel)+i,box:boxOf(b),press:()=>b.click(),slide:b.slide,main:i===k,round:parseFloat(getComputedStyle(b).borderTopLeftRadius)||12})); }
  function screen(){ const g=G(); if(!g||!W()||W().WP) return null;
    if($('ov').classList.contains('on')) return {id:'card',n:50,list:()=>buttons('#card button,#card a.b','.main'),back:UI.cardBack};
    if(UI.map) return Object.assign({id:'map',n:60},UI.mapPilot()); if(g.screen==='title') return LIVRO.pilot();
    const m=g.mini, out=()=>{ const q=MUI.door; if(q&&g.t-q[3]<.3){ AUDIO.sfx('tap'); m.down?m.down(q[0],q[1],9):m.tap&&m.tap(q[0],q[1]); if(m.up) m.up(q[0],q[1],9); } else UI.menu(); };
    if(UI.dlg) return {id:'dlg'+(UI.dlg.t0||0),n:47,list:()=>UI.dlg&&UI.dlg.done&&UI.dlg.opts?buttons('#dopts button'):[],act(){ const d=UI.dlg; if(d&&!(d.done&&d.opts)){ UI.advance(); return true; } },back(){ const d=UI.dlg; if(d&&d.done&&d.opts){ const b=document.querySelectorAll('#dopts button'); b[b.length-1].click(); } else UI.advance(); }};
    if(m) return m.key?{id:m.kind,n:45,keys:q=>m.key(q),back:()=>UI.menu()}:m.choices?{id:m.kind,n:45,list:m.choices,back:m.out||out}:{id:m.kind,n:45,free:m,back:out};
    if(bag&&!g.busy){ if(document.querySelector('#inv .slot')) return {id:'bag',n:20,list:()=>buttons('#inv .slot'),back(){ bag=false; AUDIO.sfx('tick'); }}; bag=false; }
    return g.busy||g.screen!=='play'?null:{id:'world',n:1,world:1,back(){ g.M.path=null; UI.menu(); }}; }
  function look(){ const s=screen(), a=s?s.id:'', b=scr?scr.id:''; if(a!==b){ const n=s?s.n:0, m=scr?scr.n:0; if(scr&&n>m&&chosen) marks[b]=chosen.id; if(n<m) for(const k in marks) if(k!==a) delete marks[k]; chosen=null; pop=1; shown=null; if(H&&H.on) lift(); H=null; if(a==='world') idle=0; } scr=s; return s; }
  // the ring stays on its thing while the thing is there; a new screen starts on the main one
  function settle(L){ if(!L.length){ chosen=null; return; } const want=chosen?chosen.id:marks[scr.id]; let q=L.find(c=>c.id===want); if(!q&&chosen){ const c0=mid(chosen.box); q=L.slice().sort((a,b)=>dist(mid(a.box),c0)-dist(mid(b.box),c0))[0]; } chosen=q||L.find(c=>c.main)||L[0]; }
  const mid=b=>[b[0]+b[2]/2,b[1]+b[3]/2], dist=(a,b)=>Math.hypot(a[0]-b[0],a[1]-b[1]), choices=()=>scr&&scr.list?scr.list():[];
  // the nearest thing on that side: what is straight ahead comes before what is off to a side
  function step(way){ const L=choices(), d=WAY[way], hz=d[0]!==0; settle(L); if(!chosen){ if(scr&&scr.side) scr.side(d); return; } if(hz&&chosen.slide){ chosen.slide(d[0]); return; } const a=chosen.box, ca=mid(a); let best=null, bs=1e9;
    for(const c of L){ if(c.id===chosen.id||hz&&(c.row||'')!==(chosen.row||'')) continue; const b=c.box, cb=mid(b), ahead=(cb[0]-ca[0])*d[0]+(cb[1]-ca[1])*d[1]; if(ahead<5) continue; const o=hz?1:0, i=hz?0:1, s=hz?d[0]:d[1], gap=Math.max(0,s>0?b[i]-a[i]-a[i+2]:a[i]-b[i]-b[i+2]), off=Math.max(0,Math.max(a[o],b[o])-Math.min(a[o]+a[o+2],b[o]+b[o+2])), side=Math.abs((cb[0]-ca[0])*d[1]+(cb[1]-ca[1])*d[0]); if(off>gap*2.6+90) continue; const q=gap+off*2.4+side*.22+ahead*.05; if(q<bs){ bs=q; best=c; } }
    if(!best){ if(!(scr.side&&scr.side(d))){ nx=d[0]*5; ny=d[1]*5; } return; } chosen=best; AUDIO.sfx('tick'); }
  // ---------- what the hand does ----------
  function press(w,how){ AUDIO.resume(); device=how; const s=look(), fresh=!by;
    if(WAY[w]){ setBy(true); held=w; wait=FIRST; if(!s||s.world||s.free) return; if(s.keys){ s.keys(w); return; } if(!fresh||s.id.startsWith('dlg')) step(w); else settle(choices()); return; }
    if(w==='act'){ setBy(true); if(!s) return; if(s.keys){ s.keys('act'); return; } if(s.world){ use(); return; } if(s.free){ press1(); return; } if(s.act&&s.act()) return; const L=choices(); settle(L); if(!chosen||fresh&&L.length>1) return; hit=1; if(!chosen.dim) chosen.press(); return; }
    if(w==='back'){ setBy(true); if(s&&s.back) s.back(); return; }
    if(w==='map'||w==='bag'){ setBy(true); if(!s) return; if(s.id==='map'||s.id==='bag') s.back(); else if(s.world){ G().M.path=null; if(w==='map'){ if(!$('hud').classList.contains('nomap')) $('bmap').click(); else AUDIO.sfx('bad'); } else if(document.querySelector('#inv .slot')){ bag=true; AUDIO.sfx('tap'); } else AUDIO.sfx('bad'); } return; }
    if(w==='in'||w==='out'){ setBy(true); if(s&&s.turn) s.turn(w==='in'?1:-1); } }
  function release(w){ if(w==='act'&&H&&H.on) lift(); if(held===w) held=null; }
  addEventListener('keydown',e=>{ if(e.ctrlKey||e.metaKey||e.altKey) return; const w=wayOf(e); if(!w||!G()) return; if(FAR[e.key]||FAR[e.keyCode]) remote=true; if(e.target&&/^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName)) return; e.preventDefault(); e.stopPropagation(); if(e.repeat||(WAY[w]?arrows[arrows.length-1]===w:down.has(w))) return; if(!WAY[w]) down.add(w); if(document.activeElement&&document.activeElement!==document.body) document.activeElement.blur(); device=remote?'remote':'keyboard'; if(WAY[w]) arrow(w,1); press(w,device); },true);
  addEventListener('keyup',e=>{ const w=wayOf(e); if(!w) return; if(WAY[w]) arrow(w,0); down.delete(w); if(w==='in'||w==='out'){ down.delete('in'); down.delete('out'); } release(w); },true);
  const away=()=>{ handsOff(); if(H&&H.on) lift(); }; addEventListener('blur',away); document.addEventListener('visibilitychange',()=>{ if(document.hidden) away(); });
  addEventListener('pointerdown',e=>{ if(e.isTrusted!==false||!window.__bot){ setBy(false); handsOff(); } },true);
  // the Back of a television is the game's before it is the browser's: it closes, says no, opens the menu; only on the cover of the book does it leave the page
  if(TV){ const trap=()=>{ try{ history.pushState({marina:1},''); }catch(e){} }; addEventListener('keydown',trap,{capture:true,once:true}); addEventListener('popstate',()=>{ const s=look(); if(!s||s.id==='livro'&&LIVRO.at===0){ history.back(); return; } trap(); press('back','remote'); }); }
  // (nobody asks for a gamepad sixty times a second when there has never been one: the browser says when one arrives, and a look every half second is enough for those that do not)
  let padSeen=0, padT=0; addEventListener('gamepadconnected',()=>{ padSeen=1; });
  function joystick(){ if(!padSeen&&++padT%30) return; const L=navigator.getGamepads?navigator.getGamepads():[]; let p=null; for(const q of L) if(q&&q.connected){ p=q; break; } if(!p){ if(pad.on){ pad.on=0; pad.b={}; pad.v=[0,0]; pad.zoom=0; } return; } pad.on=1; const on={}; p.buttons.forEach((b,i)=>{ if(PAD[i]&&(b.pressed||b.value>.5)) on[i]=1; });
    for(const i in on) if(!pad.b[i]){ device='joystick'; if(WAY[PAD[i]]) arrow(PAD[i],1); press(PAD[i],'joystick'); } for(const i in pad.b) if(!on[i]){ if(WAY[PAD[i]]) arrow(PAD[i],0); release(PAD[i]); } pad.b=on; const x=p.axes[0]||0, y=p.axes[1]||0, m=Math.hypot(x,y), k=m>.3?Math.min(1,(m-.3)/.6)/m:0; pad.v=[x*k,y*k]; pad.zoom=(on[5]||on[7]?1:0)-(on[4]||on[6]?1:0)-(Math.abs(p.axes[3]||0)>.4?p.axes[3]:0);
    const far=Math.max(Math.abs(x),Math.abs(y)), way=far<(pad.way?.35:.55)?null:Math.abs(x)>Math.abs(y)?(x<0?'left':'right'):(y<0?'up':'down'); if(way!==pad.way){ const was=pad.way; pad.way=way; if(was) release(was); if(way) press(way,'joystick'); } }
  // where the arrows point: up to one long
  function heading(){ const [x,y]=arrows.length?course:pad.v, l=Math.hypot(x,y); return l<.05?[0,0]:l>1?[x/l,y/l]:[x,y]; }
  // ---------- in the world: the arrows lead her, the little star shows what the main key is for ----------
  const SLIDES=[0,.4,-.4,.8,-.8,1.2,-1.2];
  function walk(dt){ const g=G(), M=g.M; let [hx,hy]=by&&scr&&scr.world?heading():[0,0]; if(keysWait>=0){ if(!hx&&!hy||presses>keysWait) keysWait=-1; else hx=hy=0; }
    if(!hx&&!hy||g.busy||g.mini||!scr||!scr.world){ if(M.keys){ M.keys=0; M.moving=false; M.spdNow=0; } return; } const X=W();
    if(!X.walkable(M.x,M.y)){ if(!M.path){ const q=X.nearestOk(M.x,M.y,3); if(q) M.path=[q]; } return; } // still coming in from the edge of the picture: first to firm ground
    M.path=null; M.onArrive=null; g.pending=null; g.cam.hold=0; g.vel=null; g.idle=0; const l=Math.hypot(hx,hy); let gx=hx+hy, gy=hy-hx; const n=Math.hypot(gx,gy); gx/=n; gy/=n; M.run=l>.7?1:0; const vm=M.spd*(M.run?1.75:1); M.spdNow=Math.min(vm,(M.spdNow||0)+dt*vm*5); const st=Math.min(.34,M.spdNow*dt);
    // round trees and along walls: she takes the way that turns the least from where the arrow points
    for(const a of SLIDES){ const c=Math.cos(a), s=Math.sin(a), dx=gx*c-gy*s, dy=gx*s+gy*c; if(X.walkable(M.x+dx*(st+.12),M.y+dy*(st+.12))){ M.x+=dx*st*c; M.y+=dy*st*c; break; } }
    M.keys=1; M.moving=true; A.face(M,[M.x+gx,M.y+gy]); M.ph+=st*(M.run?1.25:1.55); M.dist=(M.dist||0)+st; leave(gx,gy); }
  // walking out of the place: it is enough to go along the road until it ends
  function leave(gx,gy){ const g=G(), M=g.M; if(exitLeft){ if(exitLeft.key===g.key&&Math.hypot(M.x-exitLeft.at[0],M.y-exitLeft.at[1])<1.9) return; exitLeft=null; }
    for(const h of g.hots){ const x=h.exit; if(!x||h.sign||h.when&&!h.when()) continue; const q=W().outOf(x,M.x,M.y); if(q[0]>-.95&&q[0]<2.5&&q[1]<1.15&&gx*x.out[0]+gy*x.out[1]>.35){ exitLeft={key:g.key,at:x.at}; keysWait=presses; M.path=null; M.keys=0; M.moving=false; A.run(()=>h.use()); return; } } }
  function sense(dt){ const g=G(), M=g.M; if(!by||!scr||!scr.world||g.pending){ near=null; return; } idle=M.moving?0:idle+dt; let best=null, bs=1e9;
    for(const h of g.hots){ if(h.exit||h.when&&!h.when()||h.ent&&(h.ent.hidden||h.ent===M)) continue; const a=h.ent?[h.ent.x,h.ent.y]:h.at, dx=a[0]-M.x, dy=a[1]-M.y, l=Math.hypot(dx,dy), f=(M.face[0]*dx+M.face[1]*dy)/Math.max(.01,l); let d;
      if(h.ent){ const R=h.reach||.95; if(l>R+AT_HAND) continue; d=l-R-.6*f; if(h.ent.heel){ if(idle<.2||f<.55) continue; d+=4; } else if(h.ent.sign) d-=.25; } else { d=l-(h.reach||.95); if(h.stand) d=Math.min(d,Math.hypot(h.stand[0]-M.x,h.stand[1]-M.y)); if(d>AT_HAND) continue; d-=.6*f; }
      if(near===h) d-=.3; if(d<bs){ bs=d; best=h; } } near=best; }
  function use(){ const g=G(); if(g.pending||performance.now()-UI.shutAt<SETTLE*1000) return; keysWait=presses; g.M.keys=0; if(near){ const h=near; near=null; W().interact(h); return; } g.M.path=null; A.run(STORY.think); }
  // the star over what is at hand
  function draw3(p){ const k=near&&!UI.dlg?1:0; if(near){ const h=near, e=h.ent, L=e&&PPL.LOOKS[e.look], a=e?[e.x,e.y,(e.z?e.z*ZK:G().liftAt(e.x,e.y))+(L?({kid:1.42,adult:1.66,big:1.68,old:1.6}[L.size]||1.6)*(L.tall||1)+(L.hat?.12:0):Math.max(.6,(h.hz||1)*.62))+(e.sign?.5:.26)]:[h.at[0],h.at[1],(h.at[2]||0)*ZK+G().liftAt(h.at[0],h.at[1])+.55]; if(!star||star.a<.02) star={p:a.slice(),a:0,t:G().t}; const q=1-Math.exp(-G().dt*14); for(let i=0;i<3;i++) star.p[i]+=(a[i]-star.p[i])*q; star.h=h; }
    if(!star) return; star.a+=(k-star.a)*(1-Math.exp(-G().dt*(k?12:18))); if(star.a<.02&&!k){ star=null; return; } const u=G().t-star.t, s=star.a*(.19+.025*Math.sin(u*5))*(1+.5*Math.max(0,1-u*4)), z=star.p[2]+Math.abs(Math.sin(u*3.2))*.07; p.glow(star.p[0],star.p[1],z,.5*star.a,'#ffe27a',.75).push().at(star.p[0],star.p[1],z).rz(-Math.PI/4+Math.sin(u*2.1)*.5).rx(Math.PI/2).c('#ffffff',.6,.5).geo('star5',0,0,-s*.2,s*1.3,s*1.3,s*.3).c('#ffc62e',.95,.35).geo('star5',0,0,-s*.42,s,s,s*.84).pop(); }
  // ---------- the golden hand, for the challenges that only know a finger ----------
  function press1(){ if(!H) return; const m=scr.free; H.on=1; hit=1; if(m.down) m.down(H.x,H.y,9); else if(m.tap) m.tap(H.x,H.y); }
  function lift(){ const m=G().mini; H.on=0; if(m&&m.up) m.up(H.x,H.y,9); }
  function guide(dt){ const g=G(), v=g.lay; if(!H){ const a=scr.free.at?scr.free.at():null; H={x:a?a[0]:v.vw/2,y:a?a[1]:v.vh*.56,s:0,on:0}; } const [hx,hy]=heading(), l=Math.hypot(hx,hy); H.s=l>.05?Math.min(1,H.s+dt*1.7):0; if(l>.05){ const k=(150+520*H.s*H.s)*(v.u||1)*dt; H.x=Math.max(8,Math.min(v.vw-8,H.x+hx*k)); H.y=Math.max(8,Math.min(v.vh-8,H.y+hy*k)); if(scr.free.move) scr.free.move(H.x,H.y,9); } }
  // ---------- every picture ----------
  if(TV) document.body.classList.add('keys');
  function frame(dt){ t+=dt; joystick(); if(!G()||!W()) return; look(); if(!ring){ ring=$('ring'); hand=$('hand'); } if(!by||!scr){ ring.style.display=hand.style.display='none'; near=null; return; }
    if(scr.world){ const z=(down.has('in')?1:0)-(down.has('out')?1:0)+pad.zoom; if(Math.abs(z)>.05) W().zoomKeys(Math.exp(z*dt*1.5)); sense(dt); }
    if(scr.free) guide(dt); hand.style.display=scr.free&&H?'block':'none'; if(scr.free&&H){ hit=Math.max(0,hit-dt*6); hand.style.transform=`translate(${H.x.toFixed(1)}px,${H.y.toFixed(1)}px) scale(${(H.on?.8:1+.04*Math.sin(t*5)).toFixed(3)})`; }
    if(scr.world||scr.free||scr.keys){ ring.style.display='none'; return; }
    if(held){ const v=heading(), d=WAY[held]; if(v[0]*d[0]+v[1]*d[1]<.3) held=null; else if((wait-=dt)<=0){ wait=NEXT; step(held); } }
    const L=choices(); settle(L); if(!chosen){ ring.style.display='none'; shown=null; return; } const to=chosen.box; if(!shown) shown=to.slice(); const k=1-Math.exp(-dt*26); for(let i=0;i<4;i++) shown[i]+=(to[i]-shown[i])*k; pop=Math.max(0,pop-dt*5); hit=Math.max(0,hit-dt*6); const e=Math.exp(-dt*16); nx*=e; ny*=e;
    const g=5.5+1.5*Math.sin(t*5)+pop*14-hit*6, w=shown[2]+g*2, h=shown[3]+g*2, st=ring.style; st.display='block'; st.opacity=(chosen.dim?.45:1)*(1-pop*.6); st.width=w+'px'; st.height=h+'px'; st.borderRadius=Math.min(Math.min(w,h)/2,(chosen.round||999)+g)+'px'; st.transform=`translate(${(shown[0]-g+nx).toFixed(1)}px,${(shown[1]-g+ny).toFixed(1)}px)`; ring.classList.toggle('dim',!!chosen.dim); }
  return {frame,walk,draw3,words,fill,heading,get by(){ return by; },get device(){ return device; },get row(){ return chosen?chosen.row||'':''; },choose(id){ const q=choices().find(c=>c.id===id); if(q) chosen=q; },press,release,down,get near(){ return near; },get chosen(){ return chosen; },get scr(){ return scr; },arrived(){ exitLeft=null; near=null; star=null; keysWait=presses; },T:s=>fill(T_(words(s)))};
})();
