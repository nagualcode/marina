// ===== PROP4 — where the things of Bahia stand, what they block, what of them moves =====
const PROP4=(()=>{
  const B=BAHIA, C=CITY, sin=Math.sin, cos=Math.cos, PI=Math.PI, max=Math.max, min=Math.min, abs=Math.abs, hyp=Math.hypot, Q=PI/4, WHITE=B.WHITE, GOLD=B.GOLD;
  const F=()=>A.F||{}, lit=()=>PROP.night();
  // the light houses of the parapets by the sea
  const mureta=(q,L)=>{ q.c('#fbf5e8',.3).box(L/2,0,-.05,L+.06,.2,.18,.03).box(L/2,0,.5,L+.1,.26,.1,.03).lod(-1); for(let k=0,n=Math.round(L/.24);k<n;k++) q.geo('balaustre',(k+.5)*L/n,0,.1,.075,.075,.42); q.lod(0); for(let k=0,n=max(1,Math.round(L/3.2));k<=n;k++) q.box(k*L/n,0,-.04,.3,.3,.7,.04).box(k*L/n,0,.62,.38,.38,.08,.03); };
  // a naive painting: houses, a palm, the sea, a big sun
  const quadro=(q,k)=>{ const S=[['#7fc4e8','#ffd23f','#ff7f6a'],['#ffb86a','#e2574a','#5fb8a4'],['#b59adb','#fff0a8','#4f9fc6'],['#8fd4c0','#ff9a4a','#f29ab2'],['#ffd98a','#e2574a','#6fb36a']][k%5]; q.c('#8a5a36',.4).box(0,0,-.02,.56,.68,.05,.015).c(S[0],.4).box(0,0,.02,.48,.6,.025,.006).c(S[1],.45).cyl(-.1+.2*(k%2),-.17,.04,.085,.085,.012,.004); for(let i=0;i<4;i++){ const h=.16+((k*3+i*5)%4)*.035; q.c([S[2],'#fff6e0','#f8cd5c','#66b3dc','#7fcb9a','#e67f58'][(k+i)%6],.4).box(-.18+i*.12,.27-h/2,.04,.112,h,.018,.004).c('#5a3a34',.4).box(-.18+i*.12,.25,.052,.035,.07,.012,.003); } };
  const cruzeiro=q=>{ q.c('#d9cdb8',.26).pat(3).box(0,0,-.05,1.6,1.6,.2,.04).box(0,0,.12,1.15,1.15,.2,.04).box(0,0,.3,.74,.74,.42,.04).pat(0).c('#eadfca',.3).box(0,0,.7,.84,.84,.1,.03).cyl(0,0,.78,.15,.12,1.35,.02).box(0,0,2.08,.34,.34,.1,.03).box(0,0,2.16,.12,.12,.8,.02); q.push().rz(-Q).box(0,0,2.6,.52,.12,.12,.02).pop(); for(const s of [-1,1]) q.push().rz(-Q).sph(s*.27,0,2.66,.08).pop(); q.sph(0,0,2.98,.08); };
  // a round fort in the middle of the bay
  const redondo=q=>{ q.c('#b9a88c',.24).pat(14).cyl(0,0,-.95,2.5,2.35,1.25,.08).pat(0).c('#f4ead2',.3).cyl(0,0,.2,2.3,2.2,.62,.05).c('#ffffff',.36).tor(0,0,.82,2.2,.07); q.lod(-1); for(let k=0;k<22;k++) q.c('#f4ead2',.32).push().rz(k*TAU/22).box(2.1,0,.8,.2,.34,.24,.03).pop(); q.lod(0).c('#f4ead2',.3).cyl(0,0,.6,1.25,1.2,.8,.04).c(B.CLAY,.4).geo('cone',0,0,1.36,1.42,1.42,.52).c('#ffffff',.4).cyl(0,0,1.8,.2,.18,.24,.03).c(B.CLAY,.4).geo('cone',0,0,2.02,.28,.28,.26); for(let k=0;k<8;k++) q.push().rz(k*Q+.2).c('#4a5a66',.4).box(2.27,0,.42,.08,.18,.2,.02).pop(); };
  const tambores=(q,L)=>{ for(const [x,y,k,r,h] of L){ q.push().at(x,y,0); if(k==='t') B.timbal(q,r); else B.tambor(q,r||.34,h||.46,{cols:h===.301?null:null}); q.pop(); } };
  // people on the steps, cheering in turns
  const arquib=(q)=>{ for(let k=0;k<3;k++){ q.c(['#4fc3e8','#ffd23f','#ff7f96'][k],.45).box(-.0,-.62*k,-.05,4.6,.6,.36+k*.34,.03).c('#ffffff',.5).box(0,-.62*k+.26,.29+k*.34,4.62,.08,.05,.015); } for(const x of [-2.26,2.26]) q.c('#ffffff',.5).cap(x,.3,.3,x,-1.5,1.3,.03).cap(x,.3,0,x,.3,.3,.03).cap(x,-1.5,0,x,-1.5,1.3,.03); q.c('#fff6e6',.35); };
  const torcida=(q,t)=>{ let i=0; for(let k=0;k<3;k++) for(let n=0;n<8;n++){ const g=(i*5+k)%4, hop=abs(sin(t*4.2+g*PI/4))*.09; B.peg(q,-1.95+n*.56+(k%2)*.12,-.62*k-.06,.31+k*.34,(i*3+k)%8,hop,.98); i++; } };

  function make(p,sec,G,o){ const t=p.t, x=p.at?p.at[0]:0, y=p.at?p.at[1]:0; const fp=(w,d)=>{ o.fp=[x-w/2,y-d/2,x+w/2,y+d/2]; o.blocks=[o.fp]; o.key=x+y; o.ao=[[x,y,w*.55,d*.55,.45]]; };
    const turn=q=>{ q.push().at(x,y,p.z||0); if(p.a) q.rz(p.a); if(p.k) q.sc(p.k); }, still=f=>{ o.S=(q,G)=>{ turn(q); f(q,G); q.pop(); }; return o; }, dyn=f=>{ o.D=(q,G)=>{ turn(q); f(q,G); q.pop(); }; return o; };
    const lamp=(X,Y,Z,c,r,k)=>{ (o.lamps=o.lamps||[]).push([X,Y,Z,c,r,k]); }, big=(w,d,r)=>{ o.fp=[x,y,x+w,y+d]; o.blocks=[o.fp]; o.x=x+w/2; o.y=y+d/2; o.r=r||400; };
    switch(t){
      case 'casarao': big(p.w,p.d,300); o.S=q=>B.casarao(q,p); for(const q of p.y||[]) if(q.k==='loja'||q.open) lamp(x+q.u,y+p.d+.7,.8,'#ffb860',2.8,.9); for(const q of p.x||[]) if(q.k==='loja'||q.open) lamp(x+p.w+.7,y+p.d-q.u,.8,'#ffb860',2.8,.9); return o;
      case 'bairro': o.r=999; o.S=q=>B.bairro(q,p.bands,p.seed||1,lit()?.4:0); return o;
      case 'igreja': o.fp=[x,y-.4,x+4.6,y+3.6]; o.blocks=[o.fp]; o.x=x+2.3; o.y=y+1.6; o.r=400; lamp(x+2.3,y+4.2,1.2,'#ffd08a',3.6,.8); return still(q=>B.igreja(q));
      case 'farolb': { o.r=600; o.ao=[[x,y,1.2,1.2,.5]]; const W=[[-2.7,-2.2],[2.5,-2.4],[3.1,-.2],[2.4,2.3],[.2,1.7],[-2.3,2.5],[-2.9,.2]]; o.blocks=[[x-2.7,y-2.2,x+2.6,y+1.9]].concat(W.map((a,k)=>{ const b=W[(k+1)%W.length]; return {pts:[[x+a[0],y+a[1]],[x+b[0],y+b[1]]],w:.6}; })); still(q=>B.farol(q)); return dyn((q,G)=>B.luz(q,G.t)); }
      case 'coqueiro': fp(.3,.3); o.r=170; o.tall=3; return still(q=>B.coqueiro(q,p.v||Math.round(x*3+y),p.s||1,p));
      case 'mangueira': fp(.7,.7); o.r=220; o.tall=3; o.ao=[[x,y,1.5,1.5,.5]]; still(q=>B.mangueira(q,{fruta:0})); o.D=(q,G)=>{ if(F().mico_ok) return; turn(q); const M=[[1.02,.86,1.62],[.5,1.42,1.5],[1.42,.3,1.7],[-.1,1.5,1.62],[-1.0,1.0,1.7],[1.18,-.42,1.96],[.86,.72,2.46],[.2,.98,2.36]]; for(const [X,Y,z] of M){ q.push().at(X,Y,z).rx(sin(G.t*1.3+X)*.05); q.c('#6f8f4a',.4).cap(0,0,.28,0,0,.1,.012).c(['#ffb03a','#ff8f3f','#f2c14a'][(abs(X*7+Y*3)|0)%3],.6).sph(0,0,0,.115,.1,.145).c('#e8543f',.6).sph(.035,.02,.045,.09,.085,.1).pop(); } q.pop(); }; return o;
      case 'elev': o.fp=[x-1.6,y-1.4,x+1.6,y+1.6]; o.blocks=[o.fp]; o.r=900; o.ao=[[x,y+.1,1.7,1.6,.45,1]]; lamp(x,y+2.2,1.2,'#ffc878',3.2,.8); still(q=>B.elevador(q)); return dyn((q,G)=>B.cabine(q,G.t));
      case 'encosta': o.r=999; o.S=q=>{ B.encosta(q,p); B.bairro(q,p.bands,p.seed,lit()?.4:0); }; return o;
      case 'modelo': big(8.2,3.8,500); o.blocks=[o.fp,[x+2.9,y+3.7,x+5.3,y+4.15]]; lamp(x+4.1,y+4.8,1.0,'#ffc070',3.4,.9); return still(q=>B.modelo(q));
      case 'saveiro': o.r=260; return dyn((q,G)=>{ const a=G.t; q.at(0,0,(p.h0==null?-.62:p.h0)+sin(a*1.5+x)*.035).rx(sin(a*1.1+y)*.045).ry(sin(a*.9+x)*.025); B.saveiro(q,a,p); });
      case 'canoa': o.r=110; if(p.dry){ fp(1.4,1.2); return still(q=>B.canoa(q.at(0,0,.06).rx(.1),p.c)); } return dyn((q,G)=>{ q.at(0,0,-.52+sin(G.t*1.7+x)*.03).rx(sin(G.t*1.3+y)*.06); B.canoa(q,p.c); });
      case 'carrinho': fp(1.0,1.0); o.r=130; return still(q=>B.carrinho(q,0));
      case 'quiosque': fp(1.9,1.9); o.r=170; lamp(x,y,1.5,'#ffc878',3,.8); return still(q=>B.quiosque(q));
      case 'pcocos': fp(.9,.9); o.r=80; return still(q=>B.pilhaCocos(q));
      case 'banca': o.fp=[x-1.25,y-.6,x+1.25,y+.5]; o.blocks=[o.fp]; o.r=140; o.ao=[[x,y,1.3,.6,.45,1]]; lamp(x,y+.7,1.5,'#ffb860',2.6,.8); return still(q=>B.banca(q));
      case 'balaio': fp(.6,.6); o.r=60; return still(q=>B.balaio(q,p.f));
      case 'caixas': { const L=p.list; o.r=70; fp(L.length*.6,.6); return still(q=>L.forEach((k,i)=>{ q.c(B.WOOD,.4).box(-L.length*.29+.29+i*.58,0,-.02,.5,.4,.2,.02); B.caixa(q,-L.length*.29+.29+i*.58,0,.2,k,i+x); })); }
      case 'tabuleiro': fp(1.6,1.0); o.r=140; lamp(x,y+.8,1.4,'#ffb860',3,.9); still(q=>B.tabuleiro(q,0)); return dyn((q,G)=>{ for(let k=0;k<3;k++){ const u=(G.t*.5+k/3)%1; q.spr(2,.52+sin(k*2+u*3)*.05,-.12,.86+u*.5,.1+u*.16,null,'#fff6ea',.34*sin(u*PI)); } });
      case 'fitas': { const L=p.L||3, d=p.a?1:0; o.x=x+(d?0:L/2); o.y=y+(d?L/2:0); o.r=160; o.blocks=[{pts:[[x,y],d?[x,y+L]:[x+L,y]],w:.3}]; return still(q=>B.fitas(q,L,p.n||26,{seed:p.seed})); }
      case 'bandeir': o.r=500; o.S=q=>{ p.L.forEach(([a,b],k)=>B.bandeirinhas(q,a,b,{v:k*2,sag:p.sag})); }; o.x=p.L[0][0][0]; o.y=p.L[0][0][1]; return o;
      // the night of the drums: strings of little lamps across the hill, along the houses and in the trees
      case 'luzes': { const COR=['#ffd23f','#ff7f5a','#ffd98a','#ff7fa8','#ffb43f','#7fd0ff']; o.r=900; o.S=q=>{ if(!F().festa) return; const bulb=(X,Y,Z,k)=>{ const c=COR[k%6]; q.c(c,.6,.95).sph(X,Y,Z-.1,.075,.075,.095).c('#ffcf4a',.7).cyl(X,Y,Z-.045,.034,.034,.045,.008).glow(X,Y,Z-.1,.44,c,.5); };
          p.L.forEach(([a,b],i)=>{ const L=Math.hypot(b[0]-a[0],b[1]-a[1]), n=Math.max(4,Math.round(L/.62)), at=u=>[a[0]+(b[0]-a[0])*u,a[1]+(b[1]-a[1])*u,a[2]+(b[2]-a[2])*u-sin(u*PI)*L*(L>5?.045:.12)]; let c0=at(0); q.c('#4a3a4a',.3); for(let k=1;k<=n;k++){ const c=at(k/n); q.c('#4a3a4a',.3).cap(...c0,...c,.011); c0=c; } for(let k=0;k<n;k++){ const c=at((k+.5)/n); bulb(c[0],c[1],c[2],k+i); } });
          (p.copas||[]).forEach(([X,Y],i)=>{ const T=[[0,0,1.42,.6],[.42,.12,1.18,.37],[-.4,.18,1.16,.38],[.05,-.42,1.2,.37],[.1,.43,1.14,.36],[-.18,-.16,1.82,.4],[.24,.1,1.78,.36],[.02,.02,2.06,.26]], r=seeded(((X*3.1+Y)*7919|0)+3), g=.9+r()*.22, tw=r()*6.28, cw=cos(tw), sw=sin(tw);
            for(let k=0;k<18;k++){ const u=(k+.5)/18, a=k*2.4+i, z=1-u*1.35, w=Math.sqrt(Math.max(0,1-z*z)), d=[cos(a)*w,sin(a)*w,z]; let far=0; for(const [x0,y0,z0,q] of T){ const e=[x0,y0,z0-1.42], h=e[0]*d[0]+e[1]*d[1]+e[2]*d[2], c=e[0]*e[0]+e[1]*e[1]+e[2]*e[2]-q*q, D=h*h-c; if(D>0) far=max(far,h+Math.sqrt(D)); }
              const lx=d[0]*far*1.02, ly=d[1]*far*1.02; bulb(X+(lx*cw-ly*sw)*g,Y+(lx*sw+ly*cw)*g,(1.42+d[2]*far*1.02)*g+.1,k); } }); };
        o.lampsIf=()=>F().festa?p.L.map(([a,b],i)=>[(a[0]+b[0])/2+(a[0]===b[0]?.5:0),(a[1]+b[1])/2+(a[1]===b[1]?.5:0),1.7,['#ffc06a','#ffb060','#ffd08a'][i%3],3.8,1]).concat((p.copas||[]).map(([X,Y])=>[X+.9,Y+.9,1.6,'#ffc878',3.8,1]),[[10.6,14.6,2.2,'#ffc070',4.4,1],[14.4,9.6,2.2,'#ffb878',4.2,1],[8.2,10.6,1.8,'#ffcf90',3.4,.9]]):[]; return o; }
      case 'tambores': o.r=120; o.blocks=p.list.map(q=>[x+q[0]-.25,y+q[1]-.25,x+q[0]+.25,y+q[1]+.25]); return still(q=>tambores(q,p.list));
      case 'roda': o.r=90; return still(q=>{ q.c('#eadcc0',.2).cyl(0,0,-.03,p.R||1.7,p.R||1.7,.045,.01).c('#e2574a',.3).tor(0,0,.012,(p.R||1.7)-.1,.02).c('#3f8f5a',.3).tor(0,0,.012,(p.R||1.7)-.2,.012); });
      case 'berims': fp(.9,.35); o.r=80; return still(q=>{ q.c(B.WOOD2,.4).box(0,0,0,.95,.2,.12,.02).cap(-.42,0,.05,-.42,-.06,1.1,.03).cap(.42,0,.05,.42,-.06,1.1,.03).cap(-.46,-.06,1.06,.46,-.06,1.06,.03); for(let k=0;k<3;k++) berimbau(q.push().at(-.28+k*.28,.06,.12).rx(.1),k), q.pop(); });
      case 'quadros': { const n=p.n||4; o.r=120; o.x=x; o.y=y; o.blocks=p.a?[[x-.2,y-.1,x+.2,y+n*.66]]:[[x-.1,y-.2,x+n*.66,y+.2]]; o.S=q=>{ for(let k=0;k<n;k++){ q.push().at(p.a?x:x+k*.66+.3,p.a?y+k*.66+.3:y,.38+(k%2)*.02); (p.a?B.onX:B.onY)(q,0,0,0,w=>{ w.rx(.16); quadro(w,k+(p.v||0)); }); q.pop(); } }; return o; }
      case 'cruzeiro': fp(1.6,1.6); o.r=170; return still(q=>cruzeiro(q));
      case 'redondo': o.r=400; return still(q=>redondo(q));
      case 'gsol': fp(.3,.3); o.r=90; return still(q=>B.gsol(q,p.c,p.c2));
      case 'calcada': { const [a,b,c,d]=p.r; o.r=999; o.x=(a+c)/2; o.y=(b+d)/2; o.S=q=>{ q.lod(-2); const n=max(1,Math.round((d-b)/.44)); for(let k=0;k<n;k++) for(let X=a;X<c-.01;X++) q.c(k%2?'#8d8490':'#6f6873',.3).geo('onda',X+.5,b+(k+.5)*(d-b)/n,.0,1.004,1,.012); q.lod(0); }; return o; }
      case 'mureta': { const [a,b]=p.pts; o.x=(a[0]+b[0])/2; o.y=(a[1]+b[1])/2; o.r=400; o.blocks=[{pts:p.pts,w:.4}]; const L=hyp(b[0]-a[0],b[1]-a[1]), an=Math.atan2(b[1]-a[1],b[0]-a[0]); o.S=q=>{ q.push().at(a[0],a[1],p.z||0).rz(an); mureta(q,L); q.pop(); }; return o; }
      case 'podio': o.fp=[x-.5,y-1.35,x+.5,y+1.35]; o.blocks=[o.fp]; o.r=120; return still(q=>B.podio(q));
      case 'portalb': o.r=200; o.blocks=p.a?[[x-.3,y-1.8,x+.3,y-1.2],[x-.3,y+1.2,x+.3,y+1.8]]:[[x-1.8,y-.3,x-1.2,y+.3],[x+1.2,y-.3,x+1.8,y+.3]]; return still(q=>B.portal(q,p.text,p.c||'#ff7f96'));
      case 'raias': o.r=999; o.x=(p.pts||p.L[0])[0][0]; o.y=(p.pts||p.L[0])[0][1]; o.S=q=>{ q.push().at(0,0,-.5); (p.L||[p.pts]).forEach((L,k)=>B.raias(q,L,['#ff5f6e','#ffc93a','#38b8e0','#7fcb5a'][k%4])); q.pop(); }; return o;
      case 'boia': o.r=80; return dyn((q,G)=>{ q.at(0,0,-.5+sin(G.t*2+x)*.04).ry(sin(G.t*1.5+x)*.12).rx(sin(G.t*1.2+y)*.12); B.boia(q,p.c||'#ff5f6e',p.s||1); });
      case 'flut': o.r=200; o.fp=[x,y,x+p.w,y+p.d]; o.walks=[{pts:[[x+p.d*.5,y+p.d/2],[x+p.w-p.d*.5,y+p.d/2]],w:p.d+.3}]; o.S=q=>{ q.push().at(x,y,p.z==null?0:p.z); B.flutuante(q,p.w,p.d); q.pop(); }; return o;
      case 'salva': fp(.8,.8); o.r=120; return still(q=>B.salva(q));
      case 'fortim': o.fp=[x-1.7,y-1.6,x+1.7,y+1.6]; o.blocks=[o.fp]; o.r=240; o.ao=[[x,y,1.7,1.6,.45,1]]; return still(q=>B.fortim(q));
      case 'garrafa': fp(.4,.4); o.r=60; return still(q=>B.garrafa(q));
      case 'arquib': o.fp=[x-2.4,y-1.6,x+2.4,y+.4]; if(p.a) o.fp=[x-.4,y-2.4,x+1.6,y+2.4]; o.blocks=[o.fp]; o.r=260; still(q=>arquib(q)); return dyn((q,G)=>torcida(q,G.t));
      case 'barcot': o.r=160; return dyn((q,G)=>{ const a=G.t; q.at(0,0,-.52+sin(a*1.5+x)*.03).rx(sin(a*1.1+y)*.05); PROP.boat?PROP.boat(q,p.c):B.canoa(q.push().sc(1.3),p.c); if(!PROP.boat) q.pop(); for(let k=0;k<4;k++) B.peg(q,-.62+k*.36,(k%2)*.22-.1,.2,(k*3+Math.round(x))%8,abs(sin(a*4+k*1.4))*.08,.95); });
      case 'dunas': o.r=999; o.blocks=p.list.filter(q=>q[7]!==0).map(([a,b,w,d])=>[a-w*.72,b-d*.72,a+w*.72,b+d*.72]); o.S=q=>p.list.forEach((d,k)=>B.duna(q,d[0],d[1],d[2],d[3],d[4],d[5]||0,k)); return o;
      case 'restinga': o.r=400; o.S=q=>p.list.forEach(([a,b],k)=>{ q.push().at(a,b,0).sc(1+(k%3)*.16); B.restinga(q,k+1); q.pop(); }); return o;
      case 'bambuzal': o.r=500; o.x=x+(p.a?0:p.L/2); o.y=y+(p.a?p.L/2:0); { const W=p.w||1.9; o.blocks=p.a?[[x-W-.7,y,x-W+.1,y+p.L],[x+W-.1,y,x+W+.7,y+p.L]]:[[x,y-W-.7,x+p.L,y-W+.1],[x,y+W-.1,x+p.L,y+W+.7]]; } return still(q=>B.bambuzal(q,p.L,p));
      case 'kombi': { const c=abs(cos(p.a||0))>.7; fp(c?2.4:1.2,c?1.2:2.4); o.r=160; return dyn((q,G)=>{ if(G.kombiHidden) return; q.at(0,0,abs(sin(G.t*9))*.008*(G.kombiOn||0)); B.kombi(q,{on:lit()}); }); }
      case 'placa4': fp(.3,.3); o.r=110; return p.spin?dyn((q,G)=>{ q.rz(sin(G.t*.42)*1.4); B.placa4(q,p.L); }):still(q=>B.placa4(q,p.L));
      case 'terminal': big(11,3.4,600); o.ao=[[x+5.5,y+1.7,5.6,1.8,.42,1]]; lamp(x+3,y+5,1.4,'#fff0c8',4,.8); lamp(x+8,y+5,1.4,'#fff0c8',4,.8); return still(q=>B.terminal(q));
      case 'aviao': o.blocks=[[x-3,y-.7,x+2.8,y+.7],[x-1.2,y-3,x+1,y+3]]; o.r=500; o.ao=[[x,y,2.6,.6,.4,1],[x,y,.6,2.6,.3,1]]; return dyn((q,G)=>{ if(G.aviaoHidden) return; B.aviao(q.at(0,0,.0),{t:G.t}); });
      case 'malas': o.r=70; o.blocks=p.list.map(q=>[x+q[0]-.25,y+q[1]-.2,x+q[0]+.25,y+q[1]+.2]); return still(q=>p.list.forEach(([a,b,k,r])=>{ q.push().at(a,b,0).rz(r||-Q); if(k==='m') PROP3.suitcase(q); else B.mala(q,k); q.pop(); }));
      case 'muda': fp(.5,.5); o.r=70; return still(q=>{ q.c('#d9764a',.45).geo('pot',0,0,0,.24,.24,.34); q.lod(-1); for(let k=0;k<9;k++) q.push().at(0,0,.3).rz(k*TAU/9).ry(-.5-(k%3)*.22).sway(.05).c(['#4fa84a','#74c257'][k%2],.4).geo('leaf',.24,0,0,.32,.15,.04).sway(0).pop(); q.lod(0); for(let k=0;k<4;k++) q.c(['#ff5f7e','#ffd23f','#ffffff'][(k+(p.v|0))%3],.5).sph(cos(k*1.6)*.14,sin(k*1.6)*.14,.62+(k%2)*.07,.065); });
      default: return null; } }
  // the bow, the wire and the gourd
  function berimbau(q,k){ const n=7; let c=null; q.c('#b98548',.45); for(let i=0;i<=n;i++){ const u=i/n, d=[sin(u*PI)*.13,0,u*1.24]; if(c) q.cap(...c,...d,.016,.016); c=d; } q.c('#e6ebf0',.95).lod(-1).cap(-.004,0,.02,-.004,0,1.22,.005).lod(0).c(['#e0a94a','#c98a3f','#e8bd62'][(k||0)%3],.55).sph(.13,0,.24,.1,.1,.1).c('#8a4a34',.5).cyl(.2,0,.2,.0,.0,0,0).push().at(.1,0,.24).rx(PI/2).pop(); q.c('#e2574a',.5).tor(.03,0,1.17,.03,.012).tor(.045,0,.3,.028,.012); return q; }
  return {make,berimbau,mureta,quadro,arquib,torcida,tambores,cruzeiro};
})();
