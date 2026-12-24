// ===== The people of chapter 5: mum and dad, a very small sister, a pharmacist who loves jazz, a trio, five friends who cannot keep a secret =====
const ALIEN5=(()=>{
  const sin=Math.sin, cos=Math.cos, PI=Math.PI, max=Math.max, min=Math.min, abs=Math.abs, Q=PI/4, GOLD='#ffcb4a', {LOOKS,HATS,HELD,OPEN,onFace,face}=PPL;
  // ---------- hats (drawn around a head of size one, looking along +x) ----------
  Object.assign(HATS,{
    // a cone of card with a pompon
    festa(p,L){ const c=L.hatCol||'#4fc3e8', d=L.band||'#ffd23f'; p.push().at(-.08,.0,.72).ry(-.16).rx(L.torto||-.12); p.c(c,.5).geo('cone',0,0,0,.52,.52,1.25).c(d,.5); for(let k=0;k<3;k++) p.tor(0,0,.1+k*.34,.485-k*.135,.045); p.lod(-1); for(let q=0;q<10;q++) p.c(['#ffffff','#ff5f7e','#7fd05a'][q%3],.4).sph(d?.26:.26,0,0,.09); p.lod(0).c(d,.35).sph(0,0,1.26,.17); for(let q=0;q<6;q++) p.sph(cos(q*1.05)*.11,sin(q*1.05)*.11,1.26+(q%2?.08:-.06),.1); p.pop(); },
    // a paper crown
    coroa(p,L){ const c=L.hatCol||GOLD; p.push().ry(-.12).at(-.06,0,.62); p.c(c,.75,.06).cyl(0,0,0,.86,.9,.3,.03); for(let k=0;k<9;k++){ p.push().rz(k*TAU/9+.35).at(.89,0,.28).ry(.1).basis(0,1,0,0,0,1,1,0,0); p.c(c,.75,.06).geo('tri',0,.1,-.03,.33,.34,.06).c(['#ff5f7e','#4fc3e8','#7fd05a'][k%3],.6,.1).sph(0,.42,0,.09); p.pop(); } for(let k=0;k<9;k++) p.push().rz(k*TAU/9+.35).at(.9,0,.13).ry(PI/2).c(['#ff5f7e','#4fc3e8','#7fd05a'][(k+1)%3],.7,.08).geo('star5',0,0,-.02,.1,.1,.05).pop(); p.pop(); },
    touquinha(p,L){ p.push().ry(-.1).c('#ffffff',.45).cyl(-.05,0,.4,.98,1.0,.26,.05).sph(-.06,0,.78,1.02,1.03,.36).c(L.hatCol||'#ff8fa8',.45).cyl(-.05,0,.42,1.0,1.0,.12,.03).pop(); }});
  OPEN.festa=1; OPEN.coroa=1;
  // ---------- things in the hand ----------
  Object.assign(HELD,{
    baloes(p,e,G,ang){ p.ry(-ang); const t=G.t, L=[[.0,.14,.98,'#ff5f7e'],[.16,-.08,1.12,'#ffd23f'],[-.14,-.12,1.04,'#4fc3e8'],[.04,.04,1.34,'#7fd05a']]; for(const [x,y,z,c] of L){ const w=sin(t*1.2+z*5)*.03; p.c('#e8e0d0',.3).cap(0,0,0,x+w,y,z-.16,.005).c(c,.85,.04).geo('egg',x+w,y,z,.14,.14,.135).c(shade(c,.86),.6).geo('cone',x+w,y,z-.18,.024,.024,.04).c('#ffffff',.6,.35).sph(x+w+.055,y+.055,z+.07,.02,.02,.03); } },
    livro5(p,e,G,ang){ p.ry(-ang+.5).at(.03,-.06,.02).c('#4a5f9a',.5).box(0,0,-.13,.05,.2,.27,.012).c('#fffaf0',.35).box(.006,.008,-.12,.036,.2,.25,.006).c('#ffd23f',.5).push().at(.028,0,.01).ry(PI/2).geo('star5',0,0,0,.05,.05,.01).pop(); },
    saquinho(p,e,G,ang){ p.ry(-ang+.1).at(.02,0,.02).c('#fffaf0',.45).cyl(0,0,-.12,.05,.075,.2,.01).c('#e2483f',.5); for(let k=0;k<6;k++) p.push().rz(k*PI/3).box(.058,0,-.12,.02,.026,.2,.004).pop(); p.lod(-1); for(let k=0;k<9;k++) p.c(k%2?'#fffdf0':'#ffeaa8',.3).sph(cos(k*2.4)*.035,sin(k*2.4)*.035,.1+(k%3)*.02,.03); p.lod(0); },
    rosa(p,e,G,ang){ p.ry(-ang+.3); PROP3.bouquet(p,0,0,-.05,'#ffd23f','#ff6b8b',1.0); },
    colher5(p,e,G,ang){ p.ry(-ang+.6).c('#d8dfe6',.9).cap(0,0,-.08,0,0,.14,.01).sph(0,0,.17,.018,.032,.042); }});
  // ---------- who is who ----------
  const E='#2b1a12', M=LOOKS.marina, D1='#7a4a32', D2='#8f5a3a', D3='#66402c', D4='#b07850';
  Object.assign(LOOKS,{
    marina8:Object.assign({},M,{bag:null,scarf:null,shoes:'#ff9fb4'}),
    marina9:Object.assign({},M,{top:'#ffffff',estrela:'#ee4f3f',low:'skirt',skirt:'#2f4f8a',legs:'#ffffff',shoes:'#2f3044',bag:null,scarf:null,mochila:'#ee4f3f',bare:1}),
    marina10:Object.assign({},M,{top:'#ffffff',estrela:'#ee4f3f',low:'skirt',skirt:'#2f4f8a',legs:'#ffffff',shoes:'#2f3044',bag:null,scarf:null,hat:'coroa',bare:1}),
    dade:{size:'adult',skin:'#f8d0b2',cheek:'#ef9a86',hair:'#5a3826',hairStyle:'short',nape:1,beard:'short',beardCol:'#5a3826',top:'#fffaf0',vest:'#3f6f9f',colete:1,low:'pants',pants:'#4a4a5c',bare:1,shoes:'#7a4a32',eye:E,tall:1.07},
    lise:{size:'adult',skin:'#ffdcc6',cheek:'#ff8f86',hair:'#6b3a26',hair2:'#8a5236',hairStyle:'long',top:'#fff3e2',low:'dress',dress:'#8f7ad8',dress2:'#fff3e2',legs:'#ffdcc6',bare:1,shoes:'#e8875a',colares:['#ffd23f'],eye:E,tall:1.03},
    basilio:{size:'old',skin:'#eabf9a',cheek:'#e88f76',hair:'#f4f1ea',hairStyle:'bald',mustache:'#f4f1ea',brows:'#f4f1ea',glasses:1,top:'#cfe6f2',jacket:'#ffffff',coat:1,tie:'#2f9a6a',low:'pants',pants:'#6a7a6a',shoes:'#5a3a2a',eye:E,tall:1.02},
    cida:{size:'big',skin:D2,cheek:'#b5604a',hair:'#1c1412',hairStyle:'bun',hat:'touquinha',hatCol:'#ff8f5a',top:'#ffd98a',low:'skirt',skirt:'#e2574a',apron:'#ffffff',bare:1,shoes:'#8a5a3a',hold:'pin',eye:E,tall:1.02},
    nestor:{size:'adult',skin:D4,cheek:'#d07a5a',hair:'#2f201a',hairStyle:'curly',top:'#fff0c8',low:'pants',pants:'#8a6a4a',apron:'#3f9a62',bare:1,shoes:'#5a3a2a',hold:'rosa',eye:E,tall:1.04},
    lola:{size:'adult',skin:D1,cheek:'#b0584a',hair:'#1f1512',hair2:'#33231d',hairStyle:'curly',top:'#e2483f',low:'skirt',skirt:'#2b2a38',bare:1,shoes:'#e2483f',sax:1,colares:['#ffcb4a'],eye:E,tall:1.05},
    dodo:{size:'old',skin:D3,cheek:'#a04a3a',hair:'#efe9de',hairStyle:'short',hat:'flatcap',hatCol:'#5a6a7a',beard:'short',beardCol:'#f1ece2',top:'#fffaf0',vest:'#7a4a34',colete:1,low:'pants',pants:'#4a4a5c',shoes:'#2f2430',baixo:1,eye:E,tall:1.04},
    nico:{size:'adult',skin:'#ffdcc6',cheek:'#ff9a86',hair:'#d8743a',hair2:'#ec9152',hairStyle:'bob',glasses:1,top:'#ffd23f',stripes:'#2b2a38',low:'pants',pants:'#3f6f9f',bare:1,shoes:'#ffffff',hold:'baqueta',freck:1,eye:E,tall:1.02},
    milton:{size:'big',skin:'#f0bf96',cheek:'#ef8a72',hair:'#8a5a3a',hairStyle:'short',hat:'palheta',hatCol:'#e2483f',mustache:'#8a5a3a',top:'#ffffff',stripes:'#e2483f',low:'pants',pants:'#fff0d0',bare:1,shoes:'#7a4a32',hold:'saquinho',eye:E},
    luisa:{size:'adult',skin:'#e9b58e',cheek:'#e08a72',hair:'#c9743e',hair2:'#dd8f58',hairStyle:'bob',glasses:1,top:'#ffe9a8',low:'skirt',skirt:'#2f8f9a',bare:1,shoes:'#e2574a',hold:'livro5',colares:['#ff8fa8'],eye:E,tall:1.04},
    bel:{size:'kid',skin:D1,cheek:'#b0584a',hair:'#1f1512',hair2:'#33231d',hairStyle:'curly',ribbon:'#ffd23f',top:'#ffd23f',low:'shorts',pants:'#e2609a',legs:D1,shoes:'#ffffff',hat:'festa',hatCol:'#ff8fa8',eye:E,tall:1.03},
    alice:{size:'kid',skin:'#ffe0cc',cheek:'#ff9a90',hair:'#f0c050',hair2:'#ffd976',hairStyle:'braids',ribbon:'#4fb0e8',top:'#ffffff',low:'dress',dress:'#5fb0f0',dress2:'#ffffff',legs:'#ffffff',shoes:'#e2574a',eye:'#2a3a5a',freck:1},
    cecilia:{size:'kid',skin:'#e9b58e',cheek:'#e88a6a',hair:'#2a1c16',hairStyle:'bob',glasses:1,top:'#fffaf0',low:'dress',dress:'#5fb878',dress2:'#fff3b0',legs:'#ffffff',shoes:'#8a5ab0',eye:E,tall:1.02},
    yumi:{size:'kid',skin:'#ffe3cc',cheek:'#ff9a90',hair:'#1c1822',hair2:'#342c3e',hairStyle:'bob',ribbon:'#ff4f5e',top:'#ffffff',low:'dress',dress:'#ff8fa8',dress2:'#ffffff',legs:'#ffffff',shoes:'#2f3044',eye:E,tall:.98},
    dora:{size:'kid',skin:D2,cheek:'#b5604a',hair:'#3a2018',hair2:'#54301f',hairStyle:'long',top:'#b59af0',low:'pants',pants:'#ffb03a',shoes:'#ffffff',hat:'festa',hatCol:'#4fc3e8',band:'#ff8fa8',eye:E,tall:1.04}});

  // ---------- Tereza: one year old, two teeth, a laugh that opens every door. She looks along +x and stands on z=0 ----------
  const turn=(p,e,G,o)=>{ if(!(o&&o.noTurn)) p.rz(PPL.yawOf(e,G)); }, blinkOf=(e,t)=>e.blinkK!=null?e.blinkK:((t*.8+(e.seed||0))%3.4)<.1?1:0, talkOf=(e,t)=>e.talkK!=null?e.talkK:e.talk?max(0,sin(t*18)):0;
  function tereza(p,e,G,o){ const t=G.t, m=e.mode||'idle', mv=e.moving, w0=PI/4, w1=TAU/2.4, bl=blinkOf(e,t), tk=talkOf(e,t), cry=m==='cry', ri=m==='laugh', sl=m==='sleep', S='#ffe0cc', R1='#ffd257', R2='#fffaf0', H='#8a5a3a'; p.push(); turn(p,e,G,o);
    const pe=(x,s,z)=>p.c(S,.4).sph(x,s,z,.052,.04,.036);
    if(mv){ const a=(e.ph||0)*PI*2.2, bob=abs(sin(a))*.012; p.at(0,0,bob); p.c(R1,.36).sph(-.13,0,.18,.135,.13,.115).sph(.0,0,.19,.13,.115,.1).sph(.09,0,.2,.1,.11,.095).c(R2,.4).sph(-.16,0,.2,.115,.118,.105);
      for(const s of [-1,1]){ const u=sin(a+(s>0?0:PI)), l=max(0,cos(a+(s>0?0:PI)))*.04; p.c(R1,.36).cap(.1,s*.1,.18,.13+u*.05,s*.115,.06+l,.045,.036).c(S,.4).sph(.15+u*.05,s*.115,.03+l,.042,.036,.03).c(R1,.36).cap(-.14,s*.08,.13,-.12-u*.05,s*.1,.05+l*.5,.056,.048).cap(-.12-u*.05,s*.1,.05+l*.5,-.27-u*.03,s*.09,.045,.045,.036); pe(-.31-u*.03,s*.09,.04); }
      p.at(.2,0,.37); }
    else if(sl){ p.c(R1,.36).sph(-.04,0,.11,.2,.14,.105).c(R2,.4).sph(-.14,0,.11,.125,.13,.1); for(const s of [-1,1]) p.c(R1,.36).cap(-.16,s*.08,.09,-.24,s*.13,.06,.05,.042).cap(.04,s*.12,.1,.12,s*.17,.06,.038,.03).c(S,.4).sph(.14,s*.18,.055,.034); p.at(.18,0,.13).ry(-1.25).rx(.12).at(0,0,.05); }
    else { const b=ri?abs(sin(t*8))*.022:sin(t*w0*3)*.004, sway=cry?sin(t*w1*2)*.05:ri?sin(t*4)*.07:sin(t*w0)*.035; p.rx(sway); p.at(0,0,b); p.c(R2,.4).sph(-.02,0,.085,.15,.158,.098).c(R1,.36).sph(0,0,.19,.118,.128,.138); p.c(R2,.45).push().at(.108,0,.2).ry(PI/2-.16).geo('star5',0,0,-.006,.044,.044,.016).pop();
      for(const s of [-1,1]){ const k=cry?sin(t*w1*3+s)*.045:ri?max(0,sin(t*8+s))*.05:max(0,sin(t*w0*2+s*1.4)-.6)*.07; p.c(R1,.36).cap(.03,s*.09,.075,.18,s*.135,.055+k,.056,.045); pe(.235,s*.14,.055+k*1.3); p.c(S,.4).sph(.255,s*.14,.085+k*1.3,.03,.036,.034); }
      // the hands: at rest, clapping, or fists in the air
      for(const s of [-1,1]){ let h; if(cry){ const w=sin(t*w1*4+s*1.2); h=[.13+w*.02,s*(.2+w*.02),.3+w*.05]; } else if(ri){ const w=abs(sin(t*8)); h=[.2,s*(.02+w*.11),.24+w*.03]; } else { const w=sin(t*w0*2+s); h=[.16+w*.012,s*(.1+w*.012),.13+max(0,w)*.045]; } const q=[(h[0])*.45+.01,s*.145,(h[2]+.25)/2]; p.c(R1,.36).cap(0,s*.095,.26,q[0],q[1],q[2],.044,.04).cap(q[0],q[1],q[2],h[0],h[1],h[2],.04,.034).c(S,.4).sph(h[0]+.02,h[1],h[2]+.006,.036); if(e.chocalho&&s>0) chocalho(p.push().at(h[0]+.03,h[1],h[2]).ry(-.2)), p.pop(); }
      p.at(.025,0,.45); if(cry) p.ry(-.44+sin(t*w1*2)*.04); else if(ri) p.ry(-.24); else p.rz(sin(t*w0+(e.seed||0))*.24).rx(sin(t*w0+1)*.06); }
    p.sc(.212); p.c(S,.42).geo('skull',0,0,0); for(const s of [-1,1]) p.sph(-.02,s*1.0,-.08,.13,.11,.19).c('#ffb8a8',.3).sph(.05,s*1.06,-.08,.05,.04,.09).c(S,.42);
    // more hope than hair: a cap of down, a curl on top, a bow so that nobody asks
    p.c(H,.5).sph(-.17,0,.17,.95,1.0,.93); for(const [a,w,d] of [[-.5,.2,.04],[-.12,.24,-.05],[.3,.22,.0]]) p.push().rz(a).ry(-.92+d).rx(a*.7).sph(.93,0,0,.1,w,.15).pop(); let q=[-.05,0,.98]; for(let k=1;k<=7;k++){ const a=k*.62, c=[-.05+.17*(1-cos(a))*.9,sin(a)*.05,1.02+sin(a)*.17+k*.016]; p.cap(...q,...c,.075-.006*k,.069-.006*k); q=c; } p.push().at(-.2,-.44,.9).rx(.42).rz(.3).c('#ff5f7e',.6).sph(0,0,0,.12,.12,.11); for(const s of [-1,1]) p.push().rz(PI/2*s).ry(-.18).sph(.22,0,0,.24,.15,.09).pop(); p.pop();
    const L={skin:S,cheek:'#ff8f86',eye:'#2a1712',hair:H};
    if(cry){ // eyes shut tight, a mouth as big as the house, two little rivers
      for(const s of [-1,1]){ p.push().rz(s*.4).c('#2a1712',.5).cap(...onFace(-s*.13,.05,1.01),...onFace(s*.14,.13,1.0),.036).cap(...onFace(-s*.13,.05,1.01),...onFace(s*.14,-.03,1.0),.036).pop(); p.c(H,.4).cap(...onFace(s*.2,.44,1.0),...onFace(s*.48,.3,1.0),.032,.026); p.push().rz(s*.7).ry(.27).c('#ff9a8a',.25).sph(.95,0,0,.075,.19,.13).pop(); for(let k=0;k<4;k++){ const u=(t*1.25+k/4+(s>0?.12:0))%1; p.c('#8fdcff',.95,.12).sph(...onFace(s*(.42+.12*u),.0-u*.62,1.03),.045,.05+.02*u,.07); } }
      const g=.86+.14*sin(t*w1*4); p.c('#8a2434',.55).push().ry(.46).sph(.955,0,0,.09,.3*g,.26*g).c('#ff8a94',.5).sph(1.01,0,-.12*g,.05,.19,.1).c('#ffffff',.6).box(1.02,0,.15*g,.03,.14,.06,.02).pop(); p.c(mix(S,'#ff8f86',.5),.45).sph(1.0,0,-.12,.07,.085,.065); }
    else if(ri||e.feliz){ face(p,L,{mood:'happy2',talk:0,blink:0,t}); const g=.8+.2*abs(sin(t*8)); p.c('#8a2434',.55).push().ry(.44).sph(.95,0,.02,.07,.23,.16*g).c('#ff8a94',.5).sph(.99,0,-.07*g,.035,.14,.06).c('#ffffff',.6).box(1.0,-.035,.075,.03,.06,.055,.018).box(1.0,.035,.075,.03,.06,.055,.018).pop(); }
    else { face(p,L,{mood:sl?'sleep':null,talk:tk,blink:bl||sl,t}); if(!tk&&!sl) p.c('#ffffff',.6).push().ry(.4).box(1.0,.0,.0,.02,.07,.045,.015).pop(); }
    p.pop(); }
  // a rattle in the shape of a small drum
  function chocalho(p){ p.c('#c98f5c',.5).cap(0,0,-.07,0,0,.05,.013).sph(0,0,-.08,.022).c('#e2483f',.55).push().at(0,0,.09).rx(PI/2).cyl(0,0,-.03,.06,.06,.06,.012).c('#fffaf0',.4).cyl(0,0,.026,.05,.05,.01,.003).cyl(0,0,-.036,.05,.05,.01,.003).pop().c('#ffd23f',.7).sph(.065,0,.09,.016).sph(-.065,0,.09,.016); }
  // ---------- a pigeon who dresses better than most. In his beak, the reed of somebody's saxophone ----------
  function pombo5(p,e,G,o){ const t=G.t, m=e.mode||'idle', w=TAU/4, dn=m==='dance', tk=talkOf(e,t), c='#b3bccb', d='#8a94a8', bob=!dn&&!e.talk?max(0,sin(t*w*2+1)-.72)*2.6:0; p.push(); turn(p,e,G,o); p.sc(1.55); if(dn) p.at(0,0,abs(sin(t*PI*2))*.05).rz(sin(t*PI)*.7).rx(sin(t*PI*2)*.12);
    p.c(c,.4).sph(0,0,.115,.125,.08,.08).c(shade(c,.82),.4).push().at(-.1,0,.12).ry(.2).sph(-.05,0,0,.075,.038,.018).pop(); for(const s of [-1,1]) p.push().at(0,s*.055,.14).rx(dn?s*(.5+.4*sin(t*PI*4)):0).c(shade(c,.92),.4).sph(-.02,s*(dn?.08:.02),-.01,.095,dn?.09:.024,.052).c('#5a6478',.4).sph(-.075,s*(dn?.09:.028),-.012,.032,dn?.06:.02,.03).pop();
    // the waistcoat, its shirt, two buttons and a bow tie
    p.c('#c9414f',.42).sph(.022,0,.108,.108,.0865,.0835).c('#fffaf0',.4).sph(.075,0,.128,.066,.04,.066).c('#ffcb4a',.9).sph(.139,0,.118,.008).sph(.137,0,.092,.008); for(const s of [-1,1]) p.push().at(.112,0,.176).rz(s>0?.25:PI-.25).rx(.2).c('#3f6fb0',.5).geo('drop',.026,0,-.01,.03,.03,.02).pop(); p.c('#ffcb4a',.8).sph(.122,0,.178,.0125);
    p.push().at(.075,0,.15).ry(bob*.9-(tk?.22*tk:0)-(e.talk?.1:0)); p.c('#6a9a8a',.8).cap(0,0,0,.02,0,.065,.048,.038).c('#8a7ab8',.8).sph(.012,0,.035,.044,.043,.018).c(c,.42).sph(.03,0,.1,.046,.042,.042).c('#e6a08a',.5).push().at(.072,0,.094-tk*.006).ry(PI/2+tk*.25).geo('cone',0,0,0,.0135,.0135,.04).pop(); if(m==='idle'&&!e.talk) p.pat(2).c('#e8c48a',.4).push().at(.108,0,.09).rz(PI/2).box(0,0,-.004,.085,.02,.009,.003).pop().pat(0); for(const s of [-1,1]) p.c('#ffffff',.5).sph(.055,s*.03,.112,.012).c('#2a1712',.7).sph(.0615,s*.0335,.113,.0085);
    // an eyebrow, for the airs
    for(const s of [-1,1]) p.c(d,.4).cap(.055,s*.022,.13,.05,s*.042,.127,.005); p.pop(); for(const s of [-1,1]) p.c('#e08a7a',.4).cap(0,s*.028,.05,.01,s*.028,.004,.0075); p.pop(); }
  const DRAW={tereza,pombo5};
  const portrait=who=>(c,W,H,o)=>{ const e={id:who,talk:o.talk?1:0,seed:1,mode:'idle',ph:0}, G={t:o.t||0,dt:.016,S:null,M:null}; return R3.snap(c,0,0,W,H,p=>{ p.rz(PI/4-.2); DRAW[who](p,e,G,{noTurn:1,port:1}); },{s:W*1.7,x:W*.46,y:H*1.24,el:.16,dpr:o.dpr}); };
  function spawn(key){ const c=(id,x,y,face,o)=>Object.assign({id,kind:id,x,y,face,seed:x+y,draw:DRAW[id],rad:.2,mode:'idle'},o||{}); return key==='casa'?[c('tereza',6.0,7.2,[1,1])]:key==='praca'?[c('pombo5',14.9,15.0,[1,1])]:[]; }

  // ---------- the little models of the map ----------
  const U=URB, SET={
    casa(p){ p.push().at(-.36,-.34,0).sc(.2); U.predio(p,{at:[0,0],w:2.6,d:2.6,c:'#ffd9b0',n:2,ny:2,nx:2,sac:3,gr:'#ffffff',top:1,y:[{k:'jan',u:.6,w:.5,fl:['#ff6b8b','#ffd23f']},{k:'entrada',u:1.7,w:.8,c:'#e2574a',n:'7',tol:'#3f8fb8',v:0}],x:[{k:'jan',u:.7,w:.5},{k:'jan',u:1.9,w:.5}]}); p.pop().push().at(.3,.42,.03).rz(-.5).sc(.2); U.cauda(p); p.pop(); },
    quarto(p){ p.push().at(.0,-.06,0).rz(PI/2+.5).sc(.34); U.cama(p); p.pop().push().at(.36,.34,0).sc(.62); U.TOY.urso(p); p.pop().push().at(-.4,.3,0).sc(.24); U.castelo(p,9); p.pop(); },
    rua(p){ p.push().at(-.52,-.4,0).sc(.165); U.predio(p,{at:[0,0],w:3.3,d:2.2,c:'#f7cf8c',n:2,sac:1,nx:2,y:[{k:'loja',g:'pao',u:1.65,w:3.0,c:'#b8623a',name:'',awn:['#ff8f5a','#fff6e6']}]}); U.predio(p,{at:[3.4,0],w:2.7,d:2.2,c:'#8fc8e0',n:3,sac:2,nx:2,gr:'#ffffff',y:[{k:'loja',g:'brinq',u:1.35,w:2.4,c:'#e2574a',name:'',awn:['#ffd23f','#ff7a5a']}]}); p.pop(); p.c('#6b727d',.3).box(0,.3,-.0,1.2,.36,.02,.008).c('#ffffff',.4); for(let k=0;k<3;k++) p.box(.1,.19+k*.11,.018,.3,.055,.006,.002); p.push().at(-.36,.3,.02).sc(.26); U.auto(p,'#4fc3e8'); p.pop(); },
    farmacia(p){ p.push().at(-.38,-.36,0).sc(.2); U.predio(p,{at:[0,0],w:3.6,d:2.4,c:'#fdf3e0',n:2,sac:3,vidro:1,nx:2,seed:5,c2:'#7fd0b8',y:[{k:'loja',g:'farm',u:1.8,w:3.3,c:'#2f9a6a',name:'',right:1,cruz:1,luz:'#eafff4'}]}); p.pop(); },
    praca(p){ p.push().at(-.12,-.12,0).sc(.17); U.concha(p); p.pop().push().at(.36,-.3,0).sc(.27); U.ipe(p,0); p.pop().push().at(-.44,.34,0).sc(.24); U.ipe(p,1); p.pop().push().at(.34,.36,0).rz(-.4).sc(.28); U.pipoca(p); p.pop(); },
    escola(p){ p.push().at(-.56,-.24,0).sc(.1); U.escola(p); p.pop().push().at(.3,.42,.02).sc(.42); U.bolo(p,1,1); p.pop(); } };
  Object.assign(ALIEN3.SET,SET);
  return {DRAW,portrait,spawn,SET,chocalho};
})();
