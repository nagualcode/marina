// ===== R3 — a little 3D engine for toy dioramas (WebGL2, no libraries) =====
// Everything in the world is made of a few soft shapes (balls, capsules, rounded boxes, cones, rings and some moulded ones),
// drawn by the thousand with instancing, in a rubbery plastic with a clear coat. One sun with soft shadows, a few lamps,
// a miniature lens (near and far go out of focus) and a gentle bloom.
// Units: one tile = 1. The game counts heights in its own unit; ZK turns them into tiles.
const S3=HW*Math.SQRT2, SE=HH/HW, CE=Math.sqrt(1-SE*SE), ZK=ZH/(S3*CE);
const R3=(()=>{
  const MOB=TV||/iPhone|iPad|iPod|Android/i.test(navigator.userAgent)||(navigator.maxTouchPoints>1&&Math.min(screen.width,screen.height)<=900);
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
  // a ball cut like a football: twenty faces, each edge in f parts. Even triangles, so that few of them already give a clean rim
  const GR=(1+Math.sqrt(5))/2, ICO=[[[-1,GR,0],[1,GR,0],[-1,-GR,0],[1,-GR,0],[0,-1,GR],[0,1,GR],[0,-1,-GR],[0,1,-GR],[GR,0,-1],[GR,0,1],[-GR,0,-1],[-GR,0,1]],[0,11,5,0,5,1,0,1,7,0,7,10,0,10,11,1,5,9,5,11,4,11,10,2,10,7,6,7,1,8,3,9,4,3,4,2,3,2,6,3,6,8,3,8,9,4,9,5,2,4,11,6,2,10,8,6,7,9,8,1]], OCT=[[[1,0,0],[-1,0,0],[0,1,0],[0,-1,0],[0,0,1],[0,0,-1]],[0,2,4,2,1,4,1,3,4,3,0,4,2,0,5,1,2,5,3,1,5,0,3,5]];
  const geode=(f,at,base)=>()=>{ const [V,F]=base||ICO, P=[],N=[],I=[], seen=new Map();
    const put=(x,y,z)=>{ const l=Math.hypot(x,y,z), k=Math.round(x/l*4e4)+','+Math.round(y/l*4e4)+','+Math.round(z/l*4e4); let i=seen.get(k); if(i==null){ i=P.length/4; seen.set(k,i); const q=at(x/l,y/l,z/l); P.push(q[0],q[1],q[2],q[3]); N.push(q[4],q[5],q[6]); } return i; };
    for(let t=0;t<F.length;t+=3){ const a=V[F[t]], b=V[F[t+1]], c=V[F[t+2]], R=[]; for(let j=0;j<=f;j++){ const r=[]; for(let i=0;i<=f-j;i++){ const u=(f-i-j)/f, v=i/f, w=j/f; r.push(put(a[0]*u+b[0]*v+c[0]*w,a[1]*u+b[1]*v+c[1]*w,a[2]*u+b[2]*v+c[2]*w)); } R.push(r); } for(let j=0;j<f;j++) for(let i=0;i<f-j;i++){ I.push(R[j][i],R[j][i+1],R[j+1][i]); if(i<f-j-1) I.push(R[j][i+1],R[j+1][i+1],R[j+1][i]); } } return {P,N,I}; };
  // the steps of each family go by the pixels a shape covers: the rim never strays from the true one by more than about half a pixel.
  // Each step takes exactly as much room as the globe of slices everything was drawn for ([a,b]: how many slices, how many rows): an eye that comes out of a head by a hair must go on coming out of it by a hair
  const room3=g=>{ const P=g.P, I=g.I; let v=0; for(let i=0;i<I.length;i+=3){ const a=I[i]*4, b=I[i+1]*4, c=I[i+2]*4; v+=P[a]*(P[b+1]*P[c+2]-P[b+2]*P[c+1])-P[a+1]*(P[b]*P[c+2]-P[b+2]*P[c])+P[a+2]*(P[b]*P[c+1]-P[b+1]*P[c]); } return Math.abs(v); };
  const as=(f,at,[a,b],base)=>()=>{ const g=geode(f,at,base)(), P=g.P, s=Math.cbrt(room3(grid(a,b,(u,v)=>{ const f=u*TAU, l=(v-.5)*Math.PI, x=Math.cos(l)*Math.cos(f), y=Math.cos(l)*Math.sin(f), z=Math.sin(l); return at(x,y,z); })())/room3(g)); for(let i=0;i<P.length;i+=4){ P[i]*=s; P[i+1]*=s; P[i+2]*=s; } return g; }, BALL=(x,y,z)=>[x,y,z,0,x,y,z];
  // (the same for what is round only one way: a side of n faces that takes the room of one of m)
  const wide=(n,m)=>Math.sqrt(m*Math.sin(2*Math.PI/m)/(n*Math.sin(2*Math.PI/n)));
  const SPH=[[2,8,5],[2,8,5],[2,12,8],[3,12,8],[4,18,12],[6,30,18],[9,44,26],[13,80,46]].map(([f,a,b],k)=>add('sph'+k,0,as(f,BALL,[a,b],k?ICO:OCT)))[0];
  const CAP=[[5,1,6],[6,2,6],[10,3,10],[16,5,16],[22,6,22],[40,10,40]].map(([a,b,m],k)=>add('cap'+k,2,grid(a,2*b+1,(u,v,i,j)=>{ const e=j>b?1:0, t=(e?j-b-1:j)/b, f=u*TAU, w=wide(a,m); return [e,t,0,0,Math.cos(f)*w,Math.sin(f)*w,0]; })))[0];
  const CYL=[[6,1,8],[8,1,8],[14,2,14],[22,2,22],[32,3,32],[72,3,72]].map(([a,b,m],k)=>add('cyl'+k,3,grid(a,2*b+3,(u,v,i,j)=>{ const n=2*b+3, f=u*TAU, w=wide(a,m); let e,t,c; if(j===0){ e=0; t=0; c=0; } else if(j===n){ e=1; t=1; c=0; } else { const q=j-1; e=q>b?1:0; t=(e?q-b-1:q)/b; c=1; } return [e,t,c,0,Math.cos(f)*w,Math.sin(f)*w,0]; })))[0];
  const BOX=[1,2,3].map((m,k)=>add('box'+k,1,()=>{ const P=[],N=[],I=[]; const ax=[[0,1,2],[1,2,0],[2,0,1]]; for(const [a,b,c] of ax) for(const s of PM){ const o=P.length/4, n=2*(m+1); const ang=[]; for(let i=0;i<=m;i++) ang.push([-1,-Math.PI/4*(1-i/m)]); for(let i=0;i<=m;i++) ang.push([1,Math.PI/4*i/m]);
      for(let j=0;j<n;j++) for(let i=0;i<n;i++){ const A=ang[s>0?i:n-1-i], Bq=ang[j], d=[0,0,0], g=[0,0,0]; d[a]=Math.tan(A[1]); d[b]=Math.tan(Bq[1]); d[c]=s; const l=Math.sqrt(d[0]*d[0]+d[1]*d[1]+d[2]*d[2]); g[a]=A[0]; g[b]=Bq[0]; g[c]=s; P.push(g[0],g[1],g[2],0); N.push(d[0]/l,d[1]/l,d[2]/l); }
      for(let j=0;j<n-1;j++) for(let i=0;i<n-1;i++){ const p=o+j*n+i; I.push(p,p+1,p+n+1,p,p+n+1,p+n); } } return {P,N,I}; }))[0];
  // a box whose edges are cut once: when the rounding is a pixel or two wide, the light alone makes it round
  const CHA=add('cham',1,()=>{ const P=[],N=[],I=[], at=(x,y,z,a)=>((x>0?1:0)+(y>0?2:0)+(z>0?4:0))*3+a; for(const z of PM) for(const y of PM) for(const x of PM) for(let a=0;a<3;a++){ P.push(x,y,z,0); N.push(a===0?x:0,a===1?y:0,a===2?z:0); }
    const tri=(a,b,c)=>{ const m=e=>N[a*3+e]+N[b*3+e]+N[c*3+e], q=v=>[P[v*4]+N[v*3]*.5,P[v*4+1]+N[v*3+1]*.5,P[v*4+2]+N[v*3+2]*.5], A=q(a), B=q(b), C=q(c), u=[B[0]-A[0],B[1]-A[1],B[2]-A[2]], v=[C[0]-A[0],C[1]-A[1],C[2]-A[2]], d=(u[1]*v[2]-u[2]*v[1])*m(0)+(u[2]*v[0]-u[0]*v[2])*m(1)+(u[0]*v[1]-u[1]*v[0])*m(2); d>0?I.push(a,b,c):I.push(a,c,b); }, quad=(a,b,c,d)=>{ tri(a,b,c); tri(a,c,d); };
    for(const s of PM){ quad(at(s,-1,-1,0),at(s,1,-1,0),at(s,1,1,0),at(s,-1,1,0)); quad(at(-1,s,-1,1),at(1,s,-1,1),at(1,s,1,1),at(-1,s,1,1)); quad(at(-1,-1,s,2),at(1,-1,s,2),at(1,1,s,2),at(-1,1,s,2)); }
    for(const s of PM) for(const t of PM){ quad(at(-1,s,t,1),at(1,s,t,1),at(1,s,t,2),at(-1,s,t,2)); quad(at(s,-1,t,0),at(s,1,t,0),at(s,1,t,2),at(s,-1,t,2)); quad(at(s,t,-1,0),at(s,t,1,0),at(s,t,1,1),at(s,t,-1,1)); for(const u of PM) tri(at(u,s,t,0),at(u,s,t,1),at(u,s,t,2)); } return {P,N,I}; });
  // a plain cube: for whatever is too small or too far away for its edges to be seen (kind 5: it fills the whole box, whatever the rounding)
  const CUBE=add('cube',5,()=>{ const P=[],N=[],I=[]; for(const [a,b,c] of [[0,1,2],[1,2,0],[2,0,1]]) for(const s of PM){ const o=P.length/4; for(const [u,v] of [[-1,-1],[1,-1],[1,1],[-1,1]]){ const g=[0,0,0], n=[0,0,0]; g[a]=u*s; g[b]=v; g[c]=s; n[c]=s; P.push(...g,0); N.push(...n); } I.push(o,o+1,o+2,o,o+2,o+3); } return {P,N,I}; });
  const TOR=[[12,5],[20,7],[40,10],[72,12],[12,4],[20,5],[40,5],[72,6]].map(([a,b],k)=>add('tor'+k,4,grid(a,b,(u,v)=>[u,v*TAU,k<4?1:wide(b,[5,7,10,12][k-4]),0,0,0,1])))[0]; // (the last four only throw shadows)
  // the versions of a mould: [up to this scale, shape, up to this scale, shape, ..., shape]. flat: only the size of its outline counts, not its height
  const VAR=[]; const vary=(id,L,flat)=>{ const q=[]; for(const [px,R,k] of L) q.push(px===Infinity?px:px/(140*R),k); q.flat=flat?1:0; VAR[id]=q; };
  // moulded shapes: a profile turned on a wheel, a flat outline puffed up like a cushion, or triangles given by hand
  function lathe(key,prof,seg,col2){ seg=seg||24; if(prof[0][1]>prof[prof.length-1][1]) prof=prof.slice().reverse(); // always from the bottom up, so that it faces outwards
    const n=prof.length, nr=[]; for(let i=0;i<n;i++){ const a=prof[Math.max(0,i-1)], b=prof[Math.min(n-1,i+1)]; let dx=b[1]-a[1], dz=-(b[0]-a[0]); const l=Math.hypot(dx,dz)||1; nr.push([dx/l,dz/l]); }
    const at=(u,v,i,j)=>{ const f=u*TAU, c=Math.cos(f), s=Math.sin(f), p=prof[j], q=nr[j]; return [p[0]*c,p[0]*s,p[1],col2?col2(j/(n-1),u):0,q[0]*c,q[0]*s,q[1]]; }, id=add(key,0,grid(seg,n-1,at)); if(seg>12){ const R=Math.max(...prof.map(p=>Math.abs(p[0]))), less=m=>{ const w=wide(m,seg); return grid(m,n-1,(u,v,i,j)=>{ const q=at(u,v,i,j); q[0]*=w; q[1]*=w; return q; }); }, t=add(key+'--',0,less(10)), l=seg>18?add(key+'-',0,less(16)):id, fine=add(key+'+',0,grid(72,n-1,at)); vary(id,[[10,R,t],[31,R,l],[84,R,id],[Infinity,1,fine]],1); LOW[l]=t; if(l!==id) LOW[id]=l; LOW[fine]=id; } return id; }
  // every other point of an outline, spread a little so that it covers as much as before
  const sparse=L=>{ const q=L.filter((_,i)=>!(i&1)), ar=P=>{ let s=0; for(let i=0;i<P.length;i++){ const a=P[i], b=P[(i+1)%P.length]; s+=a[0]*b[1]-b[0]*a[1]; } return Math.abs(s); }, k=Math.sqrt(ar(L)/ar(q)), x=q.reduce((s,p)=>s+p[0],0)/q.length, y=q.reduce((s,p)=>s+p[1],0)/q.length; return q.map(p=>[x+(p[0]-x)*k,y+(p[1]-y)*k]); };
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
    if(!o.sub){ const R=Math.max(...pts.map(p=>Math.hypot(p[0],p[1]))), f=o.fine?puff(key+'+',o.fine,h,bev,(seg||3)+2,Object.assign({},o,{fine:null,sub:1})):id, l=puff(key+'-',o.fine||pts.length>27?sparse(pts):pts,h,bev,1,Object.assign({},o,{fine:null,sub:1})); vary(id,[[12,R,l],[84,R,id],[Infinity,1,f]],1); LOW[id]=l; if(f!==id) LOW[f]=id; } return id; }
  // the same shapes, simpler, for the pass that only draws shadows
  const LOW=[]; [0,0,0,2,3,4,5,6].forEach((l,k)=>{ LOW[SPH+k]=SPH+l; }); [0,0,1,3,3,4].forEach((l,k)=>{ LOW[CAP+k]=CAP+l; }); [0,0,1,2,3,4].forEach((l,k)=>{ LOW[CYL+k]=CYL+l; }); [4,4,5,6,4,4,5,6].forEach((l,k)=>{ LOW[TOR+k]=TOR+l; }); LOW[BOX+1]=LOW[BOX+2]=BOX; // (never more than half a point of the map away)
  const FIRM=[]; FIRM[CHA]=BOX; // (and for the shadows of what never moves, which are drawn only once: every edge round)
  // several ellipsoids [x,y,z, a,b,c] melted into one skin, seen from the middle: k is how softly the light runs over the seams, kp how much the skin itself fills them. Three finenesses, picked like the balls'
  function blob(key,L,k,kp){ const reach=(x,y,z,k)=>{ let m=0; for(const [a,b,c,p,q,r] of L){ const A=x*x/(p*p)+y*y/(q*q)+z*z/(r*r), B=x*a/(p*p)+y*b/(q*q)+z*c/(r*r), C=a*a/(p*p)+b*b/(q*q)+c*c/(r*r)-1, D=B*B-A*C; if(D<0) continue; const t=(B+Math.sqrt(D))/A; if(t<=0) continue; const h=Math.max(k-Math.abs(m-t),0)/k; m=Math.max(m,t)+h*h*k*.25; } return m; };
    const at=(x,y,z,k)=>{ const l=Math.hypot(x,y,z), r=reach(x/l,y/l,z/l,k); return [x/l*r,y/l*r,z/l*r]; };
    const ids=[[3,16,10],[4,16,10],[6,28,18],[10,44,28]].map(([f,a,b],i)=>add(key+(i||''),0,as(f,(x,y,z)=>{ const P=at(x,y,z,kp||k), p=at(x,y,z,k), o=Math.abs(z)<.9, l=o?Math.hypot(x,y):Math.hypot(y,z), s=o?[-y/l,x/l,0]:[0,-z/l,y/l], t=[y*s[2]-z*s[1],z*s[0]-x*s[2],x*s[1]-y*s[0]], e=.012, q=at(x+s[0]*e,y+s[1]*e,z+s[2]*e,k), w=at(x+t[0]*e,y+t[1]*e,z+t[2]*e,k), c=[q[0]-p[0],q[1]-p[1],q[2]-p[2]], d=[w[0]-p[0],w[1]-p[1],w[2]-p[2]], n=[c[1]*d[2]-c[2]*d[1],c[2]*d[0]-c[0]*d[2],c[0]*d[1]-c[1]*d[0]], g=Math.hypot(...n)||1; return [P[0],P[1],P[2],0,n[0]/g,n[1]/g,n[2]/g]; },[a,b])));
    const R=Math.max(...L.map(q=>Math.hypot(q[0],q[1],q[2])+Math.max(q[3],q[4],q[5]))); vary(ids[0],[[13,R,ids[0]],[30.8*R,R,ids[1]],[84*R,R,ids[2]],[Infinity,1,ids[3]]]); LOW[ids[1]]=LOW[ids[2]]=ids[0]; LOW[ids[3]]=ids[1]; return ids[0]; }
  // join several shapes into one mould; each part may use the second colour
  function weld(key,parts){ return add(key,0,()=>{ const P=[],N=[],I=[]; for(const q of parts){ const g=raw(GEO[KEY[q.g]]), o=P.length/4, m=q.m||(p=>p), a=q.s||[1,1,1], t=q.t||[0,0,0], rz=q.rz||0, ry=q.ry||0, rx=q.rx||0, cz=Math.cos(rz), sz=Math.sin(rz), cy=Math.cos(ry), sy=Math.sin(ry), cx=Math.cos(rx), sx=Math.sin(rx);
      const rot=v=>{ let [x,y,z]=v; let y1=y*cx-z*sx, z1=y*sx+z*cx; y=y1; z=z1; let x1=x*cy+z*sy; z1=-x*sy+z*cy; x=x1; z=z1; return [x*cz-y*sz,x*sz+y*cz,z]; };
      for(let i=0;i<g.P.length/4;i++){ const p=m(rot([g.P[i*4]*a[0],g.P[i*4+1]*a[1],g.P[i*4+2]*a[2]])), n0=rot([g.N[i*3]/a[0],g.N[i*3+1]/a[1],g.N[i*3+2]/a[2]]); let l=Math.hypot(...n0)||1; if(q.up){ for(let e=0;e<3;e++) n0[e]=n0[e]/l*(1-q.up)+(e===2?q.up:0); l=Math.hypot(...n0)||1; } P.push(p[0]+t[0],p[1]+t[1],p[2]+t[2],q.w||0); N.push(n0[0]/l,n0[1]/l,n0[2]/l); } for(const k of g.I) I.push(o+k); } return {P,N,I}; }); }
  // flat triangles with their own normals (roofs, sails, cloth): list of faces, each a list of 3D points
  function faces(key,L,w){ return add(key,0,()=>{ const P=[],N=[],I=[]; L.forEach((f,fi)=>{ const a=f[0], b=f[1], c=f[2], u=[b[0]-a[0],b[1]-a[1],b[2]-a[2]], v=[c[0]-a[0],c[1]-a[1],c[2]-a[2]], n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]], l=Math.hypot(...n)||1, o=P.length/4; for(const q of f){ P.push(q[0],q[1],q[2],w?w[fi]:0); N.push(n[0]/l,n[1]/l,n[2]/l); } for(let k=1;k<f.length-1;k++) I.push(o,o+k,o+k+1); }); return {P,N,I}; }); }

  // ---------- the pen: draws shapes into a tray ----------
  class Bin{ constructor(fl){ this.f=fl||FL; this.a=new Float32Array(this.f*32); this.n=0; } push(){ const i=this.n*this.f; if(i+this.f>this.a.length){ const b=new Float32Array(this.a.length*2); b.set(this.a); this.a=b; } this.n++; return i; } }
  class Tray{ constructor(){ this.b=[]; this.u=[]; this.sp=new Bin(16); this.lb=new Bin(FL); this.gs=new Bin(FL); } clear(){ for(const k of this.u) this.b[k].n=0; this.sp.n=0; this.lb.n=0; } bin(k){ return this.b[k]||this.more(k); } more(k){ this.u.push(k); this.u.sort((a,b)=>a-b); return this.b[k]=new Bin(); } } // (u: the shelves ever used, in order)
  let out=new Tray();
  const T=new Float64Array(12), STK=new Float64Array(12*96), ST2=new Float64Array(96); let dp=0, pat=0, skin=0, lodB=0, LK=1, LKr=0;
  // what the pen carries besides where it is, in one row of numbers (a plain variable makes a new number-object every time it is written, thousands a second): red, green, blue, light of its own, gloss, sway, how solid, how big
  const Q=new Float64Array([1,1,1,0,.5,0,1,1]);
  const idt=()=>{ T.fill(0); T[0]=T[5]=T[10]=1; Q[7]=1; }; idt();
  // how fine a shape is cut follows how many pixels it covers (140 to a tile is what the steps were tuned for)
  // (step 0 is for what is hardly bigger than a dot; lod(-1) asks for something a little coarser)
  const lod=(r,dot)=>{ const q=r*Q[7]*LK; let k=q<.05?1:q<.15?2:q<.55?3:q<1.05?4:5; k+=lodB; if(k<2) return q<(lodB<0?dot*1.4:dot)?0:1; return k>5?5:k; }, FINE=[.13,.216,.36,.6,1,1.7,2.8];
  const ball=m=>{ const q=m*Q[7]*LK*140*FINE[lodB<-4?0:lodB>2?6:lodB+4]; return SPH+(q<2.2?0:q<7?1:q<11?2:q<21?3:q<42?4:q<100?5:q<168?6:7); }; // (eyes are balls of three to six points: they get their own step, round enough to be eyes)
  function put(k,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,m10,m11,a,b,c,d){ const q=out.bin(k*3+skin), i=q.push(), A=q.a; A[i]=m0; A[i+1]=m1; A[i+2]=m2; A[i+3]=m3; A[i+4]=m4; A[i+5]=m5; A[i+6]=m6; A[i+7]=m7; A[i+8]=m8; A[i+9]=m9; A[i+10]=m10; A[i+11]=m11; A[i+12]=Q[0]; A[i+13]=Q[1]; A[i+14]=Q[2]; A[i+15]=Q[3]; A[i+16]=a; A[i+17]=b; A[i+18]=c; A[i+19]=d; A[i+20]=Q[4]; A[i+21]=Q[5]; A[i+22]=pat; A[i+23]=Q[6]; }
  const putT=(k,x,y,z,a,b,c,d)=>put(k,T[0],T[1],T[2],T[0]*x+T[1]*y+T[2]*z+T[3],T[4],T[5],T[6],T[4]*x+T[5]*y+T[6]*z+T[7],T[8],T[9],T[10],T[8]*x+T[9]*y+T[10]*z+T[11],a,b,c,d);
  const pen={
    push(){ const o=dp*12; STK[o]=T[0]; STK[o+1]=T[1]; STK[o+2]=T[2]; STK[o+3]=T[3]; STK[o+4]=T[4]; STK[o+5]=T[5]; STK[o+6]=T[6]; STK[o+7]=T[7]; STK[o+8]=T[8]; STK[o+9]=T[9]; STK[o+10]=T[10]; STK[o+11]=T[11]; ST2[dp]=Q[7]; if(dp<95) dp++; return pen; },
    pop(){ if(dp>0){ dp--; const o=dp*12; T[0]=STK[o]; T[1]=STK[o+1]; T[2]=STK[o+2]; T[3]=STK[o+3]; T[4]=STK[o+4]; T[5]=STK[o+5]; T[6]=STK[o+6]; T[7]=STK[o+7]; T[8]=STK[o+8]; T[9]=STK[o+9]; T[10]=STK[o+10]; T[11]=STK[o+11]; Q[7]=ST2[dp]; } return pen; },
    reset(){ idt(); dp=0; Q[5]=0; pat=0; skin=0; Q[3]=0; Q[4]=.5; Q[6]=1; lodB=0; return pen; },
    at(x,y,z){ T[3]+=T[0]*x+T[1]*y+T[2]*z; T[7]+=T[4]*x+T[5]*y+T[6]*z; T[11]+=T[8]*x+T[9]*y+T[10]*z; return pen; },
    rz(a){ const c=Math.cos(a), s=Math.sin(a), p=T[0], q=T[1], u=T[4], v=T[5], x=T[8], y=T[9]; T[0]=p*c+q*s; T[1]=q*c-p*s; T[4]=u*c+v*s; T[5]=v*c-u*s; T[8]=x*c+y*s; T[9]=y*c-x*s; return pen; },
    rx(a){ const c=Math.cos(a), s=Math.sin(a), p=T[1], q=T[2], u=T[5], v=T[6], x=T[9], y=T[10]; T[1]=p*c+q*s; T[2]=q*c-p*s; T[5]=u*c+v*s; T[6]=v*c-u*s; T[9]=x*c+y*s; T[10]=y*c-x*s; return pen; },
    ry(a){ const c=Math.cos(a), s=Math.sin(a), p=T[2], q=T[0], u=T[6], v=T[4], x=T[10], y=T[8]; T[2]=p*c+q*s; T[0]=q*c-p*s; T[6]=u*c+v*s; T[4]=v*c-u*s; T[10]=x*c+y*s; T[8]=y*c-x*s; return pen; },
    sc(a,b,c){ if(b==null){ b=c=a; Q[7]*=Math.abs(a); } else Q[7]*=Math.cbrt(Math.abs(a*b*c)); T[0]*=a; T[4]*=a; T[8]*=a; T[1]*=b; T[5]*=b; T[9]*=b; T[2]*=c; T[6]*=c; T[10]*=c; return pen; },
    // a new set of axes: right, down (or any), outwards
    basis(ax,ay,az,bx,by,bz,cx,cy,cz){ for(let i=0;i<12;i+=4){ const p=T[i], q=T[i+1], r=T[i+2]; T[i]=p*ax+q*ay+r*az; T[i+1]=p*bx+q*by+r*bz; T[i+2]=p*cx+q*cy+r*cz; } return pen; },
    // colour, shine (0 matte .. 1 wet), light of its own
    c(h,g,e){ const q=col(h); Q[0]=q[0]; Q[1]=q[1]; Q[2]=q[2]; Q[4]=g==null?.5:g; Q[3]=e||0; return pen; },
    gl(g){ Q[4]=g; return pen; }, em(e){ Q[3]=e; return pen; }, sway(s){ Q[5]=s||0; return pen; }, pat(p){ pat=p||0; skin=pat>9?2:pat>0&&pat<7?1:0; return pen; }, al(a){ Q[6]=a==null?1:a; return pen; }, lod(b){ lodB=b|0; return pen; },
    sph(x,y,z,a,b,c){ if(b==null){ b=a; c=a; } put(ball(a>b?(a>c?a:c):(b>c?b:c)),T[0]*a,T[1]*b,T[2]*c,T[0]*x+T[1]*y+T[2]*z+T[3],T[4]*a,T[5]*b,T[6]*c,T[4]*x+T[5]*y+T[6]*z+T[7],T[8]*a,T[9]*b,T[10]*c,T[8]*x+T[9]*y+T[10]*z+T[11],0,0,0,0); return pen; },
    // a rounded box standing on z, centred on x,y
    box(x,y,z,w,d,h,r){ const m=Math.min(w,d,h)*.5; r=Math.min(r==null?.03:r,m); const rk=r*Q[7]*LK, c=rk<.009; putT(rk<.0035?CUBE:c?CHA:BOX+(rk<.05?0:rk<.15?1:2),x,y,z+h*.5,w*.5,d*.5,h*.5,c?r*.85:r); return pen; }, // (a straight cut of a little less than the radius leaves the outline of the round one where it was)
    cube(x,y,z,w,d,h){ putT(CUBE,x,y,z+h*.5,w*.5,d*.5,h*.5,0); return pen; },
    // a cylinder or cone standing on z
    cyl(x,y,z,r0,r1,h,b){ const m=Math.min(h/2,Math.max(r0,r1)); b=Math.min(b==null?.02:b,m); putT(CYL+lod(Math.max(r0,r1),.023),x,y,z,r0,r1,h,b); return pen; },
    // a capsule from one point to another, with its own thickness at each end
    cap(x0,y0,z0,x1,y1,z1,r0,r1){ if(r1==null) r1=r0; let wx=x1-x0, wy=y1-y0, wz=z1-z0; const L=Math.sqrt(wx*wx+wy*wy+wz*wz); if(L<1e-5) return pen.sph(x0,y0,z0,Math.max(r0,r1)); const iL=1/L; wx*=iL; wy*=iL; wz*=iL; let ux,uy,uz; if(Math.abs(wz)<.9){ ux=-wy; uy=wx; uz=0; } else { ux=0; uy=-wz; uz=wy; } const il=1/Math.sqrt(ux*ux+uy*uy+uz*uz); ux*=il; uy*=il; uz*=il; const vx=wy*uz-wz*uy, vy=wz*ux-wx*uz, vz=wx*uy-wy*ux;
      put(CAP+lod(Math.max(r0,r1),.017),T[0]*ux+T[1]*uy+T[2]*uz,T[0]*vx+T[1]*vy+T[2]*vz,T[0]*wx+T[1]*wy+T[2]*wz,T[0]*x0+T[1]*y0+T[2]*z0+T[3],T[4]*ux+T[5]*uy+T[6]*uz,T[4]*vx+T[5]*vy+T[6]*vz,T[4]*wx+T[5]*wy+T[6]*wz,T[4]*x0+T[5]*y0+T[6]*z0+T[7],T[8]*ux+T[9]*uy+T[10]*uz,T[8]*vx+T[9]*vy+T[10]*vz,T[8]*wx+T[9]*wy+T[10]*wz,T[8]*x0+T[9]*y0+T[10]*z0+T[11],L,r0,r1,0); return pen; },
    // the same, from a point [x,y,z] to another
    pipe(p,q,r0,r1){ return p.length===3&&q.length===3?pen.cap(p[0],p[1],p[2],q[0],q[1],q[2],r0,r1):pen.pipe(p,q,r0,r1); },
    // a tube through several points
    tube(P,r0,r1){ const n=P.length-1; if(r1==null) r1=r0; for(let i=0;i<n;i++) pen.cap(P[i][0],P[i][1],P[i][2],P[i+1][0],P[i+1][1],P[i+1][2],r0+(r1-r0)*i/n,r0+(r1-r0)*(i+1)/n); return pen; },
    // a ring lying flat (or part of one)
    tor(x,y,z,R,r,arc,st){ const q=R*Q[7]*LK; putT(TOR+(q<.12?0:q<.3?1:q<.85?2:3),x,y,z,R,r,arc==null?TAU:arc,st||0); return pen; },
    // a moulded shape; c2 is the colour of its second part
    geo(key,x,y,z,a,b,c,c2){ if(a==null) a=1; if(b==null){ b=a; c=a; } let k=typeof key==='number'?key:KEY[key]; if(k==null) return pen; const V=VAR[k]; if(V){ const m=(V.flat||c<(a>b?a:b)?(a>b?a:b):c)*Q[7]*LK; let i=0; while(m>V[i]) i+=2; k=V[i+1]; } const q=c2?col(c2):null; put(k,T[0]*a,T[1]*b,T[2]*c,T[0]*x+T[1]*y+T[2]*z+T[3],T[4]*a,T[5]*b,T[6]*c,T[4]*x+T[5]*y+T[6]*z+T[7],T[8]*a,T[9]*b,T[10]*c,T[8]*x+T[9]*y+T[10]*z+T[11],q?q[0]:Q[0],q?q[1]:Q[1],q?q[2]:Q[2],0); return pen; },
    // soft lights and shadows that are not solid: kind 0 shade on the ground, 1 glow, 2 smoke, 3 ring on the ground, 4 star, 5 disc of light on the ground
    spr(kind,x,y,z,w,h,c,a,o){ const q=out.sp, i=q.push(), A=q.a, k=c?col(c):Z3; A[i]=T[0]*x+T[1]*y+T[2]*z+T[3]; A[i+1]=T[4]*x+T[5]*y+T[6]*z+T[7]; A[i+2]=T[8]*x+T[9]*y+T[10]*z+T[11]; A[i+3]=kind; A[i+4]=w*Q[7]; A[i+5]=(h==null?w:h)*Q[7]; A[i+6]=o&&o.rot||0; A[i+7]=o&&o.k||0; A[i+8]=k[0]; A[i+9]=k[1]; A[i+10]=k[2]; A[i+11]=a==null?1:a; return pen; },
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
  else if(uK==5){ p=aP.xyz*iS.xyz; n=aN; }
  else if(uK==1){ p=aP.xyz*(iS.xyz-iS.w)+aN*iS.w; n=aN; }
  else if(uK==2){ float al=asin(clamp((iS.y-iS.z)/iS.x,-.95,.95)), l=aP.x<.5?mix(-1.5707963,al,aP.y):mix(al,1.5707963,aP.y), r=aP.x<.5?iS.y:iS.z; n=vec3(aN.xy*cos(l),sin(l)); p=n*r+vec3(0.,0.,aP.x*iS.x); }
  else if(uK==3){ float al=asin(clamp((iS.x-iS.y)/max(iS.z,.0001),-.95,.95)), l=aP.x<.5?mix(-1.5707963,al,aP.y):mix(al,1.5707963,aP.y), r=max((aP.x<.5?iS.x:iS.y)-iS.w,0.); n=vec3(aN.xy*cos(l),sin(l)); p=vec3(aN.xy*(r*aP.z+cos(l)*iS.w*aP.z),(aP.x<.5?iS.w:iS.z-iS.w)+sin(l)*iS.w); if(aP.z<.5) n=vec3(0.,0.,aP.x*2.-1.); }
  else { float t=iS.w+aP.x*iS.z, c=cos(t), s=sin(t); vec3 rd=vec3(c,s,0.); n=rd*cos(aP.y)+vec3(0.,0.,sin(aP.y)); p=rd*iS.x+n*(iS.y*aP.z); } }
