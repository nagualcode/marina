// ===== R3 — a little 3D engine for toy dioramas (WebGL2, no libraries) =====
// Everything in the world is made of a few soft shapes (balls, capsules, rounded boxes, cones, rings and some moulded ones),
// drawn by the thousand with instancing, in a rubbery plastic with a clear coat. One sun with soft shadows, a few lamps,
// a miniature lens (near and far go out of focus) and a gentle bloom.
// Units: one tile = 1. The game counts heights in its own unit; ZK turns them into tiles.
const S3=HW*Math.SQRT2, SE=HH/HW, CE=Math.sqrt(1-SE*SE), ZK=ZH/(S3*CE);
const R3=(()=>{
  const MOB=/iPhone|iPad|iPod|Android/i.test(navigator.userAgent)||(navigator.maxTouchPoints>1&&Math.min(screen.width,screen.height)<=900);
  let gl=null, cv=null, ready=false, lost=false, W=0, H=0;
  const R2=Math.SQRT1_2, FL=24, sup={}, Z3=[0,0,0], LA0=new Float32Array(40), LA1=new Float32Array(40);
  // ---------- colours ----------
  const LC=new Map(), lin=v=>Math.pow(v/255,2.2);
  function col(c){ let q=LC.get(c); if(!q){ if(c[0]==='r'){ const m=c.match(/[\d.]+/g).map(Number); q=[lin(m[0]),lin(m[1]),lin(m[2])]; LC.set(c,q); return q; } const v=RGB(c.length===4?'#'+c[1]+c[1]+c[2]+c[2]+c[3]+c[3]:c); q=[lin(v[0]),lin(v[1]),lin(v[2])]; if(LC.size>4000) LC.clear(); LC.set(c,q); } return q; }
  // ---------- the shapes ----------
  const GEO=[], KEY={}; // id -> {kind, P,N,I}
  // a shape is only a promise until the first time something is drawn with it; once in the memory of the card, nothing of it stays here (and it can be made again)
  function add(key,kind,g){ KEY[key]=GEO.length; GEO.push({kind,key,mk:typeof g==='function'?g:()=>g,P:null,N:null,I:null,vb:null,R:null}); return GEO.length-1; }
  const need=g=>{ if(!g.P){ const m=g.mk(); g.P=m.P; g.N=m.N; g.I=m.I; } return g; }, raw=g=>g.P?g:g.mk();
  const grid=(nu,nv,f)=>()=>{ const P=[],N=[],I=[]; for(let j=0;j<=nv;j++) for(let i=0;i<=nu;i++){ const q=f(i/nu,j/nv,i,j); P.push(q[0],q[1],q[2],q[3]); N.push(q[4],q[5],q[6]); }
    for(let j=0;j<nv;j++) for(let i=0;i<nu;i++){ const a=j*(nu+1)+i, b=a+1, c=a+nu+1, d=c+1; I.push(a,b,d,a,d,c); } return {P,N,I}; };
  const SPH=[[8,5],[12,8],[18,12],[30,18],[44,26],[80,46]].map(([a,b],k)=>add('sph'+k,0,grid(a,b,(u,v)=>{ const f=u*TAU, l=(v-.5)*Math.PI, x=Math.cos(l)*Math.cos(f), y=Math.cos(l)*Math.sin(f), z=Math.sin(l); return [x,y,z,0,x,y,z]; })))[0];
  const CAP=[[6,2],[10,3],[16,5],[22,6],[40,10]].map(([a,b],k)=>add('cap'+k,2,grid(a,2*b+1,(u,v,i,j)=>{ const e=j>b?1:0, t=(e?j-b-1:j)/b, f=u*TAU; return [e,t,0,0,Math.cos(f),Math.sin(f),0]; })))[0];
  const CYL=[[8,1],[14,2],[22,2],[32,3],[72,3]].map(([a,b],k)=>add('cyl'+k,3,grid(a,2*b+3,(u,v,i,j)=>{ const n=2*b+3, f=u*TAU; let e,t,c; if(j===0){ e=0; t=0; c=0; } else if(j===n){ e=1; t=1; c=0; } else { const q=j-1; e=q>b?1:0; t=(e?q-b-1:q)/b; c=1; } return [e,t,c,0,Math.cos(f),Math.sin(f),0]; })))[0];
  const BOX=[1,2,3].map((m,k)=>add('box'+k,1,()=>{ const P=[],N=[],I=[]; const ax=[[0,1,2],[1,2,0],[2,0,1]]; for(const [a,b,c] of ax) for(const s of [-1,1]){ const o=P.length/4, n=2*(m+1); const ang=[]; for(let i=0;i<=m;i++) ang.push([-1,-Math.PI/4*(1-i/m)]); for(let i=0;i<=m;i++) ang.push([1,Math.PI/4*i/m]);
      for(let j=0;j<n;j++) for(let i=0;i<n;i++){ const A=ang[s>0?i:n-1-i], Bq=ang[j], d=[0,0,0], g=[0,0,0]; d[a]=Math.tan(A[1]); d[b]=Math.tan(Bq[1]); d[c]=s; const l=Math.sqrt(d[0]*d[0]+d[1]*d[1]+d[2]*d[2]); g[a]=A[0]; g[b]=Bq[0]; g[c]=s; P.push(g[0],g[1],g[2],0); N.push(d[0]/l,d[1]/l,d[2]/l); }
      for(let j=0;j<n-1;j++) for(let i=0;i<n-1;i++){ const p=o+j*n+i; I.push(p,p+1,p+n+1,p,p+n+1,p+n); } } return {P,N,I}; }))[0];
  // a plain cube: for whatever is too small or too far away for its edges to be seen
  const CUBE=add('cube',1,()=>{ const P=[],N=[],I=[]; for(const [a,b,c] of [[0,1,2],[1,2,0],[2,0,1]]) for(const s of [-1,1]){ const o=P.length/4; for(const [u,v] of [[-1,-1],[1,-1],[1,1],[-1,1]]){ const g=[0,0,0], n=[0,0,0]; g[a]=u*s; g[b]=v; g[c]=s; n[c]=s; P.push(...g,0); N.push(...n); } I.push(o,o+1,o+2,o,o+2,o+3); } return {P,N,I}; });
  const TOR=[[12,5],[20,7],[40,10],[72,12]].map(([a,b],k)=>add('tor'+k,4,grid(a,b,(u,v)=>[u,v*TAU,0,0,0,0,1])))[0];
  // moulded shapes: a profile turned on a wheel, a flat outline puffed up like a cushion, or triangles given by hand
  function lathe(key,prof,seg,col2){ seg=seg||24; if(prof[0][1]>prof[prof.length-1][1]) prof=prof.slice().reverse(); // always from the bottom up, so that it faces outwards
    const n=prof.length, nr=[]; for(let i=0;i<n;i++){ const a=prof[Math.max(0,i-1)], b=prof[Math.min(n-1,i+1)]; let dx=b[1]-a[1], dz=-(b[0]-a[0]); const l=Math.hypot(dx,dz)||1; nr.push([dx/l,dz/l]); }
    const at=(u,v,i,j)=>{ const f=u*TAU, c=Math.cos(f), s=Math.sin(f), p=prof[j], q=nr[j]; return [p[0]*c,p[0]*s,p[1],col2?col2(j/(n-1),u):0,q[0]*c,q[0]*s,q[1]]; }, id=add(key,0,grid(seg,n-1,at)), fine=add(key+'+',0,grid(72,n-1,at)); VAR[id]=[id,id,fine]; LOW[fine]=id; return id; }
  function puff(key,pts,h,bev,seg,o){ o=o||{}; const id=add(key,0,()=>{ seg=seg||3; const n=pts.length, P=[],N=[],I=[]; let cx=0, cy=0; for(const q of pts){ cx+=q[0]/n; cy+=q[1]/n; } if(o.c){ cx=o.c[0]; cy=o.c[1]; }
    let ar=0; for(let i=0;i<n;i++){ const a=pts[i], b=pts[(i+1)%n]; ar+=a[0]*b[1]-b[0]*a[1]; } if(ar<0) pts=pts.slice().reverse();
    const nm=pts.map((q,i)=>{ const a=pts[(i+n-1)%n], b=pts[(i+1)%n]; let x=(q[1]-a[1])/(Math.hypot(q[0]-a[0],q[1]-a[1])||1)+(b[1]-q[1])/(Math.hypot(b[0]-q[0],b[1]-q[1])||1), y=-((q[0]-a[0])/(Math.hypot(q[0]-a[0],q[1]-a[1])||1)+(b[0]-q[0])/(Math.hypot(b[0]-q[0],b[1]-q[1])||1)); const l=Math.hypot(x,y)||1; return [x/l,y/l]; });
    // the bevel never goes past the middle of a narrow tip: there the cushion gets thin instead of folding over itself
    const bv=pts.map((q,i)=>{ const dx=-nm[i][0], dy=-nm[i][1]; let t=1e9; for(let j=0;j<n;j++){ const e=(j+1)%n; if(j===i||e===i) continue; const a=pts[j], ex=pts[e][0]-a[0], ey=pts[e][1]-a[1], D=dx*ey-dy*ex; if(Math.abs(D)<1e-9) continue; const wx=a[0]-q[0], wy=a[1]-q[1], u=(wx*ey-wy*ex)/D, v=(wx*dy-wy*dx)/D; if(u>1e-6&&v>-1e-6&&v<1+1e-6) t=Math.min(t,u); } return Math.min(bev,t*.48); });
    for(let r=0;r<4;r++) for(let k=0;k<n;k++){ const i=r&1?n-1-k:k; for(const j of [(i+n-1)%n,(i+1)%n]) bv[i]=Math.min(bv[i],bv[j]+Math.hypot(pts[i][0]-pts[j][0],pts[i][1]-pts[j][1])*.8); }
    const row=[]; const ring=(k,zc,lam,w)=>{ const r0=P.length/4, c=Math.cos(lam), s=Math.sin(lam); for(let i=0;i<n;i++){ const q=pts[i], m=nm[i], b=bv[i], f=Math.sqrt(b/bev), nz=s*b/(bev*f||1), l=Math.hypot(c,nz)||1; P.push(q[0]-m[0]*b*(1-c),q[1]-m[1]*b*(1-c),h/2+(zc+s*bev-h/2)*f,w); N.push(m[0]*c/l,m[1]*c/l,nz/l); } row.push(r0); };
    for(let k=0;k<=seg;k++) ring(k,bev,-Math.PI/2*(1-k/seg),0); for(let k=0;k<=seg;k++) ring(k,h-bev,Math.PI/2*k/seg,0);
    for(let j=0;j<row.length-1;j++) for(let i=0;i<n;i++){ const a=row[j]+i, b=row[j]+(i+1)%n, c=row[j+1]+i, d=row[j+1]+(i+1)%n; I.push(a,b,d,a,d,c); }
    const top=P.length/4; P.push(cx,cy,h+(o.dome||0),0); N.push(0,0,1); const r1=row[row.length-1]; for(let i=0;i<n;i++) I.push(top,r1+i,r1+(i+1)%n);
    const bot=P.length/4; P.push(cx,cy,0,0); N.push(0,0,-1); for(let i=0;i<n;i++) I.push(bot,row[0]+(i+1)%n,row[0]+i);
    return {P,N,I}; });
    // a rounder outline of the same thing, for when it is seen from close
    if(o.fine){ const f=puff(key+'+',o.fine,h,bev,seg+2,Object.assign({},o,{fine:null})); VAR[id]=[id,id,f]; LOW[f]=id; } return id; }
  // the same shapes, simpler, for the pass that only draws shadows
  const LOW=[]; for(const [a,n,to] of [[SPH,6,1],[CAP,5,1],[CYL,5,1],[TOR,4,1],[BOX,3,0]]) for(let k=1;k<n;k++) LOW[a+k]=a+(k>to?to:k-1);
  // several ellipsoids [x,y,z, a,b,c] melted into one skin, seen from the middle: k is how softly the light runs over the seams, kp how much the skin itself fills them. Three finenesses, picked like the balls'
  const VAR=[]; function blob(key,L,k,kp){ const reach=(x,y,z,k)=>{ let m=0; for(const [a,b,c,p,q,r] of L){ const A=x*x/(p*p)+y*y/(q*q)+z*z/(r*r), B=x*a/(p*p)+y*b/(q*q)+z*c/(r*r), C=a*a/(p*p)+b*b/(q*q)+c*c/(r*r)-1, D=B*B-A*C; if(D<0) continue; const t=(B+Math.sqrt(D))/A; if(t<=0) continue; const h=Math.max(k-Math.abs(m-t),0)/k; m=Math.max(m,t)+h*h*k*.25; } return m; };
    const at=(x,y,z,k)=>{ const l=Math.hypot(x,y,z), r=reach(x/l,y/l,z/l,k); return [x/l*r,y/l*r,z/l*r]; };
    const ids=[[16,10],[28,18],[44,28]].map(([a,b],i)=>add(key+(i||''),0,grid(a,b,(u,v)=>{ const f=u*TAU, l=(v-.5)*Math.PI, x=Math.cos(l)*Math.cos(f), y=Math.cos(l)*Math.sin(f), z=Math.sin(l), P=at(x,y,z,kp||k), p=at(x,y,z,k), s=[-Math.sin(f),Math.cos(f),0], t=[-z*Math.cos(f),-z*Math.sin(f),Math.cos(l)], e=.012, q=at(x+s[0]*e,y+s[1]*e,z,k), w=at(x+t[0]*e,y+t[1]*e,z+t[2]*e,k), c=[q[0]-p[0],q[1]-p[1],q[2]-p[2]], d=[w[0]-p[0],w[1]-p[1],w[2]-p[2]], n=[c[1]*d[2]-c[2]*d[1],c[2]*d[0]-c[0]*d[2],c[0]*d[1]-c[1]*d[0]], g=Math.hypot(...n)||1; return [P[0],P[1],P[2],0,n[0]/g,n[1]/g,n[2]/g]; })));
    VAR[ids[0]]=ids; LOW[ids[1]]=LOW[ids[2]]=ids[0]; return ids[0]; }
  // join several shapes into one mould; each part may use the second colour
  function weld(key,parts){ return add(key,0,()=>{ const P=[],N=[],I=[]; for(const q of parts){ const g=raw(GEO[KEY[q.g]]), o=P.length/4, m=q.m||(p=>p), a=q.s||[1,1,1], t=q.t||[0,0,0], rz=q.rz||0, ry=q.ry||0, rx=q.rx||0, cz=Math.cos(rz), sz=Math.sin(rz), cy=Math.cos(ry), sy=Math.sin(ry), cx=Math.cos(rx), sx=Math.sin(rx);
      const rot=v=>{ let [x,y,z]=v; let y1=y*cx-z*sx, z1=y*sx+z*cx; y=y1; z=z1; let x1=x*cy+z*sy; z1=-x*sy+z*cy; x=x1; z=z1; return [x*cz-y*sz,x*sz+y*cz,z]; };
      for(let i=0;i<g.P.length/4;i++){ const p=m(rot([g.P[i*4]*a[0],g.P[i*4+1]*a[1],g.P[i*4+2]*a[2]])), n0=rot([g.N[i*3]/a[0],g.N[i*3+1]/a[1],g.N[i*3+2]/a[2]]); let l=Math.hypot(...n0)||1; if(q.up){ for(let e=0;e<3;e++) n0[e]=n0[e]/l*(1-q.up)+(e===2?q.up:0); l=Math.hypot(...n0)||1; } P.push(p[0]+t[0],p[1]+t[1],p[2]+t[2],q.w||0); N.push(n0[0]/l,n0[1]/l,n0[2]/l); } for(const k of g.I) I.push(o+k); } return {P,N,I}; }); }
  // flat triangles with their own normals (roofs, sails, cloth): list of faces, each a list of 3D points
  function faces(key,L,w){ return add(key,0,()=>{ const P=[],N=[],I=[]; L.forEach((f,fi)=>{ const a=f[0], b=f[1], c=f[2], u=[b[0]-a[0],b[1]-a[1],b[2]-a[2]], v=[c[0]-a[0],c[1]-a[1],c[2]-a[2]], n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]], l=Math.hypot(...n)||1, o=P.length/4; for(const q of f){ P.push(q[0],q[1],q[2],w?w[fi]:0); N.push(n[0]/l,n[1]/l,n[2]/l); } for(let k=1;k<f.length-1;k++) I.push(o,o+k,o+k+1); }); return {P,N,I}; }); }

  // ---------- the pen: draws shapes into a tray ----------
  class Bin{ constructor(fl){ this.f=fl||FL; this.a=new Float32Array(this.f*32); this.n=0; } push(){ const i=this.n*this.f; if(i+this.f>this.a.length){ const b=new Float32Array(this.a.length*2); b.set(this.a); this.a=b; } this.n++; return i; } }
  class Tray{ constructor(){ this.b=[]; this.sp=new Bin(16); this.lb=new Bin(FL); this.gs=new Bin(FL); } clear(){ for(const q of this.b) if(q) q.n=0; this.sp.n=0; this.lb.n=0; } bin(k){ return this.b[k]||(this.b[k]=new Bin()); } }
  let out=new Tray();
  const T=new Float64Array(12), STK=[], ST2=[]; let dp=0, cr=1, cg=1, cb=1, em=0, glo=.5, sw=0, pat=0, al=1, kS=1, lodB=0, LK=1, LKr=0;
  const idt=()=>{ T.fill(0); T[0]=T[5]=T[10]=1; kS=1; }; idt();
  // how fine a shape is cut follows how many pixels it covers (140 to a tile is what the steps were tuned for)
  const lod=(r,n)=>{ const q=r*kS*LK; let k=q<.05?0:q<.15?1:q<.55?2:q<1.05?3:4; k+=lodB; return k<0?0:k>n?n:k; };
  function put(k,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,m10,m11,a,b,c,d){ const q=out.bin(k), i=q.push(), A=q.a; A[i]=m0; A[i+1]=m1; A[i+2]=m2; A[i+3]=m3; A[i+4]=m4; A[i+5]=m5; A[i+6]=m6; A[i+7]=m7; A[i+8]=m8; A[i+9]=m9; A[i+10]=m10; A[i+11]=m11; A[i+12]=cr; A[i+13]=cg; A[i+14]=cb; A[i+15]=em; A[i+16]=a; A[i+17]=b; A[i+18]=c; A[i+19]=d; A[i+20]=glo; A[i+21]=sw; A[i+22]=pat; A[i+23]=al; }
  const putT=(k,x,y,z,a,b,c,d)=>put(k,T[0],T[1],T[2],T[0]*x+T[1]*y+T[2]*z+T[3],T[4],T[5],T[6],T[4]*x+T[5]*y+T[6]*z+T[7],T[8],T[9],T[10],T[8]*x+T[9]*y+T[10]*z+T[11],a,b,c,d);
  const pen={
    push(){ let s=STK[dp]; if(!s) s=STK[dp]=new Float64Array(12); s.set(T); ST2[dp]=kS; dp++; return pen; }, pop(){ if(dp>0){ dp--; T.set(STK[dp]); kS=ST2[dp]; } return pen; },
    reset(){ idt(); dp=0; sw=0; pat=0; em=0; glo=.5; al=1; lodB=0; return pen; },
    at(x,y,z){ T[3]+=T[0]*x+T[1]*y+T[2]*z; T[7]+=T[4]*x+T[5]*y+T[6]*z; T[11]+=T[8]*x+T[9]*y+T[10]*z; return pen; },
    rz(a){ const c=Math.cos(a), s=Math.sin(a); for(let i=0;i<12;i+=4){ const p=T[i], q=T[i+1]; T[i]=p*c+q*s; T[i+1]=q*c-p*s; } return pen; },
    rx(a){ const c=Math.cos(a), s=Math.sin(a); for(let i=0;i<12;i+=4){ const p=T[i+1], q=T[i+2]; T[i+1]=p*c+q*s; T[i+2]=q*c-p*s; } return pen; },
    ry(a){ const c=Math.cos(a), s=Math.sin(a); for(let i=0;i<12;i+=4){ const p=T[i+2], q=T[i]; T[i+2]=p*c+q*s; T[i]=q*c-p*s; } return pen; },
    sc(a,b,c){ if(b==null){ for(let i=0;i<12;i+=4){ T[i]*=a; T[i+1]*=a; T[i+2]*=a; } kS*=Math.abs(a); return pen; } for(let i=0;i<12;i+=4){ T[i]*=a; T[i+1]*=b; T[i+2]*=c; } kS*=Math.cbrt(Math.abs(a*b*c)); return pen; },
    // a new set of axes: right, down (or any), outwards
    basis(ax,ay,az,bx,by,bz,cx,cy,cz){ for(let i=0;i<12;i+=4){ const p=T[i], q=T[i+1], r=T[i+2]; T[i]=p*ax+q*ay+r*az; T[i+1]=p*bx+q*by+r*bz; T[i+2]=p*cx+q*cy+r*cz; } return pen; },
    // colour, shine (0 matte .. 1 wet), light of its own
    c(h,g,e){ const q=col(h); cr=q[0]; cg=q[1]; cb=q[2]; glo=g==null?.5:g; em=e||0; return pen; },
    gl(g){ glo=g; return pen; }, em(e){ em=e; return pen; }, sway(s){ sw=s||0; return pen; }, pat(p){ pat=p||0; return pen; }, al(a){ al=a==null?1:a; return pen; }, lod(b){ lodB=b|0; return pen; },
    sph(x,y,z,a,b,c){ if(b==null){ b=a; c=a; } const m=Math.max(a,b,c), q=m*kS*LK, k=lodB?SPH+lod(m,4):SPH+(q<.05?0:q<.15?1:q<.3?2:q<.72?3:q<1.2?4:5); put(k,T[0]*a,T[1]*b,T[2]*c,T[0]*x+T[1]*y+T[2]*z+T[3],T[4]*a,T[5]*b,T[6]*c,T[4]*x+T[5]*y+T[6]*z+T[7],T[8]*a,T[9]*b,T[10]*c,T[8]*x+T[9]*y+T[10]*z+T[11],0,0,0,0); return pen; },
    // a rounded box standing on z, centred on x,y
    box(x,y,z,w,d,h,r){ const m=Math.min(w,d,h)*.5; r=Math.min(r==null?.03:r,m); const rk=r*kS*LK; putT(BOX+(rk<.05?0:rk<.15?1:2),x,y,z+h*.5,w*.5,d*.5,h*.5,r); return pen; },
    cube(x,y,z,w,d,h){ putT(CUBE,x,y,z+h*.5,w*.5,d*.5,h*.5,0); return pen; },
    // a cylinder or cone standing on z
    cyl(x,y,z,r0,r1,h,b){ const m=Math.min(h/2,Math.max(r0,r1)); b=Math.min(b==null?.02:b,m); putT(CYL+lod(Math.max(r0,r1),4),x,y,z,r0,r1,h,b); return pen; },
    // a capsule from one point to another, with its own thickness at each end
    cap(x0,y0,z0,x1,y1,z1,r0,r1){ if(r1==null) r1=r0; let wx=x1-x0, wy=y1-y0, wz=z1-z0; const L=Math.sqrt(wx*wx+wy*wy+wz*wz); if(L<1e-5) return pen.sph(x0,y0,z0,Math.max(r0,r1)); const iL=1/L; wx*=iL; wy*=iL; wz*=iL; let ux,uy,uz; if(Math.abs(wz)<.9){ ux=-wy; uy=wx; uz=0; } else { ux=0; uy=-wz; uz=wy; } const il=1/Math.sqrt(ux*ux+uy*uy+uz*uz); ux*=il; uy*=il; uz*=il; const vx=wy*uz-wz*uy, vy=wz*ux-wx*uz, vz=wx*uy-wy*ux;
      put(CAP+lod(Math.max(r0,r1),4),T[0]*ux+T[1]*uy+T[2]*uz,T[0]*vx+T[1]*vy+T[2]*vz,T[0]*wx+T[1]*wy+T[2]*wz,T[0]*x0+T[1]*y0+T[2]*z0+T[3],T[4]*ux+T[5]*uy+T[6]*uz,T[4]*vx+T[5]*vy+T[6]*vz,T[4]*wx+T[5]*wy+T[6]*wz,T[4]*x0+T[5]*y0+T[6]*z0+T[7],T[8]*ux+T[9]*uy+T[10]*uz,T[8]*vx+T[9]*vy+T[10]*vz,T[8]*wx+T[9]*wy+T[10]*wz,T[8]*x0+T[9]*y0+T[10]*z0+T[11],L,r0,r1,0); return pen; },
    // a tube through several points
    tube(P,r0,r1){ const n=P.length-1; if(r1==null) r1=r0; for(let i=0;i<n;i++) pen.cap(P[i][0],P[i][1],P[i][2],P[i+1][0],P[i+1][1],P[i+1][2],r0+(r1-r0)*i/n,r0+(r1-r0)*(i+1)/n); return pen; },
    // a ring lying flat (or part of one)
    tor(x,y,z,R,r,arc,st){ const q=R*kS*LK; putT(TOR+(q<.12?0:q<.3?1:q<.85?2:3),x,y,z,R,r,arc==null?TAU:arc,st||0); return pen; },
    // a moulded shape; c2 is the colour of its second part
    geo(key,x,y,z,a,b,c,c2){ if(a==null) a=1; if(b==null){ b=a; c=a; } let k=typeof key==='number'?key:KEY[key]; if(k==null) return pen; if(VAR[k]){ const m=Math.max(a,b,c)*kS*LK; k=VAR[k][m<.22?0:m<.6?1:2]; } const q=c2?col(c2):null; put(k,T[0]*a,T[1]*b,T[2]*c,T[0]*x+T[1]*y+T[2]*z+T[3],T[4]*a,T[5]*b,T[6]*c,T[4]*x+T[5]*y+T[6]*z+T[7],T[8]*a,T[9]*b,T[10]*c,T[8]*x+T[9]*y+T[10]*z+T[11],q?q[0]:cr,q?q[1]:cg,q?q[2]:cb,0); return pen; },
    // soft lights and shadows that are not solid: kind 0 shade on the ground, 1 glow, 2 smoke, 3 ring on the ground, 4 star, 5 disc of light on the ground
    spr(kind,x,y,z,w,h,c,a,o){ const q=out.sp, i=q.push(), A=q.a, k=c?col(c):Z3; A[i]=T[0]*x+T[1]*y+T[2]*z+T[3]; A[i+1]=T[4]*x+T[5]*y+T[6]*z+T[7]; A[i+2]=T[8]*x+T[9]*y+T[10]*z+T[11]; A[i+3]=kind; A[i+4]=w*kS; A[i+5]=(h==null?w:h)*kS; A[i+6]=o&&o.rot||0; A[i+7]=o&&o.k||0; A[i+8]=k[0]; A[i+9]=k[1]; A[i+10]=k[2]; A[i+11]=a==null?1:a; return pen; },
    glow(x,y,z,r,c,a){ return pen.spr(1,x,y,z,r,r,c,a); },
    // a flat label on the plane x (right) / y (up) of the pen
    label(t,x,y,z,h,c,o){ const L=label(t,o), w=Math.abs(h)*L.w/L.h, b=out.lb, i=b.push(), A=b.a, q=col(c||'#5b3b44'); const X=T[0]*x+T[1]*y+T[2]*z+T[3], Y=T[4]*x+T[5]*y+T[6]*z+T[7], Z=T[8]*x+T[9]*y+T[10]*z+T[11]; A[i]=T[0]*w; A[i+1]=T[1]*h; A[i+2]=T[2]; A[i+3]=X; A[i+4]=T[4]*w; A[i+5]=T[5]*h; A[i+6]=T[6]; A[i+7]=Y; A[i+8]=T[8]*w; A[i+9]=T[9]*h; A[i+10]=T[10]; A[i+11]=Z; A[i+12]=q[0]; A[i+13]=q[1]; A[i+14]=q[2]; A[i+15]=o&&o.em||0; A[i+16]=L.x/LA.S; A[i+17]=L.y/LA.S; A[i+18]=L.w/LA.S; A[i+19]=L.h/LA.S; A[i+20]=o&&o.gl!=null?o.gl:.3; A[i+21]=0; A[i+22]=0; A[i+23]=o&&o.a!=null?o.a:1; return pen; }};
  // ---------- the sheet of labels (words, faces, little drawings), painted as they are asked for ----------
  const LA={S:1024,cv:null,c:null,m:new Map(),x:2,y:2,rh:0,d:null};
  const soil=(x,y,w,h)=>{ const d=LA.d; LA.d=d?[Math.min(d[0],x),Math.min(d[1],y),Math.max(d[2],x+w),Math.max(d[3],y+h)]:[x,y,x+w,y+h]; };
  function label(t,o){ if(!(o&&o.draw)) t=api.tr(t); const key=t+'|'+(o&&o.px||44)+(o&&o.draw?'d':''); let q=LA.m.get(key); if(q) return q; if(!LA.cv){ LA.cv=document.createElement('canvas'); LA.cv.width=LA.cv.height=LA.S; LA.c=LA.cv.getContext('2d',{willReadFrequently:true}); } const c=LA.c, px=o&&o.px||44; c.font='800 '+px+'px "M PLUS Rounded 1c",sans-serif'; const w=Math.ceil(o&&o.draw?o.w:c.measureText(t).width+8), h=Math.ceil(o&&o.draw?o.h:px*1.3);
    if(LA.x+w+2>LA.S){ LA.x=2; LA.y+=LA.rh+2; LA.rh=0; } if(LA.y+h+2>LA.S){ LA.m.clear(); c.clearRect(0,0,LA.S,LA.S); LA.x=2; LA.y=2; LA.rh=0; soil(0,0,LA.S,LA.S); if(api.onSheet) api.onSheet(); } c.save(); c.translate(LA.x,LA.y); if(o&&o.draw){ c.beginPath(); c.rect(0,0,w,h); c.clip(); o.draw(c,w,h); } else { c.fillStyle='#fff'; c.textBaseline='middle'; c.textAlign='center'; c.fillText(t,w/2,h/2+px*.04); } c.restore(); soil(LA.x-2,LA.y-2,w+4,h+4);
    q={x:LA.x,y:LA.y,w,h}; LA.x+=w+2; LA.rh=Math.max(LA.rh,h); LA.m.set(key,q); return q; }
  function labels(){ if(!LA.cv||labT&&!LA.d) return; const S=LA.S, d=labT?LA.d:[0,0,S,S]; if(!labT) labT=tex(S,S,null,{mip:1}); const x=Math.max(0,d[0]), y=Math.max(0,d[1]), w=Math.min(S,d[2])-x, h=Math.min(S,d[3])-y; gl.activeTexture(gl.TEXTURE3); gl.bindTexture(gl.TEXTURE_2D,labT); TU[3]=labT; gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL,true); gl.texSubImage2D(gl.TEXTURE_2D,0,x,y,gl.RGBA,gl.UNSIGNED_BYTE,LA.c.getImageData(x,y,w,h)); gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL,false); gl.generateMipmap(gl.TEXTURE_2D); LA.d=null; }

  // ---------- programs ----------
  const HEAD='#version 300 es\nprecision highp float; precision highp int; precision highp sampler2DShadow;\n';
  const FHEAD='#version 300 es\nprecision mediump float; precision mediump int; precision highp sampler2DShadow;\n';
  // one vertex shader bends every shape; the wind moves what sways
  const VSHAPE=`layout(location=0) in vec4 aP; layout(location=1) in vec3 aN; layout(location=2) in vec4 i0; layout(location=3) in vec4 i1; layout(location=4) in vec4 i2; layout(location=5) in vec4 iC; layout(location=6) in vec4 iS; layout(location=7) in vec4 iM;
uniform int uK; uniform vec4 uWind; uniform float uT;
void shape(out vec3 p,out vec3 n){
  if(uK==0){ p=aP.xyz; n=aN; }
  else if(uK==1){ p=aP.xyz*(iS.xyz-iS.w)+aN*iS.w; n=aN; }
  else if(uK==2){ float al=asin(clamp((iS.y-iS.z)/iS.x,-.95,.95)), l=aP.x<.5?mix(-1.5707963,al,aP.y):mix(al,1.5707963,aP.y), r=aP.x<.5?iS.y:iS.z; n=vec3(aN.xy*cos(l),sin(l)); p=n*r+vec3(0.,0.,aP.x*iS.x); }
  else if(uK==3){ float al=asin(clamp((iS.x-iS.y)/max(iS.z,.0001),-.95,.95)), l=aP.x<.5?mix(-1.5707963,al,aP.y):mix(al,1.5707963,aP.y), r=max((aP.x<.5?iS.x:iS.y)-iS.w,0.); n=vec3(aN.xy*cos(l),sin(l)); p=vec3(aN.xy*(r*aP.z+cos(l)*iS.w*aP.z),(aP.x<.5?iS.w:iS.z-iS.w)+sin(l)*iS.w); if(aP.z<.5) n=vec3(0.,0.,aP.x*2.-1.); }
  else { float t=iS.w+aP.x*iS.z, c=cos(t), s=sin(t); vec3 rd=vec3(c,s,0.); n=rd*cos(aP.y)+vec3(0.,0.,sin(aP.y)); p=rd*iS.x+n*iS.y; } }
vec2 wind(vec2 q){ float a=dot(q,uWind.xy)*.42-uT*1.3, s=max(0.,sin(a)), s2=s*s, g=s2*s2*s2*(.55+.45*sin(uT*.21)); return uWind.xy*(uWind.z*(.28+.12*sin(uT*.7+q.x*.3))+g*uWind.w)*(1.+.25*sin(uT*4.+q.x*3.+q.y*2.)); }
vec3 world(vec3 p){ vec4 q=vec4(p,1.); vec3 w=vec3(dot(i0,q),dot(i1,q),dot(i2,q)); if(iM.y>0.) w.xy+=wind(vec2(i0.w,i1.w))*iM.y; else if(iM.y<0.) w.xy+=wind(vec2(i0.w,i1.w))*(-iM.y)*p.z*p.z; return w; }
`;
  const VMAIN=HEAD+VSHAPE+`uniform mat4 uVP; out vec3 vW; out vec3 vN; flat out vec4 vC; flat out vec4 vM; flat out vec2 vR; flat out vec4 vS; out vec3 vL;
void main(){ vec3 p,n; shape(p,n); vec3 w=world(p); vec3 a=vec3(i0.x,i1.x,i2.x), b=vec3(i0.y,i1.y,i2.y), c=vec3(i0.z,i1.z,i2.z); vec3 N=cross(b,c)*n.x+cross(c,a)*n.y+cross(a,b)*n.z; if(dot(a,cross(b,c))<0.) N=-N; vN=normalize(N); vW=w; vL=p; vC=iC; if(uK==0&&aP.w>.5) vC.rgb=iS.rgb; vM=iM; vS=iS; vR=a.xy/max(dot(a,a),1e-6); gl_Position=uVP*vec4(w,1.); }`;
  const VSHAD=HEAD+VSHAPE+`uniform mat4 uVP; void main(){ if(iM.z>8.5&&iM.z<9.5){ gl_Position=vec4(2.,2.,2.,1.); return; } vec3 p,n; shape(p,n); gl_Position=uVP*vec4(world(p),1.); }`; // pattern 9: drops, sparks and dust are too light to throw a shadow
  const FNONE=FHEAD+'void main(){}';
  // when Marina walks behind something, a soft silhouette of her shows through (only when she is well behind it)
  const VGHOST=HEAD+VSHAPE+`uniform mat4 uVP; uniform vec3 uV; out float vZ; void main(){ vec3 p,n; shape(p,n); vec3 w=world(p); vec4 a=uVP*vec4(w,1.), b=uVP*vec4(w+uV*.75,1.); vZ=w.z; gl_Position=vec4(a.xy,b.z/b.w*a.w,a.w); }`;
  const FGHOST=FHEAD+'in float vZ; uniform vec4 uTint; out vec4 o; void main(){ if(vZ<.06) discard; o=vec4(uTint.rgb*uTint.a,uTint.a); }';
  // the light of the diorama: positions in full precision, colours in half; the edge of a shadow is a tent three texels wide, read in four looks
  const LIGHT=`uniform vec3 uSun,uSunC,uSky,uGnd,uFogC; uniform highp vec3 uEye,uV; uniform highp vec4 uFog,uFoc; uniform sampler2DShadow uS0,uS1; uniform highp mat4x3 uM0,uM1; uniform highp vec4 uSh; uniform highp vec4 uLp[10]; uniform vec4 uLc[10]; uniform int uLn; uniform sampler2D uDet; uniform highp float uTm; uniform vec4 uCl;
float pcf(sampler2DShadow S,highp vec3 q,highp vec2 z){ highp vec2 u=q.xy*z.x+.5, b=floor(u); vec2 f=vec2(u-b), w0=3.-2.*f, w1=1.+2.*f; b=(b-.5)*z.y; highp vec2 a=b+((2.-f)/w0-1.)*z.y, c=b+(f/w1+1.)*z.y;
  return (w0.y*(w0.x*texture(S,vec3(a,q.z))+w1.x*texture(S,vec3(c.x,a.y,q.z)))+w1.y*(w0.x*texture(S,vec3(a.x,c.y,q.z))+w1.x*texture(S,vec3(c,q.z))))*.0625; }
bool inside(highp vec3 q){ highp vec2 e=abs(q.xy-.5); return max(e.x,e.y)<.496&&q.z<1.; }
float sunStill(highp vec3 o){ highp vec3 q=uM0*vec4(o,1.); return inside(q)?pcf(uS0,vec3(q.xy,q.z-.0012),uSh.xy):1.; }
float sunMove(highp vec3 o){ highp vec3 q=uM1*vec4(o,1.); return inside(q)?pcf(uS1,vec3(q.xy,q.z-.0015),uSh.zw):1.; }
float sun(highp vec3 w,vec3 n){ if(uCl.y<.5) return 1.; highp vec3 o=w+vec3(n)*.035; float s=sunStill(o); return s>0.?min(s,sunMove(o)):s; }
/*SUN*/
// a mould of soft plastic: wrapped light, warmth inside the shade, a clear coat that mirrors a bright ceiling
vec3 lit(vec3 alb,highp vec3 N,highp vec3 W,float g,float em,float ao){
  highp vec3 E=uEye-W, V=E*inversesqrt(dot(E,E)); float nl=dot(N,uSun), nv=max(dot(N,V),0.), sh=nl>-.12?SUN(W,N):1.;
  if(sh>.01&&uCl.x>0.){ float k=texture(uDet,W.xy*.021+vec2(uTm*.006,uTm*.0025)).r; sh*=1.-uCl.x*smoothstep(.5,.66,k); }
  float d=smoothstep(-.18,.95,nl)*mix(1.,sh,smoothstep(-.12,.12,nl));
  vec3 amb=mix(uGnd,uSky,N.z*.5+.5)*ao; vec3 deep=alb*(.55+.45*alb);
  float fl=max(dot(N,vec3(.8442,.3089,.4324)),0.); vec3 c=mix(deep,alb,.35+.65*d)*(amb+uSunC*d+(uSky*.3+uSunC*.12)*fl*fl*ao);
  c+=alb*alb*uSunC*.16*smoothstep(-.7,.1,nl)*(1.-d)*ao;
  vec3 R=vec3(reflect(-V,N)); float f1=1.-nv, f2=f1*f1, f3=f2*f1, f=.035+.965*f3*f2, up=smoothstep(.2,.95,dot(R,vec3(-.2774,.3566,.8916)));
  if(sh>.01&&nl>-.1){ highp vec3 Hh=normalize(uSun+V); highp float nh=max(dot(N,Hh),0.); if(nh>.15){ highp float pw=mix(8.,190.,g*g), sp=pow(nh,pw)*(pw+6.)*.028; c+=uSunC*sp*g*(.25+.75*g)*sh*.62; } }
  c+=(uSky*1.25+uSunC*.12)*(f*(.35+.9*up)+.05*up*g)*(.25+.75*g)*ao;
  c+=uSky*f3*.16*(N.z*.4+.6)*ao;
  // lamps add up like light on film: many of them together glow, they never burn
  if(uLn>0){ vec3 lD=vec3(0.), lS=vec3(0.); for(int i=0;i<uLn;i++){ highp vec3 L=uLp[i].xyz-W; highp float r=uLp[i].w, d2=dot(L,L); if(d2>=r*r) continue;
    highp float l=sqrt(d2); float a=1.-smoothstep(0.,r,l); a*=a; vec3 q=vec3(L/max(l,.001)); float nd=clamp(dot(N,q)*.75+.25,0.,1.); lD+=uLc[i].rgb*a*nd;
    if(g>.08){ float lh=max(dot(vec3(N),normalize(q+vec3(V))),0.), x2=lh*lh, x4=x2*x2, x8=x4*x4, x16=x8*x8; lS+=uLc[i].rgb*a*(x16*x16*x8); } }
  c+=alb*lD*1.32/(1.+.62*max(lD.r,max(lD.g,lD.b)))+g*.3*lS/(1.+.5*max(lS.r,lS.g)); }
  return mix(c,alb*(1.15+em*.8),min(em,1.)); }
vec3 fog(vec3 c,highp vec3 W,highp float zd){ float k=clamp((zd-uFog.x)*uFog.y,0.,uFog.z); return mix(c,uFogC,k); }
vec3 tone(vec3 c){ c*=uFog.w; float l=dot(c,vec3(.25,.6,.15)); c=mix(vec3(l),c,1.08); c=max(c,0.); c=(c*(2.51*c+.03))/(c*(2.43*c+.59)+.14); c=clamp(c,0.,1.); vec3 s=sqrt(c); return s*(1.2053-.3524*s+.1471*c); }
float coc(highp float zd){ return clamp((abs(zd-uFoc.x)-uFoc.y)*uFoc.z,0.,1.); }
highp float zdist(highp vec3 W){ return dot(uEye-W,uV); }
// what stands tall is as sharp as the ground it stands on: the lens is set on the place, not on the height
float cocAt(highp vec3 W,highp float zd){ return coc(zd+uFoc.w*max(W.z,0.)); }
`, SUNP='#define SUN(w,n) sun(w,n)\n';
  const BUMP=`highp vec3 bumpN(highp vec3 N,float hx,float hy,float k){ highp vec3 sx=dFdx(vW), sy=dFdy(vW), a=cross(sy,N), b=cross(N,sx); highp float d=dot(sx,a); highp vec3 g=sign(d)*(hx*a+hy*b); return normalize(abs(d)*N-g*k); }
// leaves: the height and its slope along the three axes, mixed by the way the surface faces
vec4 leaf(highp vec3 q,vec3 w){ vec3 a=texture(uCell,q.xy+.1).xyz, b=texture(uCell,q.yz+.3).xyz, c=texture(uCell,q.xz+.7).xyz; float h=a.x*w.z+b.x*w.x+c.x*w.y, t=clamp(h*2.381,0.,1.); a=a*w.z-.5*w.z; b=b*w.x-.5*w.x; c=c*w.y-.5*w.y; return vec4(vec3(a.y+c.y,a.z+b.y,b.z+c.z)*(6.*t*(1.-t)*2.381),t*t*(3.-2.*t)); }
float rock(highp vec3 q){ return texture(uDet,q.xy*.45+q.z*.6).r; }
`;
  const WALL=`// the walls of Paris: 10 cut stone with tall windows, 11 brick tied with stone, 12 slates, 13 zinc, 14 blocks of stone. A box knows its size, so its windows always come out even
#define IN(d,w) smoothstep(-(w),(w),(d))
highp float hsh(highp vec3 q){ return fract(sin(dot(q,vec3(12.71,78.23,37.72)))*437.585); }
vec3 wall(vec3 a,int p,highp vec3 N,inout float g,inout float em,inout float cv){ vec2 ax=vR/max(length(vR),1e-4), an=abs(vec2(dot(vec2(N.xy),ax),dot(vec2(N.xy),vec2(-ax.y,ax.x)))); bool sd=an.x>an.y;
  if(p<12){ float lt=em; em=0.; float fl=smoothstep(.95,.99,max(an.x,an.y)); highp vec3 fw=fwidth(vL); if(fl<=0.) return p==11?mix(a,vec3(.80,.68,.50),.75):a;
    highp float u=sd?vL.y+vS.y:vL.x+vS.x, W=2.*(sd?vS.y:vS.x), v=vL.z+vS.z, H=2.*vS.z; float wu=max(sd?fw.y:fw.x,.0025), wv=max(fw.z,.0025);
    highp float n=max(1.,floor(W/(p==10?.62:.70)+.35)), m=max(1.,floor(H/.72+.4)), cw=W/n, ch=H/m, iu=floor(u/cw), iv=floor(v/ch); float xs=u-(iu+.5)*cw, x=abs(xs), y=v-iv*ch, c=ch, hw=.128, z0=.13, z1=c-.15; highp float h=hsh(vec3(iu,iv,vS.x*3.1+vS.z*1.7+(sd?5.:0.)));
    vec3 st=p==10?a*1.13:vec3(.83,.71,.53); float far=1.-smoothstep(.012,.035,wv);
    if(p==10){ float j=abs(fract(v/.144)-.5)*.144; a*=1.-.13*far*IN(j-.0665,wv*.7); a=mix(a,st,1.-IN(min(y,c-y)-.028,wv)); a*=1.-.2*IN(y-c+.075,wv)*IN(c-.03-y,wv); }
    else { highp float r=v/.062; float w=fract(u/.15+.5*mod(floor(r),2.)); a*=mix(1.,(.9+.2*hsh(vec3(floor(r),floor(u/.15+.5*mod(floor(r),2.)),h*0.)))*(1.-.22*max(1.-IN(abs(fract(r)-.5)*-1.+.42,.12),1.-IN(.46-abs(w-.5),.05))),far); float t=step(.5,fract(v*3.47))*.045, q=max(IN(hw+.05+t-x,wu)*IN(y-.06,wv)*IN(c-.05-y,wv),max(IN(.06+t-min(u,W-u),wu),1.-IN(min(y,c-y)-.036,wv))); a=mix(a,st,q); a*=1.-.16*IN(y-c+.09,wv)*IN(c-.05-y,wv); }
    float fy=IN(y-z0+.035,wv)*IN(z1+.05-y,wv), fr=IN(hw+.045-x,wu)*fy, gl=IN(hw-x,wu)*IN(y-z0,wv)*IN(z1-y,wv); a=mix(a,st*1.06,fr); a*=1.-.3*IN(x-hw-.045,wu)*IN(hw+.07-x,wu)*fy*far;
    // the glass, its curtains, its thin white bars
    vec3 k=mix(vec3(.035,.06,.10),vec3(.17,.28,.38),clamp(y/c*.7+h*.35,0.,1.)); float hot=step(h,lt), cu=step(.45,fract(h*7.3))*IN(x-.045-.05*fract(h*13.7)-.03*(y-z0)/c,wu+.004); k=mix(k,vec3(.62,.56,.47),cu*.85); k=mix(k,vec3(1.,.62,.22)*(1.-.25*cu),hot); float bar=max(IN(.0085-x,wu*.8),max(IN(.007-abs(y-mix(z0,z1,.36)),wv*.8),IN(.007-abs(y-mix(z0,z1,.70)),wv*.8))); if(p==11) bar=max(bar,max(IN(.006-abs(x-.064),wu*.8),IN(.006-abs(y-mix(z0,z1,.18)),wv*.8)));
    k=mix(k,vec3(.86,.83,.77),max(bar,IN(x-hw+.017,wu))*.92); k*=1.-.5*(1.-hot*.7)*(1.-smoothstep(0.,.085,z1-y))-.28*(1.-hot)*(1.-smoothstep(0.,.05,xs+hw)); a=mix(a,k,gl); g=mix(g,.93,gl*(1.-cu*.8)*(1.-bar)); em=gl*hot*.85*(1.-bar*.6);
    // a little iron balcony under each window
    if(p==10){ float r1=z0+.15, ir=max(IN(.0095-abs(y-r1),wv),IN(.008-abs(y-z0+.012),wv)), bs=mix(.42,IN(.0075-abs(fract(x/.043)*.043-.0215),wu*.8),1.-smoothstep(.012,.026,wu)); ir=max(ir,bs*IN(r1-y,wv)*IN(y-z0+.012,wv))*IN(hw+.05-x,wu); a=mix(a,vec3(.022,.026,.036),ir*.95); em*=1.-ir; }
    return a; }
  highp float al=sd==(abs(ax.x)>.7)?vW.y:vW.x; if(p==12){ highp float r=vW.z*8.; float st=1.-smoothstep(.6,.92,N.z), f=st*(1.-smoothstep(.25,.7,fwidth(r))); highp float s=al*4.6+.5*mod(floor(r),2.); a*=mix(1.,(.86+.26*hsh(vec3(floor(r),floor(s),1.)))*(1.-.34*IN(.13-fract(r),.06))*(1.-.2*IN(.06-abs(fract(s)-.5),.04)),f); g=.55; return a; }
  if(p==13){ highp float s=al*3.9; float w=fwidth(s), d=abs(fract(s)-.5), f=1.-smoothstep(.2,.5,w); a*=1.+f*(.24*IN(.05-d,w)-.2*IN(.1-abs(d-.1),w)*step(.05,d)); g=.6; return a; }
  if(p==14){ highp float r=vW.z/.2, s=al/.38+.5*mod(floor(r),2.); float wr=fwidth(r), f=1.-smoothstep(.2,.6,wr), u=1.-smoothstep(.7,.95,N.z), k=rock(vW); float jr=abs(fract(r)-.5), js=abs(fract(s)-.5); a*=(.9+.2*k)*mix(1.,(.93+.14*hsh(vec3(floor(r),floor(s),2.)))*(1.-.2*max(IN(jr-.455,wr*.6),IN(js-.475,wr*.35))),f*u); return a; }
  return a; }
`;
  const FMAIN=FHEAD+LIGHT.replace('/*SUN*/',SUNP)+`in highp vec3 vW; in highp vec3 vN; flat in vec4 vC; flat in vec4 vM; flat in vec2 vR; flat in highp vec4 vS; in highp vec3 vL; uniform sampler2D uCell; out vec4 o;
`+BUMP+WALL+`void main(){ highp vec3 N=normalize(vN); vec3 a=vC.rgb; int p=int(vM.z+.5); float g=vM.x, cv=1., em=vC.a;
  if(p==1||p==6){ bool fa=p==6; vec3 w=abs(vec3(N)); w*=w; w*=w; w/=w.x+w.y+w.z; vec4 h=leaf(vL*(fa?.47:.24),w); a*=fa?mix(vec3(.93,.80,.68),vec3(1.07),h.w):vec3(mix(.76,1.08,h.w)); vec3 G=vec3(h.x*vR.x-h.y*vR.y,h.x*vR.y+h.y*vR.x,h.z*length(vR))*.4424; highp vec3 M=normalize(N-G+N*dot(G,N)), E=uEye-vW; vec3 V=vec3(E*inversesqrt(dot(E,E))); float n0=min(dot(vec3(N),V),.5), n1=dot(vec3(M),V); N=n1<n0?normalize(M+V*(n0-n1)):M; cv=fa?.45+.55*h.w:h.w; } // leaves: a crease never turns away from the eye more than the leaf itself, so its walls stay green instead of mirroring the sky
  else if(p==2){ float k=texture(uDet,vec2(vL.x*.35+vL.y*.35,vL.z*3.)).b; a*=.9+.2*k; } // wood
  else if(p==3){ float k=rock(vW); a*=.86+.28*k; N=bumpN(N,dFdx(k),dFdy(k),.09); } // stone
  else if(p==4){ float k=abs(fract(atan(vL.y,vL.x)*.63662)-.5)*2.-.5, w=(fwidth(vL.x)+fwidth(vL.y))*.9/max(length(vL.xy),.04); a=mix(a,vec3(.98,.95,.9),smoothstep(-w,w,k)); } // beach umbrella: four slices of each colour
  else if(p==5){ a*=.94+.12*step(.5,fract(vL.z*4.)); } // bands
  else if(p>9) a=wall(a,p,N,g,em,cv);
  float ao=mix(.66,1.,smoothstep(-.02,.42,vW.z))*mix(.86,1.,smoothstep(-1.,.1,N.z))*mix(.62,1.,cv); g*=mix(.5,1.,cv);
  highp float zd=zdist(vW); vec3 c=lit(a,N,vW,g,em,ao); o=vec4(tone(fog(c,vW,zd)),cocAt(vW,zd)); if(vM.w<.995) o.a=vM.w; }`;
  const FGLASS=FMAIN.replace("if(vM.w<.995) o.a=vM.w;","float nv=max(dot(N,normalize(uEye-vW)),0.), f1=1.-nv; float A=clamp(vM.w+(f1*f1*f1)*.75*(1.-min(vC.a,1.)),0.,1.); if(p==7){ float f=1.-clamp(vL.z/3.6,0.,1.); A=vM.w*f*f*smoothstep(0.,.5,nv); } o=vec4(o.rgb*A,A);");
  // words and little pictures on flat things
  const VLAB=HEAD+`layout(location=0) in vec4 aP; layout(location=2) in vec4 i0; layout(location=3) in vec4 i1; layout(location=4) in vec4 i2; layout(location=5) in vec4 iC; layout(location=6) in vec4 iS; layout(location=7) in vec4 iM; uniform mat4 uVP; out vec2 vU; out vec3 vW; out vec3 vN; flat out vec4 vC; flat out vec4 vM;
void main(){ vec4 q=vec4(aP.xy,0.,1.); vec3 w=vec3(dot(i0,q),dot(i1,q),dot(i2,q)); vN=normalize(cross(vec3(i0.y,i1.y,i2.y),vec3(i0.x,i1.x,i2.x))); vU=iS.xy+vec2(aP.x+.5,.5-aP.y)*iS.zw; vW=w; vC=iC; vM=iM; gl_Position=uVP*vec4(w,1.); gl_Position.z-=.0006*gl_Position.w; }`;
  const FLAB=FHEAD+LIGHT.replace('/*SUN*/',SUNP)+`in highp vec2 vU; in highp vec3 vW; in vec3 vN; flat in vec4 vC; flat in vec4 vM; uniform sampler2D uLab; out vec4 o; void main(){ vec4 t=texture(uLab,vU); float a=t.a*vM.w; if(a<.02) discard; vec3 tr=t.rgb/max(t.a,.001); vec3 al=vC.rgb*(tr*tr); highp float zd=zdist(vW); vec3 c=tone(fog(lit(al,normalize(vN),vW,vM.x,vC.a,1.),vW,zd)); o=vec4(c*a,a); }`;
  // glows, smoke, soft shades, stars
  const VSPR=HEAD+`layout(location=0) in vec4 aP; layout(location=2) in vec4 i0; layout(location=3) in vec4 i1; layout(location=4) in vec4 i2; uniform mat4 uVP; uniform vec3 uR,uU,uV; out vec2 vQ; flat out vec4 vC; flat out vec2 vK;
void main(){ vec2 q=aP.xy*2.; float c=cos(i1.z), s=sin(i1.z); vec2 r=vec2(q.x*c-q.y*s,q.x*s+q.y*c)*i1.xy; int k=int(i0.w+.5); vec3 w=i0.xyz; if(k==0||k==3||k==5) w+=vec3(r,0.); else w+=uR*r.x+uU*r.y; vQ=q; vC=i2; vK=vec2(i0.w,i1.w); gl_Position=uVP*vec4(w,1.); if(k==1||k==4) gl_Position.z-=.012*gl_Position.w; }`;
  const FSPR=FHEAD+`in vec2 vQ; flat in vec4 vC; flat in vec2 vK; out vec4 o; void main(){ float d2=dot(vQ,vQ); if(d2>1.) discard; float d=sqrt(d2); int k=int(vK.x+.5); vec3 s0=sqrt(max(vC.rgb,0.)), c=s0*(1.2053-.3524*s0+.1471*vC.rgb); float a=vC.a;
  if(k==0){ float u=max(1.-d2,0.); a*=u*sqrt(u); o=vec4(c*a,a); }
  else if(k==1||k==5){ float u=max(1.-d,0.), g=u*u*sqrt(sqrt(u)); vec3 q=c*(g*a); o=vec4(q,min(max(q.r,max(q.g,q.b)),1.)*.72); } // a glow keeps its colour over bright ground instead of burning it white
  else if(k==2){ a*=smoothstep(1.,.35,d); o=vec4(c*a,a); }
  else if(k==3){ a*=smoothstep(1.,.93,d)*smoothstep(vK.y-.07,vK.y,d); o=vec4(c*a,a); }
  else { vec2 q=abs(vQ); float t=sqrt(q.x)+sqrt(q.y), r=clamp(1.-t*t,0.,1.), u=clamp(1.-d*1.7,0.,1.), g=u*u*.5; a*=clamp(r*2.2+g,0.,1.); o=vec4(c*a,a*.55); } }`;
  // ---------- after the picture is taken: a lens for miniatures, a little bloom ----------
  const VQ=HEAD+'out vec2 v; void main(){ vec2 p=vec2(float((gl_VertexID<<1)&2),float(gl_VertexID&2)); v=p; gl_Position=vec4(p*2.-1.,0.,1.); }';
  const FDOWN=FHEAD+'in highp vec2 v; uniform sampler2D uTex; uniform highp vec4 uPx; out vec4 o; void main(){ vec4 s=texture(uTex,v+uPx.xy*vec2(-.5,-.5))+texture(uTex,v+uPx.xy*vec2(.5,-.5))+texture(uTex,v+uPx.xy*vec2(-.5,.5))+texture(uTex,v+uPx.xy*vec2(.5,.5)); s*=.25; if(uPx.z>0.){ float l=max(s.r,max(s.g,s.b)); s.rgb*=smoothstep(uPx.z,1.05,l); } o=s; }';
  const FBLUR=FHEAD+'in highp vec2 v; uniform sampler2D uTex; uniform highp vec4 uPx; out vec4 o; void main(){ vec4 s=texture(uTex,v)*.227027+(texture(uTex,v+uPx.xy*1.384615)+texture(uTex,v-uPx.xy*1.384615))*.316216+(texture(uTex,v+uPx.xy*3.230769)+texture(uTex,v-uPx.xy*3.230769))*.070270; o=s; }';
  // the last step lays the picture over the canvas. When the picture is smaller than the canvas, edges get back the bite that enlarging takes away
  const FCOMP=FHEAD+`in highp vec2 v; uniform sampler2D uTex,uBl,uBm; uniform highp vec4 uPx; uniform vec4 uK2,uTint; out vec4 o;
void main(){ vec4 a=texture(uTex,v), b=texture(uBl,v); vec2 e=v-.5, d2=abs(e)*2.; float c=max(smoothstep(0.,1.,max(a.a,b.a*.75))*uK2.x,max(smoothstep(.74,1.,d2.y)*.75,smoothstep(uK2.w,1.,d2.x)*.6)); vec3 q=a.rgb;
  if(uPx.z>0.&&c<.6){ vec3 n=texture(uTex,v+vec2(0.,uPx.y)).rgb, s=texture(uTex,v-vec2(0.,uPx.y)).rgb, w=texture(uTex,v-vec2(uPx.x,0.)).rgb, r=texture(uTex,v+vec2(uPx.x,0.)).rgb; vec3 lo=min(q,min(min(n,s),min(w,r))), hi=max(q,max(max(n,s),max(w,r))); q=clamp(q+(q*4.-n-s-w-r)*uPx.z,lo,hi); }
  q=mix(q,b.rgb,c); q+=texture(uBm,v).rgb*uK2.y; q=mix(q,q*uTint.rgb,uTint.a); q*=1.-dot(e,e)*uK2.z; highp float n=fract(52.9829189*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715)))); q+=(n-.5)/255.; o=vec4(q,1.); }`;
  const FCOPY=FHEAD+'in highp vec2 v; uniform sampler2D uTex; out vec4 o; void main(){ o=texture(uTex,v); }';
  const PG={}, UNIT={uS0:0,uS1:1,uDet:2,uLab:3,uF0:4,uF1:5,uF2:6,uGS:7,uCell:8,uTex:9,uBl:10,uBm:11,uDp:12}, TU=[];
  function prog(key,vs,fs){ const p=gl.createProgram(); for(const [t,s] of [[gl.VERTEX_SHADER,vs],[gl.FRAGMENT_SHADER,fs]]){ const h=gl.createShader(t); gl.shaderSource(h,s); gl.compileShader(h); p['s'+t]=h; gl.attachShader(p,h); } gl.linkProgram(p); p.key=key; p.u={}; p.c={}; PG[key]=p; return p; }
  function check(p){ if(p.ok!=null) return p.ok; if(!gl.getProgramParameter(p,gl.LINK_STATUS)){ if(!gl.isContextLost()) console.error('shader '+p.key+': '+(gl.getShaderInfoLog(p['s'+gl.VERTEX_SHADER])||'')+(gl.getShaderInfoLog(p['s'+gl.FRAGMENT_SHADER])||'')+(gl.getProgramInfoLog(p)||'')); return p.ok=false; } gl.useProgram(p); const n=gl.getProgramParameter(p,gl.ACTIVE_UNIFORMS); for(let i=0;i<n;i++){ const a=gl.getActiveUniform(p,i), nm=a.name.replace('[0]',''), l=p.u[nm]=gl.getUniformLocation(p,a.name); if(nm in UNIT) gl.uniform1i(l,UNIT[nm]); } return p.ok=true; }
  function use(key){ const p=PG[key]; if(!check(p)) return null; gl.useProgram(p); return p; }
  function bindT(n,t){ if(TU[n]===t) return; TU[n]=t; gl.activeTexture(gl.TEXTURE0+n); gl.bindTexture(gl.TEXTURE_2D,t); }
  const F1=new Float32Array(1), F2=new Float32Array(2), F3=new Float32Array(3), F4=new Float32Array(4);
  // is this what the program already has?
  function same(p,k,v,n){ const o=p.c[k]; if(!o){ p.c[k]=new Float32Array(v.subarray?v.subarray(0,n):v.slice(0,n)); return false; } let i=0; while(i<n&&o[i]===Math.fround(v[i])) i++; if(i===n) return true; for(;i<n;i++) o[i]=v[i]; return false; }
  function u1(p,k,a){ const l=p.u[k]; if(l&&p.c[k]!==a){ p.c[k]=a; gl.uniform1f(l,a); } }
  function ui(p,k,a){ const l=p.u[k]; if(l&&p.c[k]!==a){ p.c[k]=a; gl.uniform1i(l,a); } }
  function u2(p,k,a,b){ const l=p.u[k]; if(!l) return; F2[0]=a; F2[1]=b; if(!same(p,k,F2,2)) gl.uniform2fv(l,F2); }
  function u3(p,k,a,b,c){ const l=p.u[k]; if(!l) return; F3[0]=a; F3[1]=b; F3[2]=c; if(!same(p,k,F3,3)) gl.uniform3fv(l,F3); }
  function u4(p,k,a,b,c,d){ const l=p.u[k]; if(!l) return; F4[0]=a; F4[1]=b; F4[2]=c; F4[3]=d; if(!same(p,k,F4,4)) gl.uniform4fv(l,F4); }
  function uv(p,k,v,m){ const l=p.u[k]; if(!l||same(p,k,v,v.length)) return; if(m===3) gl.uniform3fv(l,v); else if(m===4) gl.uniform4fv(l,v); else if(m===1) gl.uniform1fv(l,v); else if(m===12) gl.uniformMatrix4x3fv(l,false,v); else gl.uniformMatrix4fv(l,false,v); }
  const EXTRA=[]; // programs of other modules (the ground, the water, the sky)
  // ---------- textures and frames ----------
  let FB={}, quad=null, detT=null, celT=null, labT=null, sh0=null, sh1=null, shR0=MOB?1024:1536, shR1=MOB?512:768;
  function tex(w,h,data,o){ o=o||{}; const t=gl.createTexture(); TU[15]=t; gl.activeTexture(gl.TEXTURE15); gl.bindTexture(gl.TEXTURE_2D,t); gl.texImage2D(gl.TEXTURE_2D,0,o.int||gl.RGBA8,w,h,0,o.fmt||gl.RGBA,o.type||gl.UNSIGNED_BYTE,data||null); const f=o.near?gl.NEAREST:gl.LINEAR; gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,o.mip?gl.LINEAR_MIPMAP_LINEAR:f); gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,f); const w2=o.rep?gl.REPEAT:gl.CLAMP_TO_EDGE; gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,w2); gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,w2); if(o.mip) gl.generateMipmap(gl.TEXTURE_2D); return t; }
  function shadowMap(n){ const t=tex(n,n,null,{int:gl.DEPTH_COMPONENT24,fmt:gl.DEPTH_COMPONENT,type:gl.UNSIGNED_INT}); gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_COMPARE_MODE,gl.COMPARE_REF_TO_TEXTURE); gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_COMPARE_FUNC,gl.LEQUAL); const f=gl.createFramebuffer(); gl.bindFramebuffer(gl.FRAMEBUFFER,f); gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.DEPTH_ATTACHMENT,gl.TEXTURE_2D,t,0); gl.drawBuffers([gl.NONE]); gl.readBuffer(gl.NONE); return {t,f,n}; }
  function target(w,h){ const t=tex(w,h), f=gl.createFramebuffer(); gl.bindFramebuffer(gl.FRAMEBUFFER,f); gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,t,0); return {t,f,w,h}; }
  function msaa(w,h,n,st){ const f=gl.createFramebuffer(), c=gl.createRenderbuffer(), d=gl.createRenderbuffer(); gl.bindRenderbuffer(gl.RENDERBUFFER,c); gl.renderbufferStorageMultisample(gl.RENDERBUFFER,n,gl.RGBA8,w,h); gl.bindRenderbuffer(gl.RENDERBUFFER,d); gl.renderbufferStorageMultisample(gl.RENDERBUFFER,n,st?gl.DEPTH24_STENCIL8:gl.DEPTH_COMPONENT24,w,h); gl.bindFramebuffer(gl.FRAMEBUFFER,f); gl.framebufferRenderbuffer(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.RENDERBUFFER,c); gl.framebufferRenderbuffer(gl.FRAMEBUFFER,st?gl.DEPTH_STENCIL_ATTACHMENT:gl.DEPTH_ATTACHMENT,gl.RENDERBUFFER,d); return {f,c,d,w,h}; }
  const freeT=o=>{ if(!o) return; if(o.t) gl.deleteTexture(o.t); if(o.f) gl.deleteFramebuffer(o.f); if(o.c) gl.deleteRenderbuffer(o.c); if(o.d) gl.deleteRenderbuffer(o.d); };
  // tileable noise: soft clouds, bumps, fine grain and the cells of a net of light on the water
  function detail(){ const n=256, D=new Uint8Array(n*n*4), rnd=seeded(77), hash=[]; for(let i=0;i<4096;i++) hash.push(rnd());
    const vn=(x,y,p,o)=>{ const X=Math.floor(x), Y=Math.floor(y), u=x-X, v=y-Y, s=u*u*(3-2*u), t=v*v*(3-2*v), h=(a,b)=>hash[(((a%p+p)%p)*57+((b%p+p)%p)*131+o*977)&4095]; return (h(X,Y)*(1-s)+h(X+1,Y)*s)*(1-t)+(h(X,Y+1)*(1-s)+h(X+1,Y+1)*s)*t; };
    const NC=8, pts=[]; for(let i=0;i<NC*NC;i++) pts.push([rnd(),rnd()]);
    for(let j=0;j<n;j++) for(let i=0;i<n;i++){ const u=i/n, v=j/n, k=(j*n+i)*4; D[k]=255*(vn(u*4,v*4,4,1)*.55+vn(u*8,v*8,8,2)*.3+vn(u*16,v*16,16,3)*.15); D[k+1]=255*(vn(u*32,v*32,32,4)*.6+vn(u*64,v*64,64,5)*.4); D[k+2]=255*(vn(u*16,v*128,128,6)*.5+vn(u*64,v*128,128,7)*.5);
      const cx=u*NC, cy=v*NC, ix=Math.floor(cx), iy=Math.floor(cy); let a=9, b=9; for(let dy=-1;dy<=1;dy++) for(let dx=-1;dx<=1;dx++){ const q=pts[((iy+dy+NC)%NC)*NC+(ix+dx+NC)%NC], d=Math.hypot(ix+dx+q[0]-cx,iy+dy+q[1]-cy); if(d<a){ b=a; a=d; } else if(d<b) b=d; } D[k+3]=255*Math.min(1,(b-a)*1.4); }
    return D; }
  let detD=null, celD=null;
  // the cells again, with their slope along x and y (what leaves and cobbles need for their relief)
  function cells(D){ const n=256, C=new Uint8Array(n*n*4), a=(i,j)=>D[(((j+n)%n)*n+((i+n)%n))*4+3]/255; for(let j=0;j<n;j++) for(let i=0;i<n;i++){ const k=(j*n+i)*4, e=v=>Math.max(0,Math.min(255,Math.round((.5+v*2.5)*255))); C[k]=D[k+3]; C[k+1]=e(a(i+1,j)-a(i-1,j)); C[k+2]=e(a(i,j+1)-a(i,j-1)); C[k+3]=255; } return C; }
  // ---------- setting up ----------
  function setup(){ GEN++; for(const k in PG) delete PG[k]; FB={}; TU.length=0;
    prog('main',VMAIN,FMAIN); prog('shad',VSHAD,FNONE); prog('ghost',VGHOST,FGHOST); prog('glass',VMAIN,FGLASS); prog('lab',VLAB,FLAB); prog('spr',VSPR,FSPR); prog('down',VQ,FDOWN); prog('blur',VQ,FBLUR); prog('comp',VQ,FCOMP); prog('copy',VQ,FCOPY); for(const e of EXTRA) prog(e.key,e.vs,e.fs);
    for(const g of GEO) g.vb=null; quad=gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER,quad); gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-.5,-.5,0,0,.5,-.5,0,0,-.5,.5,0,0,.5,.5,0,0]),gl.STATIC_DRAW);
    if(!detD){ detD=detail(); celD=cells(detD); } detT=tex(256,256,detD,{mip:1,rep:1}); celT=tex(256,256,celD,{mip:1,rep:1}); labT=null; sh0=shadowMap(shR0); sh1=shadowMap(shR1); W=H=0; SN={}; gl.bindFramebuffer(gl.FRAMEBUFFER,null); ready=true; }
  function init(canvas){ cv=canvas; try{ gl=cv.getContext('webgl2',{alpha:true,antialias:false,depth:false,stencil:false,premultipliedAlpha:true,powerPreference:'high-performance',preserveDrawingBuffer:false}); }catch(e){ gl=null; } if(!gl) return false; const pf=gl.getShaderPrecisionFormat(gl.FRAGMENT_SHADER,gl.HIGH_FLOAT); sup.ok=pf&&pf.precision>0;
    cv.addEventListener('webglcontextlost',e=>{ e.preventDefault(); lost=true; ready=false; },false); cv.addEventListener('webglcontextrestored',()=>{ lost=false; setup(); for(const f of onRestore) f(); },false); setup(); return true; }
  const onRestore=[];
  function pickSamples(want,st){ const mx=gl.getParameter(gl.MAX_SAMPLES)||4; try{ const a=gl.getInternalformatParameter(gl.RENDERBUFFER,gl.RGBA8,gl.SAMPLES), b=gl.getInternalformatParameter(gl.RENDERBUFFER,st?gl.DEPTH24_STENCIL8:gl.DEPTH_COMPONENT24,gl.SAMPLES); if(a&&b&&a.length&&b.length){ const S=new Set(b); let best=0; for(let i=0;i<a.length;i++){ const v=a[i]; if(v>0&&S.has(v)&&v>=want&&(!best||v<best)) best=v; } if(best) return Math.min(best,mx); } }catch(e){} return Math.min(mx,want); }
  // the picture is taken at w×h and laid over a canvas of cw×ch; ms: samples per pixel
  let MS=0, FANCY=1; function size(cw,ch,w,h,o){ if(!gl||lost) return; o=o||{}; const want=o.ms||4; FANCY=o.fancy==null?1:o.fancy; if(cv.width!==cw||cv.height!==ch){ cv.width=cw; cv.height=ch; } if(w===W&&h===H&&want===MS&&FB.ms) return; W=w; H=h; MS=want; for(const k in FB) freeT(FB[k]); const T=k=>target(Math.max(1,Math.round(w*k)),Math.max(1,Math.round(h*k))), k=Math.min(.25,280/Math.min(h,w*1.6)); FB={ms:msaa(w,h,pickSamples(want,1),1),full:target(w,h),h1:T(.5),q1:T(k),q2:T(k),e1:T(k*.5),e2:T(k*.5)}; gl.bindFramebuffer(gl.FRAMEBUFFER,null); }
  // ---------- drawing trays ----------
  function calcR(g){ if(g.R!=null) return g.R; let R=0; const P=need(g).P; if(P) for(let i=0;i<P.length;i+=4){ const r=Math.sqrt(P[i]*P[i]+P[i+1]*P[i+1]+P[i+2]*P[i+2]); if(r>R) R=r; } return (g.R=R||1); }
  function meshBuf(g){ if(g.vb) return; need(g); if(g.kind===0) orient(g); calcR(g); const P=g.P, N=g.N, n=P.length/4, d=new Float32Array(n*7), id=n>65535?new Uint32Array(g.I):new Uint16Array(g.I); for(let i=0;i<n;i++){ const j=i*7, p4=i*4, n3=i*3; d[j]=P[p4]; d[j+1]=P[p4+1]; d[j+2]=P[p4+2]; d[j+3]=P[p4+3]; d[j+4]=N[n3]; d[j+5]=N[n3+1]; d[j+6]=N[n3+2]; } g.it=n>65535?gl.UNSIGNED_INT:gl.UNSIGNED_SHORT; g.ni=id.length; g.P=g.N=g.I=null;
    g.vb=gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER,g.vb); gl.bufferData(gl.ARRAY_BUFFER,d,gl.STATIC_DRAW); gl.bindVertexArray(null); g.ib=gl.createBuffer(); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,g.ib); gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,id,gl.STATIC_DRAW); }
  // moulded shapes: make every triangle face the way its normals point
  // every triangle must look outwards. A mould is wound the same way all over, so each connected piece votes once: a sharp rim, whose light leans down on one side, cannot turn its own triangles in
  function orient(g){ const P=g.P,N=g.N,I=g.I, n=P.length/4, up=new Int32Array(n), V=new Float64Array(n), find=x=>{ while(up[x]!==x) x=up[x]=up[up[x]]; return x; }; for(let i=0;i<n;i++) up[i]=i; for(let k=0;k<I.length;k+=3){ const a=find(I[k]); up[find(I[k+1])]=a; up[find(I[k+2])]=a; }
    for(let k=0;k<I.length;k+=3){ const a=I[k],b=I[k+1],c=I[k+2], ux=P[b*4]-P[a*4],uy=P[b*4+1]-P[a*4+1],uz=P[b*4+2]-P[a*4+2],vx=P[c*4]-P[a*4],vy=P[c*4+1]-P[a*4+1],vz=P[c*4+2]-P[a*4+2], nx=uy*vz-uz*vy, ny=uz*vx-ux*vz, nz=ux*vy-uy*vx; V[find(a)]+=nx*(N[a*3]+N[b*3]+N[c*3])+ny*(N[a*3+1]+N[b*3+1]+N[c*3+1])+nz*(N[a*3+2]+N[b*3+2]+N[c*3+2]); }
    for(let k=0;k<I.length;k+=3) if(V[find(I[k])]<0){ const b=I[k+1]; I[k+1]=I[k+2]; I[k+2]=b; } }
  // Everything in a tray travels to the card in one parcel: each shape has its own shelf in one long buffer, with room to grow
  let GEN=1; const FB4=FL*4;
  function send(tr){ const B=tr.b; let g=tr.g, any=0, big=!g||g.gen!==GEN; if(!g) g=tr.g={gen:0,buf:null,sh:[],a:null,cap:0};
    for(let k=0;k<B.length;k++){ const q=B[k], n=q?q.n:0, h=g.sh[k]; if(n){ any=1; if(!h||n>h.cap) big=true; } if(h) h.n=n; }
    if(!any) return; if(big){ let off=0; const old=g.gen===GEN; for(let k=0;k<B.length;k++){ const q=B[k], h=g.sh[k]; if(!q&&!h) continue; if(old&&h){ if(h.vao) gl.deleteVertexArray(h.vao); if(h.vlo) gl.deleteVertexArray(h.vlo); } const n=q?q.n:0, cap=Math.max(h?h.cap:0,n?(n*1.25+8&~3):0); g.sh[k]={off,cap,n,vao:null,vlo:null}; off+=cap; }
      if(old&&g.buf) gl.deleteBuffer(g.buf); g.buf=gl.createBuffer(); g.gen=GEN; if(off!==g.cap||!g.a){ g.cap=off; g.a=new Float32Array(off*FL); } gl.bindBuffer(gl.ARRAY_BUFFER,g.buf); gl.bufferData(gl.ARRAY_BUFFER,off*FB4,gl.DYNAMIC_DRAW); }
    let a0=-1, a1=0; const go=()=>{ if(a0>=0) gl.bufferSubData(gl.ARRAY_BUFFER,a0*FB4,g.a,a0*FL,(a1-a0)*FL); }; for(let k=0;k<B.length;k++){ const q=B[k]; if(q&&q.n&&!GEO[k].vb) meshBuf(GEO[k]); } gl.bindBuffer(gl.ARRAY_BUFFER,g.buf);
    for(let k=0;k<B.length;k++){ const q=B[k]; if(!q||!q.n) continue; const h=g.sh[k]; g.a.set(q.n*FL===q.a.length?q.a:q.a.subarray(0,q.n*FL),h.off*FL); if(a0>=0&&h.off-a1>40){ go(); a0=-1; } if(a0<0) a0=h.off; a1=h.off+q.n; } go(); }
  // in a new place the shelves are measured again
  const unshelve=tr=>{ const g=tr.g; if(g) for(const h of g.sh) if(h) h.cap=0; tr.b.forEach(q=>{ if(q&&q.a.length>FL*256) q.a=new Float32Array(FL*32); if(q) q.n=0; }); if(g&&g.gen===GEN){ for(const h of g.sh) if(h){ if(h.vao) gl.deleteVertexArray(h.vao); if(h.vlo) gl.deleteVertexArray(h.vlo); } if(g.buf) gl.deleteBuffer(g.buf); } tr.g=null; };
  // words and glows travel by themselves
  function store(tr,k,bin){ tr.q=tr.q||[]; let g=tr.q[k]; if(!g||g.gen!==GEN) g=tr.q[k]={b:gl.createBuffer(),cap:0,gen:GEN,vao:null}; gl.bindBuffer(gl.ARRAY_BUFFER,g.b); const n=bin.n*bin.f; if(n>g.cap){ g.cap=Math.max(n,256)*1.5|0; gl.bufferData(gl.ARRAY_BUFFER,g.cap*4,gl.DYNAMIC_DRAW); } gl.bufferSubData(gl.ARRAY_BUFFER,0,bin.a,0,n); g.n=bin.n; return g; }
  function attr(buf,fl,off){ gl.bindBuffer(gl.ARRAY_BUFFER,buf); for(let i=0;i<fl/4;i++){ gl.enableVertexAttribArray(2+i); gl.vertexAttribPointer(2+i,4,gl.FLOAT,false,fl*4,i*16+(off||0)); gl.vertexAttribDivisor(2+i,1); } }
  // in the map of moving shadows small shapes may be a little simpler: nobody can tell
  function vaoFor(g,h,geo,low){ const nm=low?'vlo':'vao'; if(h[nm]) return h[nm]; const v=h[nm]=gl.createVertexArray(); gl.bindVertexArray(v); gl.bindBuffer(gl.ARRAY_BUFFER,geo.vb); gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0,4,gl.FLOAT,false,28,0); gl.enableVertexAttribArray(1); gl.vertexAttribPointer(1,3,gl.FLOAT,false,28,16); attr(g.buf,FL,h.off*FB4); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,geo.ib); gl.bindVertexArray(null); return v; }
  function drawTray(tr,p,low){ const g=tr.g; if(!g||g.gen!==GEN) return; const L=p.u.uK, S=g.sh; for(let k=0;k<S.length;k++){ const h=S[k]; if(!h||!h.n) continue; const lo=low&&LOW[k]!=null&&LOW[k]!==k, geo=GEO[lo?LOW[k]:k]; if(lo&&!geo.vb) meshBuf(geo); if(p.c.uK!==geo.kind){ p.c.uK=geo.kind; gl.uniform1i(L,geo.kind); } gl.bindVertexArray((lo?h.vlo:h.vao)||vaoFor(g,h,geo,lo)); gl.drawElementsInstanced(gl.TRIANGLES,geo.ni,geo.it,0,h.n); stat.d++; stat.t+=geo.ni/3*h.n; if(stat.by) stat.by[geo.key]=(stat.by[geo.key]||0)+geo.ni/3*h.n; } gl.bindVertexArray(null); }
  const stat={d:0,t:0,i:0};
  function drawQuads(tr,nm,bin,fl,st){ if(!bin.n) return; let g=tr.q&&tr.q[nm]; if(!st||!g||g.gen!==GEN||tr['d'+nm]){ g=store(tr,nm,bin); tr['d'+nm]=0; } if(!g.vao){ const v=g.vao=gl.createVertexArray(); gl.bindVertexArray(v); gl.bindBuffer(gl.ARRAY_BUFFER,quad); gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0,4,gl.FLOAT,false,16,0); attr(g.b,fl); } gl.bindVertexArray(g.vao); gl.drawArraysInstanced(gl.TRIANGLE_STRIP,0,4,g.n); gl.bindVertexArray(null); }

  // ---------- the camera: the same slanted view as ever, now with a little perspective ----------
  const cam={T:[0,0,0],s:1,D:30,vw:1,vh:1,VP:new Float32Array(16),eye:[0,0,0],sx:0};
  const VX=CE*R2, UX=-SE*R2;
  function camera(cx,cy,s,vw,vh,D,sx){ const tx=(cx/HW+cy/HH)/2, ty=(cy/HH-cx/HW)/2; cam.T[0]=tx; cam.T[1]=ty; cam.T[2]=0; cam.s=s; cam.vw=vw; cam.vh=vh; cam.D=D||30; cam.sx=sx||0; fillVP(cam.VP,cam); cam.eye[0]=tx+VX*cam.D; cam.eye[1]=ty+VX*cam.D; cam.eye[2]=SE*cam.D; }
  function fillVP(M,C){ const D=C.D, kx=2*C.s*S3/C.vw*D, ky=2*C.s*S3/C.vh*D, n=Math.max(1.5,D-26), f=D+110, A=(f+n)/(f-n), Bq=-2*f*n/(f-n), T0=C.T; const r=[R2,-R2,0], u=[UX,UX,CE], v=[VX,VX,SE];
    const row=(a,k)=>[a[0]*k,a[1]*k,a[2]*k,-(a[0]*T0[0]+a[1]*T0[1]+a[2]*T0[2])*k]; const X=row(r,kx), Y=row(u,ky), Zd=[-v[0],-v[1],-v[2],D+v[0]*T0[0]+v[1]*T0[1]+v[2]*T0[2]]; const ox=2*(C.sx||0)/C.vw; for(let i=0;i<4;i++){ M[i*4]=X[i]+Zd[i]*ox; M[i*4+1]=Y[i]; M[i*4+2]=A*Zd[i]+(i===3?Bq:0); M[i*4+3]=Zd[i]; } }
  // world (tiles) -> screen (css px): [x, y, how big a tile is there compared with the middle of the picture]
  function project(x,y,z){ const T0=cam.T, X=x-T0[0], Y=y-T0[1], a=(X-Y)*R2, b=UX*(X+Y)+CE*z, d=VX*(X+Y)+SE*z, f=cam.D/Math.max(.5,cam.D-d), k=cam.s*S3*f; return [cam.vw/2+a*k,cam.vh/2-b*k,f]; }
  function unproject(sx,sy,z){ z=z||0; const k=cam.s*S3, A=(sx-cam.vw/2)/k, Bq=-(sy-cam.vh/2)/k, E=cam.eye, T0=cam.T, px=T0[0]+R2*A+UX*Bq, py=T0[1]-R2*A+UX*Bq, pz=CE*Bq, dx=px-E[0], dy=py-E[1], dz=pz-E[2]; if(dz>-1e-3) return [T0[0]+dx*4,T0[1]+dy*4]; const t=(z-E[2])/dz; return [E[0]+dx*t,E[1]+dy*t]; }

  // ---------- lights ----------
  const env={sun:[-.35,.72,1.05],sunC:[.90,.78,.58],sky:[.37,.43,.53],gnd:[.33,.27,.22],fogC:[.6,.8,.95],fog:[36,.012,.16,.7],foc:[30,4,.2],cloud:.0,wind:[1,0,.5,.9],bloom:.34,dof:1,vig:.35,tint:[1,1,1,0],lights:[]};
  const M0=new Float32Array(16), M1=new Float32Array(16), N0=new Float32Array(12), N1=new Float32Array(12), half=(N,M)=>{ for(let c=0;c<4;c++) for(let r=0;r<3;r++) N[c*3+r]=M[c*4+r]*.5+(c===3?.5:0); };
  function lightMat(M,C,hs,hz,snap){ const L=env.sun, l=Math.hypot(...L), z=[L[0]/l,L[1]/l,L[2]/l]; let x=[-z[1],z[0],0]; const lx=Math.hypot(...x)||1; x=[x[0]/lx,x[1]/lx,0]; const y=[z[1]*x[2]-z[2]*x[1],z[2]*x[0]-z[0]*x[2],z[0]*x[1]-z[1]*x[0]]; let cx=x[0]*C[0]+x[1]*C[1]+x[2]*C[2], cy=y[0]*C[0]+y[1]*C[1]+y[2]*C[2]; const cz=z[0]*C[0]+z[1]*C[1]+z[2]*C[2]; if(snap){ const q=2*hs/snap; cx=Math.round(cx/q)*q; cy=Math.round(cy/q)*q; }
    for(let i=0;i<3;i++){ M[i*4]=x[i]/hs; M[i*4+1]=y[i]/hs; M[i*4+2]=-z[i]/hz; M[i*4+3]=0; } M[12]=-cx/hs; M[13]=-cy/hs; M[14]=cz/hz; M[15]=1; }
  function setLight(p){ const e=env, L=e.sun, l=Math.hypot(L[0],L[1],L[2]), n=Math.min(10,e.lights.length), on=e.noShadow?0:1; u3(p,'uSun',L[0]/l,L[1]/l,L[2]/l); u3(p,'uSunC',e.sunC[0],e.sunC[1],e.sunC[2]); u3(p,'uSky',e.sky[0],e.sky[1],e.sky[2]); u3(p,'uGnd',e.gnd[0],e.gnd[1],e.gnd[2]); u3(p,'uEye',cam.eye[0],cam.eye[1],cam.eye[2]); u3(p,'uV',VX,VX,SE); u3(p,'uFogC',e.fogC[0],e.fogC[1],e.fogC[2]); u4(p,'uFog',e.fog[0],e.fog[1],e.fog[2],e.fog[3]); u4(p,'uFoc',e.foc[0],e.foc[1],e.foc[2],e.foc[3]||0); u4(p,'uCl',e.cloud,on,0,0); u1(p,'uTm',e.t||0);
    if(on){ uv(p,'uM0',N0,12); uv(p,'uM1',N1,12); u4(p,'uSh',shR0,1/shR0,shR1,1/shR1); }
    if(p.u.uLn){ ui(p,'uLn',n); if(n){ for(let i=0;i<n;i++){ const q=e.lights[i], j=i*4; LA0[j]=q[0]; LA0[j+1]=q[1]; LA0[j+2]=q[2]; LA0[j+3]=q[3]; LA1[j]=q[4]; LA1[j+1]=q[5]; LA1[j+2]=q[6]; LA1[j+3]=0; } uv(p,'uLp',LA0,4); uv(p,'uLc',LA1,4); } }
    setWind(p); bindT(0,sh0.t); bindT(1,sh1.t); bindT(2,detT); bindT(8,celT); }
  function setWind(p){ u4(p,'uWind',env.wind[0],env.wind[1],env.wind[2],env.wind[3]); u1(p,'uT',env.t||0); }
  function setCam(p,VP){ uv(p,'uVP',VP,16); u3(p,'uR',R2,-R2,0); u3(p,'uU',UX,UX,CE); u3(p,'uV',VX,VX,SE); }

  // ---------- the still part of a place: recorded once, sorted out by what the camera sees ----------
  const still=new Tray(), stGlass=new Tray(), seen=new Tray(), dyn=new Tray(), dynGlass=new Tray(), her=new Tray(); her.sp=dyn.sp; her.lb=dyn.lb; let sBB=null, sDirty=true, seenK=0, cK0=1e9, cK1=1e9, cKs=0, cKw=0, cKh=0, shDirty=true, scene=null;
  const grain=()=>Math.max(.42,Math.min(1.3,cam.s*S3*(H||cam.vh)/Math.max(1,cam.vh)/140)), coarse=()=>LKr>0&&(grain()<LKr*.76||grain()>LKr*1.32);
  function record(fn){ LK=LKr=grain(); still.clear(); stGlass.clear(); out=still; pen.reset(); fn(pen); out=dyn; pen.reset(); sDirty=true; shDirty=true; seenK=0;
    for(const q of still.b) if(q&&q.n>1){ const n=q.n, A=q.a, K=new Float32Array(n), ix=new Uint32Array(n); for(let i=0;i<n;i++){ const j=i*FL; K[i]=VX*(A[j+3]+A[j+7])+SE*A[j+11]; ix[i]=i; } ix.sort((a,b)=>K[b]-K[a]||a-b); const B=new Float32Array(n*FL); for(let i=0;i<n;i++) B.set(A.subarray(ix[i]*FL,ix[i]*FL+FL),i*FL); q.a=B; }
    // a ball around each piece, to know when it is out of the picture
    sBB=still.b.map((q,k)=>{ if(!q||!q.n) return null; const r=new Float32Array(q.n), g=GEO[k], R=g.kind===0?calcR(g):1; for(let i=0;i<q.n;i++){ const o=i*FL, A=q.a, s0=Math.sqrt(A[o]*A[o]+A[o+4]*A[o+4]+A[o+8]*A[o+8]), s1=Math.sqrt(A[o+1]*A[o+1]+A[o+5]*A[o+5]+A[o+9]*A[o+9]), s2=Math.sqrt(A[o+2]*A[o+2]+A[o+6]*A[o+6]+A[o+10]*A[o+10]), sc=s0>s1?(s0>s2?s0:s2):(s1>s2?s1:s2); r[i]=sc*(g.kind===0?R:g.kind===1?Math.sqrt(A[o+16]*A[o+16]+A[o+17]*A[o+17]+A[o+18]*A[o+18]):g.kind===2?A[o+16]+Math.max(A[o+17],A[o+18]):g.kind===3?A[o+18]+Math.max(A[o+16],A[o+17]):A[o+16]+A[o+17]); } return r; }); }
  function cull(){ const k0=cam.T[0]|0, k1=cam.T[1]|0, ks=(cam.s*16)|0; if(seenK&&k0===cK0&&k1===cK1&&ks===cKs&&cam.vw===cKw&&cam.vh===cKh) return; seenK=1; cK0=k0; cK1=k1; cKs=ks; cKw=cam.vw; cKh=cam.vh; seen.clear(); const T0=cam.T, D=cam.D, iD=1/D, kx=cam.vw*.5/(cam.s*S3), ky=cam.vh*.5/(cam.s*S3), mg=1.85;
    for(let k=0;k<still.b.length;k++){ const q=still.b[k]; if(!q||!q.n) continue; const o=seen.bin(k), A=q.a, R=sBB[k]; if(o.a.length<q.n*FL) o.a=new Float32Array(q.n*FL); let n=0; const B=o.a; for(let i=0;i<q.n;i++){ const j=i*FL, X=A[j+3]-T0[0], Y=A[j+7]-T0[1], z=A[j+11], r=R[i]+mg, a=(X-Y)*R2, b=UX*(X+Y)+CE*z, d=VX*(X+Y)+SE*z, w=(D-d)*iD; if(w<.05||Math.abs(a)-r>kx*w||Math.abs(b)-r>ky*w) continue; const t=n*FL; for(let e=0;e<24;e++) B[t+e]=A[j+e]; n++; } o.n=n; }
    send(seen); }
  // ---------- one frame ----------
  const hooks={bake:[],before:[],ground:[],sky:[],after:[]}; // drawn by the ground and sky modules
  function shadowPass(S,M,tr,extra,low){ gl.bindFramebuffer(gl.FRAMEBUFFER,S.f); gl.viewport(0,0,S.n,S.n); gl.depthMask(true); gl.clear(gl.DEPTH_BUFFER_BIT); gl.enable(gl.DEPTH_TEST); gl.enable(gl.CULL_FACE); gl.frontFace(gl.CCW); gl.cullFace(gl.BACK); gl.enable(gl.POLYGON_OFFSET_FILL); gl.polygonOffset(1.4,3); const p=use('shad'); if(p){ uv(p,'uVP',M,16); setWind(p); if(tr) drawTray(tr,p,low); if(extra) extra(p); } gl.disable(gl.POLYGON_OFFSET_FILL); }
  // a set on the little stage stands nearer to the lens: f is how much bigger that makes it
  const near=f=>{ LK=f?Math.max(.7,Math.min(3.4,cam.s*S3*f*(H||cam.vh)/Math.max(1,cam.vh)/140)):grain(); };
  function begin(){ LK=grain(); out=dyn; her.clear(); dyn.clear(); dynGlass.clear(); pen.reset(); return pen; }
  const ghost=fn=>{ const o=out; out=her; fn(pen); out=o; };
  const glass=fn=>{ const o=out; out=o===still?stGlass:dynGlass; fn(pen); out=o; };
  // has the sun moved since the still shadows were taken?
  const herShadow=p=>drawTray(her,p,1), sunAt=[0,0,0], turned=()=>{ const L=env.sun; if(L[0]===sunAt[0]&&L[1]===sunAt[1]&&L[2]===sunAt[2]) return false; sunAt[0]=L[0]; sunAt[1]=L[1]; sunAt[2]=L[2]; return true; };
  function frame(){ if(!ready||!FB.ms) return false; stat.d=stat.t=0;
    labels();
    gl.disable(gl.BLEND);
    if(sDirty){ send(still); send(stGlass); still.d900=still.d901=1; sDirty=false; }
    if(scene&&(turned()||shDirty)){ lightMat(M0,[scene.cx,scene.cy,0],scene.hs,scene.hs*1.6); half(N0,M0); shadowPass(sh0,M0,still,scene.shadow); shDirty=false; for(const f of hooks.bake) f(api,sh0.t,scene.hs); }
    cull(); send(dyn); send(her);
    { const zs=Math.min(14,Math.max(cam.vw,cam.vh)*.5/(cam.s*S3)*1.25+2); lightMat(M1,cam.T,zs,zs*1.7,shR1); half(N1,M1); shadowPass(sh1,M1,dyn,herShadow,1); }
    gl.bindFramebuffer(gl.FRAMEBUFFER,FB.ms.f); gl.viewport(0,0,W,H); gl.clearColor(0,0,0,1); gl.depthMask(true); gl.colorMask(true,true,true,true); gl.clearStencil(0); gl.stencilMask(255); gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT|gl.STENCIL_BUFFER_BIT); gl.enable(gl.DEPTH_TEST); gl.depthFunc(gl.LEQUAL); gl.enable(gl.CULL_FACE); gl.frontFace(gl.CW);
    // 1) opaque props & NPCs first (Early-Z saves heavy ground/sky shading behind them)
    const p=use('main'); if(p){ setCam(p,cam.VP); setLight(p); drawTray(seen,p); drawTray(dyn,p); }
    // 2) ground (land & cliffs)
    for(const f of hooks.before) f(api);
    // 3) Marina with stencil write (so ghost silhouette works identically behind props & cliffs)
    if(p&&anyIn(her)){ gl.enable(gl.CULL_FACE); gl.frontFace(gl.CW); gl.useProgram(p); gl.enable(gl.STENCIL_TEST); gl.stencilFunc(gl.ALWAYS,1,255); gl.stencilOp(gl.KEEP,gl.KEEP,gl.REPLACE); drawTray(her,p); gl.disable(gl.STENCIL_TEST); }
    // 4) water & 5) sky (Early-Z rejects 60-80% of sky pixels behind islands)
    gl.disable(gl.CULL_FACE); for(const f of hooks.ground) f(api); for(const f of hooks.sky) f(api); gl.disable(gl.CULL_FACE); // (whoever drew last: the lens draws flat triangles that must never be culled)
    // things you see through, words, glows: over the picture, without touching its focus
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE,gl.ONE_MINUS_SRC_ALPHA); gl.depthMask(false); gl.colorMask(true,true,true,false);
    if(anyIn(her)&&!env.noGhost){ const q=use('ghost'); if(q){ gl.enable(gl.CULL_FACE); gl.enable(gl.STENCIL_TEST); gl.stencilFunc(gl.EQUAL,0,255); gl.stencilOp(gl.KEEP,gl.KEEP,gl.INCR); gl.depthFunc(gl.GREATER); setCam(q,cam.VP); u4(q,'uTint',1,.93,.86,.44); setWind(q); drawTray(her,q); gl.depthFunc(gl.LEQUAL); gl.disable(gl.STENCIL_TEST); gl.disable(gl.CULL_FACE); } }
    const lp=(still.lb.n||dyn.lb.n)&&use('lab'); if(lp){ setCam(lp,cam.VP); setLight(lp); bindT(3,labT); drawQuads(still,900,still.lb,FL,true); drawQuads(dyn,900,dyn.lb,FL,false); }
    for(const f of hooks.after) f(api);
    send(dynGlass); if(anyIn(stGlass)||anyIn(dynGlass)){ const gp=use('glass'); if(gp){ gl.enable(gl.CULL_FACE); setCam(gp,cam.VP); setLight(gp); drawTray(stGlass,gp); drawTray(dynGlass,gp); gl.disable(gl.CULL_FACE); } }
    const sp=use('spr'); if(sp){ setCam(sp,cam.VP); drawQuads(still,901,still.sp,16,true); drawQuads(dyn,901,dyn.sp,16,false); }
    gl.colorMask(true,true,true,true); gl.depthMask(true); gl.disable(gl.BLEND); gl.disable(gl.DEPTH_TEST); gl.disable(gl.CULL_FACE); gl.disable(gl.STENCIL_TEST);
    gl.bindFramebuffer(gl.READ_FRAMEBUFFER,FB.ms.f); gl.bindFramebuffer(gl.DRAW_FRAMEBUFFER,FB.full.f); gl.blitFramebuffer(0,0,W,H,0,0,W,H,gl.COLOR_BUFFER_BIT,gl.NEAREST);
    if(gl.invalidateFramebuffer) gl.invalidateFramebuffer(gl.READ_FRAMEBUFFER,[gl.COLOR_ATTACHMENT0,gl.DEPTH_STENCIL_ATTACHMENT]);
    post(); return true; }
  const anyIn=t=>t.b.some(q=>q&&q.n);
  function pass(key,dst,t,x,y,z,fn){ const p=use(key); if(!p) return; gl.bindFramebuffer(gl.FRAMEBUFFER,dst?dst.f:null); gl.viewport(0,0,dst?dst.w:gl.drawingBufferWidth,dst?dst.h:gl.drawingBufferHeight); bindT(9,t); u4(p,'uPx',x||0,y||0,z||0,0); if(fn) fn(p); gl.drawArrays(gl.TRIANGLES,0,3); }
  // The picture is halved, then brought down to about 280 lines whatever its size, and softened there with small steps (a big step leaves ghosts of thin things).
  // So the lens costs next to nothing and looks the same at any resolution. The brightest of what is left is halved once more to make the glow
  function post(){ const F=FB, q=F.q1, e=F.e1, soft=(a,b)=>{ pass('blur',b,a.t,1/a.w,0); pass('blur',a,b.t,0,1/a.h); }; pass('down',F.h1,F.full.t,1/W,1/H); pass('down',q,F.h1.t,.5/q.w,.5/q.h); soft(q,F.q2); soft(q,F.q2); if(FANCY) soft(q,F.q2);
    pass('down',e,q.t,1/q.w,1/q.h,.8); soft(e,F.e2); soft(e,F.e2);
    const up=gl.drawingBufferWidth/W; pass('comp',null,F.full.t,1/W,1/H,up>1.2?Math.min(.3,(up-1)*.42):0,lens); }
  const lens=p=>{ const e=env; bindT(10,FB.q1.t); bindT(11,FB.e1.t); u4(p,'uK2',e.dof,e.bloom,e.vig,cam.vw>cam.vh?.8:.88); u4(p,'uTint',e.tint[0],e.tint[1],e.tint[2],e.tint[3]); };

  // ---------- little portraits and icons: the same moulds, photographed apart ----------
  let SN={}; const snTray=new Tray(), snGlass=new Tray();
  // fn(pen) draws around the origin; o: {s: px per tile, x,y: where the origin goes (px), rot, bg, el}
  function snap(ctx,dx,dy,dw,dh,fn,o){ if(!ready||window.__norender) return false; o=o||{}; const d=o.dpr||2, w=Math.max(8,Math.round(dw*d)), h=Math.max(8,Math.round(dh*d)), k=w+'x'+h; let S=SN[k]; if(!S){ if(Object.keys(SN).length>5){ for(const q in SN){ freeT(SN[q].m); freeT(SN[q].t); } SN={}; } S=SN[k]={m:msaa(w,h,pickSamples(4,0)),t:target(w,h)}; }
    const o0=out, g0=dynGlass.b, lk=LK; LK=Math.max(.7,Math.min(4,(o.s||60)*d/105)); out=snTray; snTray.clear(); snGlass.clear(); pen.reset(); if(o.rot) pen.rz(o.rot); const G2=[]; fn(pen,f=>{ const q=out; out=snGlass; f(pen); out=q; }); out=o0; LK=lk; pen.reset(); send(snTray); send(snGlass);
    labels();
    // its own camera: straight ahead at the height of the eyes, or slanted like the game
    const se=o.el==null?.3:o.el, ce=Math.sqrt(1-se*se), D=o.D||9, s=(o.s||60)*d, C={T:[0,0,0]}, V=new Float32Array(16), v=[ce*R2,ce*R2,se], u=[-se*R2,-se*R2,ce], r=[R2,-R2,0], n=D-4, f=D+6, A=(f+n)/(f-n), Bq=-2*f*n/(f-n), ox=((o.x==null?dw/2:o.x)*d)/w*2-1, oy=1-((o.y==null?dh/2:o.y)*d)/h*2, kx=2*s/w*D, ky=2*s/h*D;
    const Zd=[-v[0],-v[1],-v[2],D]; for(let i=0;i<4;i++){ V[i*4]=(i<3?r[i]*kx:0)+Zd[i]*ox; V[i*4+1]=(i<3?u[i]*ky:0)+Zd[i]*oy; V[i*4+2]=A*Zd[i]+(i===3?Bq:0); V[i*4+3]=Zd[i]; }
    const E0=cam.eye.slice(), en={}; for(const q of ['sun','sunC','sky','gnd','fog','lights','noShadow','cloud','foc']) en[q]=env[q]; cam.eye[0]=v[0]*D; cam.eye[1]=v[1]*D; cam.eye[2]=v[2]*D; Object.assign(env,{sun:[-.2,.75,.95],sunC:[.86,.78,.64],sky:[.42,.46,.54],gnd:[.32,.27,.26],fog:[99,0,0,.82],lights:[],noShadow:true,cloud:0,foc:[9,99,0]},o.env||{});
    gl.bindFramebuffer(gl.FRAMEBUFFER,S.m.f); gl.viewport(0,0,w,h); gl.clearColor(0,0,0,0); gl.depthMask(true); gl.colorMask(true,true,true,true); gl.disable(gl.BLEND); gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT); gl.enable(gl.DEPTH_TEST); gl.depthFunc(gl.LEQUAL); gl.enable(gl.CULL_FACE); gl.frontFace(gl.CW); const p=use('snap'); if(p){ uv(p,'uVP',V,16); setLight(p); drawTray(snTray,p); } gl.disable(gl.CULL_FACE);
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE,gl.ONE_MINUS_SRC_ALPHA); gl.depthMask(false); if(snTray.lb.n){ const lp=use('lab'); if(lp){ uv(lp,'uVP',V,16); setLight(lp); bindT(3,labT); drawQuads(snTray,900,snTray.lb,FL); } }
    if(anyIn(snGlass)){ const gp=use('glass'); if(gp){ gl.enable(gl.CULL_FACE); uv(gp,'uVP',V,16); setLight(gp); drawTray(snGlass,gp); gl.disable(gl.CULL_FACE); } }
    if(snTray.sp.n){ const sp=use('spr'); if(sp){ uv(sp,'uVP',V,16); u3(sp,'uR',r[0],r[1],0); u3(sp,'uU',u[0],u[1],u[2]); drawQuads(snTray,901,snTray.sp,16); } }
    gl.depthMask(true); gl.disable(gl.BLEND); gl.disable(gl.DEPTH_TEST); Object.assign(env,en); cam.eye[0]=E0[0]; cam.eye[1]=E0[1]; cam.eye[2]=E0[2];
    gl.bindFramebuffer(gl.READ_FRAMEBUFFER,S.m.f); gl.bindFramebuffer(gl.DRAW_FRAMEBUFFER,S.t.f); gl.blitFramebuffer(0,0,w,h,0,0,w,h,gl.COLOR_BUFFER_BIT,gl.NEAREST); if(gl.invalidateFramebuffer) gl.invalidateFramebuffer(gl.READ_FRAMEBUFFER,[gl.COLOR_ATTACHMENT0,gl.DEPTH_ATTACHMENT]);
    if(cv.width<w||cv.height<h){ cv.width=Math.max(cv.width,w); cv.height=Math.max(cv.height,h); }
    const cw=cv.width, ch=cv.height, q=use('copy'); gl.bindFramebuffer(gl.FRAMEBUFFER,null); gl.viewport(0,0,w,h); gl.enable(gl.SCISSOR_TEST); gl.scissor(0,0,w,h); gl.clearColor(0,0,0,0); gl.clear(gl.COLOR_BUFFER_BIT); bindT(9,S.t.t); gl.drawArrays(gl.TRIANGLES,0,3); gl.disable(gl.SCISSOR_TEST);
    ctx.drawImage(cv,0,ch-h,w,h,dx,dy,dw,dh); return true; }
  EXTRA.push({key:'snap',vs:VMAIN,fs:FMAIN.replace("cocAt(vW,zd)); if(vM.w<.995) o.a=vM.w;","1.);")});

  const api={init,coarse,tr:t=>t,relabel(){ LA.m.clear(); LA.x=LA.y=2; LA.rh=0; if(LA.c) LA.c.clearRect(0,0,LA.S,LA.S); soil(0,0,LA.S,LA.S); sDirty=true; },raw:null,textW:(t,h,o)=>{ const L=label(t,o); return h*L.w/L.h; },size,camera,project,unproject,cam,env,pen,begin,near,ghost,glass,record,frame,snap,lathe,puff,blob,mesh:(key,a,b,f)=>add(key,0,grid(a,b,f)),weld,faces,geoId:k=>KEY[k],hooks,EXTRA,HEAD,FHEAD,LIGHT,SUNP,MOB,use,setLight,setCam,tex,onRestore,stat,col,sup,
    get gl(){ return gl; }, get ready(){ return ready; }, get det(){ return detT; }, setScene(s){ if(scene&&s.key!==scene.key){ unshelve(seen); unshelve(dyn); unshelve(her); } scene=s; shDirty=true; sDirty=true; seenK=0; }, touch(){ shDirty=true; seenK=0; }, get M0(){ return M0; }, get N0(){ return N0; }, get W(){ return W; }, get H(){ return H; }, bindT,u1,ui,u2,u3,u4,uv,freeT};
  api.raw=(key,P,N,I)=>add(key,0,{P:new Float32Array(P),N:new Float32Array(N),I:new (P.length>262140?Uint32Array:Uint16Array)(I)}); api.ball=(key,a,b)=>add(key,0,grid(a,b,(u,v)=>{ const f=u*TAU, l=(v-.5)*Math.PI, x=Math.cos(l)*Math.cos(f), y=Math.cos(l)*Math.sin(f), z=Math.sin(l); return [x,y,z,0,x,y,z]; }));
  return api;
})();
