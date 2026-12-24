// ===== Marina — what sits over the picture: the talking box, the bag, titles, the map of the region, cards =====
const UI=(()=>{
  const $=id=>document.getElementById(id), FNT='"M PLUS Rounded 1c",sans-serif', OUT='#5a2f3a';
  const dlg=$('dlg'), dport=$('dport'), dname=$('dname'), dtext=$('dtext'), dopts=$('dopts'), catcher=$('catch'), inv=$('inv'), hud=$('hud'), toastEl=$('toast'), gotEl=$('got'), ov=$('ov'), card=$('card'), titleEl=$('title'), mapc=$('mapc'), bars=$('bars');
  const pctx=dport.getContext('2d'); let D=null, T=0;
  const esc=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
  // text with *stressed words*: parsed once into characters, shown a few at a time
  function parse(s){ const out=[]; let b=false; for(const ch of s){ if(ch==='*'){ b=!b; continue; } out.push([ch,b]); } return out; }
  // the whole line is laid out from the start, so words never jump; each run of letters (plain or stressed) is split into what has been said and what has not
  function lay(chars){ dtext.textContent=''; const R=[]; let cur=null; chars.forEach(([ch,b],i)=>{ if(!cur||cur.b!==b){ const box=document.createElement(b?'b':'span'), said=document.createTextNode(''), rest=document.createElement('span'), rt=document.createTextNode(''); rest.className='ghost'; rest.append(rt); box.append(said,rest); dtext.append(box); cur={b,said,rt,s:'',a:i,n:-1}; R.push(cur); } cur.s+=ch; }); for(const r of R) r.L=[...r.s]; return R; }
  function say(n){ for(const r of D.runs){ const k=Math.max(0,Math.min(r.L.length,n-r.a)); if(k===r.n) continue; r.n=k; r.said.data=r.L.slice(0,k).join(''); r.rt.data=r.L.slice(k).join(''); } }
  // ---------- the talking box ----------
  function open(who,text,opts,res){ const W=STORY.WHO[who]||STORY.WHO.narr; D={who,W,raw:text,ropts:opts,n:0,acc:0,res,done:false,t0:T}; words();
    dlg.className='on'+(W.port?'':' noport')+(who==='narr'?' narr':''); dname.style.background=W.col||'#ff5f7e'; dopts.innerHTML=''; catcher.classList.add('on');
    const e=window.__G&&window.__G.A.npc(who==='marina'?'marina':who); if(e) e.talk=1; D.ent=e; }
  // the line in the language of the moment
  function words(){ let t=T_(D.raw); const m=/^\((\w+)\)\s*/.exec(t); D.mood=m?m[1]:D.W.mood; if(m) t=t.slice(m[0].length); D.opts=D.ropts&&D.ropts.map(o=>T_(o)); D.chars=parse(t); D.runs=lay(D.chars); D.cjk=/[\u3040-\u9fff]/.test(t); dname.textContent=T_(D.W.name||''); }
  function finish(){ if(!D) return; D.n=D.chars.length; say(D.n); if(D.opts){ dopts.innerHTML=D.opts.map((o,i)=>`<button data-i="${i}">${esc(o)}</button>`).join(''); dopts.querySelectorAll('button').forEach(b=>b.onclick=ev=>{ ev.stopPropagation(); AUDIO.sfx('tap'); close(+b.dataset.i); }); } D.done=true; dlg.classList.add('done'); if(D.ent) D.ent.talk=0; }
  function close(v){ const d=D; if(!d) return; D=null; if(d.ent) d.ent.talk=0; const r=d.res; dlg.dataset.closing='1'; setTimeout(()=>{ if(!D){ dlg.className=''; catcher.classList.remove('on'); } },70); r(v); }
  function advance(){ if(!D) return; if(!D.done){ finish(); return; } if(D.opts) return; AUDIO.sfx('tick'); close(); }
  catcher.addEventListener('pointerdown',e=>{ e.preventDefault(); advance(); }); dlg.addEventListener('pointerdown',e=>{ if(e.target.closest('button')) return; e.preventDefault(); e.stopPropagation(); advance(); });
  addEventListener('keydown',e=>{ if(D&&(e.key===' '||e.key==='Enter')){ e.preventDefault(); advance(); } });
  A.say=(who,text)=>new Promise(res=>open(who,text,null,res));
  A.ask=(who,text,opts)=>new Promise(res=>open(who,text,opts,res));
  A.narr=text=>A.say('narr',text);
  // ---------- the bag ----------
  const ICONS={};
  const icon=(c,k,x,y,s)=>ITEM.icon(c,k,x,y,s);
  function invDraw(){ const S=window.__G.SAVE; if(!S) return; const ks=STORY.ORDER.filter(k=>S.inv[k]); inv.innerHTML=ks.map(k=>`<button class="slot" data-k="${k}" aria-label="${esc(T_(STORY.ITEMS[k].name))}"><canvas width="132" height="132"></canvas>${S.inv[k]>1?`<i>${S.inv[k]}</i>`:''}</button>`).join('');
    inv.querySelectorAll('.slot').forEach(b=>{ const c=b.querySelector('canvas').getContext('2d'); icon(c,b.dataset.k,66,68,64); b.onclick=()=>{ AUDIO.sfx('tap'); const G=window.__G.G; if(G.busy||G.mini) return; A.run(async()=>{ await A.say('marina',STORY.ITEMS[b.dataset.k].desc()); }); }; });
    inv.classList.toggle('empty',!ks.length); }
  // the moment she gets something: she lifts it over her head, it shines, a line says what it is
  let GOT=null;
  function got(k,n){ return new Promise(res=>{ const G=window.__G.G; GOT={k,n,t0:T,res}; G.M.mode='lift'; AUDIO.sfx('item'); gotEl.querySelector('.gt').innerHTML=`<small>${T_('Você ganhou')}</small>${esc(T_(STORY.ITEMS[k].name))}${n>1?' <em>×'+n+'</em>':''}`; gotEl.classList.add('on'); });
  }
  function got3(p,G){ if(!GOT) return; const u=T-GOT.t0, M=G.M, pop=Math.min(1,u*4), s=pop*(1+Math.sin(Math.min(1,u*3)*Math.PI)*.35), z=(M.z||0)*ZK+(G.liftAt?G.liftAt(M.x,M.y):0)+1.36+Math.min(1,u*3)*.16+Math.sin(u*3)*.02; p.push().at(M.x,M.y,z).rz(u*1.5).sc(s*.92); ITEM.draw(p,GOT.k,T); p.pop();
    // the words float right over the thing, wherever she stands
    const a=MUI.area(G), q=R3.project(M.x,M.y,z+.6); if(!GOT.w){ GOT.w=gotEl.offsetWidth*a.U; GOT.h=gotEl.offsetHeight*a.U; } const X=Math.round(Math.max(a.l+GOT.w/2+10,Math.min(a.r-GOT.w/2-10,q[0]))/a.U), Y=Math.round(Math.max(a.t+8,q[1]-GOT.h-8)/a.U); if(X!==GOT.X||Y!==GOT.Y){ GOT.X=X; GOT.Y=Y; gotEl.style.left=X+'px'; gotEl.style.top=Y+'px'; }
    p.glow(M.x-.2,M.y-.2,z,.95*pop,'#fff0b0',.55); for(let k=0;k<7;k++){ const a=k/7*TAU+u*.9, r=.42+.06*Math.sin(u*4+k); p.spr(4,M.x+(Math.cos(a)*r)*Math.SQRT1_2,M.y-(Math.cos(a)*r)*Math.SQRT1_2,z+Math.sin(a)*r,.09+.04*Math.sin(u*7+k*2),null,k%2?'#fffdf0':'#ffe27a',pop*.9,{rot:u+k}); } }
  function gotStep(G){ if(!GOT) return; if(T-GOT.t0>1.9&&!GOT.closing){ GOT.closing=1; const r=GOT.res; setTimeout(()=>{ GOT=null; G.M.mode='idle'; gotEl.classList.remove('on'); r(); },10); } }
  // ---------- a little banner at the top: the name of a place, a secret found ----------
  // a word of advice in the same place: a whole sentence, smaller
  const tip=t=>toast('',t,Math.max(3,1.6+T_(t).length*.055));
  let TT=null; function toast(a,b,dur){ toastEl.classList.toggle('tip',!a); toastEl.innerHTML=`${a?`<b>${esc(T_(a))}</b>`:''}${b?`<span>${esc(T_(b))}</span>`:''}`; toastEl.classList.remove('on'); void toastEl.offsetWidth; toastEl.classList.add('on'); clearTimeout(TT); TT=setTimeout(()=>toastEl.classList.remove('on'),(dur||2.6)*1000); }
  // ---------- cards (pages of the story, the pause menu, the end) ----------
  function cardOpen(h,cls){ card.className='card '+(cls||''); card.innerHTML=h; ov.classList.add('on'); fitCard(); }
  function cardClose(){ ov.classList.remove('on'); card.innerHTML=''; PAGE=null; MENU=false; }
  function fitCard(){ if(!ov.classList.contains('on')) return; const G=window.__G&&window.__G.G; let k=G&&G.lay.u||1; card.style.zoom=k; while(card.scrollHeight>card.clientHeight+2&&k>.5){ k-=.05; card.style.zoom=k; } }
  let PAGE=null, MENU=false;
  A.page=(text,o)=>new Promise(res=>{ o=o||{}; cardOpen(`${o.art?'<canvas class="art"></canvas>':''}${o.title?`<h2 class="cap">${T_(o.title)}</h2>`:''}<p class="story">${T_(text)}</p><div class="btns"><button class="main" id="cnext">${T_(o.btn||'Continuar')}</button></div>`,'page');
    if(o.art){ const cv=card.querySelector('canvas.art'); PAGE={cv,cx:cv.getContext('2d'),art:o.art,t0:T,d:Math.min(2,window.devicePixelRatio||1)}; }
    $('cnext').onclick=()=>{ AUDIO.sfx('page'); if(!o.keep) cardClose(); res(); }; });
  // the last page of a chapter
  function theEnd(o){ return new Promise(res=>{ const G=window.__G.G, n=o.n, nx=LIVRO.CAPS[n+1]; cardOpen(`<h2>${T_(o.title)}</h2><p class="story">${T_(o.text)}</p><div class="stars">${Array.from({length:o.all},(_,k)=>`<i class="${k<o.eggs?'on':''}">★</i>`).join('')}</div><div class="totals"><span>${T_('{n} min de aventura',{n:o.mins})}</span><span>${T_('{n} de {m} segredos',{n:o.eggs,m:o.all})}</span></div><div class="btns">${nx?`<button class="main" id="enx">${T_('Capítulo {n}',{n:n+1})}: ${T_(nx.t)}</button>`:''}<button ${nx?'':'class="main"'} id="est">${T_(o.btn)}</button><button id="eti">${T_('Tela inicial')}</button></div>`,'page');
    const go=(id,f)=>{ const b=$(id); if(b) b.onclick=()=>{ AUDIO.sfx('tap'); cardClose(); f(); }; }; go('enx',()=>A.wipe(()=>{ G.busy=0; G.hasSave(n+1)?G.cont(n+1):G.newGame(n+1); })); go('est',()=>res(0)); go('eti',()=>res(1)); }); }
  // a colour that covers the picture for a moment
  const veil=(a,sec)=>new Promise(res=>{ const v=$('veil'); v.style.transition='opacity '+sec+'s'; v.style.opacity=a; v.style.pointerEvents=a?'auto':'none'; setTimeout(res,sec*1000/(window.__speed||1)); }), nomap=on=>hud.classList.toggle('nomap',!!on);
  A.cinema=on=>{ bars.classList.toggle('on',!!on); document.body.classList.toggle('cine',!!on); };
  function menu(){ const G=window.__G.G; if(G.busy&&!D) return; if(!MENU) AUDIO.sfx('tap'); const snd=()=>T_(AUDIO.on?'Som: ligado':'Som: desligado'), mid=!!G.busy;
    cardOpen(`<h2>${T_('Pausa')}</h2><div class="btns col"><button class="main" id="mc">${T_('Continuar')}</button>${mid?'':`<button id="mm">${T_('Mapa da região')}</button>`}<button id="ms">${snd()}</button>${mid?'':`<button id="mt">${T_('Tela inicial')}</button>`}</div>${I18N.sel()}<p class="small">${T_(mid?'Termine a conversa para abrir o mapa ou sair.':'O jogo salva sozinho no seu navegador.')}</p>`,'menu'); MENU=true;
    $('mc').onclick=()=>{ AUDIO.sfx('tap'); cardClose(); }; if(!mid) $('mm').onclick=()=>{ cardClose(); mapOpen(); }; $('ms').onclick=()=>{ AUDIO.toggle(); $('ms').textContent=snd(); AUDIO.sfx('tap'); }; if(!mid) $('mt').onclick=()=>{ AUDIO.sfx('tap'); cardClose(); A.wipe(()=>{ window.__G.G.toTitle(); }); }; }
  $('bmenu').onclick=menu; $('bmap').onclick=()=>{ const G=window.__G.G; if(G.busy||G.mini) return; AUDIO.sfx('tap'); mapOpen(); };
  // ---------- the map of the region: a flat picture with the five places; tap a place you know to go there ----------
  let MAPO=null;
  function mapOpen(){ MAPO={t0:T,hits:[]}; mapc.classList.add('on'); }
  function mapClose(){ MAPO=null; mapc.classList.remove('on'); mapc.width=mapc.height=1; }
  mapc.addEventListener('pointerdown',e=>{ e.preventDefault(); if(!MAPO) return; const x=e.clientX, y=e.clientY; for(const h of MAPO.hits){ if(Math.hypot(x-h.x,y-h.y)<h.r){ if(h.k==='close'){ AUDIO.sfx('tap'); mapClose(); return; } const G=window.__G.G, S=window.__G.SAVE; if(h.k===G.key){ AUDIO.sfx('tick'); mapClose(); return; } if(!S.seen[h.k]){ AUDIO.sfx('bad'); return; } mapClose(); if(STORY.stay&&STORY.stay(h.k)) return; AUDIO.sfx('start'); G.goto(h.k); return; } } mapClose(); });
  // Paris on paper: pale blocks, green parks, the river in one stroke with its two islands
  function parisMap(c,bx,by,bw,bh,U){ const X=u=>bx+u*bw, Y=v=>by+v*bh, wide=bw>bh*1.15; c.save(); c.strokeStyle='rgba(190,150,100,.30)'; c.lineWidth=1.4*U; const r=seeded(75); c.fillStyle='rgba(255,250,238,.75)'; const s=Math.min(bw,bh)/15; for(let y=by-s;y<by+bh+s;y+=s*.86) for(let x=bx-s;x<bx+bw+s;x+=s*1.18){ const w=s*(.8+r()*.28), h=s*(.5+r()*.2); c.save(); c.translate(x+s*.4,y+s*.3); c.rotate(-.12+r()*.06); c.beginPath(); rrect(c,-w/2,-h/2,w,h,s*.09); c.fill(); c.restore(); }
    c.fillStyle='#c6d98f'; for(const [x,y,a,b] of wide?[[.07,.44,.13,.3],[.33,.2,.09,.13],[.36,.86,.09,.09],[.99,.06,.1,.12]]:[[.07,.38,.14,.2],[.4,.135,.1,.075],[.4,.83,.1,.07],[.97,.15,.11,.1],[1.0,.95,.12,.07]]){ c.beginPath(); c.ellipse(X(x),Y(y),a*bw,b*bh,.2,0,TAU); c.fill(); }
    // the river comes in from the right, opens its arms around the island, and leaves at the bottom on the left
    const V=wide?{e:[[1.06,.95],[1.0,.76],[.94,.6]],n:[[.95,.63],[.9,.3],[.66,.24],[.48,.28],[.35,.52]],s:[[.945,.58],[.9,.88],[.64,.97],[.48,.86],[.345,.5]],w:[[.355,.5],[.25,.64],[.19,.84],[.13,1.08]]}:{e:[[1.06,.84],[1.0,.7],[.95,.57]],n:[[.955,.6],[.94,.3],[.7,.29],[.5,.3],[.34,.47]],s:[[.95,.56],[.93,.71],[.7,.75],[.5,.67],[.335,.45]],w:[[.345,.455],[.22,.6],[.17,.8],[.06,1.04]]};
    const go=Q=>{ c.moveTo(X(Q[0][0]),Y(Q[0][1])); for(let i=1;i<Q.length-1;i++){ const e=i===Q.length-2?Q[i+1]:[(Q[i][0]+Q[i+1][0])/2,(Q[i][1]+Q[i+1][1])/2]; c.quadraticCurveTo(X(Q[i][0]),Y(Q[i][1]),X(e[0]),Y(e[1])); } }, w=Math.min(bw,bh)*.1; c.lineCap=c.lineJoin='round'; for(const [col,k] of [['#d8c39c',1.2],['#8fc9d6',1]]) for(const q in V){ c.beginPath(); go(V[q]); c.strokeStyle=col; c.lineWidth=(q==='n'||q==='s'?w*.72:w)*k+(k>1?w*.02:0); c.stroke(); }
    c.strokeStyle='rgba(255,255,255,.42)'; c.lineWidth=w*.07; c.setLineDash([w*.45,w*.9]); for(const q in V){ c.beginPath(); go(V[q]); c.stroke(); } c.setLineDash([]); c.restore(); }
  function mapDraw(){ if(!MAPO) return; const G=window.__G.G, S=window.__G.SAVE, d=Math.min(2,G.lay.dpr), W=innerWidth, H=innerHeight, pw=Math.round(W*d), ph=Math.round(H*d), u=Math.min(1,(T-MAPO.t0)*5); if(mapc.width!==pw||mapc.height!==ph){ mapc.width=pw; mapc.height=ph; MAPO.drawn=0; } if(u>=1){ if(!STORY.MAP.space&&MAPO.drawn) return; if(STORY.MAP.space&&MAPO.lt!=null&&T-MAPO.lt<.05) return; MAPO.lt=T; MAPO.drawn=1; } const c=mapc.getContext('2d'); c.setTransform(d,0,0,d,0,0);
    c.clearRect(0,0,W,H); c.fillStyle=`rgba(35,42,92,${.82*u})`; c.fillRect(0,0,W,H); const m=Math.min(W,H)*.05, asp=Math.max(.72,Math.min(1.45,W/H)), bw=Math.min(W-2*m,(H-2*m)*asp), bh=Math.min(H-2*m,bw/asp), bx=(W-bw)/2, by=(H-bh)/2+(1-u)*20, U=Math.max(1,G.lay.u||1), low=bh<430; c.globalAlpha=u;
    c.fillStyle='rgba(0,0,0,.25)'; c.beginPath(); rrect(c,bx+4,by+6,bw,bh,22); c.fill(); const MP=STORY.MAP, SPOTS=low&&bw>bh&&MP.wide||MP.spots; if(MP.space){ const g=c.createLinearGradient(bx,by,bx+bw*.4,by+bh); g.addColorStop(0,'#2a1f5c'); g.addColorStop(.6,'#4a2a6e'); g.addColorStop(1,'#7a3a7a'); c.fillStyle=g; } else c.fillStyle=MP.bg||'#bfe6f5'; c.beginPath(); rrect(c,bx,by,bw,bh,22); c.fill(); c.save(); c.beginPath(); rrect(c,bx,by,bw,bh,22); c.clip();
    if(MP.space){ for(let k=0;k<70;k++){ const x=bx+((k*97.3)%bw), y=by+((k*61.7+k*k*.13)%bh), tw=.5+.5*Math.sin(T*2+k); c.fillStyle=`rgba(255,250,235,${.35+tw*.55})`; c.beginPath(); c.arc(x,y,k%9===0?1.8:1,0,TAU); c.fill(); } }
    else if(MP.paris) parisMap(c,bx,by,bw,bh,U);
    else { c.strokeStyle='rgba(255,255,255,.6)'; c.lineWidth=2; for(let k=0;k<14;k++){ const x=bx+((k*97)%bw), y=by+((k*61)%bh); c.beginPath(); c.moveTo(x,y); c.quadraticCurveTo(x+9,y-4,x+18,y); c.stroke(); } }
    const P=k=>[bx+SPOTS[k][0]*bw,by+SPOTS[k][1]*bh], land=(k,r,col)=>{ const [x,y]=P(k); c.fillStyle=col; c.beginPath(); for(let i=0;i<=56;i++){ const a=i/56*TAU, rr=r*(1+.1*Math.sin(a*3+x)); i?c.lineTo(x+Math.cos(a)*rr*1.3,y+Math.sin(a)*rr):c.moveTo(x+Math.cos(a)*rr*1.3,y+Math.sin(a)*rr); } c.closePath(); c.fill(); c.strokeStyle='rgba(91,59,68,.25)'; c.lineWidth=2; c.stroke(); };
    const R=Math.min(bw,bh)*.13; for(const [k,rr,col] of MP.lands){ if((MP.clouds||[]).includes(k)){ const cl=P(k); c.fillStyle='rgba(255,255,255,.85)'; for(const [dx,dy,r] of [[-R,R*.7,R*.5],[R*.8,R*.8,R*.45],[0,R*.9,R*.6]]){ c.beginPath(); c.arc(cl[0]+dx,cl[1]+dy,r,0,TAU); c.fill(); } }
      if(MP.space){ const [x,y]=P(k); c.fillStyle='rgba(20,10,40,.35)'; c.beginPath(); c.ellipse(x,y+R*rr*.95,R*rr*1.1,R*rr*.35,0,0,TAU); c.fill(); } land(k,R*rr,col); }
    c.setLineDash([2*U,8*U]); c.lineCap='round'; c.strokeStyle=MP.space?'#ffe9a8':'#5b3b44'; c.lineWidth=3*U; for(const [a,b] of MP.links){ const p=P(a), q=P(b); c.beginPath(); c.moveTo(p[0],p[1]); c.quadraticCurveTo((p[0]+q[0])/2+20,(p[1]+q[1])/2-20,q[0],q[1]); c.stroke(); } c.setLineDash([]);
    MAPO.hits=[]; const tags=[]; for(const k of MP.keys){ const [x,y]=P(k), known=!!S.seen[k], here=k===G.key, r=Math.max(27,R*.48); c.fillStyle='rgba(60,40,50,.25)'; c.beginPath(); c.arc(x,y+3,r,0,TAU); c.fill(); c.fillStyle=known?'#fffdf8':'#d9d3cc'; c.beginPath(); c.arc(x,y,r,0,TAU); c.fill();
      c.save(); c.clip(); c.translate(x,y); c.scale(r/26,r/26); if(known) mapIcon(c,k); else { c.fillStyle='#9a8f88'; c.font='800 24px '+FNT; c.textAlign='center'; c.textBaseline='middle'; c.fillText('?',0,1); } c.restore(); c.strokeStyle=here?'#ff5f7e':'#5b3b44'; c.lineWidth=(here?4:2.4)*U; c.beginPath(); c.arc(x,y,r,0,TAU); c.stroke();
      tags.push([k,x,y,r,here,known]); MAPO.hits.push({k,x,y,r:r+8}); }
    // the names go on last, so that no picture ever covers one
    for(const [k,x,y,r,here,known] of tags){ const fs=Math.max(11,Math.min(15,bw*.022))*U; c.font='800 '+fs+'px '+FNT; c.textAlign='center'; c.textBaseline='top'; const nm=known?T_(WORLD.S[k].name):'???', tw=c.measureText(nm).width+14*U, lx=Math.max(bx+tw/2+5,Math.min(bx+bw-tw/2-5,x)); c.fillStyle=here?'#ff5f7e':'#fffdf8'; c.beginPath(); rrect(c,lx-tw/2,y+r+5,tw,fs+9,(fs+9)/2); c.fill(); c.fillStyle=here?'#fff':'#5b3b44'; c.textBaseline='middle'; c.fillText(nm,lx,y+r+5+(fs+9)/2+.5);
      if(here){ c.save(); c.translate(x+r*.8,y-r*.8); c.scale(U,U); c.fillStyle='#ff5f7e'; c.beginPath(); c.arc(0,0,15,0,TAU); c.fill(); c.strokeStyle='#fff'; c.lineWidth=2.4; c.stroke(); c.beginPath(); c.arc(0,0,13,0,TAU); c.clip(); c.translate(-13,-13); const f=faceOf(HERLOOK()); if(f) c.drawImage(f,0,0,26,26); c.restore(); } }
    c.restore(); c.fillStyle=MP.space?'#fffdf8':'#5b3b44'; const ft=Math.max(15,Math.min(22,bw*.035))*U, name=T_(MP.title||'Mapa da região'), hint=T_('Toque num lugar que você já visitou para ir até lá.'); c.font='800 '+ft+'px '+FNT; c.textAlign='left'; c.textBaseline='alphabetic'; const hy=by+12*U+ft*.88, tw=c.measureText(name).width; c.fillText(name,bx+16*U,hy); c.fillStyle=MP.space?'rgba(255,240,220,.85)':'rgba(91,59,68,.8)'; let fh=12*U; c.font='600 '+fh+'px '+FNT;
    // on a phone lying down the hint sits beside the title, out of the way of the names
    if(low){ const x=bx+30*U+tw, room=bx+bw-52*U-x, w=c.measureText(hint).width; if(w>room){ fh=Math.max(8.5,fh*room/w); c.font='600 '+fh+'px '+FNT; } if(c.measureText(hint).width<=room+2) c.fillText(hint,x,hy-1); } else c.fillText(hint,bx+16*U,by+bh-16*U);
    const cx=bx+bw-24*U, cy=by+24*U, s=6*U; c.fillStyle='#fffdf8'; c.beginPath(); c.arc(cx,cy,16*U,0,TAU); c.fill(); c.strokeStyle='#5b3b44'; c.lineWidth=3*U; c.lineCap='round'; c.beginPath(); c.moveTo(cx-s,cy-s); c.lineTo(cx+s,cy+s); c.moveTo(cx+s,cy-s); c.lineTo(cx-s,cy+s); c.stroke(); MAPO.hits.unshift({k:'close',x:cx,y:cy,r:24*U}); c.globalAlpha=1; }
  // little models of each place, photographed once
  const PICS=new Map(); R3.onRestore.push(()=>PICS.clear());
  function photo(key,fn,o){ let c=PICS.get(key); if(c) return c; c=document.createElement('canvas'); c.width=c.height=180; const x=c.getContext('2d'); if(!R3.snap(x,0,0,180,180,(p,g)=>{ p.rz(-Math.PI/4); fn(p,g); },Object.assign({s:110,x:90,y:138,el:.42,D:10,dpr:1},o))) return null; PICS.set(key,c); return c; }
  function faceOf(look){ let c=PICS.get('f'+look); if(c) return c; c=document.createElement('canvas'); c.width=c.height=120; const x=c.getContext('2d'); PPL.portrait(x,120,120,look,{t:1.4,mood:'happy',dpr:1}); PICS.set('f'+look,c); return c; }
  const SET={ vila(p){ p.rz(-.52).sc(.9).c('#fff3e0',.35).box(0,0,0,.86,.6,.52,.05).push().at(-.43,-.3,0); PROP.roof(p,.86,.6,.52,.4,'x','#e8574a',{rows:2,ov:.1,vent:0,gable:'#fff3e0'}); p.pop().c('#4f9e6a',.5).box(.12,.31,0,.2,.04,.34,.04).c('#ffe9a0',.6,.3).box(-.2,.31,.2,.17,.03,.17,.03).c('#c98f5c',.4).box(.26,-.08,.62,.12,.12,.36,.02); },
    bosque(p){ for(const [x,y,s] of [[-.32,-.14,.82],[.3,-.05,1],[0,.28,.62]]){ p.pat(2).c('#8a5c3c',.3).cyl(x,y,0,.08*s,.06*s,.34*s,.01).pat(1).c('#4fae4a',.35).sph(x,y,.55*s,.34*s,.34*s,.32*s).c('#76cc56',.35).sph(x-.08*s,y+.1*s,.68*s,.22*s,.22*s,.2*s).pat(0); } },
    praia(p){ p.sc(.9).c('#f3dca6',.25).sph(0,0,-.12,.72,.5,.2).c('#fffdf8',.5).cyl(0,-.05,.02,.23,.15,.9,.03).c('#ef4f48',.5).cyl(0,-.05,.26,.207,.187,.2,.01).cyl(0,-.05,.62,.182,.166,.16,.01).c('#ffe27a',.7,.5).cyl(0,-.05,.92,.1,.1,.13,.01).c('#ef4f48',.5).geo('cone',0,-.05,1.04,.16,.16,.16).c('#ffb09c',.6).geo('shell',.42,.26,.08,.13,.13,.13); },
    tunel(p){ p.pat(3).c('#b0a290',.3).sph(0,-.1,.1,.66,.44,.62).sph(-.36,.06,.02,.36,.34,.36).sph(.38,.04,.02,.34,.32,.34).pat(0).c('#1a1220',.2).sph(0,.26,.16,.26,.16,.32).c('#c98f5c',.4); for(const s of [-1,1]) p.box(s*.27,.38,-.02,.08,.08,.5,.02); p.box(0,.38,.46,.72,.1,.09,.02); },
    colina(p){ p.c('#8ad968',.3).sph(0,0,-.34,.8,.6,.42).c('#fff3e0',.4).cyl(0,-.05,.02,.2,.13,.62,.02).c('#5f8fd0',.5).geo('cone',0,-.05,.62,.19,.19,.24); p.push().at(0,.14,.66).ry(.5).c('#fffaf0',.4); for(let k=0;k<4;k++) p.push().ry(k*Math.PI/2).box(.03,0,.07,.13,.02,.38,.008).pop(); p.pop(); } };
  function mapIcon(c,k){ const f=SET[k]||ALIEN.SET[k]||ALIEN3.SET[k]; if(!f) return; const q=photo('m'+k,f); if(q) c.drawImage(q,-28,-29.5,56,56); }
  // ---------- title ----------
  function title(on){ titleEl.classList.toggle('on',!!on); if(!on) return; const G=window.__G.G; const snd=()=>T_(AUDIO.on?'♪ Som ligado':'♪ Som desligado');
    const card=(n,name)=>{ const has=G.hasSave(n); return `<div class="chc"><small>${T_('Capítulo {n}',{n})}</small><b>${T_(name)}</b><div class="btns">${has?`<button class="main" data-c="${n}">${T_('Continuar')}</button><button data-n="${n}">${T_('Novo jogo')}</button>`:`<button class="main" data-n="${n}">${T_('Começar')}</button>`}</div></div>`; };
    titleEl.innerHTML=`<div class="tbox"><div class="logo"><b>${T_('Marina')}</b><i>${T_('Está de Férias')}</i></div><div class="bot"><div class="chs">${card(1,'O gatinho e o vento')}${card(2,'O sonho das estrelas')}${card(3,'O colar do tempo')}</div>${I18N.sel()}</div><button id="tsnd">${snd()}</button></div>`;
    const go=f=>()=>{ AUDIO.resume(); AUDIO.sfx('start'); A.wipe(f,'#fff3dc'); };
    titleEl.querySelectorAll('[data-c]').forEach(b=>{ b.onclick=go(()=>G.cont(+b.dataset.c)); });
    titleEl.querySelectorAll('[data-n]').forEach(b=>{ b.onclick=()=>{ const n=+b.dataset.n; AUDIO.resume(); if(G.hasSave(n)){ cardOpen(`<h2>${T_('Começar de novo?')}</h2><p>${T_('A aventura salva do Capítulo {n} será apagada.',{n})}</p><div class="btns"><button id="cy" class="main">${T_('Sim, de novo')}</button><button id="cn">${T_('Não')}</button></div>`,'menu'); $('cy').onclick=()=>{ cardClose(); go(()=>G.newGame(n))(); }; $('cn').onclick=()=>{ AUDIO.sfx('tap'); cardClose(); }; } else go(()=>G.newGame(n))(); }; });
    $('tsnd').onclick=()=>{ AUDIO.resume(); AUDIO.toggle(); $('tsnd').textContent=snd(); AUDIO.sfx('tap'); };
    const first=()=>{ AUDIO.resume(); if(G.screen==='title') AUDIO.playSong('title'); document.removeEventListener('pointerdown',first,true); }; document.addEventListener('pointerdown',first,true); }
  // ---------- per frame ----------
  function frame(dt){ T+=dt; const G=window.__G&&window.__G.G; if(!G) return;
    if(D&&!D.done){ D.acc+=dt*(D.cjk?27:D.who==='narr'?42:46); if(D.hold>0){ D.hold-=dt; } else { let k=0; while(D.acc>=1&&D.n<D.chars.length){ D.acc-=1; D.n++; k++; const c2=D.chars[D.n-1][0]; if(/[.!?,;:…。、！？]/.test(c2)){ D.hold=/[,;:、]/.test(c2)?.09:.2; D.acc=0; break; } if(c2!==' '&&D.n%2===0&&D.W.voice) AUDIO.sfx('voice',D.W.voice); } if(k) say(D.n); if(D.n>=D.chars.length) finish(); } }
    if(D&&D.W.port){ const tk=!D.done&&Math.sin(T*24)>-.3, iv=tk?.05:.085;
      if(D._pT==null||T-D._pT>=iv||D._pTk!==tk||D._pMd!==D.mood){ D._pT=T; D._pTk=tk; D._pMd=D.mood; const w=dport.clientWidth, h=dport.clientHeight, d=Math.min(2,G.lay.dpr*(G.lay.u||1)), pw=Math.round(w*d), ph=Math.round(h*d); if(dport.width!==pw||dport.height!==ph){ dport.width=pw; dport.height=ph; } pctx.setTransform(d,0,0,d,0,0); pctx.clearRect(0,0,w,h);
        if(typeof D.W.port==='function') D.W.port(pctx,w,h,{t:T,talk:tk,mood:D.mood,dpr:d}); else if(D.W.port==='ppl') PPL.portrait(pctx,w,h,D.W.look,{t:T,talk:tk,mood:D.mood,dpr:d}); else FAUNA.portrait(pctx,w,h,D.W.look,{t:T,talk:tk,mood:D.mood,dpr:d}); } }
    gotStep(G); if(PAGE){ const q=PAGE; if(!q.cv.isConnected) PAGE=null; else if(!R3.MOB||q.lt==null||T-q.lt>=.033){ q.lt=T; const w=q.cv.clientWidth, h=q.cv.clientHeight, d=Math.min(R3.MOB?1.5:2,q.d), pw=Math.round(w*d), ph=Math.round(h*d); if(q.cv.width!==pw||q.cv.height!==ph){ q.cv.width=pw; q.cv.height=ph; } q.cx.setTransform(d,0,0,d,0,0); q.cx.clearRect(0,0,w,h); q.art(q.cx,w,h,T-q.t0); } } mapDraw(); }
  function fit(){ fitCard(); }
  function no3d(){ cardOpen(`<h2>${T_('Ops!')}</h2><p>${T_('Este jogo precisa de gráficos 3D (WebGL 2), e este navegador não oferece. Tente abrir no Safari, no Chrome ou no Edge atualizados.')}</p>`,'menu'); }
  const still=()=>MENU||!!PAGE||!!MAPO;
  // another language: whatever is on the screen is written again
  function relang(){ if(!hud.classList.contains('on')||!window.__G.SAVE) 0; else invDraw(); if(D){ const n=D.n; words(); D.n=Math.min(n,D.chars.length); D.runs.forEach(r=>r.n=-1); say(D.n); if(D.done) finish(); } if(MENU) menu(); if(MAPO) MAPO.drawn=0; if(titleEl.classList.contains('on')) title(true); fitCard(); }
  function modal(){ return ov.classList.contains('on')||!!MAPO||titleEl.classList.contains('on')||!!D; }
  function hudOn(on){ const g=window.__G; hud.classList.toggle('on',!!on); hud.classList.toggle('nomap',!!(on&&STORY.nomap&&g&&STORY.nomap(g.G.key))); if(on) invDraw(); }
  function bag(on){ hud.classList.toggle('busy',!on); }
  return {frame,fit,no3d,modal,still,relang,tip,theEnd,veil,nomap,menu,titleTap(){},bag,hud:hudOn,inv:invDraw,got,got3,photo,faceOf,repaint(){ invDraw(); },toast,title,icon,cardOpen,cardClose,mapOpen,menu,get dlg(){ return D; }};
})();
