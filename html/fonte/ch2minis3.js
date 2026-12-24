// ===== Marina — chapter 2: the little games and the rides of the dream =====
// The band's call and response, fruits that fall upwards, breathing with a giant, dunes that sing, a floor of lights, a dance lesson,
// the bubble bus, the bird in sneakers, the teleporter, the crank and the flight home.
const MINI2=(()=>{
  const G=()=>A.G, M=()=>A.G.M, wait=s=>A.wait(s), sin=Math.sin, cos=Math.cos, PI=Math.PI, max=Math.max, min=Math.min, abs=Math.abs, R=Math.random, Q=Math.SQRT1_2;
  const mg=()=>A.npc('mingau'), port=()=>{ const l=G().lay; return l.vw<l.vh; };
  const hideBoth=h=>{ M().hidden=h; const m=mg(); if(m){ m.hidden=h; m.hold=h?1:0; if(!h){ m.x=M().x-.6; m.y=M().y+.5; m.path=null; } } };
  const LUL=AUDIO.LUL.seq, LN=AUDIO.LUL.notes, COLS=MINI.CHC;
  const note3=(p,x,y,z,s,c,em)=>p.push().at(x,y,z).sc(s).c(c,.8,em==null?.35:em).sph(-.05,0,0,.075,.05,.058).cap(.02,0,.01,.02,0,.27,.017).cap(.02,0,.27,.13,0,.2,.024,.014).pop();

  // ---------- the parts of the ship, at a glance ----------
  function parts(){ return A.page(T_('Peças da nave: {n} de 4 no lugar.',{n:STORY.installed()}),{art:(c,w,h,t)=>{ ART3.sky(c,w,h,'#1a1046','#5a2f7a','#33205f'); const n=4, gap=w/(n+.4);
      STORY.PARTS.forEach((k,i)=>{ const x=gap*(i+.7), y=h*.42, on=!!A.F['p_'+k], have=A.has(k), r=min(gap*.42,h*.33); c.save(); c.fillStyle=on?'rgba(255,226,122,.32)':'rgba(255,255,255,.1)'; c.beginPath(); c.arc(x,y,r,0,TAU); c.fill(); if(on){ c.strokeStyle='#ffe27a'; c.lineWidth=2.5; c.stroke(); } c.globalAlpha=on||have?1:.3; UI.icon(c,k,x,y+sin(t*2+i)*2,r*.95); c.restore(); c.font='800 '+max(11,min(14,w*.034))+'px '+MUI.FNT; c.textAlign='center'; c.fillStyle=on?'#ffe27a':have?'#bff9ff':'#b8acd8'; c.fillText(T_(on?'no lugar':have?'na mochila':'perdida'),x,h*.9); }); },btn:'OK'}); }

  // ---------- the band: Tum-Tum plays a bit, Marina plays it back ----------
  const PADS=[{col:'#f0584c',n:'tum...'},{col:'#ffd23f',n:'pá!'},{col:'#7ff6ff',n:'tss...'}], TT={mode:'idle',seed:1,ph:0,id:'tumtum'};
  const padAt=i=>[(i-1)*1.12,i===1?.5:.24];
  function bandSet(p,g,st){ const t=g.t; p.push().at(0,-.86,-.02).rz(PI/2).sc(1.36); TT.talk=0; ALIEN.tumtum(p,TT,g,{noTurn:1,port:1}); p.pop(); p.c('#33256e',.6).cyl(0,-.1,-.24,2.0,2.0,.14,.05).c('#ff7ff0',.6,.4).tor(0,-.1,-.12,1.98,.03);
    PADS.forEach((P,i)=>{ const q=padAt(i), l=max(0,1-(t-st.lit[i])/.32), nx=st.next===i?.5+.5*sin(t*7):0; p.push().at(q[0],q[1],-.1-l*.05); if(i===2){ p.c('#8a8f9a',.85).cyl(0,0,-.02,.2,.06,.1,.02).cap(0,0,0,0,0,.52,.03).push().at(0,0,.52).sc(1.2).ry(-.1+sin(t*22)*.14*l).rx(cos(t*19)*.1*l).c('#ffcb4a',.96,l*.45+nx*.25).geo('cone',0,0,-.03,.5,.5,.12).c('#fff0b0',.95,l*.5).tor(0,0,-.02,.36,.012).tor(0,0,-.025,.44,.012).c('#7ff6ff',.8,.4).sph(0,0,.09,.06).pop(); }
      else { const r=i?.45:.56, h=i?.38:.56; p.c(P.col,.82,l*.35).geo('drum',0,0,0,r,r,h).c('#ffcb4a',.95).tor(0,0,h*.95,r*.95,.03).tor(0,0,h*.06,r*.93,.03); for(let k=0;k<8;k++){ const a=k*PI/4; p.cap(cos(a)*r*1.02,sin(a)*r*1.02,h*.12,cos(a)*r*1.02,sin(a)*r*1.02,h*.88,.016); } p.c('#fffaf0',.5,l*.6+nx*.35).cyl(0,0,h*.96,r*.88,r*.88,.05,.02).c(P.col,.6,l*.6).cyl(0,0,h*1.0,r*.34,r*.34,.045,.01); }
      p.pop(); if(l>0) p.glow(q[0],q[1]+.1,.45,.6+l*.4,P.col,l*.9); if(l>.02) p.spr(3,q[0],q[1],-.01,.5+(1-l)*.6,null,P.col,l*.8,{k:.84}); if(nx) p.glow(q[0],q[1]+.15,.4,.6,'#fff3b0',.3+.3*nx); }); }
  function rhythm(){ return MINI.recall({kind:'rhythm',n:3,col:PADS.map(q=>q.col),names:PADS.map(q=>q.n),rounds:[[0,1,0],[0,0,1,2],[0,2,1,0,1],[0,0,1,2,0,1]],gap:.44,lead:.6,rest:.3,hear:'Escute o Tum-Tum...',play:'Sua vez!',bad:'Ops! De novo...',next:'Isso!',good:'O groove voltou!',
      note:i=>{ if(i===0){ AUDIO.solo('kick2',60,1.2); AUDIO.solo('tom',38,.5); } else if(i===1) AUDIO.solo('snare',60,1.3); else { AUDIO.solo('prato',60,1.3); } },pos:i=>{ const q=padAt(i); return [q[0],q[1],.34,.55]; },draw:bandSet,
      win:async()=>{ for(const [i,w] of [[0,.16],[0,.16],[1,.16],[2,.16],[0,.16],[1,.1],[1,.1]]){ const n=['kick2','snare','prato'][i]; AUDIO.solo(n,60,1.1); await wait(w); } await wait(.5); },stage:{w:3.65,h:2.2,d:1.6,mid:.55,tilt:.06,cy:.57,cyP:.56,fh:.5,fhL:.6} }); }

  // ---------- a dance lesson with Vó Disco: she shows the steps, Marina dances them back ----------
  const DC=['#ff7ff0','#ffe27a','#7ff6ff','#9aff8a'], DM=[60,67,64,72], DPOS=[[-1.05,.86],[-.36,1.06],[.36,1.06],[1.05,.86]];
  const MOVES=[{arm:[[1.6,1.2,.2],[1.4,-.5,.3]],roll:-.3,yaw:.25,leg:[[.1,.1,.35],[0,0,.05]]},{arm:[[2.8,.35,.1],[2.8,.35,.1]],hy:-.25,z:.16,leg:[[-.1,.3,.12],[-.1,.3,.12]]},{arm:[[1.4,-.5,.3],[1.6,1.2,.2]],roll:.3,yaw:-.25,leg:[[0,0,.05],[.1,.1,.35]]},{arm:[[.6,1.3,.3],[.6,1.3,.3]],z:.05,skirt:1}];
  const DAN={v:{look:'vodisco',seed:2,ph:0},m:{look:'marina2',seed:1,ph:0}};
  function danceSet(p,g,st){ const t=g.t, i=st.last, dt=i==null?9:t-st.lit[i], k=max(0,min(1,dt/.09))*max(0,min(1,(.62-dt)/.3)), won=st.win>0; // the floor
    p.c('#1f1548',.6).box(0,-.35,-.12,2.9,2.1,.12,.05); for(let a=0;a<4;a++) for(let b=0;b<2;b++){ const c=DC[(a+b*2)%4], e=won?.35+.5*max(0,sin(t*9+a+b*2)):.12+.3*max(0,sin(t*3+a*1.3+b)); p.c(mix(c,'#1f1548',.35),.7,e).box(-1.05+a*.7,-.82+b*.7,-.03,.64,.64,.05,.025); }
    const who=(e,x,act)=>{ e.mood=won?'happy2':'happy'; const K=act?k:0; e.mode=won?'dance':K>0?'pose':'idle'; e.pose=MOVES[i||0]; e.poseK=K; p.push().at(x,-.42,.02).rz(PI/2+(act&&i===3?min(1,dt/.5)*TAU*(dt<.62?1:0):0)).sc(1.18); PPL.draw(p,e,{t,dt:g.dt,S:null},{noTurn:1}); p.pop(); }; const lis=st.mode==='listen'||st.mode==='wait'; who(DAN.v,-.62,lis||won); who(DAN.m,.62,!lis||won);
    // the mirror ball
    p.push().at(0,-.9,2.18).c('#5a66a8',.8).sph(0,0,0,.25); for(let r=0;r<7;r++){ const b=(r-3)*.42, n=max(4,Math.round(cos(b)*13)); for(let q=0;q<n;q++){ const a=q/n*TAU+t*.7+r*.3, tw=max(0,sin(t*3.1+q*2.3+r*4.1)), hot=tw>.93; p.c(hot?'#ffffff':['#aebcf0','#d5dcff','#8f9fe0','#ffc6ee'][(q+r*2)%4],.95,hot?.8:.06).push().rz(a).ry(-b).box(.248,0,-.045,.022,.098,.09,.008).pop(); } } p.c('#8a8f9a',.6).cap(0,0,.25,0,0,1.6,.012).pop().glow(0,-.7,2.18,.55,'#c8d2ff',.16);
    // the four steps
    DPOS.forEach((q,j)=>{ const l=max(0,1-(t-st.lit[j])/.45), nx=st.next===j?.5+.5*sin(t*7):0; p.push().at(q[0],q[1],-.02-l*.05).c('#3d2d80',.6).cyl(0,0,-.08,.34,.32,.1,.03).c(DC[j],.85,.2+l*.6+nx*.35).cyl(0,0,-.01,.29,.29,.07,.03); p.c('#fffdf8',.6,.3+l*.4); if(j===3){ let c=null; for(let z=0;z<=9;z++){ const a=-.4+z*.55, d=[cos(a)*.13,sin(a)*.13,.075]; if(c) p.cap(...c,...d,.022); c=d; } p.push().at(c[0],c[1],.06).rz(-.4+9*.55+.2).geo('tri',0,0,0,.065,.065,.03).pop(); } else p.push().at(0,0,.055).rz([PI/2,PI,-PI/2][j]).geo('tri',0,.05,0,.12,.11,.03).box(0,-.07,0,.07,.17,.03,.01).pop(); p.pop(); if(l>0) p.glow(q[0],q[1]+.05,.2,.6,DC[j],l*.85); if(nx) p.glow(q[0],q[1]+.05,.2,.5,'#fff3b0',.3+.3*nx); }); }
  function dance(){ return MINI.recall({kind:'dance',n:4,col:DC,names:['pra cá!','pra cima!','pra lá!','e gira!'],rounds:[[0,2,1],[0,2,0,3],[2,0,1,1,3]],gap:.62,lead:.8,rest:.4,hear:'Olhe os passos da Vó Disco...',play:'Dance igualzinho!',bad:'Tropeçou! Mais uma vez...',next:'Que gingado!',good:'Rainha da pista!',eye:1,
      note:i=>{ AUDIO.solo('fbass',DM[i]-24,.7,.28); AUDIO.solo('ep',DM[i]+12,.55); AUDIO.solo('ep',DM[i]+16-(i===1?0:1),.25); AUDIO.solo(i%2?'clap':'kick2',60,.7); AUDIO.solo('hat',60,1.2); },pos:i=>[DPOS[i][0],DPOS[i][1],0,.36],draw:danceSet,
      win:async()=>{ for(let k=0;k<8;k++){ AUDIO.solo(k%2?'clap':'kick2',60,.9); AUDIO.solo('fbass',[36,36,43,45][k%4],.7,.2); AUDIO.solo('ep',[72,76,79,81,84,81,79,76][k],.4); await wait(.21); } await wait(.3); },stage:{w:3.1,h:2.5,d:2.4,mid:.9,tilt:.04,cy:.6,cyP:.56,fh:.55,fhL:.74} }); }

  // ---------- the bubble fruit tree: shake it and the fruits fall... up ----------
  function fruits(){ return new Promise(async res=>{ const g=G(), tr=A.prop('arvorebolha'), Mm=M(); A.cinema(1); await A.walk(Mm,18.6,8.4); A.face(Mm,[tr.x,tr.y]); Mm.mode='push';
    await A.cam(tr.x+.3,tr.y+.3,2.7,A.zoom(.94),.7); g.treeShake=g.t; AUDIO.sfx('shake'); await wait(.5); Mm.mode='idle'; A.cinema(0);
    // they float on a sheet in front of the tree: a goes right, b goes up (in tiles)
    const S0=()=>g.lay.s*S3, base=()=>window.__G.toScr(tr.x+.9,tr.y+.9,0), F=[[-.85,1.7],[-.3,1.5],[.35,1.55],[.85,1.8],[.05,2.3]].map(([a,b],i)=>({a,b,va:(R()-.5)*.35,vb:.12+R()*.15,ph:i*1.7,k:i%3,caught:0,gone:0})); g.fruitHidden=1; const at=f=>[tr.x+.9+Q*f.a-SE*Q*f.b,tr.y+.9-Q*f.a-SE*Q*f.b,CE*f.b], scr=f=>{ const w=at(f); return R3.project(...w); };
    let got=0, t0=g.t; const pops=[];
    const finish=async()=>{ g.mini=null; g.fruitHidden=0; A.follow(); if(got) await A.give('frutabolha',got); else await A.say('marina','(surprised) Escaparam todas pro céu! Vou chacoalhar de novo.'); if(got&&got<4&&A.count('frutabolha')<4) await A.say('marina','(think) Preciso de mais algumas... a árvore já está cheia de novo!'); res(); };
    g.mini={kind:'fruits',st:()=>F,auto(){ const f=F.find(q=>!q.caught&&!q.gone); if(!f) return null; const q=scr(f); return [q[0],q[1]]; },down(x,y){ let best=null, bd=1e9; for(const f of F){ if(f.caught||f.gone) continue; const q=scr(f), d=Math.hypot(x-q[0],y-q[1]); if(d<bd){ bd=d; best=f; } } if(best&&bd<max(50,.42*S0())){ best.caught=g.t; got++; AUDIO.sfx('catch',{n:got}); AUDIO.solo('kal',LN[got%5],.6); } },
      // the fruits bob under an invisible ceiling that keeps them on the screen, even a small one; after a while they escape upwards
      update(dt){ let live=0; const l=g.lay, B=base(), s=S0(), top=(B[1]-max(140,l.vh*.27))/s, lft=(40-B[0])/s, rgt=(l.vw-40-B[0])/s, esc=g.t-t0>9;
        for(const f of F){ if(f.caught||f.gone) continue; live++; const w=g.wind(tr.x,tr.y); f.vb+=dt*(.24+sin(g.t+f.ph)*.07); f.vb*=Math.pow(.72,dt); f.va+=(sin(g.t*1.7+f.ph)*.27+w*.3)*dt; f.va*=Math.pow(.6,dt); f.a+=f.va*dt; f.b+=f.vb*dt; if(!esc&&f.b>top){ f.b=top; f.vb=-abs(f.vb)*.3-.05; } if(f.a<lft){ f.a=lft; f.va=abs(f.va)+.05; } if(f.a>rgt){ f.a=rgt; f.va=-abs(f.va)-.05; } if((esc&&scr(f)[1]<-30)||g.t-t0>15) f.gone=1; }
        if(!live&&!this.done){ this.done=1; g.timers.push({t:g.t+.4,res:finish}); } },
      d3(p,g){ for(const f of F){ if(f.gone) continue; const w=at(f); if(f.caught){ const u=(g.t-f.caught)/.4; if(u>1) continue; p.spr(4,...w,.25+u*.35,null,'#ffffff',1-u,{rot:u}).glow(...w,.4+u*.4,'#fff0fa',(1-u)*.8); continue; } PROP2.fruitB(p,w[0],w[1],w[2],.24,f.k,sin(g.t*6+f.ph)*.06); } },
      draw(c,g){ MUI.head(c,g,'Toque nas frutas-bolha antes que elas subam!',{a:min(1,(g.t-t0)*3)},[...Array(5)].map((_,k)=>k<got?{col:'#ff9ae0'}:null)); } }; }); }

  // ---------- breathing with the giant: hold to fill the bubble, let go to empty it ----------
  function breath(){ return new Promise(res=>{ const g=G(), c0=A.npc('calmo'); let held=false, r=.25, t0=g.t, good=0, lastPh=0, okPk=0, okTr=0, close=null, flash=-9, capT=g.t, was=0; const fx=[]; AUDIO.hush(1); const CAL={mode:'idle',seed:1,ph:0,id:'calmo',bare:1};
    const per=6.4, tgt=()=>.55-.4*cos((g.t-t0)*TAU/per), end=v=>{ g.mini=null; STAGE.close(); AUDIO.hush(0); res(v); }; const CH=[[60,64,67,71],[57,60,64,69],[53,60,65,69]];
    STAGE.open({w:3.0,h:3.0,d:.8,mid:1.5,tilt:.42,cy:.58,cyP:.53,fh:.56,fhL:.72,veil:'#141b44',va:.74,fn:(p,g)=>{ const t=g.t, T=.36+tgt()*.86, B=.36+r*.86; p.push().at(0,-1.5,-.35).rz(PI/2).sc(.88); const keep=g.mini; ALIEN.calmo(p,CAL,g,{noTurn:1}); p.pop(); const y=.55, z=1.5; for(let k=0;k<26;k++){ const a=k/26*TAU+t*.12; p.c('#dcebff',.5,.8).sph(cos(a)*T,y,z+sin(a)*T,.028); }
        p.push().at(0,y,z).rz(t*.6).c('#ffcb4a',.95); p.geo('mola',0,0,-.24,.13).pop().glow(0,y,z,.5,'#ffe27a',.45); R3.glass(q=>q.c('#cfe6ff',.98).al(.16).sph(0,y,z,B).al(1)); p.c('#ffffff',.6,.8).sph(-B*.42,y+B*.55,z+B*.55,.05+B*.03); for(const f of fx){ const k=(t-f.t)/1.3; if(k>1) continue; R3.glass(q=>q.c('#ffffff',.9).al(.5*(1-k)).sph(cos(f.a)*(.9+k),y,z+sin(f.a)*(.9+k)+k*.4,.1*(1-k)+.02).al(1)); } }});
    g.mini={kind:'breath',get r(){ return r; },st:()=>({ph:((g.t-t0)%per)/per,r,tgt:tgt(),good}),down(x,y){ if(MUI.inside(close,x,y)){ AUDIO.sfx('tap'); end(false); return; } if(!held){ AUDIO.solo('whisper',60,1,per*.45); for(const m of CH[good%3]) AUDIO.solo('str',m,.5,per*.42); } held=true; }, up(){ if(held) AUDIO.solo('whisper',50,.8,per*.45); held=false; },
      update(dt){ r+=(held?1:-1)*dt*(.8/(per/2)); r=max(.12,min(1,r)); const ph=((g.t-t0)%per)/per; if(ph<.5!==was<.5) capT=g.t; was=ph; if(lastPh<.5&&ph>=.5) okPk=abs(r-tgt())<.24;
        if(lastPh>.8&&ph<.2){ okTr=abs(r-tgt())<.26; if(okPk&&okTr){ good++; flash=g.t; const n=[72,76,79][min(2,good-1)]; AUDIO.solo('bell',n,.7); AUDIO.solo('bell',n+7,.35); for(let k=0;k<8;k++) fx.push({a:k/8*TAU,t:g.t}); if(good>=3) g.timers.push({t:g.t+1.1,res:()=>end(true)}); } okPk=0; } lastPh=ph; },
      draw(c,g){ const ph=((g.t-t0)%per)/per; MUI.head(c,g,g.t-t0<3?'Segure para encher, solte para esvaziar':ph<.5?'Inspire... (segure)':'Solte...',{pop:g.t-capT,bg:ph<.5?'#ffe27a':'#fffdf8'},[0,1,2].map(k=>k<good?{col:'#ffe27a',t:flash}:null)); close=MUI.close(c,g); } }; }); }

  // ---------- the singing dunes and the floor of lights (both answer when Marina stops on them) ----------
  let seq=0, wasMv=false, floorKey=null;
  function dunesAt(g){ if(g.key!=='deserto'||A.F.cilindro_saiu) return; const m=g.M; for(let k=0;k<5;k++){ const p=WORLD.S.deserto.props.find(q=>q.id==='duna'+k); if(Math.hypot(m.x-p.at[0],m.y-p.at[1])<.8){ singDune(k); return; } } }
  const ring=k=>{ const g=G(); g.duneLit=g.duneLit||[]; g.duneLit[k]=g.t; AUDIO.solo('bell',LN[k],.85); AUDIO.solo('kal',LN[k]-12,.4); AUDIO.solo('vox',LN[k]-12,.35,.7); };
  function singDune(k){ AUDIO.hushFor(6); ring(k); FX.puff(M().x,M().y,.1,8,'#ffd8c0',{sp:.7,up:.5,r:3.4}); FX.note(M().x,M().y,2.4,COLS[k]); if(k===LUL[seq]){ seq++; G().duneSeq=seq; if(seq>=LUL.length){ seq=0; A.run(wakeStatue); } } else { seq=k===LUL[0]?1:0; G().duneSeq=seq; } }
  async function wakeStatue(){ const f=A.F, g=G(), st=A.prop('rosto'); A.cinema(1); AUDIO.hush(1); await wait(.7); for(let i=0;i<6;i++){ const k=LUL[i]; ring(k); AUDIO.solo('str',LN[k]-12,.6,.7); await wait(.56); } for(const m of [48,60,64,67,72]) AUDIO.solo('str',m,.55,2.2);
    await A.cam(st.x,st.y,2,A.zoom(1),1); A.shake(3,.8); AUDIO.sfx('lift'); await wait(.6); f.rosto_acordado=1; await wait(.8);
    await A.say('rosto','Mmmmm... Quem canta a canção da moça de vermelho?'); await A.say('marina','(surprised) Sou eu, a Marina! É a canção da minha mãe!'); await A.say('rosto','Então este cilindro canta melhor com você. Mil anos ele cantou só pra mim.');
    f.cilindro_saiu=1; AUDIO.sfx('find'); await wait(.4); AUDIO.hush(0); A.cinema(0); A.follow(); await A.give('cilindro'); await A.say('mingau','Uma estátua de mil anos chorando de emoção. Isso eu nunca tinha visto. Nem sonhado.'); }
  const START=[0,1,1,1,0,0,1,0,1];
  function floorReset(){ G().floor=START.slice(); }
  function floorAt(g){ if(g.key!=='piramide'||A.F.pista_ok||!A.F.portao) return; const m=g.M, i=Math.floor((m.x-9.6)/1.6), j=Math.floor((m.y-10.6)/1.6); if(i<0||j<0||i>2||j>2) return; const fx=m.x-9.6-i*1.6, fy=m.y-10.6-j*1.6; if(fx>1.5||fy>1.5) return; stepTile(j*3+i); }
  function stepTile(k){ const g=G(); if(!g.floor) floorReset(); g.tileT=g.tileT||[]; const i=k%3, j=Math.floor(k/3); for(const [di,dj] of [[0,0],[1,0],[-1,0],[0,1],[0,-1]]){ const a=i+di, b=j+dj; if(a<0||b<0||a>2||b>2) continue; g.floor[b*3+a]^=1; g.tileT[b*3+a]=g.t; }
    AUDIO.note('ep',[72,76,79,81,84,88,79,76,72][k],.55); AUDIO.note('clap',60,.25); if(g.floor.every(v=>v)) A.run(()=>party('piramide')); }
  function tick(dt,g){ const m=g.M; if(!m) return; const mv=m.moving; if(wasMv&&!mv&&!g.busy&&!g.mini){ dunesAt(g); floorAt(g); } wasMv=mv; if(g.key!=='deserto') seq=0;
    if(g.key==='piramide'&&floorKey!==g.props){ floorKey=g.props; if(!A.F.pista_ok) floorReset(); else g.floor=null; } if(g.key!=='piramide') floorKey=null; }

  // ---------- the gate of rhythm: the disc goes in, the groove comes out ----------
  async function gate(){ const g=G(); A.cinema(1); AUDIO.hush(1,.2); for(let k=0;k<8;k++){ AUDIO.solo(k%2?'snare':'kick2',60,1); if(k%2) AUDIO.solo('ohat',60,.7); await wait(.24); } A.F.portao=1; g.gateT=g.t; AUDIO.hush(0); AUDIO.sfx('lift'); A.rebuild(); await wait(1.2); A.cinema(0); await A.say('marina','(happy) O groove do Tum-Tum abriu a porta!'); }

  // ---------- parties: the market finds its groove, the pyramid lights up ----------
  async function party(where){ const g=G(), f=A.F, add=(L,k)=>{ for(const [id,x,y,lk] of L) if(!A.npc(id)) A.add({id,look:lk,x,y,mode:'dance',solid:false,rad:.25,seed:x*k}); };
    if(where==='feira'){ A.cinema(1); AUDIO.playSong('feira'); const v=A.npc('vodisco'); if(v) v.mode='dance'; add([['d1',12.2,12.6,'danca1'],['d2',15.8,10.2,'danca2'],['d3',16.4,12.4,'danca3']],1);
      for(let k=0;k<10;k++) FX.burst(10+R()*9,7+R()*7,1.5+R(),6,['#ff7ff0','#7ff6ff','#ffe27a'],1); await A.cam(17,8,1.2,A.zoom(.8),1.2); await wait(1.6); A.cinema(0); A.follow(); return; }
    if(where==='piramide'){ f.pista_ok=1; A.cinema(1); await wait(.3); AUDIO.sfx('secret'); f.festa=1; AUDIO.playSong('piramide'); add([['d1',7.6,12.6,'danca1'],['d2',16.4,11.2,'danca2'],['d3',15.8,15.6,'danca3'],['d4',8.6,15.8,'vodisco']],2);
      await A.cam(12,6,3,A.zoom(.72),1.4); await wait(1.4); await A.say('volt','A PISTA ACENDEU! Bip-bop-BUM!'); await A.say('lux','Festa! Festa! Abre o topo, Volt!'); f.topo_aberto=1; AUDIO.sfx('lift'); await wait(1);
      g.starFx={t0:g.t,from:[12,4.4,4.35],dur:2.6}; AUDIO.note('bell',88,.6); await wait(2.7); g.starFx=null; f.estrela_dada=1; A.cinema(0); A.follow(); await A.give('estrela');
      f.tele=1; await A.say('volt','Leva a estrela, terráquea! E o tele-transportador ali do canto já tem energia: zuuum, direto pra Cratera.'); await A.say('lux','Volta quando quiser dançar. A gente nunca desliga. Quer dizer, desliga. Mas volta.'); } }

  // ---------- rides ----------
  async function busRide(to){ const g=G(), b=A.npc('onibus'), Mm=M(), here=A.here(); A.cinema(1); await A.walk(Mm,b.x-.9,b.y-.3); AUDIO.sfx('hop'); hideBoth(true); b.rider=1; b.cat=1; A.follow(b);
    const dir=here==='feira'?1:-1; for(let k=0;k<70;k++){ b.lift=k*k*.03; b.x+=dir*.035*(k/70); await wait(.016); } AUDIO.sfx('wind');
    await A.travel(to,here==='feira'?'feira':'jardim',{quiet:1,noWalkIn:1,hideM:1,setup:()=>{ const b=A.npc('onibus'); if(b){ b.rider=1; b.cat=1; b.lift=110; A.follow(b); } }}); const b2=A.npc('onibus'); hideBoth(true); b2.rider=1; b2.cat=1; b2.lift=110; A.follow(b2); for(let k=0;k<60;k++){ b2.lift=110*(1-k/59)*(1-k/59); await wait(.016); } b2.lift=0; AUDIO.sfx('land');
    b2.rider=0; b2.cat=0; const e=WORLD.S[to].entries[here]; Mm.x=e[0]; Mm.y=e[1]; hideBoth(false); A.cinema(0); A.follow(); await STORY.arrive(to,here); }
  async function birdRide(to){ const g=G(), here=A.here(), p=A.npc('pernalta'), Mm=M(); A.cinema(1); await A.walk(Mm,p.x-.6,p.y+.2); AUDIO.sfx('hop'); hideBoth(true); p.rider=1; A.follow(p); p.walking=1;
    const S=WORLD.S[here], ex=S.exits.find(x=>x.to===to), out=[ex.at[0]+(to==='deserto'?1.6:-2.2),ex.at[1]+(to==='deserto'?1.6:0)]; p.path=[[ex.at[0],ex.at[1]],out]; p.spd=2.6; for(let k=0;k<200&&p.path;k++) await wait(.05);
    let st=null; await A.travel(to,here,{quiet:1,noWalkIn:1,hideM:1,setup:()=>{ const q=A.npc('pernalta'), E=WORLD.S[to].entries[here]; st=[q.x,q.y]; q.rider=1; q.x=E[0]+(to==='deserto'?-2.2:1.6); q.y=E[1]+(to==='deserto'?0:1.6); A.follow(q); }}); const p2=A.npc('pernalta'), E=WORLD.S[to].entries[here]; hideBoth(true); p2.rider=1; A.follow(p2); p2.path=[st]; p2.spd=2.4; for(let k=0;k<160&&p2.path;k++) await wait(.05);
    p2.rider=0; AUDIO.sfx('land'); Mm.x=E[0]; Mm.y=E[1]; hideBoth(false); A.cinema(0); A.follow(); await STORY.arrive(to,here); }
  async function teleport(to){ const g=G(), Mm=M(), here=A.here(), pad=A.prop('tele'); A.cinema(1); await A.walk(Mm,pad.x,pad.y-.1); const m=mg(); if(m){ m.hold=1; m.path=[[pad.x+.4,pad.y+.3]]; } AUDIO.sfx('lift'); g.beam={t0:g.t,x:pad.x,y:pad.y};
    await wait(1.1); hideBoth(true); await A.travel(to,'tele',{quiet:1,noWalkIn:1,hideM:1,setup:()=>{ const q=A.prop('tele'); G().beam={t0:G().t,x:q.x,y:q.y}; }}); hideBoth(true); await wait(.8); hideBoth(false); AUDIO.sfx('land'); await wait(.4); g.beam=null; A.cinema(0); A.follow(); await STORY.arrive(to,'tele'); }

  // ---------- the opening: the music box falls out of the sky ----------
  async function crash(){ const g=G(), Mm=M(), sh=A.prop('nave'); g.shipHidden=1; hideBoth(true); A.cinema(1); await A.cam(sh.x,sh.y,1,A.zoom(.95),.01);
    g.fall={t0:g.t,dur:1.6,x:sh.x,y:sh.y}; AUDIO.sfx('wind'); await wait(1.6); g.fall=null; g.shipHidden=0; A.shake(7,.9); AUDIO.sfx('thud'); AUDIO.sfx('bonk'); FX.puff(sh.x,sh.y,.3,18,'#e6d8fa',{sp:2.2,up:.8,r:9}); FX.burst(sh.x,sh.y,1,16,['#ffd23f','#ff9ae0','#fffdf8'],1.6);
    await wait(.9); Mm.x=sh.x+1.5; Mm.y=sh.y+1.1; hideBoth(false); Mm.mode='scared'; await wait(.8); Mm.mode='idle'; A.cinema(0); A.follow(); }

  // ---------- the crank: wind the box round and round until the lullaby plays through ----------
  function crank(){ return new Promise(res=>{ const g=G(); let ang=0, prev=null, done=0, t0=g.t, close=null, ctr=[0,0], RR=60, drag=false, moved=g.t; const notes=[]; AUDIO.hush(1); const end=v=>{ g.mini=null; STAGE.close(); AUDIO.hush(0); res(v); };
    const adv=d=>{ ang+=d; moved=g.t; const n=Math.floor(ang/PI); while(done<n&&done<6){ const k=LUL[done]; AUDIO.solo('bell',LN[k]+12,.8); AUDIO.solo('kal',LN[k],.45); AUDIO.solo('ep',LN[k]-12,.2); notes.push({t:g.t,k,x:(R()-.5)*1.2}); done++; if(done>=6) (async()=>{ await wait(.5); for(const m of [60,64,67,71,74]) AUDIO.solo('ep',m,.16); await wait(1.3); end(true); })(); } };
    const cx=()=>port()?0:1.35, cz=()=>port()?.62:1.5; // the big crank faces the player
    STAGE.open({w:p=>p?2.9:4.6,h:p=>p?4.1:2.9,d:.6,mid:p=>0,tilt:.62,cy:.58,cyP:.57,fh:.66,fhL:.74,fn:(p,g)=>{ const t=g.t, P=port(); p.push().at(P?0:-1.15,-.1,P?1.75:.12).sc(P?1.0:1.18); PROP2.ship(p,g,{crank:1,spring:1,cyl:1,star:1,turnA:ang,turn:done>=6||t-moved<.15?1:0}); p.pop(); const X=cx(), Z=cz(), r=.72; p.push().at(X,.45,Z).basis(1,0,0,0,0,-1,0,1,0); for(let k=0;k<24;k++){ const a=k/24*TAU; p.c('#ffe27a',.5,.7).sph(cos(a)*r,sin(a)*r,-.04,.022); }
        p.c('#7a5236',.5).cyl(0,0,-.16,.3,.3,.14,.04).c('#ffcb4a',.95).cyl(0,0,-.04,.2,.2,.12,.04).rz(ang).cap(0,0,.08,r,0,.08,.075,.065).sph(r,0,.08,.09).c('#f0584c',.85,g.t-moved>1.2?.2+.2*sin(t*6):0).cap(r,0,.12,r,0,.34,.13,.13).pop(); const a0=ang+.55; if(done<6&&t-moved>.6){ p.push().at(X,.45,Z).basis(1,0,0,0,0,-1,0,1,0).c('#fff3b0',.5,.9); let c=null; for(let k=0;k<=7;k++){ const a=a0+k*.12, d=[cos(a)*(r+.26),sin(a)*(r+.26),0]; if(c) p.cap(...c,...d,.03); c=d; } p.push().at(c[0],c[1],-.03).rz(a0+.84).geo('tri',0,.06,0,.1,.1,.05).pop().pop(); }
        for(const n of notes){ const u=(t-n.t)/1.8; if(u>1) continue; note3(p,(P?0:-1.15)+n.x+sin(u*5)*.1,.5,(P?3.4:2.2)+u*1.0,2.0*(1-u*.5),COLS[n.k]); } }});
    const S=g.stage; S.mid=port()?1.9:1.35;
    g.mini={kind:'crank',st:()=>({ctr,R:RR,done}),update(){ S.mid=port()?1.9:1.35; const a=STAGE.toScr(cx(),.45,cz()), b=STAGE.toScr(cx()+.72,.45,cz()); ctr=[a[0],a[1]]; RR=Math.hypot(b[0]-a[0],b[1]-a[1]); },down(x,y){ if(MUI.inside(close,x,y)){ AUDIO.sfx('tap'); end(false); return; } if(done>=6) return; drag=true; prev=Math.atan2(y-ctr[1],x-ctr[0]); if(Math.hypot(x-ctr[0],y-ctr[1])<RR*.55||Math.hypot(x-ctr[0],y-ctr[1])>RR*2.6) adv(PI/3); },
      move(x,y){ if(!drag||done>=6) return; const a=Math.atan2(y-ctr[1],x-ctr[0]); let d=a-prev; if(d>PI) d-=TAU; if(d<-PI) d+=TAU; prev=a; if(d>0) adv(d); else if(d<-.02) adv(-d*.6); }, up(){ drag=false; },
      draw(c,g){ MUI.head(c,g,done>=6?'A caixinha cantou!':'Gire a manivela para dar corda',{bg:done>=6?'#ffe27a':'#fffdf8'},LUL.map((k,i)=>i<done?{col:COLS[k]}:null)); close=MUI.close(c,g); } }; }); }

  // ---------- lift off, the flight home, waking up ----------
  async function launch(){ const g=G(), f=A.F, Mm=M(), sh=A.prop('nave'); f.lancado=1; A.cinema(1); AUDIO.playSong('voo'); await A.walk(Mm,sh.x+1.1,sh.y+.9); AUDIO.sfx('hop'); hideBoth(true);
    g.shipHidden=1; g.lift={t0:g.t,x:sh.x,y:sh.y}; A.shake(3,2); await A.cam(sh.x,sh.y,2,A.zoom(.85),1); await wait(2.4); f.voo=1; await flight(); g.lift=null; await A.wipe(()=>{ g.stage=null; },'#fff4e2'); g.shipHidden=0; hideBoth(false); A.cinema(0); await STORY.ending(); A.follow(); }
  // the set is flat on the screen: x goes right, z goes up, y comes to the player
  function flight(){ return new Promise(res=>{ const g=G(); let sx=0, tx=0, got=0, t0=g.t, items=[], spawnT=.6, vx=0; const ST=[...Array(56)].map(()=>[R()*2-1,R(),R()]), PLN=[['#ff9ac0','#ffd2a0',-.62,3.5,.5],['#7fd8e8',null,.7,8,.3],['#ffd27a','#ffb0a0',-.4,13,.36]];
    const H=()=>port()?6.4:4.4, Wd=()=>H()*g.lay.vw/g.lay.vh, zS=()=>-H()*.3; const end=()=>{ g.mini=null; res(); };
    STAGE.open({w:p=>p?6.4*A.G.lay.vw/A.G.lay.vh:6,h:4.4,mid:0,d:0,tilt:Math.asin(SE),cy:.5,fw:1,fwL:1,fh:9,fhL:1,va:1,vd:7.5,veil:'#150c38',fn:(p,g)=>{ const T=g.t-t0, t=g.t, h=H(), w=Wd(); for(const [a,b,r,c,al] of [[-.35,.25,.75,'#ff5fb0',.34],[.4,-.2,.8,'#4fb8ff',.26],[.1,.5,.6,'#a070ff',.34]]) p.glow(a*w,-6,b*h+sin(T*.2+a*9)*.2,r*h,c,al); // the deep of space, the stars that rush by
        for(const s of ST){ const z=h*.62-((s[1]+T*(.07+s[2]*.22))%1)*h*1.24, l=.03+s[2]*.22; p.c(s[2]>.5?'#fff3d0':'#cfd8ff',.3,1).cap(s[0]*w*.6,-3-s[2]*2,z,s[0]*w*.6,-3-s[2]*2,z+l,.014+s[2]*.012); }
        for(const [c,rg,x,tt,r] of PLN){ const u=(T-tt)/7; if(u<-.1||u>1.2) continue; const z=h*.8-u*h*1.6; p.c(c,.5,.12).sph(x*w*.5,-4,z,r*1.3); if(rg) p.c(rg,.5,.2).push().at(x*w*.5,-4,z).rx(.5).ry(.35).tor(0,0,0,r*2,.07).pop(); }
        if(T>13){ const k=min(1,(T-13)/10), e=k*k*(3-2*k), r=.5+e*1.9, z=h*.62+r*.5-e*h*.34; p.push().at(0,-4.6,z).rz(t*.12).c('#4f9ff0',.85,.1).sph(0,0,0,r); for(const [a,b,s] of [[.2,.3,.44],[1.9,-.2,.5],[3.2,.35,.4],[4.6,-.1,.46],[5.5,.6,.3],[2.6,-.75,.34]]) p.c('#7fd070',.4,.06).push().rz(a).ry(-b).sph(r*.8,0,0,r*.24,r*s*.8,r*s*.62).pop(); for(let q=0;q<7;q++) p.c('#ffffff',.3,.15).push().rz(q*.9+.4).ry(-(q%3-1)*.5).sph(r*.99,0,0,r*.06,r*.26,r*.07).pop(); p.pop().glow(0,-4,z,r*1.6,'#8fc8ff',.35*e); }
        for(const it of items){ const z=h*.55-it.v*h*1.1, x=it.x*w*.42; if(it.got){ const u=(t-it.got)/.5; p.spr(4,x,.2,z,.3+u*.5,null,'#ffffff',1-u,{rot:u}); continue; } note3(p,x-.03,.1,z-.12,2.0+sin(t*3+it.k)*.12,COLS[it.k],.45); p.glow(x,.0,z+.1,.42,COLS[it.k],.35); }
        const X=sx*w*.42; p.push().at(X,.2,zS()+sin(t*2)*.05).ry(max(-.4,min(.4,vx*.5))).rz(sin(t*.8)*.2).at(0,0,-.75).sc(.68); PROP2.ship(p,g,{crank:1,spring:1,cyl:1,star:1,fire:1+.15*sin(t*30),flying:1,turn:1,crew:1}); p.pop(); }});
    g.mini={kind:'flight',st:()=>({T:g.t-t0,got}),auto(){ const it=items.filter(q=>!q.got&&q.v<.74).sort((a,b)=>b.v-a.v)[0]; return it?[g.lay.vw*(.5+it.x*.42),g.lay.vh*.7]:null; },down(x){ tx=(x/g.lay.vw-.5)/.42; }, move(x){ tx=(x/g.lay.vw-.5)/.42; }, up(){},
      update(dt){ const T=g.t-t0, o=sx; sx+=(max(-1,min(1,tx))-sx)*min(1,dt*5); vx=vx*.8+(sx-o)/max(.001,dt)*.2; spawnT-=dt; if(spawnT<=0&&T<20){ spawnT=.8; const n=g._fl=((g._fl||0)+1); items.push({x:sin(n*1.9)*.8,v:-.02,k:LUL[(n-1)%6],got:0}); }
        for(const it of items){ it.v+=dt*.2; if(!it.got&&abs(it.v-.77)<.07&&abs(it.x-sx)<.3){ it.got=g.t; got++; AUDIO.solo('bell',LN[it.k]+12,.7); AUDIO.solo('kal',LN[it.k],.4); } } items=items.filter(it=>it.v<1.1&&!(it.got&&g.t-it.got>.5)); if(T>24&&!this.done){ this.done=1; g.timers.push({t:g.t+.5,res:end}); } },
      draw(c,g){ const T=g.t-t0; MUI.cap(c,g,T>19?'A Terra!':T<4.5?'Arraste a nave e pegue as notas da canção':T_(got===1?'{n} nota':'{n} notas',{n:got}),{bg:T>19?'#bfe6ff':'#fffdf8'}); } }; }); }

  // ---------- drawn over the world: a star falling down a beam, the teleporter's light, the falling box ----------
  function over(p,g){ const t=g.t;
    if(g.starFx){ const u=min(1,(t-g.starFx.t0)/g.starFx.dur), e=u*u*(3-2*u), a=g.starFx.from, b=[g.M.x,g.M.y,1.5], x=a[0]+(b[0]-a[0])*e, y=a[1]+(b[1]-a[1])*e, z=a[2]+(b[2]-a[2])*e+sin(u*PI)*.6; p.push().at(x,y,z).rz(t*2).sc(1.1); ITEM.draw(p,'estrela',t); p.pop(); p.glow(x,y,z,.9,'#ffe27a',.7); for(let k=0;k<6;k++) p.spr(4,x+sin(t*3+k*2)*.4,y,z+cos(t*2.4+k*1.7)*.35,.1,null,'#fff6c0',.8,{rot:t+k}); }
    if(g.beam){ const u=min(1,t-g.beam.t0), a=.25+.6*sin(u*PI); R3.glass(q=>q.c('#c8fbff',0,1).pat(7).al(a).cyl(g.beam.x,g.beam.y,.1,.72,.72,3.6,.02).al(1).pat(0)); for(let k=0;k<12;k++){ const v=(t*1.2+k/12)%1, an=k*2.4; p.c('#ffffff',.3,1).sph(g.beam.x+cos(an)*.5,g.beam.y+sin(an)*.5,.1+v*3,.03); } p.glow(g.beam.x,g.beam.y,.8,1.4,'#9ff6ff',a*.6); }
    if(g.fall){ const u=min(1,(t-g.fall.t0)/g.fall.dur), k=1-u; p.push().at(g.fall.x+k*3.4,g.fall.y-k*3.4,k*k*11).rz(-PI/4).ry(-.75+u*.55).sc(1.12); PROP2.ship(p,g,{fire:.7,flying:1,crew:2}); p.pop(); for(let q=0;q<8;q++){ const v=(t*3+q/8)%1; p.c('#cfc4e8',.2,.2).sph(g.fall.x+k*3.4+v*1.6,g.fall.y-k*3.4-v*1.6,k*k*11+1+v*2.2,.1+v*.2*(1-v)); } }
    if(g.lift){ const u=t-g.lift.t0, z=max(0,u-.6); p.push().at(g.lift.x,g.lift.y,z*z*2.6).rz(-PI/4).ry(-.2*max(0,1-u*1.4)).sc(1.12); PROP2.ship(p,g,{crank:1,spring:1,cyl:1,star:1,fire:min(1.2,u),turn:1,crew:1}); p.pop(); if(u<2.4) for(let q=0;q<10;q++){ const v=(t*1.4+q/10)%1, a=q*2.4; p.c('#e6d8fa',.2,.15).sph(g.lift.x+cos(a)*v*1.6,g.lift.y+sin(a)*v*1.6,.1+v*.3,.22*(1-v)); } } }
  // a giant mushroom is a trampoline in low gravity: down she squashes, up she goes, and floats back down
  async function bounce(x,y){ const g=G(), Mm=M(), zc=3.72, x0=Mm.x, y0=Mm.y, tx=x+.04, ty=y+.04; A.cinema(1); A.face(Mm,[x,y]);
    const hop=async(dur,f)=>{ const t0=g.t; for(;;){ const u=min(1,(g.t-t0)/dur); f(u); if(u>=1) break; await wait(.016); } };
    const hit=(k,n)=>{ g.mushHit={x,y,t:g.t,k}; AUDIO.sfx('pop'); AUDIO.note('kal',n,.55); AUDIO.note('bell',n+12,.25); FX.puff(x,y,zc,6,'#ffffff',{sp:.6,up:.3,r:3}); };
    Mm.mode='hold'; await wait(.22);
    await hop(.55,u=>{ Mm.x=x0+(tx-x0)*u; Mm.y=y0+(ty-y0)*u; Mm.z=zc*u+sin(u*PI)*1.3; Mm.mode='lift'; }); hit(1,72);
    await hop(.12,u=>{ Mm.z=zc-sin(u*PI)*.35; Mm.mode='hold'; }); await hop(1.5,u=>{ Mm.z=zc+sin(u*PI)*3.6; Mm.mode=u<.55?'lift':'idle'; Mm.spin=u*TAU; }); Mm.spin=0; hit(.7,76);
    await hop(.1,u=>{ Mm.z=zc-sin(u*PI)*.25; Mm.mode='hold'; }); await hop(.8,u=>{ Mm.z=zc+sin(u*PI)*1.4; Mm.mode=u<.5?'lift':'idle'; }); hit(.45,79);
    await hop(.6,u=>{ Mm.x=tx+(x0-tx)*u; Mm.y=ty+(y0-ty)*u; Mm.z=zc*(1-u)+sin(u*PI)*1.1; Mm.mode='idle'; });
    Mm.z=0; Mm.x=x0; Mm.y=y0; Mm.mode='idle'; Mm.stopT=g.t; AUDIO.sfx('land'); FX.puff(Mm.x,Mm.y,.1,8,'#e6d8fa',{sp:.8,up:.5,r:4}); A.cinema(0); }
  return {parts,rhythm,dance,fruits,breath,gate,party,busRide,birdRide,teleport,crash,crank,launch,flight,floorReset,tick,over,bounce};
})();
