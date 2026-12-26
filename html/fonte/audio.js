// ===== Marina — music and sound =====
// The same band as in the app, playing here and now: the samples of nostalgia.sf2 (banda.bin), the tables of who plays what and how loud
// (banda.json, both written by tools/musica/pagina.py) and the scores of tools/musica/partituras. A song is never a recording that has to be
// downloaded: a workshop of its own (another thread) plays the score note by note, with the room, the echo and the tape of the studio, and
// hands over half a second at a time, always a little ahead of the ears. The picture never waits for a sound, and a slow picture never makes
// the band stumble. The interface plays rubber mallets and wood, always on the five notes of the piece that is on.
const BANDA=/*BANDA*/null;
const OFICINA=function(T,bin,BOOK){ // the workshop: it lives in a worker, or here when a page may not have one
  const SR=32000, HOP=16000, LAP=64, B=32, at=[]; { let p=0; for(const s of T.smp){ at.push(p); p+=Math.ceil(s[0]/20)*8; } }
  const DQ=[]; for(const s of [1,7,21,45,84,138,211,304,421,562,731,928,1157,1419,1715,2048]) for(const q of [.75,2.5,4.5,7]){ const v=Math.floor(s*q+.5); DQ.push(v,-v); }
  const hz=m=>440*Math.pow(2,(m-69)/12), PI2=2*Math.PI, DB=Math.LN10/20;
  // the arithmetic of QOA: sixty-four bits for each twenty numbers, and a small guesser that learns as it goes
  function unpack(i){ const s=T.smp[i], n=s[0], out=new Float32Array(n), G=s[3]/32768; let p=at[i], a=0, b=0, c=0, d=0, A=0, B=0, C=-8192, D=16384;
    for(let k=0;k<n;p+=8){ const hi=(bin[p]<<24|bin[p+1]<<16|bin[p+2]<<8|bin[p+3])>>>0, lo=(bin[p+4]<<24|bin[p+5]<<16|bin[p+6]<<8|bin[p+7])>>>0, tab=(hi>>>28)*8;
      for(let j=0,sh=57;j<20&&k<n;j++,sh-=3,k++){ const q=sh>=32?hi>>>(sh-32)&7:sh===30?((hi&1)<<2|lo>>>30)&7:lo>>>sh&7, r=DQ[tab+q]; let y=Math.floor((a*A+b*B+c*C+d*D)/8192)+r; y=y>32767?32767:y<-32768?-32768:y; const e=r>>4;
        A+=a<0?-e:e; B+=b<0?-e:e; C+=c<0?-e:e; D+=d<0?-e:e; a=b; b=c; c=d; d=y; out[k]=y*G; } } return out; }
  let seed=11; const rnd=()=>{ seed=(seed*16807)%2147483647; return seed/1073741823.5-1; };
  const NZ=(n,s)=>{ seed=s||11; const o=new Float32Array(n); for(let i=0;i<n;i++) o[i]=(rnd()+rnd()+rnd())*.33; return o; }, NOISE=NZ(SR*3,7);       // three dice: close to the bell of the real thing
  // ---------- filters ----------
  function lp1(x,f,sr){ const K=Math.tan(Math.PI*Math.min(f,sr*.46)/sr), b=K/(K+1), a=(K-1)/(K+1); let u=0, y=0; for(let i=0;i<x.length;i++){ const v=x[i]; y=b*(v+u)-a*y; u=v; x[i]=y; } return x; }
  function hp1(x,f,sr){ const K=Math.tan(Math.PI*f/sr), b=1/(K+1), a=(K-1)/(K+1); let u=0, y=0; for(let i=0;i<x.length;i++){ const v=x[i]; y=b*(v-u)-a*y; u=v; x[i]=y; } return x; }
  // [b0,b1,b2,a1,a2, two memories]: a low-pass, a band, a resonance
  function low(f,q,o){ const w=PI2*Math.min(f,SR*.46)/SR, al=Math.sin(w)/(2*q), c=Math.cos(w), n=1+al; o=o||[0,0,0,0,0,0,0]; o[0]=o[2]=(1-c)/2/n; o[1]=(1-c)/n; o[3]=-2*c/n; o[4]=(1-al)/n; return o; }
  function band(f,q,o){ const w=PI2*Math.min(f,SR*.45)/SR, al=Math.sin(w)/(2*q), n=1+al; o=o||[0,0,0,0,0,0,0]; o[0]=al/n; o[1]=0; o[2]=-al/n; o[3]=-2*Math.cos(w)/n; o[4]=(1-al)/n; return o; }
  function bell(f,q,db){ const a=Math.pow(10,db/40), w=PI2*f/SR, al=Math.sin(w)/(2*q), c=Math.cos(w), n=1+al/a; return [(1+al*a)/n,-2*c/n,(1-al*a)/n,-2*c/n,(1-al/a)/n,0,0]; }
  function high(f){ const K=Math.tan(Math.PI*f/SR), b=1/(K+1); return [b,-b,0,(K-1)/(K+1),0,0,0]; }
  function pass(o,x,a,b){ const c0=o[0], c1=o[1], c2=o[2], a1=o[3], a2=o[4]; let z=o[5], w=o[6]; for(let i=a;i<b;i++){ const s=x[i], y=c0*s+z; z=c1*s-a1*y+w; w=c2*s-a2*y; x[i]=y; } o[5]=z; o[6]=w; return x; }
  const all=(o,x)=>pass(o,x,0,x.length), swept=(x,f,make)=>{ let o=null; for(let i=0;i<x.length;i+=64){ o=make(f(i/SR),o); pass(o,x,i,Math.min(x.length,i+64)); } return x; };
  // what a faster reading would fold back is taken out first (cut: turns per sample)
  function thin(x,cut){ const H=24, h=new Float32Array(2*H+1); let sum=0; for(let i=-H;i<=H;i++){ const w=.42+.5*Math.cos(Math.PI*i/H)+.08*Math.cos(PI2*i/H), s=i?Math.sin(PI2*cut*i)/(Math.PI*i):2*cut; sum+=h[i+H]=s*w; } const o=new Float32Array(x.length), n=x.length; for(let i=0;i<n;i++){ let s=0; const a=Math.max(0,i-H), b=Math.min(n-1,i+H); for(let j=a;j<=b;j++) s+=x[j]*h[j-i+H]; o[i]=s/sum; } return o; }
  // samples made of several players beat against each other: a hand on the fader keeps them even
  function even(x,sr){ const w=Math.floor(.025*sr), n=x.length, c=new Float64Array(n+1); for(let i=0;i<n;i++) c[i+1]=c[i]+x[i]*x[i]; const e=new Float32Array(n); for(let i=0;i<n;i++){ const a=Math.max(0,i-w), b=Math.min(n,i+w); e[i]=Math.sqrt((c[b]-c[a])/(b-a))+1e-6; }
    const st=Math.min(Math.floor(.05*sr)+2*w,n-1), mid=to=>{ const q=[]; for(let i=st;i<to;i+=16) q.push(e[i]); q.sort((a,b)=>a-b); return q[q.length>>1]||e[st]; }, ref=mid(n), g=i=>Math.max(.35,Math.min(2.8,Math.pow(ref/e[i],.75))); const o=new Float32Array(n), g0=g(st); for(let i=0;i<n;i++) o[i]=x[i]*(i<st?g0:g(i));
    // the hand rests where the note is loud for most of its life: a short one, that is all beginning, ends up stronger or softer than a long one
    o.short=[]; for(let d=1000;d<n;d*=2) o.short.push(d<=st?1:Math.pow(mid(d)/ref,.75)); return o; }
  // ---------- the shelf: what has been unpacked or carved. What nobody has asked for in the longest time leaves first ----------
  const SH=new Map(); let size=0; const MAX=T.few?9e6:18e6; function keep(key,make){ let o=SH.get(key); if(o){ SH.delete(key); SH.set(key,o); return o; } o=make(); SH.set(key,o); size+=o.x.length*4; for(const [k,q] of SH){ if(size<=MAX) break; if(k===key) break; SH.delete(k); size-=q.x.length*4; } return o; }
  // a sample ready to be read for ever: x (one empty number before, three after), n: where it ends, L: how much it goes back there, m: how strong it is in the loop
  function ring(i,bd,ev){ return keep('r'+i+'|'+bd+'|'+ev,()=>{ let x=unpack(i); const s=T.smp[i], l=s[1], sr=s[2]; let L=0, m=0, short=null; if(l<0){ if(bd) x=thin(x,.45/Math.pow(2,bd/2)); }
    else { L=x.length-l; if(bd||ev){ const need=ev?Math.floor(.03*sr):30, r=Math.ceil(need/L), y=new Float32Array(l+L*(1+2*r)); y.set(x); for(let k=1;k<=2*r;k++) y.set(x.subarray(l),l+L*k); let z=y; if(ev){ z=even(z,sr); short=z.short; } if(bd) z=thin(z,.45/Math.pow(2,bd/2)); x=z.subarray(0,l+L*(r+1)); } for(let k=x.length-L;k<x.length;k++) m+=Math.abs(x[k]); m/=L; }
    const n=x.length, o=new Float32Array(n+4); o.set(x,1); if(L) for(let k=0;k<3;k++) o[n+1+k]=x[n-L+k%L]; return {x:o,n,L,m,short}; }); }
  const briefly=(o,d)=>{ const S=o.short; if(!S||!S.length) return 1; const k=Math.log2(Math.max(1000,d)/1000), i=Math.floor(k), a=i<S.length?S[i]:1, b=i+1<S.length?S[i+1]:1; return a+(b-a)*(k-i); };
  const zone=(p,n)=>{ const Z=T.prog[p]; n=n<0?0:n>127?127:n; for(const z of Z) if(n<=z[1]) return z; return Z[Z.length-1]; };
  const player=(ins,song)=>{ const g=T.guests[song], q=g&&g[ins]; return q&&T.who[q]?q:ins; };
  function loud(k,n){ const L=T.gain[k]; if(!L) return 1; const a=L[0], b=L[1]; let i=0; if(n<=a[0]) return Math.pow(10,b[0])*2; if(n>=a[a.length-1]) return Math.pow(10,b[b.length-1])*2; while(n>a[i+1]) i++; return Math.pow(10,b[i]+(b[i+1]-b[i])*(n-a[i])/(a[i+1]-a[i]))*2; }
  // ---------- a voice: one note of a player, with all it needs to go on from where it stopped ----------
  // n: which note, d: how long the finger stays, v: how hard, G: how loud, come: the semitones it slides from, at: when it begins (numbers from now), most: nobody hears it after that
  const stroke=(o,G,at,rate)=>({q:[{x:o.x,n:o.n,L:0,p:0,r:rate,g:1}],raw:1,G,at,i:0,end:Math.ceil(o.n/rate)});
  function sing(w,n,d,v,G,come,at,most){ if(w.strings){ const z=54+4*Math.round((n-54)/4); return stroke(harp(z),G,at,Math.pow(2,(n-z)/12)*HR/SR); }
    const held=w.ring==null, z0=zone(w.p,n+(w.key||0)), f=hz(n), q=[[w.p,w.key||0,0,1]].concat(w.also||[]).map(k=>{ const m=n+k[1], z=zone(k[0],m), r=Math.pow(2,(z[3]+m*z[4]+k[2])/1200)*T.smp[z[2]][2]/SR, o=ring(z[2],r<=1.04?0:Math.min(6,Math.ceil(Math.log2(r)*2)),w.even?1:0); return {x:o.x,n:o.n,L:o.L,p:0,r,g:k[3],m:o.m,o}; });
    const dd=held&&w.short?Math.min(d,w.short):d, rel=w.r!=null?w.r:Math.min(.6,z0[7]*.6), V={q,raw:0,G,at,i:0,end:0,a:Math.max(.001,w.a!=null?w.a:held?.01:.002),life:0,fall:0,floor:100,out:1e9,slope:0,fade:most?.1:.012,e:0,trem:0,deep:0,vib:0,vhz:0,vin:0,come:come||0,ct:w.slide||.05,f:null,g:null,pl:0,ft:0,wah:w.wah||null,air:0,bp:null,ae:0,hz:f};
    if(held){ V.life=dd+rel*1.3+.02; V.out=dd; V.slope=60/rel; if(w.pluck) V.fall=10/w.pluck; } else { V.life=w.damp?Math.min(w.ring,d+w.damp*1.4):w.ring; const dec=w.fall?w.fall*100/60:z0[5]; if(dec>0){ V.fall=100/dec; V.floor=Math.min(100,z0[6]); } if(w.damp){ V.out=d; V.slope=60/w.damp; } }
    if(w.even) for(const k of q) k.g*=briefly(k.o,V.life*SR*k.r); if(most) V.life=Math.min(V.life,most); V.end=Math.floor(V.life*SR); if(w.trem){ V.trem=w.trem[0]; V.deep=w.trem[1]; } if(w.vib&&d>.3){ V.vib=w.vib[0]; V.vhz=w.vib[1]; V.vin=w.vib[2]; }
    V.ft=w.tone[0]+w.tone[1]*f+w.tone[2]*Math.min(v,1); if(w.wah){ V.f=band(w.wah[0],3.6); V.g=lowOne(500); } else if(w.pluck){ V.pl=1; V.f=low(V.ft+300,2.6); } else V.f=low(V.ft,.70711); if(w.breath){ V.air=w.breath*6*q[0].m*(w.forms?.75:1); V.bp=band(Math.min(8000,f*2.2),1.6); } return V; }
  const lowOne=f=>{ const K=Math.tan(Math.PI*f/SR), b=K/(K+1); return [b,b,0,(K-1)/(K+1),0,0,0]; };
  const tmp=new Float32Array(B), aux=new Float32Array(B); let ni=0;
  // adds what a voice sings between two moments of this half second; false when it has nothing more to say
  function run(V,out,to){ let a=V.at; if(a>=to){ V.at-=to; return true; }
    if(V.raw){ const q=V.q[0], x=q.x, G=V.G, r=q.r, n=q.n; let p=q.p; const b=Math.min(to,a+V.end-V.i); if(r===1){ let k=p|0; for(let i=a;i<b;i++) out[i]+=x[++k]*G; p+=b-a; } else for(let i=a;i<b;i++){ const k=p|0; if(k>=n) break; const f=p-k, u=x[k], s=x[k+1], t=x[k+2], y=x[k+3], c1=.5*(t-u), c2=u-2.5*s+2*t-.5*y, c3=.5*(y-u)+1.5*(s-t); out[i]+=(((c3*f+c2)*f+c1)*f+s)*G; p+=r; } q.p=p; V.i+=b-a; V.at=0; return V.i<V.end; }
    const Q=V.q, G=V.G; while(a<to){ const m=Math.min(B-(V.i&(B-1)),to-a,V.end-V.i); if(m<=0) return false; const t=(V.i+m)/SR;
      let bend=1; if(V.vib||V.come){ const u=(V.i+m*.5)/SR; let c=0; if(V.vib) c=V.vib*Math.max(0,Math.min(1,(u-V.vin*.5)/V.vin))*Math.sin(PI2*V.vhz*u); if(V.come){ const g=100*V.come*Math.exp(-u/V.ct*3); c+=g; if(g<.4&&g>-.4) V.come=0; } bend=Math.pow(2,c/1200); }
      for(let i=0;i<m;i++) tmp[i]=0; for(let k=0;k<Q.length;k++){ const q=Q[k], x=q.x, n=q.n, L=q.L, r=q.r*bend, g=q.g; let p=q.p; for(let i=0;i<m;i++){ if(p>=n){ if(!L) break; while(p>=n) p-=L; } const j=p|0, f=p-j, u=x[j], s=x[j+1], w=x[j+2], y=x[j+3], c1=.5*(w-u), c2=u-2.5*s+2*w-.5*y, c3=.5*(y-u)+1.5*(s-w); tmp[i]+=(((c3*f+c2)*f+c1)*f+s)*g; p+=r; } q.p=p; }
      let db=t>V.a?V.fall*(t-V.a):0; if(db>V.floor) db=V.floor; if(t>V.out) db+=V.slope*(t-V.out); if(db>72&&t>V.a) return false; let e=t<V.a?t/V.a:1; if(db>0) e*=Math.exp(-db*DB); if(t>V.life-V.fade) e*=Math.max(0,(V.life-t)/V.fade); if(V.trem) e*=1-V.deep*(.5-.5*Math.cos(PI2*V.trem*t)); let e0=V.e; const de=(e-e0)/m; V.e=e;
      if(V.pl) low(V.hz*1.3+300+(V.ft-V.hz*1.3)*Math.exp(-t/.075),2.6,V.f); else if(V.wah){ const w=V.wah; band(t<.06?w[0]+(w[1]-w[0])*t/.06:w[2]+(w[1]-w[2])*Math.exp(-(t-.06)/.1),3.6,V.f); for(let i=0;i<m;i++) aux[i]=tmp[i]*(e0+de*i); pass(V.g,aux,0,m); for(let i=0;i<m;i++) out[a+i]+=aux[i]*.25*G; }
      const o=V.f, c0=o[0], c1=o[1], c2=o[2], a1=o[3], a2=o[4], H=V.wah?G*2.2:G; let z=o[5], w=o[6]; for(let i=0;i<m;i++){ const s=tmp[i]*e0, y=c0*s+z; e0+=de; z=c1*s-a1*y+w; w=c2*s-a2*y; out[a+i]+=y*H; } o[5]=z; o[6]=w;
      if(V.air){ const ae=V.ae, k=V.air*G; V.ae+=(e-ae)*(1-Math.exp(-m/360)); if(ni+m>=NOISE.length) ni=0; for(let i=0;i<m;i++) aux[i]=NOISE[ni+i]; ni+=m; pass(V.bp,aux,0,m); const s=Math.min(1,V.i/(.03*SR))*k; for(let i=0;i<m;i++) out[a+i]+=aux[i]*(ae+(V.ae-ae)*i/m)*s; }
      V.i+=m; a+=m; if(V.i>=V.end) return false; } V.at=0; return true; }
  // a sample read at any speed, secs long
  function read(i,ct,secs){ const o=ring(i,0,0), n=Math.floor(secs*SR), y=new Float32Array(n), V={q:[{x:o.x,n:o.n,L:o.L,p:0,r:Math.pow(2,ct/1200)*T.smp[i][2]/SR,g:1}]}; const q=V.q[0], x=q.x; let p=0; for(let k=0;k<n;k++){ if(p>=q.n){ if(!q.L) break; while(p>=q.n) p-=q.L; } const j=p|0, f=p-j, u=x[j], s=x[j+1], w=x[j+2], z=x[j+3], c1=.5*(w-u), c2=u-2.5*s+2*w-.5*z, c3=.5*(z-u)+1.5*(s-w); y[k]=((c3*f+c2)*f+c1)*f+s; p+=q.r; } return y; }
  const end=(x,s)=>{ const m=Math.min(x.length,Math.floor(s*SR)); for(let i=0;i<m;i++) x[x.length-1-i]*=i/m; return x; }, whole=x=>{ const o=new Float32Array(x.length+4); o.set(x,1); return {x:o,n:x.length,L:0,m:0}; };
  // ---------- the drums, each stroke whole ----------
  const TUNED={conga:1,bongo:1,tom:1,surdo:1,scratch:1,drip:1,tri:1};
  const drum=(ins,m,d,v)=>{ const n=TUNED[ins]?ins==='tri'?(m<66?60:72):Math.round(m):0, l=ins==='whisper'?Math.max(1,Math.round((d||1)*2)/2):0; return keep('d'+ins+'|'+n+'|'+l+'|'+v,()=>whole(beat(ins,n,l,v))); };
  function beat(ins,m,d,v){ const mk=(s,f)=>{ const n=Math.floor(s*SR), o=new Float32Array(n); for(let i=0;i<n;i++) o[i]=f(i/SR,i); return o; };
    switch(ins){
      case 'swish': { const x=swept(NOISE.slice(3000,3000+Math.floor(.7*SR)),t=>1900+1700*Math.min(1,t/.16),(f,o)=>band(f,.6,o)); for(let i=0;i<x.length;i++){ const t=i/SR; x[i]*=Math.min(1,t/.08)*Math.exp(-Math.max(0,t-.1)/.1); } return x; }
      case 'scratch': { const src=read(T.more.scratch[0],6000+T.more.scratch[1],.6), n=Math.floor(({60:.24,62:.34,64:.15}[m]||.24)*SR), turns={60:1,62:2,64:.5}[m]||1, x=new Float32Array(n); let old=.02*SR; for(let i=0;i<n;i++){ const t=i/n, p=(.02+.11*(.5-.5*Math.cos(PI2*turns*t)))*SR, k=Math.floor(p); x[i]=src[k]+(src[k+1]-src[k])*(p-k)+.25*NOISE[k*2]*Math.abs(p-old); old=p; } all(band(1500,.55),x); for(let i=0;i<n;i++) x[i]*=Math.pow(Math.max(0,Math.sin(Math.PI*Math.min(1,i/n*1.02))),.4); return x; }
      case 'boom': { let ph=0; return mk(.62,t=>{ ph+=(47+95*Math.exp(-t/.022))/SR; return Math.tanh(1.6*Math.sin(PI2*ph))*Math.min(1,t/.0015)*Math.exp(-t/.2); }); }
      case 'cow8': return all(band(1500,.8),mk(.3,t=>(Math.sign(Math.sin(PI2*540*t))+.8*Math.sign(Math.sin(PI2*800*t)))*(.6*Math.exp(-t/.018)+.4*Math.exp(-t/.085))));
      case 'drip': { let ph=0; const f=hz(m); return mk(.3,t=>{ ph+=f*(1+.9*Math.min(1,t/.05))/SR; return Math.sin(PI2*ph)*Math.min(1,t/.003)*Math.exp(-t/.045); }); }
      case 'whisper': { const L=Math.max(1,d), n=Math.floor((L+.4)*SR), x=read(T.more.wind[0],6400+T.more.wind[1],n/SR); for(let i=0;i<n;i++) x[i]=x[i]*.6+NOISE[i%NOISE.length]*.5; swept(x,t=>t<L*.6?500+1300*t/(L*.6):t<L?1800-900*(t-L*.6)/(L*.4):900,(f,o)=>band(f,3,o)); for(let i=0;i<n;i++){ const t=i/SR; x[i]*=t<L*.4?t/(L*.4):Math.max(0,1-(t-L*.4)/(L*.6)); } return x; }
      case 'tri': { const op=m<66, fall=op?.17:.018; return end(mk(op?.55:.09,t=>{ let s=0; [[2570,.5,1.3],[4630,.8,1],[6890,1,.8],[9240,.6,.6],[11480,.35,.45]].forEach((q,k)=>{ s+=q[1]*Math.sin(PI2*q[0]*t+k)*Math.exp(-t/(fall*q[2])); }); return s*Math.min(1,t/.0008); }),.01); } }
    const w=T.kit[ins]; if(!w) return new Float32Array(64);
    if(w.skin){ const z=w.z[0], x=read(z[0],z[1]+m*z[2],w.ring); for(let i=0;i<x.length;i++) x[i]*=Math.exp(-i/SR/w.skin); return lp1(end(x,.01),w.tone*(.6+.8*Math.min(v,1)),SR); }
    let sum=null; for(const z of w.z){ const x=read(z[0],z[1]+(w.key+(w.tuned?m-w.tuned:0))*z[2],w.ring); if(z[3]) for(let i=0;i<x.length;i++) x[i]*=Math.min(1,i/SR/.001)*Math.pow(10,-Math.min(4,5/z[3]*Math.max(0,i/SR-.001))); if(!sum) sum=x; else for(let i=0;i<x.length;i++) sum[i]+=x[i]; }
    return all(low(w.tone*(.7+.5*Math.min(v,1)),.70711),end(sum,.01)); }
  // one string of a harp: the partials are there or not depending on where the finger pulls it, and the high ones leave first
  const HR=24000, harp=m=>keep('h'+m,()=>{ const f=hz(m), P=[[36,2.6],[60,1.7],[84,.75],[100,.4]]; let long=.4; for(let i=0;i<3;i++) if(m>=P[i][0]&&m<=P[i+1][0]) long=P[i][1]+(P[i+1][1]-P[i][1])*(m-P[i][0])/(P[i+1][0]-P[i][0]); const n=Math.floor(Math.min(4.2,long*3)*HR), o=new Float32Array(n);
    for(let k=1;k<25;k++){ const fk=f*k*Math.sqrt(1+.00006*k*k); if(fk>10800) break; const a=Math.sin(Math.PI*k*.31)/Math.pow(k,1.375), tau=long/(1+.42*(k-1)), w=PI2*fk/HR, q=Math.exp(-1/(tau*HR)), cw=Math.cos(w)*q, sw=Math.sin(w)*q, N=Math.min(n,Math.floor(tau*HR*7)); let re=Math.cos(k)*a, im=Math.sin(k)*a; for(let i=0;i<N;i++){ const r=re*cw-im*sw; im=re*sw+im*cw; re=r; o[i]+=im; } }
    for(let i=0;i<600;i++) o[i]+=.05*NOISE[i]*Math.exp(-i/HR/.004); const F=Math.floor(.4*HR); for(let i=0;i<36;i++) o[i]*=i/36; for(let i=0;i<F;i++) o[n-1-i]*=i/F; return whole(o); });
  // ---------- the room: a web of eight echoes whose lengths are prime numbers, so that no two of them ever fall in step (nativo/src/sala.hpp is the same one). It works at half the rate ----------
  const ROUND=4096, LONG=[733,911,1109,1321,1553,1801,2069,2377], SOFT=[67,79,127,167], DOOR=[97,181,293,409,547,701,881,1069];
  function velvet(sec,dark){ const ec=new Float32Array(8*ROUND), bl=new Float32Array(4*ROUND), dr=new Float32Array(ROUND), kp=LONG.map(n=>Math.pow(10,-3*n/(SR/2*sec))*.35355339), sd=LONG.map((n,i)=>Math.min(.32,dark*n/1500)*kp[i]), md=kp.map((k,i)=>k-2*sd[i]), st=DOOR.map((_,i)=>.25*Math.pow(.93,i)), M=ROUND-1, m=new Float64Array(8), v=new Float64Array(8); let at=0, lo=0;
    const cross=v=>{ for(let w=1;w<8;w*=2) for(let i=0;i<8;i++) if(!(i&w)){ const a=v[i], b=v[i+w]; v[i]=a+b; v[i+w]=a-b; } };
    return (x,L,R)=>{ for(let j=0;j<x.length;j++,at++){ let y=x[j]; lo+=.065*(y-lo); y-=lo; for(let k=0;k<4;k++){ const o=k*ROUND, b=bl[o+(at-SOFT[k]&M)], w=y+.62*b; y=b-.62*w; bl[o+(at&M)]=w; } dr[at&M]=y; for(let i=0;i<8;i++) m[i]=dr[at-DOOR[i]&M]*st[i]; cross(m);
        for(let i=0;i<8;i++){ const o=i*ROUND, t=at-LONG[i]; v[i]=md[i]*ec[o+(t&M)]+sd[i]*(ec[o+(t-1&M)]+ec[o+(t+1&M)]); } L[j]=.5*m[1]+v[0]-v[2]+v[4]-v[6]; R[j]=.5*m[6]+v[1]+v[3]-v[5]-v[7]; cross(v); for(let i=0;i<8;i++) ec[i*ROUND+(at&M)]=v[i]+m[i]; } }; }
  // the same room as one long echo (for the challenges, where the browser itself does the sums)
  function hall(sr,sec,dark){ const n=SR/2*sec|0, x=new Float32Array(n), l=new Float32Array(n), r=new Float32Array(n), k=SR/2/sr, N=Math.floor((n-1)/k); x[0]=1; velvet(sec,dark)(x,l,r); return [l,r].map(y=>{ const o=new Float32Array(N); let e=0; for(let i=0;i<N;i++){ const p=i*k, j=p|0; o[i]=y[j]+(y[j+1]-y[j])*(p-j); e+=o[i]*o[i]; } e=1/Math.sqrt(e); for(let i=0;i<N;i++) o[i]*=e; return o; }); }
  // the desk: four broad knobs (lows, body, voice, air), in dB
  function shelf(f,db,up){ const A=Math.pow(10,db/40), w=PI2*f/SR, c=Math.cos(w), al=Math.sin(w)*Math.SQRT1_2, q=2*Math.sqrt(A)*al, g=up?-1:1, n=A+1+g*(A-1)*c+q; return [A*(A+1-g*(A-1)*c+q)/n,g*2*A*(A-1-g*(A+1)*c)/n,A*(A+1-g*(A-1)*c-q)/n,-g*2*(A-1+g*(A+1)*c)/n,(A+1+g*(A-1)*c-q)/n,0,0]; }
  const knobs=k=>[shelf(170,k[0]),bell(480,.7,k[1]),bell(1900,.7,k[2]),shelf(5200,k[3],1)];
  // ---------- the studio: one song, half a second at a time ----------
  // FX: how much of the studio there is. 0: the band alone, as dry as it is written; 1: the room; 2: the room, the echo that crosses from side to side and the wide pads
  let ST=null, FX=T.fx|0;
  // a score read aloud: [when, who, which note, how long, how strong] one after the other
  function score(id){ const o=BOOK.build(id), names=[], ev=new Float64Array(o.events.length*5); o.events.sort((a,b)=>a.t-b.t).forEach((e,i)=>{ let k=names.indexOf(e.ins); if(k<0) k=names.push(e.ins)-1; ev.set([e.t,k,e.n||0,e.d||0,e.v||0],i*5); }); return {id,names,ev,dur:o.dur,spb:o.spb,tone:o.tone,pump:o.pump?1:0}; }
  function open(q){ if(!q.ev) q=Object.assign(score(q.id),q); const id=q.id, E=q.ev, names=q.names, dur=q.dur, bpm=60/q.spb, cal=q.cal||(T.cal||{})[id]||[1,0,0,0,0], P=T.place[id]||T.room;
    const parts={}, faders=(T.desk||{})[id]||{}, TE=Math.max(400,Math.round(.75*60/bpm*SR)), S={id,E,n:E.length/5,next:0,pos:0,voices:[],last:{},eq:[knobs(cal.slice(1)),knobs(cal.slice(1))],A:null,Bx:null,ep:0,ea:low(1500,.70711),eb:low(1500,.70711),duck:1,down:0,ch:new Float32Array(2048),cp:0,wet:FX>0?1:0,wide:FX>1?1:0,room:null,calm:99,last2:[0,0],top:[low(3000,.5),low(3000,.5)],env:0,h:1,keep:[new Float32Array(LAP),new Float32Array(LAP)],tones:[]};
    { const f=q.tone||3200; S.moves=names.includes('tone'); S.v=S.goal=f*1.3; S.slow=.1; }
    const from=q.from||0; while(S.next<S.n&&E[S.next*5]<from) S.next++; S.zero=-from; S.pos=0;
    const part=ins=>{ let p=parts[ins]; if(p) return p; const pn=player(ins,id), w=T.who[pn]||null, k=T.seat[ins]||[0,.2,0,0], a=(k[0]+1)*Math.PI/4; p=parts[ins]={ins,w,key:w?ins+'|'+pn:ins,buf:new Float32Array(HOP),used:false,g:Math.pow(10,(faders[ins]||0)/20),l:Math.cos(a)*1.414,r:Math.sin(a)*1.414,s:k[1],e:k[2],soft:k[3],fx:w?(w.hp?[high(w.hp)]:[]).concat((w.forms||[]).map(f=>bell(f[0],f[1],f[2]))):[]}; return p; };
    const soft=new Float32Array(HOP), send=new Float32Array(HOP), echo=new Float32Array(HOP), half=new Float32Array(HOP/2), wl=new Float32Array(HOP/2), wr=new Float32Array(HOP/2);
    S.piece=()=>{ const kicks=[], t0=S.pos/SR, L=new Float32Array(HOP+LAP), R=new Float32Array(HOP+LAP); L.set(S.keep[0]); R.set(S.keep[1]); const dl=L.subarray(LAP), dr=R.subarray(LAP), wet0=S.wet, wide0=S.wide; dl.fill(0); dr.fill(0); let anyS=false, anyE=false; const w1=S.wet=FX>0?Math.min(1,wet0+.34):Math.max(0,wet0-.34), u1=S.wide=FX>1?Math.min(1,wide0+.34):Math.max(0,wide0-.34), room=wet0>0||w1>0, wide=wide0>0||u1>0; soft.fill(0); if(room) send.fill(0); if(wide) echo.fill(0);
      // the notes that begin in this half second
      for(let g=0;g<4000;g++){ if(S.next>=S.n){ S.next=0; S.zero+=dur; } const k=S.next*5, t=S.zero+E[k]; if(t>=t0+.5) break; S.next++; const ins=names[E[k+1]], n=E[k+2], d=E[k+3], v=E[k+4], a=Math.max(0,Math.floor((t-t0)*SR)); if(ins==='tone'){ S.tones.push([t,n,d]); continue; } if(ins==='kick'||ins==='kick2') kicks.push(a);
        if(q.only&&!q.only.includes(ins)) continue; const p=part(ins), w=p.w, G=v*loud(p.key,n), lev=v<.24?.3:v<.5?.5:.85; let come=0; if(w&&(w.slide||w.glide)){ const L=S.last[ins], tied=L&&t>=L[0]&&t-L[0]<L[2]+(w.slide?.3:.09); come=tied?Math.max(-12,Math.min(12,L[1]-n)):w.slide?0:-w.glide; S.last[ins]=[t,n,d]; }
        const V=w?sing(w,n,d,lev,G,come,a):stroke(drum(ins,n,d,lev),G,a,1); V.part=p; S.voices.push(V); }
      let k=0; for(const V of S.voices){ const p=V.part; if(!p.used){ p.used=true; p.buf.fill(0); } if(run(V,p.buf,HOP)) S.voices[k++]=V; } S.voices.length=k;
      for(const ins in parts){ const p=parts[ins]; if(!p.used) continue; p.used=false; const x=p.buf; for(const f of p.fx) all(f,x); const g=p.g; if(p.soft){ anyS=true; for(let i=0;i<HOP;i++) soft[i]+=x[i]*g; continue; } const l=p.l*g, r=p.r*g, s=p.s*g, e=p.e*g; for(let i=0;i<HOP;i++){ const y=x[i]; dl[i]+=y*l; dr[i]+=y*r; if(room) send[i]+=y*s; } if(e&&wide){ anyE=true; for(let i=0;i<HOP;i++) echo[i]+=x[i]*e; } }
      // the pads step back for the kick, and pass through a wide, slow chorus
      if(anyS||S.sOn){ S.sOn=anyS; const ch=S.ch, M=2047; let c=0; for(let i=0;i<HOP;i+=64){ if(c<kicks.length&&kicks[c]<i+64){ while(c<kicks.length&&kicks[c]<i+64) c++; S.down=40; } const v0=S.duck; if(S.down>0){ S.duck+=((q.pump?.42:.62)-S.duck)*(1-Math.exp(-1/500/.012)); S.down--; } else S.duck+=(1-S.duck)*(1-Math.exp(-1/500/(q.pump?.11:.17))); const dv=(S.duck-v0)/64, u=wide0+(u1-wide0)*i/HOP, dry=.8+.42*(1-u), side=.62*u;
          if(wide){ const t=(S.pos+i)/SR, d0=(.0113+.003*Math.sin(PI2*.29*t))*SR, d1=(.0113+.003*Math.sin(PI2*.29*(t+.002)))*SR, e0=(.0171+.0038*Math.sin(PI2*.21*t))*SR, e1=(.0171+.0038*Math.sin(PI2*.21*(t+.002)))*SR; let cp=S.cp;
            for(let j=0;j<64;j++){ const y=soft[i+j]*(v0+dv*j); ch[cp&M]=y; const a=cp-(d0+(d1-d0)*j/64), ai=Math.floor(a), af=a-ai, b=cp-(e0+(e1-e0)*j/64), bi=Math.floor(b), bf=b-bi; dl[i+j]+=y*dry+(ch[ai&M]*(1-af)+ch[ai+1&M]*af)*side; dr[i+j]+=y*dry+(ch[bi&M]*(1-bf)+ch[bi+1&M]*bf)*side; if(room) send[i+j]+=y*.42; cp++; } S.cp=cp; }
          else for(let j=0;j<64;j++){ const y=soft[i+j]*(v0+dv*j), z=y*dry; dl[i+j]+=z; dr[i+j]+=z; if(room) send[i+j]+=y*.42; } } }
      // the echo goes from one side to the other
      if(wide){ if(anyE) S.eOn=40; if(S.eOn>0){ S.eOn--; if(!S.A){ S.A=new Float32Array(TE); S.Bx=new Float32Array(TE); } const A=S.A, C=S.Bx, f=S.ea, g=S.eb, c0=f[0], c1=f[1], c2=f[2], a1=f[3], a2=f[4]; let z=f[5], w=f[6], y=g[5], u=g[6], p=S.ep; for(let i=0;i<HOP;i++){ const s=A[p], h=C[p], a=c0*s+z; z=c1*s-a1*a+w; w=c2*s-a2*a; const b=c0*h+y; y=c1*h-a1*b+u; u=c2*h-a2*b, k=wide0+(u1-wide0)*i/HOP; A[p]=echo[i]+b*.34; C[p]=a*.34; if(++p>=TE) p=0; dl[i]+=(a*.385+b*.66)*k; dr[i]+=(a*.66+b*.385)*k; if(room) send[i]+=(a+b)*.3*k; } f[5]=z; f[6]=w; g[5]=y; g[6]=u; S.ep=p; } } else { S.A=S.Bx=null; S.ep=S.eOn=0; }
      // the room (it goes on for a while after the last sound; then it does nothing at all)
      if(room){ let top=0; for(let i=0;i<HOP;i+=2){ const y=(send[i]+send[i+1])*.5; half[i>>1]=y; if(y>top||-y>top) top=Math.abs(y); } S.calm=top>1e-6?0:S.calm+1; if(S.calm<9){ if(!S.room) S.room=velvet(P[0],P[1]>4000?.16:.16*4000/P[1]); S.room(half,wl,wr); let pl=S.last2[0], pr=S.last2[1]; const G=.62; for(let j=0;j<HOP/2;j++){ const k=(wet0+(w1-wet0)*j/(HOP/2))*G, a=wl[j]*k, b=wr[j]*k; dl[2*j]+=(pl+a)*.5; dr[2*j]+=(pr+b)*.5; dl[2*j+1]+=a; dr[2*j+1]+=b; pl=a; pr=b; } S.last2[0]=pl; S.last2[1]=pr; } } else S.room=null;
      // the desk: the knobs, a filter that opens and closes where the score asks for it, a touch of warmth, and a hand on the fader for what jumps out of the whole
      if(!q.flat) for(let k=0;k<4;k++) if(cal[k+1]){ all(S.eq[0][k],dl); all(S.eq[1][k],dr); }
      if(S.moves) for(let i=0;i<HOP;i+=512){ const t=(S.pos+i)/SR; while(S.tones.length&&S.tones[0][0]<=t){ const e=S.tones.shift(); S.goal=e[1]*1.3; S.slow=Math.max(.02,e[2]/3); } S.v+=(S.goal-S.v)*(1-Math.exp(-512/SR/S.slow)); low(S.v,.5,S.top[0]); low(S.v,.5,S.top[1]); const b=Math.min(HOP,i+512); pass(S.top[0],dl,i,b); pass(S.top[1],dr,i,b); }
      if(!q.flat){ const g=cal[0], kk=1-Math.exp(-32/SR/.09); let en=S.env, h0=S.h; for(let i=0;i<HOP;i+=32){ let s=0; for(let j=i;j<i+32;j++){ let a=dl[j]*g, b=dr[j]*g; a=a>2?2:a<-2?-2:a; b=b>2?2:b<-2?-2:b; a-=a*a*a*(1/12); b-=b*b*b*(1/12); dl[j]=a; dr[j]=b; s+=a*a+b*b; } en+=(s/64-en)*kk; const h=en>.0501?Math.pow(.0501/en,.25):1, dh=(h-h0)/32; for(let j=i;j<i+32;j++){ const m=h0+dh*(j-i); dl[j]*=m; dr[j]*=m; } h0=h; } S.env=en; S.h=h0; }
      S.keep[0].set(L.subarray(HOP)); S.keep[1].set(R.subarray(HOP)); S.pos+=HOP; if(!q.bare) for(let i=0;i<LAP;i++){ const a=(i+.5)/LAP; L[i]*=a; R[i]*=a; L[HOP+i]*=1-a; R[HOP+i]*=1-a; } return [L,R]; };
    return S; }
  // ---------- a single note, whole: for the interface and the challenges ----------
  const FACE={sax:'tenor',cbaixo:'bass'}, LOUD={sax:'sax|tenor',cbaixo:'bass|bass'};
  function note(ins,m,d){ const pn=FACE[ins]||ins, w=T.who[pn]; if(!w){ const o=drum(ins,m,d||1.5,.7), g=loud(ins,m), x=new Float32Array(o.n); for(let i=0;i<o.n;i++) x[i]=o.x[i+1]*g; return x; }
    const N=T.note[ins]||[d||.6,3], V=sing(w,m,d||N[0],.55,loud(LOUD[ins]||ins+'|'+pn,m),0,0,d?0:N[1]), n=V.end, x=new Float32Array(n); run(V,x,n); if(w.hp) all(high(w.hp),x); for(const f of w.forms||[]) all(bell(f[0],f[1],f[2]),x); return lp1(x,9000,SR); }
  return q=>{ switch(q[0]){ case 'note': return note(q[1],q[2],q[3]); case 'hall': return hall(q[1],q[2],q[3]); case 'song': ST=open(q[1]); return true; case 'fx': FX=q[1]; return true; case 'piece': return ST&&ST.id===q[1]?ST.piece():null; } }; };

