// ===== the moulds: shapes used all over the diorama =====
(()=>{
  const ring=(n,f)=>[...Array(n)].map((_,i)=>f(i/n*TAU,i));
  const starP=(n,a,b)=>ring(n*2,(t,i)=>{ const r=i%2?b:a; return [Math.cos(t+Math.PI/2)*r,Math.sin(t+Math.PI/2)*r]; });
  R3.puff('star5',starP(5,1,.52),1,.32,3,{dome:.12});
  R3.puff('star4',starP(4,1,.42),1,.3,3,{dome:.1});
  { const f=t=>[.062*16*Math.pow(Math.sin(t),3),.062*(13*Math.cos(t)-5*Math.cos(2*t)-2*Math.cos(3*t)-Math.cos(4*t))]; R3.puff('heart',ring(28,f),1,.38,4,{fine:ring(56,f),dome:.1}); }
  { const f=t=>[Math.cos(t),Math.sin(t)*.42*(1-.35*Math.cos(t))*(.55+.45*Math.abs(Math.sin(t)))]; R3.puff('leaf',ring(18,f),1,.35,2,{fine:ring(40,f)}); }
  { const f=t=>[.5+.5*Math.cos(t),.34*Math.sin(t)*(.75+.35*Math.cos(t))]; R3.puff('petal',ring(16,f),1,.4,3,{fine:ring(36,f)}); }
  R3.puff('tri',[[0,1],[-.87,-.5],[.87,-.5]].flatMap((p,i,a)=>{ const q=a[(i+1)%3], o=a[(i+2)%3]; const m=(u,v,t)=>[u[0]+(v[0]-u[0])*t,u[1]+(v[1]-u[1])*t]; return [m(p,o,.16),m(p,[0,0],.1),m(p,q,.16)]; }),1,.3,2);
  R3.puff('gear',ring(40,(t,i)=>{ const r=(i%5)<3?1:.76; return [Math.cos(t)*r,Math.sin(t)*r]; }),1,.12,1);
  { const f=t=>{ const s=Math.sin(t/2); return [Math.sin(t)*.62*Math.pow(s,.9),-Math.cos(t)*1]; }; R3.puff('drop',ring(24,f),1,.4,3,{fine:ring(48,f)}); }
  // a coil spring in one piece: four turns, one unit wide, 3.7 high
  R3.mesh('mola',100,8,(u,v,i)=>{ const T=8*Math.PI, a=i<2?i*.07:i>98?T-(100-i)*.07:.2+(T-.4)*(i-2)/96, r=.2*Math.sqrt(Math.max(0,1-(1-Math.min(1,i<3?[0,.35,1][i]:i>97?[1,.35,0][i-98]:1))**2)), q=3.7/T, l=Math.hypot(1,q), c=Math.cos(a), s=Math.sin(a), f=v*TAU, m=Math.cos(f), k=Math.sin(f), n=[c*m+q*s/l*k,s*m-q*c/l*k,k/l]; return [c+n[0]*r,s+n[1]*r,a*q+n[2]*r,0,...n]; });
  // a crescent: a soft roll that follows the arc, fat in the middle and thin at the tips
  R3.mesh('moon',26,10,(u,v)=>{ const a=-2.12+4.24*u, ca=Math.cos(a), sa=Math.sin(a), ri=-.42*ca+Math.sqrt(.7396-.1764*sa*sa), w=Math.max(.006,(1-ri)/2), c=(1+ri)/2, h=.5*Math.min(1,Math.pow(w/.28,.6)), f=v*TAU, x=Math.cos(f), z=Math.sin(f), r=c+w*x, nr=x*h, nz=z*w, l=Math.hypot(nr,nz)||1; return [ca*r,sa*r,.5+h*z,0,ca*nr/l,sa*nr/l,nz/l]; });
  R3.puff('gem',ring(6,t=>[Math.cos(t),Math.sin(t)]),1,.3,1);
  // the arch of a door (standing on y=0, its top at y=-1.6), a gable, a wedge, a boat, a pennant, a bow
  R3.puff('arch',[[-.5,0],...[...Array(13)].map((_,i)=>{ const a=Math.PI-Math.PI*i/12; return [Math.cos(a)*.5,-1.1-Math.sin(a)*.5]; }),[.5,0]],1,.18,2,{c:[0,-.8]});
  R3.puff('plate',ring(32,(t)=>{ const c=Math.cos(t), s=Math.sin(t), k=1/Math.pow(Math.pow(Math.abs(c),5)+Math.pow(Math.abs(s),5),.2); return [c*k*.5,s*k*.5]; }),1,.2,3);
  R3.faces('gable',[[[.5,-1,0],[.5,1,0],[.5,0,1]],[[-.5,1,0],[-.5,-1,0],[-.5,0,1]],[[-.5,-1,0],[.5,-1,0],[.5,0,1],[-.5,0,1]],[[.5,1,0],[-.5,1,0],[-.5,0,1],[.5,0,1]]]);
  R3.puff('hull',(()=>{ const P=[]; for(let i=0;i<=14;i++){ const u=i/14; P.push([-1+u*2,.46*Math.pow(Math.sin(Math.min(1,(1-u)*1.25+.06)*Math.PI/2),.8)*(u<.08?.75+u*3:1)]); } for(let i=14;i>=0;i--){ const u=i/14; P.push([-1+u*2-(u===1?.001:0),-.46*Math.pow(Math.sin(Math.min(1,(1-u)*1.25+.06)*Math.PI/2),.8)*(u<.08?.75+u*3:1)]); } return P; })(),1,.24,3,{c:[-.1,0]});
  // a head: skull and round cheeks in one skin
  R3.blob('skull',[[0,0,0,1,.99,.96],[.1,0,-.24,.86,.9,.7]],.3,.004);
  R3.blob('focinho',[[0,0,0,1,1.04,.95],[.15,0,-.24,.86,.94,.68]],.3,.004);
  // a patch of another colour on a ball: a thin skin around the pole, 45 degrees wide, with a clean edge
  { const L=[[Math.sin(.82)*.94,Math.cos(.82)*.94],[Math.sin(.8)*.995,Math.cos(.8)*.995]]; for(let k=8;k>=0;k--) L.push([Math.sin(k*.0975)*1.013,Math.cos(k*.0975)*1.013]); R3.lathe('calota',L,40); }
  // the little cloud
  R3.blob('nuvem',[[0,0,0,.25,.25,.25],[-.04,-.19,-.04,.175,.175,.175],[-.04,.19,-.04,.175,.175,.175],[-.18,0,-.02,.19,.19,.19],[-.02,-.1,.15,.16,.16,.16],[-.03,.11,.14,.155,.155,.155],[.08,0,-.08,.19,.19,.19]],.022);
  // a parasol; its stripes are painted by pattern 4
  R3.lathe('parasol',[[1,0],[1.02,.03],[.9,.17],[.68,.31],[.4,.41],[.12,.46],[0,.47]],40);
  R3.lathe('drum',[[0,0],[.86,0],[.92,.05],[1,.3],[1.02,.5],[1,.7],[.92,.95],[.86,1],[0,1]],24);
  // a scallop shell, a snail's whorl, a cushion, a bell, an egg, an onion, a mushroom cap
  { const n=11, P=[],N=[],I=[]; for(let j=0;j<=6;j++) for(let i=0;i<=n*2;i++){ const u=(i/(n*2)-.5)*2.5, v=j/6, rb=1+.06*(i%2?1:-1)*v, x=Math.sin(u)*v*rb, y=Math.cos(u)*v*rb-.45, z=Math.sin(v*Math.PI*.55+.35)*.42*(1-.28*Math.abs(u))+(i%2?.035:0)*v; P.push(x,y,z,0); N.push(Math.sin(u)*.45,Math.cos(u)*.45*(v-.3),.9); } for(let j=0;j<6;j++) for(let i=0;i<n*2;i++){ const a=j*(n*2+1)+i, b=a+1, c=a+n*2+1; I.push(a,b,c+1,a,c+1,c); } R3.raw('shell',P,N,I); }
  R3.lathe('bell',[[0,1],[.12,1],[.2,.94],[.27,.8],[.32,.55],[.4,.3],[.56,.1],[.62,0],[.55,-.02],[0,.02]],24);
  R3.lathe('egg',[...Array(13)].map((_,i)=>{ const a=-Math.PI/2+Math.PI*i/12; return [Math.cos(a)*(1-.16*Math.sin(a)),Math.sin(a)*1.22]; }),20);
  R3.lathe('onion',[...Array(15)].map((_,i)=>{ const u=i/14; return [Math.sin(Math.pow(u,.62)*Math.PI)*(1-.12*u)+(u>.9?.02:0),u*1.7-.2]; }),20);
  R3.lathe('cap',[[0,.04],[.6,-.02],[.88,-.06],[1,.02],[.99,.16],[.9,.36],[.72,.55],[.46,.69],[.2,.76],[0,.78]],28);
  R3.lathe('dome',[...Array(11)].map((_,i)=>{ const a=Math.PI/2*i/10; return [Math.cos(a),Math.sin(a)]; }),36);
  R3.lathe('pot',[[0,0],[.62,0],[.72,.06],[.86,.5],[.92,.78],[1,.8],[1.02,.9],[.96,.96],[.86,.94],[.8,.72],[0,.7]],24);
  R3.lathe('cone',[[0,0],[1,0],[.98,.03],[.05,.97],[0,1]],24);
  R3.lathe('bowl',[[0,0],[.42,0],[.5,.05],[.82,.34],[1,.72],[1,.8],[.94,.8],[.78,.42],[0,.2]],28);
  R3.lathe('disc',[[0,0],[.94,0],[1,.06],[1,.94],[.94,1],[0,1]],32);
})();
