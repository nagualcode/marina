// ===== Marina — the little games and the rides of chapter 1 =====
// The orange tree, the luminhos, the turtle, the mine cart, the gusts, the flight home; and the games of memory (listen, then play it back):
// the music box, the wind chimes, Dona Broa's recipe, the choir of frogs. While they last, the music of the place goes silent.
const MINI=(()=>{
  const W=()=>window.__G, G=()=>A.G, M=()=>A.G.M, wait=s=>A.wait(s), sin=Math.sin, cos=Math.cos, PI=Math.PI, R=Math.random, max=Math.max, min=Math.min;
  // five colours, five signs, five notes: the same on the music box, on the chimes and on the dunes of the dream
  const CHC=['#f0584c','#ff9a3a','#ffd23f','#5cc552','#4f8ff0'], SYM=['heart','drop','star5','leaf','moon'], LN=AUDIO.LUL.notes, SEQ=AUDIO.LUL.seq;
  // something drawn on a wall that looks at the player
  const front=(p,x,y,z)=>p.push().at(x,y,z).rx(-PI/2).rz(PI);
  const sign=(p,i,x,y,z,s,em)=>{ front(p,x,y,z); const c=SYM[i]; if(c==='leaf') p.rz(-.9); else if(c==='drop') p.rz(PI); else if(c==='moon') p.rz(-.5); p.c('#fffdf6',.6,em||.05).geo(c,0,0,0,s,s,s*.42); p.pop(); };

  // ---------- the game of memory: it is shown once, with a sound for each thing; then it is Marina's turn ----------
  function recall(o){ return new Promise(res=>{ const g=G(), rounds=o.rounds||[o.seq]; let r=0, step=0, mode='wait', miss=0, done=false, tok=0, tIn=g.t, badT=-9, okT=-9, capT=g.t, marks=[], bC=null, bA=null, name='';
    const st={lit:Array(o.n).fill(-9),cnt:0,vis:0,round:0,seq:rounds[0],get mode(){ return mode; },get step(){ return step; },next:-1,ok:-9,bad:-9,t0:g.t,win:-9};
    AUDIO.hush(1); g.bubbles=[]; STAGE.open(Object.assign({fn:(p,g)=>o.draw(p,g,st)},o.stage)); const set=m=>{ mode=m; capT=g.t; tIn=g.t; };
    const hit=(i,me)=>{ st.lit[i]=g.t; st.cnt++; st.last=i; o.note(i,me); o.onHit&&o.onHit(i,me,st); };
    const show=async()=>{ const my=++tok; set('listen'); step=0; marks=[]; name=''; st.vis=0; o.reset&&o.reset(st); await wait(o.lead||.75); const q=rounds[r]; for(let k=0;k<q.length;k++){ if(my!==tok||done) return; hit(q[k],false); st.vis=k+1; marks[k]={col:o.col[q[k]],t:g.t}; name=o.names?o.names[q[k]]:''; await wait(typeof o.gap==='function'?o.gap(k,r):(o.gap||.62)); } name=''; await wait(o.rest||.35); if(my===tok&&!done) begin(); };
    const begin=()=>{ step=0; marks=[]; st.vis=0; o.reset&&o.reset(st); set('play'); };
    const end=v=>{ if(done) return; done=true; tok++; g.mini=null; STAGE.close(); AUDIO.hush(0); A.follow(); res(v); };
    const tap=(x,y)=>{ if(done) return; if(MUI.inside(bC,x,y)){ AUDIO.sfx('tap'); end(false); return; } if(MUI.inside(bA,x,y)&&(mode==='play'||mode==='listen')){ AUDIO.sfx('tap'); show(); return; } if(mode!=='play') return;
      let best=-1, bd=1e9; for(let i=0;i<o.n;i++){ const q=o.pos(i,st), a=STAGE.toScr(q[0],q[1],q[2]), rr=max(32,(q[3]||.3)*g.stage.px), d=q[4]?max(Math.abs(x-a[0])*1.0,(Math.abs(y-a[1])-q[4]*g.stage.px)*1.0):Math.hypot(x-a[0],y-a[1]); if(d<rr*1.35&&d/rr<bd){ bd=d/rr; best=i; } } if(best<0) return;
      tIn=g.t; hit(best,true); const q=rounds[r];
      if(best===q[step]){ marks[step]={col:o.col[best],t:g.t}; step++; st.vis=step; if(step>=q.length){ okT=st.ok=g.t; miss=0; set('ok'); if(r+1>=rounds.length){ st.win=g.t; (async()=>{ await wait(.55); if(o.win) await o.win(st); else await wait(.6); end(true); })(); } else { r++; st.round=r; (async()=>{ await wait(1.15); if(!done){ st.seq=rounds[r]; show(); } })(); } } }
      else { badT=st.bad=g.t; miss++; set('bad'); AUDIO.solo('wood',57,.5); (async()=>{ await wait(.95); if(done) return; if(o.blind&&miss<3) begin(); else show(); })(); } };
    const pulse=()=>mode==='play'&&(o.guide&&g.t-tIn>.35||miss>1&&g.t-tIn>1.4||g.t-tIn>9)?rounds[r][step]:-1;
    g.mini={kind:o.kind,down:tap,update(){ st.next=pulse(); },st:()=>({mode,r,step,seq:rounds[r],n:rounds.length}),choices(){ const L=[], dim=mode!=='play', U=g.lay.u||1; if(!g.stage||!g.stage.px) return L; for(let i=0;i<o.n;i++){ const q=o.pos(i,st), a=STAGE.toScr(q[0],q[1],q[2]), rr=max(24,(q[3]||.3)*g.stage.px*.96), hh=q[4]?max(rr,q[4]*g.stage.px+rr*.5):rr; L.push({id:'p'+i,box:[a[0]-rr,a[1]-hh,rr*2,hh*2],press:()=>tap(a[0],a[1]),main:i===o.n>>1,dim}); } for(const [id,b,e] of [['again',bA,12*U],['close',bC,10*U]]) if(b) L.push({id,box:[b[0]-b[2]+e,b[1]-b[2]+e,(b[2]-e)*2,(b[2]-e)*2],press:()=>tap(b[0],b[1])}); return L; },auto(){ if(mode!=='play') return null; const q=o.pos(rounds[r][step],st), a=STAGE.toScr(q[0],q[1],q[2]); return [a[0],a[1]]; },
      draw(c,g){ const a=MUI.area(g), t=g.t-capT, txt=mode==='listen'||mode==='wait'?(name||(typeof o.hear==='function'?o.hear(r):o.hear)):mode==='play'?(miss>1&&o.help||(typeof o.play==='function'?o.play(r):o.play)):mode==='bad'?(typeof o.bad==='function'?o.bad(miss):o.bad||'Quase! De novo...'):(r>0&&st.win<0||rounds.length>1&&st.win<0?(o.next||'Isso!'):o.good||'Isso!');
        const n=rounds[r].length; MUI.head(c,g,txt,{pop:t,bg:mode==='play'?'#ffe27a':'#fffdf8'},[...Array(mode==='ok'&&st.win<0?marks.length:n)].map((_,k)=>marks[k]||null),{shake:g.t-badT<.45}); bC=MUI.close(c,g); bA=MUI.again(c,g,mode==='listen',o);
        if(o.labels){ const U=a.U; c.save(); c.font='800 '+13*U+'px '+MUI.FNT; c.textAlign='center'; c.textBaseline='middle'; for(let i=0;i<o.n;i++){ const q=o.pos(i,st), e=STAGE.toScr(q[0],q[1]+(q[3]||.3)*.5,max(0,q[2]-(q[3]||.3)*.6)), s=T_(o.labels[i]), w=c.measureText(s).width+17*U, hot=g.t-st.lit[i]<.4, y=e[1]+15*U; c.beginPath(); rrect(c,e[0]-w/2,y-11*U,w,22*U,11*U); c.fillStyle=hot?mix(o.col[i],'#ffffff',.35):'#fffdf8'; c.fill(); c.lineWidth=2*U; c.strokeStyle=o.col[i]; c.stroke(); c.fillStyle=MUI.INK; c.fillText(s,e[0],y+.5); } c.restore(); } }};
    if(o.blind){ set('play'); } else show(); }); }

  // ---------- the wind chimes ----------
  const CH=CHC.map(()=>({a:0,v:0,hit:-9}));
  // the same chimes, small on the hill and big on the stage: gap between the tubes, height, how thick
  function chimeSet(p,g,o){ const gp=o.gap, H=o.H, w=gp*5+.26, L=[1.75,1.55,1.36,1.18,1.0]; p.pat(2).c('#a8764a',.5); for(const s of [-1,1]){ p.cyl(s*w/2,0,0,.13,.1,H,.04).c('#8a5c38',.4).cyl(s*w/2,0,0,.2,.17,.14,.04).c('#a8764a',.5); } p.pat(0);
    // a little roof with a curve, like the lid of a box
    p.c('#e8574a',.55); const n=8; let q=null; for(let i=0;i<=n;i++){ const u=i/n*2-1, c=[u*(w/2+.12),0,H+.16+u*u*.14]; if(q) p.cap(...q,...c,.13,.13); q=c; } p.pat(2).c('#c08a58',.5).box(0,0,H-.13,w+.06,.2,.16,.05).pat(0).c('#ffd25a',.9).sph(0,0,H+.3,.1);
    for(let i=0;i<5;i++){ const q2=CH[i], x=(i-2)*gp, lit=max(0,1-(g.t-q2.hit)/.7), len=L[i]*(o.len||1), rr=o.r||.15; p.push().at(x,0,H-.12).ry(q2.a); p.c('#6a5040',.3).cap(0,0,0,0,0,-.22,.018); p.c(CHC[i],.92,lit*.55).cyl(0,0,-.22-len,rr,rr,len,rr*.4); p.c(shade(CHC[i],1.35),.95,lit*.5).tor(0,0,-.3,rr*.98,.028).tor(0,0,-.18-len+.06,rr*.98,.028); if(o.sign) sign(p,i,0,rr*.94,-.22-len*.52,rr*.62,lit*.6);
      if(lit>0) p.glow(0,rr,-.22-len*.55,.55+lit*.5,CHC[i],lit*.75); if(o.next===i) p.glow(0,rr,-.22-len*.55,.5+.12*sin(g.t*7),'#fff6c0',.55+.25*sin(g.t*7)); p.pop(); } }
  const chimes=(p,g)=>{ p.push().sc(.46); chimeSet(p,g,{gap:.42,H:3.0,r:.13,sign:1}); p.pop(); };
  function strike(i,k){ const q=CH[i]; q.v+=(R()<.5?-1:1)*(k||2.6); q.hit=G().t; AUDIO.solo('bell',LN[i],.85); AUDIO.solo('bell',LN[i]+12,.16); AUDIO.solo('kal',LN[i]-12,.22); }
  const port=()=>{ const l=G().lay; return l.vw<l.vh; };
  function chimesPlay(){ const gap=()=>port()?.64:.9; return recall({kind:'chimes',n:5,col:CHC,seq:SEQ,blind:1,gap:.6,lead:.5,hear:'Escute a canção da caixinha...',play:'Toque a canção da caixinha',help:'Se esquecer, toque no botão para escutar',bad:'Fufufu! O vento embaralhou... de novo!',good:'O vento parou para escutar!',
      note:(i)=>strike(i),pos:i=>[(i-2)*gap(),0,1.75+(i-2)*.06,gap()*.5,.62],
      draw:(p,g,st)=>{ chimeSet(p,g,{gap:gap(),H:3.0,r:port()?.18:.2,sign:1,next:st.next}); for(let k=0;k<5;k++){ const u=(g.t*.22+k*.2)%1; p.spr(2,-2.4+u*5,-.5,.7+k*.42+sin(u*5+k)*.2,.5,.16,'#ffffff',.10*sin(u*PI)); } },
      win:async()=>{ for(let k=0;k<2;k++) for(const i of k?[0,2,4]:[4,3,2,1,0]){ CH[i].v+=1.6; CH[i].hit=G().t; AUDIO.solo('bell',LN[i]+(k?0:12),k?.6:.32); await wait(k?.02:.09); } await wait(1.1); },
      stage:{w:p=>p?4.3:5.2,h:3.4,mid:1.62,tilt:.5,fw:.97,cy:.62,cyP:.55,fh:.58,fhL:.71} }); }

  // ---------- the music box at the window: first she listens, then she plays it with her fingers to remember ----------
  function boxSet(p,g,st){ const t=g.t, gp=.52, wd='#b9794a', gold='#ffcb4a'; // the box
    p.pat(2).c(wd,.65).box(0,0,.08,2.9,1.5,.92,.12).c(shade(wd,.82),.6).box(0,0,0,3.05,1.62,.16,.06).pat(0).c(gold,.95).box(0,0,.95,2.98,1.58,.09,.04); for(const s of [-1,1]) for(const q of [-1,1]) p.sph(s*1.45,q*.74,.1,.11);
    p.c('#ff9db8',.2).box(0,0,.98,2.6,1.24,.08,.04).c('#ffb8cc',.2); for(let i=0;i<9;i++) p.sph(-1.15+i*.288,-.52,1.05,.1,.06,.05);
    // the lid, open, with a little picture of a cloud and a moon inside
    p.push().at(0,-.76,1.02).rx(.32).pat(2).c(wd,.65).box(0,0,0,2.9,.18,1.5,.08).pat(0).c('#8fc8f5',.25).box(0,.1,.12,2.6,.04,1.26,.02).c('#fff3c0',.5,.35); front(p,.72,.14,.86).geo('moon',0,0,0,.24,.24,.06).pop(); p.c('#ffffff',.3,.12); for(const [x,z,r] of [[-.75,.42,.2],[-.5,.5,.26],[-.24,.42,.19],[.3,.3,.14],[.46,.33,.17]]) p.sph(x,.13,z,r,.05,r*.8); p.pop();
    // the crank turns while it sings
    p.push().at(1.52,0,.55).ry(PI/2).c(gold,.95).cyl(0,0,-.06,.1,.1,.14,.03).rz(t*3.2).cap(0,0,.1,.32,0,.1,.045).cap(.32,0,.1,.32,0,.3,.04).c('#f0584c',.8).sph(.32,0,.34,.1).pop();
    // the platform and the cat that turns on it
    p.c(gold,.95).cyl(0,-.06,1.04,.46,.42,.1,.03); p.push().at(0,-.06,1.14).rz(t*1.5).sc(1.55); PPL.cat(p,{mode:'idle',ph:0,seed:4,scale:1},{t,dt:.016,S:null},{noTurn:1,mood:'happy'}); p.pop();
    // the five stones
    for(let i=0;i<5;i++){ const x=(i-2)*gp, lit=max(0,1-(t-st.lit[i])/.62), nx=st.next===i?.5+.5*sin(t*7):0, k=1+lit*.16+nx*.06; p.c(gold,.95).push().at(x,.76,.52).rx(-PI/2).tor(0,0,0,.215*k,.035).pop(); p.c(CHC[i],.98,lit*.7+nx*.22).sph(x,.77,.52,.2*k,.12,.2*k); sign(p,i,x,.87,.52,.1*k,lit*.7+nx*.3); if(lit>0){ p.glow(x,.95,.52,.55+lit*.35,CHC[i],lit*.9); const u=1-lit; p.push().at(x+sin(u*6)*.08,.8,.85+u*1.1).sc(1.5*(1-u*.5)).c(CHC[i],.8,.3).sph(-.05,0,0,.075,.05,.058).cap(.02,0,.01,.02,0,.27,.017).cap(.02,0,.27,.13,0,.2,.024,.014).pop(); } } }
  window.BOX3=boxSet;
  function musicbox(){ const col=CHC, chord=[[60,64,67],[60,64,67],[57,60,64],[60,64,67],[60,64,67],[55,59,62]]; let k=0; return recall({kind:'box',n:5,col,seq:SEQ,guide:1,gap:.72,lead:1.0,rest:.5,hear:'Escute...',play:'Agora toque nas pedrinhas para lembrar',bad:'Quase! Escute mais uma vez...',good:'É essa a canção!',reset:()=>{ k=0; },
      note:(i,me)=>{ AUDIO.solo('bell',LN[i]+12,.62); AUDIO.solo('kal',LN[i],.34); if(!me) for(const m of chord[k%6]) AUDIO.solo('ep',m,.11); k++; },pos:i=>[(i-2)*.52,.8,.52,.28],draw:boxSet,
      win:async()=>{ const g=G(); for(const i of SEQ){ AUDIO.solo('bell',LN[i]+12,.3); AUDIO.solo('bell',LN[i]+7,.16); await wait(.16); } for(const m of [60,64,67,71,74]) AUDIO.solo('ep',m,.14); await wait(1.0); },
      stage:{w:3.7,h:3.0,mid:1.25,tilt:.34,cy:.6,cyP:.55,fh:.5,fhL:.7} }); }

  // ---------- Dona Broa's recipe: every ingredient has a sound, and the order is a song ----------
  const ING=['ovo','acucar','leite','farinha','canela'], INGN=['ovo...','açúcar...','leite...','farinha...','canela!'], INGC=['#ffd98a','#ff9fc0','#7fc4f5','#e8c48a','#c9744a'], INGM=[72,76,79,74,81];
  const place=i=>{ const a=PI*(1-(i+.5)/5); return [cos(a)*1.2,.34+sin(a)*.52]; };
  function ingredient(p,i,t){ if(i===0){ p.c('#7fc4f5',.8).cyl(0,0,0,.1,.06,.06,.02).cyl(0,0,.05,.06,.13,.1,.02).c('#ffe6cf',.55).geo('egg',0,0,.26,.14,.14,.14); }
    else if(i===1){ p.c('#ff9fc0',.85).geo('pot',0,0,0,.2,.2,.27).c('#ffffff',.3).sph(0,0,.25,.17,.17,.09); for(let k=0;k<6;k++) p.box(cos(k*1.1)*.08,sin(k*1.1)*.08,.3+(k%2)*.03,.055,.055,.055,.008); p.c('#c3ccd6',.95).cap(.06,.02,.3,.2,-.05,.48,.016); }
    else if(i===2){ p.c('#fdfdff',.92).cyl(0,0,0,.14,.14,.3,.05).cyl(0,0,.27,.13,.07,.12,.04).cyl(0,0,.36,.07,.075,.08,.02).c('#4f8ff0',.7).cyl(0,0,.43,.082,.082,.06,.02).c('#7fc4f5',.6); front(p,0,.135,.15).geo('drop',0,0,0,.065,.065,.02).pop(); }
    else if(i===3){ p.c('#f5e6c8',.25).box(0,0,0,.32,.24,.34,.08).c('#e8d2a8',.25).box(0,0,.32,.28,.2,.07,.03).c('#c9973f',.4); front(p,0,.125,.17); for(const s of [-1,1]) for(let k=0;k<3;k++) p.push().at(s*.028,-.05+k*.045,0).rz(s*-.6).geo('petal',0,0,0,.05,.05,.02).pop(); p.pop(); p.c('#e8574a',.5).cap(-.14,.0,.33,.14,0,.33,.022); }
    else { p.push().rx(.12); for(const [a,b] of [[-.07,0],[.07,0],[0,.07],[0,-.06]]) p.c('#b0653a',.35).cyl(a,b,0,.05,.05,.38,.012).c('#7a4022',.3).cyl(a,b,.375,.024,.024,.01,.003); p.c('#e8574a',.6).tor(0,0,.17,.115,.022).sph(0,.125,.17,.035).pop(); } }
  const CK={broa:{look:'broa',mode:'work',seed:3,ph:0},mar:{look:'marina',mode:'idle',seed:1,ph:0}};
  function cookSet(p,g,st){ const t=g.t, win=t-st.win, won=st.win>0;
    // the two cooks behind the table
    const cook=(e,x,k,turn)=>{ e.mood=won?'happy2':t-st.bad<1?'surprised':'happy'; e.mode=won?'lift':e===CK.broa&&st.mode==='listen'?'work':'idle'; p.push().at(x,-1.0,-.12).rz(PI/2+turn).sc(k); PPL.draw(p,e,{t:t,dt:g.dt,S:null},{noTurn:1}); p.pop(); }; cook(CK.broa,-.78,1.5,-.24); cook(CK.mar,.82,1.42,.24);
    // the table: a round top with a checked cloth
    p.pat(2).c('#c98f5c',.5).cyl(0,0,-.1,.5,.42,.5,.05).pat(0).c('#fffaf0',.3).cyl(0,.05,.36,1.62,1.62,.1,.05).c('#ff8fa6',.3).tor(0,.05,.45,1.56,.045); p.push().at(0,.05,0); p.c('#ffd0d8',.3); for(let k=0;k<18;k++){ const a=k/18*TAU; p.push().rz(a).at(1.58,0,.26).sph(0,0,0,.09,.25,.13).pop(); } p.pop();
    // the bowl, and what is already in it
    const n=st.seq.length, u=st.vis/n, lv=.12+u*.14, tilt=won?sin(win*9)*.05:0; p.push().at(0,-.38,.46).ry(tilt).c('#5aa8e8',.88).geo('bowl',0,0,0,.62,.62,.56).c('#ffffff',.7).tor(0,0,.35,.55,.02).c(mix('#fff6e0','#f0c47a',min(1,u*1.2)),.35).cyl(0,0,.1,.36,.4+u*.12,lv,.05); if(st.vis>0){ const a=won||t-st.lit[st.last|0]<.5?t*9:.6; p.pat(2).c('#b0774a',.4).cap(cos(a)*.16,sin(a)*.16,.22,cos(a+.5)*.42,sin(a+.5)*.3-.1,.85,.035,.045).pat(0); } p.pop();
    for(let i=0;i<5;i++){ const q=place(i), l=t-st.lit[i], h=l<.55?sin(l/.55*PI):0, nx=st.next===i?.5+.5*sin(t*7):0; p.push().at(q[0],q[1],.46+h*.5).ry(h*-.7*Math.sign(q[0]||.01)).rx(h*.5).sc(1.5+nx*.1); ingredient(p,i,t); p.pop(); if(nx) p.glow(q[0],q[1]+.1,.7,.5,'#fff3b0',.35+.3*nx); if(l<.5){ p.glow(q[0],q[1]+.15,.8,.55,INGC[i],(1-l/.5)*.55);
        // a bit of it flies into the bowl
        if(l>.12){ const v=(l-.12)/.38, x=q[0]*(1-v), y=q[1]+(-.38-q[1])*v, z=.95+sin(v*PI)*.55-v*.2; p.c(['#ffc93a','#ffffff','#ffffff','#fff3dc','#b0653a'][i],.6,.1); if(i===0) p.sph(x,y,z,.09); else for(let k=0;k<6;k++) p.sph(x+sin(k*2.1)*.07,y+cos(k*2.1)*.07,z+sin(k*5)*.06,i===2?.05:.032); } } }
    // done: the little cakes, with sugar and steam
    if(won&&win>.75){ const k=min(1,(win-.75)*4), s=k*(1+sin(min(1,(win-.75)*3)*PI)*.18); p.push().at(0,.62,.47).sc(s).c('#ffffff',.8).cyl(0,0,0,.4,.52,.05,.02).at(0,0,.3).sc(1.35); ITEM.draw(p,'bolinho',t); p.pop(); for(let j=0;j<3;j++){ const v=(t*.5+j/3)%1; p.spr(2,(j-1)*.16,.62,1.05+v*.7,.1+v*.14,null,'#ffffff',.3*sin(v*PI)*k); } } }
  function cook(){ return recall({kind:'cook',n:5,col:INGC,names:INGN,rounds:[[0,1,2],[0,0,1,2,3,4]],gap:.74,lead:1.0,rest:.45,hear:r=>r?'Agora a receita inteira! Olhe bem...':'Olhe a ordem...',play:r=>r?'A receita inteira, na ordem!':'Sua vez: na mesma ordem!',help:'Escute de novo no botão, se precisar',bad:n=>n>1?'Opa, desandou! Olhe mais uma vez...':'Quase! A ordem é outra...',next:'Isso! Agora o resto da massa...',good:'Que cheirinho bom!',
      note:(i,me)=>{ const m=INGM[i]; if(i===0){ AUDIO.solo('wood',76,.5); AUDIO.solo('kal',m,.75); } else if(i===1){ AUDIO.solo('shaker',60,1.2); AUDIO.solo('bell',m,.5); } else if(i===2){ AUDIO.solo('drip',m-12,.8); AUDIO.solo('ep',m,.6); } else if(i===3){ AUDIO.solo('whisper',60,.9,.35); AUDIO.solo('rub',m,.75); } else { AUDIO.solo('shaker',60,1); AUDIO.solo('harp',m,.55); AUDIO.solo('bell',m+12,.2); } AUDIO.solo('ep',m-24,.16); },
      pos:i=>{ const q=place(i); return [q[0],q[1],.74,.33]; },draw:cookSet,
      win:async()=>{ for(const m of [60,67,72,76,79,84]){ AUDIO.solo('kal',m,.4); await wait(.1); } for(const m of [60,64,67,71,74]) AUDIO.solo('ep',m,.16); await wait(1.7); },
      stage:{w:3.45,h:2.35,d:1.6,mid:.75,tilt:.05,cy:.6,cyP:.58,fh:.5,fhL:.62} }); }

  // ---------- the choir of frogs ----------
  const FRM=[55,60,64,67], FRC=['#4fae74','#7cc84a','#b6d23e','#f0b43a'], FRS=[1.35,1.18,1.02,.88];
  const frogAt=i=>[(i-1.5)*.92,(i%2?.18:-.06)];
  function frogSet(p,g,st){ const t=g.t; p.c('#3f8f8a',.95).cyl(0,0,-.16,2.02,2.02,.1,.05).c('#63b8a8',.95,.05).tor(0,0,-.07,1.97,.05); for(let k=0;k<5;k++){ const u=(t*.25+k*.2)%1; p.spr(3,sin(k*2.4)*1.3,cos(k*1.7)*.8,-.05,.1+u*.7,.06+u*.42,'#ffffff',(1-u)*.35,{k:.88}); }
    for(let i=0;i<4;i++){ const q=frogAt(i), l=t-st.lit[i], a=l<.5?1-l/.5:0, nx=st.next===i?.5+.5*sin(t*7):0; p.c('#5fae52',.6).cyl(q[0],q[1],-.06,.42,.42,.06,.025).c('#7cc45f',.6).tor(q[0],q[1],-.005,.38,.02); if(i===3) p.c('#ffb3cf',.5).push().at(q[0]+.3,q[1]-.12,0).sc(.12); if(i===3){ for(let k=0;k<6;k++) p.push().rz(k*1.047).ry(-.6).geo('petal',0,0,0,1,1,.2).pop(); p.c('#ffd23f',.5).sph(0,0,.2,.35).pop(); }
      p.push().at(q[0],q[1],.0+(a>0?sin(a*PI)*.1:0)).rz(PI/2+(1.5-i)*.12).sc(FRS[i]*2.35); FAUNA.frog(p,{seed:i*1.7,sing:a,col:FRC[i],u:0},{t,dt:.016,S:null},{noTurn:1}); p.pop(); if(a>0){ p.glow(q[0],q[1]+.2,.42,.75,FRC[i],a*.55); const u=1-a; p.push().at(q[0]+sin(u*6)*.1,q[1],.75+u*.9).sc(1.6*(1-u*.4)).c(FRC[i],.8,.3).sph(-.05,0,0,.075,.05,.058).cap(.02,0,.01,.02,0,.27,.017).cap(.02,0,.27,.13,0,.2,.024,.014).pop(); } if(nx) p.glow(q[0],q[1]+.2,.4,.65,'#fff3b0',.3+.3*nx); }
    for(const [x,y,h] of [[-1.7,-.72,1.3],[-1.5,-.95,1.0],[1.6,-.85,1.2],[1.78,-.62,.9]]){ p.c('#6fae4a',.4).cap(x,y,-.05,x+sin(t+x)*.05,y,h,.035,.02).c('#8a5a34',.4).cap(x+sin(t+x)*.05,y,h,x+sin(t+x)*.06,y,h+.3,.07); } }
  function frogs(){ return recall({kind:'sapos',n:4,col:FRC,rounds:[[0,1,2],[2,1,0,3],[0,2,1,3,2]],gap:.56,hear:'Escute o coral...',play:'Sua vez de reger!',bad:'Um sapo desafinou! De novo...',next:'Croac! Mais uma!',good:'Que coral!',
      note:i=>{ const m=FRM[i]; AUDIO.solo('wah',m,1.0,.13); AUDIO.solo('wah',m,.5,.08); AUDIO.solo('reed',m,.7,.24); AUDIO.solo('rub',m,.3); },pos:i=>{ const q=frogAt(i); return [q[0],q[1],.28,.44]; },draw:frogSet,
      win:async(st)=>{ const g=G(); for(let i=0;i<4;i++){ st.lit[i]=g.t+.0; AUDIO.solo('reed',FRM[i],.6,1.1); AUDIO.solo('wah',FRM[i],.5,.3); } await wait(1.5); },stage:{w:4.05,h:1.5,d:2.6,mid:.35,tilt:.02,cy:.57,cyP:.54,fh:.42,fhL:.56} }); }

  // ---------- shaking the big orange tree ----------
  const fruit=(p,r)=>{ p.c('#ff9422',.65).sph(0,0,0,r,r,r*.95).c('#58a844',.5).push().at(0,0,r*.92).ry(-.5).geo('leaf',r*.5,0,0,r*.6,r*.6,r*.14).pop(); };
  function shake(tr){ return new Promise(res=>{ const g=G(), m=M(); let taps=0, got=0, fruits=[], collecting=false, t0=g.t; A.cam(tr.x+.3,tr.y+.3,1.3,A.zoom(1.12),.7);
    const drop=()=>{ const f=tr.fruit.find(q=>!q.off); if(!f) return; f.off=true; const e=A.add({id:'fruta'+R(),x:tr.x+f.x,y:tr.y+f.y,z:f.z/ZK,vz:0,vx:f.x*1.1+(R()-.5)*.6+.25,vy:f.y*1.1+(R()-.5)*.6+.25,rad:.08,flat:1,rest:0,
        draw:(p,e)=>{ p.at(0,0,.095).rz((e.rot||0)*.6).rx(e.rot||0); fruit(p,.1); },
        update:(e,dt)=>{ if(e.rest) return; e.vz-=26*dt; e.z+=e.vz*dt; const nx=e.x+e.vx*dt, ny=e.y+e.vy*dt; if(W().walkable(nx,ny)||Math.hypot(nx-tr.x,ny-tr.y)<.9&&Math.hypot(nx-tr.x,ny-tr.y)>=Math.hypot(e.x-tr.x,e.y-tr.y)){ e.x=nx; e.y=ny; } else { e.vx*=-.4; e.vy*=-.4; } e.rot=(e.rot||0)+Math.hypot(e.vx,e.vy)*dt*8;
          if(e.z<=0){ e.z=0; if(e.vz<-3){ e.vz=-e.vz*.42; AUDIO.sfx('thud'); FX.puff(e.x,e.y,.05,2,'#f0e2c4',{sp:.3,up:.2,r:2}); const mm=M(); if(Math.hypot(mm.x-e.x,mm.y-e.y)<.45&&!e.bonk){ e.bonk=1; FX.burst(mm.x,mm.y,1.9,5,'#ffd23f',.8); FX.bark(mm,'Ai! Bem na cabeça!',1.4); } } else { e.vz=0; e.vx*=.9; e.vy*=.9; if(Math.hypot(e.vx,e.vy)<.05) e.rest=1; } } } }); fruits.push(e); };
    const hit=()=>{ taps++; tr.shake=1; m.mode='push'; m.modeT=g.t; AUDIO.sfx('shake'); A.shake(1.4,.2); FX.leaves(tr.x,tr.y,3.0,6); if(taps%2===1||R()<.5) drop(); if(taps>3&&R()<.5) drop(); };
    g.mini={kind:'shake',tr,st:()=>({taps,got}),down(x,y){ if(collecting) return; const q=W().toScr(tr.x,tr.y,1.8); if(Math.hypot(x-q[0],(y-q[1])*.8)<max(120,95*g.lay.s)) hit(); },auto(){ if(collecting) return null; const q=W().toScr(tr.x,tr.y,2); return [q[0],q[1]]; },
      update(dt){ tr.shake=max(0,(tr.shake||0)-dt*1.8); if(m.mode==='push'&&g.t-m.modeT>.35) m.mode='idle';
        if(!collecting&&fruits.length>=3&&fruits.filter(f=>f.rest).length>=3){ collecting=true; (async()=>{ await wait(.35); for(const f of fruits.filter(q=>q.rest)){ if(got>=3) break; await A.walk(m,f.x+.25,f.y+.25); A.face(m,[f.x,f.y]); m.mode='lift'; await wait(.15); A.remove(f.id); got++; AUDIO.sfx('fruit',{n:got}); FX.burst(f.x,f.y,.6,5,['#ffd23f','#fffdf8'],.7); await A.give('laranja',1,{quiet:1}); m.mode='idle'; }
            g.mini=null; A.follow(); await A.say('marina','(happy) Três laranjas! Perfeitas pro Seu Prego.'); if(fruits.length>3) await A.say('marina','As que sobraram ficam pras galinhas. Elas merecem.'); res(); })(); } },
      draw(c,g){ if(!collecting) MUI.cap(c,g,taps?'Mais! Chacoalha!':'Toque na árvore para chacoalhar',{a:min(1,(g.t-t0-.5)*3)}); } }; }); }

  // ---------- asking the luminhos for a little light ----------
  function luminhos(){ return new Promise(res=>{ const g=G(), m=M(), L=A.ents().filter(e=>e.kind==='lum'); let n=0, t0=g.t; A.cam(18.4,12.2,1.6,A.zoom(port()?.92:1.12),.8); for(const e of L){ e.hidden=false; e.bright=1; } const near=(x,y)=>{ let best=null, bd=1e9; for(const e of L){ if(e.caught||e.hidden) continue; const q=W().toScr(e.x,e.y,e.z||1.4), d=Math.hypot(x-q[0],y-q[1]); if(d<bd){ bd=d; best=e; } } return [best,bd]; };
    g.mini={kind:'lum',st:()=>({n}),auto(){ const e=L.find(q=>!q.caught&&!q.hidden); if(!e) return null; const q=W().toScr(e.x,e.y,e.z||1.4); return [q[0],q[1]]; },down(x,y){ if(n>=5) return; const [best,bd]=near(x,y); if(!best||bd>max(52,40*g.lay.s)){ AUDIO.sfx('tick'); return; }
        if(!best.dodged&&R()<.35){ best.dodged=1; best.free=1; best.x+=(R()-.5)*1.6; best.y+=(R()-.5)*1.2; AUDIO.sfx('pop'); FX.bark(best,'hihi!',.9); g.timers.push({t:g.t+.9,res:()=>{ best.free=0; }}); return; }
        best.caught=1; n++; AUDIO.sfx('catch',{n}); FX.burst(best.x,best.y,best.z||1.4,6,['#e8ffb0','#fffde0'],.8); const sx=best.x, sy=best.y, sz=best.z||1.4, tt=g.t;
        best.update=(e,dt,G)=>{ const u=min(1,(G.t-tt)/.5); e.x=sx+(m.x-sx)*u; e.y=sy+(m.y-sy)*u; e.z=sz+(1-sz)*u+sin(u*PI)*1.2; if(u>=1){ e.hidden=true; e.update=null; } };
        m.lamp=n; if(n>=5) (async()=>{ await wait(.7); g.mini=null; for(const e of L) if(!e.caught) e.bright=0; A.follow(); AUDIO.sfx('item'); await A.say('marina','(happy) A lanterna acendeu! Obrigada, luminhos!'); res(); })(); },update(){},
      draw(c,g){ MUI.head(c,g,n?'Bem de levinho...':'Toque nos luminhos, bem de levinho',{a:min(1,(g.t-t0-.4)*3)},[...Array(5)].map((_,k)=>k<n?{col:'#dfff9a'}:null)); } }; }); }

  // ---------- Dona Tartaruga's ride across the lake ----------
  async function turtle(dir){ const g=G(), m=M(), t=A.npc('tartaruga'); if(!t) return; A.cinema(1); const go=dir==='ilha';
    const route=go?[[12.4,13.4],[13.8,13.2],[15.3,13.4]]:[[13.8,13.2],[12.4,13.4],[11.1,13.3]];
    await A.walk(m,go?t.x+.6:t.x-.6,t.y+.4); AUDIO.sfx('hop'); m.hidden=true; t.rider=1; t.mode='idle'; await wait(.3); t.swim=1; A.follow(t);
    for(const p of route){ const x0=t.x, y0=t.y, d=Math.hypot(p[0]-x0,p[1]-y0), dur=d/.95, t0=g.t; A.face(t,p); while(g.t-t0<dur){ const u=(g.t-t0)/dur; t.x=x0+(p[0]-x0)*u; t.y=y0+(p[1]-y0)*u; if(R()<.05) FX.add({k:'ripple',x:t.x-.6*(go?1:-1),y:t.y+.2,life:1}); await wait(0); } }
    t.swim=go?1:0; t.rider=0; t.solid=go?false:1.15; if(!go) t.face=[1,0]; A.rebuild(); m.hidden=false; const land=go?[16.6,12.9]:[10.2,14]; m.x=go?16.2:10.6; m.y=go?13.2:13.8; AUDIO.sfx('hop'); await A.walk(m,land[0],land[1]); A.F.tart_ilha=go?1:0; A.F.ilha_vista=1; A.cinema(0); A.follow();
    await A.say('tartaruga',go?'Chegamos... Eu espero aqui... Tenho... tempo.':'Quando quiser... é só chamar... Devagar.'); }

  // ---------- the mine cart (and the switch at the fork) ----------
  const RA=[[1.4,7],[9,7]], RB=[[9,7],[12.4,4.8],[16.8,3]], RC=[[9,7],[12,8.8],[14.4,9.5],[17,10],[20.4,10.3]], RID={look:'marina',mode:'pump',ph:0,seed:1};
  function cartDraw(p,e,g){ const d=e.dir||[1,0]; let y=Math.atan2(d[1],d[0]); if(e.cyaw==null) e.cyaw=y; let dy=Math.atan2(sin(y-e.cyaw),cos(y-e.cyaw)); if(Math.abs(dy)>2) e.cyaw=y; else e.cyaw+=dy*min(1,(g.dt||.016)*9); p.push().rz(e.cyaw).at(0,0,.03+(e.rider?sin(g.t*21)*.005*(e.v||0):0)); PROP.cart(p,'#c4643f',e.wheel||0);
    const pa=e.rider?sin(g.t*9)*.4:.16; p.c('#5a5e6a',.7).cap(.14,0,.5,.14,0,.88,.03).push().at(.14,0,.88).ry(pa).c('#aeb8c4',.9).cap(-.3,0,0,.3,0,0,.024).c('#e8453c',.6).cap(-.3,-.12,0,-.3,.12,0,.03).cap(.3,-.12,0,.3,.12,0,.03).pop();
    if(e.rider){ const m=M(); RID.look=m.look; RID.spr=m.spr; RID.talk=m.talk; RID.mood=m.mood; RID.lamp=m.lamp; p.push().at(-.24,0,.5); PPL.draw(p,RID,g,{noTurn:1}); p.pop(); } if(e.spark&&g.t-e.spark<.4) for(let k=0;k<8;k++) p.c('#ffd23f',.6,.9).sph(.4+R()*.2,(R()-.5)*.6,R()*.4,.02); p.pop(); }
  async function rideAlong(cart,pts,spd){ const g=G(); pts=PROP.bend(pts); for(let i=1;i<pts.length;i++){ const a=pts[i-1], b=pts[i], d=Math.hypot(b[0]-a[0],b[1]-a[1]); if(d<.02) continue; let s=0; cart.dir=[(b[0]-a[0])/d,(b[1]-a[1])/d];
      while(s<d){ cart.v=min(spd,(cart.v||0)+(g.dt||.016)*2.4); const dt=min(.05,g.dt||.016); s+=cart.v*dt; const u=min(1,s/d); cart.x=a[0]+(b[0]-a[0])*u; cart.y=a[1]+(b[1]-a[1])*u; cart.wheel=(cart.wheel||0)+cart.v*dt*7; if(R()<cart.v*dt*1.2) AUDIO.sfx('rail'); await wait(0); } } }
  async function ride(){ const g=G(), m=M(), cart=A.npc('trolinho'), f=A.F; if(!cart) return; A.cinema(1); AUDIO.sfx('hop'); m.hidden=true; cart.rider=1; cart.v=0; A.follow(cart); await wait(.3);
    const fromEnd=!!f.trol_fim; let route; if(fromEnd) route=RC.slice().reverse().concat(RA.slice().reverse().slice(1)); else route=RA.concat((f.desvio?RC:RB).slice(1)); route=route.slice(); route.unshift([cart.x,cart.y]);
    AUDIO.sfx('pump'); await rideAlong(cart,route,3.4); cart.v=0;
    if(fromEnd){ f.trol_fim=0; cart.rider=0; m.hidden=false; m.x=2.8; m.y=7.7; AUDIO.sfx('hop'); A.cinema(0); A.follow(); return; }
    if(!f.desvio){ cart.spark=g.t; AUDIO.sfx('bonk'); A.shake(5,.5); AUDIO.sfx('bats'); for(const b of A.ents().filter(q=>q.kind==='bat')){ b.fly=1; b.ft=0; b.hidden=false; } await wait(.6);
      await A.say('marina','(scared) Beco sem saída! E os morcegos não gostaram nada da visita!'); await A.say('marina','(think) O trolinho precisa ir pro outro lado do desvio...'); await rideAlong(cart,RB.slice().reverse().concat(RA.slice().reverse().slice(1)),2.6); cart.rider=0; m.hidden=false; m.x=2.8; m.y=7.7; A.cinema(0); A.follow(); return; }
    await A.say('marina','(happy) Luz! A saída do morro!'); f.trol_fim=1; f.colina=1; cart.rider=0; m.hidden=false; m.x=19.8; m.y=10.8; A.cinema(0); await A.travel('colina','tunel'); }

  // ---------- the hill: gusts on the rope bridge, arriving at the Peak ----------
  let gustT=0, held=false;
  function tick(dt,g){ if(!g.S) return; for(const q of CH){ q.v+=(-q.a*30-q.v*1.6)*dt+(g.key==='colina'?(R()-.5)*g.wind(21,8)*6*dt:0); q.a=max(-.6,min(.6,q.a+q.v*dt)); }
    if(g.key!=='colina'){ g.gust=1; g.bridgeSway=0; return; } const f=A.F; gustT+=dt; const cyc=gustT%5.4, gu=f.final_pico?0:(cyc>3.6?sin((cyc-3.6)/1.8*PI):0); g.gust=f.final_pico?.4:1+gu*2.4; g.bridgeSway=sin(g.t*3.1)*(.06+gu*.32); g.gustNow=gu;
    const m=g.M, on=m.x>16.1&&m.x<19.9&&Math.abs(m.y-7.3)<.7;
    if(gu>.25&&R()<dt*14) FX.wind(m.x-2,m.y+1,1);
    if(on&&gu>.45&&!held&&!m.hidden){ held=true; m.held=m.path; m.heldCb=m.onArrive; m.path=null; m.onArrive=null; m.mode='hold'; if(!f.ponte_rajada){ f.ponte_rajada=1; FX.bark(m,'Segura firme!',1.6); } AUDIO.sfx('wind'); }
    if(held&&(gu<.25||!on)){ held=false; m.mode='idle'; if(m.held){ m.path=m.held; m.onArrive=m.heldCb; m.held=null; } }
    if(m.x>19.9&&!f.pico&&!g.busy) A.run(STORY.arrivePico); }

  // ---------- the flight home on a cloud ----------
  const FLY=[{look:'marina',mode:'sit',mood:'happy',seed:1,ph:0,noSit:1},{mode:'idle',ph:0,seed:2}];
  const cloudRide=(p,e,g)=>{ p.push(); FAUNA.sopro(p,e,g); p.pop(); if(e.rider){ const k=e.size||1, m=M(); FLY[0].spr=m.spr; const y=PPL.yawOf(e,g); p.push().at(0,0,sin(g.t*2.2)*.07+.19*k).rz(y); p.push().at(-.02*k,0,0); PPL.draw(p,FLY[0],g,{noTurn:1}); p.pop().push().at(.12*k,.0,.02).sc(.95); PPL.cat(p,FLY[1],g,{noTurn:1}); p.pop().pop(); } };
  async function flight(){ const g=G(), m=M(), s=A.npc('sopro'), mg=A.npc('mingau'); A.cinema(1); s.hold=1; s.draw=cloudRide; s.far=1;
    for(let k=0;k<30;k++){ s.x+=(m.x-s.x)*.15; s.y+=(m.y-s.y)*.15; s.z+=(1.2-s.z)*.15; await wait(.03); } AUDIO.sfx('hop'); m.hidden=true; mg.hidden=true; s.rider=1; s.face=[1,1]; A.follow(s);
    await A.say('marina','(happy) Segura firme, Safira!'); AUDIO.sfx('wind'); for(let k=0;k<70;k++){ s.z+=.08+k*.003; s.x+=.02; if(k%6===0) FX.wind(s.x-1,s.y+1,2); await wait(.03); }
    A.F.final=1; await A.wipe(()=>{ W().enter('vila','nuvem'); const old=A.npc('sopro'); if(old) old.hidden=true; const s2=A.add({id:'nuvem',x:14.6,y:13,z:9,size:6,rider:1,draw:cloudRide,hold:1,solid:false,flat:1,face:[1,1],far:1}); A.G.M.hidden=true; const mm=A.npc('mingau'); if(mm){ mm.hidden=true; mm.hold=1; } A.follow(s2); },'#cfeaff');
    const s2=A.npc('nuvem'); UI.toast('Vila Ventania','ao entardecer',3); for(let k=0;k<90;k++){ s2.z=max(1.2,9-k*.1); if(k%8===0) FX.wind(s2.x+1,s2.y,1); await wait(.03); }
    AUDIO.sfx('land'); FX.puff(s2.x,s2.y,.1,12,'#ffffff',{sp:1.2,up:.3,r:6}); s2.rider=0; const M2=A.G.M; M2.hidden=false; M2.x=14.6; M2.y=13.1; const mm=A.npc('mingau'); if(mm){ mm.hidden=false; mm.x=15.1; mm.y=13.3; }
    for(let k=0;k<30;k++){ s2.size=max(1,6-k*.18); s2.z=1.6; await wait(.03); } A.remove('nuvem'); const s3=A.npc('sopro'); if(s3){ s3.hidden=false; s3.x=s2.x; s3.y=s2.y; } if(mm) mm.hold=0;
    A.cinema(0); A.follow(); await STORY.homecoming(); }
  return {shake,luminhos,turtle,ride,cartDraw,tick,chimes,chimesPlay,musicbox,cook,frogs,flight,recall,strike,sign,front,CH,SEQ,CHC,SYM,LN};
})();
