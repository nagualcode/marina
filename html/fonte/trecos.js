// ===== Marina — little things: what the story puts here and there, what flies about for a moment, the toys of the room =====
// Each one is asked for by name, with the time that goes by: by the page (ponte.js, raia.js, livro.js) and by the app (nativo/cenas.js).
const TRECO=(()=>{
  const sin=Math.sin, cos=Math.cos, PI=Math.PI, min=Math.min;
  const nota=p=>p.sph(-.03,0,0,.055,.035,.042).cap(.02,0,.01,.02,0,.2,.012).cap(.02,0,.2,.1,0,.155,.018,.01);
  // ribbons on a post
  const fita=(p,z,c,k,w,a0)=>{ p.c(c,.45).tor(0,0,z,.058,.026); for(const s of [-1,1]){ const a=a0+s*.42; p.cap(cos(a)*.06,sin(a)*.06,z,cos(a)*(.16+w*.4),sin(a)*.16,z-.21,.024,.02).cap(cos(a)*(.16+w*.4),sin(a)*.16,z-.21,cos(a)*(.18+w),sin(a)*(.2+w*.6),z-.44,.02,.012); } };
  const poste=p=>p.c('#8a5a36',.4).cyl(0,0,-.05,.055,.045,1.05,.012).c('#ffcf4a',.7).sph(0,0,1.02,.055);
  const BALEIA={up:1,seed:3,mode:'idle',ph:0,face:[1,0],yaw:0,x:0,y:0};
  return {
    sinal:p=>{ p.glow(0,0,.02,.2,'#ffe27a',.55); p.push().rx(PI/2).c('#ffd23f',.95,.22).geo('star5',0,0,-.028,.115,.115,.058).pop(); },
    nuvem:p=>{ p.c('#ffffff',.12,.16).lod(-1); for(const [a,b,d,r] of [[0,0,0,.62],[.62,-.3,-.06,.46],[-.6,.32,-.06,.48],[.18,-.12,.3,.4],[1.05,-.62,-.12,.3],[-1.05,.6,-.12,.3]]) p.sph(a,b,d,r,r,r*.78); p.lod(0); },
    nota:p=>{ p.c('#3f7fbf',.75,.2); nota(p); }, mala:p=>PROP3.suitcase(p), papagaio:(p,t)=>PPL.parrot(p,t), gaivota:(p,t)=>FAUNA.gull(p,0,0,0,0,t*5), baleia:(p,t,G)=>ALIEN.whale(p,BALEIA,G),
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
})();
