// ===== Marina — the little stage in front of the lens (close-ups for the challenges) and the few words and buttons over it =====
// A set is built in its own space: x to the right, y towards the player, z up. The world behind it goes soft and dark.
const MUI=(()=>{
  const INK='#5b3b44', FNT='"M PLUS Rounded 1c",sans-serif';
  const area=g=>{ const I=g.lay.inset||{l:0,r:0,t:0,b:0}, W=g.lay.vw, H=g.lay.vh; return {W,H,l:I.l,r:W-I.r,t:I.t,b:H-I.b,m:2*Math.max(I.l,I.r),port:W<H,U:g.lay.u||1}; };
  const wrap=I18N.wrap;
  // how much room the words take
  function fit(c,g,text,o){ const a=area(g), U=a.U, px=(o.px||(a.port?17:16))*U; c.font='800 '+px+'px '+FNT; const L=wrap(c,T_(text),Math.min(o.room||a.W-a.m-(a.port?64:150),460*U)); return {L,px,w:Math.max(...L.map(q=>c.measureText(q).width))+36*U,h:L.length*(px*1.28)+16*U}; }
  // a soft paper pill with a few words; it returns where it ends
  function cap(c,g,text,o){ o=o||{}; const a=area(g), U=a.U, y=o.y==null?a.t+(a.port?64:14)*U:o.y; c.save(); c.globalAlpha=o.a==null?1:o.a; const {L,px,w,h}=fit(c,g,text,o), x=o.x==null?a.W/2:o.x, s=1+(o.pop?Math.max(0,1-o.pop*5)*.12:0);
    c.translate(x,y+h/2); c.scale(s,s); c.translate(-x,-y-h/2); c.shadowColor='rgba(20,10,30,.35)'; c.shadowBlur=14; c.shadowOffsetY=4; c.fillStyle=o.bg||'#fffdf8'; c.beginPath(); rrect(c,x-w/2,y,w,h,Math.min(22*U,h/2)); c.fill(); c.shadowColor='transparent'; c.fillStyle=o.col||INK; c.textAlign='center'; c.textBaseline='middle'; L.forEach((q,i)=>c.fillText(q,x,y+8*U+px*.68+i*px*1.28)); c.restore(); return y+h; }
  // how far the tune (or the recipe) has gone: beads that fill with the colour of each note
  function beads(c,g,list,y,o){ o=o||{}; const a=area(g), n=list.length, r=(o.r||8)*a.U, gap=Math.min(r*2+9*a.U,(a.W-120)/n), x0=o.x0!=null?o.x0:a.W/2-(n-1)*gap/2; c.save(); list.forEach((q,i)=>{ const x=x0+i*gap+(o.shake?Math.sin(g.t*60+i)*3:0), k=q&&q.t!=null?1+.5*Math.max(0,1-(g.t-q.t)*4):1; c.beginPath(); c.arc(x,y,r*k,0,TAU); c.fillStyle=q&&q.col||'rgba(255,253,248,.28)'; c.shadowColor='rgba(20,10,30,.3)'; c.shadowBlur=6; c.fill(); c.shadowBlur=0; c.lineWidth=2.4; c.strokeStyle='#fffdf8'; c.stroke(); }); c.restore(); }
  // words and beads together: the beads go under the words, or beside them when the screen is low
  function head(c,g,text,o,list,b){ o=o||{}; const a=area(g), U=a.U; if(a.port||a.H>=430){ const y=cap(c,g,text,o); beads(c,g,list,y+22*U,b); return y; }
    const bw=list.length*25*U+10*U, p=Object.assign({},o,{x:a.W/2-bw/2,room:a.W-a.m-150-bw}), q=fit(c,g,text,p), y=cap(c,g,text,p); beads(c,g,list,y-q.h/2,Object.assign({},b,{x0:p.x+q.w/2+20*U})); return y; }
  function disc(c,x,y,r,col){ c.save(); c.shadowColor='rgba(20,10,30,.4)'; c.shadowBlur=12; c.shadowOffsetY=3; c.fillStyle=col||'#fffdf8'; c.beginPath(); c.arc(x,y,r,0,TAU); c.fill(); c.restore(); }
  // the way out, always in the same corner
  function close(c,g){ const a=area(g), U=a.U, x=a.r-34*U, y=a.t+34*U, s=6*U; api.door=[x,y,30*U,g.t]; disc(c,x,y,20*U); c.save(); c.strokeStyle=INK; c.lineWidth=3.6*U; c.lineCap='round'; c.beginPath(); c.moveTo(x-s,y-s); c.lineTo(x+s,y+s); c.moveTo(x+s,y-s); c.lineTo(x-s,y+s); c.stroke(); c.restore(); return [x,y,30*U]; }
  // hear it (or see it) again: an ear made of a note and two waves
  function again(c,g,on,o){ const a=area(g), U=a.U, x=a.r-44*U, y=a.b-46*U, r=28*U; disc(c,x,y,r,on?'#ff5f7e':'#fffdf8'); c.save(); c.translate(x,y); c.scale(U,U); c.strokeStyle=c.fillStyle=on?'#fffdf8':INK; c.lineWidth=3.2; c.lineCap='round'; c.lineJoin='round'; if(o&&o.eye){ c.beginPath(); c.moveTo(-14,0); c.quadraticCurveTo(0,-13,14,0); c.quadraticCurveTo(0,13,-14,0); c.stroke(); c.beginPath(); c.arc(0,0,4.6,0,TAU); c.fill(); } else { c.beginPath(); c.ellipse(-6.6,7,4.6,3.6,-.4,0,TAU); c.fill(); c.beginPath(); c.moveTo(-2.6,6.4); c.lineTo(-2.6,-9); c.lineTo(4,-7); c.stroke(); for(const q of [7,12]){ c.beginPath(); c.arc(1,2,q,-.62,.62); c.stroke(); } } c.restore(); return [x,y,r+12*U]; }
  const inside=(q,x,y)=>q&&Math.hypot(x-q[0],y-q[1])<q[2];
  const api={area,cap,beads,head,close,again,disc,inside,wrap,INK,FNT,door:null}; return api;
})();
const STAGE=(()=>{
  const Q=Math.SQRT1_2; let S=null;
  // w,h: how big the set is; tilt: 0 seen from above like the world, .6 almost straight ahead; cx,cy: where its middle goes; fw,fh: how much of the screen it may fill
  function open(o){ const G=A.G; S=Object.assign({t0:G.t,u:0,tilt:.4,w:3,h:2.6,mid:1.2,cx:.5,cy:.56,fw:.92,fh:.62,va:.66,veil:'#191233',out:0},o); G.stage=S; G.idle=0; return S; }
  function close(){ const q=S; if(q&&!q.out) q.out=A.G.t+.0001; }
  // where the set stands this frame (worked out from the camera, so it never moves on the screen)
  function place(G){ const q=G.stage; if(!q) return null; const c=R3.cam, D=c.D, W=G.lay.vw, H=G.lay.vh, port=W<H; const e=q.out?Math.max(0,1-(G.t-q.out)/.28):Math.min(1,(G.t-q.t0)/.42); if(q.out&&e<=0){ G.stage=null; if(S===q) S=null; return null; } q.u=q.out?e*e:1-Math.pow(1-e,3);
    const w=typeof q.w==='function'?q.w(port):q.w, h=typeof q.h==='function'?q.h(port):q.h, fw=port?q.fw:Math.min(q.fw,q.fwL||.7), cy=port?(q.cyP||q.cy):q.cy; const K=Math.min(12.5,D*.47), f=D/(D-K), vis=Math.cos(q.tilt)*CE+Math.sin(q.tilt)*SE, px=Math.min(W*fw/w,H*(port?q.fh:(q.fhL||.74))/(h*vis+(q.d||.6)*SE*.7)); q.px=px; q.k=px/(c.s*S3*f)*(.82+.18*q.u);
    const ux=(q.cx-.5)*W/(c.s*S3*f), uy=-(cy-.5)*H/(c.s*S3*f)-(1-q.u)*.5; const V=[CE*Q,CE*Q,SE], U=[-SE*Q,-SE*Q,CE], R=[Q,-Q,0]; q.O=[0,1,2].map(i=>c.T[i]+V[i]*K+R[i]*ux+U[i]*uy); q.ct=Math.cos(q.tilt); q.st=Math.sin(q.tilt); q.K=K; q.f=f; return q; }
  // from the set to the screen
  function toScr(x,y,z){ const q=A.G.stage; if(!q||!q.O) return [-999,-999,1]; z=(z||0)-q.mid; const k=q.k, a=x*k, b=(y*q.ct-z*q.st)*k, c=(y*q.st+z*q.ct)*k; return R3.project(q.O[0]+Q*(a+b),q.O[1]+Q*(b-a),q.O[2]+c); }
  function draw(p,G){ const q=place(G); if(!q) return; const V=[CE*Q,CE*Q,SE], U=[-SE*Q,-SE*Q,CE]; R3.glass(g=>{ g.push().at(R3.cam.T[0]+V[0]*(q.K-(q.vd||2.3)*q.k),R3.cam.T[1]+V[1]*(q.K-(q.vd||2.3)*q.k),V[2]*(q.K-(q.vd||2.3)*q.k)).basis(Q,-Q,0,U[0],U[1],U[2],V[0],V[1],V[2]).c(q.veil,0,1).al(q.va*q.u).box(0,0,0,70,70,.02,0).al(1).pop(); });
    R3.near(q.f); p.push().at(q.O[0],q.O[1],q.O[2]).rz(-Math.PI/4).rx(q.tilt).sc(q.k).at(0,0,-q.mid); q.fn&&q.fn(p,G,q); p.pop(); R3.near(); }
  // its own lens and lamps
  function light(G,E){ const q=G.stage; if(!q||!q.O) return; const D=R3.cam.D; E.foc=[D-q.K,1.7,.34]; E.dof=1; E.cloud=0; E.noGhost=1; const c=R3.col('#fff1d6'), n=G.S.cave||E.sunC[0]<.5?1:.22, V=[CE*Q,CE*Q,SE]; if(q.day){ E.sunC=[.80,.72,.62]; E.sky=[.42,.45,.50]; E.gnd=[.34,.30,.27]; E.sun=[-.35,.72,1.05]; E.bloom=.3; } // colours have to be seen as they are
    E.lights=[[q.O[0]+V[0]*2.2-2.2,q.O[1]+V[1]*2.2+.2,q.O[2]+4.2,13,c[0]*1.25*n*(q.lamp||1),c[1]*1.25*n*(q.lamp||1),c[2]*1.25*n*(q.lamp||1)]].concat(q.day?[]:E.lights).slice(0,10); }
  return {open,close,draw,place,light,toScr,get on(){ return S; }};
})();
