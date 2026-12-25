// ===== what the app asks for by name: somebody, something small, a page of the story, the set of a challenge, the air of a place =====
// In the page the story puts all these on the stage; in the app the story is told in Godot, which only says who, how and since when.
const CENAS=(()=>{
  const sin=Math.sin, cos=Math.cos, PI=Math.PI, max=Math.max, min=Math.min, D3=ALIEN3.DRAW, D4=ALIEN4.DRAW, D5=ALIEN5.DRAW;
  // ---------- people and animals ----------
  // who draws each one, and what they always have; all the others are people, drawn by PPL with the look of the same name
  const QUEM={
    mingau:{f:PPL.cat}, safira:{f:PPL.cat,e:{laco:'#ff5f7e'}}, mochibu:{f:FAUNA.mochibu}, hen:{f:FAUNA.hen}, dog:{f:FAUNA.dog}, sparrow:{f:FAUNA.sparrow}, fox:{f:FAUNA.fox}, tortoise:{f:FAUNA.tortoise}, frog:{f:FAUNA.frog,e:{u:0}},
    hedgehog:{f:FAUNA.hedgehog}, crab:{f:FAUNA.crab}, bat:{f:FAUNA.bat}, goat:{f:FAUNA.goat}, sopro:{f:FAUNA.sopro}, luminho:{f:FAUNA.luminho}, duck:{f:FAUNA.duck,e:{swim:1}}, owl:{f:FAUNA.owl}, cart:{f:MINI.cartDraw},
    vovo:{f:PPL.draw,e:{work:'knife'}}, anzol:{f:PPL.draw,e:{work:'fish'}}, tuti:{f:PPL.draw,e:{jelly:1}},
    bolinha:{f:ALIEN.bolinha}, parafuso:{f:ALIEN.parafuso}, grave:{f:ALIEN.grave}, tumtum:{f:ALIEN.tumtum}, quitute:{f:ALIEN.quitute}, bebe:{f:ALIEN.bebe}, pernalta:{f:ALIEN.pernalta}, calmo:{f:ALIEN.calmo}, lux:{f:ALIEN.lux}, volt:{f:ALIEN.volt},
    slug:{f:ALIEN.slug}, jelly:{f:ALIEN.jelly,e:{z0:2.6,col:'#ff9ae0'}}, bus:{f:ALIEN.bus}, bubble:{f:ALIEN.bubble,e:{z0:1.2}}, beetle:{f:ALIEN.beetle}, firefly:{f:ALIEN.firefly,e:{col:'#7ff6ff'}}, whale:{f:ALIEN.whale,e:{up:1}},
    basset:{f:D3.baguete}, pigeon:{f:D3.pombo}, filomena:{f:D3.filomena}, cuigno:{f:D3.cuigno}, pavao:{f:D3.pavao,e:{fan:0}}, mico:{f:D4.mico}, caramelo:{f:D4.caramelo}, bemtevi:{f:D4.bemtevi}, pingo:{f:D4.tartaruga}, golfinho:{f:D4.golfinho},
    pombo5:{f:D5.pombo5}, tereza:{f:D5.tereza} };
  // a pose that is more than a name: what changes in them while it lasts
  const POSES={ hen:{flee:{flee:1e9}}, dog:{idle:{mode:'awake'},roll:{mode:'roll',modeT:1e9}}, sparrow:{fly:{z:1}}, pigeon:{fly:{z:1}}, bemtevi:{fly:{z:1}}, tortoise:{swim:{swim:1}}, frog:{sing:{sing:1}}, bat:{fly:{fly:1}}, owl:{peek:{peek:1e9}}, grave:{play:{bass:1}}, pavao:{fan:{abre:1}} };
  // what each animal knows how to do besides being there; people know everything (null)
  const PODE={ mingau:'walk scared sleep stand', safira:'walk scared sleep stand', mochibu:'walk wave sit work dance hug scared', hen:'walk flee', dog:'sleep roll', sparrow:'walk fly', fox:'sly', tortoise:'sleep swim', frog:'sing', hedgehog:'walk', crab:'walk', bat:'fly', goat:'walk', sopro:'', luminho:'', duck:'', owl:'peek', cart:'',
    bolinha:'', parafuso:'walk work', grave:'play', tumtum:'', quitute:'', bebe:'', pernalta:'walk', calmo:'', lux:'', volt:'', slug:'', jelly:'', bus:'', bubble:'', beetle:'walk', firefly:'', whale:'', basset:'walk', pigeon:'walk fly', filomena:'sleep', cuigno:'walk', pavao:'walk fan', mico:'', caramelo:'walk', bemtevi:'sing fly', pingo:'swim', golfinho:'', pombo5:'livre dance', tereza:'walk cry laugh sleep' };
  const pode=quem=>QUEM[quem]&&PODE[quem]!=null?PODE[quem]+' idle':null;
  function novo(quem,o){ const q=QUEM[quem], e=Object.assign({x:0,y:0,z:0,face:[1,0],yaw:0,ph:0,mode:'idle',seed:1,talk:0,run:0,view:'front',look:quem,quem,f:q?q.f:PPL.draw,solto:null},q&&q.e,o); if(e.spring) PPL.springs(e,0,G,true); return e; }
  function pose(e,nome){ if(e.solto) for(const k in e.solto) e[k]=k==='mode'?'idle':k==='peek'?-9:0; const P=POSES[e.quem], q=P&&P[nome]; e.solto=q||null; if(q){ e.mode='idle'; Object.assign(e,q); } else e.mode=nome; }
  // time goes by: v, how fast the ground runs under the feet (tiles a second); where one is and which way one looks, for whoever has braids
  function passa(e,dt,v,x,y,z,yaw){ e.moving=v>.05; e.run=v>3.1?1:0; e.ph+=v*dt*(e.run?1.25:1.55); if(e.quem==='pavao') e.fan=max(0,min(1,e.fan+(e.abre?dt*1.3:-dt*.9))); if(e.spring){ e.x=x; e.y=y; e.z=z; e.yaw=yaw; const L=e.spl; PPL.springs(e,dt,G,!L||Math.abs(x-L[0])+Math.abs(y-L[1])+Math.abs(z-L[2])>.9); e.x=e.y=e.z=e.yaw=0; } if(e.fidget) PPL.idle(e,dt,G); }
  // whoever is outside of the world (a portrait, a set) feels neither its wind nor its weight
  const FORA={t:0,dt:.016,S:null,M:null,wind:()=>0,busy:0,mini:null};
  function alguem(p,e,fora){ let g=G; if(fora){ FORA.t=G.t; FORA.dt=G.dt; g=FORA; } e.f(p,e,g,{mood:e.mood}); }

  // ---------- small things: what goes in the bag (ITEM), and what the story puts here and there ----------
  const nota=p=>p.sph(-.03,0,0,.055,.035,.042).cap(.02,0,.01,.02,0,.2,.012).cap(.02,0,.2,.1,0,.155,.018,.01);
  // ribbons on a post
  const fita=(p,z,c,k,w,a0)=>{ p.c(c,.45).tor(0,0,z,.058,.026); for(const s of [-1,1]){ const a=a0+s*.42; p.cap(cos(a)*.06,sin(a)*.06,z,cos(a)*(.16+w*.4),sin(a)*.16,z-.21,.024,.02).cap(cos(a)*(.16+w*.4),sin(a)*.16,z-.21,cos(a)*(.18+w),sin(a)*(.2+w*.6),z-.44,.02,.012); } };
  const poste=p=>p.c('#8a5a36',.4).cyl(0,0,-.05,.055,.045,1.05,.012).c('#ffcf4a',.7).sph(0,0,1.02,.055);
  const BALEIA={up:1,seed:3,mode:'idle',ph:0,face:[1,0],yaw:0,x:0,y:0};
  const COISAS={
    sinal:p=>{ p.glow(0,0,.02,.2,'#ffe27a',.55); p.push().rx(PI/2).c('#ffd23f',.95,.22).geo('star5',0,0,-.028,.115,.115,.058).pop(); },
    nuvem:p=>{ p.c('#ffffff',.12,.16).lod(-1); for(const [a,b,d,r] of [[0,0,0,.62],[.62,-.3,-.06,.46],[-.6,.32,-.06,.48],[.18,-.12,.3,.4],[1.05,-.62,-.12,.3],[-1.05,.6,-.12,.3]]) p.sph(a,b,d,r,r,r*.78); p.lod(0); },
    nota:p=>{ p.c('#3f7fbf',.75,.2); nota(p); }, mala:p=>PROP3.suitcase(p), papagaio:(p,t)=>PPL.parrot(p,t), gaivota:(p,t)=>FAUNA.gull(p,0,0,0,0,t*5), baleia:(p,t)=>ALIEN.whale(p,BALEIA,G),
    // the little solid effects: white and one tile wide, coloured and sized by whoever throws them
    fx_estrela:p=>{ p.pat(9).c('#ffffff',.7,.45).geo('star5',0,0,-.3,1,1,.6).pat(0); }, fx_bola:p=>{ p.lod(-1).pat(9).c('#ffffff',.15,.12).sph(0,0,0,1).pat(0).lod(0); }, fx_lasca:p=>{ p.c('#ffffff',.4).box(0,0,-.015,.1,.05,.03,.008); },
    fx_folha:p=>{ p.c('#ffffff',.4).geo('leaf',0,0,0,1,1,.188); }, fx_gota:p=>{ p.c('#ffffff',.95,.2).sph(0,0,0,.038,.038,.05); }, fx_coracao:p=>{ p.push().basis(0,-1,0,0,0,1,1,0,0).c('#ffffff',.85,.15).geo('heart',0,0,-.35,1,1,.7).pop(); }, fx_nota:p=>{ p.c('#ffffff',.75,.2); nota(p); },
    fx_brisa:p=>{ p.lod(-1).c('#ffffff',.2,.35); let q=null; for(let i=0;i<=6;i++){ const v=i/6, c=[-v,0,sin(v*4)*.07]; if(q) p.cap(...q,...c,.018*(1-v*.9),.018*(1-min(1,v+.16)*.9)); q=c; } p.lod(0); },
    // chapter 4
    fitas3:(p,t)=>{ poste(p); ['#ff5f7e','#ffd23f','#4fc3e8'].forEach((c,k)=>fita(p,.62+k*.13,c,k,sin(t*TAU/3.25+k*1.3)*.1,.5+k*.3)); }, fitas1:(p,t)=>{ poste(p); fita(p,.75,'#7fd05a',0,sin(t*TAU/3.25)*.1,.8); },
    torto:p=>BAHIA.coqueiro(p,4,1.05,{a:PI*.75,lean:1.55,m:11}), reto:p=>BAHIA.coqueiro(p,7,1.05,{a:0,lean:.02}),
    rede:p=>{ p.c('#e9dcc0',.4).lod(-1); for(let k=0;k<7;k++){ p.cap(-.34,-.3+k*.1,.02+.05*(k%2),.34,-.3+k*.1,.02+.05*((k+1)%2),.014); p.cap(-.3+k*.1,-.34,.04,-.3+k*.1,.34,.04,.014); } p.lod(0).c('#ff7f5a',.5); for(let k=0;k<5;k++) p.sph(-.32+k*.16,-.36,.05,.045); },
    estrela:(p,t)=>{ p.push().rz(t*TAU/3.25).push().rx(PI/2).c('#ffd23f',.95,.3).geo('star5',0,0,-.05,.2,.2,.1).pop().pop(); p.glow(0,0,.02,.36,'#ffe27a',.5); },
    bolha:p=>{ R3.glass(()=>{ p.c('#bfeefb',.98,.12).al(.4).sph(0,0,0,.24).al(1); }); p.c('#ffffff',.6,.9).sph(-.08,.1,.1,.035); },
    corrente:(p,t)=>{ p.lod(-1); for(let k=0;k<3;k++){ const u=(t/1.625+k/3)%1, y=(k-1)*.24; p.c('#eafcff',.7,.4).box(-.9+u*1.6,y,0,.62*sin(u*PI)+.04,.05,.02,.008); } p.lod(0); },
    agua_viva:(p,t)=>{ const b=sin(t*TAU/2.6)*.05; p.c('#ffb0dc',.9,.12).geo('dome',0,0,.02+b,.24,.24,.2+b).c('#ff8fc8',.7,.1).tor(0,0,.03+b,.225,.03); p.c('#ffffff',.7,.2); for(const s of [-1,1]) p.sph(.15,.15+s*.07,.12+b,.02,.02,.03); p.c('#2a1712',1); for(const s of [-1,1]) p.sph(.165,.165+s*.075,.11+b,.018,.018,.026); },
    tronco:(p,t)=>{ const b=sin(t*TAU/3.25)*.03; p.push().at(0,0,b).rx(b).c('#a57a54',.35).pat(2).push().at(-.5,0,0).ry(PI/2).cyl(0,0,0,.15,.13,1.0,.03).pop().cap(.1,.05,.08,.2,.16,.3,.05,.03).pat(0).c('#e8cfa4',.4).push().at(.5,0,0).ry(PI/2).cyl(0,0,-.005,.115,.115,.02,.004).pop().c('#7cc262',.35).pat(1).sph(-.22,0,.12,.14,.1,.05).pat(0).pop(); },
    jangada:(p,t)=>BAHIA.saveiro(p,t,{c:'#2f7fa8'}), aviao:(p,t)=>BAHIA.aviao(p,{t,spin:20,gear:0}), coracao:p=>{ p.push().basis(0,-1,0,0,0,1,1,0,0).c('#ff5f7e',.85,.15).geo('heart',0,0,-.045,.13,.13,.09).pop(); },
    // chapter 5: a castle that goes up and comes down, the toys of the room, a cake, a drum kit, the notes on the doors and the cars
    castelo5:p=>URB.castelo(p,9), tombado5:p=>URB.tombado(p), bolo5a:(p,t)=>URB.bolo(p,1,t), bolo5b:(p,t)=>URB.bolo(p,0,t), bateria5:p=>URB.bateria(p),
    volto5:p=>{ p.pat(2).c('#b5733f',.45); for(const s of [-1,1]) p.cap(.0,s*.2,0,.02,s*.17,.62,.022).cap(-.2,s*.2,0,-.0,s*.17,.6,.018); p.push().at(.012,0,.34).ry(.03).c('#c98a55',.5).box(0,0,-.24,.045,.42,.5,.02).pat(0).c('#fffaf0',.4).box(.02,0,-.21,.02,.35,.43,.012); p.push().at(.034,0,.075).ry(PI/2).c('#ff8fa8',.5).tor(0,0,0,.1,.018).c('#5a3a4a',.5).cap(0,0,.005,-.066,0,.005,.011).cap(0,0,.005,0,.045,.005,.012).pop(); p.c('#ff5f7e',.7,.08).push().at(.03,0,-.12).basis(0,-1,0,0,0,1,1,0,0).geo('heart',0,0,-.008,.055,.055,.02).pop().pop(); p.c('#ff5f7e',.5).tor(.0,0,.62,.03,.01); },
    carro5a:(p,t)=>URB.auto(p,'#4f9fe0','carro',t), carro5b:(p,t)=>URB.auto(p,'#ff7a5a','carro',t), carro5c:(p,t)=>URB.auto(p,'#fff0c8','carro',t), van5:(p,t)=>URB.auto(p,'#b98bdc','van',t), taxi5:(p,t)=>URB.auto(p,'#ffcf3a','taxi',t), onibus5:(p,t)=>URB.auto(p,'#ffb52a','onibus',t),
    item_br_urso:p=>URB.TOY.urso(p), item_br_bola:p=>URB.TOY.bola(p), item_br_livro:p=>URB.TOY.livro(p), item_br_boneca:p=>URB.TOY.boneca(p), item_br_dino:p=>URB.TOY.dino(p), item_br_meia:p=>URB.TOY.meia(p), item_br_carro:p=>URB.TOY.carro(p), item_br_pandeiro:p=>URB.TOY.pandeiro(p) };
  // the little models of the map
  for(const k of Object.keys(MAQUETES)) COISAS['mini_'+k]=p=>MAQUETES[k](p);
  // k: where in the bag it is, when it is something of the bag
  function coisa(p,nome,item,t){ const f=COISAS[nome]; if(f) f(p,t); else if(item) ITEM.draw(p,item,t); }
  const tem=(nome,item)=>!!COISAS[nome]||!!item&&!!ITEM.D[item];

  // ---------- the illustrated pages: a sky painted behind, a little set in front ----------
  const PAGINAS={ colina:ART3.hill, janela:ART3.window1, sono:ART3.asleep, voo:ART3.fly, manha:ART3.bed, ferias:CARDS3.ferias, chuva:CARDS3.chuva, vortice:CARDS3.vortice, conta:CARDS3.conta, aurora:CARDS3.aurora, abraco:CARDS3.abraco,
    escada:CARTAS4.escada, convite:CARTAS4.convite, chegada4:CARTAS4.chegada4, noite4:CARTAS4.noite4, podio4:CARTAS4.podio4, festa4:CARTAS4.festa4, mapa4:CARTAS4.mapa4, fita4:CARTAS4.fita4, voo4:CARTAS4.voo4,
    casa5:CARTAS5.casa5, choro5:CARTAS5.choro5, cha5:CARTAS5.cha5, torre5:CARTAS5.torre5, caminho5:CARTAS5.caminho5, surpresa5:CARTAS5.surpresa5, bolo5:CARTAS5.bolo5, foto5:CARTAS5.foto5, capa:CARTAS5.capa, natal:CARTAS5.natal };
  // the canvas of the page is not here: of all that is painted on it, only the colours of the sky and whether there are stars are written down
  const TELA={ceu:[],pontos:0}, nada=()=>{}; for(const k of ['fillRect','beginPath','fill','stroke','moveTo','lineTo','save','restore','translate','rotate','scale','rect','clip','closePath']) TELA[k]=nada;
  TELA.arc=()=>{ TELA.pontos++; }; TELA.createLinearGradient=()=>({addColorStop:(a,c)=>{ if(TELA.ceu.length<3) TELA.ceu.push([a,c]); }});
  function pagina(p,nome,t){ TELA.ceu=[]; TELA.pontos=0; PAGINAS[nome](TELA,1.5,1,t); return {ceu:TELA.ceu,estrelas:TELA.pontos>8,o:R3.foto[0]}; }

  // ---------- the sets of the challenges ----------
  const FEITOS={ musicbox:MINI.musicbox, cook:MINI.cook, frogs:MINI.frogs, chimes:MINI.chimesPlay, dance:MINI2.dance, bell_chimes:MINI3.bells };
  function jogo(nome){ const f=FEITOS[nome], o=f?f():JOGOS[nome]; if(!o) return null; const st={lit:Array(max(1,o.n)).fill(-9),cnt:0,vis:0,round:0,seq:[0,1,2,3,4],mode:'play',step:0,next:-1,ok:-9,bad:-9,t0:G.t,win:-9}; for(const q of MINI.CH) q.a=q.v=0; for(const q of PROP3.BELL) q.a=q.v=0; for(const q of MINI.CH) q.hit=-9; for(const q of PROP3.BELL) q.hit=-9; return {nome,o,st}; }
  const medida=(o,k)=>{ const v=o.stage[k]; return typeof v==='function'?v(true):v||0; };
  function jogoDados(s){ const o=s.o, pos=[]; for(let i=0;i<o.n;i++) pos.push(o.pos(i,s.st)); return {n:o.n,w:medida(o,'w'),h:medida(o,'h'),d:medida(o,'d'),mid:medida(o,'mid'),tilt:medida(o,'tilt'),lamp:medida(o,'lamp'),day:medida(o,'day'),veil:o.stage.veil||null,pos,col:o.col}; }
  function acende(s,k){ const st=s.st; if(k<0||k>=s.o.n){ st.last=null; return; } st.lit[k]=G.t; st.last=k; st.cnt++; if(MINI.CH[k]&&s.nome==='chimes'){ MINI.CH[k].v+=2.6*(k%2?1:-1); MINI.CH[k].hit=G.t; } if(PROP3.BELL[k]&&s.nome==='bell_chimes'){ PROP3.BELL[k].v+=3.4*(k%2?1:-1); PROP3.BELL[k].hit=G.t; } }
  const PALCO={px:100,u:1};
  function jogoDesenha(p,s,dt){ for(const q of MINI.CH){ q.v+=(-q.a*30-q.v*1.6)*dt; q.a=max(-.6,min(.6,q.a+q.v*dt)); } PROP3.bellTick(dt); const era=G.stage; G.stage=PALCO; s.o.draw(p,G,s.st); G.stage=era; }

  // ---------- what floats in the air of the place ----------
  const ar=p=>AMB.draw(p,G);
  return {QUEM,COISAS,PAGINAS,pode,novo,pose,passa,alguem,coisa,tem,pagina,jogo,jogoDados,acende,jogoDesenha,ar};
})();
