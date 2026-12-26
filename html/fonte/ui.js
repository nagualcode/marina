// ===== Marina — what sits over the picture: the talking box, the bag, titles, the map of the region, cards =====
const UI=(()=>{
  const $=id=>document.getElementById(id), FNT='"M PLUS Rounded 1c",sans-serif', OUT='#5a2f3a';
  const SZ=new Map(), sized=window.ResizeObserver?new ResizeObserver(L=>{ for(const e of L) SZ.set(e.target,[e.target.offsetWidth,e.target.offsetHeight,e.target.clientWidth,e.target.clientHeight]); }):null, sizeOf=el=>{ let q=SZ.get(el); if(!q){ q=[el.offsetWidth,el.offsetHeight,el.clientWidth,el.clientHeight]; if(sized){ SZ.set(el,q); sized.observe(el); } } return q; };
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
  function words(){ let t=PILOT.T(D.raw); const m=/^\((\w+)\)\s*/.exec(t); D.mood=m?m[1]:D.W.mood; if(m) t=t.slice(m[0].length); D.opts=D.ropts&&D.ropts.map(o=>T_(o)); D.chars=parse(t); D.runs=lay(D.chars); D.cjk=/[\u3040-\u9fff]/.test(t); dname.textContent=T_(D.W.name||''); }
  function finish(){ if(!D) return; D.n=D.chars.length; say(D.n); if(D.opts){ dopts.innerHTML=D.opts.map((o,i)=>`<button data-i="${i}">${esc(o)}</button>`).join(''); dopts.querySelectorAll('button').forEach(b=>b.onclick=ev=>{ ev.stopPropagation(); AUDIO.sfx('tap'); close(+b.dataset.i); }); } D.done=true; dlg.classList.add('done'); if(D.ent) D.ent.talk=0; }
  let shutAt=-1e9; const shut=()=>{ shutAt=performance.now(); };
  function close(v){ const d=D; if(!d) return; D=null; shut(); if(d.ent) d.ent.talk=0; const r=d.res; dlg.dataset.closing='1'; setTimeout(()=>{ if(!D){ dlg.className=''; catcher.classList.remove('on'); } },70); r(v); }
  function advance(){ if(!D) return; if(!D.done){ finish(); return; } if(D.opts) return; AUDIO.sfx('tick'); close(); }
  catcher.addEventListener('pointerdown',e=>{ e.preventDefault(); advance(); }); dlg.addEventListener('pointerdown',e=>{ if(e.target.closest('button')) return; e.preventDefault(); e.stopPropagation(); advance(); });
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
  // the key that goes back: it closes the menu, it says no, it turns the only page there is
  function cardBack(){ if(MENU){ AUDIO.sfx('tap'); cardClose(); return; } const no=$('cn'), L=card.querySelectorAll('button:not([data-lang])'); if(no) no.click(); else if(L.length===1) L[0].click(); }
  let TT=null; function toast(a,b,dur){ toastEl.classList.toggle('tip',!a); toastEl.innerHTML=`${a?`<b>${esc(T_(a))}</b>`:''}${b?`<span>${esc(PILOT.T(b)).replace(/\*([^*]+)\*/g,'<em>$1</em>')}</span>`:''}`; toastEl.classList.remove('on'); void toastEl.offsetWidth; toastEl.classList.add('on'); clearTimeout(TT); TT=setTimeout(()=>toastEl.classList.remove('on'),(dur||2.6)*1000); }
  // ---------- cards (pages of the story, the pause menu, the end) ----------
  function cardOpen(h,cls){ card.className='card '+(cls||''); card.innerHTML=h; ov.classList.add('on'); fitCard(); }
  function cardClose(){ shut(); ov.classList.remove('on'); card.innerHTML=''; PAGE=null; MENU=false; }
  function fitCard(){ if(!ov.classList.contains('on')) return; const G=window.__G&&window.__G.G; let k=G&&G.lay.u||1; card.style.zoom=k; while(card.scrollHeight>card.clientHeight+2&&k>.5){ k-=.05; card.style.zoom=k; } }
  let PAGE=null, MENU=false;
  A.page=(text,o)=>new Promise(res=>{ o=o||{}; cardOpen(`${o.art?'<canvas class="art"></canvas>':''}${o.title?`<h2 class="cap">${T_(o.title)}</h2>`:''}<p class="story">${T_(text)}</p><div class="btns"><button class="main" id="cnext">${T_(o.btn||'Continuar')}</button></div>`,'page');
    if(o.art){ const cv=card.querySelector('canvas.art'); PAGE={cv,cx:cv.getContext('2d'),art:o.art,t0:T,d:Math.min(2,window.devicePixelRatio||1)}; }
    $('cnext').onclick=()=>{ AUDIO.sfx('page'); if(!o.keep) cardClose(); res(); }; });
  // the last page of a chapter
  function theEnd(o){ return new Promise(res=>{ const G=window.__G.G, n=o.n, nx=LIVRO.CAPS[n+1]; cardOpen(`<h2>${T_(o.title,{n})}</h2><p class="story">${T_(o.text)}</p>${o.note?`<p class="note">${T_(o.note)}</p>`:''}<div class="stars">${Array.from({length:o.all},(_,k)=>`<i class="${k<o.eggs?'on':''}">★</i>`).join('')}</div><div class="totals"><span>${T_(o.time||'{n} min de aventura',{n:o.mins})}</span><span>${T_('{n} de {m} segredos',{n:o.eggs,m:o.all})}</span></div><div class="btns">${nx?`<button class="main" id="enx">${T_('Capítulo {n}',{n:n+1})}: ${T_(nx.t)}</button>`:''}<button ${nx?'':'class="main"'} id="est">${T_(o.btn)}</button><button id="eti">${T_('Tela inicial')}</button></div>`,'page');
    const go=(id,f)=>{ const b=$(id); if(b) b.onclick=()=>{ AUDIO.sfx('tap'); cardClose(); f(); }; }; go('enx',()=>A.wipe(()=>{ G.busy=0; G.hasSave(n+1)?G.cont(n+1):G.newGame(n+1); })); go('est',()=>res(0)); go('eti',()=>res(1)); }); }
  // a colour that covers the picture for a moment
  const veil=(a,sec)=>new Promise(res=>{ const v=$('veil'); v.style.transition='opacity '+sec+'s'; v.style.opacity=a; v.style.pointerEvents=a?'auto':'none'; setTimeout(res,sec*1000/(window.__speed||1)); }), nomap=on=>hud.classList.toggle('nomap',!!on);
  A.cinema=on=>{ bars.classList.toggle('on',!!on); document.body.classList.toggle('cine',!!on); };
  function menu(){ const G=window.__G.G; if(G.busy&&!D) return; if(!MENU) AUDIO.sfx('tap'); const snd=()=>T_(AUDIO.on?'Som: ligado':'Som: desligado'), mid=!!G.busy;
    cardOpen(`<h2>${T_('Pausa')}</h2><div class="btns col"><button class="main" id="mc">${T_('Continuar')}</button>${mid?'':`<button id="mm">${T_('Mapa da região')}</button>`}<button id="ms">${snd()}</button><button id="mv"><span class="nota">♪</span>${T_('Música')}<span class="marcas">${'<i></i>'.repeat(5)}</span></button>${mid?'':`<button id="mt">${T_('Tela inicial')}</button>`}</div>${I18N.sel()}<p class="small">${T_(mid?'Termine a conversa para abrir o mapa ou sair.':'O jogo salva sozinho no seu navegador.')}</p>`,'menu'); MENU=true;
    $('mc').onclick=()=>{ AUDIO.sfx('tap'); cardClose(); }; if(!mid) $('mm').onclick=()=>{ cardClose(); MAPA.open(); }; $('ms').onclick=()=>{ AUDIO.toggle(); $('ms').textContent=snd(); marks(); AUDIO.sfx('tap'); };
    // the volume of the songs: a finger touches the mark it wants, or the button to go to the next one; the arrows take them one by one
    const mv=$('mv'), marks=()=>{ const n=AUDIO.mus; [...mv.querySelectorAll('i')].forEach((q,k)=>q.classList.toggle('on',k<n)); mv.classList.toggle('mudo',!n); $('ms').textContent=snd(); }, vol=n=>{ AUDIO.music(n); marks(); AUDIO.sfx('tick'); }; marks(); mv.slide=d=>vol(AUDIO.mus+d);
    mv.onclick=e=>{ const q=mv.querySelectorAll('i'), a=q[0].getBoundingClientRect(), b=q[4].getBoundingClientRect(), w=(b.left-a.left)/4; if(e.detail&&e.clientX>=a.left-w*.8) vol(Math.max(0,Math.min(5,Math.floor((e.clientX-a.left)/w)+1))); else vol((AUDIO.mus+1)%6); }; if(!mid) $('mt').onclick=()=>{ AUDIO.sfx('tap'); cardClose(); A.wipe(()=>{ window.__G.G.toTitle(); }); }; }
  $('bmenu').onclick=menu; $('bmap').onclick=()=>{ const G=window.__G.G; if(G.busy||G.mini) return; AUDIO.sfx('tap'); MAPA.open(); };
  // little models of each place, photographed once
  const PICS=new Map(); R3.onRestore.push(()=>PICS.clear());
  function photo(key,fn,o){ let c=PICS.get(key); if(c) return c; c=document.createElement('canvas'); c.width=c.height=180; const x=c.getContext('2d'); if(!R3.snap(x,0,0,180,180,(p,g)=>{ p.rz(-Math.PI/4); fn(p,g); },Object.assign({s:110,x:90,y:138,el:.42,D:10,dpr:1},o))) return null; PICS.set(key,c); return c; }
  function faceOf(look){ let c=PICS.get('f'+look); if(c) return c; c=document.createElement('canvas'); c.width=c.height=120; const x=c.getContext('2d'); PPL.portrait(x,120,120,look,{t:1.4,mood:'happy',dpr:1}); PICS.set('f'+look,c); return c; }
  const SET={ vila(p){ p.rz(-.52).sc(.9).c('#fff3e0',.35).box(0,0,0,.86,.6,.52,.05).push().at(-.43,-.3,0); PROP.roof(p,.86,.6,.52,.4,'x','#e8574a',{rows:2,ov:.1,vent:0,gable:'#fff3e0'}); p.pop().c('#4f9e6a',.5).box(.12,.31,0,.2,.04,.34,.04).c('#ffe9a0',.6,.3).box(-.2,.31,.2,.17,.03,.17,.03).c('#c98f5c',.4).box(.26,-.08,.62,.12,.12,.36,.02); },
    bosque(p){ for(const [x,y,s] of [[-.32,-.14,.82],[.3,-.05,1],[0,.28,.62]]){ p.pat(2).c('#8a5c3c',.3).cyl(x,y,0,.08*s,.06*s,.34*s,.01).pat(1).c('#4fae4a',.35).sph(x,y,.55*s,.34*s,.34*s,.32*s).c('#76cc56',.35).sph(x-.08*s,y+.1*s,.68*s,.22*s,.22*s,.2*s).pat(0); } },
    praia(p){ p.sc(.9).c('#f3dca6',.25).sph(0,0,-.12,.72,.5,.2).c('#fffdf8',.5).cyl(0,-.05,.02,.23,.15,.9,.03).c('#ef4f48',.5).cyl(0,-.05,.26,.207,.187,.2,.01).cyl(0,-.05,.62,.182,.166,.16,.01).c('#ffe27a',.7,.5).cyl(0,-.05,.92,.1,.1,.13,.01).c('#ef4f48',.5).geo('cone',0,-.05,1.04,.16,.16,.16).c('#ffb09c',.6).geo('shell',.42,.26,.08,.13,.13,.13); },
    tunel(p){ p.pat(3).c('#b0a290',.3).sph(0,-.1,.1,.66,.44,.62).sph(-.36,.06,.02,.36,.34,.36).sph(.38,.04,.02,.34,.32,.34).pat(0).c('#1a1220',.2).sph(0,.26,.16,.26,.16,.32).c('#c98f5c',.4); for(const s of [-1,1]) p.box(s*.27,.38,-.02,.08,.08,.5,.02); p.box(0,.38,.46,.72,.1,.09,.02); },
    colina(p){ p.c('#8ad968',.3).sph(0,0,-.34,.8,.6,.42).c('#fff3e0',.4).cyl(0,-.05,.02,.2,.13,.62,.02).c('#5f8fd0',.5).geo('cone',0,-.05,.62,.19,.19,.24); p.push().at(0,.14,.66).ry(.5).c('#fffaf0',.4); for(let k=0;k<4;k++) p.push().ry(k*Math.PI/2).box(.03,0,.07,.13,.02,.38,.008).pop(); p.pop(); } };
  // ---------- per frame ----------
  function frame(dt){ T+=dt; const G=window.__G&&window.__G.G; if(!G) return;
    if(D&&!D.done){ D.acc+=dt*(D.cjk?27:D.who==='narr'?42:46); if(D.hold>0){ D.hold-=dt; } else { let k=0; while(D.acc>=1&&D.n<D.chars.length){ D.acc-=1; D.n++; k++; const c2=D.chars[D.n-1][0]; if(/[.!?,;:…。、！？]/.test(c2)){ D.hold=/[,;:、]/.test(c2)?.09:.2; D.acc=0; break; } if(c2!==' '&&D.n%2===0&&D.W.voice) AUDIO.sfx('voice',D.W.voice); } if(k) say(D.n); if(D.n>=D.chars.length) finish(); } }
    if(D&&D.W.port){ const tk=!D.done&&Math.sin(T*24)>-.3, tired=R3.MOB&&PACE.at&&PACE.at.i>5||PACE.lite||PACE.div>PACE.base, iv=tk?(tired?.09:.05):tired?.16:.085;
      if(D._pT==null||T-D._pT>=iv||D._pTk!==tk||D._pMd!==D.mood){ D._pT=T; D._pTk=tk; D._pMd=D.mood; const [,,w,h]=sizeOf(dport), d=Math.min(2,G.lay.dpr*(G.lay.u||1)), pw=Math.round(w*d), ph=Math.round(h*d); if(dport.width!==pw||dport.height!==ph){ dport.width=pw; dport.height=ph; } pctx.setTransform(d,0,0,d,0,0); pctx.clearRect(0,0,w,h);
        if(typeof D.W.port==='function') D.W.port(pctx,w,h,{t:T,talk:tk,mood:D.mood,dpr:d}); else if(D.W.port==='ppl') PPL.portrait(pctx,w,h,D.W.look,{t:T,talk:tk,mood:D.mood,dpr:d}); else FAUNA.portrait(pctx,w,h,D.W.look,{t:T,talk:tk,mood:D.mood,dpr:d}); } }
    gotStep(G); if(PAGE){ const q=PAGE; if(!q.cv.isConnected) PAGE=null; else if(!R3.MOB||q.lt==null||T-q.lt>=.033){ q.lt=T; const w=q.cv.clientWidth, h=q.cv.clientHeight, d=Math.min(R3.MOB?1.5:2,q.d), pw=Math.round(w*d), ph=Math.round(h*d); if(q.cv.width!==pw||q.cv.height!==ph){ q.cv.width=pw; q.cv.height=ph; } q.cx.setTransform(d,0,0,d,0,0); q.cx.clearRect(0,0,w,h); q.art(q.cx,w,h,T-q.t0); } } MAPA.draw(dt); }
  function fit(){ fitCard(); }
  function no3d(){ cardOpen(`<h2>${T_('Ops!')}</h2><p>${T_('Este jogo precisa de gráficos 3D (WebGL 2), e este navegador não oferece. Tente abrir no Safari, no Chrome ou no Edge atualizados.')}</p>`,'menu'); }
  const still=()=>MENU||!!PAGE||MAPA.on;
  // another language: whatever is on the screen is written again
  function relang(){ if(!hud.classList.contains('on')||!window.__G.SAVE) 0; else invDraw(); if(D){ const n=D.n; words(); D.n=Math.min(n,D.chars.length); D.runs.forEach(r=>r.n=-1); say(D.n); if(D.done) finish(); } if(MENU) menu(); MAPA.again(); LIVRO.relang(); fitCard(); }
  function modal(book){ return ov.classList.contains('on')||MAPA.on||!book&&titleEl.classList.contains('on')||!!D; }
  function hudOn(on){ const g=window.__G; hud.classList.toggle('on',!!on); hud.classList.toggle('nomap',!!(on&&STORY.nomap&&g&&STORY.nomap(g.G.key))); if(on) invDraw(); }
  function bag(on){ hud.classList.toggle('busy',!on); }
  return {frame,fit,sizeOf,no3d,modal,still,menu,relang,tip,theEnd,veil,nomap,cardBack,advance,get shutAt(){ return shutAt; },get map(){ return MAPA.on; },mapPilot:()=>MAPA.pilot(),shut,SET,rehand(){ MAPA.again(); },bag,hud:hudOn,inv:invDraw,got,got3,photo,faceOf,repaint(){ invDraw(); },toast,icon,cardOpen,cardClose,get dlg(){ return D; }};
})();