vec2 wind(vec2 q){ float a=dot(q,uWind.xy)*.42-uT*1.3, s=max(0.,sin(a)), s2=s*s, g=s2*s2*s2*(.55+.45*sin(uT*.21)); return uWind.xy*(uWind.z*(.28+.12*sin(uT*.7+q.x*.3))+g*uWind.w)*(1.+.25*sin(uT*4.+q.x*3.+q.y*2.)); }
vec3 world(vec3 p){ vec4 q=vec4(p,1.); vec3 w=vec3(dot(i0,q),dot(i1,q),dot(i2,q)); if(iM.y>0.) w.xy+=wind(vec2(i0.w,i1.w))*iM.y; else if(iM.y<0.) w.xy+=wind(vec2(i0.w,i1.w))*(-iM.y)*p.z*p.z; return w; }
`;
  // What changes slowly over a surface is worked out at its corners and carried to the pixels: where it lies in the two maps of shadows (a step out along
  // the normal), how the eye sees it, half way between the eye and the sun, the haze, the lens. A pixel is left with very few sums
  const BATHE=`uniform mat4x3 uM0,uM1; uniform vec3 uEye,uV; uniform mediump vec3 uSun; uniform vec4 uFog,uFoc; uniform mediump vec4 uKz; uniform float uTm; centroid out vec4 vA,vB; out mediump vec4 vV,vH; out mediump vec2 vF;