const AUDIO=(()=>{
  const T=BANDA, S={ctx:null,on:true,want:null,key:0,minor:false,last:{},hush:0,quiet:0,mus:4,fx:0,cost:0,fxT:0}; let ctx=null, mbus, sbus, solo, soloR, deck=null;
  try{ const v=JSON.parse(localStorage.getItem('mochibu_audio')||'{}'); if(v.on===false) S.on=false; if(v.mus>=0) S.mus=Math.min(5,v.mus|0); }catch(e){}
  const save=()=>{ try{ localStorage.setItem('mochibu_audio',JSON.stringify({on:S.on,mus:S.mus})); }catch(e){} };
  const LOUDS=[0,.14,.3,.5,.72,1], song=()=>S.on?LOUDS[S.mus]:0; // how loud the songs are at each mark of the menu (a little under the others, to begin with)
  const SFX=.5623, SOLO=.631, SR=32000, PIECE=.5, AHEAD=3, GN=v=>{ const g=ctx.createGain(); g.gain.value=v; return g; };
  const slide=(g,v,d)=>{ const t=ctx.currentTime; g.gain.cancelScheduledValues(t); g.gain.setValueAtTime(g.gain.value,t); g.gain.linearRampToValueAtTime(v,t+d); };
  // ---------- the workshop, in its own thread; where a page may not have one, here, between two frames ----------
  let WK=null, here=null, off=false, ids=0, busy=0; const JOB=new Map(), line=[];
  const bytes=()=>{ const s=atob(document.getElementById('sons').textContent.trim()), b=new Uint8Array(s.length); for(let i=0;i<s.length;i++) b[i]=s.charCodeAt(i); return b; };
  const scores=()=>document.getElementById('partituras').textContent;
  function shop(){ if(WK||off) return; T.few=typeof R3!=='undefined'&&R3.MOB?1:0; try{ const url=URL.createObjectURL(new Blob(['self.window=self;',scores(),';let w;const F='+OFICINA+';onmessage=e=>{const q=e.data;if(q.T){w=F(q.T,q.bin,SONGBOOK);return;}const t=performance.now(),r=w(q.m);postMessage([q.id,r,performance.now()-t],Array.isArray(r)?r.map(d=>d.buffer):r&&r.buffer?[r.buffer]:[]);};'],{type:'text/javascript'})); WK=new Worker(url); WK.onmessage=e=>{ const j=JOB.get(e.data[0]); JOB.delete(e.data[0]); if(j){ if(j.m[0]==='piece'&&e.data[1]) S.cost+=(e.data[2]/500-S.cost)*(S.cost?.12:1); j.ok(e.data[1]); } };
      WK.onerror=e=>{ if(e.preventDefault) e.preventDefault(); off=true; WK=null; const L=[...JOB.values()]; JOB.clear(); L.forEach(mine); }; const b=bytes(); WK.postMessage({T,bin:b},[b.buffer]); }catch(e){ off=true; WK=null; } }
  function mine(j){ line.push(j); if(!busy) busy=setTimeout(work,8); } function work(){ busy=0; const j=line.shift(); if(!j) return; let r=null; try{ if(!here) here=OFICINA(T,bytes(),new Function(scores()+';return SONGBOOK;')()); r=here(j.m); }catch(e){} j.ok(r); if(line.length&&!busy) busy=setTimeout(work,8); }
  const ask=m=>new Promise(ok=>{ shop(); const j={m,ok}; if(!WK){ mine(j); return; } const id=++ids; JOB.set(id,j); WK.postMessage({id,m}); });
  const buf=L=>{ const b=ctx.createBuffer(L.length,L[0].length,SR); L.forEach((d,k)=>b.getChannelData(k).set(d)); return b; };
  // ---------- the songs: half a second at a time, each piece laid over the end of the one before ----------
  function playSong(id){ if(!T.songs[id]) id='title'; if(S.want===id) return; S.want=id; const s=T.songs[id]; S.key=s[0]; S.minor=!!s[1]; init(); if(ctx) cue(id); }
  function cue(id){ if(S.hush){ S.hush=0; clearTimeout(S.hT); slide(mbus,song(),.05); } if(deck) leave(deck,.5); const D=deck={id,dur:T.songs[id][2],G:GN(0),have:new Map(),asked:0,next:0,start:-1,on:[],dead:false}; D.G.connect(mbus); ask(['song',{id}]).then(()=>feed(D)); }
  function more(D){ const at=D.start<0?0:Math.max(0,(ctx.currentTime-D.start)/PIECE); while(!D.dead&&D.asked<at+AHEAD/PIECE+1&&D.asked-D.next<(D.start<0?3:4)){ const k=D.asked++; ask(['piece',D.id]).then(L=>{ if(D.dead||!L||!ctx) return; D.have.set(k,buf(L)); feed(D); }); } }
  function feed(D){ if(D.dead||D!==deck||!ctx) return; more(D); if(S.hush||!S.on||!S.mus) return; const now=ctx.currentTime;
    if(D.start<0){ if(!D.have.has(0)||!D.have.has(1)) return; D.start=now+.06; D.G.gain.setValueAtTime(0,now); D.G.gain.linearRampToValueAtTime(1,now+.3); }
    while(D.have.has(D.next)&&D.start+D.next*PIECE<now+AHEAD){ let t=D.start+D.next*PIECE, skip=0; if(t<now+.005){ if(D.wait){ skip=now+.02-t; t=now+.02; } else { D.start+=now+.04-t; t=now+.04; } } D.wait=0; if(skip<PIECE) lay(D,D.next,t,skip); D.next++; }
    const p=Math.floor((now-D.start)/PIECE)-2; for(const k of D.have.keys()) if(k<p) D.have.delete(k); more(D); }
  function lay(D,k,t,skip){ const s=ctx.createBufferSource(); s.buffer=D.have.get(k); s.connect(D.G); if(skip) s.start(t,skip); else s.start(t); D.on.push(s); s.onended=()=>{ s.disconnect(); const i=D.on.indexOf(s); if(i>=0) D.on.splice(i,1); }; }
  const still=(D,t)=>{ for(const s of D.on) try{ s.stop(t); }catch(e){} D.on=[]; };
  function leave(D,sec){ D.dead=true; const t=ctx.currentTime; slide(D.G,0,sec); still(D,t+sec); setTimeout(()=>{ try{ D.G.disconnect(); }catch(e){} D.have.clear(); },sec*1000+120); }
  // the needle is put back where it was: at is the moment of the song when it was lifted
  function back(D,at){ if(!D||D.start<0) return; const now=ctx.currentTime; D.start=now+.02-at; D.next=Math.max(0,Math.floor(at/PIECE)); D.wait=1; feed(D); }
  // ---------- the house ----------
  function init(){ if(S.ctx) return; const AC=window.AudioContext||window.webkitAudioContext; if(!AC) return; try{ ctx=S.ctx=new AC({latencyHint:TV?'playback':'balanced'}); }catch(e){ try{ ctx=S.ctx=new AC(); }catch(e2){ return; } }
    const lim=ctx.createWaveShaper(), half=GN(.5), n=1025, c=new Float32Array(n); for(let i=0;i<n;i++){ const x=(i/(n-1)*2-1)*2, a=Math.abs(x); c[i]=a<.75?x:Math.sign(x)*(.75+.24*Math.tanh((a-.75)/.24)); } lim.curve=c; half.connect(lim); lim.connect(ctx.destination); mbus=GN(song()); mbus.connect(half); sbus=GN(S.on?SFX:0); sbus.connect(half);
    // the soloist: what is played in the challenges has a clear line and a room of its own
    solo=GN(S.on?SOLO:0); solo.connect(half); soloR=GN(.75); solo.connect(soloR); warm(); ask(['hall',ctx.sampleRate,1.4,4200]).then(r=>{ const h=ctx.createConvolver(), g=GN(.5), b=ctx.createBuffer(2,r[0].length,ctx.sampleRate); r.forEach((d,k)=>b.getChannelData(k).set(d)); h.normalize=false; h.buffer=b; soloR.connect(h); h.connect(g); g.connect(half); });
    document.addEventListener('visibilitychange',()=>{ if(!ctx) return; if(document.hidden) ctx.suspend(); else if(S.on) ctx.resume(); }); setInterval(()=>{ if(deck) feed(deck); weigh(); },250); if(S.want) cue(S.want); }
  function resume(){ init(); if(ctx&&ctx.state!=='running'&&S.on) ctx.resume().then(()=>{ if(deck) feed(deck); }).catch(()=>{}); }
  // ---------- single notes: the interface, the challenges. One in three is carved, the others bend the nearest ----------
  const SH=new Map(), COM=new Map(); let size=0; const DRUM=new Set(['kick','kick2','snare','clap','hat','ohat','prato','ride','shaker','brush','conga','bongo','clave','tom','rim','cowbell','surdo','pand','swish','scratch','boom','cow8','drip','whisper','tri']);
  const near=(ins,m)=>DRUM.has(ins)?m:Math.round(m/3)*3, keyOf=(ins,m,d)=>ins+'|'+near(ins,m)+'|'+(d?Math.round(d*10)/10:0);
  function carve(key){ if(SH.has(key)) return Promise.resolve(); let p=COM.get(key); if(p) return p; const q=key.split('|'); p=ask(['note',q[0],+q[1],+q[2]]).then(x=>{ COM.delete(key); if(!x||!ctx) return; SH.set(key,buf([x])); size+=x.length*4; for(const [k,b] of SH){ if(size<9e6) break; if(k===key) break; if(/^(rub|wood|swish|shaker)\|/.test(k)) continue; SH.delete(k); size-=b.length*4; } }); COM.set(key,p); return p; }
  function warm(){ for(let m=66;m<=93;m+=3) carve('rub|'+m+'|0'); for(let m=57;m<=84;m+=3) carve('wood|'+m+'|0'); carve(keyOf('swish',60,0)); carve(keyOf('shaker',60,0)); }
  function one(ins,m,v,d,dest,at){ init(); if(!ctx||!S.on||ctx.state!=='running') return; const t=Math.max(at||0,ctx.currentTime+.004), key=keyOf(ins,m,d), go=u=>{ const b=SH.get(key); if(!b) return; const s=ctx.createBufferSource(), g=GN(v); s.buffer=b; s.playbackRate.value=Math.pow(2,(m-near(ins,m))/12); s.connect(g); g.connect(dest); s.onended=()=>{ s.disconnect(); g.disconnect(); }; s.start(u); };
    if(SH.has(key)){ const b=SH.get(key); SH.delete(key); SH.set(key,b); go(t); } else { const asked=performance.now(); carve(key).then(()=>{ if(ctx&&S.on&&performance.now()-asked<450) go(Math.max(t,ctx.currentTime+.004)); }); } }
  // (the challenges of the first chapters were written for another band: how strong each of these players has to be to sound the same)
  const WAS={fbass:.56,wah:1.6,reed:1.75,str:2.3,vox:1.45}, was=k=>WAS[k]||.78;
  const room=()=>S.hush?solo:sbus, play=(ins,m,v)=>one(ins,m,v,0,room()), note=(ins,m,v,d)=>one(ins,m,v*was(ins),d,room()), soloN=(ins,m,v,d)=>one(ins,m,v*was(ins),d,solo);
  const JOY=[0,2,4,7,9], BLUE=[0,3,5,7,10], DIX={1:0,2:1,3:2,5:3,6:4};
  // a degree of the scale of the song that is on (1 2 3 5 6), in the octave where a small speaker is comfortable
  const nt=(d,o)=>{ const b=60+S.key-(S.key>8?12:0); return (b<67?b+12:b)+(S.minor?BLUE:JOY)[DIX[d]||0]+12*((o||0)-1); };
  const R=(t,d,o,v)=>one('rub',nt(d,o),v*.78,0,room(),t), W=(t,d,o,v)=>one('wood',nt(d,o),v*.86,0,room(),t), seq=(t,f,list,gap)=>list.forEach((q,i)=>f(t+i*gap,q[0],q[1],q[2])), N=(t,who,m,v)=>one(who,m,v,0,room(),t);
  const any=L=>L[(Math.random()*L.length)|0];
  function sfx(type,o){ if(typeof o==='number') o={n:o,o:Math.max(-1,Math.min(2,o))}; o=o||{}; init(); if(!ctx||!S.on||ctx.state!=='running') return; const now=ctx.currentTime+(o.at||0); if(S.last[type]&&Math.abs(now-S.last[type])<.055) return; S.last[type]=now; const t=now+.006, n=o.n|0;
    try{ switch(type){
      case 'tap': R(t,[1,2,3,5][Math.min(3,o.v|0)],1,.8); W(t,1,1,.2); break;
      case 'page': N(t,'swish',60,.5); W(t+.42,1,0,.16); break;
      case 'tick': W(t,5,1,.4); break; case 'pop': W(t,6,1,.45); R(t+.05,3,1,.3); break; case 'step': W(t,any([5,6]),0,.1); break;
      case 'voice': { const d=any([1,2,3,5,6]), k=o.o==null?1:o.o; if(o.k==='w') W(t,d,k,.27); else R(t,d,k,.3); break; }
      case 'item': seq(t,R,[[1,1,.55],[3,1,.55],[5,1,.6],[1,2,.68]],.09); seq(t+.4,R,[[5,1,.5],[1,2,.55]],0); W(t+.4,1,1,.3); break;
      case 'ok': case 'start': seq(t,R,[[1,0,.5],[5,0,.5],[1,1,.6]],.12); break; case 'bad': seq(t,W,[[1,0,.6],[1,0,.5]],.12); break;
      case 'secret': case 'egg': seq(t,R,[[6,1,.5],[5,1,.5],[6,1,.5],[2,2,.6],[3,2,.62],[5,2,.66]],.085); break;
      case 'build': seq(t,R,[[1,1,.5],[3,1,.55],[5,1,.6]],.08); break;
      case 'lift': seq(t,R,[[1,0,.42],[3,0,.42],[5,0,.46],[1,1,.5]],.1); N(t,'whisper',60,.8); break; case 'land': W(t,1,0,.6); R(t+.06,5,-1,.5); break;
      case 'hop': W(t,6,1,.4); break; case 'bonk': W(t,1,0,.8); R(t+.02,3,0,.6); break; case 'chop': W(t,1,0,.55); W(t,5,-1,.35); break; case 'hammer': W(t,1,0,.7); W(t+.012,6,0,.3); break;
      case 'clank': W(t,1,-1,.6); W(t+.04,5,0,.45); R(t+.06,5,-1,.3); break; case 'shake': N(t,'shaker',60,1.3); seq(t,W,[[2,0,.3],[3,0,.3]],.1); break;
      case 'wind': N(t,'whisper',60,1.5); break; case 'bats': N(t,'shaker',60,.9); seq(t,R,[[6,2,.2],[5,2,.18],[6,2,.16]],.07); break;
      case 'sneeze': seq(t,R,[[3,1,.4],[5,1,.45]],.12); W(t+.3,1,0,.7); N(t+.3,'swish',60,2.4); break; case 'splash': N(t,'swish',60,2.2); seq(t+.05,R,[[5,0,.5],[3,0,.45],[1,0,.4]],.1); break;
      case 'crystal': R(t,any([3,5,6,1,2]),2,.55); R(t+.18,any([1,2,3,5,6]),2,.3); break; case 'catch': R(t,[1,2,3,5,6][n%5],2,.55); R(t+.07,[1,2,3,5,6][(n+2)%5],2,.4); break;
      case 'meow': R(t,5,2,.5); R(t+.12,3,2,.42); R(t+.24,2,2,.3); break; case 'cluck': W(t,2,1,.42); W(t+.08,2,1,.32); W(t+.2,3,1,.26); break;
      case 'gull': R(t,6,1,.4); R(t+.07,2,2,.46); R(t+.2,1,2,.36); R(t+.36,2,2,.34); R(t+.47,6,1,.24); break;
      case 'baa': { const d=any([1,2,3,5]); for(let k=0;k<4;k++) R(t+k*.06,d,0,.42-k*.06); break; } case 'woof': case 'bark': W(t,1,0,.75); W(t+.14,1,0,.55); break;
      case 'croak': { const d=any([1,3,5]); R(t,d,0,.55); R(t+.07,d,0,.45); R(t+.14,d,0,.3); break; } case 'oink': seq(t,R,[[5,1,.6],[3,1,.5]],.07); break;
      // the ones of the first three chapters, on the same mallets
      case 'drip': seq(t,R,[[6,1,.36],[5,1,.32]],.09); break; case 'hint': seq(t,R,[[3,1,.48],[6,1,.48]],.12); break; case 'btn': seq(t,R,[[5,0,.56],[1,1,.56]],.09); break;
      case 'creak': seq(t,W,[[1,0,.42],[2,0,.37],[1,0,.33],[2,0,.28]],.15); break; case 'honk': R(t,1,0,.72); R(t,5,0,.56); break; case 'whistle': for(const q of [0,.24]){ R(t+q,5,0,.6); R(t+q,1,1,.44); } break; case 'tram': seq(t,R,[[1,1,.48],[1,1,.44]],.17); break;
      case 'brake': W(t,2,0,.37); break; case 'bell': seq(t,W,[[5,1,.46],[5,1,.37]],.17); break; case 'dock': W(t,1,0,.55); R(t+.05,1,0,.4); break; case 'nham': seq(t,W,[[3,1,.37],[3,1,.37],[3,1,.37]],.11); break;
      case 'gift': seq(t,R,[[5,0,.4],[1,1,.4],[3,1,.44],[5,1,.48]],.075); break; case 'fruit': R(t,[1,2,3,5,6][n%5],1+((n/5|0)%2),.44); break; case 'find': seq(t,R,[[3,1,.4],[6,1,.44]],.07); W(t,3,1,.17); break; case 'star': seq(t,R,[[5,1,.4],[[1,3,5][n%3],2,.46]],.09); break; case 'board': W(t,5,0,.46); R(t+.08,3,1,.48); break;
      case 'moo': R(t,1,0,.68); R(t+.3,6,-1,.56); break; case 'water': seq(t,R,[[6,1,.27],[5,1,.27],[3,1,.27],[2,1,.27]],.07); break; case 'ding': seq(t,R,[[3,1,.48],[5,1,.48]],.1); break;
      case 'gate': W(t,1,0,.46); R(t+.07,5,0,.4); break; case 'grow': seq(t,R,[[1,1,.33],[2,1,.33],[3,1,.33],[5,1,.38]],.09); break; case 'thud': W(t,1,0,.64); break; case 'snore': R(t,1,0,.33); R(t+.6,6,-1,.29); break;
      case 'saw': seq(t,W,[[2,0,.2],[3,0,.18]],.1); break; case 'stamp': W(t,1,-1,.7); W(t+.012,1,0,.46); R(t+.02,5,-1,.28); break; case 'chime': R(t,o.d||1,1,.68); R(t+.01,o.d||1,2,.24); break;
      case 'lullaby': LUL.seq.forEach((k,i)=>one('bell',LUL.notes[k]+12,o.soft?.26:.6,0,solo,t+.4+i*.6)); break; case 'rail': W(t,any([1,2]),-1,.15); break; case 'pump': seq(t,W,[[1,0,.37],[2,0,.33],[1,0,.37],[2,0,.33]],.16); break;
      default: W(t,5,1,.4); } }catch(e){} }
  // silence for the ears: the music fades out, waits, and later goes on from the very same bar
  function lift(sec){ const D=deck, t=ctx.currentTime; if(!D||D.start<0) return -1; still(D,t+sec); return t-D.start; }
  function hush(on,q){ if(!ctx||!mbus) return; clearTimeout(S.hT); if(on){ if(!S.hush){ S.hush=1; if(!S.quiet) S.at=lift(q||.45); slide(mbus,0,q||.45); } } else if(S.hush){ S.hush=0; if(S.on){ slide(mbus,song(),q||1.6); if(S.at>=0) back(deck,S.at); else feed(deck); } S.at=-1; } }
  // the same, for a few seconds: every new note asks for a little more silence
  function hushFor(sec){ hush(1); if(!ctx) return; clearTimeout(S.hT); S.hT=setTimeout(()=>hush(0),sec*1000); }
  // the marks of the menu, from 0 (nobody plays) to 5
  function music(n){ n=Math.max(0,Math.min(5,n)); if(!S.on&&n) toggle(); const was=S.mus; if(n===was) return n; S.mus=n; save(); init(); if(ctx&&!S.hush&&S.on){ if(!n){ S.at=lift(.25); slide(mbus,0,.25); } else { slide(mbus,song(),.15); if(!was){ if(S.at>=0) back(deck,S.at); else feed(deck); S.at=-1; } } } return n; }
  // how much of a studio: the picture comes first. The room, and then the echo and the wide pads, are for a machine that draws with ease and plays the song with next to nothing of a processor
  function weigh(){ if(!deck||!S.cost) return; const ease=typeof PACE==='undefined'||PACE.ease, want=!ease?0:S.cost<.03?2:S.cost<.055?1:0, t=performance.now(); if(want===S.fx||want>S.fx&&t-S.fxT<8000) return; S.fx=want; S.fxT=t; ask(['fx',want]); }
  function toggle(){ S.on=!S.on; save(); init(); if(ctx){ if(S.on){ ctx.resume().catch(()=>{}); S.quiet=0; if(!S.hush){ slide(mbus,song(),.25); if(S.at>=0) back(deck,S.at); else feed(deck); S.at=-1; } } else { if(!S.hush) S.at=lift(.25); S.quiet=1; slide(mbus,0,.25); setTimeout(()=>{ if(!S.on&&ctx) ctx.suspend(); },400); } slide(sbus,S.on?SFX:0,.2); slide(solo,S.on?SOLO:0,.2); } return S.on; }
  // the mother's lullaby: five notes and the order in which they sing
  const LUL={notes:[72,74,76,79,81],seq:[2,3,4,3,2,1]};
  // how many seconds into the song the ears are; -1 while there is nothing to hear
  const clock=()=>{ if(!ctx||!deck||deck.start<0||!S.on||!S.mus||S.hush||ctx.state!=='running') return -1; const p=ctx.currentTime-deck.start-.002-(ctx.outputLatency||ctx.baseLatency||0); return p>=0?p%deck.dur:-1; };
  S.at=-1; return {degree:nt,clock,music,get mus(){ return S.on?S.mus:0; },get studio(){ return [S.fx,S.cost]; },freeze:on=>hush(on,on?.07:.12),init,resume,playSong,sfx,toggle,play,note,solo:soloN,hush,hushFor,LUL,get hushed(){ return !!S.hush; },get on(){ return S.on; },get current(){ return deck&&deck.id; },get key(){ return S.key; },get deck(){ return deck; }};
})();
if(typeof window!=='undefined') window.__A=AUDIO;
