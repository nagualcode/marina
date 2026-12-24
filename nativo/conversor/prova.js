// Only for the proof: a long list of moments, the same in the page's code and in C++ (see prova.mjs and src/prova.cpp).
const PROVA=(()=>{
  const L=[], MODOS=['idle','walk','run','wave','sit','work','dance','hug','scared','lift','hold','push','play','listen','wait','chop','kite','sleep','pump','roll','swim','float','drum','ginga','piano','solo','baixo','chiu','sopra','photo','pose','got'], HUM=[null,'happy','happy2','sad','angry','surprised','scared','think','sleep'];
  const BICHO=['idle','walk','sleep','talk','flee','fly','sing','swim','peek','play','fan','roll','stand','scared','sly','work','awake','cry','laugh','livre','dance','meow'], ONDE={1:'vila',2:'cratera',3:'dauphine',4:'barra',5:'casa'};
  let n=0; for(const k of Object.keys(PPL.LOOKS)) for(const m of MODOS){ L.push(['gente',k,m,HUM[n%9],n%4===1?1:0,20+n*.37,1+n%3]); n++; }
  for(const k of Object.keys(CENAS.QUEM)) for(const m of BICHO){ L.push(['gente',k,m,HUM[n%9],n%4===1?1:0,20+n*.37,1+n%3]); n++; }
  for(const k of Object.keys(CENAS.COISAS)) for(const t of [0,1.7,33.3]) L.push(['coisa',k,'',t]); for(const k of Object.keys(ITEM.D)) for(const t of [0,1.7,33.3]) L.push(['coisa','item_'+k,k,t]);
  for(const k of Object.keys(CENAS.PAGINAS)) for(const t of [0,2.3,19.7]) L.push(['pagina',k,t]);
  for(const k of ['musicbox','cook','frogs','chimes','dance','bell_chimes'].concat(Object.keys(JOGOS))) for(const a of [-1,0,1,2,3,4]) for(const t of [3,11.4]) L.push(['jogo',k,a,t]);
  for(const c in ONDE) for(const t of [1,7.7]) L.push(['ar',ONDE[c],+c,t]);
  // those of the same chapter together, so that each place is opened only once
  const cap=q=>q[0]==='gente'?q[6]:q[0]==='coisa'?2.5:q[0]==='ar'?20+q[2]:10; L.sort((a,b)=>cap(a)-cap(b));
  let ch=0; const vai=c=>{ if(ch!==c){ ch=c; A.F={}; MUNDO.open(c,ONDE[c]); } };
  // moment number i, with the pen p
  function desenha(p,i){ const q=L[i], k=q[0]; p.reset();
    if(k==='gente'){ vai(q[6]); G.t=q[5]; G.dt=1/30; const her=q[1].slice(0,6)==='marina', o={seed:i%7}; if(her){ o.spring=1; o.fidget=1; o.lamp=i%5===0?3:0; } const e=CENAS.novo(q[1],o); e.mood=q[3]; e.talk=q[4]; const anda=q[2]==='walk'||q[2]==='run'; CENAS.pose(e,anda?'idle':q[2]); if(q[2]==='pose'){ e.pose={arm:[[1.2,.4,.3],[.2,.9,1.1]],leg:[[.3,.6,.1],[-.2,.3,.1]],lean:.2,z:-.1}; e.poseK=.6; }
      for(let s=0;s<40;s++){ G.t=q[5]+s/30; CENAS.passa(e,1/30,anda?q[2]==='run'?4.2:1.9:0,s*.03,s*.02,0,s*.05); } CENAS.alguem(p,e,i%2===1); }
    else if(k==='coisa'){ vai(2); G.t=q[3]; CENAS.coisa(p,q[1],q[2],q[3]); }
    else if(k==='pagina'){ vai(1); G.t=q[2]; CENAS.pagina(p,q[1],q[2]); }
    else if(k==='jogo'){ vai(1); G.t=q[3]-.2; G.dt=1/30; const s=CENAS.jogo(q[1]); CENAS.acende(s,q[2]); for(let a=0;a<6;a++){ G.t+=1/30; CENAS.jogoDesenha(p,s,1/30); p.reset(); } }
    else { if(ch!==q[2]) vai(q[2]); G.t=q[3]; CENAS.ar(p); } }
  return {desenha,quantas:()=>L.length,nome:i=>L[i].join(' ')};
})();