void bathe(vec3 w,vec3 n,float tall){ vec4 o=vec4(w+n*.035,1.); vec3 E=uEye-w, V=normalize(E), a=uM0*o, b=uM1*o; float z=dot(E,uV); vec2 k=w.xy*.021+vec2(uTm*.006,uTm*.0025); vA=vec4(a.xy,a.z-.0012,k.x); vB=vec4(b.xy,b.z-.0015,k.y); vV=vec4(V,dot(V,vec3(-.2774,.3566,.8916))); vH=vec4(normalize(uSun+V),w.z); vF=vec2((z-uFog.x)*uFog.y,(z+uFoc.w*max(w.z,0.)*tall-uFoc.x)*uFoc.z); }
`;
  // how a surface shines, from its gloss: what it mirrors, how tight its highlight is, how strong
  const GLOSS=`vec4 gloss(float g){ float q=8.+182.*g*g, k=.25+.75*g; return vec4(.05*g*k,q*1.442695,(q+6.)*.01736*g*k,k); }
`;
  // three kinds of skin: 0 plain plastic (almost everything), 1 leaves, wood, stone and stripes, 2 the walls of a city; and glass
  const VMAIN=k=>HEAD+VSHAPE+BATHE+GLOSS+`uniform mat4 uVP; centroid out mediump vec4 vN; flat out mediump vec4 vC; ${k==='rich'?'flat out vec4 vR; out vec3 vL,vW;':k==='wall'?'flat out vec4 vR,vS; out vec3 vL,vW;':'flat out mediump vec4 vM;'}${k==='glass'?' out mediump vec3 vQ;':''}
void main(){ vec3 p,n; shape(p,n); vec3 w=world(p), a=vec3(i0.x,i1.x,i2.x), b=vec3(i0.y,i1.y,i2.y), c=vec3(i0.z,i1.z,i2.z), bc=cross(b,c), N=bc*n.x+cross(c,a)*n.y+cross(a,b)*n.z; N=normalize(dot(a,bc)<0.?-N:N); bathe(w,N,1.); vN=vec4(N,.86+.14*smoothstep(-1.,.1,N.z)); vC=iC; if(uK==0&&aP.w>.5) vC.rgb=iS.rgb;
  ${k==='rich'||k==='wall'?'vR=vec4(a.xy/max(dot(a,a),1e-6),iM.z,iM.x); vL=p; vW=w;':'vM=gloss(iM.x);'}${k==='wall'?' vS=iS;':''}${k==='glass'?' vQ=vec3(iM.w,p.z,iM.z);':' if(iM.w<.995) vF.y=iM.w+uKz.y;'} gl_Position=uVP*vec4(w,1.); }`;
  const VSHAD=HEAD+VSHAPE+`uniform mat4 uVP; void main(){ if(iM.z>8.5&&iM.z<9.5){ gl_Position=vec4(2.,2.,2.,1.); return; } vec3 p,n; shape(p,n); gl_Position=uVP*vec4(world(p),1.); }`; // pattern 9: drops, sparks and dust are too light to throw a shadow
  const FNONE=FHEAD+'void main(){}';
  // when Marina walks behind something, a soft silhouette of her shows through (only when she is well behind it)
  const VGHOST=HEAD+VSHAPE+`uniform mat4 uVP; uniform vec3 uV; out float vZ; void main(){ vec3 p,n; shape(p,n); vec3 w=world(p); vec4 a=uVP*vec4(w,1.), b=uVP*vec4(w+uV*.75,1.); vZ=w.z; gl_Position=vec4(a.xy,b.z/b.w*a.w,a.w); }`;
  const FGHOST=FHEAD+'in float vZ; uniform vec4 uTint; out vec4 o; void main(){ if(vZ<.06) discard; o=vec4(uTint.rgb*uTint.a,uTint.a); }';
  // the light of the diorama: positions in full precision, colours in half. A small map tells beforehand whether a whole patch of the shadow map is all light or all
  // shade: only the edge of a shadow pays for the tent three texels wide, read in four looks
  const LIGHT=`uniform mediump vec3 uSun; uniform vec3 uSunC,uL0,uL1,uL2,uE1,uFogC; uniform mediump vec4 uKz; uniform float uCl; uniform highp sampler2DShadow uS0,uS1; uniform highp sampler2D uH0,uH1; uniform highp vec4 uSh; uniform sampler2D uDet; uniform highp vec4 uLp[10]; uniform vec4 uLc[10]; uniform int uLn; uniform highp mat4x3 uIW; centroid in highp vec4 vA,vB; in vec4 vV,vH; in vec2 vF;
float pcf(highp sampler2DShadow S,highp vec3 q,highp vec2 z){ highp vec2 u=q.xy*z.x+.5, b=floor(u); vec2 f=vec2(u-b), w0=3.-2.*f, w1=1.+2.*f; b=(b-.5)*z.y; highp vec2 a=b+((2.-f)/w0-1.)*z.y, c=b+(f/w1+1.)*z.y;
  return (w0.y*(w0.x*texture(S,vec3(a,q.z))+w1.x*texture(S,vec3(c.x,a.y,q.z)))+w1.y*(w0.x*texture(S,vec3(a.x,c.y,q.z))+w1.x*texture(S,vec3(c,q.z))))*.0625; }
#ifdef CARE
// the wide tent: five texels, read in nine looks. The edge of a shadow becomes a soft slope with no steps in it
float pcf5(highp sampler2DShadow S,highp vec3 q,highp vec2 z){ highp vec2 u=q.xy*z.x+.5, b=floor(u); vec2 f=vec2(u-b); b=(b-.5)*z.y; vec2 w0=4.-3.*f, w1=vec2(7.), w2=1.+3.*f; highp vec2 a=b+((3.-2.*f)/w0-2.)*z.y, c=b+((3.+f)/w1)*z.y, d=b+(f/w2+2.)*z.y;
  float s=w0.x*w0.y*texture(S,vec3(a,q.z))+w1.x*w0.y*texture(S,vec3(c.x,a.y,q.z))+w2.x*w0.y*texture(S,vec3(d.x,a.y,q.z))+w0.x*w1.y*texture(S,vec3(a.x,c.y,q.z))+w1.x*w1.y*texture(S,vec3(c,q.z))+w2.x*w1.y*texture(S,vec3(d.x,c.y,q.z))+w0.x*w2.y*texture(S,vec3(a.x,d.y,q.z))+w1.x*w2.y*texture(S,vec3(c.x,d.y,q.z))+w2.x*w2.y*texture(S,vec3(d,q.z)); return s*(1./144.); }
#define pcf pcf5
#endif
float look(highp sampler2DShadow S,highp sampler2D H,highp vec3 q,highp vec2 z){ highp vec4 h=texture(H,q.xy); if(q.z>.9985||q.z<=dot(h.xy,vec2(.99610895,.00389105))) return 1.; return q.z>dot(h.zw,vec2(.99610895,.00389105))?0.:max(abs(q.x-.5),abs(q.y-.5))>.496?1.:pcf(S,q,z); }
#define STILL look(uS0,uH0,vA.xyz,uSh.xy)
#define MOVE look(uS1,uH1,vB.xyz,uSh.zw)
float clouds(float s){ return s>.01&&uCl>0.?s-s*uCl*smoothstep(.5,.66,texture(uDet,vec2(vA.w,vB.w)).r):s; }
float sun(){ float s=STILL; return clouds(s>0.?min(s,MOVE):s); }
`+GLOSS+`// a mould of soft plastic: wrapped light, warmth inside the shade, a clear coat that mirrors a bright ceiling. a: its colour, G: its gloss, sh: how much sun arrives
vec3 lamps(vec3 a,vec3 n,vec4 G){ highp vec3 W=uIW*vec4(vB.xyz,1.)-n*.035; vec3 lD=vec3(0.), lS=vec3(0.); for(int i=0;i<uLn;i++){ highp vec3 L=uLp[i].xyz-W; highp float r=uLp[i].w, d2=dot(L,L); if(d2>=r*r) continue;
    float l=sqrt(d2), k=1.-smoothstep(0.,1.,l/r); k*=k; vec3 q=vec3(L)/max(l,.001); lD+=uLc[i].rgb*(k*clamp(dot(n,q)*.75+.25,0.,1.));
    if(G.x>.0012){ float lh=max(dot(n,normalize(q+vV.xyz)),0.), x2=lh*lh, x4=x2*x2, x8=x4*x4, x16=x8*x8; lS+=uLc[i].rgb*(k*x16*x16*x8); } }
  return (a*lD*1.32/(1.+.62*max(lD.r,max(lD.g,lD.b)))+(G.w-.25)*.4*lS/(1.+.5*max(lS.r,lS.g)))*uKz.z; }
vec3 lit(vec3 a,vec3 n,vec4 G,float em,float ao,float sh){ float nl=dot(n,uSun), nw=dot(n,vV.xyz), nv=max(nw,0.), t=clamp(nl*.884956+.159292,0.,1.), d=t*t*(3.-2.*t)*mix(1.,sh,smoothstep(-.12,.12,nl)), e=1.-d, fl=max(dot(n,vec3(.8442,.3089,.4324)),0.), m=.2925*e;
  float f1=1.-nv, f2=f1*f1, f3=f2*f1, up=smoothstep(.2,.95,2.*nw*dot(n,vec3(-.2774,.3566,.8916))-vV.w); vec3 h=n-vH.xyz; float x=.5*dot(h,h);
  vec3 c=a*(((uL0+uL1*n.z+uL2*(fl*fl))*ao+uSunC*d)*(1.-m+m*a)+uSunC*a*(smoothstep(-.7,.1,nl)*e*ao*.16))+uSunC*(exp2(-G.y*x*(1.+.5*x))*G.z*sh)+uE1*(((.035+.965*f3*f2)*(.35+.9*up)*G.w+G.x*up+uKz.w*f3*(n.z*.4+.6))*ao);
#ifdef CARE
  // the toy as it stands on a shelf under a wide lamp: it mirrors the sky above, the table below and, softly, the edge of that lamp; and light that goes in at a thin rim comes out warm
  { vec3 r=2.*nw*n-vV.xyz; float hz=smoothstep(-.35,.75,r.z), k=(G.w-.25)*2.1333*ao; vec3 rm=mix(uL0-uL1,uL0+uL1*1.25,hz); vec2 l=vec2(dot(r,vec3(.8442,-.5361,0.)),dot(r,vec3(-.3,-.44,.846))); float pane=smoothstep(.62,.2,abs(l.x-.18))*smoothstep(.28,.62,l.y)*smoothstep(1.02,.8,l.y);
    c+=rm*((.024+.36*f3*f2)*k)+uSunC*(pane*(.075+.20*f2)*k*(.35+.65*sh))+a*uSunC*(.10*f2*e*max(nl+.55,0.)*ao); }
#endif
  // lamps add up like light on film: many of them together glow, they never burn
  if(uLn>0) c+=lamps(a,n,G);
  c=mix(c,a*((1.15+em*.8)*uKz.z),min(em,1.)); return mix(c,uFogC,clamp(vF.x,0.,uKz.x)); }
vec3 tone(vec3 c){ float l=dot(c,vec3(.25,.6,.15)); c=max(c*1.08-l*.08,0.); c=clamp((c*(2.51*c+.03))/(c*(2.43*c+.59)+.14),0.,1.); vec3 s=sqrt(c); return s*(1.2053-.3524*s+.1471*c); }
#ifdef FLAT
// where a floor is nearly flat, that is almost everywhere, it never turns its back on the sun, and what it mirrors of the ceiling is worked out at its corners (vH.w)
vec3 floorLit(vec3 a,vec3 n,vec4 G,float em,float ao,float sh){ float t=min(dot(n,uSun)*.884956+.159292,1.), d=t*t*(3.-2.*t)*sh, e=1.-d, fl=dot(n,vec3(.8442,.3089,.4324)), m=.2925*e, f=1.-dot(n,vV.xyz), f2=f*f, f3=f2*f; vec3 h=n-vH.xyz; float x=.5*dot(h,h);
  vec3 c=a*(((uL0+uL1*n.z+uL2*(fl*fl))*ao+uSunC*d)*(1.-m+m*a)+uSunC*a*(e*ao*.16))+uSunC*(exp2(-G.y*x*(1.+.5*x))*G.z*sh)+uE1*(((.035+.965*f3*f2)*(.35+.9*vH.w)*G.w+G.x*vH.w+uKz.w*f3)*ao); if(uLn>0) c+=lamps(a,n,G);
  c=mix(c,a*((1.15+em*.8)*uKz.z),min(em,1.)); return mix(c,uFogC,clamp(vF.x,0.,uKz.x)); }
#endif
// what stands tall is as sharp as the ground it stands on: the lens is set on the place, not on the height
#define COC clamp(abs(vF.y)-uKz.y,0.,1.)
#define LOW(z) (.66+.34*smoothstep(-.02,.42,z))
`;
  const BUMP=`highp vec3 bumpN(highp vec3 N,float hx,float hy,float k){ highp vec3 sx=dFdx(vW), sy=dFdy(vW), a=cross(sy,N), b=cross(N,sx); highp float d=dot(sx,a); highp vec3 g=sign(d)*(hx*a+hy*b); return normalize(abs(d)*N-g*k); }
// leaves: the height and its slope along the three axes, mixed by the way the surface faces
vec4 leaf(highp vec3 q,vec3 w){ vec3 a=texture(uCell,q.xy+.1).xyz, b=texture(uCell,q.yz+.3).xyz, c=texture(uCell,q.xz+.7).xyz; float h=a.x*w.z+b.x*w.x+c.x*w.y, t=clamp(h*2.381,0.,1.); a=a*w.z-.5*w.z; b=b*w.x-.5*w.x; c=c*w.y-.5*w.y; return vec4(vec3(a.y+c.y,a.z+b.y,b.z+c.z)*(6.*t*(1.-t)*2.381),t*t*(3.-2.*t)); }
`, ROCK=`float rock(highp vec3 q){ return texture(uDet,q.xy*.45+q.z*.6).r; }
`;
  const WALL=`// the walls of Paris: 10 cut stone with tall windows, 11 brick tied with stone, 12 slates, 13 zinc, 14 blocks of stone. A box knows its size, so its windows always come out even
