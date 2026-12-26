// ===== PACE — the best picture this machine can give, and never at the cost of a smooth one =====
// It listens to the clock of the screen. Between the lightest picture and the finest there is a ladder (game.js, SIZES), and its steps are in the order in
// which each thing was worth what it costs: whatever gives the least for its time is the first to go. It climbs when there is time to spare and comes down
// when pictures arrive late; but first it asks whose fault it is, because fewer dots help nobody whose processor is busy with something else:
//  - where the card tells how long it took (GPU), that settles it, and says as well whether the next step up will fit, without having to try;
//  - where it does not: a step that has once held for a good while is this machine's (best), so a passing effort is waited for, not obeyed, and the way
//    back up to it is quick. Only what has held is remembered for the next visit: never a bad moment.
//  - if far fewer dots do not help, they were not to blame: they are given back, and for a while nobody touches them.
// It also knows how long the processor is busy with each picture. When that is the trouble, it asks first for less work (lite: what is not the centre of
// attention moves in thirty steps a second instead of sixty), then for every second picture: thirty steady ones feel better than forty-five uneven ones.
const PACE=(()=>{
  const D=new Float64Array(96); let dn=0, Q=16.7, V=16.7, base=1, div=1, lv=0, max=0, last=0, run=0, quiet=0, L=[], good=0, F=[], probe=0, from=-1, mean0=0, slowT=0, slowWait=45000, hang=0, on=null, held=null, mob=false, t0=0, work=0, lite=0;
  let sum=0, late=0, cnt=0, best=99, X=[], still=0, bad=0, immune=0, calmT=0, G=0, Gn=0; const zero=()=>{ sum=late=cnt=0; t0=0; }, calm=(now,ms)=>{ quiet=Math.max(quiet,now+ms); zero(); };
  function set(n,now){ n=Math.max(0,Math.min(max,n)); if(n===lv) return; if(Gn) G*=L[n].c/L[lv].c; lv=n; still=0; calm(now,350); on&&on(lv,div); }
  function rate(k,now){ if(k===div) return; div=k; good=0; F=[]; from=-1; probe=0; slowT=now; calm(now,350); }
  // how often does this screen show a new picture? the quickest tenth of the last hundred steps knows
  function clock(){ const a=Array.from(D.subarray(0,Math.min(dn,96))).sort((p,q)=>p-q), was=Q; Q=a[a.length*.1|0]; V=Math.max(4,Math.min(17.4,Q)); if(was>30&&Q<20) slowWait=Math.min(slowWait,4000);
    const b=Math.max(1,mob?(V<9.6?Math.round(16.7/V):1):(V<5.6?Math.round(8.4/V):1)); if(b!==base){ div=div>base?b*2:b; base=b; zero(); } }
  // one call for every tick of the screen: is it time for a new picture? (idle: nothing is being drawn, so there is nothing to learn)
  function tick(now,idle){ const raw=now-last; if(last&&raw>0&&raw<120){ D[dn++%96]=raw; if(dn>=48&&dn%48===0) clock(); } last=now; if(div>1&&now-run<(div-.5)*V) return false; const d=now-run; run=now;
    // one picture that takes a fifth of a second is an accident; several in a row mean a machine without a graphics card: straight to the light sizes (unless it has already shown that it is not one)
    if(d>220&&d<3000&&!idle&&!window.__noq){ if(++hang>=(best<=lv?14:4)&&lv<max){ hang=0; F[lv]=(F[lv]|0)+1; set(lv+2,now); } else calm(now,300); return true; } hang=0;
    if(idle||d>=3000||window.__noq){ calm(now,500); return true; } if(now<quiet) return true;
    const T=V*div; if(!cnt) t0=now; sum+=d; cnt++; if(d>T*1.3) late++; if(cnt<(probe?14:40)&&(now-t0<900||cnt<10)) return true;
    const mean=sum/cnt, l=late/cnt; zero();
    if(l>(probe?.28:.1)&&mean>T*1.06){ good=calmT=still=0; bad++; if(probe){ probe=0; F[lv]=(F[lv]|0)+1; X[lv]=(X[lv]|0)+1; set(lv+1,now); return true; }
      // this step, or a finer one, has held before: something is passing by. It gets a moment
      if((lv>=best&&bad<4||bad<2)&&mean<T*(lv>=best?2.6:1.9)) return true;
      if(work>T*.6){ from=-1; if(!lite){ lite=1; calm(now,350); return true; } if(work>T*.93&&div===base&&V*div<30){ rate(div*2,now); return true; } }
      const card=Gn>3?G/T:-1; if(card>=0&&card<.55||now<immune){ if(!lite){ lite=1; calm(now,350); } else if(bad>7&&mean>T*1.35&&div===base&&V*div<30) rate(div*2,now); return true; } // the card has time to spare
      F[lv]=(F[lv]|0)+1; if(from<0){ from=lv; mean0=mean; } const helped=mean<mean0*.94, much=L[lv].c<=L[from].c*.5;
      if(!helped&&much||lv>=max){ const f=from; from=-1; if(div===base&&V*div<30){ if(!helped){ immune=now+25000; F=[]; set(f,now); } if(!helped&&!lite){ lite=1; calm(now,350); } else rate(div*2,now); } return true; }
      set(card>1?fits(.8,T):lv+(mean>T*1.7?2:1),now); return true; }
    bad=0; if(probe){ if(++probe>4) probe=0; } else from=-1; if(l>.05){ good=0; return true; } if(!good) good=now; if(!still) still=now; if(!calmT) calmT=now;
    // it has held for a good while: from now on this step is this machine's
    if(!probe&&now-still>9000&&lv<best){ best=lv; held&&held(L[lv]); }
    if(now-calmT>30000*Math.min(32,1<<(X[lv-1]|0))/2){ calmT=now; for(let i=0;i<F.length;i++) if(F[i]) F[i]--; if(lite&&work<T*.36) lite=0; }        // what went wrong long ago is forgiven; what went wrong many times, much later
    if(div>base&&Q<25&&now-slowT>slowWait&&now-good>6000){ slowWait=Math.min(180000,slowWait*3); rate(base,now); return true; }
    if(lv>0&&!probe){ const n=F[lv-1]|0, card=Gn>3?G/T*L[lv-1].c/L[lv].c:-1; if(card>.74) return true; // the card says that it would not fit
      if(now-good>(lv>best&&n<2||card>=0&&!n?1100:4000*Math.min(20,Math.pow(3,n)))){ good=now; probe=1; set(lv-1,now); } } return true; }
  // the finest step that would fit in so much of the time of a picture
  const fits=(k,T)=>{ for(let i=lv+1;i<max;i++) if(G*L[i].c/L[lv].c<T*k) return i; return max; };
  // the ladder, from the finest to the lightest (c: what each step costs, next to the others), where to start, and which step is known to hold here (-1: none)
  function levels(list,start,keep,known){ const old=L[lv]; L=list; max=L.length-1; const near=c=>{ let b=0; for(let i=1;i<=max;i++) if(Math.abs(L[i].c-c)<Math.abs(L[b].c-c)) b=i; return b; }; if(old&&keep){ if(best<99) best=near(L[Math.min(best,max)].c); lv=near(old.c); } else { lv=Math.max(0,Math.min(max,start)); if(known>=0) best=known; } from=-1; probe=0; still=0; F=[]; X=[]; G=Gn=0; return L[lv]; }
  return {tick,levels,busy(ms){ if(ms<200) work+=(ms-work)*.08; },card(ms){ if(ms>0&&ms<400){ G=Gn?G+(ms-G)*(ms>G?.2:.1):ms; Gn++; } },get gpu(){ return Gn>3?G:0; },get lite(){ return lite&&div===base; },get work(){ return work; },rest(ms){ calm(last,ms||800); bad=0; },init(o){ mob=!!o.mob; on=o.on; held=o.held; if(o.slow){ div=2; slowT=0; } },get level(){ return lv; },get max(){ return max; },get div(){ return div; },get base(){ return base; },get at(){ return L[lv]; },get V(){ return V; },
    // nothing is late and nothing is missing: there may be room for something more (the studio of the songs asks)
    get ease(){ return !bad&&!lite&&div===base&&work<V*div*.5&&max>0&&lv<=max*.5; }};
})();
