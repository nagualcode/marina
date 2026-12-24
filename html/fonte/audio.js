// ===== Marina — music and sound =====
// Everything here is soft: the mix passes through a low-pass, a slow tape wobble and a touch of saturation.
// The interface is played on rubber mallets over wood, always on the five notes of the piece that is on. The tunes are in music.js.
const AUDIO=(()=>{
  const S={ctx:null,on:true,song:null,next:0,start:0,timer:null,last:{},groove:false,key:2,want:null,tok:0,bl:0};
  try{ const v=JSON.parse(localStorage.getItem('mochibu_audio')||'{}'); if(v.on===false) S.on=false; }catch(e){}
  const save=()=>{ try{ localStorage.setItem('mochibu_audio',JSON.stringify({on:S.on})); }catch(e){} };
  let ctx,mbus,bbus,sbus,solo,hall,noise,duck,echoD,tape,air,GG=[],ch={};
  const MV=1.2, SV=.9, GQ=.28, TA=3000, TB=4400, hz=m=>440*Math.pow(2,(m-69)/12);
  function init(){ if(S.ctx) return; const AC=window.AudioContext||window.webkitAudioContext; if(!AC) return; let c; try{ c=S.ctx=new AC({latencyHint:'balanced'}); }catch(e){ try{ c=S.ctx=new AC(); }catch(e2){ return; } } graph(c);
    document.addEventListener('visibilitychange',()=>{ if(!ctx||ctx!==S.ctx) return; if(document.hidden) ctx.suspend(); else ctx.resume(); }); for(const m of [60,62,64,67,69,72,74,76,79,81]){ warm('rub',m); warm('wood',m); } }
  // a long, dark room
  function hallD(sr,secs){ const len=Math.floor(sr*secs), out=[]; for(let k=0;k<2;k++){ const d=new Float32Array(len); let lp=0, s=7+k*13; for(let i=0;i<len;i++){ s=(s*16807)%2147483647; const t=i/len; lp+=((s/1073741823.5-1)-lp)*(.2*(1-t)+.025); d[i]=lp*Math.pow(1-t,2.4)*(i<sr*.03?i/(sr*.03):1)*1.6; } out.push(d); } return out; }
  function room(node,secs){ const c=ctx, fill=D=>{ const ir=c.createBuffer(2,D[0].length,c.sampleRate); D.forEach((d,k)=>ir.getChannelData(k).set(d)); node.buffer=ir; }; if(c.startRendering||!ask(['hall',c.sampleRate,secs],fill,()=>fill(hallD(c.sampleRate,secs)))) fill(hallD(c.sampleRate,secs)); }
  function graph(c){ ctx=c; ch={}; GG=[]; const LP=(f,q)=>{ const b=ctx.createBiquadFilter(); b.type='lowpass'; b.frequency.value=f; b.Q.value=q||.5; return b; }, GN=v=>{ const g=ctx.createGain(); g.gain.value=v; return g; }, PAN=v=>{ if(!ctx.createStereoPanner) return null; const p=ctx.createStereoPanner(); p.pan.value=v; return p; };
    const comp=ctx.createDynamicsCompressor(); comp.threshold.value=-10; comp.ratio.value=5; comp.attack.value=.008; comp.release.value=.22; comp.knee.value=8; const soft=ctx.createBiquadFilter(); soft.type='highshelf'; soft.frequency.value=2200; soft.gain.value=-7; comp.connect(soft); soft.connect(ctx.destination);
    // the tape: a low-pass, a slow wobble in pitch, a touch of saturation
    const lp=tape=LP(S.groove?TB:TA), lp2=air=LP(3600), wow=ctx.createDelay(.1), l1=ctx.createOscillator(), g1=GN(.0014), l2=ctx.createOscillator(), g2=GN(.00006); wow.delayTime.value=.016; l1.frequency.value=.43; l2.frequency.value=4.7; l1.connect(g1); g1.connect(wow.delayTime); l2.connect(g2); g2.connect(wow.delayTime); l1.start(); l2.start();
    const sat=ctx.createWaveShaper(), cv=new Float32Array(513); for(let i=0;i<513;i++){ const x=i/256-1; cv[i]=Math.tanh(1.15*x)/1.15; } sat.curve=cv;
    mbus=GN(S.on?MV:0); mbus.connect(lp); lp.connect(wow); wow.connect(sat); sat.connect(lp2); lp2.connect(comp); bbus=GN(1); bbus.connect(mbus);
    hall=ctx.createConvolver(); room(hall,R3.MOB?2.0:2.6); const hw=GN(.5); hall.connect(hw); hw.connect(mbus);
    sbus=GN(S.on?SV:0); const sl=LP(3000); sbus.connect(sl); sl.connect(comp); const ss=GN(.14); sl.connect(ss); ss.connect(hall);
    // the pads breathe with the kick and pass through a wide, slow chorus
    duck=GN(1); const dry=GN(.8); duck.connect(dry); dry.connect(bbus); const ps=GN(.5); duck.connect(ps); ps.connect(hall);
    for(const q of [[.0113,.003,.29,-.8],[.0171,.0038,.21,.8]]){ const dl=ctx.createDelay(.05), lf=ctx.createOscillator(), lg=GN(q[1]), og=GN(.55), p=PAN(q[3]); dl.delayTime.value=q[0]; lf.frequency.value=q[2]; lf.connect(lg); lg.connect(dl.delayTime); lf.start(); duck.connect(dl); dl.connect(og); if(p){ og.connect(p); p.connect(bbus); } else og.connect(bbus); }
    // the mallets leave a soft echo behind, three quavers later
    echoD=ctx.createDelay(1.6); echoD.delayTime.value=.65; const ef=LP(1400), eg=GN(.34), eo=GN(.6), eh=GN(.3); echoD.connect(ef); ef.connect(eg); eg.connect(echoD); ef.connect(eo); eo.connect(bbus); ef.connect(eh); eh.connect(hall);
    noise=ctx.createBuffer(1,ctx.sampleRate,ctx.sampleRate); const nd=noise.getChannelData(0); let s=3; for(let i=0;i<nd.length;i++){ s=(s*16807)%2147483647; nd[i]=s/1073741823.5-1; }
    ch.sfx=GN(1); ch.sfx.connect(sbus);
    // the soloist: what is played in the challenges has a clear line and a room of its own, whatever the music is doing
    solo=GN(S.on?1:0); const sa=LP(7200); solo.connect(sa); sa.connect(comp); const h2=ctx.createConvolver(); room(h2,R3.MOB?1.4:1.9); const hg=GN(.42); sa.connect(h2); h2.connect(hg); hg.connect(comp); }
  // every instrument has its own channel: where it sits left to right (p), how much hall (s) and echo (e) it sends, its level (g);
  // the sustained ones (duck) breathe with the kick and pass through the wide chorus
  const CHC={pad:{duck:1},sub:{},kick:{},mel:{p:.08,s:.4,e:.5},arp:{p:-.22,s:.3,e:.3},tok:{p:.18,s:.25},rub:{p:.12,s:.35,e:.3},wood:{p:-.15,s:.2},bell:{p:.18,s:.55,e:.35,g:.85},pan:{p:-.08,s:.3,e:.25,g:.95},ep:{p:-.14,s:.35,e:.22,g:.85,duck:1},harp:{p:.22,s:.35,e:.2,g:.8},kal:{p:-.2,s:.4,e:.3,g:.9},
    flute:{p:.05,s:.5,e:.3,g:.9},reed:{p:-.06,s:.3,g:.9},lead:{p:0,s:.45,e:.4,g:.8},seq:{p:.15,s:.3,e:.35,g:.8},acid:{g:.7},fbass:{g:1.32},clav:{p:.25,s:.12,g:.75},organ:{p:-.2,s:.3,g:.7,duck:1},wah:{p:.3,s:.22,g:.75},vox:{s:.45,e:.25,g:.9,duck:1},str:{s:.5,g:.75,duck:1},brass:{p:.1,s:.28,g:.8},
    sax:{p:.06,s:.45,e:.2,g:1.36},pno:{p:-.12,s:.3,g:.95},vibe:{p:.16,s:.45,e:.2,g:.9},bass:{s:.06,g:1.1},brush:{p:.22,s:.16},swish:{p:.22,s:.16},ride:{p:.32,s:.18,g:.75},
    kick2:{},snare:{p:.05,s:.18,g:.8},clap:{s:.25,g:.8},hat:{p:.3,g:.6},ohat:{p:.3,g:.55},shaker:{p:-.35,g:.6},conga:{p:-.25,s:.2,g:.85},bongo:{p:.3,s:.2,g:.75},clave:{p:.4,s:.2,g:.6},cowbell:{p:.2,g:.5},tom:{s:.3,g:.9},drip:{s:.6,e:.4,g:.7},rim:{p:.2,g:.6},whisper:{s:.6,g:.8}};
  function chan(name){ const k=name; if(ch[k]) return ch[k]; const o=CHC[name]||{}, g=ctx.createGain(); g.gain.value=o.g==null?1:o.g; let n=g;
    if(o.duck){ n.connect(duck); return (ch[k]=g); }
    if(o.p&&ctx.createStereoPanner){ const p=ctx.createStereoPanner(); p.pan.value=o.p; n.connect(p); n=p; } n.connect(bbus);
    if(o.s){ const sd=ctx.createGain(); sd.gain.value=o.s; n.connect(sd); sd.connect(hall); } if(o.e){ const e=ctx.createGain(); e.gain.value=o.e; n.connect(e); e.connect(echoD); } return (ch[k]=g); }
  function resume(){ init(); if(ctx&&ctx.state!=='running') ctx.resume().catch(()=>{}); }
  // ---------- mallets on wood: each note is rendered once, from a few decaying partials ----------
  const SR=22050, SB=new Map(), SBMAX=(R3.MOB?11:24)*1048576, SQ=[], LATE=[]; let sT=0, sBytes=0, keep=new Set();
  function render(parts,dur,att,knock,kcut,lpc){ att=Math.max(att,.008); knock*=.5; const N=Math.floor(SR*dur), d=new Float32Array(N); for(const p of parts){ const f=p[0], tau=p[2]; if(f>SR*.45) continue; const g=f>parts[0][0]*1.5?.55:1; const w=2*Math.PI*f/SR, cw=Math.cos(w), sw=Math.sin(w), k=Math.exp(-1/(tau*SR)); let re=1, im=0, e=p[1]*g; const n=Math.min(N,Math.floor(tau*SR*7)); for(let i=0;i<n;i++){ const r=re*cw-im*sw; im=re*sw+im*cw; re=r; d[i]+=im*e; e*=k; } }
    let lp=0, s=17; const ka=1-Math.exp(-2*Math.PI*kcut/SR); for(let i=0;i<Math.min(N,700);i++){ s=(s*16807)%2147483647; lp+=((s/1073741823.5-1)-lp)*ka; d[i]+=lp*knock*Math.exp(-i/(SR*.007)); }
    let m=0, z=0; const sm=1-Math.exp(-2*Math.PI*(lpc||3400)/SR), A=Math.max(1,Math.floor(SR*att)), F=Math.floor(SR*.05); for(let i=0;i<N;i++){ z+=(d[i]-z)*sm; d[i]=z*(i<A?i/A:1)*(i>N-F?(N-i)/F:1); const q=Math.abs(d[i]); if(q>m) m=q; } for(let i=0;i<N;i++) d[i]*=.5/(m||1); return d; }
  const GEN={ // a rubber mallet on a rosewood bar over its resonator: a round fundamental, a hint of the bar's second partial, no click
    rub(m){ const f=hz(m), tau=Math.max(.25,Math.min(1.25,1.25-(m-45)*.024)), hi=Math.max(.3,Math.min(1,1-(m-72)/24)); return render([[f,1,tau],[f*4,.3*hi,tau*.24],[f*9.2,.05*hi,tau*.07]],Math.min(3,tau*5),.004,.1,700); },
    // a wooden mallet on a small log: short, dry and friendly
    wood(m){ const f=hz(m); return render([[f,1,.16],[f*3,.32,.06],[f*6.3,.1,.025]],.6,.0012,.14,1200); },
    // a music box, a celesta: bell partials that die away at different speeds
    bell(m){ const f=hz(m); return render([[f,1,1.5],[f*2.76,.42,.55],[f*5.4,.2,.28],[f*8.93,.09,.14]],2.8,.002,.04,3000,9000); },
    // a steel pan: the fundamental, a strong octave and the twelfth, struck bright
    pan(m){ const f=hz(m); return render([[f,1,.7],[f*2,.55,.4],[f*3.01,.24,.22],[f*4.02,.1,.12],[f*1.5,.04,.18]],1.6,.002,.1,3000,8000); },
    // an electric piano: a round tone, a little bark, the tine's ping
    ep(m){ const f=hz(m), tau=Math.max(.5,1.8-(m-48)*.03); return render([[f,1,tau],[f*2,.3,tau*.38],[f*3,.09,tau*.2],[f*14.2,.05,.02]],Math.min(3,tau*3),.003,.03,2000,7000); },
    // a harpsichord pluck: many harmonics, the high ones gone first
    harp(m){ const f=hz(m), P=[]; for(let k=1;k<=9;k++) P.push([f*k,Math.pow(.72,k-1)*(k%2?1:.8),.55/Math.sqrt(k)]); return render(P,1.1,.0008,.14,4500,9000); },
    // a kalimba: a soft thumb on a steel tongue
    kal(m){ const f=hz(m); return render([[f,1,.8],[f*5.9,.16,.07],[f*2.01,.07,.3]],1.4,.002,.06,2000,7000); },
    // a piano with a felt pedal: two strings a hair apart, partials slightly stretched, a soft hammer
    pno(m){ const f=hz(m), T=Math.max(.45,Math.min(2.3,2.4-(m-40)*.033)), P=[], q=m>70?.5:.6; for(let k=1;k<=8;k++){ const fk=f*k*Math.sqrt(1+.00035*k*k), a=Math.pow(q,k-1)*(k===2?1.3:1); P.push([fk*.9996,a*.55,T/(1+.42*(k-1))],[fk*1.0005,a*.45,T*.8/(1+.5*(k-1))]); } return render(P,Math.min(3,T*2),.003,.08,1500,5000); },
    // a vibraphone, its fans turning slowly
    vibe(m){ const f=hz(m), d=render([[f,1,1.6],[f*4,.2,.4],[f*10.1,.03,.06]],2.8,.003,.05,1200,6000); for(let i=0;i<d.length;i++) d[i]*=1-.24*(.5-.5*Math.cos(2*Math.PI*4.9*i/SR)); return d; },
    // a double bass, plucked with the side of the finger
    bass(m){ const f=hz(m); return render([[f,.7,.62],[f*2.003,1,.44],[f*3.01,.66,.3],[f*4.02,.4,.18],[f*5.05,.22,.11],[f*6.1,.1,.07]],1.9,.006,.2,520,3200); }};
  const RANGE={rub:[45,86],wood:[40,80],bell:[60,102],pan:[50,92],ep:[36,96],harp:[36,92],kal:[48,92],pno:[33,96],vibe:[53,91],bass:[28,57]}, DAMP={pno:.1,vibe:.25,bass:.05};
  // notes already carved are kept while there is room; the ones nobody has played for the longest time go first, never the ones of the piece that is on
  function shelf(key,d){ const old=SB.get(key); if(old) return old; const b=(ctx||S.ctx).createBuffer(1,d.length,SR); b.getChannelData(0).set(d); SB.set(key,b); sBytes+=d.length*4; if(sBytes>SBMAX) for(const [k,q] of SB){ if(sBytes<=SBMAX) break; if(k===key||keep.has(k)) continue; SB.delete(k); sBytes-=q.length*4; } return b; }
  function sbuf(kind,m){ const key=kind+m, b=SB.get(key); if(b){ SB.delete(key); SB.set(key,b); return b; } const i=SQ.findIndex(q=>q[2]===key); if(i>=0) SQ.splice(i,1); return shelf(key,GEN[kind](m)); }
  // the notes are carved in a workshop of its own (another thread), so that the picture never waits for them; where a page may not have one, a little at a time between two frames
  let WK=null, wkOff=false, wkN=0, busyN=0; const JOB=new Map();
  function ask(msg,done,fail){ if(!WK&&!wkOff) try{ const src='const SR='+SR+',hz='+hz+';'+render+';'+hallD+';const GEN={'+Object.values(GEN).join(',')+'};onmessage=e=>{const [id,q]=e.data,r=q[0]==="hall"?hallD(q[1],q[2]):[GEN[q[0]](q[1])];postMessage([id,r],r.map(d=>d.buffer));};', url=URL.createObjectURL(new Blob([src],{type:'text/javascript'})); WK=new Worker(url); WK.onmessage=e=>{ const j=JOB.get(e.data[0]); JOB.delete(e.data[0]); if(j) j[0](e.data[1]); }; WK.onerror=e=>{ if(e.preventDefault) e.preventDefault(); wkOff=true; WK=null; const L=[...JOB.values()]; JOB.clear(); busyN=0; for(const j of L) j[1](); }; }catch(e){ wkOff=true; WK=null; }
    if(!WK) return false; const id=++wkN; JOB.set(id,[done,fail]); WK.postMessage([id,msg]); return true; }
  function warm(kind,m){ const key=kind+m; if(SB.has(key)||SQ.some(q=>q[2]===key)) return; SQ.push([kind,m,key]); if(!sT) sT=setTimeout(pump,wkOff?16:0); }
  function pump(){ sT=0; while(SQ.length&&!wkOff&&busyN<2){ const q=SQ.shift(); if(SB.has(q[2])) continue; const redo=()=>{ SQ.unshift(q); if(!sT) sT=setTimeout(pump,16); }; if(ask([q[0],q[1]],r=>{ busyN--; shelf(q[2],r[0]); pump(); },redo)) busyN++; else { redo(); return; } } if(!wkOff) return;
    const t0=performance.now(); while(SQ.length&&performance.now()-t0<2.5){ const q=SQ.shift(); try{ sbuf(q[0],q[1]); }catch(e){} } if(SQ.length&&!sT) sT=setTimeout(pump,16); }
  const fitM=(kind,m)=>{ const r=RANGE[kind]||[40,86]; while(m<r[0]) m+=12; while(m>r[1]) m-=12; return m; };
  function hit(kind,t,m,v,dest,d){ m=fitM(kind,m); const s=ctx.createBufferSource(), g=ctx.createGain(); s.buffer=sbuf(kind,m); g.gain.value=v; s.connect(g); g.connect(dest); s.start(t); if(d&&DAMP[kind]){ g.gain.setValueAtTime(v,t); g.gain.setTargetAtTime(0,t+d,DAMP[kind]); s.stop(t+d+DAMP[kind]*7); } }
  // a slow pad: two filtered saws a few cents apart with a triangle underneath, behind a filter that opens and closes like breath
  function pad(t,m,dur,v,dest){ const f=hz(m), end=t+Math.max(.8,dur), st=end+3.6, lp=ctx.createBiquadFilter(), a=ctx.createGain(), c0=Math.min(1300,320+f*1.8), c1=Math.min(2100,600+f*3.3); lp.type='lowpass'; lp.Q.value=.6; lp.frequency.setValueAtTime(c0,t); lp.frequency.linearRampToValueAtTime(c1,t+dur*.45+.4); lp.frequency.linearRampToValueAtTime(c0,end+1.4);
    for(const q of [['sawtooth',-8,.38],['sawtooth',9,.38],['triangle',0,.36]]){ const o=ctx.createOscillator(), og=ctx.createGain(); o.type=q[0]; o.frequency.value=f; o.detune.value=q[1]; og.gain.value=q[2]; o.connect(og); og.connect(lp); o.start(t); o.stop(st); }
    const pk=.125*v; a.gain.setValueAtTime(0,t); a.gain.linearRampToValueAtTime(pk,t+1.3); a.gain.setTargetAtTime(pk*.85,t+1.4,1.5); a.gain.setTargetAtTime(0,end,.8); lp.connect(a); a.connect(dest); }
  function sub(t,m,dur,v,dest){ const f=hz(m), end=t+Math.max(.15,dur), a=ctx.createGain(), o=ctx.createOscillator(), o2=ctx.createOscillator(), g2=ctx.createGain(), lp=ctx.createBiquadFilter(); o.type='sine'; o.frequency.value=f; o2.type='sawtooth'; o2.frequency.value=f; g2.gain.value=.42; lp.type='lowpass'; lp.frequency.value=560; lp.Q.value=.7; o.connect(a); o2.connect(g2); g2.connect(lp); lp.connect(a);
    const pk=.105*v; a.gain.setValueAtTime(0,t); a.gain.linearRampToValueAtTime(pk,t+.05); a.gain.setTargetAtTime(pk*.7,t+.06,.4); a.gain.setTargetAtTime(0,end,.12); a.connect(dest); o.start(t); o2.start(t); o.stop(end+1); o2.stop(end+1); }
  function kick(t,v,dest){ const o=ctx.createOscillator(), a=ctx.createGain(); o.type='sine'; o.frequency.setValueAtTime(88,t); o.frequency.exponentialRampToValueAtTime(46,t+.15); a.gain.setValueAtTime(0,t); a.gain.linearRampToValueAtTime(.22*v,t+.012); a.gain.setTargetAtTime(0,t+.05,.075); o.connect(a); a.connect(dest); o.start(t); o.stop(t+.7); }
  // ---------- voices played live: winds, reeds, synths, organs, a robot choir ----------
  const O=(type,f,t,stop)=>{ const o=ctx.createOscillator(); o.type=type; o.frequency.setValueAtTime(f,t); o.start(t); o.stop(stop); return o; };
  const GA=v=>{ const g=ctx.createGain(); g.gain.value=v; return g; };
  const BQ=(type,f,q)=>{ const b=ctx.createBiquadFilter(); b.type=type; b.frequency.value=f; b.Q.value=q==null?.7:q; return b; };
  const ENV=(g,t,a,pk,dec,sus,end,rel)=>{ g.gain.setValueAtTime(0,t); g.gain.linearRampToValueAtTime(pk,t+a); g.gain.setTargetAtTime(pk*sus,t+a,dec); g.gain.setTargetAtTime(0,end,rel); };
  const NZ=(t,stop,off)=>{ const n=ctx.createBufferSource(); n.buffer=noise; n.loop=true; n.start(t,off==null?Math.random()*.9:off); n.stop(stop); return n; };
  const vib=(t,stop,rate,depth,delay,targets)=>{ const l=O('sine',rate,t,stop), g=GA(0); g.gain.setValueAtTime(0,t); g.gain.linearRampToValueAtTime(depth,t+delay); l.connect(g); for(const p of targets) g.connect(p); };
  const last={};
  const VTAIL={seq:.32,acid:.32,fbass:.32,clav:.28,wah:.35,flute:.6,reed:.5,sax:.6,organ:.55,brass:.65,lead:1.0,vox:1.1,str:1.2};
  function voiceLive(ins,t,m,dur,v,dest){ const f=hz(m), end=t+Math.max(.06,dur), stop=end+(VTAIL[ins]||.8);
    switch(ins){
      case 'flute': { const g=GA(0), o=O('sine',f,t,stop), o2=O('triangle',f*2,t,stop), g2=GA(.1); o.connect(g); o2.connect(g2); g2.connect(g); vib(t,stop,5.1,f*.006,.35,[o.frequency]);
        const bp=BQ('bandpass',Math.min(8000,f*2.2),1.6), ng=GA(0), n=NZ(t,stop); n.connect(bp); bp.connect(ng); ng.gain.setValueAtTime(0,t); ng.gain.linearRampToValueAtTime(.05*v,t+.03); ng.gain.setTargetAtTime(.01*v,t+.05,.12); ng.gain.setTargetAtTime(0,end,.06); ng.connect(dest);
        ENV(g,t,.07,.15*v,.4,.85,end,.1); g.connect(dest); break; }
      case 'reed': { const lp=BQ('lowpass',Math.min(4400,f*6),.7), pk=ctx.createBiquadFilter(); pk.type='peaking'; pk.frequency.value=1300; pk.Q.value=1.1; pk.gain.value=5;
        for(const [dt,gn] of [[-10,.3],[0,.36],[10,.3]]){ const o=O('sawtooth',f,t,stop), g=GA(gn); o.detune.value=dt; o.connect(g); g.connect(lp); }
        const a=GA(0); lp.connect(pk); pk.connect(a); ENV(a,t,.03,.08*v,.25,.82,end,.06); a.connect(dest); break; }
      // an alto saxophone, dry and sweet: it scoops into the first note, slides between the others, and trembles only when it holds
      case 'sax': { const L=last.sax, leg=L&&t>=L.t&&t-L.t<L.d+.09, from=leg?hz(L.m):f*.968; last.sax={t,m,d:dur}; const lp=BQ('lowpass',Math.min(3200,f*3.3),.6), pk=ctx.createBiquadFilter(), a=GA(0), o1=O('sawtooth',from,t,stop), g1=GA(.32), o2=O('triangle',from,t,stop), g2=GA(.85); pk.type='peaking'; pk.frequency.value=1000; pk.Q.value=1.1; pk.gain.value=4.5;
        for(const o of [o1,o2]) o.frequency.exponentialRampToValueAtTime(f,t+(leg?.04:.075)); vib(t,stop,4.8,f*.0055,Math.max(.5,Math.min(1.1,dur*.9)),[o1.frequency,o2.frequency]); o1.connect(g1); g1.connect(lp); o2.connect(g2); g2.connect(lp); lp.connect(pk); pk.connect(a);
        const bp=BQ('bandpass',Math.min(6000,f*3),.8), ng=GA(0), n=NZ(t,stop); n.connect(bp); bp.connect(ng); ng.gain.setValueAtTime(0,t); ng.gain.linearRampToValueAtTime(.022*v,t+.03); ng.gain.setTargetAtTime(.007*v,t+.06,.1); ng.gain.setTargetAtTime(0,end,.05); ng.connect(dest);
        ENV(a,t,leg?.03:.06,.13*v,.4,.84,end,.075); a.connect(dest); break; }
      case 'lead': { const L=last.lead, from=L&&t-L.t<L.d+.3&&t>=L.t?hz(L.m):f; last.lead={t,m,d:dur};
        const lp=BQ('lowpass',Math.min(5200,f*7),2.2), a=GA(0), o1=O('sawtooth',from,t,stop), o2=O('square',from,t,stop), g2=GA(.4); o2.detune.value=-7;
        for(const o of [o1,o2]) o.frequency.exponentialRampToValueAtTime(f,t+.08); o1.connect(lp); o2.connect(g2); g2.connect(lp); vib(t,stop,5.4,f*.005,.4,[o1.frequency,o2.frequency]);
        lp.frequency.setValueAtTime(Math.min(7000,f*9),t); lp.frequency.setTargetAtTime(Math.min(3600,f*4),t+.05,.25); ENV(a,t,.02,.085*v,.3,.85,end,.18); lp.connect(a); a.connect(dest); break; }
      case 'seq': { const lp=BQ('lowpass',2600,4), a=GA(0), o=O('sawtooth',f,t,stop); o.connect(lp); lp.frequency.setValueAtTime(Math.min(5200,900+f*3)*(.6+v*.6),t); lp.frequency.setTargetAtTime(Math.max(300,f*1.2),t+.01,.07);
        a.gain.setValueAtTime(0,t); a.gain.linearRampToValueAtTime(.15*v,t+.004); a.gain.setTargetAtTime(0,t+.02,.1); lp.connect(a); a.connect(dest); break; }
      case 'acid': { const lp=BQ('lowpass',300,9), a=GA(0), o=O('sawtooth',f,t,stop); o.connect(lp); lp.frequency.setValueAtTime(240+1900*v,t); lp.frequency.exponentialRampToValueAtTime(190,t+.22); ENV(a,t,.005,.11*v,.12,.6,end,.04); lp.connect(a); a.connect(dest); break; }
      case 'fbass': { const lp=BQ('lowpass',1200,1.1), a=GA(0), o=O('square',f,t,stop), s=O('sine',f,t,stop), gs=GA(.9), gq=GA(.35); o.connect(gq); gq.connect(lp); s.connect(gs); gs.connect(a);
        lp.frequency.setValueAtTime(Math.min(2600,700+v*1600),t); lp.frequency.setTargetAtTime(420,t+.01,.08); lp.connect(a); ENV(a,t,.004,.17*v,.16,.55,end,.035); a.connect(dest);
        if(v>.95){ const h=BQ('highpass',2400,.7), ng=GA(0), n=NZ(t,t+.05); n.connect(h); h.connect(ng); ng.gain.setValueAtTime(.06*v,t); ng.gain.setTargetAtTime(0,t+.004,.006); ng.connect(dest); } break; }
      case 'clav': { const hp=BQ('highpass',260,.7), lp=BQ('lowpass',3600,3), a=GA(0), o=O('square',f,t,stop); o.connect(hp); hp.connect(lp); lp.frequency.setValueAtTime(4200,t); lp.frequency.setTargetAtTime(900,t+.005,.05);
        a.gain.setValueAtTime(0,t); a.gain.linearRampToValueAtTime(.075*v,t+.002); a.gain.setTargetAtTime(.03*v,t+.01,.05); a.gain.setTargetAtTime(0,Math.min(end,t+.16),.02); lp.connect(a); a.connect(dest); break; }
      case 'organ': { const a=GA(0), sum=GA(1), tr=GA(1), l=O('sine',6.2,t,stop), lg=GA(.12); l.connect(lg); lg.connect(tr.gain); for(const [k,g] of [[.5,.45],[1,1],[1.5,.55],[2,.5],[3,.26],[4,.18]]){ const o=O('sine',f*k,t,stop), og=GA(g); o.connect(og); og.connect(sum); }
        sum.connect(tr); tr.connect(a); ENV(a,t,.012,.036*v,.4,.92,end,.07); a.connect(dest); const c=GA(0), o3=O('sine',f*3,t,t+.1); o3.connect(c); c.gain.setValueAtTime(.03*v,t); c.gain.setTargetAtTime(0,t+.005,.02); c.connect(dest); break; }
      case 'wah': { const bp=BQ('bandpass',400,5.5), a=GA(0), o=O('sawtooth',f,t,stop); o.connect(bp); bp.frequency.setValueAtTime(380,t); bp.frequency.linearRampToValueAtTime(2000,t+.06); bp.frequency.setTargetAtTime(600,t+.07,.09);
        ENV(a,t,.005,.16*v,.12,.5,end,.04); bp.connect(a); a.connect(dest); break; }
      case 'vox': { const a=GA(0), o=O('sawtooth',f,t,stop), o2=O('sawtooth',f,t,stop); o2.detune.value=8; vib(t,stop,5,f*.004,.25,[o.frequency,o2.frequency]); const sum=GA(1); o.connect(sum); o2.connect(sum);
        for(const [ff,g] of [[730,1],[1090,.55],[2440,.22]]){ const b=BQ('bandpass',ff,7), bg=GA(g); sum.connect(b); b.connect(bg); bg.connect(a); } ENV(a,t,.07,.34*v,.4,.9,end,.22); a.connect(dest); break; }
      case 'str': { const lp=BQ('lowpass',Math.min(3200,f*5),.5), a=GA(0); for(const dt of [-8,0,8]){ const o=O('sawtooth',f,t,stop), g=GA(.33); o.detune.value=dt; o.connect(g); g.connect(lp); } ENV(a,t,.22,.05*v,.6,.9,end,.4); lp.connect(a); a.connect(dest); break; }
      case 'brass': { const lp=BQ('lowpass',600,1.3), a=GA(0); for(const dt of [-5,5]){ const o=O('sawtooth',f,t,stop), g=GA(.5); o.detune.value=dt; o.connect(g); g.connect(lp); } lp.frequency.setValueAtTime(500,t); lp.frequency.linearRampToValueAtTime(Math.min(3600,f*7),t+.07); lp.frequency.setTargetAtTime(Math.min(2000,f*4),t+.1,.2);
        ENV(a,t,.03,.09*v,.25,.75,end,.1); lp.connect(a); a.connect(dest); break; } } }
  // ---------- drums and little noises ----------
  function drum(ins,t,m,dur,v,dest){
    const noisy=(type,f,q,pk,dec,at)=>{ const st=t+(at||0)+Math.min(1.4,dec*7+.05), b=BQ(type,f,q), g=GA(0), n=NZ(t+(at||0),st); n.connect(b); b.connect(g); g.gain.setValueAtTime(0,t+(at||0)); g.gain.linearRampToValueAtTime(pk*v,t+(at||0)+.002); g.gain.setTargetAtTime(0,t+(at||0)+.004,dec); g.connect(dest); return b; };
    const tonal=(type,f0,f1,glide,pk,dec)=>{ const st=t+Math.min(1.4,Math.max(glide,dec*7)+.06), o=O(type,f0,t,st), g=GA(0); o.frequency.exponentialRampToValueAtTime(Math.max(20,f1),t+glide); o.connect(g); g.gain.setValueAtTime(0,t); g.gain.linearRampToValueAtTime(pk*v,t+.003); g.gain.setTargetAtTime(0,t+.005,dec); g.connect(dest); };
    switch(ins){
      case 'kick2': tonal('sine',150,44,.11,.5,.12); noisy('highpass',3200,.7,.08,.006); break;
      case 'snare': noisy('bandpass',2100,.8,.34,.06); tonal('triangle',190,170,.05,.17,.035); break;
      case 'clap': for(const at of [0,.011,.022]) noisy('bandpass',1250,1.3,.36,.006,at); noisy('bandpass',1250,1.1,.27,.07,.03); break;
      case 'hat': noisy('highpass',6200,.7,.36,.017); break;
      case 'ohat': noisy('highpass',5800,.7,.26,.08); break;
      case 'prato': noisy('highpass',3200,.5,.2,.16); noisy('bandpass',6500,.6,.12,.3); break;
      case 'shaker': { const b=BQ('bandpass',5600,1.4), g=GA(0), n=NZ(t,t+.2); n.connect(b); b.connect(g); g.gain.setValueAtTime(0,t); g.gain.linearRampToValueAtTime(.2*v,t+.012); g.gain.setTargetAtTime(0,t+.016,.022); g.connect(dest); break; }
      case 'conga': { const f=hz(m||60)*.5; tonal('sine',f*1.4,f,.03,.36,.09); tonal('triangle',f*2.8,f*2,.03,.1,.05); noisy('bandpass',1900,2,.12,.006); break; }
      case 'bongo': { const f=hz(m||67)*.5; tonal('sine',f*1.4,f,.02,.3,.05); tonal('triangle',f*2.8,f*2,.02,.1,.03); noisy('bandpass',2600,2,.1,.005); break; }
      case 'clave': tonal('sine',hz(m||84)*1.2,hz(m||84)*1.2,.01,.2,.018); break;
      case 'cowbell': { const b=BQ('bandpass',2640,2), g=GA(0); for(const f of [540,800]){ const o=O('square',f,t,t+.55); o.connect(b); } b.connect(g); g.gain.setValueAtTime(0,t); g.gain.linearRampToValueAtTime(.1*v,t+.002); g.gain.setTargetAtTime(0,t+.01,.07); g.connect(dest); break; }
      case 'tom': { const f=hz(m||40)*1.2; tonal('sine',f*1.5,f*.8,.2,.4,.13); break; }
      case 'drip': { const f=hz(m||84); tonal('sine',f,f*1.9,.05,.14,.045); break; }
      case 'brush': noisy('bandpass',3000,.6,.16,.045); break;
      case 'swish': { const b=BQ('bandpass',2500,.6), g=GA(0), n=NZ(t,t+.85); n.connect(b); b.connect(g); b.frequency.setValueAtTime(1900,t); b.frequency.linearRampToValueAtTime(3600,t+.16); g.gain.setValueAtTime(0,t); g.gain.linearRampToValueAtTime(.085*v,t+.08); g.gain.setTargetAtTime(0,t+.1,.1); g.connect(dest); break; }
      case 'ride': noisy('highpass',5200,.6,.05,.17); noisy('bandpass',4300,7,.26,.06); break;
      case 'rim': noisy('highpass',2600,.7,.16,.008); tonal('sine',1700,1600,.01,.14,.012); break;
      case 'whisper': { const len=Math.max(1,dur), b=BQ('bandpass',600,4), g=GA(0), n=NZ(t,t+len+.5); n.connect(b); b.connect(g); b.frequency.setValueAtTime(500,t); b.frequency.linearRampToValueAtTime(1800,t+len*.6); b.frequency.linearRampToValueAtTime(900,t+len);
        g.gain.setValueAtTime(0,t); g.gain.linearRampToValueAtTime(.07*v,t+len*.4); g.gain.linearRampToValueAtTime(0,t+len); g.connect(dest); break; } } }
  // ---------- the band ----------
  const songs={}, getSong=id=>songs[id]||(songs[id]=SONGBOOK.build(id)), VOL={mel:.56,arp:.78,tok:.6,rub:.6,wood:.7,bell:.8,pan:.9,ep:.85,harp:.8,kal:.85,pno:.8,vibe:.75,bass:.72};
  const SMP={mel:'rub',arp:'rub',tok:'wood',rub:'rub',wood:'wood',bell:'bell',pan:'pan',ep:'ep',harp:'harp',kal:'kal',pno:'pno',vibe:'vibe',bass:'bass'}, LIVE=new Set(['flute','sax','reed','lead','seq','acid','fbass','clav','organ','wah','vox','str','brass']);
  function play(e,t){ const ins=e.ins; if(ins==='tone'){ if(tape){ tape.frequency.cancelScheduledValues(t); tape.frequency.setValueAtTime(tape.frequency.value,t); tape.frequency.setTargetAtTime(e.n,t,Math.max(.02,e.d/3)); } return; }
    const dest=chan(ins); if(ins==='pad') pad(t,e.n,e.d,e.v,dest); else if(ins==='sub') sub(t,e.n,e.d,e.v,dest);
    else if(ins==='kick'||ins==='kick2'){ if(ins==='kick') kick(t,e.v,dest); else drum(ins,t,e.n,e.d,e.v,dest); const pmp=S.song&&S.song.pump; duck.gain.setTargetAtTime(pmp?.42:.62,t,.012); duck.gain.setTargetAtTime(1,t+.08,pmp?.11:.17); }
    else if(SMP[ins]) hit(SMP[ins],t,e.n,e.v*(VOL[ins]||.7),dest,DAMP[ins]?e.d:0); else if(LIVE.has(ins)) voiceLive(ins,t,e.n,e.d,e.v,dest); else drum(ins,t,e.n,e.d,e.v,dest); }
  function tick(){ if(!ctx||!S.song||S.hush) return; for(let i=LATE.length-1;i>=0;i--){ const q=LATE[i]; if(SB.has(q[2])||q[1]-ctx.currentTime<.07){ LATE.splice(i,1); if(q[1]>ctx.currentTime-.03) play(q[0],q[1]); } }
    const song=S.song, ahead=ctx.currentTime+.4; for(let g=0;g<400;g++){ if(S.next>=song.events.length){ S.next=0; S.start+=song.dur; } const e=song.events[S.next], t=S.start+e.t; if(t>ahead) break; S.next++; if(t<ctx.currentTime-.05) continue; if(!S.on&&e.ins!=='tone') continue;
      // a note that is still being carved waits for its turn: it is asked for first and played when it comes, always in time
      const k=SMP[e.ins]; if(k&&!wkOff&&t-ctx.currentTime>.1){ const m=fitM(k,e.n), key=k+m; if(!SB.has(key)){ const i=SQ.findIndex(q=>q[2]===key); if(i>0) SQ.unshift(SQ.splice(i,1)[0]); else if(i<0) warm(k,m); LATE.push([e,t,key]); continue; } } play(e,t); } }
  function playSong(id){ init(); if(!ctx) return; if(!SONGBOOK.has(id)) id='title'; if(S.want===id&&!S.hush) return; if(S.hush){ S.hush=0; clearTimeout(S.hT); if(S.want===id) S.want=null; } S.want=id; const song=getSong(id), t=ctx.currentTime, had=!!S.song, tok=++S.tok; S.key=song.key; S.minor=!!song.minor;
    SQ.length=0; LATE.length=0; keep=new Set(); for(const e of song.events){ const k=SMP[e.ins]; if(k){ const m=fitM(k,e.n); keep.add(k+m); warm(k,m); } } for(const m of [60,62,64,67,69,72,74,76,79,81]){ warm('rub',m); warm('wood',m); }
    if(had){ mbus.gain.cancelScheduledValues(t); mbus.gain.setValueAtTime(mbus.gain.value,t); mbus.gain.linearRampToValueAtTime(0,t+.5); } S.song=null;
    setTimeout(()=>{ if(!ctx||tok!==S.tok) return; const t2=ctx.currentTime; echoD.delayTime.setValueAtTime(.75*song.spb,t2); tape.frequency.cancelScheduledValues(t2); tape.frequency.setValueAtTime(song.tone||TA,t2); if(air) air.frequency.setValueAtTime(song.air||5600,t2); last.lead=last.sax=null;
      S.song=song; S.next=0; S.start=t2+.3; mbus.gain.cancelScheduledValues(t2); mbus.gain.setValueAtTime(0,t2); mbus.gain.linearRampToValueAtTime(S.on?MV*(song.gain||1):0,t2+.8); },had?560:30); if(!S.timer) S.timer=setInterval(tick,50); }
  function groove(on){ S.groove=!!on; if(!ctx) return; const t=ctx.currentTime; for(const g of GG){ g.gain.cancelScheduledValues(t); g.gain.setValueAtTime(g.gain.value,t); g.gain.linearRampToValueAtTime(on?1:GQ,t+(on?.4:1.2)); } tape.frequency.cancelScheduledValues(t); tape.frequency.setValueAtTime(tape.frequency.value,t); tape.frequency.linearRampToValueAtTime(on?TB:TA,t+(on?.6:1.6)); }
  // ---------- the interface: the same mallets, on the five notes of the piece that is playing ----------
  // the anchor octave of the interface is chosen so that these little notes always land where a phone speaker is comfortable
  const PM=[0,2,4,7,9], PN=[0,3,5,7,10], DIX={1:0,2:1,3:2,5:3,6:4};
  const nt=(d,o)=>{ const b=60+S.key-(S.key>8?12:0), i=DIX[d]==null?0:DIX[d]; return (b<67?b+12:b)+(S.minor?PN:PM)[i]+12*((o||0)-1); };
  const R=(t,d,o,v)=>hit('rub',t,nt(d,o),v*.62,ch.sfx), W=(t,d,o,v)=>hit('wood',t,nt(d,o),v*.8,ch.sfx), seq=(t,f,list,gap)=>list.forEach((q,i)=>f(t+i*gap,q[0],q[1],q[2]));
  function sfx(type,o){ o=o||{}; init(); if(!ctx||!S.on) return; const now=ctx.currentTime+(o.at||0); if(S.last[type]&&Math.abs(now-S.last[type])<.06) return; S.last[type]=now; const t=now+.006;
    try{ switch(type){
      case 'tap': { const d=[1,2,3,5][Math.min(3,o.v|0)]; R(t,d,1,.8); W(t,d,1,.2); break; }
      case 'tick': W(t,5,1,.4); break; case 'drip': seq(t,R,[[6,1,.45],[5,1,.4]],.09); break; case 'bad': seq(t,W,[[1,0,.6],[1,0,.5]],.12); break; case 'hint': seq(t,R,[[3,1,.6],[6,1,.6]],.12); break;
      case 'start': seq(t,R,[[1,0,.5],[5,0,.5],[1,1,.6]],.12); break; case 'btn': seq(t,R,o.color==='blue'?[[6,0,.7],[2,1,.7]]:[[5,0,.7],[1,1,.7]],.09); break;
      case 'creak': seq(t,W,[[1,0,.45],[2,0,.4],[1,0,.35],[2,0,.3]],.15); break; case 'honk': R(t,1,0,.9); R(t,5,0,.7); break;
      case 'whistle': for(const q of [0,.24]){ R(t+q,5,0,.75); R(t+q,1,1,.55); } break; case 'tram': seq(t,R,[[1,1,.6],[1,1,.55]],.17); break;
      case 'brake': W(t,2,0,.4); break; case 'bell': seq(t,W,[[5,1,.5],[5,1,.4]],.17); break; case 'dock': W(t,1,0,.6); R(t+.05,1,0,.5); break; case 'nham': seq(t,W,[[3,1,.4],[3,1,.4],[3,1,.4]],.11); break;
      case 'gift': seq(t,R,[[5,0,.45],[1,1,.45],[3,1,.5],[5,1,.55]],.075); break; case 'fruit': { const n=o.n|0; R(t,[1,2,3,5,6][n%5],1+((n/5|0)%2),.5); break; } case 'find': seq(t,R,[[3,1,.48],[6,1,.52]],.07); W(t,3,1,.18); break; case 'star': seq(t,R,[[5,1,.5],[[1,3,5][(o.n|0)%3],2,.58]],.09); break; case 'board': W(t,5,0,.5); R(t+.08,3,1,.6); break; case 'hop': W(t,6,1,.4); break;
      case 'moo': R(t,1,0,.85); R(t+.3,6,-1,.7); break; case 'water': seq(t,R,[[6,1,.32],[5,1,.32],[3,1,.32],[2,1,.32]],.07); break; case 'ding': seq(t,R,[[3,1,.6],[5,1,.6]],.1); break;
      case 'gate': W(t,1,0,.5); R(t+.07,5,0,.5); break; case 'grow': seq(t,R,[[1,1,.4],[2,1,.4],[3,1,.4],[5,1,.45]],.09); break; case 'thud': W(t,1,0,.7); break; case 'bonk': W(t,1,0,.8); R(t+.02,3,0,.6); break;
      case 'snore': R(t,1,0,.4); R(t+.6,6,-1,.35); break;
      case 'chop': W(t,1,0,.8); W(t+.014,5,-1,.5); break; case 'saw': seq(t,W,[[2,0,.22],[3,0,.2]],.1); break; case 'build': seq(t,R,[[1,1,.5],[3,1,.55],[5,1,.6]],.08); break;
      case 'lift': seq(t,R,[[1,0,.42],[3,0,.42],[5,0,.46],[1,1,.5]],.1); { const s=ctx.createBufferSource(), f=ctx.createBiquadFilter(), a=ctx.createGain(); s.buffer=noise; f.type='lowpass'; f.frequency.setValueAtTime(420,t); f.frequency.linearRampToValueAtTime(700,t+.5); a.gain.setValueAtTime(0,t); a.gain.linearRampToValueAtTime(.07,t+.15); a.gain.setTargetAtTime(0,t+.5,.22); s.connect(f); f.connect(a); a.connect(ch.sfx); s.start(t); s.stop(t+1.4); } break;
      case 'land': W(t,1,0,.6); R(t+.06,5,-1,.5); break; case 'pop': W(t,6,1,.45); R(t+.05,3,1,.3); break; case 'stamp': W(t,1,-1,.78); W(t+.012,1,0,.5); R(t+.02,5,-1,.34); break; case 'oink': seq(t,R,[[5,1,.6],[3,1,.5]],.07); break;
      case 'voice': { const d=[1,2,3,5,6][(Math.random()*5)|0]; (o.k==='w'?W:R)(t,d,o.o==null?1:o.o,o.k==='w'?.3:.36); break; }
      case 'item': seq(t,R,[[1,1,.55],[3,1,.55],[5,1,.6],[1,2,.68]],.09); seq(t+.4,R,[[5,1,.5],[1,2,.55]],0); W(t+.4,1,1,.3); break;
      case 'secret': seq(t,R,[[6,1,.5],[5,1,.5],[6,1,.5],[2,2,.6],[3,2,.62],[5,2,.66]],.085); break;
      case 'step': W(t,[5,6][(Math.random()*2)|0],0,.1); break;
      case 'meow': R(t,5,2,.5); R(t+.13,3,2,.42); R(t+.24,2,2,.3); break;
      case 'cluck': W(t,2,1,.42); W(t+.08,2,1,.32); W(t+.2,3,1,.26); break;
      case 'baa': { const d=[1,2,3,5][(o.n|0)%4]; for(let k=0;k<4;k++) R(t+k*.06,d,0,.42-k*.06); break; }
      case 'woof': W(t,1,0,.75); W(t+.14,1,0,.55); break;
      case 'croak': { const d=[1,3,5][(o.n|0)%3]; R(t,d,0,.55); R(t+.07,d,0,.45); R(t+.14,d,0,.3); break; }
      case 'crystal': R(t,[3,5,6,1,2][(o.n|0)%5],2,.55); R(t+.18,[3,5,6,1,2][((o.n|0)+2)%5],2,.3); break;
      case 'catch': R(t,[1,2,3,5,6][(o.n|0)%5],2,.55); R(t+.07,[1,2,3,5,6][((o.n|0)+2)%5],2,.4); break;
      case 'chime': R(t,o.d||1,1,.85); R(t+.01,o.d||1,2,.28); break;
      case 'lullaby': LUL.seq.forEach((k,i)=>hit('bell',t+.4+i*.6,LUL.notes[k]+12,o.soft?.2:.5,solo)); break;
      case 'hammer': W(t,1,0,.7); W(t+.012,6,0,.3); break;
      case 'rail': W(t,[1,2][(Math.random()*2)|0],-1,.16); break;
      case 'pump': seq(t,W,[[1,0,.4],[2,0,.35],[1,0,.4],[2,0,.35]],.16); break;
      case 'clank': W(t,1,-1,.85); W(t+.04,5,0,.55); R(t+.06,5,-1,.3); break;
      case 'shake': case 'wind': case 'bats': case 'sneeze': { const s2=ctx.createBufferSource(), f=ctx.createBiquadFilter(), a=ctx.createGain(); s2.buffer=noise; const L=type==='wind'?1.3:type==='shake'?.45:type==='bats'?.6:.5;
        f.type=type==='wind'?'bandpass':'highpass'; f.frequency.setValueAtTime(type==='wind'?500:type==='bats'?2400:1200,t); if(type==='wind') f.frequency.linearRampToValueAtTime(1100,t+L*.5); f.Q.value=type==='wind'?.8:.5;
        const pk=type==='wind'?.09:type==='sneeze'?.16:.06; a.gain.setValueAtTime(0,t); a.gain.linearRampToValueAtTime(pk,t+(type==='sneeze'?.02:L*.3)); a.gain.linearRampToValueAtTime(0,t+L); s2.connect(f); f.connect(a); a.connect(ch.sfx); s2.start(t); s2.stop(t+L+.1);
        if(type==='bats') seq(t,R,[[6,2,.2],[5,2,.18],[6,2,.16]],.07); if(type==='sneeze'){ seq(t-.3,R,[[3,1,.4],[5,1,.45]],.12); W(t,1,0,.7); } break; }
      case 'splash': { const s=ctx.createBufferSource(), f=ctx.createBiquadFilter(), a=ctx.createGain(); s.buffer=noise; f.type='lowpass'; f.frequency.setValueAtTime(1300,t); f.frequency.exponentialRampToValueAtTime(240,t+.5); a.gain.setValueAtTime(0,t); a.gain.linearRampToValueAtTime(.16,t+.02); a.gain.setTargetAtTime(0,t+.08,.14); s.connect(f); f.connect(a); a.connect(ch.sfx); s.start(t); s.stop(t+.9); seq(t+.05,R,[[5,0,.5],[3,0,.45],[1,0,.4]],.1); break; }
    } }catch(e){} }
  function jingle(kind){ init(); if(!ctx||!S.on) return; const t=ctx.currentTime+.05, k=48+S.key+(S.key<2?12:0), vi=k+9-(k+9>61?12:0);
    if(kind==='win'){ for(const iv of [0,4,7,9,14]) pad(t,k+iv,2.6,.45,ch.sfx); sub(t,36+S.key,2,.4,ch.sfx); seq(t,R,[[1,0,.5],[2,0,.5],[3,0,.52],[5,0,.55],[6,0,.58],[1,1,.62],[2,1,.66],[3,1,.7]],.11); }
    else if(kind==='fail'){ for(const iv of [0,3,7,10]) pad(t+.3,vi+iv,1.8,.55,ch.sfx); seq(t,R,[[5,0,.65],[3,0,.6],[2,0,.6]],.22); } }
  function blip(){ if(!ctx||!S.on) return; if((S.bl=(S.bl+1)%3)) return; hit('wood',ctx.currentTime+.004,nt([1,2,3,5,6][(Math.random()*5)|0],1),.05,ch.sfx); }
  function toggle(){ S.on=!S.on; save(); init(); if(ctx){ const t=ctx.currentTime; for(const q of [[mbus,S.hush?0:MV*(S.song&&S.song.gain||1)],[sbus,SV],[solo,1]]){ q[0].gain.cancelScheduledValues(t); q[0].gain.setValueAtTime(q[0].gain.value,t); q[0].gain.linearRampToValueAtTime(S.on?q[1]:0,t+.3); } } return S.on; }
  // offline rendering for the tests: listening with numbers
  function _offline(id,secs,opt){ opt=opt||{}; const OC=window.OfflineAudioContext||window.webkitOfflineAudioContext, keep=[ctx,mbus,bbus,sbus,solo,hall,noise,duck,echoD,tape,air,GG,ch,S.ctx,S.groove,S.on,S.key,S.minor,S.song], oc=new OC(2,Math.ceil(44100*secs),44100);
    S.on=true; S.groove=!!opt.groove; graph(oc); S.ctx=oc; if(id){ const song=getSong(id), t0=opt.from||0; mbus.gain.value=MV*(song.gain||1); S.key=song.key; S.minor=!!song.minor; S.song=song; echoD.delayTime.value=.75*song.spb; tape.frequency.value=song.tone||TA; air.frequency.value=song.air||5600; last.lead=last.sax=null;
      for(const e of song.events){ if(e.t<t0||(opt.solo&&opt.solo.indexOf(e.ins)<0)) continue; if(e.t-t0>secs-.3) break; play(e,e.t-t0+.05); } }
    if(opt.key!=null) S.key=opt.key; if(opt.jingle) jingle(opt.jingle); if(opt.sfx) opt.sfx.forEach((k,i)=>sfx(k,{at:.1+i*(opt.gap||.8),v:i%4}));
    [ctx,mbus,bbus,sbus,solo,hall,noise,duck,echoD,tape,air,GG,ch,S.ctx,S.groove,S.on,S.key,S.minor,S.song]=keep; S.last={}; return oc.startRendering(); }
  // a single note on any instrument, on the interface bus (the singing dunes, the drum pads, the crank)
  function note(ins,m,v,d){ init(); if(!ctx||!S.on) return; const t=ctx.currentTime+.01; try{ if(SMP[ins]) hit(SMP[ins],t,m,v,ch.sfx); else if(LIVE.has(ins)) voiceLive(ins,t,m,d||.6,v,ch.sfx); else drum(ins,t,m,d||.25,v,ch.sfx); }catch(e){} }
  // a note of a challenge: on the soloist's own line
  function soloN(ins,m,v,d){ init(); if(!ctx||!S.on) return; const t=ctx.currentTime+.012; try{ if(SMP[ins]) hit(SMP[ins],t,m,v,solo); else if(LIVE.has(ins)) voiceLive(ins,t,m,d||.6,v,solo); else drum(ins,t,m,d||.25,v,solo); }catch(e){} }
  // silence for the ears: the music fades out, waits, and later goes on from the very same bar
  function hush(on,q){ if(!ctx||!mbus) return; const t=ctx.currentTime; clearTimeout(S.hT); const ramp=(v,d)=>{ mbus.gain.cancelScheduledValues(t); mbus.gain.setValueAtTime(mbus.gain.value,t); mbus.gain.linearRampToValueAtTime(v,t+d); };
    if(on){ if(!S.hush) S.hush=t; ramp(0,q||.45); } else if(S.hush){ S.start+=t-S.hush; S.hush=0; ramp(S.on?MV*(S.song&&S.song.gain||1):0,q||1.6); } }
  // the same, for a few seconds: every new note asks for a little more silence
  function hushFor(sec){ hush(1); if(!ctx) return; clearTimeout(S.hT); S.hT=setTimeout(()=>hush(0),sec*1000); }
  // the mother's lullaby: five notes and the order in which they sing
  const LUL={notes:[72,74,76,79,81],seq:[2,3,4,3,2,1]};
  // the music steps back while a little game needs the ears
  function musicVol(k){ if(!ctx||!mbus) return; const t=ctx.currentTime; mbus.gain.cancelScheduledValues(t); mbus.gain.setValueAtTime(mbus.gain.value,t); mbus.gain.linearRampToValueAtTime(S.on?MV*(S.song&&S.song.gain||1)*k:0,t+.4); }
  return {degree:(d,o)=>nt(d,o),clock:()=>ctx&&S.song&&ctx.currentTime>=S.start?ctx.currentTime-S.start:-1,freeze:on=>hush(on,.05),init,resume,playSong,groove,jingle,sfx,blip,toggle,_offline,note,solo:soloN,hush,hushFor,LUL,musicVol,get hushed(){ return !!S.hush; },get on(){ return S.on; },get current(){ return S.song&&S.song.id; },get key(){ return S.key; }};
})();
if(typeof window!=='undefined') window.__A=AUDIO;