#define IN(d,w) smoothstep(-(w),(w),(d))
highp float hsh(highp vec3 q){ return fract(sin(dot(q,vec3(12.71,78.23,37.72)))*437.585); }
vec3 wall(vec3 a,int p,vec3 N,inout float g,inout float em){ vec2 ax=vR.xy/max(length(vR.xy),1e-4), an=abs(vec2(dot(N.xy,ax),dot(N.xy,vec2(-ax.y,ax.x)))); bool sd=an.x>an.y;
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
  const FPLAIN=FHEAD+LIGHT+`centroid in vec4 vN; flat in vec4 vC,vM; out vec4 o; void main(){ vec3 n=normalize(vN.xyz); o=vec4(tone(lit(vC.rgb,n,vM,vC.a,vN.w*LOW(vH.w),dot(n,uSun)>-.1?sun():0.)),COC); }`;
  const FRICH=FHEAD+LIGHT+`centroid in vec4 vN; flat in vec4 vC; flat in vec4 vR; in highp vec3 vL,vW; uniform sampler2D uCell; out vec4 o;
`+BUMP+ROCK+`void main(){ vec3 n=normalize(vN.xyz), a=vC.rgb; int p=int(vR.z+.5); float cv=1.;
  if(p==1||p==6){ bool fa=p==6; vec3 w=abs(n); w*=w; w*=w; w/=w.x+w.y+w.z; vec4 h=leaf(vL*(fa?.47:.24),w); a*=fa?mix(vec3(.93,.80,.68),vec3(1.07),h.w):vec3(mix(.76,1.08,h.w)); vec3 G=vec3(h.x*vR.x-h.y*vR.y,h.x*vR.y+h.y*vR.x,h.z*length(vR.xy))*.4424, M=normalize(n-G+n*dot(G,n)); float n0=min(dot(n,vV.xyz),.5), n1=dot(M,vV.xyz); n=n1<n0?normalize(M+vV.xyz*(n0-n1)):M; cv=fa?.45+.55*h.w:h.w; } // leaves: a crease never turns away from the eye more than the leaf itself, so its walls stay green instead of mirroring the sky
  else if(p==2){ float k=texture(uDet,vec2(vL.x*.35+vL.y*.35,vL.z*3.)).b; a*=.9+.2*k; } // wood
  else if(p==3){ float k=rock(vW); a*=.86+.28*k; n=vec3(bumpN(n,dFdx(k),dFdy(k),.09)); } // stone
  else if(p==4){ float k=abs(fract(atan(vL.y,vL.x)*.63662)-.5)*2.-.5, w=(fwidth(vL.x)+fwidth(vL.y))*.9/max(length(vL.xy),.04); a=mix(a,vec3(.98,.95,.9),smoothstep(-w,w,k)); } // beach umbrella: four slices of each colour
  else if(p==5){ a*=.94+.12*step(.5,fract(vL.z*4.)); } // bands
  o=vec4(tone(lit(a,n,gloss(vR.w*mix(.5,1.,cv)),vC.a,vN.w*LOW(vH.w)*mix(.62,1.,cv),dot(n,uSun)>-.1?sun():0.)),COC); }`;
  const FWALL=FHEAD+LIGHT+`centroid in vec4 vN; flat in vec4 vC; flat in highp vec4 vR,vS; in highp vec3 vL,vW; out vec4 o;
`+ROCK+WALL+`void main(){ vec3 n=normalize(vN.xyz); float g=vR.w, em=vC.a; vec3 a=wall(vC.rgb,int(vR.z+.5),n,g,em); o=vec4(tone(lit(a,n,gloss(g),em,vN.w*LOW(vH.w),dot(n,uSun)>-.1?sun():0.)),COC); }`;
  // (vQ: how solid it is, how far along a beam, whether it is one)
  const FGLASS=FHEAD+LIGHT+`centroid in vec4 vN; flat in vec4 vC,vM; in vec3 vQ; out vec4 o; void main(){ vec3 n=normalize(vN.xyz); float nv=max(dot(n,vV.xyz),0.), f1=1.-nv, A=clamp(vQ.x+(f1*f1*f1)*.75*(1.-min(vC.a,1.)),0.,1.); if(vQ.z>6.5){ float f=1.-clamp(vQ.y/3.6,0.,1.); A=vQ.x*f*f*smoothstep(0.,.5,nv); }
  o=vec4(tone(lit(vC.rgb,n,vM,vC.a,vN.w*LOW(vH.w),dot(n,uSun)>-.1?sun():0.))*A,A); }`;
  // words and little pictures on flat things
  const VLAB=HEAD+BATHE+GLOSS+`layout(location=0) in vec4 aP; layout(location=2) in vec4 i0; layout(location=3) in vec4 i1; layout(location=4) in vec4 i2; layout(location=5) in vec4 iC; layout(location=6) in vec4 iS; layout(location=7) in vec4 iM; uniform mat4 uVP; out vec2 vU; flat out mediump vec4 vN,vC,vM;
void main(){ vec4 q=vec4(aP.xy,0.,1.); vec3 w=vec3(dot(i0,q),dot(i1,q),dot(i2,q)), N=normalize(cross(vec3(i0.y,i1.y,i2.y),vec3(i0.x,i1.x,i2.x))); bathe(w,N,1.); vN=vec4(N,iM.w); vU=iS.xy+vec2(aP.x+.5,.5-aP.y)*iS.zw; vC=iC; vM=gloss(iM.x); gl_Position=uVP*vec4(w,1.); gl_Position.z-=.0006*gl_Position.w; }`;
  const FLAB=FHEAD+LIGHT+`in highp vec2 vU; flat in vec4 vN,vC,vM; uniform sampler2D uLab; out vec4 o; void main(){ vec4 t=texture(uLab,vU); float a=t.a*vN.w; if(a<.02) discard; vec3 tr=t.rgb/max(t.a,.001); o=vec4(tone(lit(vC.rgb*(tr*tr),vN.xyz,vM,vC.a,1.,dot(vN.xyz,uSun)>-.1?sun():0.))*a,a); }`;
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
  // brought down in one go: nine soft looks for every new point, each of them the mean of four points of the picture
  const FDOWN=FHEAD+'in highp vec2 v; uniform sampler2D uTex; uniform highp vec4 uPx; out vec4 o; void main(){ vec4 s=texture(uTex,v); for(int k=0;k<4;k++){ highp vec2 d=k<2?vec2(uPx.x,k==0?0.:uPx.y):vec2(k==2?0.:-uPx.x,uPx.y); s+=texture(uTex,v+d)+texture(uTex,v-d); } o=s*(1./9.); }';
  // softened by one bell as wide as several small ones would make together. The looks fall between two points, so that each weighs both; where they fall is worked out at the corners of the picture. L: ends of the bell, s: how wide
  const bell=(L,s)=>{ const g=k=>Math.exp(-k*k/(2*s*s)), O=[], W=[]; let sum=0; for(let i=0;i<L;i++){ const a=i?g(2*i):.5, b=g(2*i+1); O.push(2*i+b/(a+b)); W.push(a+b); sum+=2*(a+b); } return [O,W.map(w=>w/sum)]; }, f1=x=>x.toFixed(6);
  const VBELL=(L,s)=>HEAD+`uniform highp vec4 uPx; out highp vec2 v; ${bell(L,s)[0].map((_,i)=>`out highp vec4 v${i};`).join(' ')} void main(){ v=vec2(float((gl_VertexID<<1)&2),float(gl_VertexID&2)); ${bell(L,s)[0].map((o,i)=>`v${i}=vec4(v+uPx.xy*${f1(o)},v-uPx.xy*${f1(o)});`).join(' ')} gl_Position=vec4(v*2.-1.,0.,1.); }`;
  // way 1: only the brightest goes through (the first half of the glow). way 2: the last half of the blur also notes, in its fourth number, how soft the picture gets towards its edges (as the way back from a smoothstep, for the last step to go forth)
  const FBELL=(L,s,way)=>FHEAD+`in highp vec2 v; uniform sampler2D uTex; uniform highp vec4 uPx; uniform vec4 uK2; ${bell(L,s)[0].map((_,i)=>`in highp vec4 v${i};`).join(' ')} out vec4 o;
${way===1?'vec4 T(highp vec2 p){ vec3 s=texture(uTex,p).rgb; float l=clamp((max(s.r,max(s.g,s.b))-uPx.z)/(1.05-uPx.z),0.,1.); return vec4(s*(l*l*(3.-2.*l)),1.); }':'#define T(p) texture(uTex,p)'}
void main(){ vec4 s=${bell(L,s)[1].map((w,i)=>`(T(v${i}.xy)+T(v${i}.zw))*${f1(w)}`).join('+')};
${way===2?'  highp vec2 d=abs(v-.5)*2.; highp float e=max(smoothstep(.74,1.,d.y)*.75,smoothstep(uK2.w,1.,d.x)*.6)/uK2.x; s.a=max(s.a*.75,.5-sin(asin(1.-2.*min(e,1.))/3.));\n':''}  o=s; }`;
  // Where two things touch, less light gets in between them. Asked to the depths of the picture, at half its size: ten looks along a spiral around every point, each as long as a third of a tile; then the four neighbours agree
  const FAO=FHEAD+`in highp vec2 v; uniform highp sampler2D uDp; uniform highp vec4 uPx,uLens; out vec4 o;
highp vec3 at(highp vec2 p){ highp float z=uLens.x/(uLens.y-texture(uDp,p).r); return vec3((p*2.-1.)*z*uLens.zw,z); }
void main(){ highp vec3 P=at(v), X=at(v+vec2(uPx.x,0.)), X2=at(v-vec2(uPx.x,0.)), Y=at(v+vec2(0.,uPx.y)), Y2=at(v-vec2(0.,uPx.y)); highp vec3 dx=abs(X.z-P.z)<abs(X2.z-P.z)?X-P:P-X2, dy=abs(Y.z-P.z)<abs(Y2.z-P.z)?Y-P:P-Y2, N=normalize(cross(dy,dx)); if(N.z>0.) N=-N;
  highp float a=6.2831853*fract(52.9829189*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715)))), R=uPx.z; highp vec2 e=R/(P.z*uLens.zw)*.5; float s=0.;
  for(int k=0;k<10;k++){ highp float r=(float(k)+.6)*.1, t=a+float(k)*2.39996; highp vec3 D=at(v+vec2(cos(t),sin(t))*e*r)-P; highp float d2=dot(D,D), f=max(1.-d2/(R*R),0.); s+=f*f*max(dot(D,N)-.012-.07*sqrt(d2),0.)/(sqrt(d2)+.02); }
  o=vec4(clamp(s*.74,0.,1.),fract(P.z*.25),0.,1.); }`;
  const FAOB=FHEAD+`in highp vec2 v; uniform sampler2D uTex; uniform highp vec4 uPx; out vec4 o; void main(){ vec2 c=texture(uTex,v).rg; float s=c.r*2., w=2.; for(int k=0;k<12;k++){ highp vec2 d=vec2(float(k%4)-1.5,float(k/4)-1.)*uPx.xy; vec2 q=texture(uTex,v+d).rg; float g=abs(fract(q.g-c.g+.5)-.5), u=step(g,.055); s+=q.r*u; w+=u; } o=vec4(s/w,c.g,0.,1.); }`;
  // the last step lays the picture over the canvas. bite: when the picture is a good deal smaller than the screen, flat things get back a little of what enlarging will take away, and an edge is smoothed along its own direction, so that no stairs are left on it
  const FCOMP=(bite,care)=>FHEAD+`in highp vec2 v; uniform sampler2D uTex,uBl,uBm${care?',uMd,uAo':''}; uniform highp vec4 uPx; uniform vec4 uK2; uniform vec3 uTn; out vec4 o;
void main(){ vec4 a=texture(uTex,v), b=texture(uBl,v); vec2 e=v-.5; float c=max(a.a,b.a); c*=c*(3.-2.*c)*uK2.x; vec3 q=a.rgb;
${bite?'  if(c<.6){ vec3 n=texture(uTex,v+vec2(0.,uPx.y)).rgb, s=texture(uTex,v-vec2(0.,uPx.y)).rgb, w=texture(uTex,v-vec2(uPx.x,0.)).rgb, r=texture(uTex,v+vec2(uPx.x,0.)).rgb; vec3 lo=min(q,min(min(n,s),min(w,r))), hi=max(q,max(max(n,s),max(w,r))); vec3 g=vec3(.3,.6,.1); vec2 e2=vec2(dot(r-w,g),dot(n-s,g)); float k=dot(hi-lo,g), u=smoothstep(.05,.16,k); q=clamp(q+(q*4.-n-s-w-r)*uPx.z*(1.-u),lo,hi); if(u>0.){ vec2 t=normalize(vec2(-e2.y,e2.x)+1e-5)*uPx.xy; q=mix(q,(texture(uTex,v+t).rgb+texture(uTex,v-t).rgb+texture(uTex,v+t*.5).rgb+texture(uTex,v-t*.5).rgb)*.25,u*.8); } }\n':''}${care?`  float sh=texture(uAo,v).r*(1.-c*.7); q=pow(q,vec3(1.+sh*1.15)); vec3 m=texture(uMd,v).rgb; m=pow(m,vec3(1.+sh*.8)); q=c<.5?mix(q,m,c*2.):mix(m,b.rgb,c*2.-1.); q=(q`:'  q=(mix(q,b.rgb,c)'}+texture(uBm,v).rgb*uK2.y)*(uTn-uTn*(dot(e,e)*uK2.z)); highp float n=fract(52.9829189*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715)))); o=vec4(q+(n*(1./255.)-.5/255.),1.); }`;
  // the small map of a map of shadows: the nearest and the farthest thing in every patch of eight by eight texels and two around it (sixteen bits each). Along the border nothing is ever called all dark: beyond it there is light, and only the full look can tell where it begins
  const FHIZ=(r)=>FHEAD+'uniform highp sampler2D uDp; out highp vec4 o; void main(){ ivec2 z=textureSize(uDp,0)-1, b=ivec2(gl_FragCoord.xy)*8; highp float a=1., c=0.; for(int j=-'+r+';j<'+(8+r)+';j++) for(int i=-'+r+';i<'+(8+r)+';i++){ highp float d=texelFetch(uDp,clamp(b+ivec2(i,j),ivec2(0),z),0).r; a=min(a,d); c=max(c,d); } if(b.x<8||b.y<8||b.x>z.x-16||b.y>z.y-16) c=1.; a=a>=1.?65535.:max(floor(a*65535.)-1.,0.); c=min(ceil(c*65535.)+1.,65535.); o=vec4(floor(a/256.),mod(a,256.),floor(c/256.),mod(c,256.))/255.; }';
  const BELLS=[['blurF',5,2.93],['edgeF',5,2.93,2],['blur',4,2.39],['edge',4,2.39,2],['glow',4,2.39,1]]; // (F: the wide ones, for machines with strength to spare)
  const FCOPY=FHEAD+'in highp vec2 v; uniform sampler2D uTex; out vec4 o; void main(){ o=texture(uTex,v); }';
  let NOW=1; const PG={}, UNIT={uS0:0,uS1:1,uDet:2,uLab:3,uF0:4,uF1:5,uF2:6,uGS:7,uCell:8,uTex:9,uBl:10,uBm:11,uDp:12,uH0:13,uH1:14,uMd:4,uAo:5}, TU=[];
  // A painter takes a good moment to get ready. The ones the book needs are called at once; the others one after the other, while nobody is waiting for them, or when their turn comes
  const TEXT=new Map(), LINE=[]; let lineT=0, para=null; const prog=(key,vs,fs)=>{ TEXT.set(key,[vs,fs]); };
  function line(){ lineT=0; if(!ready||gl.isContextLost()) return; const o=LINE.last; if(o&&para&&!gl.getProgramParameter(o,para.COMPLETION_STATUS_KHR)){ lineT=setTimeout(line,40); return; } while(LINE.length&&PG[LINE[0]]) LINE.shift(); if(!LINE.length) return; LINE.last=hire(LINE.shift()); lineT=setTimeout(line,para?40:120); }
  function hire(key){ const [vs,fs]=TEXT.get(key), p=gl.createProgram(); for(const [t,s] of [[gl.VERTEX_SHADER,vs],[gl.FRAGMENT_SHADER,fs]]){ const h=gl.createShader(t); gl.shaderSource(h,s); gl.compileShader(h); p['s'+t]=h; gl.attachShader(p,h); } gl.linkProgram(p); p.key=key; p.u={}; p.c={}; PG[key]=p; return p; }
  function check(p){ if(p.ok!=null) return p.ok; if(!gl.getProgramParameter(p,gl.LINK_STATUS)){ if(!gl.isContextLost()) console.error('shader '+p.key+': '+(gl.getShaderInfoLog(p['s'+gl.VERTEX_SHADER])||'')+(gl.getShaderInfoLog(p['s'+gl.FRAGMENT_SHADER])||'')+(gl.getProgramInfoLog(p)||'')); return p.ok=false; } gl.useProgram(p); const n=gl.getProgramParameter(p,gl.ACTIVE_UNIFORMS); for(let i=0;i<n;i++){ const a=gl.getActiveUniform(p,i), nm=a.name.replace('[0]',''), l=p.u[nm]=gl.getUniformLocation(p,a.name); if(nm in UNIT) gl.uniform1i(l,UNIT[nm]); } return p.ok=true; }
  // the painters of the finest finish (their names end in +) take their places one by one, when each of them is ready: nobody waits for them
  let CARE=0, AO=0, CUT=1, calls=0; const finer=key=>{ const k=key+'+'; if(!TEXT.has(k)) return null; let p=PG[k]; if(p&&p.ok===false) return null; if(!p){ if(calls===NOW) return null; calls=NOW; p=hire(k); p.at=NOW; return null; } if(p.ok==null&&(para?!gl.getProgramParameter(p,para.COMPLETION_STATUS_KHR):NOW-p.at<12)) return null; return check(p)?p:null; };
  function use(key){ if(CARE){ const q=finer(key); if(q){ gl.useProgram(q); return q; } } const p=PG[key]||hire(key); if(!check(p)) return null; gl.useProgram(p); return p; }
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
  let FB={}, quad=null, detT=null, celT=null, labT=null, sh0=null, sh1=null, hz0=null, hz1=null, white=null, black=null, raw1=null, shR0=MOB?1024:1536, shR1=MOB?512:768;
  function tex(w,h,data,o){ o=o||{}; const t=gl.createTexture(); TU[15]=t; gl.activeTexture(gl.TEXTURE15); gl.bindTexture(gl.TEXTURE_2D,t); gl.texImage2D(gl.TEXTURE_2D,0,o.int||gl.RGBA8,w,h,0,o.fmt||gl.RGBA,o.type||gl.UNSIGNED_BYTE,data||null); const f=o.near?gl.NEAREST:gl.LINEAR; gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,o.mip?gl.LINEAR_MIPMAP_LINEAR:f); gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,f); const w2=o.rep?gl.REPEAT:gl.CLAMP_TO_EDGE; gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,w2); gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,w2); if(o.mip) gl.generateMipmap(gl.TEXTURE_2D); return t; }
  function shadowMap(n){ const t=tex(n,n,null,{int:gl.DEPTH_COMPONENT24,fmt:gl.DEPTH_COMPONENT,type:gl.UNSIGNED_INT}); gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_COMPARE_MODE,gl.COMPARE_REF_TO_TEXTURE); gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_COMPARE_FUNC,gl.LEQUAL); const f=gl.createFramebuffer(); gl.bindFramebuffer(gl.FRAMEBUFFER,f); gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.DEPTH_ATTACHMENT,gl.TEXTURE_2D,t,0); gl.drawBuffers([gl.NONE]); gl.readBuffer(gl.NONE); return {t,f,n}; }
  function target(w,h,near){ const t=tex(w,h,null,{near}), f=gl.createFramebuffer(); gl.bindFramebuffer(gl.FRAMEBUFFER,f); gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,t,0); return {t,f,w,h}; }
  function msaa(w,h,n,st){ const f=gl.createFramebuffer(), c=gl.createRenderbuffer(), d=gl.createRenderbuffer(); gl.bindRenderbuffer(gl.RENDERBUFFER,c); gl.renderbufferStorageMultisample(gl.RENDERBUFFER,n,gl.RGBA8,w,h); gl.bindRenderbuffer(gl.RENDERBUFFER,d); gl.renderbufferStorageMultisample(gl.RENDERBUFFER,n,st?gl.DEPTH24_STENCIL8:gl.DEPTH_COMPONENT24,w,h); gl.bindFramebuffer(gl.FRAMEBUFFER,f); gl.framebufferRenderbuffer(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.RENDERBUFFER,c); gl.framebufferRenderbuffer(gl.FRAMEBUFFER,st?gl.DEPTH_STENCIL_ATTACHMENT:gl.DEPTH_ATTACHMENT,gl.RENDERBUFFER,d); return {f,c,d,w,h}; }
  const freeT=o=>{ if(!o) return; if(o.t) gl.deleteTexture(o.t); if(o.f) gl.deleteFramebuffer(o.f); if(o.c) gl.deleteRenderbuffer(o.c); if(o.d) gl.deleteRenderbuffer(o.d); };
  // tileable noise: soft clouds, bumps, fine grain and the cells of a net of light on the water
  function detail(){ const n=256, D=new Uint8Array(n*n*4), rnd=seeded(77), hash=new Float64Array(4096); for(let i=0;i<4096;i++) hash[i]=rnd();
    const NC=8, px=new Float64Array(NC*NC), py=new Float64Array(NC*NC); for(let i=0;i<NC*NC;i++){ px[i]=rnd(); py[i]=rnd(); }
    // one octave: fx by fy cells of a net p wide, k times as strong, added to channel c
    const S=new Float64Array(n*n*3), X=new Int32Array(n), s=new Float64Array(n), R0=new Float64Array(130), R1=new Float64Array(130), row=(R,y,fx,p,o)=>{ for(let x=0;x<=fx;x++) R[x]=hash[(x%p)*57+(y%p)*131+o*977&4095]; };
    const wave=(c,fx,fy,p,o,k)=>{ for(let i=0;i<n;i++){ const x=i/n*fx, f=x-(X[i]=Math.floor(x)); s[i]=f*f*(3-2*f); } let was=-1; for(let j=0;j<n;j++){ const y=j/n*fy, Y=Math.floor(y), g=y-Y, t=g*g*(3-2*g); if(Y!==was){ was=Y; row(R0,Y,fx,p,o); row(R1,Y+1,fx,p,o); } for(let i=0,q=j*n*3+c;i<n;i++,q+=3){ const a=X[i], e=s[i]; S[q]+=((R0[a]*(1-e)+R0[a+1]*e)*(1-t)+(R1[a]*(1-e)+R1[a+1]*e)*t)*k; } } };
    wave(0,4,4,4,1,.55); wave(0,8,8,8,2,.3); wave(0,16,16,16,3,.15); wave(1,32,32,32,4,.6); wave(1,64,64,64,5,.4); wave(2,16,128,128,6,.5); wave(2,64,128,128,7,.5);
    for(let j=0,k=0,q=0;j<n;j++){ const cy=j/n*NC, iy=Math.floor(cy); for(let i=0;i<n;i++,k+=4,q+=3){ const cx=i/n*NC, ix=Math.floor(cx); let a=81, b=81; for(let dy=-1;dy<=1;dy++) for(let dx=-1;dx<=1;dx++){ const m=(iy+dy&7)*NC+(ix+dx&7), x=ix+dx+px[m]-cx, y=iy+dy+py[m]-cy, d=x*x+y*y; if(d<a){ b=a; a=d; } else if(d<b) b=d; } D[k]=255*S[q]; D[k+1]=255*S[q+1]; D[k+2]=255*S[q+2]; D[k+3]=255*Math.min(1,(Math.sqrt(b)-Math.sqrt(a))*1.4); } }
    return D; }
  let detD=null, celD=null;
  // the cells again, with their slope along x and y (what leaves and cobbles need for their relief)
  function cells(D){ const n=256, C=new Uint8Array(n*n*4), at=(i,j)=>D[((j&255)*n+(i&255))*4+3]/255, e=v=>Math.max(0,Math.min(255,Math.round((.5+v*2.5)*255))); for(let j=0,k=0;j<n;j++) for(let i=0;i<n;i++,k+=4){ C[k]=D[k+3]; C[k+1]=e(at(i+1,j)-at(i-1,j)); C[k+2]=e(at(i,j+1)-at(i,j-1)); C[k+3]=255; } return C; }
  // ---------- setting up ----------
  function setup(){ GEN++; asked=null; wait=hid=0; fresh&&fresh(); for(const k in PG) delete PG[k]; TEXT.clear(); LINE.length=0; LINE.last=null; clearTimeout(lineT); para=gl.getExtension('KHR_parallel_shader_compile'); watch=gl.getExtension('EXT_disjoint_timer_query_webgl2'); asks=[]; FB={}; TU.length=0;
    prog('plain',VMAIN('plain'),FPLAIN); prog('rich',VMAIN('rich'),FRICH); prog('wall',VMAIN('wall'),FWALL); prog('shad',VSHAD,FNONE); prog('ghost',VGHOST,FGHOST); prog('glass',VMAIN('glass'),FGLASS); prog('hiz',VQ,FHIZ(2)); prog('hiz+',VQ,FHIZ(3)); prog('ao',VQ,FAO); prog('aob',VQ,FAOB); prog('lab',VLAB,FLAB); prog('spr',VSPR,FSPR); prog('down',VQ,FDOWN); for(const [k,L,s,w] of BELLS) prog(k,VBELL(L,s),FBELL(L,s,w)); prog('comp',VQ,FCOMP(0)); prog('comp+',VQ,FCOMP(0,1)); prog('bite',VQ,FCOMP(1)); prog('copy',VQ,FCOPY); for(const e of EXTRA) prog(e.key,e.vs,e.fs); for(const [k,[v,f]] of [...TEXT]) if(f.includes('#ifdef CARE')) prog(k+'+',v,f.replace('\n','\n#define CARE\n')); for(const k of ['plain','rich','glass','lab','spr','copy']) hire(k); { const w=MOB?'':'F'; LINE.push('shad','gshad','hiz','gbake','ground','gside','gedge','sea','river','down','blur'+w,'edge'+w,'glow','blur','comp','ghost','bite','sky','wall'); }
    for(const g of GEO) g.vb=null; quad=gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER,quad); gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-.5,-.5,0,0,.5,-.5,0,0,-.5,.5,0,0,.5,.5,0,0]),gl.STATIC_DRAW);
    if(!detD){ detD=detail(); celD=cells(detD); } detT=tex(256,256,detD,{mip:1,rep:1}); celT=tex(256,256,celD,{mip:1,rep:1}); labT=null; sh0=shadowMap(shR0); sh1=shadowMap(shR1); hz0=target(shR0/8,shR0/8,1); hz1=target(shR1/8,shR1/8,1); white=tex(1,1,new Uint8Array([255,255,255,255]),{near:1}); black=tex(1,1,new Uint8Array([0,0,0,255]),{near:1}); raw1=gl.createSampler(); for(const [k,v] of [[gl.TEXTURE_COMPARE_MODE,gl.NONE],[gl.TEXTURE_MIN_FILTER,gl.NEAREST],[gl.TEXTURE_MAG_FILTER,gl.NEAREST],[gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE],[gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE]]) gl.samplerParameteri(raw1,k,v); W=H=0; SN={}; gl.bindFramebuffer(gl.FRAMEBUFFER,null); ready=true; lineT=setTimeout(line,900); }
  let fresh=null; const tight=gl=>{ const on=new Map(), E=gl.enable, D=gl.disable, U=gl.useProgram; let pr=null; gl.enable=c=>{ if(on.get(c)!==1){ on.set(c,1); E.call(gl,c); } }; gl.disable=c=>{ if(on.get(c)!==0){ on.set(c,0); D.call(gl,c); } }; gl.useProgram=p=>{ if(p!==pr){ pr=p; U.call(gl,p); } }; return ()=>{ on.clear(); pr=null; }; };
  function init(canvas){ cv=canvas; try{ gl=cv.getContext('webgl2',{alpha:true,antialias:false,depth:false,stencil:false,premultipliedAlpha:true,powerPreference:'high-performance',preserveDrawingBuffer:false}); }catch(e){ gl=null; } if(!gl) return false; fresh=tight(gl); const pf=gl.getShaderPrecisionFormat(gl.FRAGMENT_SHADER,gl.HIGH_FLOAT); sup.ok=pf&&pf.precision>0;
    cv.addEventListener('webglcontextlost',e=>{ e.preventDefault(); lost=true; ready=false; },false); cv.addEventListener('webglcontextrestored',()=>{ lost=false; setup(); for(const f of onRestore) f(); },false); setup(); return true; }
  const onRestore=[];
  function pickSamples(want,st){ const mx=gl.getParameter(gl.MAX_SAMPLES)||4; try{ const a=gl.getInternalformatParameter(gl.RENDERBUFFER,gl.RGBA8,gl.SAMPLES), b=gl.getInternalformatParameter(gl.RENDERBUFFER,st?gl.DEPTH24_STENCIL8:gl.DEPTH_COMPONENT24,gl.SAMPLES); if(a&&b&&a.length&&b.length){ const S=new Set(b); let best=0; for(let i=0;i<a.length;i++){ const v=a[i]; if(v>0&&S.has(v)&&v>=want&&(!best||v<best)) best=v; } if(best) return Math.min(best,mx); } }catch(e){} return Math.min(mx,want); }
  // the picture is taken at w×h and laid over a canvas of cw×ch; ms: samples per pixel; up: how much bigger the browser will show it
  let MS=0, FANCY=1, UP=1; function shades(n0,n1){ if(shR0===n0&&shR1===n1&&sh0) return; shR0=n0; shR1=n1; for(const o of [sh0,sh1,hz0,hz1]) freeT(o); TU.length=0; sh0=shadowMap(n0); sh1=shadowMap(n1); hz0=target(n0/8,n0/8,1); hz1=target(n1/8,n1/8,1); shDirty=true; }
  function size(cw,ch,w,h,o){ if(!gl||lost) return; o=o||{}; const want=o.ms||4, care=o.care?1:0; CUT=o.fine||1; AO=o.ao||0; if(care!==CARE){ CARE=care; W=0; } if(o.sh) shades(o.sh[0],o.sh[1]); FANCY=o.fancy==null?1:o.fancy; UP=o.up||1; if(cv.width!==cw||cv.height!==ch){ cv.width=cw; cv.height=ch; } if(w===W&&h===H&&want===MS&&FB.ms) return; W=w; H=h; MS=want; for(const k in FB) freeT(FB[k]); const T=k=>target(Math.max(1,Math.round(w*k)),Math.max(1,Math.round(h*k))), k=Math.min(.25,280/Math.min(h,w*1.6)); FB={ms:msaa(w,h,pickSamples(want,1),1),full:target(w,h),q1:T(k),q2:T(k),e1:T(k*.5),e2:T(k*.5)}; if(CARE){ const d=tex(w,h,null,{int:gl.DEPTH24_STENCIL8,fmt:gl.DEPTH_STENCIL,type:gl.UNSIGNED_INT_24_8,near:1}); gl.bindFramebuffer(gl.FRAMEBUFFER,FB.full.f); gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.DEPTH_STENCIL_ATTACHMENT,gl.TEXTURE_2D,d,0); FB.dp={t:d}; FB.mid=T(.5); FB.a1=T(.5); FB.a2=T(.5); } gl.bindFramebuffer(gl.FRAMEBUFFER,null); }
  // ---------- drawing trays ----------
  function meshBuf(g){ if(g.vb) return; need(g); if(g.kind===0){ orient(g); hull(g); } const P=g.P, N=g.N, n=P.length/4, d=new Float32Array(n*7), ii=solidOnly(g), id=n>65535?new Uint32Array(ii):new Uint16Array(ii); for(let i=0;i<n;i++){ const j=i*7, p4=i*4, n3=i*3; d[j]=P[p4]; d[j+1]=P[p4+1]; d[j+2]=P[p4+2]; d[j+3]=P[p4+3]; d[j+4]=N[n3]; d[j+5]=N[n3+1]; d[j+6]=N[n3+2]; } g.it=n>65535?gl.UNSIGNED_INT:gl.UNSIGNED_SHORT; g.ni=id.length; g.P=g.N=g.I=null;
    g.vb=gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER,g.vb); gl.bufferData(gl.ARRAY_BUFFER,d,gl.STATIC_DRAW); gl.bindVertexArray(null); g.ib=gl.createBuffer(); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,g.ib); gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,id,gl.STATIC_DRAW); }
  // at the poles of a ball, at the ends of a capsule, a triangle in every two has no width: it is left out
  function solidOnly(g){ const P=g.P, I=g.I, K=g.kind, same=(a,b)=>{ a*=4; b*=4; if(K===2) return P[a]===P[b]&&P[a+1]===P[b+1]&&P[a+1]===P[a]; if(K===3) return P[a+2]===0&&P[b+2]===0&&P[a]===P[b]; if(K) return false; return Math.abs(P[a]-P[b])+Math.abs(P[a+1]-P[b+1])+Math.abs(P[a+2]-P[b+2])<1e-7; }, out=[]; for(let i=0;i<I.length;i+=3){ const a=I[i], b=I[i+1], c=I[i+2]; if(!same(a,b)&&!same(b,c)&&!same(a,c)) out.push(a,b,c); } return out; }
  // every triangle must look outwards. A mould is wound the same way all over, so each connected piece votes once: a sharp rim, whose light leans down on one side, cannot turn its own triangles in
  function orient(g){ const P=g.P,N=g.N,I=g.I, n=P.length/4, up=new Int32Array(n), V=new Float64Array(n), find=x=>{ while(up[x]!==x) x=up[x]=up[up[x]]; return x; }; for(let i=0;i<n;i++) up[i]=i; for(let k=0;k<I.length;k+=3){ const a=find(I[k]); up[find(I[k+1])]=a; up[find(I[k+2])]=a; }
    for(let k=0;k<I.length;k+=3){ const a=I[k],b=I[k+1],c=I[k+2], ux=P[b*4]-P[a*4],uy=P[b*4+1]-P[a*4+1],uz=P[b*4+2]-P[a*4+2],vx=P[c*4]-P[a*4],vy=P[c*4+1]-P[a*4+1],vz=P[c*4+2]-P[a*4+2], nx=uy*vz-uz*vy, ny=uz*vx-ux*vz, nz=ux*vy-uy*vx; V[find(a)]+=nx*(N[a*3]+N[b*3]+N[c*3])+ny*(N[a*3+1]+N[b*3+1]+N[c*3+1])+nz*(N[a*3+2]+N[b*3+2]+N[c*3+2]); }
    for(let k=0;k<I.length;k+=3) if(V[find(I[k])]<0){ const b=I[k+1]; I[k+1]=I[k+2]; I[k+2]=b; } }
  // Everything in a tray travels to the card in one parcel: each shape has its own shelf in one long buffer, with room to grow. The card may still be drawing from the last parcel, or from
  // the one before: writing on that would make everybody wait, so a tray that changes has three, used in turn. live: the shelves with something on them, by skin, and all together
  let GEN=1; const FB4=FL*4, RING=3;
  const scrap=g=>{ if(g.gen!==GEN) return; for(const h of g.sh) if(h) for(const v of h.v) if(v) gl.deleteVertexArray(v); for(const b of g.bufs) gl.deleteBuffer(b); };
  function send(tr){ const B=tr.b, U=tr.u; let g=tr.g, big=!g||g.gen!==GEN; if(!g) g=tr.g={gen:0,bufs:[],ri:0,sh:[],a:null,cap:0,live:[[],[],[],[]]}; const S=g.sh, L=g.live, all=L[3]; L[0].length=L[1].length=L[2].length=all.length=0;
    for(let i=0;i<U.length;i++){ const k=U[i], n=B[k].n, h=S[k]; if(h) h.n=n; if(!n) continue; all.push(k); L[k%3].push(k); if(!h||n>h.cap) big=true; const o=GEO[k/3|0]; if(!o.vb) meshBuf(o); }
    if(!all.length) return; if(big){ let off=0; scrap(g); for(const k of U){ const n=B[k].n, h=S[k], cap=Math.max(h?h.cap:0,n?(tr.still?n:(n*1.6+16&~3)):0); S[k]={off,cap,n,v:[]}; off+=cap; } g.bufs=[]; for(let r=0;r<(tr.still?1:RING);r++){ const b=gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER,b); gl.bufferData(gl.ARRAY_BUFFER,off*FB4,tr.still?gl.STATIC_DRAW:gl.DYNAMIC_DRAW); g.bufs.push(b); } g.gen=GEN; g.ri=0; if(tr.still) g.a=null; else if(off!==g.cap||!g.a) g.a=new Float32Array(off*FL); g.cap=off; }
    else g.ri=(g.ri+1)%g.bufs.length; gl.bindBuffer(gl.ARRAY_BUFFER,g.bufs[g.ri]); if(tr.still){ for(const k of all) gl.bufferSubData(gl.ARRAY_BUFFER,S[k].off*FB4,B[k].a,0,B[k].n*FL); return; }
    let a0=-1, a1=0; const D=g.a; for(let i=0;i<all.length;i++){ const k=all[i], q=B[k], h=S[k], n=q.n*FL; D.set(n===q.a.length?q.a:q.a.subarray(0,n),h.off*FL); if(a0>=0&&h.off-a1>40){ gl.bufferSubData(gl.ARRAY_BUFFER,a0*FB4,D,a0*FL,(a1-a0)*FL); a0=-1; } if(a0<0) a0=h.off; a1=h.off+q.n; } gl.bufferSubData(gl.ARRAY_BUFFER,a0*FB4,D,a0*FL,(a1-a0)*FL); }
  // in a new place the shelves are measured again
  const unshelve=tr=>{ const g=tr.g; if(g) scrap(g); for(const k of tr.u){ const q=tr.b[k]; if(q.a.length>FL*256) q.a=new Float32Array(FL*32); q.n=0; } tr.g=null; };
  function attr(buf,fl,off){ gl.bindBuffer(gl.ARRAY_BUFFER,buf); for(let i=0;i<fl/4;i++){ gl.enableVertexAttribArray(2+i); gl.vertexAttribPointer(2+i,4,gl.FLOAT,false,fl*4,i*16+(off||0)); gl.vertexAttribDivisor(2+i,1); } }
  // in the map of moving shadows small shapes may be a little simpler: nobody can tell
  function vaoFor(g,h,geo,i){ const v=h.v[i]=gl.createVertexArray(); gl.bindVertexArray(v); gl.bindBuffer(gl.ARRAY_BUFFER,geo.vb); gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0,4,gl.FLOAT,false,28,0); gl.enableVertexAttribArray(1); gl.vertexAttribPointer(1,3,gl.FLOAT,false,28,16); attr(g.bufs[g.ri],FL,h.off*FB4); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,geo.ib); return v; }
  function drawTray(tr,p,low,skin){ const g=tr.g; if(!g||g.gen!==GEN) return; const u=p.u.uK, S=g.sh, V=g.live[skin==null?3:skin], r=g.ri*2; for(let i=0;i<V.length;i++){ const k=V[i], h=S[k], j=k/3|0, l=low?low[j]:null, lo=l!=null&&l!==j?1:0, geo=GEO[lo?l:j]; if(lo&&!geo.vb) meshBuf(geo); if(p.c.uK!==geo.kind){ p.c.uK=geo.kind; gl.uniform1i(u,geo.kind); } const v=h.v[r+lo]; if(v) gl.bindVertexArray(v); else vaoFor(g,h,geo,r+lo); gl.drawElementsInstanced(gl.TRIANGLES,geo.ni,geo.it,0,h.n); stat.d++; stat.t+=geo.ni/3*h.n; if(stat.by) stat.by[geo.key]=(stat.by[geo.key]||0)+geo.ni/3*h.n; } }
  // each skin has its own painter, and a painter is only called when there is something for him
  const SKIN=['plain','rich','wall'], wears=(t,s)=>!!t.g&&t.g.gen===GEN&&t.g.live[s].length>0;
  function solid(VP,a,b){ for(let s=0;s<3;s++){ const x=a&&wears(a,s), y=b&&wears(b,s); if(!x&&!y) continue; const p=use(SKIN[s]); if(!p) continue; setCam(p,VP); setLight(p); if(x) drawTray(a,p,0,s); if(y) drawTray(b,p,0,s); } }
  const stat={d:0,t:0,i:0};
  // words and glows travel by themselves
  function drawQuads(tr,nm,bin,fl,st){ if(!bin.n) return; tr.q=tr.q||[]; let g=tr.q[nm]; const n=bin.n*bin.f, dirty='d'+nm; if(!g||g.gen!==GEN||n>g.cap){ if(g&&g.gen===GEN) for(const s of g.s){ gl.deleteBuffer(s.b); gl.deleteVertexArray(s.v); } g=tr.q[nm]={s:[],i:0,cap:Math.max(n,256)*1.5|0,gen:GEN}; for(let r=0;r<(st?1:RING);r++){ const b=gl.createBuffer(), v=gl.createVertexArray(); gl.bindVertexArray(v); gl.bindBuffer(gl.ARRAY_BUFFER,quad); gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0,4,gl.FLOAT,false,16,0); gl.bindBuffer(gl.ARRAY_BUFFER,b); gl.bufferData(gl.ARRAY_BUFFER,g.cap*4,gl.DYNAMIC_DRAW); attr(b,fl); g.s.push({b,v}); } tr[dirty]=1; }
    if(!st||tr[dirty]){ g.i=(g.i+1)%g.s.length; gl.bindBuffer(gl.ARRAY_BUFFER,g.s[g.i].b); gl.bufferSubData(gl.ARRAY_BUFFER,0,bin.a,0,n); tr[dirty]=0; } gl.bindVertexArray(g.s[g.i].v); gl.drawArraysInstanced(gl.TRIANGLE_STRIP,0,4,bin.n); }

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
  const env={sun:[-.35,.72,1.05],sunC:[.90,.78,.58],sky:[.37,.43,.53],gnd:[.33,.27,.22],fogC:[.6,.8,.95],fog:[36,.012,.16,.7],foc:[30,4,.2],cloud:.0,wind:[1,0,.5,.9],bloom:.34,dof:1,vig:.35,tint:[1,1,1,0],lights:[],lens:0};
  const M0=new Float32Array(16), M1=new Float32Array(16), N0=new Float32Array(12), N1=new Float32Array(12), W1=new Float32Array(12), half=(N,M)=>{ for(let c=0;c<4;c++) for(let r=0;r<3;r++) N[c*3+r]=M[c*4+r]*.5+(c===3?.5:0); };
  // where a map of shadows looks from; I (if asked for): the way back, from the map to the world
  function lightMat(M,C,hs,hz,snap,I){ const L=env.sun, il=1/Math.hypot(L[0],L[1],L[2]), z0=L[0]*il, z1=L[1]*il, z2=L[2]*il, ix=1/(Math.hypot(z0,z1)||1), x0=-z1*ix, x1=z0*ix, y0=-z2*x1, y1=z2*x0, y2=z0*x1-z1*x0; let cx=x0*C[0]+x1*C[1], cy=y0*C[0]+y1*C[1]+y2*C[2]; const cz=z0*C[0]+z1*C[1]+z2*C[2]; if(snap){ const q=2*hs/snap; cx=Math.round(cx/q)*q; cy=Math.round(cy/q)*q; }
    const h=1/hs, v=1/hz; M[0]=x0*h; M[1]=y0*h; M[2]=-z0*v; M[3]=0; M[4]=x1*h; M[5]=y1*h; M[6]=-z1*v; M[7]=0; M[8]=0; M[9]=y2*h; M[10]=-z2*v; M[11]=0; M[12]=-cx*h; M[13]=-cy*h; M[14]=cz*v; M[15]=1;
    if(I){ const a=2*hs, b=-2*hz, X=cx-hs, Y=cy-hs, Z=cz+hz-.0015*2*hz; I[0]=x0*a; I[1]=x1*a; I[2]=0; I[3]=y0*a; I[4]=y1*a; I[5]=y2*a; I[6]=z0*b; I[7]=z1*b; I[8]=z2*b; I[9]=x0*X+y0*Y+z0*Z; I[10]=x1*X+y1*Y+z1*Z; I[11]=y2*Y+z2*Z; } }
  // the light of the moment, already mixed: whatever is the same for a whole picture is not worked out again in every pixel of it
  const LM=new Float32Array(15); // (NOW: which picture this is)
  function setLight(p){ if(p.lit===NOW) return; p.lit=NOW; const e=env, L=e.sun, il=1/Math.hypot(L[0],L[1],L[2]), n=Math.min(10,e.lights.length), on=!e.noShadow, x=e.fog[3], A=e.sunC, B=e.sky, C=e.gnd; for(let i=0;i<3;i++){ LM[i]=(C[i]+B[i])*.5*x; LM[3+i]=(B[i]-C[i])*.5*x; LM[6+i]=(B[i]*.3+A[i]*.12)*x; LM[9+i]=(B[i]*1.25+A[i]*.12)*x; }
    u3(p,'uSun',L[0]*il,L[1]*il,L[2]*il); u3(p,'uSunC',A[0]*x,A[1]*x,A[2]*x); u3(p,'uL0',LM[0],LM[1],LM[2]); u3(p,'uL1',LM[3],LM[4],LM[5]); u3(p,'uL2',LM[6],LM[7],LM[8]); u3(p,'uE1',LM[9],LM[10],LM[11]); u3(p,'uFogC',e.fogC[0]*x,e.fogC[1]*x,e.fogC[2]*x); u3(p,'uEye',cam.eye[0],cam.eye[1],cam.eye[2]); u3(p,'uV',VX,VX,SE);
    u4(p,'uFog',e.fog[0],e.fog[1],e.fog[2],e.fog[3]); u4(p,'uFoc',e.foc[0],e.foc[1],e.foc[2],e.foc[3]||0); u4(p,'uKz',e.fog[2],e.lens?-1:e.foc[1]*e.foc[2],x,.16*x*(B[0]+B[1]+B[2])/(LM[9]+LM[10]+LM[11]||1)); u1(p,'uCl',on?e.cloud:0); u1(p,'uTm',e.t||0);
    if(on||n) uv(p,'uM1',N1,12); if(on){ uv(p,'uM0',N0,12); u4(p,'uSh',shR0,1/shR0,shR1,1/shR1); }
    if(p.u.uLn){ ui(p,'uLn',n); if(n){ for(let i=0;i<n;i++){ const q=e.lights[i], j=i*4; LA0[j]=q[0]; LA0[j+1]=q[1]; LA0[j+2]=q[2]; LA0[j+3]=q[3]; LA1[j]=q[4]; LA1[j+1]=q[5]; LA1[j+2]=q[6]; LA1[j+3]=0; } uv(p,'uLp',LA0,4); uv(p,'uLc',LA1,4); uv(p,'uIW',W1,12); } }
    setWind(p); bindT(0,sh0.t); bindT(1,sh1.t); bindT(13,on?hz0.t:white); bindT(14,on?hz1.t:white); bindT(2,detT); bindT(8,celT); }
  function setWind(p){ u4(p,'uWind',env.wind[0],env.wind[1],env.wind[2],env.wind[3]); u1(p,'uT',env.t||0); }
  function setCam(p,VP){ if(p.set===NOW&&p.vp===VP) return; p.set=NOW; p.vp=VP; uv(p,'uVP',VP,16); u3(p,'uR',R2,-R2,0); u3(p,'uU',UX,UX,CE); u3(p,'uV',VX,VX,SE); }

  // ---------- the still part of a place: recorded once, sorted out by what the camera sees ----------
  const still=new Tray(), stGlass=new Tray(), seen=new Tray(), dyn=new Tray(), dynGlass=new Tray(), her=new Tray(); still.still=stGlass.still=true; her.sp=dyn.sp; her.lb=dyn.lb; let sBB=null, sDirty=true, seenK=0, shDirty=true, scene=null;
  const grain=()=>CUT*Math.max(.42,Math.min(1.3,cam.s*S3*(H||cam.vh)/Math.max(1,cam.vh)/140)), coarse=()=>LKr>0&&(grain()<LKr*.76||grain()>LKr*1.32);
  let rmR=new Float32Array(0), rmK=new Float64Array(0); // (room to work in, kept from one time to the next)
  function record(fn,same){ const was=shDirty; LK=LKr=grain(); still.clear(); stGlass.clear(); out=still; pen.reset(); fn(pen); out=dyn; pen.reset(); sDirty=true; shDirty=!same||was; seenK=0; // (same: nothing has changed but how near it is looked at, so the shadows stay as they are)
    // put together by neighbourhoods of three tiles, as the camera sees them, the nearest first; and from near to far inside each. A whole neighbourhood out of the picture is skipped at a glance
    sBB=still.b.map((q,k)=>{ if(!q||!q.n) return null; const g=GEO[k/3|0], n=q.n, A=q.a, old=sBB&&sBB[k], B=q.alt&&q.alt.length>=n*FL?q.alt:new Float32Array(A.length), R=old&&old.R.length>=n*5?old.R:new Float32Array(n*6), C=[]; if(rmR.length<n*5){ rmR=new Float32Array(n*6); rmK=new Float64Array(n*1.2|0); } const r=rmR, K=rmK.length>n?rmK.subarray(0,n):rmK; for(let i=0,j=0,e=0;i<n;i++,j+=FL,e+=5){ room(g,A,j); r[e]=RM[0]; r[e+1]=RM[1]; r[e+2]=RM[2]; r[e+3]=RM[3]; r[e+4]=RM[4]; const d=VX*(A[j+3]+A[j+7])+SE*A[j+11]; K[i]=(((Math.floor(RM[1]/3)+512)*1024+Math.floor(RM[0]/3)+512)*16384+Math.max(0,Math.min(16383,Math.round(8192-d*32))))*131072+i; } K.sort(); // (neighbourhood, depth and place in the list in a single number: that is what sorts quickest)
      let c=null, cj=1e9, ci=1e9; for(let i=0,t=0,z=0;i<n;i++,t+=FL,z+=5){ const o=K[i]-Math.floor(K[i]/131072)*131072, e=o*5, s=o*FL, a=r[e], b=r[e+1], d=r[e+2], u=r[e+3], v=r[e+4], y=Math.floor(b/3), x=Math.floor(a/3); for(let m=0;m<FL;m++) B[t+m]=A[s+m]; R[z]=a; R[z+1]=b; R[z+2]=d; R[z+3]=u; R[z+4]=v; if(x!==ci||y!==cj){ ci=x; cj=y; C.push(c=[i,0,1e9,-1e9,1e9,-1e9,1e9,-1e9]); } c[1]++; if(a-u<c[2]) c[2]=a-u; if(a+u>c[3]) c[3]=a+u; if(b-v<c[4]) c[4]=b-v; if(b+v>c[5]) c[5]=b+v; if(d<c[6]) c[6]=d; if(d>c[7]) c[7]=d; } q.a=B; q.alt=A; return {R,C}; }); }
  // the room a piece takes, as the camera sees it: its middle (across, up, towards the eye) and how far it reaches across and up, everything in tiles
  const RM=new Float64Array(5);
  function hull(g){ if(g.hb) return g.hb; const P=need(g).P, a=[1e9,1e9,1e9], b=[-1e9,-1e9,-1e9]; for(let i=0;i<P.length;i+=4) for(let e=0;e<3;e++){ const v=P[i+e]; if(v<a[e]) a[e]=v; if(v>b[e]) b[e]=v; } return g.hb=[(a[0]+b[0])/2,(a[1]+b[1])/2,(a[2]+b[2])/2,(b[0]-a[0])/2,(b[1]-a[1])/2,(b[2]-a[2])/2]; }
  function room(g,A,o){ const K=g.kind, s0=A[o+16], s1=A[o+17], s2=A[o+18]; let cx=0, cy=0, cz=0, hx, hy, hz; if(K===0){ const h=g.hb||hull(g); cx=h[0]; cy=h[1]; cz=h[2]; hx=h[3]; hy=h[4]; hz=h[5]; } else if(K===2){ hx=hy=s1>s2?s1:s2; cz=(s0+s2-s1)*.5; hz=(s0+s1+s2)*.5; } else if(K===3){ hx=hy=s0>s1?s0:s1; cz=hz=s2*.5; } else if(K===4){ hx=hy=s0+s1; hz=s1; } else { hx=s0; hy=s1; hz=s2; }
    const X=A[o]*cx+A[o+1]*cy+A[o+2]*cz+A[o+3], Y=A[o+4]*cx+A[o+5]*cy+A[o+6]*cz+A[o+7], Z=A[o+8]*cx+A[o+9]*cy+A[o+10]*cz+A[o+11], w=A[o+21]; RM[0]=(X-Y)*R2; RM[1]=UX*(X+Y)+CE*Z; RM[2]=VX*(X+Y)+SE*Z;
    let a=(Math.abs(A[o]-A[o+4])*hx+Math.abs(A[o+1]-A[o+5])*hy+Math.abs(A[o+2]-A[o+6])*hz)*R2, b=Math.abs(UX*(A[o]+A[o+4])+CE*A[o+8])*hx+Math.abs(UX*(A[o+1]+A[o+5])+CE*A[o+9])*hy+Math.abs(UX*(A[o+2]+A[o+6])+CE*A[o+10])*hz; if(w){ const e=w>0?w*1.8:-w*1.8*(Math.abs(cz)+hz)*(Math.abs(cz)+hz); a+=e; b+=e*.6; } RM[3]=a; RM[4]=b; }
  // only what is in the picture travels to the card (and a hand's breadth around it: the choice is made anew when the camera has moved that much)
  const SLIP=.3; let cA=0, cB=0, cX=0, cY=0;
  function cull(){ const T0=cam.T, ca=(T0[0]-T0[1])*R2, cb=UX*(T0[0]+T0[1])+CE*T0[2], cd=VX*(T0[0]+T0[1])+SE*T0[2], u=.5/(cam.s*S3), kx=cam.vw*u, ky=cam.vh*u; if(seenK&&Math.abs(ca-cA)<SLIP&&Math.abs(cb-cB)<SLIP&&kx<cX+.12&&kx>cX-.6&&ky<cY+.12&&ky>cY-.6) return; seenK=1; cA=ca; cB=cb; cX=kx; cY=ky; seen.clear(); const iD=1/cam.D, mg=SLIP+.2, off=Math.abs(cam.sx||0)*2*u;
    for(const k of still.u){ const q=still.b[k]; if(!q.n) continue; const o=seen.bin(k), A=q.a, {R,C}=sBB[k]; let n=0, B=o.a; for(const c of C){ let w=1-(c[6]-cd)*iD, X=kx*w+mg+off, Y=ky*w+mg; if(c[2]-ca>X||c[3]-ca<-X||c[4]-cb>Y||c[5]-cb<-Y) continue; const m=c[1]*24, s=c[0]; if(n+m>B.length){ const G=new Float32Array(Math.max(B.length*2,n+m)); G.set(B); o.a=B=G; }
        w=1-(c[7]-cd)*iD; X=kx*w+mg+off; Y=ky*w+mg; if(c[1]>1&&c[2]-ca>-X&&c[3]-ca<X&&c[4]-cb>-Y&&c[5]-cb<Y){ B.set(A.subarray(s*24,s*24+m),n); n+=m; continue; }
        for(let i=s,z=s+c[1],e=s*5,j=s*24;i<z;i++,e+=5,j+=24){ w=1-(R[e+2]-cd)*iD; if(w<.05||Math.abs(R[e]-ca)-R[e+3]>kx*w+mg+off||Math.abs(R[e+1]-cb)-R[e+4]>ky*w+mg) continue;
          B[n]=A[j]; B[n+1]=A[j+1]; B[n+2]=A[j+2]; B[n+3]=A[j+3]; B[n+4]=A[j+4]; B[n+5]=A[j+5]; B[n+6]=A[j+6]; B[n+7]=A[j+7]; B[n+8]=A[j+8]; B[n+9]=A[j+9]; B[n+10]=A[j+10]; B[n+11]=A[j+11]; B[n+12]=A[j+12]; B[n+13]=A[j+13]; B[n+14]=A[j+14]; B[n+15]=A[j+15]; B[n+16]=A[j+16]; B[n+17]=A[j+17]; B[n+18]=A[j+18]; B[n+19]=A[j+19]; B[n+20]=A[j+20]; B[n+21]=A[j+21]; B[n+22]=A[j+22]; B[n+23]=A[j+23]; n+=24; } } o.n=n/24; }
    send(seen); }
  // A thing that moves is built anew for every picture, so it pays not to build what nobody sees. Each one learns how far it reaches around its foot, its shadow on the ground included;
  // while none of that is in the picture it is left alone. It is looked at again now and then, in case it has grown
  const mkS=[], mkG=[]; let mkP=0, mkL=0;
  function mark(){ for(const k of dyn.u) mkS[k]=dyn.b[k].n; for(const k of dynGlass.u) mkG[k]=dynGlass.b[k].n; mkP=dyn.sp.n; mkL=dyn.lb.n; }
  const grow=(v,a,b,x,y)=>{ if(a-x<v[0]) v[0]=a-x; if(a+x>v[1]) v[1]=a+x; if(b-y<v[2]) v[2]=b-y; if(b+y>v[3]) v[3]=b+y; };
  function learn(v,x,y){ const A0=(x-y)*R2, B0=UX*(x+y), L=env.sun, lx=L[0]/L[2], ly=L[1]/L[2], sa=(lx-ly)*R2, sb=UX*(lx+ly)+CE; v[4]++;
    const go=(t,M,sh)=>{ for(const k of t.u){ const q=t.b[k]; if(q.n<=(M[k]|0)) continue; const g=GEO[k/3|0]; for(let i=M[k]|0;i<q.n;i++){ const o=i*FL; room(g,q.a,o); const a=RM[0]-A0, b=RM[1]-B0, e=RM[3], f=RM[4]; grow(v,a,b,e,f); if(sh){ const z=Math.max(0,(RM[2]-VX/UX*RM[1])/(SE-VX/UX*CE)); grow(v,a-sa*z,b-sb*z,e*1.3,f*1.1); } } } };
    go(dyn,mkS,1); go(dynGlass,mkG,0); const s=dyn.sp.a; for(let i=mkP;i<dyn.sp.n;i++){ const o=i*16, X=s[o], Y=s[o+1], r=Math.max(Math.abs(s[o+4]),Math.abs(s[o+5]))*1.42; grow(v,(X-Y)*R2-A0,UX*(X+Y)+CE*s[o+2]-B0,r,r); }
    const l=dyn.lb.a; for(let i=mkL;i<dyn.lb.n;i++){ const o=i*FL, X=l[o+3], Y=l[o+7], r=Math.max(Math.hypot(l[o],l[o+4],l[o+8]),Math.hypot(l[o+1],l[o+5],l[o+9]),Math.hypot(l[o+2],l[o+6],l[o+10]))*Math.max(1,Math.abs(l[o+16]),Math.abs(l[o+17]),Math.abs(l[o+18])); grow(v,(X-Y)*R2-A0,UX*(X+Y)+CE*l[o+11]-B0,r,r); } }
  // The pieces of one thing, kept to be laid down again in the next picture (moved along, if it walked). NOW: the picture they were made for
  function keep(o,x,y,z){ let q=o._kp; if(!q) q=o._kp={k:[],n:[],g:0,a:new Float32Array(FL*24),s:new Float32Array(64),sn:0,x:0,y:0,z:0,at:0}; q.k.length=q.n.length=0; q.x=x; q.y=y; q.z=z; q.at=NOW; let m=0; const copy=(t,M)=>{ for(const k of t.u){ const b=t.b[k], i0=(M[k]|0)*FL, n=b.n*FL-i0; if(n<=0) continue; if((m+n)>q.a.length){ const c=new Float32Array((m+n)*1.5|0); c.set(q.a); q.a=c; } const A=b.a, C=q.a; for(let i=0;i<n;i++) C[m+i]=A[i0+i]; m+=n; q.k.push(k); q.n.push(n); } };
    copy(dyn,mkS); q.g=q.k.length; copy(dynGlass,mkG); const n=(dyn.sp.n-mkP)*16; if(n>q.s.length) q.s=new Float32Array(n*1.5|0); q.sn=n; for(let i=0,A=dyn.sp.a,o=mkP*16;i<n;i++) q.s[i]=A[o+i]; if(dyn.lb.n>mkL) q.at=-9; } // (words are not kept: who has something written on it is built every time)
  function again(o,x,y,z){ const q=o._kp; if(!q||q.at!==NOW-1) return false; const X=x-q.x, Y=y-q.y, Z=z-q.z, C=q.a; let m=0; for(let i=0;i<q.k.length;i++){ const b=(i<q.g?dyn:dynGlass).bin(q.k[i]), n=q.n[i]; let t=b.n*FL; while(t+n>b.a.length){ const c=new Float32Array(b.a.length*2); c.set(b.a); b.a=c; } const A=b.a; for(let e=0;e<n;e++) A[t+e]=C[m+e]; if(X||Y||Z) for(let e=t;e<t+n;e+=FL){ A[e+3]+=X; A[e+7]+=Y; A[e+11]+=Z; } b.n+=n/FL; m+=n; }
    if(q.sn){ const b=dyn.sp, t=b.n*16; while(t+q.sn>b.a.length){ const c=new Float32Array(b.a.length*2); c.set(b.a); b.a=c; } const A=b.a; for(let e=0;e<q.sn;e++) A[t+e]=q.s[e]; for(let e=t;e<t+q.sn;e+=16){ A[e]+=X; A[e+1]+=Y; A[e+2]+=Z; } b.n+=q.sn/16; } return true; }
  const reach=n=>new Float64Array([1e9,-1e9,1e9,-1e9,0,n]); // left, right, down, up, how many times it was looked at, whose turn it is
  function sees(v,x,y){ const T0=cam.T, u=.5/(cam.s*S3), a=(x-y-T0[0]+T0[1])*R2, q=x+y-T0[0]-T0[1], b=UX*q-CE*T0[2], w=Math.max(1,1-VX*q/cam.D)+.02, kx=cam.vw*u*w+.25, ky=cam.vh*u*w+.25; return a+v[0]<kx&&a+v[1]>-kx&&b+v[2]<ky&&b+v[3]>-ky; }
  // ---------- one frame ----------
  const hooks={bake:[],before:[],ground:[],sky:[],after:[]}; // drawn by the ground and sky modules
  // the small map that goes with a map of shadows
  function small(S,H){ const p=use('hiz'); if(!p) return; gl.bindFramebuffer(gl.FRAMEBUFFER,H.f); gl.viewport(0,0,H.w,H.h); gl.disable(gl.DEPTH_TEST); gl.disable(gl.CULL_FACE); bindT(12,S.t); gl.bindSampler(12,raw1); gl.bindVertexArray(null); gl.drawArrays(gl.TRIANGLES,0,3); gl.bindSampler(12,null); bindT(12,null); }
  function shadowPass(S,M,tr,extra,low){ gl.bindFramebuffer(gl.FRAMEBUFFER,S.f); gl.viewport(0,0,S.n,S.n); gl.depthMask(true); gl.clear(gl.DEPTH_BUFFER_BIT); gl.enable(gl.DEPTH_TEST); gl.enable(gl.CULL_FACE); gl.frontFace(gl.CCW); gl.cullFace(gl.BACK); gl.enable(gl.POLYGON_OFFSET_FILL); gl.polygonOffset(1.4,3); const p=use('shad'); if(p){ uv(p,'uVP',M,16); setWind(p); if(tr) drawTray(tr,p,low); if(extra) extra(p); } gl.disable(gl.POLYGON_OFFSET_FILL); }
  // a set on the little stage stands nearer to the lens: f is how much bigger that makes it
  const near=f=>{ LK=f?Math.max(.7,Math.min(3.4,cam.s*S3*f*(H||cam.vh)/Math.max(1,cam.vh)/140)):grain(); };
  // Marina is painted apart from the others only when something hides her, because then her silhouette shows through. Whether something does is asked to the card itself, a few times every second
  let asked=null, wait=0, hid=0, apart=1, tick=0; const peep=()=>{ if(wait&&gl.getQueryParameter(asked,gl.QUERY_RESULT_AVAILABLE)){ hid=gl.getQueryParameter(asked,gl.QUERY_RESULT)?1:0; wait=0; } apart=hid||window.__noq||tick++%6===0?1:0; };
  function begin(){ LK=grain(); if(ready) peep(); out=dyn; her.clear(); dyn.clear(); dynGlass.clear(); pen.reset(); return pen; }
  const ghost=fn=>{ if(!apart){ fn(pen); return; } const o=out; out=her; fn(pen); out=o; };
  const glass=fn=>{ const o=out; out=o===still?stGlass:dynGlass; fn(pen); out=o; };
  // has the sun moved since the still shadows were taken?
  const herShadow=p=>drawTray(her,p,LOW), sunAt=[0,0,0], turned=()=>{ const L=env.sun; if(L[0]===sunAt[0]&&L[1]===sunAt[1]&&L[2]===sunAt[2]) return false; sunAt[0]=L[0]; sunAt[1]=L[1]; sunAt[2]=L[2]; return true; };
  // how long the card takes with a picture (one in six is timed), where the browser lets a page know
  let watch=null, asks=[], turn=0; const timed=()=>{ if(!watch||typeof PACE==='undefined') return null; for(let q;(q=asks[0])&&gl.getQueryParameter(q,gl.QUERY_RESULT_AVAILABLE);){ asks.shift(); if(!gl.getParameter(watch.GPU_DISJOINT_EXT)) PACE.card(gl.getQueryParameter(q,gl.QUERY_RESULT)/1e6); gl.deleteQuery(q); } if(turn++%6||asks.length>3) return null; const q=gl.createQuery(); gl.beginQuery(watch.TIME_ELAPSED_EXT,q); return q; };
  function frame(){ if(!ready||!FB.ms) return false; const q=timed(), r=picture(); if(q){ gl.endQuery(watch.TIME_ELAPSED_EXT); asks.push(q); } return r; }
  function picture(){ stat.d=stat.t=0; NOW++;
    labels();
    gl.disable(gl.BLEND);
    if(sDirty){ send(still); send(stGlass); still.d900=still.d901=1; sDirty=false; }
    if(scene&&(turned()||shDirty)){ lightMat(M0,[scene.cx,scene.cy,0],scene.hs,scene.hs*1.6); half(N0,M0); shadowPass(sh0,M0,still,scene.shadow,FIRM); small(sh0,hz0); shDirty=false; for(const f of hooks.bake) f(api,sh0.t,scene.hs); }
    cull(); send(dyn); send(her);
    { const zs=Math.min(14,Math.max(cam.vw,cam.vh)*.5/(cam.s*S3)*1.25+2); lightMat(M1,cam.T,zs,zs*1.7,shR1,W1); half(N1,M1); shadowPass(sh1,M1,dyn,herShadow,LOW); small(sh1,hz1); }
    gl.bindFramebuffer(gl.FRAMEBUFFER,FB.ms.f); gl.viewport(0,0,W,H); gl.clearColor(0,0,0,1); gl.depthMask(true); gl.colorMask(true,true,true,true); gl.clearStencil(0); gl.stencilMask(255); gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT|gl.STENCIL_BUFFER_BIT); gl.enable(gl.DEPTH_TEST); gl.depthFunc(gl.LEQUAL); gl.enable(gl.CULL_FACE); gl.frontFace(gl.CW);
    // 1) opaque props & NPCs first (Early-Z saves heavy ground/sky shading behind them)
    solid(cam.VP,seen,dyn);
    // 2) ground (land & cliffs)
    for(const f of hooks.before) f(api);
    // 3) Marina with stencil write (so ghost silhouette works identically behind props & cliffs)
    if(anyIn(her)){ gl.enable(gl.CULL_FACE); gl.frontFace(gl.CW); gl.enable(gl.STENCIL_TEST); gl.stencilFunc(gl.ALWAYS,1,255); gl.stencilOp(gl.KEEP,gl.KEEP,gl.REPLACE); solid(cam.VP,her); gl.disable(gl.STENCIL_TEST); }
    // 4) water & 5) sky (Early-Z rejects 60-80% of sky pixels behind islands)
    gl.disable(gl.CULL_FACE); for(const f of hooks.ground) f(api); for(const f of hooks.sky) f(api); gl.disable(gl.CULL_FACE); // (whoever drew last: the lens draws flat triangles that must never be culled)
    // things you see through, words, glows: over the picture, without touching its focus
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE,gl.ONE_MINUS_SRC_ALPHA); gl.depthMask(false); gl.colorMask(true,true,true,false);
    if(anyIn(her)&&!env.noGhost){ const q=use('ghost'); if(q){ gl.enable(gl.CULL_FACE); gl.enable(gl.STENCIL_TEST); gl.stencilFunc(gl.EQUAL,0,255); gl.stencilOp(gl.KEEP,gl.KEEP,gl.INCR); gl.depthFunc(gl.GREATER); setCam(q,cam.VP); u4(q,'uTint',1,.93,.86,.44); setWind(q); const show=hid||window.__noq, ask=!wait; if(!show) gl.colorMask(false,false,false,false); if(ask){ asked=asked||gl.createQuery(); gl.beginQuery(gl.ANY_SAMPLES_PASSED,asked); } drawTray(her,q); if(ask){ gl.endQuery(gl.ANY_SAMPLES_PASSED); wait=1; } if(!show) gl.colorMask(true,true,true,false); gl.depthFunc(gl.LEQUAL); gl.disable(gl.STENCIL_TEST); gl.disable(gl.CULL_FACE); } }
    const lp=(still.lb.n||dyn.lb.n)&&use('lab'); if(lp){ setCam(lp,cam.VP); setLight(lp); bindT(3,labT); drawQuads(still,900,still.lb,FL,true); drawQuads(dyn,900,dyn.lb,FL,false); }
    for(const f of hooks.after) f(api);
    send(dynGlass); if(anyIn(stGlass)||anyIn(dynGlass)){ const gp=use('glass'); if(gp){ gl.enable(gl.CULL_FACE); setCam(gp,cam.VP); setLight(gp); drawTray(stGlass,gp); drawTray(dynGlass,gp); gl.disable(gl.CULL_FACE); } }
    const sp=use('spr'); if(sp){ setCam(sp,cam.VP); drawQuads(still,901,still.sp,16,true); drawQuads(dyn,901,dyn.sp,16,false); }
    gl.colorMask(true,true,true,true); gl.depthMask(true); gl.disable(gl.BLEND); gl.disable(gl.DEPTH_TEST); gl.disable(gl.CULL_FACE); gl.disable(gl.STENCIL_TEST);
    develop(FB.ms,FB.full,W,H,DS);
    post(); return true; }
  const anyIn=t=>wears(t,3);
  // from many samples to one per pixel. Depths are of no use any more: saying so before anything else spares a small graphics card from carrying them out to its memory, and the same goes for whatever is about to be painted over
  const C0=[36064], DS=[33306], D0=[36096]; // (the colour; depth with stencil; depth alone)
  function develop(a,b,w,h,z){ if(b===FB.full&&FB.dp){ gl.bindFramebuffer(gl.READ_FRAMEBUFFER,a.f); gl.bindFramebuffer(gl.DRAW_FRAMEBUFFER,b.f); gl.blitFramebuffer(0,0,w,h,0,0,w,h,gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT,gl.NEAREST); return; } gl.bindFramebuffer(gl.FRAMEBUFFER,b.f); gl.invalidateFramebuffer(gl.FRAMEBUFFER,C0); gl.bindFramebuffer(gl.FRAMEBUFFER,a.f); gl.invalidateFramebuffer(gl.FRAMEBUFFER,z); gl.bindFramebuffer(gl.DRAW_FRAMEBUFFER,b.f); gl.blitFramebuffer(0,0,w,h,0,0,w,h,gl.COLOR_BUFFER_BIT,gl.NEAREST); gl.invalidateFramebuffer(gl.READ_FRAMEBUFFER,C0); }
  function pass(key,dst,t,x,y,z,fn){ const p=use(key); if(!p) return; gl.bindFramebuffer(gl.FRAMEBUFFER,dst?dst.f:null); if(dst) gl.invalidateFramebuffer(gl.FRAMEBUFFER,C0); gl.viewport(0,0,dst?dst.w:gl.drawingBufferWidth,dst?dst.h:gl.drawingBufferHeight); bindT(9,t); u4(p,'uPx',x||0,y||0,z||0,0); if(fn) fn(p); gl.drawArrays(gl.TRIANGLES,0,3); }
  // The picture is brought down to about 280 lines whatever its size, and softened there, across and then down. So the lens costs next to nothing and looks the same at any resolution.
  // The brightest of what is left is halved and softened once more to make the glow
  function post(){ gl.bindVertexArray(null); const F=FB, q=F.q1, r=F.q2, e=F.e1, g=F.e2, w=FANCY?'F':''; pass('down',q,F.full.t,1/q.w/3,1/q.h/3); pass('blur'+w,r,q.t,1/q.w,0); pass('edge'+w,q,r.t,0,1/q.h,0,lens);
    pass('glow',g,q.t,1/g.w,0,.8); pass('blur',e,g.t,0,1/g.h); if(CARE&&finer('comp')&&use('ao')&&use('aob')){ const m=F.mid, D=cam.D, n=Math.max(1.5,D-26), f=D+110; pass('down',m,F.full.t,1/W,1/H); bindT(12,F.dp.t); if(AO){ pass('ao',F.a1,white,1/m.w,1/m.h,.42,p=>u4(p,'uLens',f*n/(f-n),f/(f-n),cam.vw/(2*cam.s*S3*D),cam.vh/(2*cam.s*S3*D))); pass('aob',F.a2,F.a1.t,1/m.w,1/m.h); } bindT(4,m.t); bindT(5,AO?F.a2.t:black); pass('comp',null,F.full.t,1/W,1/H,0,lens); return; }
    pass(UP>1.2?'bite':'comp',null,F.full.t,1/W,1/H,Math.min(.3,(UP-1)*.42),lens); }
  const lens=p=>{ const e=env, t=e.tint; bindT(10,FB.q1.t); bindT(11,FB.e1.t); u4(p,'uK2',e.dof,e.bloom,e.vig,cam.vw>cam.vh?.8:.88); u3(p,'uTn',1+(t[0]-1)*t[3],1+(t[1]-1)*t[3],1+(t[2]-1)*t[3]); };

  // ---------- little portraits and icons: the same moulds, photographed apart ----------
  let SN={}; const snTray=new Tray(), snGlass=new Tray();
  // fn(pen) draws around the origin; o: {s: px per tile, x,y: where the origin goes (px), rot, bg, el}
  function snap(ctx,dx,dy,dw,dh,fn,o){ if(!ready||window.__norender) return false; o=o||{}; const d=o.dpr||2, w=Math.max(8,Math.round(dw*d)), h=Math.max(8,Math.round(dh*d)), k=w+'x'+h; let S=SN[k]; if(!S){ if(Object.keys(SN).length>5){ for(const q in SN){ freeT(SN[q].m); freeT(SN[q].t); } SN={}; } S=SN[k]={m:msaa(w,h,pickSamples(4,0)),t:target(w,h)}; }
    const o0=out, g0=dynGlass.b, lk=LK; LK=Math.max(.7,Math.min(4,(o.s||60)*d/105)); out=snTray; snTray.clear(); snGlass.clear(); pen.reset(); if(o.rot) pen.rz(o.rot); const G2=[]; fn(pen,f=>{ const q=out; out=snGlass; f(pen); out=q; }); out=o0; LK=lk; pen.reset(); send(snTray); send(snGlass);
    labels();
    // its own camera: straight ahead at the height of the eyes, or slanted like the game
    const se=o.el==null?.3:o.el, ce=Math.sqrt(1-se*se), D=o.D||9, s=(o.s||60)*d, C={T:[0,0,0]}, V=new Float32Array(16), v=[ce*R2,ce*R2,se], u=[-se*R2,-se*R2,ce], r=[R2,-R2,0], n=D-4, f=D+6, A=(f+n)/(f-n), Bq=-2*f*n/(f-n), ox=((o.x==null?dw/2:o.x)*d)/w*2-1, oy=1-((o.y==null?dh/2:o.y)*d)/h*2, kx=2*s/w*D, ky=2*s/h*D;
    const Zd=[-v[0],-v[1],-v[2],D]; for(let i=0;i<4;i++){ V[i*4]=(i<3?r[i]*kx:0)+Zd[i]*ox; V[i*4+1]=(i<3?u[i]*ky:0)+Zd[i]*oy; V[i*4+2]=A*Zd[i]+(i===3?Bq:0); V[i*4+3]=Zd[i]; }
    const E0=cam.eye.slice(), en={}; for(const q of ['sun','sunC','sky','gnd','fog','lights','noShadow','cloud','foc','lens']) en[q]=env[q]; cam.eye[0]=v[0]*D; cam.eye[1]=v[1]*D; cam.eye[2]=v[2]*D; Object.assign(env,{sun:[-.2,.75,.95],sunC:[.86,.78,.64],sky:[.42,.46,.54],gnd:[.32,.27,.26],fog:[99,0,0,.82],lights:[],noShadow:true,cloud:0,foc:[9,99,0]},o.env||{}); env.lens=1; NOW++; lightMat(M1,C.T,8,16,0,W1); half(N1,M1); // (the way back from light to world is what tells a lamp where things are)
    gl.bindFramebuffer(gl.FRAMEBUFFER,S.m.f); gl.viewport(0,0,w,h); gl.clearColor(0,0,0,0); gl.depthMask(true); gl.colorMask(true,true,true,true); gl.disable(gl.BLEND); gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT); gl.enable(gl.DEPTH_TEST); gl.depthFunc(gl.LEQUAL); gl.enable(gl.CULL_FACE); gl.frontFace(gl.CW); solid(V,snTray); gl.disable(gl.CULL_FACE);
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE,gl.ONE_MINUS_SRC_ALPHA); gl.depthMask(false); if(snTray.lb.n){ const lp=use('lab'); if(lp){ uv(lp,'uVP',V,16); setLight(lp); bindT(3,labT); drawQuads(snTray,900,snTray.lb,FL); } }
    if(anyIn(snGlass)){ const gp=use('glass'); if(gp){ gl.enable(gl.CULL_FACE); uv(gp,'uVP',V,16); setLight(gp); drawTray(snGlass,gp); gl.disable(gl.CULL_FACE); } }
    if(snTray.sp.n){ const sp=use('spr'); if(sp){ uv(sp,'uVP',V,16); u3(sp,'uR',r[0],r[1],0); u3(sp,'uU',u[0],u[1],u[2]); drawQuads(snTray,901,snTray.sp,16); } }
    gl.depthMask(true); gl.disable(gl.BLEND); gl.disable(gl.DEPTH_TEST); Object.assign(env,en); NOW++; cam.eye[0]=E0[0]; cam.eye[1]=E0[1]; cam.eye[2]=E0[2];
    develop(S.m,S.t,w,h,D0);
    if(cv.width<w||cv.height<h){ cv.width=Math.max(cv.width,w); cv.height=Math.max(cv.height,h); }
    const cw=cv.width, ch=cv.height, q=use('copy'); gl.bindFramebuffer(gl.FRAMEBUFFER,null); gl.viewport(0,0,w,h); gl.enable(gl.SCISSOR_TEST); gl.scissor(0,0,w,h); gl.clearColor(0,0,0,0); gl.clear(gl.COLOR_BUFFER_BIT); bindT(9,S.t.t); gl.drawArrays(gl.TRIANGLES,0,3); gl.disable(gl.SCISSOR_TEST);
    ctx.drawImage(cv,0,ch-h,w,h,dx,dy,dw,dh); return true; }

  const api={init,coarse,tr:t=>t,relabel(){ LA.m.clear(); LA.x=LA.y=2; LA.rh=0; if(LA.c) LA.c.clearRect(0,0,LA.S,LA.S); soil(0,0,LA.S,LA.S); sDirty=true; },raw:null,textW:(t,h,o)=>{ const L=label(t,o); return h*L.w/L.h; },size,camera,project,unproject,cam,env,vary:(key,L)=>vary(KEY[key],L.map(([px,R,k])=>[px,R,KEY[k]])),lower:(key,k)=>{ LOW[KEY[key]]=KEY[k]; },pen,begin,mark,learn,reach,sees,keep,again,near,ghost,glass,record,frame,snap,lathe,puff,blob,mesh:(key,a,b,f)=>add(key,0,grid(a,b,f)),weld,faces,geoId:k=>KEY[k],hooks,EXTRA,HEAD,FHEAD,LIGHT,BATHE,MOB,use,setLight,setCam,tex,onRestore,stat,col,sup,
    get gl(){ return gl; },get painters(){ return Object.values(PG).map(p=>p.key+":"+p.ok); }, get ready(){ return ready; }, get det(){ return detT; }, setScene(s){ if(scene&&s.key!==scene.key){ unshelve(seen); unshelve(dyn); unshelve(her); } scene=s; shDirty=true; sDirty=true; seenK=0; }, touch(){ shDirty=true; seenK=0; }, get M0(){ return M0; }, get N0(){ return N0; }, get W(){ return W; }, get H(){ return H; }, bindT,u1,ui,u2,u3,u4,uv,freeT};
  api.raw=(key,P,N,I)=>add(key,0,{P:new Float32Array(P),N:new Float32Array(N),I:new (P.length>262140?Uint32Array:Uint16Array)(I)}); api.ball=(key,a,b)=>add(key,0,grid(a,b,(u,v)=>{ const f=u*TAU, l=(v-.5)*Math.PI, x=Math.cos(l)*Math.cos(f), y=Math.cos(l)*Math.sin(f), z=Math.sin(l); return [x,y,z,0,x,y,z]; }));
  return api;
})();
