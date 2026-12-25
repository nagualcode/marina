// ===== PACE — keeps the game fluid on any machine =====
// It listens to the clock of the screen. When pictures come late it asks for fewer pixels; after a good while of calm it asks for a few more.
// If far fewer pixels do not help, the pixels were not to blame (a tired processor, or a phone that saves its battery): they are given back,
// and the game draws every second picture instead: thirty steady pictures feel better than forty-five uneven ones.
// It also knows how long the processor is busy with each picture. When that is the trouble, it asks first for less work (lite: what is not the centre of attention moves
// in thirty steps a second instead of sixty), then for every second picture, and leaves the pixels alone.
const PACE=(()=>{
  const D=new Float64Array(96); let dn=0, Q=16.7, V=16.7, base=1, div=1, lv=0, max=0, last=0, run=0, quiet=0, L=[], good=0, F=[], probe=0, from=-1, mean0=0, slowT=0, slowWait=45000, hang=0, on=null, mob=false, t0=0, work=0, lite=0;
  let sum=0, late=0, cnt=0; const zero=()=>{ sum=late=cnt=0; t0=0; }, calm=(now,ms)=>{ quiet=now+ms; zero(); };
  function set(n,now){ n=Math.max(0,Math.min(max,n)); if(n===lv) return; lv=n; calm(now,350); on&&on(lv,div); }
  function rate(k,now){ if(k===div) return; div=k; good=0; F=[]; from=-1; probe=0; slowT=now; calm(now,350); }
  // how often does this screen show a new picture? the quickest tenth of the last hundred steps knows
  function clock(){ const a=Array.from(D.subarray(0,Math.min(dn,96))).sort((p,q)=>p-q), was=Q; Q=a[a.length*.1|0]; V=Math.max(4,Math.min(17.4,Q)); if(was>30&&Q<20) slowWait=Math.min(slowWait,4000);
    const b=Math.max(1,mob?(V<9.6?Math.round(16.7/V):1):(V<5.6?Math.round(8.4/V):1)); if(b!==base){ div=div>base?b*2:b; base=b; zero(); } }
  // one call for every tick of the screen: is it time for a new picture? (idle: nothing is being drawn, so there is nothing to learn)
  function tick(now,idle){ const raw=now-last; if(last&&raw>0&&raw<120){ D[dn++%96]=raw; if(dn>=48&&dn%48===0) clock(); } last=now; if(div>1&&now-run<(div-.5)*V) return false; const d=now-run; run=now;
    // one picture that takes a fifth of a second is an accident; several in a row mean a machine without a graphics card: straight to the light sizes
    if(d>220&&d<3000&&!idle&&!window.__noq){ if(++hang>=4&&lv<max){ hang=0; F[lv]=(F[lv]|0)+1; set(lv+2,now); } else calm(now,300); return true; } hang=0;
    if(idle||d>=3000||window.__noq){ calm(now,500); return true; } if(now<quiet) return true;
    const T=V*div; if(!cnt) t0=now; sum+=d; cnt++; if(d>T*1.3) late++; if(cnt<(probe?14:40)&&(now-t0<900||cnt<10)) return true;
    const mean=sum/cnt, l=late/cnt; zero();
    if(l>(probe?.28:.1)&&mean>T*1.06){ good=0; F[lv]=(F[lv]|0)+1; if(probe){ probe=0; set(lv+1,now); return true; }
      if(work>T*.6){ from=-1; if(!lite){ lite=1; calm(now,350); return true; } if(work>T*.93&&div===base&&V*div<30){ rate(div*2,now); return true; } }
      if(from<0){ from=lv; mean0=mean; } const helped=mean<mean0*.94, much=L[lv].k<=L[from].k*.47;
      if(!helped&&much||lv>=max){ const f=from; from=-1; if(div===base&&V*div<30){ if(!helped) set(f,now); if(!helped&&!lite){ lite=1; calm(now,350); } else rate(div*2,now); } return true; }
      set(lv+(mean>T*1.7?2:1),now); return true; }
    if(probe){ if(++probe>4) probe=0; } else from=-1; if(l>.05){ good=0; return true; } if(!good) good=now;
    if(div>base&&Q<25&&now-slowT>slowWait&&now-good>6000){ slowWait*=3; rate(base,now); return true; }
    // a size that has failed before has to wait three times longer for its next chance
    if(lv>0&&!probe&&now-good>4000*Math.min(81,Math.pow(3,F[lv-1]|0))){ good=now; probe=1; set(lv-1,now); } return true; }
  // the list of sizes, from the finest to the lightest, and where to start
  function levels(list,start,keep){ const old=L[lv]; L=list; max=L.length-1; if(old&&keep){ let b=0; for(let i=1;i<=max;i++) if(Math.abs(L[i].k-old.k)<Math.abs(L[b].k-old.k)) b=i; lv=b; } else lv=Math.max(0,Math.min(max,start)); from=-1; probe=0; F=[]; return L[lv]; }
  return {tick,levels,busy(ms){ if(ms<200) work+=(ms-work)*.08; },get lite(){ return lite&&div===base; },get work(){ return work; },rest(ms){ calm(last,ms||800); },init(o){ mob=!!o.mob; on=o.on; if(o.slow){ div=2; slowT=0; } },get level(){ return lv; },get max(){ return max; },get div(){ return div; },get base(){ return base; },get at(){ return L[lv]; },get V(){ return V; }};
})();
