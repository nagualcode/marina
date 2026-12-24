// ===== Marina — the songbook: one piece per place, each in its own style, all played on the same warm instruments =====
// Pieces are written here as chords and melodies (note names with lengths in beats) and turned into a list of timed notes.
// A small jazz group plays most of them (felt piano in close block chords, a dry alto, vibraphone, plucked bass, brushes),
// often in meters that limp sweetly: five, seven, nine as two-two-two-three. Every tune here is original.
// Chapter 1: a waltz with two extra steps for the village (5/4), a forest in seven, a calypso with sweet chords for the beach,
// a mine that paces three-three-two-two, a hill in nine over the clouds, the festival, and the lullaby that ties it all.
// Chapter 2 (the dream): a block party for one at the crash site, soul and a drum machine at the market, harpsichord and flute in seven
// among the giants, a desert in ten, French house in the pyramid, and the lullaby again, flying home.
const SONGBOOK=(()=>{
  const NN={C:0,D:2,E:4,F:5,G:7,A:9,B:11};
  const midi=s=>{ const m=/^([A-G])(#|b)?(-?\d)$/.exec(s); if(!m) throw new Error('note '+s); return 12*(+m[3]+1)+NN[m[1]]+(m[2]==='#'?1:m[2]==='b'?-1:0); };
  const QUAL={'':[0,4,7],m:[0,3,7],'7':[0,4,7,10],maj7:[0,4,7,11],m7:[0,3,7,10],'6':[0,4,7,9],m6:[0,3,7,9],'9':[0,4,7,10,14],maj9:[0,4,7,11,14],m9:[0,3,7,10,14],m11:[0,3,7,10,14,17],
    sus4:[0,5,7],'7sus4':[0,5,7,10],sus2:[0,2,7],add9:[0,4,7,14],dim:[0,3,6],m7b5:[0,3,6,10],'69':[0,4,7,9,14],'13':[0,4,10,14,21],'maj7#11':[0,4,7,11,18],'maj9#11':[0,4,7,11,14,18],mmaj7:[0,3,7,11],'7#9':[0,4,7,10,15],'7b9':[0,4,7,10,13],'5':[0,7]};
  const pc=s=>{ const m=/^([A-G])(#|b)?/.exec(s); return (NN[m[1]]+(m[2]==='#'?1:m[2]==='b'?-1:0)+12)%12; };
  const chord=s=>{ const [main,sl]=s.split('/'), m=/^([A-G](?:#|b)?)(.*)$/.exec(main), q=QUAL[m[2]]; if(!q) throw new Error('chord '+s); const root=pc(m[1]); return {root,iv:q,bass:sl?pc(sl):root}; };
  // the notes of a chord gathered close around a centre (no doublings), at most n of them
  const voice=(sym,center,n)=>{ const c=chord(sym), out=[]; for(const iv of c.iv){ let m=c.root+iv; while(m<center-7) m+=12; while(m>center+6) m-=12; if(!out.includes(m)) out.push(m); } out.sort((a,b)=>a-b); return out.slice(0,n||6); };
  // ---------- an accompanist with ears: chords are written as symbols and voiced only when the whole piece is known ----------
  // a voicing leaves the root to the bass, never sits a semitone under the tune (there the sour note gives way to a sixth or a ninth),
  // keeps its own notes at least a tone apart, and moves as little as it can from the chord before
  const rub=(hi,lo)=>hi>lo&&(hi-lo)%12===1;
  function voicing(sym,center,n,tune,others,prev,busy){ const c=chord(sym), iv=c.iv.map(i=>i%12), has=i=>iv.includes(i), sour=pc=>tune.some(m=>(m-pc+120)%12===1), base=iv.length>3?iv.filter(i=>i!==0):iv.slice();
    const more=has(4)&&!has(10)?[9,2,7,0]:has(10)&&has(4)?(has(1)?[7,1,0]:has(3)?[7,0]:[7,2,9,0]):has(3)&&has(6)&&!has(7)?[6,10,0]:has(3)?[7,2,10,0]:[2,7,9,0];
    let pcs=[...new Set(base)].filter(i=>!sour((c.root+i)%12)); const want=Math.min(n,Math.max(3,base.length)); for(const i of more){ if(pcs.length>=want) break; if(!pcs.includes(i)&&!sour((c.root+i)%12)) pcs.push(i); }
    if(pcs.length>n){ for(const i of [7,2,0,9]){ if(pcs.length<=n) break; if(pcs.includes(i)) pcs=pcs.filter(x=>x!==i); } pcs=pcs.slice(0,n); }
    // a note may also stay out, if it only brings a rub: the fifth goes first, the third almost never
    const K=pcs.length, th=has(4)?4:has(3)?3:5, out=i=>K<4?99:i===th?11:i===10||i===11?6:i===7?2.5:3.5, opts=pcs.map(i=>{ const pc=(c.root+i)%12, o=[]; for(let m=center-9;m<=center+8;m++) if(m%12===pc) o.push(m); return o; });
    let best=null, bs=1e9; const go=(k,cur,q0)=>{ if(k===K){ const v=cur.slice().sort((a,b)=>a-b), L=v.length; let q=q0+(v[L-1]-v[0]>14?4:0)+(v[L-1]-v[0]<6?2:0)+Math.abs(v.reduce((a,b)=>a+b,0)/L-center)*.5; for(let i=1;i<L;i++){ const g=v[i]-v[i-1]; if(g===1) q+=9; if(g===2&&v[i]<55) q+=2; if(v[i]<53&&g<4) q+=1.5; } for(let i=0;i<L;i++) for(let j=0;j<i;j++) if(v[i]-v[j]===13) q+=7;
          for(const m of tune) for(const x of v){ if(rub(m,x)) q+=14; else if(x-m===1||x-m===2) q+=9; else if(x>m) q+=1.5; else if(m-x===2) q+=1; } for(const m of others) for(const x of v) if(rub(m,x)||rub(x,m)) q+=6; if(busy) for(const m of busy) for(const x of v) if(rub(m,x)||x-m===1) q+=4;
          if(prev) for(const x of v) q+=Math.min(...prev.map(y=>Math.abs(y-x)))*.45; if(q<bs){ bs=q; best=v; } return; } for(const m of opts[k]) go(k+1,cur.concat(m),q0); if(cur.length+K-k-1>=3) go(k+1,cur,q0+out(pcs[k])); };
    go(0,[],0); return best||voice(sym,center,n); }
  // the notes for a broken chord: five-note colours, with no semitone anywhere, so that they may ring into each other
  const BK={}, broken=(sym,center)=>{ const key=sym+center; if(BK[key]) return BK[key]; const c=chord(sym), iv=c.iv.map(i=>i%12), has=i=>iv.includes(i), P=has(4)&&!has(10)?(has(6)?[4,6,9,2]:[4,7,9,2]):has(4)?(has(1)?[4,7,10,1]:has(3)?[4,7,10,0]:[10,2,4,7]):has(3)&&has(6)&&!has(7)?[3,6,10,0]:has(3)&&has(11)?[3,7,11,5]:has(3)&&has(9)?[3,7,9,5]:has(3)?[3,7,10,5]:[5,7,10,2];
    return (BK[key]=P.map(i=>{ let m=c.root+i; while(m<center-6) m+=12; while(m>center+5) m-=12; return m; }).sort((a,b)=>a-b)); };
  const low=(sym,oct)=>{ const c=chord(sym); let m=12*(oct+1)+c.bass; return m; };
  const mel=str=>{ const out=[]; let u=0; for(const tk of str.trim().split(/\s+/)){ if(tk==='|') continue; const [n,d]=tk.split(':'), dur=+(d||1); if(n!=='r') out.push([u,midi(n),dur]); u+=dur; } return {notes:out,len:u}; };

  const QUIET=new Set(['bass','fbass','sub','kick','kick2','snare','clap','hat','ohat','prato','shaker','conga','bongo','clave','cowbell','tom','drip','brush','swish','ride','rim','whisper','wood','tok','tone','sbass','boom','cow8','scratch','hit','agogo','surdo','tri','pand']);
  function compose(o,fn){ const B=o.meter||4, spb=60/o.bpm, ev=[], sw=o.swing||0, su=o.unit||.5; const TU=[], CS=[], BY=[]; let seed=o.seed||7; const R=()=>{ seed=(seed*16807)%2147483647; return seed/2147483647; };
    const tt=b=>{ const f=b/su, fi=Math.round(f); if(sw&&Math.abs(f-fi)<1e-4&&((fi%2)+2)%2===1) b+=sw*su; return b*spb; };
    const X={B,R,midi,voice,low,chord,
      put(b,ins,n,d,v,m){ ev.push({t:Math.max(0,tt(b)),ins,n,d:d*spb,v:Math.min(1.2,v*(o.human?(.9+R()*.2):1)),L:'base'}); if(m) TU.push([b,b+d,n]); else if(d>=.45&&n>54&&!QUIET.has(ins)) BY.push([b,b+d,n]); },
      // a chord: written now, voiced at the end, when the tune over it is known
      ch(b,ins,sym,center,d,v,n){ CS.push({b,ins,sym,center,d,v,n:n||4}); },
      // a melody laid from a bar: returns its length in beats (the alto sings an octave below the page, where it is sweet)
      mel(bar,str,ins,v,op){ op=op||{}; if(ins==='sax'&&op.tr==null){ op=Object.assign({},op,{tr:-12}); v*=1.22; } const M=mel(str); if(window.__chk&&Math.abs(M.len/B-Math.round(M.len/B))>1e-6) console.error('bar '+bar+' '+ins+' len '+M.len+' of '+B+' in '+o.title); if(window.__chk) str.split('|').forEach((q,i)=>{ const l=mel(q).len; if(Math.abs(l-B)>1e-6) console.error(o.title+': bar '+(bar+i)+' has '+l+' of '+B+': '+q); }); for(const [u,m,d] of M.notes){ const strong=Math.abs(u%1)<1e-6; X.put(bar*B+u,ins,m+(op.tr||0),d*(op.leg||.96),v*(strong?1:.86)*(op.fade?Math.max(.4,1-u/M.len*op.fade):1),1); if(op.harm) X.put(bar*B+u,ins,m+(op.tr||0)+op.harm,d*(op.leg||.96),v*.45); } return M.len; },
      pad(bar,sym,beats,v,center,ins,at){ X.ch(bar*B+(at||0),ins||'pad',sym,center||60,beats,v,4); },
      stab(b,sym,ins,v,center,d,n){ X.ch(b,ins,sym,center||64,d,v,n||4); },
      // a drum line: one character per step (x hit, X accent, o ghost, . rest)
      drum(bar,ins,pat,v,n,len){ const st=(len||B)/pat.length; for(let i=0;i<pat.length;i++){ const ch=pat[i]; if(ch==='.') continue; X.put(bar*B+i*st,ins,n||60,st,v*(ch==='X'?1.25:ch==='o'?.45:1)); } },
      arp(bar,sym,idx,step,ins,v,center,d,n,at){ const vs=n===0?broken(sym,center||64):voice(sym,center||64,n||5); idx.forEach((k,i)=>{ if(k==null||k<0) return; const m=vs[k%vs.length]+12*Math.floor(k/vs.length); X.put(bar*B+(at||0)+i*step,ins,m,d||step*1.6,v*(i%2?.85:1)); }); },
      tone(bar,hz,ramp){ ev.push({t:tt(bar*B)*1,ins:'tone',n:hz,d:ramp||.6,v:1,L:'base'}); }};
    fn(X);
    // the slow voices choose first, then the short ones, each hearing the tune and whoever is already sounding
    const NB=BY.length; BY.length=NB; const SV=[], last={}; CS.sort((a,b)=>(b.d>=1.9)-(a.d>=1.9)||a.b-b.b); for(const c of CS){ const e=c.b+c.d, lap=(x,k)=>Math.min(e,x[1])-Math.max(c.b,x[0])>=Math.min(k,c.d*.6), tn=[...new Set(TU.filter(x=>x[1]-x[0]>.6&&lap(x,.6)).map(x=>x[2]))], ot=[...new Set(SV.filter(x=>x[3]!==c.ins&&lap(x,.6)).map(x=>x[2]))], by=c.d>=1.4?[...new Set(BY.filter(x=>x[0]>=c.b-.01&&x[0]<e-.2).map(x=>x[2]))]:[], v=voicing(c.sym,c.center,c.n,tn,ot,last[c.ins],by); last[c.ins]=v; for(const m of v){ X.put(c.b,c.ins,m,c.d,c.v); if(c.d>=.9) SV.push([c.b,e,m,c.ins]); } }
    if(o.mix) for(const e of ev) if(o.mix[e.ins]) e.v*=o.mix[e.ins];
    ev.sort((a,b)=>a.t-b.t); return {events:ev,dur:o.bars*B*spb,spb,gain:o.gain||1,key:o.key,minor:!!o.minor,tone:o.tone||3200,air:o.air||6000,pump:o.pump||0,title:o.title,meter:B,_c:window.__chk?CS:0,_t:window.__chk?TU:0}; }

  const S={};
  // ---------- the group: how a jazz trio lays down a bar, whatever its length ----------
  const segs=(L,B)=>L.map(c=>Array.isArray(c)?c:[[c,B]]);
  const at=(L,u,B)=>{ const k=Math.floor(u/B+1e-6), list=segs(L,B)[k%L.length]; let q=u-k*B; for(const [c,l] of list){ if(q<l-1e-6) return c; q-=l; } return list[list.length-1][0]; };
  // a voicing without its root, gathered around a centre: what the left hand of the piano plays
  const HC={}, hand=(sym,center,n)=>HC[sym+center+n]||(HC[sym+center+n]=voicing(sym,center,n||4,[],[],null));
  const deep=sym=>{ const c=chord(sym); let m=24+c.bass; if(m<30) m+=12; return m; };
  // o.g: how the beats group (3+2...); o.hits: where the piano touches; o.walk: the bass walks; o.br: brushes
  function trio(X,bar,L,o){ o=Object.assign({g:[3,2],cv:.24,bv:.72,br:1,c:59,comp:'pno',len:.55},o); const B=X.B, SG=segs(L,B), starts=[]; let q0=0; for(const g of o.g){ starts.push(q0); q0+=g; }
    SG.forEach((list,k)=>{ const b0=(bar+k)*B; let u=0; list.forEach(([c,len],j)=>{ const nx=(list[j+1]||SG[(k+1)%SG.length][0])[0], r=deep(c), nr=deep(nx), ch=chord(c), fi=ch.iv.includes(7)?7:ch.iv.includes(6)?6:7, th=ch.iv[1];
        if(o.bass!==0){ if(o.walk){ const W=[0,th,fi,ch.iv[3]!=null&&ch.iv[3]<12?ch.iv[3]:fi]; for(let q=0;q<len-.01;q++){ const last=q>=len-1.01&&len>1; X.put(b0+u+q,'bass',last?nr+(nr>r?-1:1):r+(q===0?0:W[(q+(k&1))%4]||fi),.92,o.bv*(q===0?1:.8)); } }
          else { X.put(b0+u,'bass',r,Math.min(len,2.8)*.95,o.bv); if(len>=2.9) X.put(b0+u+len-1,'bass',nr+(nr>=r?-1:1),.85,o.bv*.62); else if(len>=1.9) X.put(b0+u+len-1,'bass',r+fi-(r+fi>43?12:0),.85,o.bv*.62); } }
        u+=len; });
      if(o.comp){ const H=o.hits||starts.flatMap((s,i)=>o.g[i]>=3?[[s+1,1],[s+2,.8]]:[[s+1,.9]]); for(const [q,v] of H){ X.ch(b0+q,o.comp,at([list],q,B),o.c,o.len,o.cv*v,4); } }
      if(o.pad) for(let u=0,j=0;j<list.length;u+=list[j][1],j++) X.pad(bar+k,list[j][0],list[j][1],o.pad,58,o.padIns||'pad',u);
      if(o.br) for(let q=0;q<B-.01;q++){ const st=starts.includes(q); X.put(b0+q,st?'swish':'brush',60,.3,(st?.9:.55)*o.br); if(o.ride!==0){ X.put(b0+q,'ride',60,.3,(st?.5:.36)*(o.ride||1)); if((q+k)%2) X.put(b0+q+.5,'ride',60,.3,.24*(o.ride||1)); } } }); }
  // a tune in locked hands: each note carries its chord right under it, and an octave below the tune again
  function block(X,bar,str,L,ins,v,o){ o=o||{}; const M=mel(str), B=X.B; for(const [u,m0,d] of M.notes){ const m=m0+(o.tr||0), c=chord(at(L,u,B)), iv=c.iv.map(i=>i%12), maj=iv.includes(4)&&!iv.includes(10), rootless=iv.length>3, pcs=(rootless?iv.filter(i=>i!==0):iv).concat(maj?[9,2]:iv.includes(1)||iv.includes(6)?[]:[7]).map(i=>(c.root+i)%12), N=[];
      for(let n=m-3;n>m-12&&N.length<3;n--) if(pcs.includes(((n%12)+12)%12)&&!rub(m,n)&&Math.abs(m-12-n)!==1&&(!N.length||N[N.length-1]-n>2)) N.push(n); X.put(bar*B+u,ins,m,d*.94,v,1); for(const n of N) X.put(bar*B+u,ins,n,d*.94,v*.5); if(o.oct!==0) X.put(bar*B+u,ins,m-12,d*.94,v*.42); } }

  // ======================================================================== Chapter 1 ========================================================================
  // ---- the lullaby the mother used to sing (title, the window, the chimes): a music box, then the whole group whispers it ----
  const LU1="E5:1 G5:1 A5:1 | G5:2 E5:1 | D5:2 E5:1 | C5:3", LU2="E5:1 G5:1 A5:1 | G5:2 E5:1 | D5:1 E5:1 G5:1 | D5:3",
    LUB="A5:1 C6:1 A5:1 | G5:2 E5:1 | F5:1 E5:1 D5:1 | E5:3 | A5:1 C6:1 D6:1 | C6:2 A5:1 | F5:1 E5:1 D5:1 | C5:3";
  S.title=()=>compose({gain:1.15,bpm:92,meter:3,bars:42,key:0,tone:5200,air:7600,title:'Canção da Caixinha',human:1,swing:.12,seed:11},X=>{
    const C1=['Cmaj9','Am9',[['Dm9',2],['G13',1]],'Cmaj9'], C2=['Cmaj9','Fmaj9',[['Em7',2],['A7b9',1]],[['Dm9',2],['G7sus4',1]]], CB=['Fmaj9','Em7',[['Dm9',2],['G13',1]],[['Cmaj9',2],['E7b9',1]],'Fmaj9','Am9',[['Dm9',2],['G7b9',1]],'C69'];
    const soft=(b,L,o)=>trio(X,b,L,Object.assign({g:[3],cv:.17,bv:.5,br:.55,ride:0,c:58,len:.9,pad:.26},o));
    for(const b of [0,1]) X.mel(b,"G6:.5 E6:.5 C6:2",'bell',.16); X.pad(0,'Cmaj9',6,.4,58);
    soft(2,C1,{br:0,bv:.36}); X.mel(2,LU1,'bell',.5,{tr:12}); X.mel(2,LU1,'kal',.24); soft(6,C2,{br:0,bv:.42}); X.mel(6,LU2,'bell',.5,{tr:12}); X.mel(6,LU2,'kal',.24);
    soft(10,CB); X.mel(10,LUB,'sax',.5); X.mel(10,"C6:3 | B5:3 | A5:2 B5:1 | G5:3 | C6:3 | E6:3 | D6:2 B5:1 | G5:3",'vibe',.2);
    soft(18,C1,{comp:0,pad:.32}); block(X,18,LU1,C1,'pno',.42,{tr:12}); soft(22,C2,{comp:0,pad:.32}); block(X,22,LU2,C2,'pno',.42,{tr:12}); X.mel(22,"B5:1.5 D6:1.5 | C6:3 | B5:1.5 G5:1.5 | A5:2 F5:1",'flute',.16);
    // the alto takes the air for a while
    soft(26,CB,{br:.7}); X.mel(26,"C6:1.5 A5:.5 E5:.5 G5:.5 | B5:2 G5:.5 E5:.5 | F5:.5 A5:.5 C6:.5 E6:.5 B5:1 | D6:1 B5:.5 G5:.5 G#5:1 | A5:.5 C6:.5 G5:.5 E5:.5 A5:1 | C6:1.5 B5:.5 E5:1 | F5:.5 A5:.5 E5:.5 D5:.5 Ab5:1 | G5:3",'sax',.46);
    soft(34,C1,{br:.4}); X.mel(34,LU1,'bell',.5,{tr:12}); X.mel(34,LU1,'sax',.3,{tr:-12}); soft(38,C2,{br:0}); X.mel(38,LU2,'bell',.42,{tr:12,fade:.4}); X.mel(38,LU2,'kal',.2); });

  // ---- Vila Ventania: a waltz with two extra steps (3+2), alto, felt piano and a small accordion ----
  const VA="D5:1 G5:1 B5:1 A5:1 G5:1 | E5:1 G5:1 C6:1 B5:2 | A5:1 G5:.5 F#5:.5 G5:1 A5:1 B5:1 | B5:1.5 C6:.5 B5:1 G#5:2 | A5:1 C6:1 E6:1 D6:1 C6:1 | B5:1 D6:1 G5:1 F#5:.5 G5:.5 E5:1 | C5:.5 E5:.5 G5:1 B5:1 A5:1 F#5:1 | G5:3 r:2",
    VB="E6:2 D6:1 C6:1 B5:1 | D6:2 B5:1 A5:1 F#5:1 | C6:1 B5:1 A5:1 G5:1 E5:1 | F#5:3 A5:2 | G5:1 Bb5:1 D6:1 C6:1 Bb5:1 | C6:1 G5:1 Eb5:1 G5:2 | E5:1 G5:1 C6:1 B5:1 A5:1 | A5:3 D5:2",
    VS="B5:.5 D6:.5 A5:.5 B5:.5 G5:1 r:.5 F#5:.5 G5:.5 A5:.5 | B5:.5 G5:.5 E5:.5 G5:.5 D6:1 C6:.5 B5:.5 G5:1 | C6:.5 B5:.5 A5:.5 G5:.5 E5:1 F#5:.5 A5:.5 B5:.5 E6:.5 | D6:1 C#6:.5 D6:.5 B5:1 G#5:.5 B5:.5 D6:.5 F6:.5 | E6:1 C6:.5 A5:.5 G5:1 F#5:.5 G#5:.5 A5:.5 C6:.5 | B5:1.5 A5:.5 G5:.5 F#5:.5 E5:.5 G5:.5 B5:1 | A5:.5 B5:.5 C6:.5 E6:.5 D6:1 C6:.5 A5:.5 F#5:.5 Eb5:.5 | D5:3 r:2",
    VC="D5:3 E5:2 | E5:3 G5:2 | C6:3 B5:2 | D6:3 G#5:2 | G5:3 F#5:2 | D5:3 G5:2 | E5:3 Eb5:2 | D5:3 r:2",
    CVA=['Gmaj9','Cmaj9',[['Am9',3],['D13',2]],[['Bm7',3],['E7b9',2]],[['Am9',3],['D13',2]],[['Gmaj9',3],['Em9',2]],[['Am9',3],['D7b9',2]],'G69'],
    CVB=['Cmaj9',[['Bm7',3],['Em9',2]],'Am9','D13','Ebmaj9','Abmaj7',[['Am9',3],['D13',2]],[['D7sus4',3],['D7b9',2]]];
  S.vila=()=>compose({gain:1.2,bpm:162,meter:5,bars:48,key:7,tone:5600,air:9000,title:'Valsa com Dois Passos a Mais',human:1,swing:.2,seed:21},X=>{
    trio(X,0,['Gmaj9','Cmaj9',[['Am9',3],['D13',2]],'G69'],{cv:.26}); X.mel(2,"D6:1 B5:1 G5:1 A5:2 | B5:3 r:2",'vibe',.3);
    trio(X,4,CVA); X.mel(4,VA,'sax',.56); X.mel(4,VC,'reed',.34,{tr:-12});
    trio(X,12,CVA,{comp:0,pad:.2}); block(X,12,VA,CVA,'pno',.36); X.mel(12,VC,'flute',.2,{tr:12});
    trio(X,20,CVB); X.mel(20,VB,'vibe',.5); X.mel(20,VB,'sax',.22,{tr:-12});
    trio(X,28,CVA,{walk:1,cv:.17}); X.mel(28,VS,'pno',.37); X.mel(28,VS,'pno',.13,{tr:-12});
    trio(X,36,CVA); X.mel(36,VA,'sax',.54); X.mel(36,VA,'reed',.2); X.mel(36,VC,'vibe',.16,{tr:12}); trio(X,44,['Gmaj9','Cmaj9',[['Am9',3],['D13',2]],'G69'],{cv:.22}); X.mel(46,"D6:1 B5:1 G5:1 A5:2 | G5:3 r:2",'vibe',.26); });
  // the same tune on the evening of the festival: everybody claps the threes and the twos, and the last verse goes up a tone
  S.festa=()=>compose({gain:1.3,bpm:184,meter:5,bars:36,key:7,tone:6800,air:11000,title:'Festa na Vila',human:1,swing:.18,seed:22},X=>{
    const up=L=>L.map(c=>{ const f=q=>q.replace(/^([A-G](?:#|b)?)/,m=>({G:'A',C:'D',A:'B',D:'E',B:'C#',E:'F#',Eb:'F',Ab:'Bb'}[m]||m)); return Array.isArray(c)?c.map(([q,l])=>[f(q),l]):f(c); });
    const clap=(b,n,k)=>{ for(let q=0;q<n;q++){ X.put((b+q)*5+1,'clap',60,.3,.24*k); X.put((b+q)*5+2,'clap',60,.3,.2*k); X.put((b+q)*5+4,'clap',60,.3,.26*k); X.drum(b+q,'shaker','xoxoxoxoxo',.34*k); X.put((b+q)*5,'kick',0,.2,.5*k); X.put((b+q)*5+3,'kick',0,.2,.4*k); } };
    trio(X,0,['Gmaj9','Cmaj9',[['Am9',3],['D13',2]],'G69'],{cv:.3}); clap(0,4,.8); X.mel(0,"D6:1 B5:1 G5:1 A5:2 | B5:3 r:2 | D6:1 B5:1 G5:1 A5:2 | B5:3 r:2",'bell',.2);
    trio(X,4,CVA,{cv:.28}); clap(4,8,1); X.mel(4,VA,'reed',.38); X.mel(4,VA,'sax',.4); trio(X,12,CVB,{cv:.28}); clap(12,8,.9); X.mel(12,VB,'flute',.36); X.mel(12,VB,'vibe',.3);
    trio(X,20,CVA,{walk:1,comp:0}); clap(20,8,1); block(X,20,VA,CVA,'pno',.46); X.mel(20,VC,'brass',.2);
    trio(X,28,up(CVA),{cv:.3}); clap(28,8,1.1); X.mel(28,VA,'sax',.62,{tr:-10}); X.mel(28,VA,'reed',.3,{tr:2}); X.mel(28,VA,'bell',.16,{tr:14}); });

  // ---- Bosque dos Sussurros: seven slow beats (4+3), a celesta going round in the dark, the alto low, a flute far away ----
  S.bosque=()=>compose({gain:1.75,bpm:92,meter:7,bars:28,key:2,minor:1,tone:3300,air:5600,title:'Bosque dos Sussurros',human:1,seed:31},X=>{
    const CA=['Dm11','G13','Bbmaj7#11','A7sus4','Dm9','Cmaj9','Gm9',[['Em7b5',4],['A7b9',3]]], CB=['Fmaj9','Ebmaj7#11','Dm9','Bm7b5','Bbmaj9','Am7','Gm9',[['A7sus4',4],['A7b9',3]]];
    const M1="A5:2 C6:1 B5:1 A5:3 | G5:2 A5:1 B5:1 E5:3 | F5:2 A5:1 E6:1 D6:3 | Bb5:1 A5:1 G5:1 E5:1 A5:3 | D6:2 C6:1 A5:1 F5:3 | E5:1 G5:1 B5:1 D6:1 B5:3 | Bb5:2 A5:1 F5:1 D5:3 | E5:1 G5:1 Bb5:1 A5:1 C#5:3",
      M2="C6:2 E6:1 D6:1 C6:3 | Bb5:2 D6:1 A5:1 G5:3 | F5:1 A5:1 C6:1 E6:1 D6:3 | D6:1 B5:1 A5:1 F5:1 A5:3 | D6:2 F6:1 E6:1 C6:3 | E6:1 C6:1 G5:1 A5:1 E5:3 | F5:2 A5:1 Bb5:1 D6:3 | D6:1 C6:1 Bb5:1 G5:1 C#6:3";
    const bed=(bar,L,o)=>{ o=o||{}; trio(X,bar,L,{g:[4,3],cv:.13,bv:.6,br:.4,ride:0,comp:'vibe',c:64,len:2.6,pad:.4,hits:[[1.5,1],[5,.8]]}); L.forEach((c,k)=>{ const b=bar+k, c0=Array.isArray(c)?c[0][0]:c; X.arp(b,c0,[0,2,4,null,3,1,2,null,4,3,2,null,1,3],.5,'bell',.085*(o.cel==null?1:o.cel),77,1.4,0); X.put(b*7,'tom',38,.5,.2); X.put(b*7+4,'tom',38,.5,.14); if(k%4===0) X.put(b*7,'whisper',60,9,.5); }); };
    bed(0,CA.slice(0,4)); X.mel(1,"r:3 A4:1 B4:1 G4:2",'flute',.24); for(const q of [0,.25,.5]) X.put(3*7+5+q,'wood',81,.2,.18);
    bed(4,CA); X.mel(4,M1,'sax',.46,{tr:-12}); X.mel(6,"r:4 D6:1 C6:2",'flute',.16); X.mel(10,"r:4 F5:1 E5:2",'flute',.16);
    bed(12,CB,{cel:.8}); X.mel(12,M2,'flute',.42); X.mel(12,M2,'vibe',.16,{tr:-12}); for(const b of [15,19]) for(const q of [0,.25,.5]) X.put(b*7+5.5+q,'wood',81,.2,.17);
    bed(20,CA); X.mel(20,M1,'vibe',.34); X.mel(20,"F5:4 E5:3 | D5:4 B4:3 | D5:4 E5:3 | D5:4 E5:3 | F5:4 A5:3 | G5:4 E5:3 | F5:4 Bb4:3 | Bb4:4 E5:3",'sax',.24,{tr:-12}); X.mel(20,M1,'bell',.1,{tr:12}); });

  // ---- Praia dos Búzios: calypso with sweet chords, steel pans and marimba, shakers, congas and the clave ----
  S.praia=()=>compose({gain:0.98,bpm:118,meter:4,bars:52,key:5,tone:7800,air:12000,title:'Calipso dos Búzios',seed:41,human:1},X=>{
    const CA=['Fmaj9','Bbmaj9',[['Gm9',2],['C13',2]],'F69','Fmaj9','Bbmaj9',[['Gm9',2],['C7b9',2]],'F69'], CB=['Bbmaj9',[['Fmaj9',2],['D7b9',2]],[['Gm9',2],['C13',2]],[['Fmaj9',2],['F13',2]],'Bbmaj9',[['Am7',2],['D7b9',2]],'G13',[['Gm9',2],['C7sus4',2]]], CD=['Abmaj9','Dbmaj9',[['Bbm9',2],['Eb13',2]],'Abmaj9','Fmaj9','Bbmaj9',[['Gm9',2],['C7b9',2]],'F69'];
    const A1="F5:.5 A5:.5 C6:.75 A5:.25 C6:.5 D6:1 C6:.5 | Bb5:.5 D6:.5 F6:.75 D6:.25 C6:1.5 r:.5 | Bb5:.5 A5:.5 G5:.75 A5:.25 Bb5:.5 C6:1 E5:.5 | F5:3 r:1",
      A2="F5:.5 A5:.5 C6:.75 A5:.25 C6:.5 D6:1 C6:.5 | Bb5:.5 D6:.5 F6:.75 D6:.25 C6:1 A5:1 | G5:.5 A5:.5 Bb5:.5 G5:.5 E5:.75 G5:.25 C6:1 | F5:3 r:1",
      Bm="D6:.75 C6:.25 Bb5:.5 D6:.5 C6:1 A5:1 | C6:.75 A5:.25 F5:.5 A5:.5 C6:2 | Bb5:.5 C6:.5 D6:.5 E6:.5 F6:1 E6:.5 D6:.5 | C6:3 r:1 | D6:.75 C6:.25 Bb5:.5 D6:.5 C6:1 A5:1 | C6:.75 A5:.25 G5:.5 E5:.5 A5:2 | B5:.5 G5:.5 D5:.5 F5:.5 B5:1 G5:1 | A5:.5 Bb5:.5 D6:.5 C6:.5 G5:2",
      SO="C6:.5 Eb6:.5 G5:.75 Ab5:.25 Bb5:.5 C6:.5 Eb6:1 | F6:.5 Eb6:.5 C6:.75 Ab5:.25 F5:.5 Ab5:1 r:.5 | Db6:.5 C6:.5 Bb5:.5 Ab5:.5 G5:.5 F5:.5 G5:1 | C6:1.5 Bb5:.5 G5:1 r:1 | r:.5 C6:.5 A5:.5 C6:.5 E6:1 D6:1 | F6:.5 D6:.5 Bb5:.5 A5:.5 G5:.5 F5:.5 D5:1 | G5:.5 Bb5:.5 D6:.5 F6:.5 E6:.5 Db6:.5 Bb5:.5 G5:.5 | A5:3 r:1";
    const band=(bar,L)=>segs(L,4).forEach((list,k)=>{ const b=bar+k, B=4, one=list.length===1; list.forEach(([c,len],j)=>{ const r=low(c,2), nx=low((list[j+1]||segs(L,4)[(k+1)%L.length][0])[0],2); if(one){ X.put(b*B,'fbass',r,1.2,.7); X.put(b*B+1.5,'fbass',r+7,.4,.55); X.put(b*B+2,'fbass',r,1,.62); X.put(b*B+3,'fbass',r+7,.4,.5); X.put(b*B+3.5,'fbass',nx-1,.4,.5); } else { X.put(b*B+j*2,'fbass',r,1.1,.68); X.put(b*B+j*2+1.5,'fbass',j?nx-1:r+7,.4,.52); } });
      for(const q of [.5,1.5,2.5,3.5]) X.ch(b*B+q,'rub',at(L,k*4+q,4),67,.3,q===1.5||q===3.5?.3:.24,3); X.drum(b,'shaker','xoxXxoxXxoxXxoxX',.6); X.drum(b,'kick','x.......x.......',.55); X.drum(b,'conga','..o...x...o...xx',.72,60); X.drum(b,'bongo','..x.......x..x..',.46,67); X.drum(b,'clave',(b%2)?'....x...x.......':'x.....x.....x...',.62,84); });
    band(0,['Fmaj9','Bbmaj9',[['Gm9',2],['C13',2]],'F69']); X.mel(2,"C6:.5 A5:.5 F5:.5 A5:.5 C6:2 | A5:1.5 G5:.5 F5:2",'vibe',.34);
    band(4,CA); X.mel(4,A1,'pan',.5); X.mel(8,A2,'pan',.5); band(12,CA); block(X,12,A1,CA,'pan',.4,{oct:0}); block(X,16,A2,CA.slice(4),'pan',.4,{oct:0}); X.mel(12,"E5:4 | F5:4 | F5:2 E5:2 | D5:4 | E5:4 | D5:4 | F5:2 Db5:2 | C5:4",'sax',.26);
    band(20,CB); X.mel(20,Bm,'sax',.5); X.mel(20,Bm,'rub',.18,{tr:12}); band(28,CD); X.mel(28,SO,'pan',.5); for(const [q,c] of [[0,'Abmaj9'],[1,'Dbmaj9'],[3,'Abmaj9'],[4,'Fmaj9'],[5,'Bbmaj9'],[7,'F69']]) X.pad(28+q,c,4,.22,60,'pad');
    band(36,CA); X.mel(36,A1,'pan',.48); X.mel(40,A2,'pan',.48); X.mel(36,"A5:2 G5:2 | F5:2 D5:2 | F5:2 E5:2 | C5:4 | A5:2 C6:2 | D6:2 A5:2 | Bb5:2 E6:2 | C6:4",'vibe',.24);
    band(44,CA); X.mel(44,A1,'pan',.44,{fade:.3}); X.mel(48,A2,'sax',.36,{fade:.4}); X.mel(48,A2,'pan',.3,{fade:.5}); });

  // ---- Túnel da Velha Mina: a bass that paces three-three-two-two, a heartbeat, drops of water, the alto growling low ----
  S.tunel=()=>compose({gain:1.35,bpm:124,meter:5,bars:36,key:4,minor:1,tone:2700,air:5000,title:'Túnel da Velha Mina',seed:51,human:1},X=>{
    const P1=['E2',null,'E2','F2',null,'E2','G2',null,'F2',null], P2=['E2',null,'E2','F2',null,'B1','C2',null,'D#2',null];
    const T="E4:1.5 F4:1.5 G4:1 F4:1 | E4:5 | B4:1.5 C5:1.5 Bb4:1 G4:1 | B4:5 | E5:1.5 D5:1.5 C5:1 B4:1 | Bb4:3 G4:2 | F4:1.5 G4:1.5 F4:1 D#4:1 | E4:5", V="E5:5 | F5:5 | G5:3 F5:2 | E5:5 | C5:3 D5:2 | B4:5 | C5:3 A4:2 | B4:5";
    for(let b=0;b<36;b++){ const p=b%4===3?P2:P1, big=b>=20&&b<28; p.forEach((n,i)=>{ if(!n) return; X.put(b*5+i*.5,'bass',midi(n),.7,i?.62:.8); X.put(b*5+i*.5,'fbass',midi(n),.3,.24); }); X.put(b*5,'kick',0,.2,.55); X.put(b*5+.5,'kick',0,.2,.3); X.put(b*5+3,'tom',40,.5,.24); if(b%2) X.put(b*5+4,'tom',43,.5,.2); X.put(b*5+1.5,'rim',60,.2,.18); X.put(b*5+3,'brush',60,.2,.4); X.put(b*5+4,'brush',60,.2,.5);
      if(b%4===0){ for(const m of big?[48,55,59,66]:[40,47,53,65]) X.put(b*5,'str',m,19,.42); X.put(b*5,'pad',big?60:52,19,.32); X.put(b*5,'swish',60,1,.8); }
      for(let k=0;k<3;k++) if(X.R()<.5){ const q=Math.floor(X.R()*10)*.5; X.put(b*5+q,'drip',[76,79,81,83,84,86,88][Math.floor(X.R()*7)],.3,.3+X.R()*.18); }
      if(b%8===3){ X.put(b*5+3,'vibe',82,2,.2); X.put(b*5+3.02,'vibe',89,2,.14); } if(big) X.drum(b,'hat','x.xx.xx.xx',.1+(b-20)*.03); if(b===27) X.drum(b,'tom','......xxxx',.4,43); }
    X.mel(4,T,'sax',.56,{tr:0}); X.mel(12,T,'reed',.26); X.mel(12,"r:3 B4:1 A#4:1 | B4:5 | r:3 F5:1 E5:1 | D#5:5 | r:3 G5:1 F#5:1 | F5:5 | r:3 C5:1 B4:1 | G4:5",'vibe',.24); X.mel(20,V,'vox',.3); X.mel(20,T,'sax',.5,{tr:0}); X.mel(28,T,'sax',.52,{fade:.3,tr:0}); });

  // ---- Colina dos Ventos: nine over the clouds (two-two-two-three), a turning piano, the alto and bells in the wind ----
  S.colina=()=>compose({gain:0.95,bpm:138,meter:4.5,bars:52,key:3,tone:5400,air:9000,title:'Colina dos Ventos',seed:61,human:1},X=>{
    const CA=['Ebmaj9','Cm9','Abmaj9','Bb13','Ebmaj9','Cm9',[['Fm9',3],['Bb13',1.5]],'Eb69'], CB=['Gbmaj9','Dbmaj9','Bmaj7','Bb7sus4','Abmaj9',[['Gm7',3],['C7b9',1.5]],[['Fm9',3],['Bb13',1.5]],'Ebmaj9'];
    const MA="G5:1 Bb5:1 C6:1 Bb5:1.5 | G5:1 F5:1 Eb5:1 F5:1.5 | Eb5:1 G5:1 Bb5:1 C6:1.5 | Bb5:3 F5:1.5 | G5:1 Bb5:1 D6:1 Eb6:1.5 | D6:1 C6:1 Bb5:1 G5:1.5 | Ab5:1 C6:1 Bb5:1 G5:.5 F5:1 | Eb5:4.5",
      MB="F5:1 Bb5:1 Db6:1 Ab5:1.5 | F5:1 Ab5:1 C6:1 Eb6:1.5 | Eb6:1 Db6:1 Bb5:1 Gb5:1.5 | F5:3 Ab5:1.5 | G5:1 C6:1 Eb6:1 Bb5:1.5 | D6:1 Bb5:1 G5:1 E5:1.5 | Ab5:1 Eb6:1 C6:1 D6:1.5 | Bb5:3 G5:1.5",
      SO="Bb5:.5 G5:.5 D6:.5 C6:.5 Bb5:.5 F5:.5 G5:.5 Bb5:1 | C6:.5 D6:.5 Eb6:.5 C6:.5 G5:.5 Bb5:.5 F5:1.5 | G5:.5 Bb5:.5 Eb6:1 D6:.5 C6:.5 Bb5:1.5 | C6:.5 D6:.5 F6:.5 D6:.5 Bb5:.5 G5:.5 Ab5:1.5 | G5:1 D6:.5 Bb5:.5 F6:1 Eb6:1.5 | D6:.5 Eb6:.5 C6:.5 Bb5:.5 G5:.5 Eb5:.5 F5:1.5 | Ab5:.5 C6:.5 Eb6:.5 G6:.5 F6:.5 D6:.5 Bb5:.5 G5:.5 D6:.5 | Bb5:4.5";
    const bed=(bar,L,o)=>{ o=o||{}; segs(L,4.5).forEach((list,k)=>{ const b=bar+k; let u=0; list.forEach(([c,len])=>{ X.pad(b,c,len,.36,58,'pad',u); if(o.str) X.pad(b,c,len,.24,67,'str',u); X.put(b*4.5+u,'bass',deep(c),Math.min(len,2.8),.62); u+=len; }); if(list.length===1) X.put(b*4.5+3,'bass',deep(list[0][0])+7,1.2,.44);
        [0,2,3,4,3,2,1,3,4].forEach((i,q)=>{ const vs=broken(at(L,k*4.5+q*.5,4.5),70), m=vs[i%vs.length]+12*Math.floor(i/vs.length); X.put(b*4.5+q*.5,'pno',m,.9,(q===0||q===2||q===4||q===6?.3:.2)*(o.p||1)); });
        for(const q of [0,1,2,3]) X.put(b*4.5+q,q?'brush':'swish',60,.3,(q===3?.7:.45)*(o.br==null?1:o.br)); X.put(b*4.5+4,'brush',60,.2,.3); X.put(b*4.5,'kick',0,.2,.3); for(let j=0;j<2;j++) if(X.R()<.6) { const q=Math.floor(X.R()*9)*.5; X.put(b*4.5+q,'bell',broken(at(L,k*4.5+q,4.5),94)[Math.floor(X.R()*4)],2,.05+X.R()*.05); } }); };
    bed(0,['Ebmaj9','Cm9','Abmaj9','Bb13'],{br:.5}); bed(4,CA); X.mel(4,MA,'vibe',.5); X.mel(4,MA,'kal',.16,{tr:-12}); bed(12,CB,{str:1}); X.mel(12,MB,'sax',.5); X.mel(12,MB,'bell',.12,{tr:12});
    bed(20,CA); block(X,20,MA,CA,'pno',.34); X.mel(20,"D5:3 C5:1.5 | C5:3 Bb4:1.5 | C5:3 Eb5:1.5 | D5:3 G5:1.5 | F5:3 G5:1.5 | C5:3 Bb4:1.5 | C5:3 D5:1.5 | G4:4.5",'flute',.24);
    bed(28,CA,{p:.7}); X.mel(28,SO,'sax',.46); bed(36,CB,{str:1}); X.mel(36,MB,'vibe',.46); X.mel(36,MB,'flute',.24); bed(44,CA,{str:1}); X.mel(44,MA,'sax',.44,{fade:.3}); X.mel(44,MA,'vibe',.26,{tr:12,fade:.4}); });

  // ======================================================================== Chapter 2 ========================================================================
  // ---- Cratera do Pouso: a slow block party for one: a big round kick, an electric piano that sways, a synth that almost remembers the lullaby ----
  const boom=(X,b,o)=>{ o=Object.assign({k:1,p:'X..x......x..x..',h:1},o); X.drum(b,'boom',o.p,.7*o.k); X.drum(b,'kick2',o.p,.4*o.k); X.drum(b,'snare','....X.......X..o',.52*o.k); X.drum(b,'clap','....x.......x...',.4*o.k); if(o.h) X.drum(b,'hat',b%2?'x.xxx.x.x.xxx.xo':'x.x.x.xxx.x.x.x.',.24*o.k*o.h); if(o.cow) X.drum(b,'cow8','x..x..x...x.x...',.3*o.k*o.cow); };
  S.cratera=()=>compose({gain:1.3,bpm:90,meter:4,bars:44,key:9,tone:6400,air:10500,title:'Pouso Forçado',seed:71,swing:.2,unit:.25,human:1,mix:{vox:1.5}},X=>{
    const CH=['Amaj9','F#m11','Dmaj9','E7sus4','Amaj9','C#m9',[['Bm9',2],['E13',2]],'E7sus4'], CB=['Dmaj9','C#m9','Bm9',[['E13',2],['E7b9',2]]];
    const L1="C#5:1 E5:.75 F#5:.25 E5:2 | r:.5 C#5:.5 B4:.5 A4:.5 E5:2 | F#5:.75 A5:.25 G#5:.5 F#5:.5 C#6:1.5 B5:.5 | B5:1 A5:.5 F#5:.5 E5:2 | C#5:1 E5:.75 F#5:.25 E5:1 G#5:1 | B5:.75 G#5:.25 E5:.5 G#5:.5 D#6:2 | C#6:.5 B5:.5 A5:.5 F#5:.5 G#5:1 C#5:1 | E5:3 r:1",
      L2="E5:4 | C#5:2 A4:2 | A4:4 | B4:2 D5:2 | G#5:4 | G#5:2 E5:2 | D5:2 G#4:2 | A4:4", TK="r:2 E5:.5 E5:.25 F#5:.75 E5:.5 | r:4 | r:2 C#5:.5 C#5:.25 E5:.75 A4:.5 | r:4";
    const bed=(bar,L,o)=>{ o=Object.assign({v:.24},o); segs(L,4).forEach((list,k)=>{ const b=bar+k, c=q=>at([list],q,4), r=low(c(0),1)+(low(c(0),1)<28?12:0); for(const [q,d,v] of [[0,1.4,1],[1.75,.5,.8],[2.5,1.2,.9]]) X.ch(b*4+q,'ep',c(q),62,d,o.v*v,4); X.pad(b,list[0][0],4,.2,57); for(const [q,iv,d,v] of [[0,0,.9,1],[1.25,0,.2,.6],[1.5,12,.3,.6],[2.5,list.length>1?low(c(2),1)-low(c(0),1):7,.8,.84],[3.5,10,.3,.5]]) X.put(b*4+q,'sbass',r+iv,d,.7*v); }); };
    // the engine coughs, a record starts by itself
    X.tone(0,900,.1); X.tone(2,6400,5); bed(0,CH.slice(0,4),{v:.26}); X.put(6,'scratch',62,.3,.4); X.put(14,'scratch',60,.3,.44); X.put(15,'scratch',64,.2,.4); X.put(15.5,'scratch',64,.2,.44); X.mel(0,"C#6:1.5 B5:.5 A5:2 | r:4 | A5:1.5 F#5:.5 E5:2 | r:4",'vibe',.24);
    bed(4,CH); for(let k=4;k<12;k++) boom(X,k); X.mel(4,L1,'lead',.42); X.mel(4,TK,'vox',.36); X.mel(8,TK,'vox',.3);
    bed(12,CH); for(let k=12;k<20;k++) boom(X,k,{cow:k>=16?.8:0}); X.mel(12,L1,'sax',.5,{tr:-12}); X.mel(12,L2,'vibe',.2); for(const q of [15.5,19.5]) { X.put(q*4,'scratch',60,.3,.44); X.put(q*4+.75,'scratch',64,.2,.44); X.put(q*4+1.25,'scratch',62,.3,.44); }
    bed(20,CB); bed(24,CB); for(let k=20;k<28;k++) boom(X,k,{p:'X.....x...x.....',h:.7}); X.mel(20,"F#5:1.5 E5:.5 C#6:1 A5:1 | B5:1.5 G#5:.5 E5:2 | D5:.5 F#5:.5 A5:.5 C#6:.5 B5:1 F#5:1 | G#5:2 F5:1 G#5:1",'vox',.44); X.mel(24,"F#5:1.5 E5:.5 C#6:1 A5:1 | B5:1.5 G#5:.5 E5:2 | D5:.5 F#5:.5 A5:.5 C#6:.5 B5:1 F#5:1 | G#5:2 F5:1 G#5:1",'lead',.36); X.mel(20,"A4:4 | G#4:4 | A4:4 | B4:4 | A4:4 | G#4:4 | A4:4 | B4:4",'str',.24);
    bed(28,CH); for(let k=28;k<36;k++) boom(X,k,{cow:.7}); X.mel(28,L1,'lead',.42); X.mel(28,L2,'str',.22); X.mel(28,TK,'vox',.34); X.mel(32,TK,'vox',.34);
    bed(36,CH); for(let k=36;k<44;k++) boom(X,k,{k:k<42?.8:.4}); X.mel(36,"E6:.5 C#6:.5 B5:.5 A5:.5 C#6:1 E5:1 | r:.5 A5:.5 B5:.5 C#6:.5 E6:1 C#6:1 | F#6:.75 E6:.25 C#6:.5 A5:.5 G#5:1 A5:1 | B5:2 A5:1 F#5:1 | E6:.5 C#6:.5 B5:.5 G#5:.5 A5:1 C#6:1 | B5:.5 D#6:.5 F#6:.5 E6:.5 B5:1 G#5:1 | F#5:.5 A5:.5 C#6:.5 D6:.5 C#6:1 G#5:1 | A5:4",'vibe',.4); });

  // ---- Feira Funk. Before: a drum machine from the days of cardboard on the pavement, stuck like a scratched record ----
  S.feira0=()=>compose({gain:1.2,bpm:104,meter:4,bars:16,key:4,minor:1,tone:6000,air:9800,title:'Groove Enguiçado',seed:80,swing:.1,unit:.25},X=>{
    for(let b=0;b<16;b++){ const stuck=b%4===3;
      if(!stuck){ boom(X,b,{p:'X..x..x...X.....',cow:b>=4?1:0}); for(const [q,n,d] of [[0,40,.4],[.75,40,.2],[1.5,43,.4],[2.5,45,.3],[3.25,38,.5]]) X.put(b*4+q,'sbass',n,d,.74); if(b%4===0) X.stab(b*4,'Em9','hit',.5,60,.5,3); if(b%4===2) X.stab(b*4+2.5,'A9','hit',.42,62,.4,3); }
      else { for(let q=0;q<8;q++){ X.put(b*4+q*.5,'boom',60,.2,.6-q*.03); X.put(b*4+q*.5+.25,'snare',60,.1,.4); X.put(b*4+q*.5,'sbass',40,.18,.5); } X.put(b*4+2.5,'scratch',62,.3,.5); X.put(b*4+3.25,'scratch',60,.3,.5); }
      if(b%8===1){ X.put(b*4+3,'scratch',64,.2,.4); X.put(b*4+3.5,'scratch',60,.2,.4); } }
    X.mel(4,"r:2 B4:.25 B4:.25 A4:.25 B4:.75 D5:.5 | r:4 | r:2 E5:.25 D5:.25 B4:.5 A4:.5 G4:.5 | r:4",'clav',.36); X.mel(12,"r:2 B4:.25 B4:.25 A4:.25 B4:.75 D5:.5 | r:4 | r:2 E5:.25 D5:.25 B4:.5 A4:.5 G4:.5 | r:4",'clav',.36); });
  // After: soul. A bass that talks with its elbows, a guitar that scratches, an organ, three horns that finish each other's sentences,
  // a choir, and in the middle the whole square makes room for the drum machine
  const soul=(X,b,c,o)=>{ o=Object.assign({k:1,g:1,cl:1,org:.26,v:b%2},o); const r=low(c,1)+12, B=4, th=chord(c).iv.includes(4)?4:3;
    X.drum(b,'kick2',o.v?'x..x...x..x..x..':'X.x....x.xx.....',.62*o.k); X.drum(b,'snare',o.v?'....X..o.o..X.oo':'....X..o.oo.X..o',.56*o.k); X.drum(b,'hat','XxxxXxxxXxxxXxxx',.24*o.k); X.drum(b,'ohat',o.v?'..............x.':'......x.........',.26*o.k); X.drum(b,'pand','..x...x...x...x.',.36*o.k); X.drum(b,'conga','..x.xx....x.xx.x',.3*o.k,60);
    const line=o.v?[[0,0,.5,1],[.75,0,.2,.7],[1.25,10,.25,.7],[1.5,12,.3,.84],[2.25,7,.25,.7],[2.5,5,.3,.8],[3,th-1,.25,.7],[3.25,th,.25,.8],[3.5,7,.4,.7]]:[[0,0,.5,1],[.75,12,.2,.76],[1.5,10,.25,.7],[1.75,12,.2,.7],[2.5,0,.3,.9],[2.75,0,.2,.6],[3.25,5,.25,.76],[3.5,7,.4,.8]]; for(const [q,iv,d,v] of line) X.put(b*B+q,'fbass',r+iv,d,.84*v);
    if(o.g){ const g=o.v?'x.xx..xx.xx.x.xx':'xx.x.xx.x.xx.xx.'; for(let i=0;i<16;i++) if(g[i]==='x') X.stab(b*B+i*.25,c,'gtr',(i%4===2?.4:.24)*o.g,69,i%4===2?.24:.09,3); } if(o.cl){ const cl='x..x.xx...x.xx..'; for(let i=0;i<16;i++) if(cl[i]==='x') X.stab(b*B+i*.25,c,'clav',(i%4===0?.34:.25)*o.cl,58,.14,3); } if(o.org&&b%2===0) X.pad(b,c,8,o.org,64,'organ'); };
  S.feira=()=>compose({gain:.9,bpm:104,meter:4,bars:60,key:4,minor:1,tone:7600,air:12000,title:'Funk de Zuzubá',seed:81,swing:.14,unit:.25,human:1,mix:{brass:1.8,vox:1.4,str:1.6}},X=>{
    const V=['E9','E9','A13','A13'], CB=['Cmaj9','Bm7','Am9',[['Bm7',2],['B7#9',2]]];
    const H="E5:.5 G5:.25 A5:.5 B5:.75 r:.5 A5:.25 G5:.25 E5:1 | r:4 | E5:.5 G5:.25 A5:.5 B5:.75 r:.5 D6:.25 B5:.25 A5:1 | r:4", AN="r:4 | r:1 B5:.5 B5:.25 D6:.75 B5:.5 G5:1 | r:4 | r:1 C#6:.5 C#6:.25 E6:.75 D6:.5 B5:1", RI="r:2.5 E5:.25 G5:.25 A5:.25 G5:.25 E5:.5 | r:3 G5:.25 A5:.25 B5:.5 | r:2.5 E5:.25 G5:.25 A5:.25 C#6:.25 E6:.5 | r:4",
      BM="G5:1.5 E5:.25 G5:.25 B5:1.5 A5:.5 | F#5:1.5 D5:.25 F#5:.25 A5:2 | E5:.75 C5:.25 E5:.5 G5:.5 B5:1.5 A5:.5 | A5:.5 F#5:.5 D5:1 D#5:.5 F#5:.5 A5:1",
      SX="B5:.75 D6:.25 E6:.5 D6:.25 B5:.25 A5:.5 G5:.5 E5:1 | r:.5 G5:.25 A5:.25 B5:.5 D6:.5 E6:1 r:1 | G6:.5 F#6:.25 E6:.25 C#6:.5 B5:.25 A5:.25 G5:.5 A5:.5 C#6:1 | E6:.25 C#6:.25 B5:.25 A5:.25 G5:.5 F#5:.5 E5:1 r:1 | r:.25 E5:.25 G5:.25 A5:.25 B5:.5 D6:.5 E6:.5 G6:.5 E6:1 | D6:.5 B5:.25 A5:.25 G5:.5 A5:.25 G5:.25 E5:1 r:1 | C#6:.5 E6:.5 F#6:.5 G6:.25 F#6:.25 E6:.5 C#6:.5 A5:1 | G5:.25 A5:.25 G5:.25 E5:.25 D5:.5 E5:2.5",
      RAP="E4:.25 E4:.25 r:.25 E4:.25 G4:.25 E4:.25 r:.5 E4:.25 E4:.25 D4:.25 E4:.75 r:.5 | r:.25 E4:.25 E4:.25 G4:.25 A4:.5 G4:.25 E4:.25 r:.5 D4:.25 E4:.25 E4:.5 r:.5 | E4:.25 E4:.25 G4:.25 G4:.25 A4:.25 A4:.25 G4:.5 r:.25 E4:.25 G4:.25 E4:.25 D4:.5 E4:.5 | B4:.5 A4:.25 G4:.25 E4:.5 r:.5 E4:.25 D4:.25 E4:.5 r:1";
    const vamp=(bar,n,o)=>{ for(let k=0;k<n;k++) soul(X,bar+k,V[k%4],o); }, horns=(bar,v)=>{ X.mel(bar,H,'brass',.42*v); X.mel(bar,H,'sax',.5*v,{tr:0}); X.mel(bar,H,'brass',.22*v,{tr:-12}); };
    X.drum(0,'snare','..........xoxxXX',.5); vamp(1,3,{g:0,cl:0,org:0}); vamp(4,8,{}); horns(4,1); horns(8,1); X.mel(8,AN,'vox',.4);
    const ch=(bar,o)=>CB.forEach((c,k)=>segs([c],4)[0].forEach(([q,l],j)=>{ if(!j) soul(X,bar+k,q,Object.assign({cl:.7,org:0},o)); X.pad(bar+k,q,l,.24,62,'str',j*2); X.pad(bar+k,q,l,.2,60,'organ',j*2); })); ch(12); ch(16); X.mel(12,BM,'vox',.46); X.mel(16,BM,'brass',.4); X.mel(16,BM,'sax',.36,{tr:0}); X.mel(16,BM,'vox',.34);
    vamp(20,8,{g:.8}); X.mel(20,SX,'sax',.6,{tr:0}); X.mel(20,RI,'brass',.26); X.mel(24,RI,'brass',.3);
    // make room on the pavement: the drum machine, the scratches, somebody talking in rhythm
    for(let k=28;k<36;k++){ boom(X,k,{p:k%2?'X..x..x...X..x..':'X.....x..xX.....',cow:1}); for(const [q,n,d] of [[0,40,.5],[.75,40,.2],[1.5,43,.4],[2.5,45,.3],[3.25,38,.5]]) X.put(k*4+q,'sbass',n,d,.8); if(k%4===0) X.stab(k*4,'E9','hit',.5,64,.5,3); if(k%2) for(const [q,n] of [[2,60],[2.5,64],[2.75,64],[3,62]]) X.put(k*4+q,'scratch',n,.3,.46); } X.mel(28,RAP,'wah',.5); X.mel(32,RAP,'wah',.5); X.mel(32,AN,'vox',.36); X.drum(35,'clap','x.x.x.xxx.x.xxxx',.5);
    vamp(36,8,{}); horns(36,1); horns(40,1); X.mel(36,AN,'vox',.4); X.mel(40,AN,'vox',.4); X.mel(40,RI,'clav',.3); ch(44); ch(48); X.mel(44,BM,'brass',.4); X.mel(44,BM,'sax',.4,{tr:0}); X.mel(48,BM,'vox',.46); X.mel(48,"B5:4 | A5:4 | G5:4 | F#5:2 A5:2",'str',.26);
    vamp(52,8,{}); horns(52,1); X.mel(52,AN,'vox',.4); horns(56,.9); X.mel(56,AN,'vox',.36); for(let k=52;k<60;k++) X.drum(k,'clap','....x.......x...',.44); });

  // ---- Jardim dos Gigantes: three plus four, a harpsichord walking down the minor, a flute and an alto in conversation ----
  S.jardim=()=>compose({gain:1.2,bpm:118,meter:7,bars:36,key:2,minor:1,tone:4600,air:8000,title:'Jardim dos Gigantes',seed:91,swing:.1,unit:.5,human:1},X=>{
    const CA=['Dm9','Dmmaj7/C#','Dm7/C','Bm7b5','Bbmaj9','Gm9',[['Em7b5',3],['A7b9',4]],'Dm6'], CB=['Gm9','C13','Fmaj9','Bbmaj9','Em7b5','A7b9','Dm9',[['A7sus4',4],['A7b9',3]]];
    const MA="A5:2 F5:1 E5:2 D5:2 | E5:3 A5:2 C#5:2 | D5:1 F5:1 A5:1 C6:2 B5:2 | A5:5 F5:2 | Bb5:2 D6:1 C6:2 A5:2 | Bb5:1 A5:1 G5:1 F5:2 D5:2 | G5:1 Bb5:1 E5:1 C#5:2 E5:2 | D5:7",
      MB="D6:2 Bb5:1 A5:2 G5:2 | E5:1 G5:1 A5:1 D6:2 C6:2 | A5:3 G5:2 E5:2 | F5:1 A5:1 D6:1 C6:4 | Bb5:2 G5:1 E5:2 D5:2 | C#5:1 E5:1 G5:1 Bb5:2 A5:2 | F5:3 E5:2 A5:2 | D6:4 C#6:3",
      AN="r:3 A5:1 C6:1 A5:1 F5:1 | r:3 E5:1 A5:1 F5:2 | r:3 A5:1 G5:1 F5:2 | r:3 D5:1 F5:1 A5:1 D6:1 | r:3 F6:1 D6:1 C6:2 | r:3 A5:1 Bb5:1 D6:2 | r:3 G5:1 Bb5:1 C#6:1 E6:1 | F6:3 E6:2 A5:2";
    const bed=(bar,L,o)=>{ o=o||{}; segs(L,7).forEach((list,k)=>{ const b=bar+k; [0,1,2,3,2,1, 0,2,1,3,2,3,1,2].forEach((i,q)=>{ const vs=broken(at(L,k*7+q*.5,7),62); X.put(b*7+q*.5,'harp',vs[i%4],.7,q===0||q===6?.34:.24); }); let u=0; list.forEach(([c,len])=>{ const r=deep(c); X.put(b*7+u,'bass',r,1.8,.72); if(len>=3) X.put(b*7+u+(len===7?3:2),'bass',r+(len===7?7:0),1.6,.55); if(len===7) X.put(b*7+5.5,'bass',r+12,.6,.4); X.pad(b,c,len,o.org?.2:.26,o.org?60:56,o.org?'organ':'pad',u); u+=len; });
        X.put(b*7,'kick',0,.2,.42); X.put(b*7+3,'kick',0,.2,.34); for(const q of [2,5]) X.put(b*7+q,'brush',60,.2,.7); X.put(b*7,'swish',60,.3,.7); X.put(b*7+3,'swish',60,.3,.6); X.drum(b,'hat','x.x.x.x.x.x.x.',.11); X.put(b*7+6.5,'conga',62,.3,.26); if(o.wah) for(const q of [1.5,4.5,6]) X.ch(b*7+q,'wah',at(L,k*7+q,7),64,.2,.18,3); }); };
    bed(0,CA.slice(0,4)); X.mel(2,"A5:3 F5:2 E5:2 | D5:7",'flute',.24); bed(4,CA); X.mel(4,MA,'flute',.46); bed(12,CA,{wah:1}); X.mel(12,MA,'sax',.44); X.mel(12,AN,'flute',.26); bed(20,CB,{org:1}); X.mel(20,MB,'sax',.5); X.mel(20,MB,'vibe',.24); bed(28,CA,{wah:1}); X.mel(28,MA,'flute',.42); X.mel(28,MA,'harp',.18,{tr:12}); X.mel(28,AN,'sax',.24,{tr:-12}); });

  // ---- Deserto Rosa: ten slow steps (three-three-two-two) in a lydian E, glass and wind, a gliding lead over the dunes ----
  S.deserto=()=>compose({gain:0.95,bpm:108,meter:5,bars:44,key:4,tone:4800,air:8800,title:'Areias que Cantam',seed:101,human:1},X=>{
    const CH=['Emaj9','Emaj9','C#m9','C#m9','Amaj9','Amaj9#11','B69',[['B7sus4',3],['B7b9',2]]];
    const L="G#5:1.5 F#5:1.5 E5:2 | B5:3 A#5:2 | G#5:1.5 E5:1.5 D#5:2 | C#5:5 | E5:1.5 G#5:1.5 B5:2 | D#6:3 C#6:2 | G#5:1.5 F#5:1.5 C#6:2 | B5:3 C6:2", K="B4:3 C#5:2 | F#5:3 G#5:2 | E5:3 G#5:2 | B5:3 G#5:2 | C#5:3 E5:2 | G#5:3 B5:2 | F#5:3 D#5:2 | E5:3 D#5:2";
    const bed=(bar,o)=>{ o=o||{}; segs(CH,5).forEach((list,k)=>{ const b=bar+k; let u=0; list.forEach(([c,len])=>{ X.pad(b,c,len,.34,57,'pad',u); X.put(b*5+u,'sub',low(c,2),len*.95,.5); u+=len; }); [0,2,4, 5,4,2, 3,1, 4,2].forEach((i,q)=>{ const vs=broken(at(CH,k*5+q*.5,5),64); X.put(b*5+q*.5,'ep',vs[i%4]+12*Math.floor(i/4),1.5,[0,3,6,8].includes(q)?.2:.13); });
        if(o.drum){ X.put(b*5,'tom',40,1,.36); X.put(b*5+1.5,'tom',40,1,.22); X.put(b*5+3,'tom',43,1,.26); X.put(b*5+4,'tom',43,1,.18); X.drum(b,'shaker','xooxooxoxo',.22); if(k%2) X.put(b*5+4.5,'conga',62,.5,.22); } if(X.R()<.5){ const q=Math.floor(X.R()*10)*.5; X.put(b*5+q,'bell',broken(at(CH,k*5+q,5),92)[Math.floor(X.R()*4)],3,.09); } }); };
    bed(0); bed(8,{drum:1}); X.mel(8,L,'lead',.4); bed(16,{drum:1}); X.mel(16,L,'sax',.6); X.mel(16,K,'str',.3); bed(24); block(X,24,L,CH,'vibe',.3,{oct:0}); X.mel(24,K,'flute',.2,{tr:12}); bed(32,{drum:1}); X.mel(32,L,'lead',.34); X.mel(32,K,'sax',.26); X.pad(40,'Emaj9',20,.34,57); X.put(200,'sub',low('Emaj9',2),19,.5); X.mel(40,"G#5:1.5 F#5:1.5 E5:2 | B5:5 | G#5:1.5 F#5:1.5 E5:2 | B4:5",'vibe',.26,{fade:.4}); });

  // ---- Pirâmide do Ritmo: French house. Four bars of disco go round and round, a filter opens and shuts like a door, everything breathes
  // with the kick, and a robot is so happy that it sings ----
  const LOOP=['Fmaj9','G13','Em7','Am9'];
  const house=(X,b,c,o)=>{ o=Object.assign({k:1,st:1,bs:1},o); const r=low(c,1)+(low(c,1)<28?12:0)+12, B=4; if(o.k){ X.drum(b,'kick2','X...X...X...X...',.8*o.k); X.drum(b,'clap','....x.......x...',.5*o.k); X.drum(b,'snare','....x.......x...',.24*o.k); } if(o.h){ X.drum(b,'ohat','..x...x...x...x.',.32*o.h); X.drum(b,'hat','x.xxx.xxx.xxx.xx',.16*o.h); X.drum(b,'pand','x.x.x.x.x.x.x.xx',.3*o.h); }
    // the loop: chords cut out of an old record, always at the same crooked places
    if(o.st){ const st=b%2?'x..x..x.x..x..xx':'x..x..x...x.x...'; for(let i=0;i<16;i++) if(st[i]==='x') X.stab(b*B+i*.25,c,'disco',(i===0?.4:.32)*o.st,65,.34,4); X.pad(b,c,4,.2*o.st,60,'str'); }
    if(o.bs){ const L=b%2?[[0,0],[.5,12],[.75,0],[1.5,12],[2,0],[2.5,12],[3,7],[3.5,10],[3.75,12]]:[[0,0],[.5,12],[.75,0],[1.5,12],[2,0],[2.75,0],[3,12],[3.5,7]]; for(const [q,iv] of L) X.put(b*B+q,'fbass',r+iv,.3,(q%1===0?.86:.66)*o.bs); }
    if(o.g){ const g='..x..xx...x..xx.'; for(let i=0;i<16;i++) if(g[i]==='x') X.stab(b*B+i*.25,c,'gtr',.3*o.g,72,.12,3); } };
  const party=(X,a,n,o)=>{ for(let k=0;k<n;k++) house(X,a+k,LOOP[(a+k)%4],typeof o==='function'?o(k):o); };
  S.piramide0=()=>compose({gain:0.7,bpm:123,meter:4,bars:8,key:9,minor:1,tone:760,air:3000,title:'Pirâmide (apagada)',pump:1,seed:110},X=>{ party(X,0,8,{k:.8,st:1,bs:.9}); });
  S.piramide=()=>compose({gain:0.7,bpm:123,meter:4,bars:64,key:9,minor:1,tone:11000,air:15000,title:'Pirâmide do Ritmo',pump:1,seed:111,human:1,mix:{vox:1.5,str:1.4}},X=>{
    const HK="E5:.5 E5:.25 D5:.75 C5:.5 D5:.5 E5:1.5 | r:.5 D5:.5 D5:.25 B4:.75 G4:.5 A4:.5 B4:1 | B4:.5 B4:.25 D5:.75 E5:.5 G5:.5 E5:1.5 | r:.5 A4:.5 C5:.5 D5:.5 E5:2", HI="A5:.5 A5:.25 G5:.75 E5:.5 G5:.5 A5:1.5 | r:.5 F5:.5 F5:.25 D5:.75 B4:.5 D5:.5 D5:1 | G5:.5 G5:.25 G5:.75 B5:.5 D6:.5 B5:1.5 | r:.5 E5:.5 G5:.5 B5:.5 C6:2",
      AR="C6:.25 E6:.25 G6:.25 E6:.25 C6:.25 A5:.25 E5:.25 A5:.25 C6:.25 E6:.25 G6:.25 E6:.25 A5:.5 E6:.5 | B5:.25 D6:.25 E6:.25 D6:.25 B5:.25 G5:.25 F5:.25 G5:.25 B5:.25 D6:.25 E6:.25 D6:.25 B5:.5 D6:.5 | B5:.25 D6:.25 G6:.25 D6:.25 B5:.25 G5:.25 E5:.25 G5:.25 B5:.25 D6:.25 G6:.25 D6:.25 B5:.5 G5:.5 | C6:.25 E6:.25 G6:.25 E6:.25 C6:.25 B5:.25 G5:.25 B5:.25 C6:.25 E6:.25 G6:.25 E6:.25 B5:.5 C6:.5", ST="A5:3 G5:1 | F5:2 E5:1 D5:1 | D5:2 G5:2 | C5:1 E5:1 G5:1 B5:1";
    // somebody opens the door of the party a little, then more
    X.tone(0,420,.1); X.tone(1,1500,12); party(X,0,8,k=>({k:k>=4?1:0,st:1,bs:k>=2?1:.8})); X.tone(6,5200,5); X.drum(7,'snare','x...x...x.x.xxxx',.44); X.put(28,'whisper',60,4,.6);
    X.tone(8,11000,.3); X.put(32,'prato',60,2,.3); party(X,8,8,{h:1}); X.mel(8,HK,'vox',.5); X.mel(12,HK,'vox',.5); party(X,16,8,{h:1,g:.8}); X.mel(16,HK,'vox',.5); X.mel(16,HI,'vox',.26); X.mel(20,HK,'vox',.5); X.mel(20,HI,'vox',.28); X.mel(20,ST,'str',.34);
    // the drums go out for some air; only the chords, the robot, and hands
    X.tone(24,1300,1.2); for(let k=24;k<32;k++){ const c=LOOP[k%4]; X.pad(k,c,4,.42,62,'disco'); X.pad(k,c,4,.3,58,'str'); X.put(k*4,'fbass',low(c,1)+(low(c,1)<28?24:12),3.4,.6); if(k<30) X.drum(k,'clap','....x.......x...',.4); } X.mel(24,"E5:1.5 D5:.5 C5:1 D5:1 | E5:4 | r:1 D5:1 E5:1 G5:1 | E5:4",'vox',.5); X.mel(28,"A5:1.5 G5:.5 E5:1 G5:1 | B5:4 | r:1 G5:1 B5:1 D6:1 | C6:4",'vox',.5); X.mel(28,"C6:4 | D6:4 | B5:4 | E6:4",'str',.3); X.tone(28,9000,9); X.drum(30,'snare','x...x...x...x...',.4); X.drum(30,'kick2','x...x...x...x...',.5); X.drum(31,'snare','x.x.x.x.xxxxXXXX',.5); X.put(120,'whisper',60,5,.8);
    // and come back dancing
    X.tone(32,11000,.2); X.put(128,'prato',60,2,.4); party(X,32,16,{h:1.1,g:1,st:1.1}); X.mel(32,HK,'vox',.52); X.mel(36,HK,'vox',.52); X.mel(36,HI,'vox',.3); X.mel(36,AR,'lead',.24); X.mel(40,HK,'vox',.5); X.mel(40,ST,'str',.38); X.mel(40,AR,'lead',.24); X.mel(44,HK,'vox',.5); X.mel(44,HI,'vox',.3); X.mel(44,ST,'str',.38);
    // bass and drums, an electric piano takes a walk
    party(X,48,8,{h:1,g:1,st:0}); X.mel(48,"C6:.5 A5:.25 G5:.25 E5:.5 G5:.5 A5:1 C6:1 | B5:.5 G5:.5 F5:.25 G5:.25 A5:.5 B5:1 r:1 | D6:.5 B5:.25 A5:.25 G5:.5 E5:.5 B5:1 G5:1 | A5:.25 C6:.25 E6:.5 D6:.5 C6:.5 A5:2 | E6:.5 D6:.25 C6:.25 A5:.5 G5:.5 C6:1 E6:1 | D6:.5 F6:.5 E6:.25 D6:.25 B5:.5 G5:1 r:1 | B5:.25 D6:.25 G6:.5 F#6:.5 E6:.5 D6:1 B5:1 | C6:.5 B5:.5 A5:.5 G5:.5 E5:2",'ep',.5);
    party(X,56,8,k=>({h:1-k*.08,st:1.1})); X.mel(56,HK,'vox',.5); X.mel(56,HI,'vox',.28); X.mel(60,HK,'vox',.42,{fade:.4}); X.tone(59,1400,9); X.tone(62,420,4); });

  // ---- the flight home: the lullaby soaring over a beat, sequencers running, and a lift of a tone when the Earth appears ----
  S.voo=()=>compose({gain:1.25,bpm:128,meter:4,bars:40,key:0,tone:9000,air:13000,title:'Voo para Casa',pump:1,seed:121,human:1},X=>{
    const CH=['Cmaj9','Am9','Fmaj9','G13','Cmaj9','Am9',[['Dm9',2],['Em7',2]],[['Fmaj9',2],['G7sus4',2]]], CU=['Dmaj9','Bm9','Gmaj9','A13','Dmaj9','Bm9',[['Em9',2],['F#m7',2]],[['Gmaj9',2],['A7sus4',2]]];
    const LUL="E5:1 G5:1 A5:2 | G5:2 E5:1 D5:1 | E5:2 C5:2 | r:1 D5:1 E5:1 G5:1 | E5:1 G5:1 A5:2 | G5:2 E5:1 D5:1 | D5:1 E5:1 G5:2 | A5:2 B5:2", CN="B5:2 D6:2 | C6:3 B5:1 | A5:2 G5:2 | F5:2 E5:2 | B5:2 G5:2 | C6:2 E6:2 | A5:2 B5:2 | C6:2 D6:2";
    const bed=(bar,L,o)=>segs(L,4).forEach((list,k)=>{ const b=bar+k; let u=0; list.forEach(([c,len])=>{ X.pad(b,c,len,.32,60,'str',u); X.put(b*4+u,'sub',low(c,2),len*.95,.5); u+=len; }); [0,1,2,3,4,3,2,1,0,1,2,3,4,3,2,1].forEach((i,q)=>{ const vs=broken(at(L,k*4+q*.25,4),66); X.put(b*4+q*.25,'seq',vs[i%4]+12*Math.floor(i/4),.25,.24); });
      if(o&&o.beat){ X.drum(b,'kick2','x...x...x...x...',.72); X.drum(b,'ohat','..x...x...x...x.',.22); X.drum(b,'clap','....x.......x...',.34); for(const q of [1.5,3]) X.ch(b*4+q,'pno',at(L,k*4+q,4),64,.4,.2,4); } });
    bed(0,CH); X.mel(4,"E5:4 | D5:4 | D5:2 E5:2 | F5:2 G5:2",'flute',.2,{tr:12}); bed(8,CH,{beat:1}); X.mel(8,LUL,'lead',.42); X.mel(8,LUL,'bell',.18,{tr:12}); bed(16,CH,{beat:1}); X.mel(16,LUL,'sax',.56); X.mel(16,CN,'vibe',.2); bed(24,CU,{beat:1}); X.mel(24,LUL,'lead',.42,{tr:2}); X.mel(24,LUL,'vox',.36,{tr:2}); X.mel(24,CN,'sax',.34,{tr:-10}); bed(32,CU); X.mel(32,LUL,'bell',.4,{tr:14}); X.mel(32,CN,'flute',.2,{tr:2}); });

  const cache={};
  return {more:f=>f({S,compose,trio,block,segs,at,deep,broken,low,mel,chord,voice,midi}),has:id=>!!S[id],build:id=>cache[id]||(cache[id]=Object.assign(S[id](),{id})),get ids(){ return Object.keys(S); },midi,voice,chord};
})();
