// ===== PROP5 — where the things of the neighbourhood stand, what they block, what of them moves =====
const PROP5=(()=>{
  const U=URB, C=CITY, sin=Math.sin, cos=Math.cos, PI=Math.PI, max=Math.max, min=Math.min, abs=Math.abs, Q=PI/4, WHITE='#fffaf2', GOLD='#ffcb4a', {onX,onY,FESTA}=U;
  const F=()=>A.F||{};
  const SHELL={
    sala(p){ U.comodo(p,{r:[1,1,14,11],H:2.55,wall:'#ffe3b4',low:'#f7f0e2',pt:'folha',c2:'#ffd498',hl:.8});
      onY(p,0,1,0,q=>{ U.janela(q,3.75,-1.58,1.8,.96,{cort:'#ff9a86',vaso:1,s:2}); U.quadro(q,5.36,-1.6,.5,.6,'familia','#c98f4a'); U.porta(q,6.65,.92,1.86,'#5fb0a8',{open:1.2}); });
      onX(p,1,11,0,q=>{ U.porta(q,1.3,.94,1.9,'#e2574a',{olho:1,guirlanda:1}); U.relogio(q,2.95,-1.72,.25,'#3f8fb8'); U.janela(q,4.65,-1.66,1.5,.9,{cort:'#ff9a86',s:5}); U.quadro(q,6.7,-1.7,.46,.46,'aviao'); U.quadro(q,7.36,-1.48,.4,.5,'farol'); U.quadro(q,8.02,-1.72,.46,.42,'nave'); U.quadro(q,8.7,-1.5,.44,.5,'notas','#5a4a7a'); }); },
    dormi(p){ U.comodo(p,{r:[1,1,12.4,10],H:2.5,wall:'#c9ddf6',low:'#fffaf2',pt:'estrela',c2:'#fff6cf',hl:.76,pe:.08});
      onY(p,0,1,0,q=>{ U.janela(q,5.05,-1.62,1.5,.86,{cort:'#ffd98a',s:8}); U.quadro(q,8.72,-1.62,.42,.5,'gata','#ffffff'); U.quadro(q,9.5,-1.78,.4,.4,'farol','#ffffff'); });
      onX(p,1,10,0,q=>{ U.porta(q,1.2,.92,1.86,'#a98be0',{open:1.1,glow:.4}); q.c('#c98f5c',.35).box(3.25,-1.6,-.01,1.15,.8,.05,.02).c('#e2b47c',.3).box(3.25,-1.6,.03,1.05,.7,.02,.006); U.quadro(q,2.98,-1.68,.34,.34,'sol','#ffffff'); U.quadro(q,3.5,-1.5,.34,.4,'familia','#ffffff'); q.lod(-1); for(const [u,v,c] of [[2.98,-1.88,'#ff5f7e'],[3.5,-1.74,'#ffd23f'],[3.3,-1.86,'#4fc3e8']]) q.c(c,.6).sph(u,v,.1,.022); q.lod(0); U.quadro(q,5.25,-1.62,.6,.46,'nave','#ffffff'); U.quadro(q,7.6,-1.6,.5,.5,'aviao','#ffffff'); });
      // little lamps along the top of the wall
      p.lod(-1); let a=null; for(let k=0;k<=26;k++){ const u=k/26, d=[1.2+u*11,1.14,2.28-abs(sin(u*PI*5))*.1]; p.c('#fff6e6',.4); if(a) p.cap(...a,...d,.007); if(k%2) p.c(['#ffe27a','#ffb0c4','#a9e0ff'][(k>>1)%3],.5,.8).sph(d[0],d[1]+.02,d[2]-.045,.035); a=d; } p.lod(0); },
    botica(p){ U.comodo(p,{r:[1,1,11,9],H:2.6,wall:'#dff0e4',low:'#3f8f6f',pt:'folha',c2:'#c9e6d3',hl:.86});
      onX(p,1,9,0,q=>{ U.porta(q,1.8,.94,1.9,'#2f9a6a',{open:.9,glow:.45,dark:'#dff4ff'}); U.janela(q,4.05,-1.6,1.6,.92,{vaso:1,s:3}); U.relogio(q,5.7,-1.8,.24,'#2f9a6a'); U.quadro(q,6.9,-1.62,.5,.6,0,'#c98f4a'); });
      onY(p,0,1,0,q=>{ q.c('#c98f4a',.45).box(9.9,-1.86,-.01,.62,.62,.05,.02).c('#fffaf0',.4).box(9.9,-1.86,.03,.54,.54,.02,.006).c('#35b56a',.5,.2).box(9.9,-1.86,.045,.36,.12,.03,.01).box(9.9,-1.86,.045,.12,.36,.03,.01); }); },
    salao(p){ U.comodo(p,{r:[1,1,16,13],H:2.9,wall:'#fff0cc',low:'#57bdb6',pt:'ponto',c2:'#ffdf9c',hl:.96});
      onY(p,0,1,0,q=>{ U.lousa(q,3.1,-1.86,2.5,1.1,'Feliz aniversário!'); U.janela(q,13.7,-1.84,1.9,1.0,{s:4}); });
      onX(p,1,13,0,q=>{ U.porta(q,1.8,1.3,1.96,'#e2574a',{}); U.relogio(q,3.4,-2.2,.26,'#ffb03a'); for(let k=0;k<5;k++) U.quadro(q,4.7+k*.86,-1.86-(k%2)*.2,.5,.44,['sol','gata','familia','nave','farol'][k],FESTA[k]); U.janela(q,10.2,-1.84,1.5,1.0,{s:6}); }); }};
  function make(p,sec,G,o){ const t=p.t, x=p.at?p.at[0]:0, y=p.at?p.at[1]:0; const fp=(w,d,dx,dy)=>{ const X=x+(dx||0), Y=y+(dy||0); o.fp=[X-w/2,Y-d/2,X+w/2,Y+d/2]; o.blocks=[o.fp]; o.key=x+y; o.ao=[[X,Y,w*.55,d*.55,.45]]; };
    const turn=q=>{ q.push().at(x,y,p.z||0); if(p.a) q.rz(p.a); if(p.k) q.sc(p.k); }, still=f=>{ o.S=(q,G)=>{ turn(q); f(q,G); q.pop(); }; return o; }, dyn=f=>{ o.D=(q,G)=>{ turn(q); f(q,G); q.pop(); }; return o; };
    const shell=f=>{ o.r=999; o.S=q=>f(q); return o; };
    switch(t){
      case 'sala5': return shell(SHELL.sala); case 'dormi5': return shell(SHELL.dormi); case 'botica5': return shell(SHELL.botica); case 'salao5': return shell(SHELL.salao);
      // ---- home ----
      case 'cauda5': o.fp=[x-1.12,y-.8,x+1.16,y+.76]; o.blocks=[[x-1.12,y-.8,x+.3,y+.76],[x+.2,y-.8,x+1.16,y+.3]]; o.r=160; o.key=x+y; o.ao=[[x-.3,y,.9,.8,.45,1],[x+.6,y-.3,.6,.5,.45,1]]; return still(q=>U.cauda(q));
      case 'banq5': fp(.42,.66); o.r=60; return still(q=>U.banqueta(q));
      case 'estante5': fp(1.9,.42); o.r=120; return still(q=>U.estante(q));
      case 'cozinha5': o.fp=[x,y-.36,x+p.L,y+.4]; o.blocks=[o.fp]; o.r=200; o.x=x+p.L/2; o.y=y; still(q=>U.cozinha(q,p.L)); return dyn((q,G)=>{ const w=p.L-.86, n=Math.round(w/.52), ux=(n-1.5)*w/n; q.push().at(ux-.1,-.12,.79).rz(.5).sc(.86); U.chaleira(q); q.pop(); for(let k=0;k<4;k++){ const u=(G.t*.42+k/4)%1; q.spr(2,ux+.1+sin(k*2+u*4)*.05,-.06,1.06+u*.6,.07+u*.16,null,'#ffffff',.3*sin(u*PI)); } });
      case 'mesa5': fp(1.4,1.4); o.r=90; o.blocks=[[x-.62,y-.62,x+.62,y+.62],[x-1.1,y-.25,x-.6,y+.25],[x-.25,y+.6,x+.25,y+1.1],[x+.6,y-.25,x+1.1,y+.25]]; return still(q=>{ U.mesa(q,{xad:1}); U.cafe(q); for(const a of [0,PI/2,PI]) q.push().rz(a).at(-.92,0,0), U.cadeira(q,a?'#ffd23f':'#5fb0a8'), q.pop(); });
      case 'sofa5': fp(.92,2.14); o.r=120; return still(q=>U.sofa(q));
      case 'abajur5': fp(.36,.36); o.r=90; return still(q=>U.abajur(q));
      case 'fone5': fp(.54,.54); o.r=70; return still(q=>U.telefone(q));
      case 'tapete5': o.r=90; return still(q=>U.tapete(q,p.R||1.7,p.c||'#7fc8c0',p.c2||'#fff6e6'));
      case 'capacho5': o.r=60; return still(q=>{ q.c(p.c||'#5fb0a8',.2).box(0,0,-.01,.5,1.0,.035,.012).c('#fff6e6',.2).box(0,0,.02,.4,.88,.008,.003).c(p.c||'#5fb0a8',.2).push().at(0,0,.026).rz(-PI/2).geo('heart',0,0,0,.12,.12,.01).pop(); });
      case 'mimos5': o.r=80; o.blocks=[[x-1.35,y-1.15,x-.85,y-.65]]; return still(q=>{ q.push().at(-1.1,-.9,.02).rz(.8).sc(1.1); U.TOY.urso(q); q.pop().push().at(1.12,-.62,.02); U.TOY.bola(q); q.pop().push().at(-.86,1.02,.02).rz(.5); U.TOY.blocos(q); q.pop(); });
      case 'planta5': fp(.5,.5); o.r=90; return still(q=>U.planta(q,p.v|0));
      case 'cad5': fp(.42,.42); o.r=60; return still(q=>U.cadeira(q,p.c));
      // ---- the room of the two sisters ----
      case 'berco5': fp(1.3,.9); o.r=110; still(q=>U.berco(q)); return dyn((q,G)=>U.movel(q,G.t));
      case 'casinha5': fp(1.0,.56); o.r=90; return still(q=>{ q.rz(PI/2); U.casinha(q); });
      case 'roupeiro5': fp(1.36,.6); o.r=120; return still(q=>U.roupeiro(q));
      case 'cama5': p.a?fp(1.3,2.4):fp(2.4,1.3); o.r=120; return still(q=>{ U.cama(q); q.push().at(-.5,.3,.56).rz(-.4).sc(.9); U.TOY.urso(q,'#e8c8a0'); q.pop(); });
      case 'livros5': fp(.44,1.56); o.r=100; return still(q=>U.livros(q));
      case 'mesinha5': fp(.66,1.26); o.r=100; o.blocks=[o.fp,[x+.36,y-.2,x+.78,y+.22]]; return still(q=>{ U.mesinha(q); q.push().at(.6,0,0).rz(PI); U.cadeira(q,'#a98be0'); q.pop(); });
      case 'caixa5': fp(1.3,.86); o.r=100; return still(q=>U.caixa(q));
      case 'cesto5': fp(.92,.92); o.r=80; return still(q=>U.cesto(q));
      // ---- the pharmacy ----
      case 'xadrez5': { const [a,b,X,Y]=p.r; o.r=999; o.x=(a+X)/2; o.y=(b+Y)/2; o.S=q=>{ q.lod(-2); const s=.625; for(let i=0;i<(X-a)/s-.01;i++) for(let j=0;j<(Y-b)/s-.01;j++) if((i+j)%2) q.c('#8fc4ae',.55).cube(a+(i+.5)*s,b+(j+.5)*s,-.004,s*.985,s*.985,.012); q.lod(0); }; return o; }
      case 'gavetas5': fp(p.w+.1,.52); o.r=140; return still(q=>U.gaveteiro(q,p.w));
      case 'potes5': fp(p.w+.1,.5); o.r=140; return still(q=>U.potes(q,p.w));
      case 'balcao5': fp(p.w+.14,.8); o.r=140; still(q=>{ U.balcao(q,p.w); q.push().at(-p.w/2+.5,0,.77); U.registradora(q); q.pop().push().at(.62,.0,.77); U.pilao(q); q.pop().push().at(p.w/2-.4,.02,.77); U.vaso(q,.95,0); q.pop(); q.c('#ffffff',.6).cyl(1.25,.02,.77,.1,.115,.24,.02).c('#ff8fa8',.6).cyl(1.25,.02,.99,.12,.1,.05,.02); q.lod(-1); for(let k=0;k<9;k++) q.c(FESTA[k%6],.8).sph(1.25+cos(k*2.4)*.055,.02+sin(k*2.4)*.055,.96,.034); q.lod(0); }); return dyn((q,G)=>{ q.push().at(-.7,.02,.77); U.balanca(q,G.t); q.pop(); });
      case 'pesa5': fp(.6,.7); o.r=100; still(q=>{ q.c('#c9543f',.6).box(0,.06,-.02,.56,.66,.14,.04).c('#2f3440',.3).box(0,.1,.11,.42,.46,.02,.008).c('#c9543f',.6).cyl(0,-.22,.1,.09,.075,1.2,.02).c(GOLD,.9).tor(0,-.22,.2,.09,.016).tor(0,-.22,1.2,.082,.014); onY(q,0,-.22,1.5,w=>{ w.c('#c9543f',.6).cyl(0,0,-.08,.3,.3,.18,.04).c('#fffdf6',.45).cyl(0,0,.09,.25,.25,.02,.006).c('#5a4a5a',.4).lod(-1); for(let k=0;k<11;k++){ const a=-2.2+k*.44; w.push().rz(a).box(0,-.2,.108,.014,.05,.006,.001).pop(); } w.lod(0); }); }); return dyn((q,G)=>onY(q,0,-.22,1.5,w=>{ w.push().rz(-2.1+sin(G.t*1.1)*.08).c('#e2483f',.5).box(0,-.09,.115,.02,.2,.012,.004).pop().c(GOLD,.9).sph(0,0,.12,.03); }));
      // ---- the street ----
      case 'predio': o.fp=[x,y,x+p.w,y+p.d]; o.blocks=[o.fp]; o.x=x+p.w/2; o.y=y+p.d/2; o.r=300; o.S=q=>U.predio(q,p); return o;
      case 'cidade5': o.r=999; o.S=q=>U.bairro(q,p.bands,p.seed||1); return o;
      case 'pista5': { const [a,b,c,d]=p.r; o.r=999; o.x=(a+c)/2; o.y=(b+d)/2; const w=()=>!F().verde5; o.blocks=[Object.assign([p.z[0]-.6,b-.1,p.z[1]+.6,b+.5],{when:w}),Object.assign([p.z[0]-.6,d-.5,p.z[1]+.6,d+.1],{when:w})]; o.S=q=>U.pista(q,p.r,p.z); return o; }
      case 'sema5': fp(.3,.3); o.r=110; return dyn(q=>U.semaforo(q,F().verde5?1:0));
      case 'sinal5': fp(.3,.3); o.r=140; return dyn(q=>U.sinal(q,F().verde5?1:0));
      case 'poste5': fp(.28,.28); o.r=120; o.tall=2; return still(q=>U.poste(q));
      case 'ipe5': fp(.4,.4); o.r=150; o.tall=2.6; o.ao=[[x,y,.8,.8,.4]]; o.S=q=>{ q.push().at(x,y,0); U.ipe(q,p.v,{k:p.k}); q.pop(); }; return o;
      case 'petalas5': o.r=300; o.x=p.list[0][0]; o.y=p.list[0][1]; o.S=q=>U.petalas(q,p.list,sec&&sec.id); return o;
      case 'areal5': return Object.assign(o,{S:()=>{}});
      case 'ponto5': fp(2.3,.8); o.r=140; return still(q=>U.ponto(q));
      case 'banca5': fp(2.2,1.6,0,.1); o.r=160; return still(q=>U.banca(q));
      case 'orelhao5': fp(.5,.5); o.r=90; return still(q=>U.orelhao(q));
      case 'caixac5': fp(.42,.42); o.r=80; return still(q=>U.correio(q));
      case 'hidra5': fp(.3,.3); o.r=60; return still(q=>U.hidrante(q));
      case 'lixo5': fp(.44,.44); o.r=60; return still(q=>U.lixeira(q,p.c));
      case 'bici5': fp(1.4,.8); o.r=90; return still(q=>U.bicis(q));
      case 'baldes5': o.r=90; o.blocks=[[x-.9,y-.24,x+.95,y+.26]]; o.fp=o.blocks[0]; return still(q=>{ const L=[['#ff6b8b','#ffd0d8'],['#ffd23f','#fff3b0'],['#b98bf0','#e4d4ff'],['#ffffff','#ffe9a0'],['#ff9a4a','#ffd0a0']]; L.forEach(([a,b],k)=>{ const X=-.72+k*.37, Y=(k%2)*.1-.05; q.c(['#8fa6b8','#e8875a','#7fb8c4'][k%3],.7).cyl(X,Y,0,.12,.155,.28,.02); PROP3.bouquet(q,X,Y,.2,a,b,1.75); }); });
      case 'auto5': { const c=abs(cos(p.a||0))>.7; fp(c?1.9:.9,c?.9:1.9); o.r=140; return still(q=>U.auto(q,p.c,p.v)); }
      // ---- the square ----
      case 'escola5': o.fp=[x,y,x+11.4,y+3.0]; o.blocks=[o.fp,[x+4.0,y+2.9,x+7.4,y+3.5]]; o.x=x+5.7; o.y=y+1.5; o.r=500; o.ao=[[x+5.7,y+1.6,5.8,1.7,.45,1]]; still(q=>U.escola(q)); return dyn((q,G)=>{ q.push().at(1.0,3.8,0); U.bandeira(q,G.t); q.pop(); });
      case 'concha5': o.fp=[x-2.4,y-2.4,x+2.4,y+2.4]; o.blocks=[[x-2.3,y-1.6,x+1.9,y+1.7],[x-1.6,y-2.3,x+1.7,y+1.9],[x-.6,y-.6,x+2.0,y+2.0]]; o.r=220; o.key=x+y; o.ao=[[x,y,2.5,2.5,.4,1]]; still(q=>U.concha(q)); return o;
      case 'pipoca5': fp(1.2,.9); o.r=130; o.ao=[[x,y,.6,.45,.45,1]]; still(q=>U.pipoca(q)); return dyn((q,G)=>{ q.lod(-1); for(let k=0;k<7;k++){ const u=(G.t*1.3+k/7)%1, a=k*2.4, r=.1+.2*u; q.c(['#fffdf0','#fff2c8'][k%2],.3,.08).sph(cos(a)*r,sin(a)*r*.7,.86+sin(u*PI)*.3,.045); } q.lod(0); });
      case 'fonte5': fp(2.0,2.0); o.r=150; o.ao=[[x,y,1.1,1.1,.45,1]]; still(q=>U.fonte(q)); return dyn((q,G)=>{ const t=G.t; q.lod(-1).c('#dff6ff',.95,.2); for(let k=0;k<8;k++) for(let j=0;j<3;j++){ const u=(t*1.1+j/3+k*.13)%1, a=k*Q, r=.4+u*.36; q.sph(cos(a)*r,sin(a)*r,.8+u*.12-u*u*.72,.022,.022,.034); } for(let k=0;k<3;k++){ const u=(t*1.6+k/3)%1; q.push().at(0,0,1.02).rz(Q).sph(.24+u*.14,0,.15-u*u*.3,.016,.016,.026).pop(); } q.lod(0); });
      case 'balanco5': o.fp=[x-1.0,y-.6,x+1.0,y+.6]; o.blocks=[o.fp]; o.r=140; o.ao=[[x,y,1.0,.5,.3]]; return dyn((q,G)=>U.balanco(q,G.t));
      case 'escorrega5': o.fp=[x-.75,y-.4,x+1.6,y+.4]; o.blocks=[o.fp]; o.r=140; o.x=x+.4; o.y=y; o.ao=[[x+.4,y,1.1,.35,.35,1]]; return still(q=>U.escorrega(q));
      case 'gira5': fp(1.6,1.6); o.r=120; return dyn((q,G)=>U.giragira(q,G.t));
      case 'areia5': fp(1.7,1.7); o.r=110; return still(q=>U.areia(q));
      // ---- the hall of the school ----
      case 'palco5': o.fp=[x-p.w/2,y-1.1,x+p.w/2,y+1.1]; o.blocks=[o.fp]; o.r=220; return still(q=>U.palco(q,p.w));
      case 'escan5': fp(.5,p.L+.1); o.r=140; return still(q=>U.escaninhos(q,p.L));
      // everything that waits behind the dark: it is there only once somebody turns on the light
      case 'festa5': o.r=999; o.x=8.6; o.y=6; o.S=q=>{ if(!F().surpresa5) return; const z=2.62; const L=[[[1.2,3.4,z],[5.6,1.2,z-.1]],[[11.6,1.2,z-.1],[15.8,1.2,z]],[[1.2,8.6,z],[1.2,3.4,z]]]; L.forEach(([a,b],k)=>BAHIA.bandeirinhas(q,a,b,{v:k*2,sag:.07}));
          // paper chains across the room, over the heads
          for(const [a,b] of [[[1.3,9.4,2.5],[8.6,1.3,2.7]],[[15.6,1.3,2.7],[8.6,1.3,2.7]]]){ const n=26; q.lod(-1); for(let k=0;k<n;k++){ const u=(k+.5)/n, X=a[0]+(b[0]-a[0])*u, Y=a[1]+(b[1]-a[1])*u, Z=a[2]+(b[2]-a[2])*u-sin(u*PI)*.42; q.c(FESTA[k%6],.45).push().at(X,Y,Z).rz(Math.atan2(b[1]-a[1],b[0]-a[0])).rx(k%2?PI/2:0).tor(0,0,0,.12,.02).pop(); } q.lod(0); }
          // two columns of balloons beside the stage and an arch behind the cake
          for(const s of [-1,1]) for(let k=0;k<7;k++) for(let j=0;j<3;j++){ const a=j*2.094+k*.7, r=.2; q.c(FESTA[(k+j*2)%6],.85,.04).geo('egg',8.6+s*4.15+cos(a)*r,3.05+sin(a)*r,.2+k*.33,.19,.19,.18); }
          U.baloes(q,[[13.0,2.5,1.75,'#ff5f7e'],[13.35,2.7,1.95,'#ffd23f'],[13.7,2.45,1.8,'#4fc3e8'],[13.45,2.3,2.15,'#b98bf0']],{x:13.4,y:2.6,z:.6}); U.baloes(q,[[1.55,3.8,1.9,'#7fd05a'],[1.75,4.05,2.12,'#ff9a4a'],[1.5,4.3,1.95,'#ff5f7e']],{x:1.6,y:4.1,z:1.15}); U.baloes(q,[[15.4,8.9,1.7,'#ffd23f'],[15.3,9.25,1.95,'#4fc3e8'],[15.5,9.6,1.75,'#ff5f7e'],[15.2,9.5,2.2,'#7fd05a']],{x:15.4,y:9.3,z:.1});
          const r=seeded(46); q.lod(-1); for(let k=0;k<150;k++) q.c(FESTA[(r()*6)|0],.45).push().at(2+r()*13.4,3.6+r()*8.8,.008).rz(r()*TAU).box(0,0,0,.07,.045,.008,.002).pop(); q.lod(0); }; return o;
      case 'mbolo5': fp(1.5,1.2); o.r=110; o.ao=[[x,y,.8,.65,.45,1]]; return still(q=>{ q.c('#fffaf0',.35).box(0,0,.0,1.44,1.04,.52,.06).c('#ff8fa8',.4).box(0,0,.5,1.54,1.14,.06,.025); onY(q,0,.525,0,w=>{ w.lod(-1); for(let k=0;k<8;k++) w.c(k%2?'#ff8fa8':'#ffd23f',.4).push().at(-.63+k*.18,-.47,.0).rz(PI).geo('tri',0,0,0,.1,.13,.02).pop(); w.lod(0); }); onX(q,.725,.52,0,w=>{ w.lod(-1); for(let k=0;k<6;k++) w.c(k%2?'#ff8fa8':'#ffd23f',.4).push().at(.07+k*.18,-.47,.0).rz(PI).geo('tri',0,0,0,.1,.13,.02).pop(); w.lod(0); }); });
      case 'doces5': fp(1.1,1.1); o.r=100; return still(q=>{ U.mesinhas(q,['#ffd23f','#4fc3e8','#ff8fa8'][p.v%3]); if(F().surpresa5) U.doces(q,p.v|0); });
      case 'presentes5': fp(1.7,1.2); o.r=110; return still(q=>{ if(!F().surpresa5){ q.c('#8f8ab8',.3).box(0,0,0,1.6,1.05,.5,.12); return; } const L=[[-.5,-.2,0,.6,.5,.42,'#4fc3e8','#ffffff'],[.2,-.22,0,.56,.5,.3,'#ff8fa8','#ffd23f'],[.62,.2,0,.4,.4,.46,'#7fd05a','#ff5f7e'],[-.2,.28,0,.5,.36,.26,'#ffd23f','#e2574a'],[-.46,-.2,.44,.38,.34,.24,'#ff9a4a','#fffaf0'],[.22,-.22,.32,.32,.32,.32,'#b98bf0','#ffd23f']]; for(const [a,b,z,w,d,h,c,e] of L) q.push().at(a,b,z).rz(a*.4), U.presente(q,w,d,h,c,e), q.pop(); });
      default: return null; } }
  return {make,SHELL};
})();
