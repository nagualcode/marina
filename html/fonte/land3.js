// ===== LAND — the ground of a place: soft coasts, cliffs like layered cake, beaches, rivers, the sea and the sky =====
// The tile map is melted into smooth fields (land, water, kinds of ground, paths). The fields paint the ground at any zoom with
// crisp edges; their contours are swept into rounded cliffs, river banks, beaches and cave walls.
const LAND=(()=>{
  const RS=R3.MOB?8:10, BR1=Math.max(2,Math.round(3*RS/12)), BR2=Math.round(13*RS/12), ORDER='sdmgarnpi', SEA=-.5; let F=null, B=null, S=null, vb=null, nFull=0, nTop=0, wb=null, nW=0, nSea=0, t0=null,t1=null,t2=null, GS=null, U=null; const gl_=()=>R3.gl;
  const lin3=c=>R3.col(c);
  const PATN={s:2,d:5,m:1,g:1,a:1,r:4,n:2,p:3,i:2};
  // ---------- fields ----------
  // three box blurs, one after the other: rows with a running sum, columns with a whole row of running sums at a time (memory is read in order)
  function boxBlur(a,nx,ny,r,tmp){ const w=1/(2*r+1), sum=new Float64Array(nx); for(let p=0;p<3;p++){
      for(let j=0;j<ny;j++){ const o=j*nx, L=a[o], R=a[o+nx-1]; let s=L*(r+1); for(let i=1;i<=r;i++) s+=a[o+i]; const m=nx-1-r; let i=0; for(;i<=r;i++){ tmp[o+i]=s*w; s+=a[o+i+r+1]-L; } for(;i<m;i++){ tmp[o+i]=s*w; s+=a[o+i+r+1]-a[o+i-r]; } for(;i<nx;i++){ tmp[o+i]=s*w; s+=R-a[o+i-r]; } }
      const last=(ny-1)*nx; for(let i=0;i<nx;i++){ let s=tmp[i]*(r+1); for(let j=1;j<=r;j++) s+=tmp[j*nx+i]; sum[i]=s; } for(let j=0;j<ny;j++){ const o=j*nx, add=Math.min(ny-1,j+r+1)*nx, sub=Math.max(0,j-r)*nx; for(let i=0;i<nx;i++){ const s=sum[i]; a[o+i]=s*w; sum[i]=s+tmp[add+i]-tmp[sub+i]; } } } return a; }
  // several pictures at once (the app gives them to several threads)
  function blurs(L,nx,ny,tmp){ for(const [a,r] of L) boxBlur(a,nx,ny,r,tmp); return L; }
  // which ground there is under each dot: O, the pictures to fill (land, sand, water, and one for each kind); J and C, the bends of each row and of each column; TR, the trails
  function tiles(O,J,C,what,kd,TR,Q){ const [land,sand,wet]=O, lay=O.slice(3), [xa,xs,xc,yS,yC]=J, [xS,xC,ya,ys,yc]=C, [nx,ny,x0,y0,TW,TH,EX,iS,sd]=Q, nl=lay.length;
    for(let j=0,k=0;j<ny;j++){ const py=y0+(j+.5)/RS, A0=xa[j], A1=xs[j], A2=xc[j], B1=yS[j], B2=yC[j]; for(let i=0;i<nx;i++,k++){ const x=x0+(i+.5)/RS+A0+A1*xC[i]+A2*xS[i], y=py+ya[i]+ys[i]*B2-yc[i]*B1, a=Math.floor(x)+EX, b=Math.floor(y)+EX, h=a<0||b<0||a>=TW||b>=TH?-1:b*TW+a; let q=0, w=0; if(h>=0){ const v=what[h]; if(v>1){ q=kd[h]; if(v===3) w=1; } else w=v; }
      if(!q&&!w) for(const [ax,ay,b0,c,wide,g] of TR){ const u=ax?(x-b0)*ax:(y-b0)*ay, v=(ax?y:x)-c; if(u>-.6&&Math.abs(v)<wide+.18+.12*Math.sin(u*.9+sd)){ q=g; break; } }
      if(q){ land[k]=1; if(q===iS) sand[k]=1; for(let n=1;n<q&&n<=nl;n++) lay[n-1][k]=1; } wet[k]=w; } } return O; }
  // an area of another ground laid over the tiles; its edge is soft by a quarter of a dot
  function cover(O,A,q,Q){ const [land,sand,wet]=O, lay=O.slice(3), nl=lay.length, [nx,ny,x0,y0,iS]=Q, b=TERR.areaBox(A), i0=Math.max(0,Math.floor((b[0]-x0)*RS)), i1=Math.min(nx-1,Math.ceil((b[2]-x0)*RS)), j0=Math.max(0,Math.floor((b[1]-y0)*RS)), j1=Math.min(ny-1,Math.ceil((b[3]-y0)*RS)), e=.25/RS;
    for(let j=j0;j<=j1;j++) for(let i=i0;i<=i1;i++){ let c=0; const px=x0+(i+.5)/RS, py=y0+(j+.5)/RS; for(const [u,v] of [[-e,-e],[e,-e],[e,e],[-e,e]]) if(TERR.inArea(A,px+u,py+v)) c+=.25; if(!c) continue; const k=j*nx+i, to=(a,v)=>{ a[k]+=(v-a[k])*c; }; to(land,1); if(!q){ to(wet,1); continue; } to(wet,0); to(sand,q===iS?1:0); for(let n=1;n<=nl;n++) to(lay[n-1],n<q?1:0); } return O; }
  // one of the four numbers of each dot of a picture
  function quarto(D,a,c){ for(let k=0,i=c;i<D.length;k++,i+=4) D[i]=a[k]*255+.5; return D; }
  function fields(s,trails){ const L=s.L, I=TERR.grid(L), W=I.W, H=I.H, city=!!s.city, EX=city?9:2, AR=s.areas||[], PD=city?9:4; if(city||s.flat) trails=[]; let x0=-PD,y0=-PD,x1=W+PD,y1=H+PD; for(const T of trails){ if(T.ax<0) x0=Math.min(x0,T.b0-28); if(T.ax>0) x1=Math.max(x1,T.b0+28); if(T.ay<0) y0=Math.min(y0,T.b0-28); if(T.ay>0) y1=Math.max(y1,T.b0+28); }
    const nx=(x1-x0)*RS, ny=(y1-y0)*RS, N=nx*ny, mk=()=>new Float32Array(N), land=mk(), wet=mk(), path=mk(), sand=mk(), sd=s.id*1.37;
    const kinds=[...ORDER].filter(k=>I.T.some(r=>r.includes(k))||trails.some(t=>t.g===k)||AR.some(q=>q.k===k)), lay=kinds.slice(1,5).map(()=>mk());
    // the straight borders of the tiles are bent by a few slow waves, worked out row by row and column by column
    const row=(n,f)=>{ const o=new Float64Array(n); if(!city&&!s.flat) for(let i=0;i<n;i++) o[i]=f(i); return o; }, X=i=>x0+(i+.5)/RS, Y=j=>y0+(j+.5)/RS, sin=Math.sin, cos=Math.cos;
    const xa=row(ny,j=>.17*sin(Y(j)*1.9+sd)), xs=row(ny,j=>.09*sin(Y(j)*4.3+sd*2)), xc=row(ny,j=>.09*cos(Y(j)*4.3+sd*2)), xS=row(nx,i=>sin(X(i)*1.1)), xC=row(nx,i=>cos(X(i)*1.1));
    const ya=row(nx,i=>.17*sin(X(i)*1.7+sd*1.4)), ys=row(nx,i=>.09*sin(X(i)*4.1+sd)), yc=row(nx,i=>.09*cos(X(i)*4.1+sd)), yS=row(ny,j=>sin(Y(j)*1.3)), yC=row(ny,j=>cos(Y(j)*1.3));
    // what each tile is: 0 nothing, 1 water beside, 2 land, 3 land under water; and its kind
    const TW=W+EX*2, TH=H+EX*2, what=new Uint8Array(TW*TH), kd=new Uint8Array(TW*TH); for(let q=-EX;q<H+EX;q++) for(let p=-EX;p<W+EX;p++){ const k=(q+EX)*TW+p+EX, a=city?Math.max(0,Math.min(W-1,p)):p, b=city?Math.max(0,Math.min(H-1,q)):q; if(I.land(a,b)){ what[k]=I.wet(a,b)?3:2; kd[k]=kinds.indexOf(I.T[b][a])+1; } else if(I.wet(a-1,b)||I.wet(a+1,b)||I.wet(a,b-1)||I.wet(a,b+1)) what[k]=1; }
    const iS=kinds.indexOf('s')+1, nl=lay.length;
    tiles([land,sand,wet,...lay],[xa,xs,xc,yS,yC],[xS,xC,ya,ys,yc],what,kd,trails.map(T=>[T.ax,T.ay,T.b0,T.c,T.w,kinds.indexOf(T.g)+1]),[nx,ny,x0,y0,TW,TH,EX,iS,sd]);
    for(const A of AR) cover([land,sand,wet,...lay],A,A.k==='w'?0:kinds.indexOf(A.k)+1,[nx,ny,x0,y0,iS]);
    // paths: distance to the lines, with soft wobbly edges; an end marked with a third number gets thin and is lost in the grass
    const lines=(s.paths||[]).map(p=>({p,w:.33})); for(const T of trails){ const e=T.ax?[T.x.at[0],T.c]:[T.c,T.x.at[1]], q=T.ax?[T.b0+T.ax*40,T.c]:[T.c,T.b0+T.ay*40]; lines.push({p:[e,q],w:.33}); }
    path.fill(0); for(const {p,w} of lines) for(let n=1;n<p.length;n++){ const A=p[n-1], Bq=p[n], vx=Bq[0]-A[0], vy=Bq[1]-A[1], l2=vx*vx+vy*vy||1, m=w+.35, T0=n===1&&A[2], T1=n===p.length-1&&Bq[2], len=Math.sqrt(l2); const i0=Math.max(0,Math.floor((Math.min(A[0],Bq[0])-m-x0)*RS)), i1=Math.min(nx-1,Math.ceil((Math.max(A[0],Bq[0])+m-x0)*RS)), j0=Math.max(0,Math.floor((Math.min(A[1],Bq[1])-m-y0)*RS)), j1=Math.min(ny-1,Math.ceil((Math.max(A[1],Bq[1])+m-y0)*RS));
      for(let j=j0;j<=j1;j++) for(let i=i0;i<=i1;i++){ const x=x0+(i+.5)/RS, y=y0+(j+.5)/RS, u=Math.max(0,Math.min(1,((x-A[0])*vx+(y-A[1])*vy)/l2)), d=Math.hypot(x-A[0]-vx*u,y-A[1]-vy*u), e=T0?u*len/1.5:T1?(1-u)*len/1.5:1, h=(w+.035*Math.sin(x*5+y*3.1)+.03*Math.sin(y*6.3-x*2.2))*(e<1?.12+.88*Math.sqrt(e*(2-e)):1), v=Math.max(0,Math.min(1,.5+(h-d)*1.45)), k=j*nx+i; if(v>path[k]) path[k]=v; } }
    const tmp=mk(), wide=land.slice(), sw=sand.slice(); blurs([[land,BR1],[wet,BR1],...lay.map(q=>[q,BR1+1]),[wide,BR2],[sw,BR2]],nx,ny,tmp); for(let k=0;k<N;k++) sw[k]=wide[k]>.004?Math.min(1,sw[k]/wide[k]):0;
    const at=(a,x,y)=>{ const u=Math.max(0,Math.min(nx-1.001,(x-x0)*RS-.5)), v=Math.max(0,Math.min(ny-1.001,(y-y0)*RS-.5)), i=u|0, j=v|0, f=u-i, g=v-j, k=j*nx+i; return (a[k]*(1-f)+a[k+1]*f)*(1-g)+(a[k+nx]*(1-f)+a[k+nx+1]*f)*g; };
    const at4=(a,ch,x,y)=>{ const u=Math.max(0,Math.min(nx-1.001,(x-x0)*RS-.5)), v=Math.max(0,Math.min(ny-1.001,(y-y0)*RS-.5)), i=u|0, j=v|0, f=u-i, g=v-j, k=(j*nx+i)*4+ch, s=nx*4; return ((a[k]*(1-f)+a[k+4]*f)*(1-g)+(a[k+s]*(1-f)+a[k+s+4]*f)*g)/255; };
    return {x0,y0,x1,y1,W,H,nx,ny,land,wide,wet,path,lay,sw,kinds,at,at4}; }
  const areaBox=TERR.areaBox;
  // ---------- contours: lines where a field crosses one half, with the inside on the left ----------
  const CASE={1:[[0,3]],2:[[1,0]],4:[[2,1]],8:[[3,2]],3:[[1,3]],6:[[2,0]],12:[[3,1]],9:[[0,2]],7:[[2,3]],11:[[1,2]],13:[[0,1]],14:[[3,0]],5:[[0,3],[2,1]],10:[[1,0],[3,2]]};
  function contour(a,f,iso){ const nx=+f.nx, ny=+f.ny, x0=+f.x0, y0=+f.y0, next=new Map(), P=new Map(), has=new Set(); iso=iso||.5; const hk=(i,j)=>2*(j*nx+i), vk=(i,j)=>2*(j*nx+i)+1;
    const pt=(k)=>{ let q=P.get(k); if(q) return q; const h=k>>1, i=h%nx, j=(h/nx)|0, v=k&1, A=a[h], Bq=v?a[h+nx]:a[h+1], t=(iso-A)/((Bq-A)||1e-6); q=[x0+(i+.5+(v?0:t))/RS,y0+(j+.5+(v?t:0))/RS]; P.set(k,q); return q; };
    for(let j=0;j<ny-1;j++) for(let i=0;i<nx-1;i++){ const h=j*nx+i, c=(a[h]>iso?1:0)|(a[h+1]>iso?2:0)|(a[h+nx+1]>iso?4:0)|(a[h+nx]>iso?8:0); if(!c||c===15) continue; const e=[hk(i,j),vk(i+1,j),hk(i,j+1),vk(i,j)]; for(const [p,q] of CASE[c]){ next.set(e[p],e[q]); has.add(e[q]); } }
    const out=[]; const walk=(k0,closed)=>{ const L=[]; let k=k0; while(k!=null&&next.has(k)){ L.push(pt(k)); const n=next.get(k); next.delete(k); k=n; if(k===k0) break; } if(!closed&&k!=null) L.push(pt(k)); if(L.length>6) out.push({p:L,closed}); };
    for(const k of [...next.keys()]) if(next.has(k)&&!has.has(k)) walk(k,false); for(const k of [...next.keys()]) if(next.has(k)) walk(k,true);
    return out.map(q=>resample(smoothL(q),R3.MOB?.22:.18)); }
  function smoothL(q){ let P=q.p; for(let s=0;s<3;s++){ const n=P.length; P=P.map((p,i)=>{ if(!q.closed&&(i===0||i===n-1)) return p; const a=P[(i+n-1)%n], b=P[(i+1)%n]; return [p[0]*.5+(a[0]+b[0])*.25,p[1]*.5+(a[1]+b[1])*.25]; }); } return {p:P,closed:q.closed}; }
  function resample(q,st){ const P=q.closed?q.p.concat([q.p[0]]):q.p, out=[P[0].slice()]; let acc=0; for(let i=1;i<P.length;i++){ let a=P[i-1]; const b=P[i]; let l=Math.hypot(b[0]-a[0],b[1]-a[1]); while(acc+l>=st){ const t=(st-acc)/l; a=[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t]; out.push(a.slice()); l=Math.hypot(b[0]-a[0],b[1]-a[1]); acc=0; } acc+=l; } if(!q.closed) out.push(P[P.length-1].slice()); else if(out.length>3&&Math.hypot(out[0][0]-out[out.length-1][0],out[0][1]-out[out.length-1][1])<st*.4) out.pop(); return {p:out,closed:q.closed}; }
  // ---------- sweeping a profile along a contour ----------
  // rows(i, point, normal) -> list of [outwards, up, normal out, normal up]; kind goes to the painter
  function sweep(V,I,q,kind,rows,skip){ const P=q.p, n=P.length; let prev=null, first=null, arc=0; const step=(i)=>{ const a=P[q.closed?(i+n-1)%n:Math.max(0,i-1)], b=P[q.closed?(i+1)%n:Math.min(n-1,i+1)]; let dx=b[0]-a[0], dy=b[1]-a[1]; const l=Math.hypot(dx,dy)||1; const p=P[i%n], nm=[dy/l,-dx/l]; if(skip&&skip(p,nm)) return null; const R=rows(i,p,nm,arc), o=V.length/10; for(let k=0;k<R.length;k++){ const r=R[k]; V.push(p[0]+nm[0]*r[0],p[1]+nm[1]*r[0],r[1],nm[0]*r[2],nm[1]*r[2],r[3],kind,k/(R.length-1),arc,r[4]||0); } return {o,m:R.length}; };
    for(let i=0;i<n;i++){ const c=step(i); if(i>0) arc+=Math.hypot(P[i][0]-P[i-1][0],P[i][1]-P[i-1][1]); if(c&&prev) stitch(I,prev,c); if(i===0) first=c; prev=c; } if(q.closed&&prev&&first) stitch(I,prev,first); if(first&&!skip&&n>4) untangle(V,first.o,first.m,P,q.closed); }
  // far from the contour, the rows of an inner corner would run into one another; there they are pulled straight, so the slope folds softly instead of tearing
  function untangle(V,o,m,P,closed){ const n=P.length, mark=new Uint8Array(n), next=new Uint8Array(n), T=new Float64Array(n*6), end=closed?n:n-1; for(let k=0;k<m;k++){ const at=i=>(o+i*m+k)*10; let far=0; for(let i=0;i<n;i+=3) far=Math.max(far,Math.hypot(V[at(i)]-P[i][0],V[at(i)+1]-P[i][1])); if(far<.13) continue;
      for(let it=0;it<60;it++){ let bad=0; mark.fill(0); for(let i=0;i<end;i++){ const j=(i+1)%n, a=at(i), b=at(j), px=P[j][0]-P[i][0], py=P[j][1]-P[i][1]; if((V[b]-V[a])*px+(V[b+1]-V[a+1])*py<.22*(px*px+py*py)){ mark[i]=mark[j]=1; bad=1; } } if(!bad) break;
        next.set(mark); for(let i=0;i<n;i++) if(mark[i]){ if(closed||i>0) next[(i+n-1)%n]=1; if(closed||i<n-1) next[(i+1)%n]=1; } for(let i=0;i<n;i++){ if(!next[i]||!closed&&(i===0||i===n-1)){ next[i]=0; continue; } const a=at((i+n-1)%n), b=at(i), c=at((i+1)%n); for(let e=0;e<6;e++) T[i*6+e]=V[b+e]*.4+(V[a+e]+V[c+e])*.3; }
        for(let i=0;i<n;i++) if(next[i]){ const b=at(i), l=Math.hypot(T[i*6+3],T[i*6+4],T[i*6+5])||1; for(let e=0;e<3;e++){ V[b+e]=T[i*6+e]; V[b+3+e]=T[i*6+3+e]/l; } } } } }
  function stitch(I,a,b){ for(let k=0;k<a.m-1;k++){ I.push(a.o+k,a.o+k+1,b.o+k+1,a.o+k,b.o+k+1,b.o+k); } }
  // the profiles
  function cliffRows(dep){ const R=[[-.24,-.006,0,1],[-.1,0,0,1]]; for(const d of [60,30,0]){ const a=d*Math.PI/180; R.push([-.1+.1*Math.cos(a),-.1+.1*Math.sin(a),Math.cos(a),Math.sin(a)]); } R.push([0,-.15,.98,-.2],[-.045,-.185,.45,-.9]); const z0=-.19, h=(dep+z0)/3; for(let b=0;b<3;b++){ const a=z0-h*b, c=z0-h*(b+1), o=.012*b; R.push([-.05+o,a-.004,.8,.6],[.015+o,(a+c)/2,1,0],[-.04+o,c+.004,.8,-.6]); } return R; }
  function beachRows(n,dep){ const R=[[-.24,-.006,0,1],[-.1,0,0,1]]; for(let k=2;k<n;k++){ const u=(k-1)/(n-2), o=-.1+1.6*u, z=-dep*Math.pow(Math.max(0,(o+.1)/1.55),1.55), dz=-dep*1.55*Math.pow(Math.max(0,(o+.1)/1.55),.55)/1.55, l=Math.hypot(1,dz); R.push([o,z,-dz/l,1/l]); } return R; }
  const mixR=(a,b,t)=>a.map((r,k)=>{ const q=b[k], n0=r[2]+(q[2]-r[2])*t, n1=r[3]+(q[3]-r[3])*t, l=Math.hypot(n0,n1)||1; return [r[0]+(q[0]-r[0])*t,r[1]+(q[1]-r[1])*t,n0/l,n1/l,t]; });
  const ss=(a,b,x)=>{ x=Math.max(0,Math.min(1,(x-a)/(b-a))); return x*x*(3-2*x); };
  const nz=(x,y)=>Math.sin(x*1.7+y*2.3)*.5+Math.sin(x*3.9-y*1.1+1.7)*.3+Math.sin(x*7.3+y*5.1+.4)*.2;

  function build(s,trails,props){ S=s; B=BIOME[s.biome]; const f=F=fields(s,trails); const V=[], I=[]; const city=!!s.city, WZ=s.wz||-.14, dep=s.dep3||(s.space?1.45:s.sky?1.25:s.cave?1.5:.72); F.dep=dep; F.seaZ=SEA;
    // the flat top, tile by tile where there is land: first the tiles that are land from side to side, then the ones a coast or a river crosses
    const I2=[], whole=(i,j)=>{ const i0=Math.max(0,(i-f.x0)*RS-1), i1=Math.min(f.nx-1,(i+1-f.x0)*RS), j0=Math.max(0,(j-f.y0)*RS-1), j1=Math.min(f.ny-1,(j+1-f.y0)*RS); for(let b=j0;b<=j1;b++) for(let a=i0;a<=i1;a++){ const k=b*f.nx+a; if(f.land[k]<.63||f.wet[k]>.39) return false; } return true; };
    for(let j=f.y0;j<f.y1;j++) for(let i=f.x0;i<f.x1;i++){ let m=0; for(let b=0;b<=2&&m<.55;b++) for(let a=0;a<=2;a++) m=Math.max(m,f.at(f.land,i+a/2,j+b/2)); if(m<.55) continue; const o=V.length/10; for(const [a,b] of [[0,0],[1,0],[1,1],[0,1]]) V.push(i+a,j+b,0,0,0,1,0,0,0,0); (whole(i,j)?I:I2).push(o,o+1,o+2,o,o+2,o+3); }
    if(city){ const R=95, xs=[-R,f.x0,f.x1,R], ys=[-R,f.y0,f.y1,R]; for(let a=0;a<3;a++) for(let b=0;b<3;b++){ if(a===1&&b===1) continue; const o=V.length/10; for(const [u,v] of [[0,0],[1,0],[1,1],[0,1]]) V.push(xs[a+u],ys[b+v],0,0,0,1,0,0,0,0); I2.push(o,o+1,o+2,o,o+2,o+3); } }
    nFull=I.length; for(const k of I2) I.push(k); nTop=I.length;
    const C=cliffRows(dep), Bc=beachRows(C.length,dep+.02), coast=contour(f.land,f), falls=[];
    if(s.cave){ const up=[[-.24,-.006,0,1],[-.05,0,0,1],[0,.03,-.7,.7],[.02,.1,-.95,.3],[.04,.22,-1,.1],[.03,.36,-.95,-.2],[.05,.5,-1,.1],[.09,.64,-.9,.4],[.16,.76,-.75,.65],[.26,.84,-.45,.9],[.4,.88,-.1,1],[.6,.88,0,1],[.8,.86,.1,1],[1,.8,.3,.95],[1.1,.66,.8,.6],[1.14,.4,1,0],[1.14,.1,1,0]];
      for(const q of coast){ // the wall behind and the drop in front turn into each other little by little
        const P=q.p, N=P.length, at=i=>P[q.closed?(i+N)%N:Math.max(0,Math.min(N-1,i))]; let tt=P.map((p,i)=>{ const a=at(i-1), b=at(i+1), l=Math.hypot(b[0]-a[0],b[1]-a[1])||1; return ss(.15,-.4,(b[1]-a[1]-(b[0]-a[0]))/l*Math.SQRT1_2); });
        for(let s=0;s<3;s++) tt=tt.map((_,i)=>{ let a=0; for(let d=-4;d<=4;d++) a+=tt[q.closed?(i+d+N)%N:Math.max(0,Math.min(N-1,i+d))]; return a/9; });
        sweep(V,I,q,4,(i,p,n,arc)=>{ const t=tt[i], k=nz(p[0]*1.3,p[1]*1.3), a=mixR(C,up,t); return a.map((r,m)=>{ const b=m>2?k*.13*t*(m<13?1:0):0, z=r[1]>0?r[1]*(1+k*.3):r[1]; return [r[0]+b,z,r[2],r[3],t]; }); }); } }
    else for(const q of coast) sweep(V,I,q,1,(i,p,n)=>{ const w=f.at(f.wet,p[0]-n[0]*.3,p[1]-n[1]*.3), sd=s.space||s.sky||s.flat?0:ss(.4,.72,f.at(f.sw,p[0],p[1]))*(1-ss(.15,.5,w)), dip=ss(.36,.54,w); return mixR(C,Bc,sd).map(r=>r[1]>-.24?[r[0],r[1]+(-.24-r[1])*dip,r[2],r[3],r[4]]:r); });
    // river and lake banks (only where there is land around)
    const wet=contour(f.wet,f); if(city) for(const q of wet) if(!q.closed&&q.p.length>4){ const P=q.p, out=(p,a)=>{ let dx=p[0]-a[0], dy=p[1]-a[1]; if(Math.abs(dx)>Math.abs(dy)) dy=0; else dx=0; const l=Math.hypot(dx,dy)||1; return [p[0]+dx/l*70,p[1]+dy/l*70]; }; const n=P.length; P.unshift(out(P[0],P[3])); P.push(out(P[n],P[n-3])); }
    const bank=city?[[.24,-.006,0,1],[.08,0,0,1],[.05,-.008,-.4,.92],[.02,-.03,-.75,.65],[.004,-.07,-1,.2],[0,-.1,-1,0],[0,-.13,-1,0],[0,WZ-.3,-1,0]]:[[.24,-.006,0,1],[.1,0,0,1],[.068,-.006,-.35,.94],[.03,-.03,-.7,.7],[.007,-.068,-.94,.35],[0,-.1,-1,0],[-.02,-.16,-1,.1],[-.05,-.26,-1,.15],[-.1,-.42,-1,.2]];
    for(const q of wet) sweep(V,I,q,2,(i,p,n)=>{ const d=(1-ss(.42,.65,f.at(f.land,p[0]+n[0]*.12,p[1]+n[1]*.12)))*.2; return bank.map(r=>[r[0],r[1]-d,r[2],r[3]]); },(p,n)=>f.at(f.land,p[0]+n[0]*.12,p[1]+n[1]*.12)<.42);
    // ---------- water: a sheet for rivers and lakes, falls where they leave the island, and the sea ----------
    const Vw=[], Iw=[]; if(city){ if(wet.length){ const R=95; for(const [a,b] of [[-R,-R],[R,-R],[R,R],[-R,R]]) Vw.push(a,b,WZ,0,0,1,5,0,0,0); Iw.push(0,1,2,0,2,3); } } else for(let j=f.y0;j<f.y1;j++) for(let i=f.x0;i<f.x1;i++){ let m=0,l=0; for(let b=0;b<=2;b++) for(let a=0;a<=2;a++){ m=Math.max(m,f.at(f.wet,i+a/2,j+b/2)); l=Math.max(l,f.at(f.land,i+a/2,j+b/2)); } if(m<.35||l<.45) continue; const o=Vw.length/10; for(const [a,b] of [[0,0],[1,0],[1,1],[0,1]]) Vw.push(i+a,j+b,-.14,0,0,1,5,0,0,0); Iw.push(o,o+1,o+2,o,o+2,o+3); }
    if((!s.cave&&!s.space&&!s.sky||s.space)&&!s.flat) for(const q of coast) sweep(Vw,Iw,q,6,()=>[[-.42,-.142,0,1],[-.1,-.145,.1,1],[0,-.16,.5,.85],[.06,-.2,.8,.6],[.09,-.3,1,.1],[.1,s.space?-1:SEA-.1,1,0]],(p,n)=>f.at(f.wet,p[0]-n[0]*.3,p[1]-n[1]*.3)<.5);
    nW=Iw.length; if(!s.cave&&!s.space&&!s.sky&&!city&&!s.flat){ const o=Vw.length/10, R=170, cx=s.W/2, cy=s.H/2; for(const [a,b] of [[-1,-1],[1,-1],[1,1],[-1,1]]) Vw.push(cx+a*R,cy+b*R,SEA,0,0,1,7,0,0,0); Iw.push(o,o+1,o+2,o,o+2,o+3); } nSea=Iw.length-nW;
    // shade at the foot of things
    const nx=+f.nx, ny=+f.ny, ao=new Float32Array(nx*ny).fill(1), spot=(x,y,rx,ry,k,rect)=>{ const m=.55, i0=Math.max(0,Math.floor((x-rx-m-f.x0)*RS)), i1=Math.min(nx-1,Math.ceil((x+rx+m-f.x0)*RS)), j0=Math.max(0,Math.floor((y-ry-m-f.y0)*RS)), j1=Math.min(ny-1,Math.ceil((y+ry+m-f.y0)*RS)); for(let j=j0;j<=j1;j++) for(let i=i0;i<=i1;i++){ const px=f.x0+(i+.5)/RS, py=f.y0+(j+.5)/RS; const d=rect?Math.hypot(Math.max(0,Math.abs(px-x)-rx),Math.max(0,Math.abs(py-y)-ry)):Math.max(0,Math.hypot((px-x)/rx,(py-y)/ry)-1)*Math.min(rx,ry); const v=1-k*Math.exp(-d*d*9); const h=j*nx+i; if(v<ao[h]) ao[h]=v; } };
    for(const p of props||[]){ if(p.ao) for(const a of p.ao) spot(a[0],a[1],a[2],a[3]==null?a[2]:a[3],a[4]||.4,a[5]); else if(p.fp){ const q=p.fp, w=(q[2]-q[0])/2, d=(q[3]-q[1])/2; spot(q[0]+w,q[1]+d,Math.max(.05,w-.05),Math.max(.05,d-.05),.42,1); } } F.ao=ao;
    const packU=(L)=>{ const D=new Uint8Array(nx*ny*4); for(let c=0;c<L.length;c++) if(L[c]) quarto(D,L[c],c); return D; };
    F.u0=packU([f.land,f.wide,f.wet,f.path]); F.u1=packU([f.lay[0],f.lay[1],f.lay[2],f.lay[3]]); F.u2=packU([f.ao,f.sw]);
    // the frame of that picture: the place itself and the first steps of its trails
    { let x0=-4,y0=-4,x1=f.W+4,y1=f.H+4; for(const T of trails){ if(T.ax<0) x0=Math.min(x0,T.b0-8); if(T.ax>0) x1=Math.max(x1,T.b0+8); if(T.ay<0) y0=Math.min(y0,T.b0-8); if(T.ay>0) y1=Math.max(y1,T.b0+8); } if(city){ x0=f.x0; y0=f.y0; x1=f.x1; y1=f.y1; } x0=Math.max(x0,f.x0); y0=Math.max(y0,f.y0); x1=Math.min(x1,f.x1); y1=Math.min(y1,f.y1); const k=Math.min(R3.MOB?24:30,2048/Math.max(x1-x0,y1-y0)); F.br={x0,y0,x1,y1,w:Math.round((x1-x0)*k),h:Math.round((y1-y0)*k)}; }
    // free ~20-26MB of temporary Float32Array fields immediately
    f.land=f.wide=f.wet=f.path=f.lay=f.sw=f.ao=null;
    const mkIdx=(arr,vn)=>vn>65535?new Uint32Array(arr):new Uint16Array(arr);
    F.data={v:new Float32Array(V),i:mkIdx(I,V.length/10),w:new Float32Array(Vw),iw:mkIdx(Iw,Vw.length/10)}; F.coast=coast; F.flow=s.flow||[1,-.02];
    // precompute zero-GC uniform arrays for ground, water & sky
    const Gc=Object.assign({},GROUND,B.ground||{}), uA=new Float32Array(15), uB=new Float32Array(15), uP=new Float32Array(5);
    for(let i=0;i<5;i++){ const k=f.kinds[i]||f.kinds[0], q=Gc[k], a3=lin3(q[0]), b3=lin3(q[1]); uA[i*3]=a3[0]; uA[i*3+1]=a3[1]; uA[i*3+2]=a3[2]; uB[i*3]=b3[0]; uB[i*3+1]=b3[1]; uB[i*3+2]=b3[2]; uP[i]=B.pat&&B.pat[k]!=null?B.pat[k]:PATN[k]||1; }
    const sk=s.space||B.sky?(B.sky||['#120c2e','#2a1852','#5c2a6e']):['#3f98e0','#7cc2f2','#cfe6f6'], g0=c=>new Float32Array(RGB(c).map(v=>v/255));
    U={fr:new Float32Array([f.x0,f.y0,1/(f.x1-f.x0),1/(f.y1-f.y0)]),br:new Float32Array([F.br.x0,F.br.y0,1/(F.br.x1-F.br.x0),1/(F.br.y1-F.br.y0)]),A:uA,Bc:uB,P:uP,cv:new Float32Array([1,2,3,4].map(i=>i<f.kinds.length&&(uP[i]===3||uP[i]===4&&B.rockOver||B.over===f.kinds[i])?1:0)),nl:Math.min(5,f.kinds.length),bc:B.over===f.kinds[0]?1:0,pa:new Float32Array(lin3(B.path)),pe:new Float32Array(lin3(B.pathEdge)),so:new Float32Array([].concat(...B.soil.map(lin3))),gl:new Float32Array(lin3(B.glow||'#ff7ff0')),
      w1:new Float32Array(lin3(mix(B.water,'#ffffff',.22))),w2:new Float32Array(lin3(B.deep)),s1:new Float32Array(lin3(B.w1||mix(B.sea,'#ffffff',.3))),s2:new Float32Array(lin3(B.w2||B.sea)),w3:new Float32Array(lin3(B.w3||B.sea2)),c0:g0(sk[0]),c1:g0(sk[1]),c2:g0(sk[2])};
    upload(); return F; }
  function upload(){ const gl=gl_(); if(!gl||!F||!F.data) return; const f=F; for(const o of [vb,wb]) if(o){ gl.deleteVertexArray(o.vao); gl.deleteBuffer(o.v); gl.deleteBuffer(o.i); } for(const t of [t0,t1,t2]) if(t) gl.deleteTexture(t); R3.freeT(GS); GS=null;
    const mk=(v,i)=>{ const vao=gl.createVertexArray(), a=gl.createBuffer(), b=gl.createBuffer(); gl.bindVertexArray(vao); gl.bindBuffer(gl.ARRAY_BUFFER,a); gl.bufferData(gl.ARRAY_BUFFER,v,gl.STATIC_DRAW); for(const [k,s,o] of [[0,3,0],[1,3,12],[2,4,24]]){ gl.enableVertexAttribArray(k); gl.vertexAttribPointer(k,s,gl.FLOAT,false,40,o); } gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,b); gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,i,gl.STATIC_DRAW); gl.bindVertexArray(null); const u16=i instanceof Uint16Array; return {vao,v:a,i:b,n:i.length,it:u16?gl.UNSIGNED_SHORT:gl.UNSIGNED_INT,ib:u16?2:4}; };
    vb=mk(f.data.v,f.data.i); wb=mk(f.data.w,f.data.iw); t0=R3.tex(f.nx,f.ny,f.u0); t1=R3.tex(f.nx,f.ny,f.u1); t2=R3.tex(f.nx,f.ny,f.u2); }
  R3.onRestore.push(()=>{ vb=wb=t0=t1=t2=GS=null; SMP=null; upload(); });

  // ---------- painters ----------
  const VG=R3.HEAD+`layout(location=0) in vec3 aP; layout(location=1) in vec3 aN; layout(location=2) in vec4 aD; uniform mat4 uVP; out vec3 vW; out vec3 vN; out vec4 vD; void main(){ vW=aP; vN=aN; vD=aD; gl_Position=uVP*vec4(aP,1.); }`;
  // the ground's own sun: the still shadows come from the picture taken from above, only the moving ones are looked up
  const SUNG=`uniform sampler2D uGS; uniform highp vec4 uBR; vec4 gS=vec4(1.);
void above(highp vec2 p){ highp vec2 u=(p-uBR.xy)*uBR.zw; vec2 e=abs(vec2(u)-.5); gS=max(e.x,e.y)<.5?textureLod(uGS,u,0.):vec4(1.); }
`;
  const SUNT=SUNG+`float sunT(highp vec3 w){ float s=gS.r; return s>.004&&uCl.y>.5?min(s,sunMove(w+vec3(0.,0.,.035))):s; }
#define SUN(w,n) sunT(w)
`;
  // cliffs, banks and walls look at the real shadow map, and melt into the picture at the lip, where the top begins
  const SUNW=SUNG+`float sunW(highp vec3 w,vec3 n){ if(uCl.y<.5) return 1.; float t=smoothstep(-.2,-.07,w.z)*step(w.z,.02); highp vec3 o=w+vec3(n)*.035; float s=mix(t<1.?sunStill(o):1.,gS.r,t); return s>.004?min(s,sunMove(o)):s; }
#define SUN(w,n) sunW(w,n)
`;
  const FGD=(top,cut)=>R3.FHEAD+R3.LIGHT.replace('/*SUN*/',top?SUNT:SUNW)+`in highp vec3 vW; ${top?'':'in highp vec3 vN; in highp vec4 vD;'} out vec4 o; uniform sampler2D uF0,uF1,uCell; uniform highp vec4 uFR; uniform vec3 uA[5]; uniform vec3 uB[5]; uniform float uPt[5]; uniform vec4 uCv; uniform int uNl; uniform vec3 uPa,uPe,uSo[3]; uniform highp vec4 uGp; uniform vec3 uGlow; uniform highp float uGl;
vec3 bump=vec3(0.); float gls=.22, emi=0.;
// the fine grain, read at the sharpness this distance asks for (l: how much this layer is stretched)
#define DT(u,l) textureLod(uDet,u,uGl+(l))
vec3 kind(int i,vec4 n1,vec4 n2){ vec3 a=uA[i], b=uB[i]; int p=int(uPt[i]+.5); highp vec2 q=vW.xy; bump=vec3(0.); gls=.22; emi=0.;
  if(p==1){ vec3 c=mix(a,b,smoothstep(.45,.55,n1.r)*.85); c=mix(c,a*1.13,smoothstep(.55,.63,n2.r)*.6); float g=DT(q*.62,-.69).g; c*=.93+.14*g; bump=vec3(g-.5,DT(q*.62+.31,-.69).g-.5,0.)*.42; gls=.2; return c; }
  if(p==2){ highp float ph=(q.x*.75+q.y*1.15)*5.2+n1.r*13., r=sin(ph)*.5+.5; vec3 c=mix(a,b,smoothstep(.46,.6,n1.r)*.7); c*=.965+.05*r; c*=.97+.06*DT(q*1.4,.485).g; bump=vec3(.75,1.15,0.)*cos(ph)*.045; gls=.16; return c; }
  if(p==7){ highp float ph=(q.y*.98-q.x*.2)*7.4+n1.r*15.+sin((q.x*.98+q.y*.2)*.9)*.8; float k=smoothstep(.44,.6,n2.r), r=sin(ph)*.5+.5, d=cos(ph)+.4*cos(2.*ph+.7); vec3 c=mix(a,b,smoothstep(.46,.6,n1.r)*.7); c*=.97+.06*DT(q*1.4,.485).g; bump=vec3(-.2,.98,0.)*d*(.03+.13*k); gls=.16; return c; }
  if(p==8){ highp float r=q.y/.21; highp float s=q.x/.3+.5*mod(floor(r),2.); float h=fract(sin(floor(r)*12.71+floor(s)*78.23)*43.758); vec2 e=vec2(fract(s)-.5,fract(r)-.5), z=abs(e); float w=.02*exp2(uGl), k=(1.-smoothstep(.43-w,.47+w,z.x))*(1.-smoothstep(.41-w,.46+w,z.y)); vec3 c=mix(a,b,h*.8); c=mix(b*.72,c,k); bump=vec3(smoothstep(.2,.48,z.x)*sign(e.x),smoothstep(.2,.47,z.y)*sign(e.y),0.)*.34*k; gls=.3; return c; }
  if(p==9){ highp float r=q.x/.36; float n0=floor(r), h=fract(sin(n0*12.71)*43.758); highp float s=q.y/2.3+h*3.; float h2=fract(sin(n0*12.71+floor(s)*78.23)*43.758); float ex=fract(r)-.5, es=fract(s)-.5, w=.012*exp2(uGl); float gr=DT(vec2(q.x*.9+h2*3.,q.y*.11),-.5).b; vec3 c=mix(a,b,h2*.85); c*=.86+.26*gr; float k=max(smoothstep(.465-w,.49+w,abs(ex)),smoothstep(.492-w*.2,.498+w*.2,abs(es))); c*=1.-.45*k; bump=vec3(smoothstep(.36,.5,abs(ex))*sign(ex),0.,0.)*.4+vec3(gr-.5,0.,0.)*.12; gls=.5; return c; }
  if(p==3){ vec3 e=textureLod(uCell,q*.42,uGl-1.25).xyz; float k=smoothstep(.03,.24,e.x); vec3 c=mix(b*.74,mix(a,b,n2.r*.9),k); bump=vec3(.5-e.yz,0.)*.799*(1.-smoothstep(.2,.42,e.x)); gls=.34; return c; }
  if(p==4){ vec3 e=textureLod(uCell,q*.27+.13,uGl-1.89).xyz; vec3 c=mix(a,b,smoothstep(.4,.6,n1.r)); c*=mix(.86,1.,smoothstep(.0,.2,e.x)); bump=vec3(.5-e.yz,0.)*.461; gls=.26; return c; }
  if(p==6){ highp vec2 f=abs(fract(q)-.5); float l=max(f.x,f.y), w=.0045*exp2(uGl)+.004, k=smoothstep(.47-w,.47+w,l); highp vec2 id=floor(q); float h=fract(sin(dot(id,vec2(12.7,78.2)))*437.5); vec3 c=mix(a,b,h); float pu=.5+.5*sin(uTm*1.6-(id.x+id.y)*.55); c=mix(c,uGlow,k*(.35+.4*pu)); emi=k*(.25+.4*pu); gls=.6; return c; }
  vec3 c=mix(a,b,smoothstep(.42,.58,n1.r)); c*=.95+.1*n2.g; bump=vec3(n2.g-.5,n1.g-.5,0.)*.3; gls=.18; return c; }
void main(){ highp vec2 uv=(vW.xy-uFR.xy)*uFR.zw; vec4 f=texture(uF0,uv); ${top?(cut?'if(f.r<.6||f.b>.42) discard;':''):'int k=int(vD.x+.5); if(k==1&&f.b>.5&&vW.z>-.2) discard;'}
  highp vec3 N=${top?'vec3(0.,0.,1.)':'normalize(vN)'}; vec3 c=vec3(0.), bm=vec3(0.); float g=.22, e=0., ao=1.; vec4 l=texture(uF1,uv), wf=fwidth(f), n2=DT(vW.xy*.21+.37,-2.25), v=l+(n2.r-.5)*.17*step(.04,l)*step(l,vec4(.96)), w=fwidth(v)*.8+.004; above(vW.xy);
  ${top?'':'bool soil=(k==1||k==2||(k==4&&vD.w<.5))&&(k==4||vD.w<.5)&&(-vW.z>(k==2?.08:.21)); if(!soil)'}{ vec4 n1=DT(vW.xy*.095,-3.4), a=smoothstep(.5-w,.5+w,v); highp vec2 px=uFR.zw/uGp.w;
    // the highest kind of ground that covers everything here comes first; the ones underneath are never painted
    int s=0; if(uNl>1&&a.x>.998) s=1; if(uNl>2&&a.y>.998) s=2; if(uNl>3&&a.z>.998) s=3; if(uNl>4&&a.w>.998) s=4; c=kind(s,n1,n2); bm=bump; g=gls; e=emi;
    vec4 near=step(.36,v)*step(v,vec4(.62)); if(uNl>1&&dot(near,vec4(1.))+dot(a*(1.-step(.998,a)),vec4(1.))>0.){ vec4 lx=textureLod(uF1,uv+vec2(px.x,0.),0.), ly=textureLod(uF1,uv+vec2(0.,px.y),0.);
      for(int i=max(s,1);i<uNl;i++){ float y=v[i-1]; if(y<=.36) continue; float A=a[i-1], rim=A*(1.-smoothstep(.5,.62,y)); vec3 gr=vec3(vec2(lx[i-1]-l[i-1],ly[i-1]-l[i-1])*uGp.w,0.);
        if(i==s){ c*=1.+.1*rim; bm-=gr*(rim*.9); continue; }
        float under=smoothstep(.36,.5,y)*(1.-A); c*=1.-.2*under; if(A>0.){ vec3 q=kind(i,n1,n2); c=mix(c,q*(1.+.1*rim),A); bm=mix(bm,bump,A); g=mix(g,gls,A); e=mix(e,emi,A); } bm-=gr*(rim*.9+under*.25); } }
    // the earth path runs up to the paving and goes under its rim
    if(f.a>.3){ float w2=wf.a*.8+.004, pa=smoothstep(.5-w2,.5+w2,f.a), pe=smoothstep(.385-w2,.385+w2,f.a), cv=1.-min(dot(a,uCv)+uGp.z*(1.-a.x)*(1.-a.y)*(1.-a.z)*(1.-a.w),1.); pa*=cv; pe*=cv; vec2 gp=vec2(0.); if(f.a<.66) gp=vec2(textureLod(uF0,uv+vec2(px.x,0.),0.).a-f.a,textureLod(uF0,uv+vec2(0.,px.y),0.).a-f.a)*uGp.w; vec3 pc=mix(uPa,uPa*.93,smoothstep(.45,.6,n2.r)); pc*=mix(.93,1.03,smoothstep(.02,.2,textureLod(uCell,vW.xy*.55,uGl-.86).x)); c=mix(mix(c,uPe,pe),pc,pa); bm=mix(bm,vec3(0.),pe)+vec3(gp,0.)*(pe*(1.-smoothstep(.5,.66,f.a)))*.75; g=mix(g,.24,pe); e*=1.-pe; }
    ao=${top?'gS.g':'vW.z>-.1?gS.g:1.'}; }
${top?'':`  if(k==1||k==2||(k==4&&vD.w<.5)){ float dz=-vW.z, sand=k==4?0.:vD.w; float lip=k==2?.075:.155+.03*sin(vD.z*7.)+.02*sin(vD.z*17.+1.); if(sand<.5&&dz>lip){ float t=clamp((dz-.17)/(uGp.x-.17),0.,.999)*3.+(DT(vec2(vD.z*.06,.3),-4.).r-.5)*.5; vec3 s=t<1.?uSo[0]:t<2.?uSo[1]:uSo[2]; float ft=fract(t); s*=.9+.14*smoothstep(0.,.3,ft)*(1.-smoothstep(.75,1.,ft)); s*=.92+.16*DT(vec2(vD.z*.22,dz*.9),-.15).g; c=s; g=.3; bm=vec3(0.); e=0.; if(k==2) c=uSo[1]*.82; ao=mix(.95,.62,clamp(dz/uGp.x,0.,1.)); }
    if(sand>=.5){ float wt=smoothstep(.3,.44,dz); c=mix(c,c*vec3(.74,.69,.62),wt); g=mix(g,.75,wt*.8); } }
  if(k==4){ float t=vD.w; if(t>=.5){ float n=DT(vec2(vD.z*.16,vW.z*.5),-1.).r, h=vW.z; if(h>.012){ c=mix(uSo[0],uSo[1],n)*(1.+.25*(DT(vec2(vD.z*.4,vW.z*1.1),.14).g-.5)); bm=vec3(n-.5,.5-n,0.)*1.4; g=.3; c*=mix(1.,.05,smoothstep(.35,.95,h)); ao=mix(.8,1.,smoothstep(0.,.3,h)); } } else c*=1.-smoothstep(.25,1.2,-vW.z); }
  if(uGp.y>1.5&&k==2){ float dz=-vW.z; if(dz>.075){ highp float r=dz/.19, q=vD.z/.42+.5*mod(floor(r),2.); vec3 s=mix(uSo[0],uSo[1],fract(sin(floor(r)*12.7+floor(q)*78.2)*43.7)*.6); float jr=abs(fract(r)-.5), jq=abs(fract(q)-.5); s*=1.-.26*max(smoothstep(.40,.49,jr),smoothstep(.45,.495,jq)); s*=.88+.24*DT(vec2(vD.z*.22,dz*.9),-.15).g; float wl=smoothstep(uGp.x-.34,uGp.x-.05,dz); c=mix(s,uSo[2],wl*.75); g=mix(.28,.7,wl); ao=mix(1.,.72,clamp(dz/uGp.x,0.,1.)); } }
  if(uGp.y>.5&&uGp.y<1.5&&k==1) c*=mix(1.,.55,smoothstep(.3,uGp.x,-vW.z));
