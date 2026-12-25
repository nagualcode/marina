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
  // the braids: a jump to somewhere else lets them hang again; on a slow device a long moment is lived in short ones, or they would fly up
  function molas(e,dt,x,y,z,yaw){ e.yaw=yaw; const L=e.spl, x0=L?+L[0]:x, y0=L?+L[1]:y, z0=L?+L[2]:z, longe=!L||Math.abs(x-x0)+Math.abs(y-y0)+Math.abs(z-z0)>max(.9,dt*7), n=longe?1:max(1,Math.ceil(min(dt,1)/.034-.001));
    for(let i=1;i<=n;i++){ const u=i/n; e.x=x0+(x-x0)*u; e.y=y0+(y-y0)*u; e.z=z0+(z-z0)*u; PPL.springs(e,dt/n,G,longe); } e.x=e.y=e.z=e.yaw=0; }
  // time goes by: v, how fast the ground runs under the feet (tiles a second); where one is and which way one looks, for whoever has braids
  function passa(e,dt,v,x,y,z,yaw){ e.moving=v>.05; e.run=v>3.1?1:0; e.ph+=v*dt*(e.run?1.25:1.55); if(e.quem==='pavao') e.fan=max(0,min(1,e.fan+(e.abre?dt*1.3:-dt*.9))); if(e.spring) molas(e,dt,x,y,z,yaw); if(e.fidget) PPL.idle(e,dt,G); }
  // whoever is outside of the world (a portrait, a set) feels neither its wind nor its weight
  const FORA={t:0,dt:.016,S:null,M:null,wind:()=>0,busy:0,mini:null};
  function alguem(p,e,fora){ let g=G; if(fora){ FORA.t=G.t; FORA.dt=G.dt; g=FORA; } e.f(p,e,g,{mood:e.mood}); }

  // ---------- small things: what goes in the bag (ITEM), and what the story puts here and there (TRECO) ----------
  const COISAS=TRECO;
  // the little models of the map
  for(const k of Object.keys(MAQUETES)) COISAS['mini_'+k]=p=>MAQUETES[k](p);
  // k: where in the bag it is, when it is something of the bag
  function coisa(p,nome,item,t){ const f=COISAS[nome]; if(f) f(p,t,G); else if(item) ITEM.draw(p,item,t); }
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