`}  N=normalize(N+bm*(N.z>.3?1.:.4)); highp float zd=zdist(vW);
  vec3 r=lit(c,N,vW,g,e,ao); o=vec4(tone(fog(r,vW,zd)),coc(zd)); }`;
  // the picture from above. Near what blocks the sun the edge of a shadow is crisp, farther away it melts, as under a big soft lamp.
  // red: the top of the ground; blue: the sea; alpha: rivers; green: the shade in the corners
  const FBK=R3.HEAD+`in vec2 v; out vec4 o; uniform highp sampler2D uDp; uniform sampler2D uF0,uF2; uniform sampler2DShadow uS0; uniform mat4x3 uM0; uniform vec4 uBR,uFR,uBk; uniform vec4 uBz;
vec2 disc(int i,float n){ float r=sqrt((float(i)+.5)/n), a=float(i)*2.39996; return vec2(cos(a),sin(a))*r; }
float soft(vec3 w){ vec3 q=uM0*vec4(w,1.); vec2 e=abs(q.xy-.5); if(max(e.x,e.y)>.494||q.z>1.) return 1.; q.z-=.0012; float zb=0., n=0.; for(int i=0;i<16;i++){ float z=textureLod(uDp,q.xy+disc(i,16.)*uBk.x,0.).r; if(z<q.z){ zb+=z; n+=1.; } } if(n<.5) return 1.;
  float r=clamp((q.z-zb/n)*uBk.y,uBk.z,uBk.x), s=0.; for(int i=0;i<32;i++) s+=texture(uS0,vec3(q.xy+disc(i,32.)*r,q.z)); return s*.03125; }
// a smooth curve through the coarse grid
vec4 cubic(sampler2D t,vec2 u){ vec2 z=vec2(textureSize(t,0)), p=u*z-.5, f=fract(p); p-=f; vec2 f2=f*f, f3=f2*f, w0=(1.-f)*(1.-f)*(1.-f)/6., w1=(4.-6.*f2+3.*f3)/6., w3=f3/6., w2=1.-w0-w1-w3; vec2 g0=w0+w1, g1=w2+w3, a=(p-.5+w1/g0)/z, b=(p+1.5+w3/g1)/z; return (texture(t,a)*g0.x+texture(t,vec2(b.x,a.y))*g1.x)*g0.y+(texture(t,vec2(a.x,b.y))*g0.x+texture(t,b)*g1.x)*g1.y; }
void main(){ vec2 p=uBR.xy+v/uBR.zw, u=(p-uFR.xy)*uFR.zw; vec4 f=texture(uF0,u); o=vec4(1.); o.g=cubic(uF2,u).r; o.r=soft(vec3(p,0.)); if(uBz.x<0.&&f.r<.62) o.b=soft(vec3(p,uBz.x)); if(f.b>.2) o.a=soft(vec3(p,uBz.y)); }`;
  const FWT=R3.FHEAD+R3.LIGHT.replace('/*SUN*/',R3.SUNP+SUNG)+`in highp vec3 vW; in highp vec3 vN; in highp vec4 vD; out vec4 o; uniform sampler2D uF0,uF2; uniform highp vec4 uFR,uFl; uniform vec3 uW1,uW2,uW3;
void main(){ highp vec2 uv=(vW.xy-uFR.xy)*uFR.zw, p=vW.xy; vec4 f=texture(uF0,uv); int k=int(vD.x+.5); highp float t=uTm; if(k==5&&(f.b<.4||f.r<.5)) discard; vec3 c; float foam=0.; highp vec3 N=normalize(vN);
  float a1=texture(uDet,p*.062+vec2(t*.0085,t*.005)).a, a2=texture(uDet,p*.071+vec2(-t*.006,t*.0095)+.43).a, br=texture(uDet,p*.05+vec2(t*.004,-t*.003)).r; float net=(1.-smoothstep(.0,.13,a1))*.55+(1.-smoothstep(.0,.1,a2))*.45;
  if(k==7){ float sw=texture(uF2,uv).g, thr=mix(.47,.17,smoothstep(.4,.72,sw)), q=clamp((thr-f.g)/thr,0.,1.);
    c=mix(uW1,uW2,smoothstep(.0,.55,q)); c=mix(c,uW3,smoothstep(.5,1.,q)*.8); c+=net*mix(.17,.05,smoothstep(.1,.9,q))*vec3(.8,1.,1.); c*=.95+.1*br;
    float n=texture(uDet,p*.19+vec2(t*.01,0.)).r, e=q+(n-.5)*.16; float z=e+.018*sin(t*1.3+n*8.); if(z<.075){ float lace=textureLod(uDet,p*.21+vec2(t*.006,-t*.004),0.).a, rim=1.-smoothstep(.012,.026,abs(z-.046)); foam=max(rim,(1.-smoothstep(.03,.06,z))*(.2+.62*(1.-smoothstep(.02,.2,lace)))); c=mix(c,vec3(.62,.80,.72),(1.-smoothstep(.0,.07,z))*.45); } float bd=fract(e*4.2+t*.13+(n-.5)*.5); foam=max(foam,smoothstep(.9,.95,bd)*(1.-smoothstep(.97,1.,bd))*(1.-smoothstep(.16,.62,e))*step(.42,texture(uDet,p*.13+3.).r)*.75); }
  else { float q=clamp((f.b-.5)*2.,0.,1.); vec2 fl=normalize(vec2(uFl.xy)), pr=vec2(-fl.y,fl.x); if(k==6){ q=.6; float s=texture(uDet,vec2(vD.z*.5,vW.z*.7+t*.55)).b; c=mix(uW1,vec3(1.),.25+.55*smoothstep(.45,.62,s)); foam=smoothstep(.62,.7,s)*.8; } else { c=mix(uW1,uW2,smoothstep(0.,.8,q)); c+=net*.13; highp vec2 hfl=vec2(fl), hpr=vec2(pr); highp float al=dot(p,hfl), ac=dot(p,hpr)+.12*sin(al*1.1-t*.8); float st=texture(uDet,vec2(al*.05-t*.055,ac*.72)).r, s2=texture(uDet,vec2(al*.066-t*.08,ac*.98+.37)).r; foam=max(smoothstep(.686,.714,st)*.85,smoothstep(.698,.726,s2)*.6)*uFl.z*smoothstep(.14,.4,q); float n=texture(uDet,p*.2+vec2(t*.012,0.)).r; foam=max(foam,1.-smoothstep(.05,.09,q+(n-.5)*.16)); } }
  N=normalize(N+vec3(a1-.5,a2-.5,0.)*.16); highp vec3 E=uEye-vW, V=E*inversesqrt(dot(E,E)); above(p); float s=k==7?gS.b:gS.a; if(s>.004&&uCl.y>.5) s=min(s,sunMove(vW+vec3(0.,0.,.035))); float ck=s>.01&&uCl.x>0.?1.-uCl.x*smoothstep(.5,.66,texture(uDet,vW.xy*.021+vec2(t*.006,t*.0025)).r):1.; s*=ck; float nv=max(dot(N,V),0.), f1=1.-nv, f2=f1*f1, F=.03+.97*f2*f2*f1;
  vec3 L=c*(mix(uGnd,uSky,.8)*.75+uSunC*(.32+.36*s)); L=mix(L,vec3(1.6)*(uSky*.6+uSunC*(.25+.35*s)),clamp(foam,0.,1.)*.92);
  if(s>.01){ highp vec3 H=normalize(uSun+V); highp float nh=max(dot(N,H),0.); if(nh>.7){ highp float x2=nh*nh, x4=x2*x2, x8=x4*x4, x16=x8*x8, x32=x16*x16, x64=x32*x32, x128=x64*x64; L+=uSunC*(x128*x128)*2.6*s; } }
  L+=uSky*F*.7; highp float zd=zdist(vW); o=vec4(tone(fog(L,vW,zd)),coc(zd)); }`;
  // the sky behind everything: a soft gradient, or the deep night of the dream with its ringed planet
  const FSK=R3.HEAD+`in vec2 v; out vec4 o; uniform vec3 uC0,uC1,uC2; uniform vec4 uSk; uniform vec2 uPn; float h(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
void main(){ vec2 q=vec2(v.x*uSk.y,v.y); float y=1.-v.y; vec3 c=mix(mix(uC0,uC1,smoothstep(0.,.75,y)),uC2,smoothstep(.35,1.,y)); float t=uSk.z;
  if(uSk.x>1.5){ vec2 d=vec2(v.x-.22,v.y-.7); c+=vec3(.42,.13,.3)*exp(-dot(d,d)*7.)*.55; d=vec2(v.x-.85,v.y-.3); c+=vec3(.1,.34,.45)*exp(-dot(d,d)*6.)*.5;
    for(int i=0;i<3;i++){ float s=9.+float(i)*8.; vec2 g=q*s+uPn*(1.+float(i)*.6), id=floor(g), r=fract(g)-.5; float k=h(id+float(i)*17.); if(k>.72){ vec2 e=vec2(h(id+3.1)-.5,h(id+7.7)-.5)*.7; float w=length(r-e), tw=.6+.4*sin(t*(1.+k*3.)+k*40.); c+=vec3(1.,.96,.9)*smoothstep(.055+.03*k,.0,w)*tw*(.9-.22*float(i)); } }
    // the planet, its bands, its ring in front and behind
    vec2 pc=vec2(uSk.y*.82,.8)-uPn*.03; vec2 e=q-pc; float R=.135, w=length(e); float ca=cos(.35), sa=sin(.35); vec2 rr=vec2(e.x*ca-e.y*sa,e.x*sa+e.y*ca); float ring=length(vec2(rr.x,rr.y*4.4))/R; float rg=smoothstep(1.45,1.5,ring)*(1.-smoothstep(2.05,2.1,ring)); rg*=.75+.25*sin(ring*24.); bool front=rr.y<0.;
    c+=vec3(1.,.62,.45)*exp(-w*w*14.)*.14; if(!front) c=mix(c,vec3(1.,.84,.65),rg*.68); if(w<R+.004){ vec3 n=vec3(e/R,sqrt(max(0.,1.-dot(e,e)/(R*R)))); float l=pow(dot(n,normalize(vec3(-.55,.5,.7)))*.5+.5,2.); vec3 pb=mix(vec3(.96,.62,.46),vec3(1.,.82,.62),smoothstep(-.2,.2,sin(rr.y/R*9.+sin(rr.x/R*3.)*.4))); vec3 pl=pb*(.22+.9*l)+pow(l,24.)*.25; c=mix(c,pl,1.-smoothstep(R-.002,R+.002,w)); } if(front) c=mix(c,vec3(1.,.84,.65),rg*.68);
    float wv=v.y-.62-.16*sin(v.x*3.2+1.)-.04*sin(v.x*9.); c+=mix(vec3(.16,.34,.55),vec3(.45,.18,.46),v.x)*exp(-wv*wv*55.)*.3*smoothstep(R,R*2.6,w);
    float ph=fract(t*.07); if(ph<.09){ float u=ph/.09, sd=floor(t*.07); vec2 s0=vec2(h(vec2(sd,1.))*uSk.y*.7,.95-h(vec2(sd,2.))*.2), dr=normalize(vec2(.8,-.45)); vec2 z=q-(s0+dr*u*.55); float al=dot(z,dr), ac=abs(dot(z,vec2(-dr.y,dr.x))); c+=vec3(1.,.97,.9)*smoothstep(.0035,.0,ac)*smoothstep(-.14,0.,al)*step(al,0.)*(1.-u); } }
  o=vec4(c,uSk.w); }`;
  const VQ=R3.HEAD+'out vec2 v; void main(){ vec2 p=vec2(float((gl_VertexID<<1)&2),float(gl_VertexID&2)); v=p; gl_Position=vec4(p*2.-1.,1.,1.); }';
  const FSH=R3.HEAD+`in vec3 vW; in vec4 vD; uniform sampler2D uF0; uniform vec4 uFR; void main(){ if(vD.x<.5){ vec4 f=texture(uF0,(vW.xy-uFR.xy)*uFR.zw); if(f.r<.6||f.b>.42) discard; } }`;
  const VGT=VG.replace('out vec3 vN; out vec4 vD;','').replace('vN=aN; vD=aD;','');
  R3.EXTRA.push({key:'ground',vs:VGT,fs:FGD(1,0)},{key:'gedge',vs:VGT,fs:FGD(1,1)},{key:'gside',vs:VG,fs:FGD(0,0)},{key:'gbake',vs:VQ,fs:FBK},{key:'water',vs:VG,fs:FWT},{key:'sky',vs:VQ,fs:FSK},{key:'gshad',vs:VG,fs:FSH});
  let SMP=null;
  // taking the picture from above
  R3.hooks.bake.push((R,depth,hs)=>{ const gl=R.gl; if(!S||!F||!vb||!U) return; const b=F.br; if(!GS){ const t=R.tex(b.w,b.h), f=gl.createFramebuffer(); gl.bindFramebuffer(gl.FRAMEBUFFER,f); gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,t,0); GS={t,f}; } const p=R.use('gbake'); if(!p) return;
    if(!SMP){ SMP=gl.createSampler(); gl.samplerParameteri(SMP,gl.TEXTURE_COMPARE_MODE,gl.NONE); gl.samplerParameteri(SMP,gl.TEXTURE_MIN_FILTER,gl.NEAREST); gl.samplerParameteri(SMP,gl.TEXTURE_MAG_FILTER,gl.NEAREST); gl.samplerParameteri(SMP,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE); gl.samplerParameteri(SMP,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE); }
    gl.bindFramebuffer(gl.FRAMEBUFFER,GS.f); gl.viewport(0,0,b.w,b.h); gl.disable(gl.DEPTH_TEST); gl.disable(gl.CULL_FACE); gl.disable(gl.BLEND); R.bindT(0,depth); R.bindT(12,depth); gl.bindSampler(12,SMP); R.bindT(4,t0); R.bindT(6,t2); R.uv(p,'uM0',R.N0,12); R.uv(p,'uBR',U.br,4); R.uv(p,'uFR',U.fr,4); const w=2*hs; R.u4(p,'uBk',.17/w,3.2*hs*.085/w,.035/w,0); R.u4(p,'uBz',nSea?SEA:0,S.wz||-.14,0,0); gl.drawArrays(gl.TRIANGLES,0,3); gl.bindSampler(12,null); R.bindT(12,null); });
  R3.hooks.before.push(R=>{ const gl=R.gl; if(!S||!F||!vb||!U||!GS) return; gl.disable(gl.CULL_FACE); gl.bindVertexArray(vb.vao); const C=R.cam, gl_=Math.log2(256*C.vh/(C.s*S3*SE*R.H)); R.bindT(4,t0); R.bindT(5,t1); R.bindT(7,GS.t);
    const part=(key,a,n)=>{ if(!n) return; const p=R.use(key); if(!p) return; R.setCam(p,C.VP); R.setLight(p); R.uv(p,'uFR',U.fr,4); R.uv(p,'uBR',U.br,4); R.uv(p,'uA',U.A,3); R.uv(p,'uB',U.Bc,3); R.uv(p,'uPt',U.P,1); R.uv(p,'uCv',U.cv,4); R.ui(p,'uNl',U.nl); R.uv(p,'uPa',U.pa,3); R.uv(p,'uPe',U.pe,3); R.uv(p,'uSo',U.so,3); R.u4(p,'uGp',S.city?-(S.wz||-.14):F.dep,S.city?2:S.space||S.sky?1:0,U.bc,RS); R.uv(p,'uGlow',U.gl,3); R.u1(p,'uGl',gl_); gl.drawElements(gl.TRIANGLES,n,vb.it,a*vb.ib); R.stat.t+=n/3; R.stat.d++; };
    part('ground',0,nFull); part('gedge',nFull,nTop-nFull); part('gside',nTop,vb.n-nTop); gl.bindVertexArray(null); gl.enable(gl.CULL_FACE); });
  R3.hooks.ground.push(R=>{ const gl=R.gl; if(!F||!wb||!wb.n||!U||!GS) return; const p=R.use('water'); if(!p) return; R.setCam(p,R.cam.VP); R.setLight(p); R.bindT(4,t0); R.bindT(6,t2); R.bindT(7,GS.t); R.uv(p,'uFR',U.fr,4); R.uv(p,'uBR',U.br,4); R.u4(p,'uFl',F.flow[0],F.flow[1],S.still?0:S.city?.34:1,0); R.uv(p,'uW3',U.w3,3); gl.bindVertexArray(wb.vao); if(nW){ R.uv(p,'uW1',U.w1,3); R.uv(p,'uW2',U.w2,3); gl.drawElements(gl.TRIANGLES,nW,wb.it,0); } if(nSea){ R.uv(p,'uW1',U.s1,3); R.uv(p,'uW2',U.s2,3); gl.drawElements(gl.TRIANGLES,nSea,wb.it,nW*wb.ib); } gl.bindVertexArray(null); });
  R3.hooks.sky.push(R=>{ const gl=R.gl, e=R.env; if(!S||!U||!(S.space||S.sky||S.flat)) return; const p=R.use('sky'); if(!p) return; gl.depthMask(false); gl.disable(gl.CULL_FACE); R.uv(p,'uC0',U.c0,3); R.uv(p,'uC1',U.c1,3); R.uv(p,'uC2',U.c2,3); R.u4(p,'uSk',S.space?2:1,R.cam.vw/R.cam.vh,e.t||0,S.space?.25:.9); R.u2(p,'uPn',(R.cam.T[0]-R.cam.T[1])*.035,-(R.cam.T[0]+R.cam.T[1])*.03); gl.drawArrays(gl.TRIANGLES,0,3); gl.depthMask(true); gl.enable(gl.CULL_FACE); });
  // the ground throws its own shadow (cliffs on the beach, walls of the mine)
  const shadow=()=>{ const gl=gl_(); if(!vb||!U) return; const p=R3.use('gshad'); if(!p) return; R3.uv(p,'uVP',R3.M0,16); R3.bindT(4,t0); R3.uv(p,'uFR',U.fr,4); gl.disable(gl.CULL_FACE); gl.bindVertexArray(vb.vao); gl.drawElements(gl.TRIANGLES,vb.n,vb.it,0); gl.bindVertexArray(null); gl.enable(gl.CULL_FACE); };

  // ---------- small things growing on the ground ----------
  R3.lathe('blade',[[.024,0],[.018,.1],[0,.2]],3); R3.ball('dot',6,4);
  R3.weld('tuft',[[0,0,1,0,0],[.045,.01,.78,.5,.3],[-.04,.02,.84,-.5,.35],[.01,-.045,.72,.1,-.5]].map(([x,y,k,ry,rx])=>({g:'blade',s:[1.35,1.35,k],t:[x,y,0],ry,rx,w:k>.8?1:0,up:.5})));
  R3.weld('flower',[{g:'blade',s:[.6,.6,.8]},...[0,1,2,3,4].map(k=>({g:'dot',s:[.052,.036,.018],rz:k*TAU/5,t:[Math.cos(k*TAU/5)*.05,Math.sin(k*TAU/5)*.05,.155]})),{g:'dot',s:[.028,.028,.02],t:[0,0,.17],w:1}]);
  R3.weld('sprig',[{g:'blade',s:[.7,.7,1.1],ry:.25},{g:'dot',s:[.034,.034,.034],t:[.05,0,.2],w:1}]);
  function scatter(pen,s){ if(s.fly) return; const L=s.L, I=TERR.grid(L), r=seeded(L.id*97+13), f=F, Gc=Object.assign({},GROUND,B.ground||{}), free=(x,y)=>f.at4(f.u0,3,x,y)<.2&&f.at4(f.u0,0,x,y)>.72&&f.at4(f.u0,2,x,y)<.2; pen.push();
    for(let j=0;j<I.H;j++) for(let i=0;i<I.W;i++){ const ch=I.at(i,j); if(ch==='.'||ch==='w'||ch==='o') continue; const t=ch==='f'||ch==='G'?'g':ch, n=ch==='f'?6:t==='g'||t==='m'?3:2;
      for(let k=0;k<n;k++){ const x=i+.08+r()*.84, y=j+.08+r()*.84, v=r(), a=r()*TAU, z=r(); if(!free(x,y)||f.u2[(Math.floor((y-f.y0)*RS)*f.nx+Math.floor((x-f.x0)*RS))*4]<204) continue; pen.push().at(x,y,0).rz(a);
        if(s.space){ if(t==='g'||t==='m'){ if(v<.12&&B.sprout){ const q=B.sprout, c=q[(k+i+j)%q.length]; pen.c(mix(Gc[t][2],Gc[t][1],.4),.4).sway(-1.2).geo('sprig',0,0,0,1.7,1.7,.9+z*.4,c).sway(0).glow(.08,0,.2,.2,c,.4); } else if(v<.72) pen.c(mix(Gc[t][1],Gc[t][2],.55),.3).sway(-1.4).geo('tuft',0,0,0,1.1,1.1,.75+z*.5,mix(Gc[t][0],B.tuft||Gc[t][0],.42)).sway(0); }
          else if(t==='s'||t==='d'){ if(v<.12) pen.c(mix(Gc[t][2],Gc[t][1],.45),.3).sph(0,0,.0,.05+z*.05,.045+z*.03,.03); else if(v<.4&&B.sprout) pen.c(B.sprout[k%B.sprout.length],.9,.15).cyl(0,0,0,.028,.004,.13,.006); } }
        else if(t==='g'||t==='m'){ if(ch==='f'&&k>1){ pen.c(['#ffffff','#ffe066','#ff9eb1','#c7a6ff','#ff8f6b'][(k+i+j*2)%5],.35).sway(-1.6).geo('flower',0,0,0,1.15,1.15,.95+z*.35,'#ffc93a').sway(0); } else pen.c(mix(Gc[t][1],Gc[t][2],.55),.28).sway(-1.5).geo('tuft',0,0,0,1,1,.75+z*.5,mix(Gc[t][0],'#ffffff',.12)).sway(0); }
        else if((s.city||s.flat)&&(t==='s'||t==='p'||t==='r')){ if(t==='s'&&v<.3) pen.c('#cdb184',.2).sph(0,0,.004,.022+z*.02,.02+z*.012,.012); }
        else if(t==='s'){ if(v<.09) pen.c('#ff8d78',.4).geo('star5',0,0,0,.11,.11,.05); else if(v<.2) pen.c('#fff3e4',.55).geo('shell',0,0,0,.09); else if(v<.34) pen.c('#d9bd8c',.2).sph(0,0,0,.035,.028,.018); }
        else if(t==='r'||t==='d'){ if(v<.55) pen.c(mix(Gc[t][2],Gc[t][0],z*.6),.3).sph(0,0,.012,.045+z*.045,.04+z*.03,.03+z*.02); }
        pen.pop(); } }
    // the trails have their grass too
    if(!s.city&&!s.flat) for(const T of s._trails||[]){ if(T.g==='s'||T.g==='p'||T.g==='r') continue; const q=seeded(T.seed+3), gc=Gc[T.g]||Gc.g; for(let u=.4;u<26;u+=.3){ const vv=(q()<.5?-1:1)*(.5+q()*.55), x=T.ax?T.b0+T.ax*u:T.c+vv, y=T.ay?T.b0+T.ay*u:T.c+vv, z=q(), fl=q()<.16; if(!free(x,y)) continue; pen.push().at(x,y,0).rz(q()*TAU); if(fl&&!s.space) pen.c(['#ffffff','#ffe066','#ff9eb1'][(u*10|0)%3],.35).sway(-1.6).geo('flower',0,0,0,1.15,1.15,1,'#ffc93a').sway(0); else pen.c(mix(gc[1],gc[2],.55),.28).sway(-1.5).geo('tuft',0,0,0,1,1,.75+z*.5,B.tuft||mix(gc[0],'#ffffff',.12)).sway(0); pen.pop(); } }
    // under the floating islands hang rocks and crystals
    if((s.space||s.sky)&&!s.flat){ const q=seeded(s.id*31+5); for(const c of f.coast) for(let i=0;i<c.p.length;i+=3){ const p=c.p[i], n=c.p.length, a=c.p[(i+n-1)%n], b=c.p[(i+1)%n]; let dx=b[0]-a[0], dy=b[1]-a[1]; const l=Math.hypot(dx,dy)||1, nx=dy/l, ny=-dx/l; if(nx+ny<-.2) continue; const L2=.5+q()*1.1, w=.2+q()*.2, x=p[0]-nx*w*.8, y=p[1]-ny*w*.8, z=-f.dep+.12; pen.c(mix(B.soil[2],'#1a1030',s.space?.25+q()*.2:q()*.12),.3).push().at(x,y,z).rx(Math.PI).cyl(0,0,0,w,.03,L2,.02).pop(); if(s.space&&B.sprout&&q()<.22) pen.c(B.sprout[i%B.sprout.length],.9,.7).push().at(x,y,z-L2*.94).rx(Math.PI).cyl(0,0,0,.05,.01,.18,.01).pop().glow(x,y,z-L2,.3,B.sprout[i%B.sprout.length],.4); } }
    pen.pop(); }
  return {build,shadow,scatter,get F(){ return F; },SEA,contour,ss,nz};
})();
