// ===== Marina — the songs of chapter 3: Paris in October 1906, in the colours that Satie, Debussy and Ravel were just teaching to music =====
// A piano with a deep breath between the bass and the chord, whole-tone scales, five-note scales, church modes, chords that glide side
// by side without asking permission, a harp, an oboe, a flute that has slept in the grass, a waltz that sways.
// Every tune here is new. One of them runs through all the places: the song of the necklace (la, si, fa sharp, mi, la, re),
// which the bells ask for and the flight finally sings at the top of its voice.
SONGBOOK.more(({S,compose:compose0,trio,block,segs,at,deep,broken,low,mel,chord})=>{
  // here the bows, the horns, the organ and the accordion sit in front, not behind a jazz group
  const MIX={reed:3.1,str:2.5,brass:2.7,organ:2.8,pad:1.5,vox:1.25}, compose=(o,f)=>compose0(Object.assign({mix:MIX},o),f);
  // chords that glide: every note of the tune carries the same shape under it, whatever the key says
  const glide=(X,bar,str,shape,ins,v,o)=>{ o=o||{}; for(const [u,m0,d] of mel(str).notes){ const m=m0+(o.tr||0); X.put(bar*X.B+u,ins,m,d*(o.leg||.97),v,o.tune===0?0:1); for(const i of shape) X.put(bar*X.B+u,ins,m+i,d*(o.leg||.97),v*(o.k||.62)); } };
  // a harp that runs up and comes back down inside a chord: n notes from the bottom, step by step
  const wave=(X,b,L,k,ins,center,step,v,shape)=>{ const n=Math.round(X.B/step); for(let q=0;q<n;q++){ const vs=broken(at(L,k*X.B+q*step,X.B),center), i=shape?shape[q%shape.length]:(q<n/2?q:n-q), m=vs[((i%vs.length)+vs.length)%vs.length]+12*Math.floor(i/vs.length); X.put(b*X.B+q*step,ins,m,step*4,v*(q===0?1.25:q%2?.8:1)); } };
  // strings under everything, and a soft plucked bass
  const bow=(X,bar,L,v,c,ins)=>segs(L,X.B).forEach((list,k)=>{ let u=0; for(const [s,len] of list){ X.pad(bar+k,s,len,v,c||60,ins||'str',u); u+=len; } });
  const pluck=(X,bar,L,v,o)=>segs(L,X.B).forEach((list,k)=>{ let u=0; for(const [s,len] of list){ const r=deep(s); X.put((bar+k)*X.B+u,'bass',r,Math.min(len,2.6)*.95,v); if(!o&&len>=2.9) X.put((bar+k)*X.B+u+len-1,'bass',r+(chord(s).iv.includes(6)&&!chord(s).iv.includes(7)?6:7),.9,v*.55); u+=len; } });

  // ---- the attic: rain on the roof tiles, a music box, and something humming at the bottom of the trunk ----
  S.sotao=()=>compose({gain:1.35,bpm:84,meter:3,bars:44,key:2,tone:4400,air:7000,title:'Chuva no Sótão',human:1,seed:211},X=>{
    const CA=['Dmaj9','Bm9','Gmaj9','A7sus4','Dmaj9','F#m7',[['Gmaj9',2],['Em9',1]],[['A13',2],['A7b9',1]]], CB=['Bbmaj9','Bbmaj9','Fmaj9','Fmaj9','Gm9','C13','A7sus4','A7b9'], CT=['Dmaj9#11','E9','Dmaj9#11','C9','Bbmaj9#11','C9','E9','A7sus4'];
    const MA="F#5:1.5 A5:.5 B5:1 | A5:2 F#5:1 | E5:1 F#5:.5 E5:.5 D5:1 | E5:3 | F#5:1.5 A5:.5 B5:1 | C#6:2 A5:1 | B5:1 A5:.5 F#5:.5 G5:1 | E5:3",
      MB="D6:1 C6:.5 A5:.5 F5:1 | G5:1.5 A5:.5 D5:1 | C6:1 A5:.5 G5:.5 E5:1 | F5:1.5 G5:.5 A5:1 | Bb5:1 A5:.5 G5:.5 D5:1 | E5:1 G5:.5 Bb5:.5 D6:1 | E6:2 D6:1 | C#6:3",
      TH="A5:1 B5:1 F#5:1 | E5:2 r:1 | A5:1 D5:2 | r:3 | A5:1 Bb5:1 F5:1 | E5:2 r:1 | B5:1 D5:2 | E5:3", AN="r:2 D5:1 | C#5:3 | B4:2 D5:1 | D5:3 | r:2 F#5:1 | E5:3 | D5:2 E5:1 | C#5:3";
    const rain=(bar,L,v)=>L.forEach((c,k)=>wave(X,bar+k,L,k,'pno',77,.25,v,[4,1,3,0,5,2,4,1,3,2,1,0])); const drops=(b,n)=>{ for(let q=0;q<n;q++) if(X.R()<.6) X.put(b*3+Math.floor(X.R()*6)*.5,'drip',[74,78,81,83,86,90][Math.floor(X.R()*6)],.3,.12+X.R()*.1); };
    for(let b=0;b<44;b++) drops(b,b<4||b>39?3:1);
    rain(0,CA.slice(0,2),.13); X.put(0,'swish',60,1,.5);
    rain(2,CA,.10); bow(X,2,CA,.16,58,'pad'); X.mel(2,MA,'bell',.42,{tr:12}); X.mel(2,MA,'kal',.22); pluck(X,6,CA.slice(4),.34);
    rain(10,CA,.09); bow(X,10,CA,.2,58); pluck(X,10,CA,.42); X.mel(10,MA,'flute',.42); X.mel(10,AN,'vibe',.2);
    rain(18,CB,.09); bow(X,18,CB,.24,58); pluck(X,18,CB,.44); X.mel(18,MB,'reed',.36); X.mel(18,MB,'bell',.12,{tr:12});
    // the necklace: whole-tone air, no floor under it
    CT.forEach((c,k)=>{ wave(X,26+k,CT,k,'harp',66,.25,.2,[0,1,2,3,4,5,6,5,4,3,2,1]); X.pad(26+k,c,3,.2,60,'str'); if(k%2===0) X.put((26+k)*3,'sub',low(c,2),5.6,.34); }); X.mel(26,TH,'bell',.46,{tr:12}); X.mel(26,TH,'vibe',.22); X.mel(26,TH,'vox',.1);
    rain(34,CA,.10); bow(X,34,CA,.2,58,'pad'); pluck(X,34,CA,.4); block(X,34,MA,CA,'pno',.28,{oct:0}); X.mel(34,MA,'bell',.16,{tr:12,fade:.3}); X.mel(34,AN,'flute',.18); rain(42,CA.slice(0,2),.12); });

  // ---- Place Dauphine: a slow waltz for chestnut leaves. One low note, a breath, one chord, a breath; the tune walks by without hurrying ----
  const DA="C5:1 A5:2 | G5:1 F5:1 A5:1 | C6:1.5 B5:.5 G5:1 | F#5:3 | Bb5:1 A5:1 D6:1 | C6:1 Bb5:1 E5:1 | G5:2 A5:1 | G5:2 r:1 | C5:1 A5:2 | G5:1 A5:1 C6:1 | D6:1.5 C6:.5 A5:1 | G5:2 F5:1 | E5:1 G5:1 C6:1 | Eb6:1 C6:1 A5:1 | Bb5:1 A5:1 E5:1 | F5:2 r:1",
    DB="Eb6:2 C6:1 | Bb5:1 Ab5:1 G5:1 | F5:1 Ab5:1 C6:1 | Db6:1 C6:1 G5:1 | Bb5:2 G5:1 | Ab5:1 G5:1 C5:1 | Db5:1 F5:1 Bb5:1 | C6:1 Bb5:1 G5:1 | A5:2 C6:1 | B5:1 G5:1 E5:1 | D5:1 F5:1 A5:1 | Bb5:1 A5:1 D6:1 | C6:2 A5:1 | F5:1 A5:1 D6:1 | D6:1 Bb5:1 E5:1 | G5:3",
    DC="A4:3 | C5:3 | E5:2 D5:1 | Eb5:3 | D5:3 | D5:2 Db5:1 | C5:3 | Bb4:3 | A4:3 | F5:2 E5:1 | D5:3 | D5:3 | C5:3 | C5:3 | D5:2 Db5:1 | C5:3",
    CDA=['Fmaj9','Fmaj9','Am9','D7b9','Gm9','C13','Fmaj9','C7sus4','Fmaj9','Dm9','Bbmaj9','Ebmaj7#11','Am7','D7b9',[['Gm9',2],['C13',1]],'F69'], CDB=['Abmaj9','Fm9','Dbmaj9','Eb13','Abmaj9','Fm9','Gbmaj7#11','C7b9','Fmaj9','Am9','Gm9','C13','Fmaj9','Bbmaj9',[['Gm9',2],['C7b9',1]],'C7sus4'];
  // one note at the bottom, and the chord comes after, by itself, and stays
  const lento=(X,bar,L,o)=>{ o=Object.assign({b:.4,v:.2,c:63,ins:'pno',bow:0},o); segs(L,3).forEach((list,k)=>{ const b=(bar+k)*3; let u=0; for(const [c,len] of list){ const lo=low(c,2)+(low(c,2)<40?12:0); X.put(b+u,'pno',lo-12,2.6,o.b); if(o.bass!==0) X.put(b+u,'bass',deep(c),Math.min(len,2.4),o.b*.7); if(len>=3) X.ch(b+1,o.ins,c,o.c,1.95,o.v,4); else X.ch(b+u,o.ins,c,o.c,len*.96,o.v*.9,4); if(o.bow) X.pad(bar+k,c,len,o.bow,60,'str',u); u+=len; } }); };
  S.dauphine=()=>compose({gain:1.32,bpm:88,meter:3,bars:60,key:5,tone:5600,air:9400,title:'Valsa das Castanheiras',human:1,seed:221},X=>{
    lento(X,0,['Bbmaj9','Fmaj9','Bbmaj9','Fmaj9'],{v:.18});
    lento(X,4,CDA); X.mel(4,DA,'pno',.46); X.mel(12,"r:2 C6:1 | D6:3 | r:3 | D6:3 | r:3 | F#6:3 | r:3 | C6:3",'celesta',.18,{tr:12});
    // the harp opens the window
    CDB.forEach((c,k)=>{ const b=20+k; wave(X,b,CDB,k,'harp',66,.25,.19,k%2?[8,7,6,5,4,3,2,1,2,3,4,5]:[0,1,2,3,4,5,6,7,8,7,6,7]); const c0=Array.isArray(c)?c[0][0]:c; X.put(b*3,'bass',deep(c0),2.6,.42); }); bow(X,20,CDB,.17,61); X.mel(20,DB,'flute',.44); X.mel(20,DC,'sax',.2,{tr:0}); X.mel(28,"C6:3 | D6:3 | A5:3 | E6:3 | E6:3 | C6:3 | A5:3 | F6:3",'celesta',.16);
    lento(X,36,CDA,{bow:.15}); X.mel(36,DA,'reed',.42); X.mel(36,DA,'pno',.24); X.mel(36,DC,'sax',.24,{tr:0}); X.mel(44,"r:3 | F6:1 E6:1 C6:1 | r:3 | A6:1 G6:1 D6:1 | r:3 | A5:1 C6:1 F#6:1 | r:3 | r:3",'celesta',.2);
    // the chords slide one step to the side and come back
    lento(X,52,['Fmaj9','Dbmaj9','Fmaj9','Dbmaj9','Bbmaj9','Fmaj9','Bbmaj9','C7sus4'],{v:.18}); X.mel(52,"C6:1 D6:1 A5:1 | Ab5:1 Db6:1 F5:1 | C6:1 D6:1 A5:1 | Ab5:1 C6:1 Eb6:1 | D6:2 A5:1 | G5:3 | A5:2 D6:1 | C6:3",'pno',.38); X.mel(52,"r:3 | r:3 | r:3 | r:3 | r:3 | r:1 C6:1 E6:1 | r:3 | r:1 F6:1 D6:1",'celesta',.18); });

  // ---- the quay: a barcarolle; the river rocks in the harp, the lamps fall in it from the piano, two old hands count the hours on wood ----
  S.cais=()=>compose({gain:1.3,bpm:108,meter:3,bars:60,key:9,tone:5000,air:8600,title:'Barcarola dos Ponteiros',human:1,seed:231},X=>{
    const CA=['Amaj9','Amaj9','F#m9','F#m9','Dmaj9#11','Dmaj9#11','E7sus4','E9','Amaj9','C#m9','F#m9','F#m9','Dmaj9#11','Bm9','E7sus4','E9'], CB=['Cmaj9','Am9','Fmaj9#11','G13','Cmaj9','Ebmaj9','Abmaj9','E7sus4'];
    const MA="E5:1.5 C#5:.5 B4:1 | C#5:2 E5:1 | A5:1.5 G#5:.5 E5:1 | F#5:3 | F#5:1.5 A5:.5 C#6:1 | B5:2 G#5:1 | A5:1 F#5:1 E5:1 | B5:3 | C#6:1.5 B5:.5 G#5:1 | G#5:2 E5:1 | G#5:1.5 F#5:.5 C#5:1 | E5:3 | D5:1 F#5:1 G#5:1 | C#6:2 A5:1 | B5:1.5 A5:.5 E5:1 | F#5:3",
      MB="E6:1.5 D6:.5 B5:1 | C6:2 G5:1 | A5:1.5 B5:.5 E6:1 | D6:3 | B5:1.5 G5:.5 E5:1 | F5:1 G5:1 Bb5:1 | C6:1.5 Bb5:.5 G5:1 | A5:3", LO="C#5:3 | B4:3 | A4:3 | C#5:3 | A4:3 | C#5:3 | D5:3 | D5:3 | E5:3 | E5:3 | C#5:3 | A4:3 | F#4:3 | D5:3 | A4:3 | G#4:3";
    const bed=(bar,L,o)=>{ o=o||{}; L.forEach((c,k)=>{ const b=bar+k; wave(X,b,L,k,'harp',o.c||60,.25,o.h||.2,k%2?[7,6,5,4,3,2,1,0,1,2,3,4]:[0,1,2,3,4,5,6,7,8,7,6,5]); X.put(b*3,'bass',deep(c),1.4,.5*(o.b==null?1:o.b)); X.put(b*3+1.5,'bass',deep(c)+7,1.2,.34*(o.b==null?1:o.b)); if(o.str) X.pad(b,c,3,o.str,60,'str'); X.put(b*3,'wood',76,.2,.12); X.put(b*3+1.5,'wood',72,.2,.10); if(o.br) { X.put(b*3,'swish',60,.6,o.br); X.put(b*3+1.5,'swish',60,.6,o.br*.6); } if(k%8===0){ X.put(b*3,'pan',45,5,.26); X.put(b*3,'bell',69,5,.13); } }); };
    bed(0,CA.slice(0,4),{b:.6}); bed(4,CA,{str:.12}); X.mel(4,MA,'flute',.42); X.mel(4,LO,'sax',.2,{tr:0}); glide(X,12,"r:3 | r:3 | r:2 E6:.5 F#6:.5 | A6:1 F#6:1 E6:1 | r:3 | r:2 C#6:.5 E6:.5 | F#6:1 E6:1 B5:1 | r:3",[-3,-7,-10],'pno',.2,{tune:0});
    bed(20,CB,{str:.2,br:.4,c:63}); X.mel(20,MB,'str',.34); X.mel(20,MB,'celesta',.2);
    bed(28,CA,{str:.14,br:.5}); X.mel(28,MA,'reed',.38); X.mel(28,MA,'celesta',.12,{tr:12}); glide(X,36,"r:3 | r:2 C#6:.5 B5:.5 | G#5:1 A5:1 C#6:1 | r:3 | r:3 | r:2 F#6:.5 E6:.5 | B5:1 D6:1 E6:1 | r:3",[-3,-7,-10],'pno',.2,{tune:0}); X.mel(28,LO,'flute',.16,{tr:12});
    bed(44,CB,{str:.2,br:.5,c:63}); X.mel(44,MB,'sax',.46,{tr:0}); X.mel(44,MB,'pno',.26); X.mel(44,"G5:3 | E5:3 | E6:3 | F5:3 | D6:3 | G5:3 | Eb6:3 | D6:3",'flute',.16);
    // the oldest clock of the city says its hour, in the notes of the necklace
    bed(52,['Amaj9','Fmaj9#11','Amaj9','Fmaj9#11','Amaj9','C#m9','Dmaj9#11','E7sus4'],{b:.8}); X.mel(52,"E6:1.5 F#6:1.5 | C6:1.5 B5:1.5 | E6:1.5 A5:1.5 | r:3 | E6:1.5 F#6:1.5 | C#6:1.5 B5:1.5 | E6:1.5 A5:1.5 | r:3",'bell',.3,{tr:0}); X.mel(56,"E5:3 | G#5:3 | F#5:3 | B4:3",'flute',.2); });

  // ---- Notre-Dame: an old church tune in open fifths walks out of the mist, the rose window lights up, and the mist comes back ----
  S.notredame=()=>compose({gain:1.3,bpm:80,meter:6,bars:22,key:2,minor:1,tone:3600,air:7200,title:'Catedral na Névoa',human:1,seed:241},X=>{
    const CH="D5:2 F5:1 E5:1 D5:1 C5:1 | D5:4 r:2 | F5:2 G5:1 A5:1 G5:1 E5:1 | F5:4 r:2 | A5:2 C6:1 B5:1 A5:1 G5:1 | A5:3 E5:3 | F5:1 G5:1 E5:2 C5:2 | D5:6", RO="G5:3 A5:3 | B5:2 A5:1 F#5:3 | A5:3 B5:3 | C#6:2 B5:1 G#5:3 | B5:3 C#6:3 | D#6:2 C#6:1 A#5:3";
    const toll=(b,m,v)=>{ X.put(b*6,'bell',m,6,v); X.put(b*6,'pan',m-12,6,v*.9); X.put(b*6+3,'bell',m+7,4,v*.4); }, floor=(b,n,m,v)=>{ X.put(b*6,'sub',m,n*6*.98,v); X.put(b*6,'str',m+24,n*6*.98,v*.5); X.put(b*6,'str',m+31,n*6*.98,v*.45); };
    X.put(0,'swish',60,3,.5); floor(0,2,26,.42); toll(0,50,.56); toll(1,50,.42); wave(X,1,['D5','D5'],0,'harp',62,.5,.2,[0,1,2,3,4,5]);
    // far away, very soft
    floor(2,4,26,.42); glide(X,2,CH.split('|').slice(0,4).join('|'),[-5,-12],'organ',.29); toll(4,50,.32); floor(6,2,33,.36); floor(8,1,29,.36); floor(9,1,26,.4); glide(X,6,CH.split('|').slice(4).join('|'),[-5,-12],'organ',.31); X.mel(6,"r:6 | r:3 C6:1 D6:1 E6:1 | D6:3 G5:3 | A5:6",'flute',.25); toll(8,48,.28);
    // the rose: major ninths, side by side, one step higher each time, with every colour of the glass
    const RC=['Gmaj9','Gmaj9','Amaj9','Amaj9','Bmaj9','Bmaj9']; RC.forEach((c,k)=>{ const b=10+k; wave(X,b,RC,k,'harp',66,.25,.17,[0,1,2,3,4,5,6,7,8,9,8,7,6,5,4,3,2,1,2,3,4,3,2,1]); X.pad(b,c,6,.24,62,'str'); X.put(b*6,'bass',deep(c),3,.5); for(let q=0;q<3;q++) X.put(b*6+[1,2.5,4.5][q],'bell',broken(c,90)[(q*2+k)%4],3,.09); }); X.mel(10,RO,'vibe',.34); X.mel(10,RO,'vox',.17); X.mel(10,RO,'flute',.16,{tr:12});
    // near, with the whole organ; and a piano, from very deep
    glide(X,16,"D5:2 F5:1 E5:1 D5:1 C5:1 | D5:4 C5:2 | F5:2 G5:1 A5:1 G5:1 E5:1 | A5:6",[-5,-12,-17,-24],'pno',.3,{tune:0}); glide(X,6,"r:6 | r:3 C5:1 D5:1 E5:1 | D5:3 G4:3 | A4:6",[-5,-12],'pno',.2,{tune:0});
    for(let q=0;q<4;q++) floor(16+q,1,[26,24,29,26][q],.5); glide(X,16,"D5:2 F5:1 E5:1 D5:1 C5:1 | D5:4 C5:2 | F5:2 G5:1 A5:1 G5:1 E5:1 | A5:6",[-3.0,-7,-12].map(i=>i===-3?-5:i),'organ',.36); X.mel(16,"D5:2 F5:1 E5:1 D5:1 C5:1 | D5:4 C5:2 | F5:2 G5:1 A5:1 G5:1 E5:1 | A5:6",'brass',.26); toll(16,50,.5); toll(17,48,.4); toll(18,53,.44); toll(19,50,.46); X.put(19*6,'prato',60,3,.14);
    floor(20,2,26,.4); X.mel(20,"A5:1 B5:1 F#5:1 E5:1 A5:1 D5:1 | r:6",'bell',.3); X.mel(20,"A5:1 B5:1 F#5:1 E5:1 A5:1 D5:1 | r:6",'vibe',.12); X.pad(20,'Dmaj9',6,.18,62,'str'); X.pad(21,'Dmaj9',6,.14,62,'str'); });

  // ---- above the roofs: a flute alone with the wind; lydian chords slide down like shadows on the slates ----
  S.torres=()=>compose({gain:1.35,bpm:100,meter:5,bars:32,key:4,tone:5000,air:9000,title:'Acima dos Telhados',human:1,seed:251},X=>{
    const CA=['Emaj9#11','Emaj9#11','Dmaj9#11','Dmaj9#11','Cmaj9#11','Cmaj9#11','B7sus4','B9'], CB=['Gmaj9','Gmaj9','Bbmaj9#11','Bbmaj9#11','C#m9','F#13','B7sus4','B7b9'];
    const MA="B5:1.5 A#5:.5 G#5:1 F#5:2 | G#5:1 B5:1 D#6:3 | A5:1.5 G#5:.5 F#5:1 E5:2 | F#5:1 A5:1 C#6:3 | G5:1.5 F#5:.5 E5:1 D5:2 | E5:1 G5:1 B5:3 | A5:1 B5:1 E6:1 D6:2 | C#6:3 B5:2",
      MB="D6:2 B5:1 A5:2 | F#5:1 A5:1 B5:3 | C6:2 A5:1 F5:2 | E5:1 G5:1 D6:3 | E6:2 D#6:1 B5:2 | A#5:1 C#6:1 E6:1 D#6:2 | B5:1 A5:1 F#5:1 E5:2 | F#5:3 A5:2", LO="G#4:3 F#4:2 | B4:5 | F#4:3 E4:2 | A4:5 | E4:3 D4:2 | G4:5 | F#4:3 A4:2 | D#5:3 F#4:2";
    const bed=(bar,L,o)=>{ o=o||{}; L.forEach((c,k)=>{ const b=bar+k; X.pad(b,c,5,o.s||.17,o.sc||66,'str'); X.put(b*5,'bass',deep(c),2.6,.46*(o.b==null?1:o.b)); X.put(b*5+3,'bass',deep(c)+7,1.6,.3*(o.b==null?1:o.b)); wave(X,b,L,k,'harp',68,.5,.17,[0,2,4,3,5,4,6,5,3,1]); if(k%2===0) X.put(b*5,'whisper',60,8,.34); for(let j=0;j<2;j++) if(X.R()<.6){ const q=Math.floor(X.R()*10)*.5; X.put(b*5+q,'bell',broken(c,92)[Math.floor(X.R()*4)],3,.05+X.R()*.05); } if(o.br){ X.put(b*5,'swish',60,.5,o.br); X.put(b*5+3,'swish',60,.5,o.br*.7); X.put(b*5+1,'brush',60,.2,o.br*.6); X.put(b*5+2,'brush',60,.2,o.br*.5); X.put(b*5+4,'brush',60,.2,o.br*.6); } }); };
    X.put(0,'whisper',60,9,.5); bed(0,CA,{b:.5}); X.mel(0,MA,'flute',.46); bed(8,CA,{br:.5}); X.mel(8,MA,'vibe',.36); X.mel(8,LO,'sax',.3,{tr:0});
    bed(16,CB,{br:.6,s:.2}); X.mel(16,MB,'reed',.32); X.mel(16,MB,'flute',.2,{tr:12});
    bed(24,CA,{b:.7}); X.mel(24,MA,'flute',.4,{fade:.3}); X.mel(24,"B6:1 C#7:1 G#6:1 F#6:1 B6:1 | E6:5 | r:5 | r:5 | r:5 | r:5 | F#6:1 A6:1 E6:1 D6:1 A6:1 | F#6:5",'bell',.14,{tr:-12}); });

  // ---- the Champ de Mars: the barrel organ of the carousel, a little drunk with sugar; at the end it winds itself up a semitone ----
  const RA="G5:1 E5:1 C5:1 | G5:1 A5:1 G5:1 | C6:2 B5:1 | A5:3 | F5:1 A5:1 C6:1 | B5:1 G5:1 E5:1 | D5:1 E5:1 F5:1 | G5:3 | G5:1 E5:1 C5:1 | G5:1 A5:1 Bb5:1 | A5:2 F5:1 | D6:3 | C6:1 A5:1 F#5:1 | G5:1 E5:1 A5:1 | F5:1 D5:1 B4:1 | C5:2 r:1",
    RAC=['C69','C69','Am7','Fmaj9','Dm9','Em7','Dm7','G7sus4','C69','C9','Fmaj9','Bb13','D9','Em7',[['Dm7',2],['G7b9',1]],'C69'],
    RB="Eb6:1 C6:1 Ab5:1 | Eb6:1 F6:1 Eb6:1 | Db6:1 Bb5:1 G5:1 | F5:3 | C6:1 Ab5:1 Eb5:1 | A5:1 C6:1 Eb6:1 | Db6:2 C6:1 | Bb5:3 | B5:1 G#5:1 E5:1 | B5:1 C#6:1 B5:1 | A5:1 F#5:1 D#5:1 | C#5:3 | C5:1 E5:1 G5:1 | Bb5:1 A5:1 F5:1 | E5:1 F5:1 G#5:1 | B5:3",
    RBC=['Ab69','Ab69','Eb13','Eb13','Ab69','F7b9','Bbm9','Eb9','E69','E69','B9','F#m9','C69','F9','Dm9','G13'];
  const SEMI={C:'Db',Db:'D',D:'Eb',Eb:'E',E:'F',F:'F#','F#':'G',G:'Ab',Ab:'A',A:'Bb',Bb:'B',B:'C'}, up1=L=>L.map(c=>{ const f=q=>q.replace(/^([A-G](?:#|b)?)/,m=>SEMI[m]||m); return Array.isArray(c)?c.map(([q,l])=>[f(q),l]):f(c); });
  S.marte=()=>compose({gain:1.55,bpm:172,meter:3,bars:88,key:0,tone:6800,air:11000,title:'Carrossel Amarelo',human:1,seed:261},X=>{
    const pump=(bar,L,o)=>{ o=o||{}; segs(L,3).forEach((list,k)=>{ const b=(bar+k)*3; let u=0; for(const [s,len] of list){ if(!u||len>1) X.put(b+u,'bass',deep(s)+(k%2&&!u?7-(deep(s)>35?12:0):0),.8,.62); u+=len; } for(const q of [1,2]) X.ch(b+q,o.ins||'organ',at([list],q,3),64,.34,(o.v||.17)*(q===1?1:.85),3); if(!o.bare){ X.put(b,'tom',41,.4,.2); X.put(b+1,'hat',60,.2,.13); X.put(b+2,'hat',60,.2,.10); if(k%8===7) X.put(b,'prato',60,1,.08); if(o.rim) X.drum(bar+k,'rim','..x.xx',.11); } }); };
    // it needs a turn to get going
    pump(0,['C69','C69','G7sus4','G7sus4'],{bare:1,v:.13}); X.mel(0,"r:3 | r:1 G5:1 A5:1 | G5:1 F5:1 D5:1 | B4:2 r:1",'bell',.2,{tr:12});
    pump(4,RAC); X.mel(4,RA,'flute',.4); X.mel(4,RA,'bell',.2,{tr:12});
    pump(20,RAC,{rim:1}); glide(X,20,RA,[-3,-7,-10],'pno',.3); X.mel(20,RA,'reed',.3); X.mel(20,"E6:3 | D6:3 | E6:3 | C6:3 | A5:3 | B5:3 | F6:1 E6:1 D6:1 | C6:1 B5:1 A5:1 | E6:3 | C6:3 | C6:3 | F6:3 | E6:3 | B5:3 | A5:2 G#5:1 | E6:3",'flute',.2);
    pump(36,RBC,{ins:'pno',v:.22}); X.mel(36,RB,'str',.4); X.mel(36,RB,'celesta',.26); X.mel(36,RB,'reed',.24); RBC.forEach((c,k)=>wave(X,36+k,RBC,k,'harp',68,.5,.18,[0,2,4,6,5,3])); bow(X,36,RBC,.12,62);
    pump(52,RAC,{rim:1}); X.mel(52,RA,'reed',.4); X.mel(52,RA,'pno',.26); X.mel(52,RA,'bell',.18,{tr:12}); X.mel(52,"C5:3 | E5:3 | E5:3 | F5:3 | A4:3 | G4:3 | A4:3 | C5:3 | C5:3 | E5:3 | C5:3 | Ab4:3 | A4:3 | B4:3 | A4:2 G#4:1 | G4:3",'brass',.16);
    pump(68,up1(RAC),{rim:1}); X.mel(68,RA,'flute',.4,{tr:1}); X.mel(68,RA,'reed',.34,{tr:1}); X.mel(68,RA,'str',.3,{tr:1}); X.mel(68,RA,'bell',.18,{tr:13});
    pump(84,['Db69','D69','Ab7sus4','G7sus4'],{bare:1,v:.14}); X.mel(84,"Ab5:1 F5:1 Db5:1 | A5:1 F#5:1 D5:1 | Ab5:1 Gb5:1 Db5:1 | D5:2 r:1",'bell',.22,{tr:12}); });

  // ---- Montmartre: the blue hour. A pianist in a velvet jacket who writes in the margin of his music "with great astonishment" ----
  S.montmartre=()=>compose({gain:1.25,bpm:76,meter:4,bars:44,key:0,minor:1,tone:5000,air:8800,title:'A Hora Azul',human:1,seed:271},X=>{
    // the hand never changes: a low note, and the same chord twice, a little late
    const lamp=(bar,L,o)=>{ o=Object.assign({v:.2,b:.42,c:60},o); segs(L,4).forEach((list,k)=>{ const b=(bar+k)*4; let u=0; for(const [c,len] of list){ const lo=low(c,2)+(low(c,2)<40?12:0); X.put(b+u,'pno',lo-12,len*.95,o.b); X.put(b+u,'bass',deep(c),len*.8,o.b*.6); X.ch(b+u+1,'pno',c,o.c,.9,o.v,3); if(len>=4) X.ch(b+u+3,'pno',c,o.c,.9,o.v*.86,3); if(o.bow) X.pad(bar+k,c,len,o.bow,59,'str',u); u+=len; } }); };
    // little notes that lean on the big ones
    const lean=(b,m,v,ins)=>{ X.put(b-.11,ins||'pno',m,.1,v*.7); };
    const LA=['Cm','Cm','Cm','Fm','Cm','Cm','G7','Cm'], LB=['Fm','Cm','Fm','Cm','Ab','Fm','G7','Cm'], CA2=['Cm9','Cm9','Abmaj7#11','Fm9','Cm9','Ebmaj9','Fm9','G7sus4'];
    const MA="C5:1 D5:.5 Eb5:.5 F#5:1 G5:1 | F#5:.5 Eb5:.5 D5:1 C5:2 | G5:1 Ab5:.5 G5:.5 F#5:.5 G5:.5 C6:1 | Ab5:1 G5:.5 F5:.5 C5:2 | C6:1 B5:.5 Ab5:.5 G5:1 F#5:1 | G5:.5 F#5:.5 Eb5:1 C5:2 | D5:1 F5:.5 Ab5:.5 G5:.5 F5:.5 D5:1 | C5:3 r:1",
      MB="F5:1 Ab5:1 C6:1 B5:.5 Ab5:.5 | G5:1.5 F#5:.5 Eb5:2 | Ab5:1 C6:1 Eb6:1 D6:.5 B5:.5 | C6:1.5 G5:.5 Eb5:2 | Eb6:1 C6:.5 Ab5:.5 Eb5:1 Ab5:1 | F5:1 G5:.5 Ab5:.5 C6:2 | B5:1 Ab5:.5 F5:.5 D5:1 G5:1 | C5:3 r:1",
      // the bridge is a pavane, for somebody who only existed in a painting
      PV="B4:1.5 E5:.5 G#5:1 F#5:1 | E5:1.5 C#5:.5 E5:2 | F#5:1 G#5:.5 A5:.5 B5:1.5 G#5:.5 | C#6:3 B5:1 | E6:1.5 D#6:.5 B5:1 G#5:1 | A5:1 G#5:.5 F#5:.5 E5:2 | F#5:1 A5:.5 G#5:.5 E5:1 C#5:1 | F#5:2 G5:2", LP=['Emaj9','C#m9','Amaj9','F#m9','G#m7','C#m9','F#m9',[['B7sus4',2],['G7b9',2]]], PL="G#4:4 | G#4:4 | A4:4 | E5:2 A4:2 | F#4:4 | G#4:4 | A4:4 | A4:2 B4:2";
    lamp(0,['Cm','Cm'],{v:.18}); lamp(2,LA); X.mel(2,MA,'pno',.46); for(const [b,m] of [[8+2,79],[16,80],[20,72],[24,84]]) lean(b,m+1,.3);
    lamp(10,LB); X.mel(10,MB,'reed',.44); X.mel(10,MB,'pno',.16,{tr:-12}); for(const [b,m] of [[42,73],[48,81],[56,76]]) lean(b,m,.26,'reed');
    LP.forEach((c,k)=>{ const b=18+k; wave(X,b,LP,k,'harp',64,.5,.24,[0,1,2,3,4,3,2,1]); X.put(b*4,'bass',deep(Array.isArray(c)?c[0][0]:c),1.8,.46); X.put(b*4+2,'bass',deep(Array.isArray(c)?c[1][0]:c)+(Array.isArray(c)?0:7),1.6,.34); }); bow(X,18,LP,.18,59); X.mel(18,PV,'brass',.4); X.mel(22,"r:4 | r:4 | r:4 | D6:2 F6:2",'flute',.24); X.mel(18,PL,'sax',.26,{tr:0});
    LP.forEach((c,k)=>wave(X,26+k,LP,k,'harp',67,.25,.17,[0,1,2,3,4,5,6,7,6,5,4,3,2,3,4,5])); bow(X,26,LP,.24,60); LP.forEach((c,k)=>X.put((26+k)*4,'bass',deep(Array.isArray(c)?c[0][0]:c),3,.48)); X.mel(26,PV,'str',.36); X.mel(26,PV,'flute',.3,{tr:12}); X.mel(26,PL,'brass',.22);
    lamp(34,CA2,{bow:.14}); X.mel(34,MA,'pno',.42); X.mel(34,"r:4 | r:2 G5:1 Eb5:1 | r:4 | r:2 Eb6:1 C6:1 | r:4 | r:2 Bb5:1 G5:1 | r:4 | r:4",'celesta',.22,{tr:12}); lamp(42,['Cm','Cm'],{v:.16}); X.mel(42,"r:2 Eb6:.5 D6:.5 G5:1 | r:4",'celesta',.2); });

  // ---- Bagatelle: an afternoon in the grass. A flute draws a line in the air, the harp fills it with light; and in the middle the man in
  // the crumpled hat hums a maxixe while he tightens a screw: Brazil by way of a Paris piano ----
  S.bagatelle=()=>compose({gain:1.2,bpm:72,meter:3,bars:42,key:7,tone:5800,air:10000,title:'Tarde na Relva',human:1,seed:281},X=>{
    const G1=['Gmaj9','Gmaj9','Em9','Bbmaj9#11'], CF=['Gmaj9','Em9','Cmaj9','A9','Gmaj9','Bm9','Am9','D13'], CG=['Ebmaj9','Bbmaj9','Gm9','C13','Ebmaj9','Abmaj9#11','Am9','D7sus4'];
    const FL="D6:1.25 E6:.25 D6:.25 B5:.25 A5:.5 B5:.5 | G5:.5 A5:.5 B5:.5 D6:1.5 | E6:.75 F#6:.25 E6:.25 D6:.25 B5:.5 G5:1 | A5:.5 Bb5:.5 D6:.5 E6:.5 F6:1",
      TH="B5:1 D6:.5 E6:.5 D6:1 | B5:1.5 A5:.5 G5:1 | E5:.5 G5:.5 B5:1 A5:.5 G5:.5 | C#6:2 B5:1 | D6:1 F#6:.5 E6:.5 D6:1 | F#5:.5 A5:.5 C#6:.5 D6:.5 E6:1 | C6:1 B5:.5 A5:.5 E5:1 | F#5:2 A5:1",
      TG="G5:1 Bb5:.5 D6:.5 F6:1 | D6:1.5 C6:.5 A5:1 | Bb5:.5 D6:.5 F6:1 E6:.5 D6:.5 | E6:2 D6:1 | G5:1 Bb5:.5 D6:.5 G6:1 | Eb6:1 D6:.5 Bb5:.5 G5:1 | C6:1 E6:.5 D6:.5 B5:1 | A5:2 C6:1", LO="G4:3 | G4:3 | G4:3 | E4:2 G4:1 | B4:3 | A4:3 | G4:3 | E4:3";
    const sun=(bar,L,v,o)=>{ o=o||{}; L.forEach((c,k)=>{ const b=bar+k; wave(X,b,L,k,'harp',o.c||64,.25,v,k%2?[9,8,7,6,5,4,3,2,1,2,3,4]:[0,1,2,3,4,5,6,7,8,9,8,7]); X.pad(b,c,3,o.s||.16,62,'str'); if(o.b!==0) X.put(b*3,'bass',deep(c),2.7,.42); if(o.top&&k%2) X.put(b*3+1.5,'celesta',broken(c,88)[k%4],1.4,.18); }); };
    // alone; then the harp answers with everything it has
    X.mel(0,FL.split('|')[0],'flute',.46); X.pad(1,'Gmaj9',3,.12,62,'str'); wave(X,1,['Gmaj9'],0,'harp',62,.125,.2,[0,1,2,3,4,5,6,7,8,9,10,11,12,13,12,11,10,9,8,7,6,5,4,3]); X.mel(1,"r:.5 r:1 D6:1.5",'flute',.3); X.mel(2,FL.split('|').slice(2).join('|'),'flute',.46); X.pad(2,'Em9',3,.14,62,'str'); X.pad(3,'Bbmaj9#11',3,.16,62,'str'); wave(X,3,['Bbmaj9#11'],0,'harp',62,.125,.2,[0,1,2,3,4,5,6,7,8,9,10,11,12,13,12,11,10,9,8,7,6,5,4,3]);
    sun(4,CF,.18,{top:1}); X.mel(4,TH,'flute',.44); X.mel(4,LO,'sax',.22,{tr:0});
    sun(12,CG,.18,{s:.2,c:66}); X.mel(12,TG,'reed',.42); X.mel(12,"Bb4:3 | D5:3 | D5:3 | Bb4:3 | D5:3 | C5:3 | G4:3 | G4:3",'brass',.24);
    // a screw, a hum, a hip that moves by itself
    const mx=['Gmaj9','E7b9','Am9','D13','Gmaj9','E7b9',[['Am9',1.5],['D7b9',1.5]],'G69'], MM="D5:.25 G5:.25 B5:.25 A5:.25 r:.25 G5:.25 F#5:.5 G5:1 | G#5:.25 B5:.25 D6:.25 C6:.25 r:.25 B5:.25 G#5:.5 B5:1 | A5:.25 C6:.25 E6:.25 D6:.25 r:.25 C6:.25 B5:.5 C6:1 | A5:.25 F#5:.25 A5:.25 C6:.25 r:.25 E6:.25 C6:.5 A5:1 | B5:.25 D6:.25 G6:.25 F#6:.25 r:.25 D6:.25 B5:.5 D6:1 | G#5:.25 B5:.25 D6:.25 F6:.25 r:.25 E6:.25 D6:.5 B5:1 | C6:.25 B5:.25 A5:.25 E5:.5 F#5:.25 A5:.5 C6:.5 A5:.5 | B5:.5 G5:.5 r:2";
    for(const z of [0,8]) segs(mx,3).forEach((list,k)=>{ const b=(20+z+k)*3, c=q=>at([list],q,3); [[0,0,.5],[.75,7,.3],[1.5,12,.4],[2.25,7,.3]].forEach(([q,iv,v])=>{ const r=deep(c(q)); X.put(b+q,'bass',r+iv-(r+iv>45?12:0),.6,v); }); for(const [q,v] of [[.25,1],[.75,.8],[1.25,.7],[1.75,1],[2.25,.8],[2.75,.6]]) X.ch(b+q,z?'harp':'pno',c(q),62,.2,.22*v,4); X.drum(20+z+k,'shaker','XooxXoXooxXo',.24); X.drum(20+z+k,'rim','x..x..x..x..',.14); }); X.mel(20,MM,'pno',.42); X.mel(28,MM,'flute',.42); X.mel(28,"D5:3 | D5:3 | C5:3 | C5:3 | B4:3 | B4:3 | C5:1.5 C5:1.5 | B4:3",'reed',.24);
    // the hum goes away over the lawn; the line in the air is still there
    sun(36,['Gmaj9','Ebmaj9','Gmaj9','Ebmaj9','Am9','D7sus4'],.16,{top:1}); X.mel(36,"D6:1.25 E6:.25 D6:.25 B5:.25 A5:.5 B5:.5 | G5:.5 Bb5:.5 D6:2 | D6:1.25 E6:.25 F#6:.25 E6:.25 D6:.5 B5:.5 | Bb5:.5 D6:.5 F6:2 | E6:1.5 D6:.5 B5:1 | A5:3",'flute',.4,{fade:.2}); });

  // ---- before the sun: birds, a stream of harp, strings that climb a stair in the dark and find the light at the top ----
  S.aurora=()=>compose({gain:1.75,bpm:66,meter:3,bars:30,key:2,tone:5200,air:9200,title:'Antes do Primeiro Sol',human:1,seed:291},X=>{
    const CA=['Dmaj9','Bm9','Gmaj9','A7sus4','Em9','F#m7','Gmaj9','A13'], CS=['Dmaj9','Dmaj9','Fmaj9','Fmaj9','Abmaj9','Abmaj9','Bmaj9','Bmaj9','Em9','A13'];
    const UP="A4:3 | B4:2 D5:1 | F#5:3 | E5:2 D5:1 | B4:2 D5:1 | E5:2 F#5:1 | A5:3 | F#5:1.5 E5:1.5", TH="A5:1.5 B5:1.5 | F#5:3 | C6:1.5 D6:1.5 | A5:3 | Eb6:1.5 F6:1.5 | C6:3 | F#6:1.5 G#6:1.5 | D#6:3 | B5:1 D6:1 F#6:1 | E6:3";
    const stream=(b,L,k,v)=>wave(X,b,L,k,'harp',66,.125,v,[0,1,2,3,4,5,6,7,8,9,8,7,6,5,4,3,2,1,2,3,4,3,2,1]), bird=b=>{ if(X.R()<.6){ const q=Math.floor(X.R()*5)*.5, m=[86,88,90,93][Math.floor(X.R()*4)]; X.put(b*3+q,'flute',m,.1,.12); X.put(b*3+q+.125,'flute',m+2,.1,.1); X.put(b*3+q+.25,'flute',m,.22,.11); } };
    for(let k=0;k<4;k++){ stream(k,CA,k,.10); X.pad(k,CA[k],3,.12,64,'str'); bird(k); } X.put(0,'whisper',60,8,.4);
    CA.forEach((c,k)=>{ const b=4+k; stream(b,CA,k,.12); X.pad(b,c,3,.14+k*.012,60,'str'); X.put(b*3,'bass',deep(c),2.6,.4); bird(b); }); X.mel(4,UP,'sax',.42,{tr:-12}); X.mel(4,UP,'str',.2,{tr:-12});
    CA.forEach((c,k)=>{ const b=12+k; stream(b,CA,k,.13); X.pad(b,c,3,.2+k*.012,62,'str'); X.put(b*3,'bass',deep(c),2.6,.5); bird(b); }); X.mel(12,UP,'reed',.34); X.mel(12,UP,'celesta',.22,{tr:12}); X.mel(16,"G5:3 | A5:3 | B5:3 | C#6:3",'flute',.22);
    CS.forEach((c,k)=>{ const b=20+k; stream(b,CS,k,.16); X.pad(b,c,3,.3,62,'str'); X.pad(b,c,3,.16,55,'pad'); X.put(b*3,'bass',deep(c),2.6,.62); X.put(b*3,'sub',low(c,2),2.8,.36); if(k%2===0) X.put(b*3,'prato',60,2,.07); }); X.mel(20,TH,'brass',.26); X.mel(20,TH,'vibe',.3); X.mel(20,TH,'bell',.13,{tr:12}); });

  // ---- the flight: the song of the necklace, grown up, with the whole city under its wings ----
  S.voo3=()=>compose({gain:1.05,bpm:140,meter:3,bars:76,key:2,tone:8200,air:12500,title:'O Voo da Pega',human:1,seed:301},X=>{
    const CA=['Dmaj9','Bm9','Gmaj9#11','Dmaj9','F#m7','Bm9','Em9','A13','Dmaj9','Bm9','Em9','A7sus4','Bm9','F#m7',[['Gmaj9',2],['A13',1]],'D69'], CB=['Fmaj9#11','Fmaj9#11','Abmaj9#11','Abmaj9#11','Bmaj9','Bmaj9','Em9','A13'], CU=CA.map(c=>{ const f=q=>q.replace(/^([A-G](?:#|b)?)/,m=>({D:'E',B:'C#',G:'A','F#':'G#',E:'F#',A:'B'}[m]||m)); return Array.isArray(c)?c.map(([q,l])=>[f(q),l]):f(c); });
    const TA="A5:2 B5:1 | F#5:3 | E5:2 A5:1 | D5:3 | A5:2 B5:1 | D6:2 F#6:1 | E6:3 | D6:1 C#6:1 B5:1 | A5:2 B5:1 | F#5:3 | G5:2 B5:1 | E5:3 | F#5:1 A5:1 D6:1 | C#6:2 A5:1 | B5:1 C#6:1 E6:1 | D6:3",
      TB="C6:2 A5:1 | G5:1 B5:1 E6:1 | Eb6:2 C6:1 | Bb5:1 D6:1 G6:1 | F#6:2 D#6:1 | C#6:1 A#5:1 F#5:1 | G5:1 B5:1 D6:1 | E6:3", TC="F#5:3 | D5:3 | C#5:3 | F#5:2 A5:1 | C#6:3 | B5:3 | B5:2 D6:1 | G5:3 | F#5:3 | D5:3 | D5:3 | A5:3 | B5:3 | E5:3 | D5:2 G5:1 | F#5:3";
    const wing=(bar,L,o)=>{ o=Object.assign({h:.17,s:.24,b:.66,dr:1},o); segs(L,3).forEach((list,k)=>{ const b=bar+k; wave(X,b,L,k,'harp',o.c||66,.25,o.h,k%2?[8,7,6,5,4,3,2,1,2,3,4,5]:[0,1,2,3,4,5,6,7,8,7,6,7]); let u=0; for(const [s,len] of list){ X.pad(b,s,len,o.s,61,'str',u); X.put(b*3+u,'bass',deep(s),Math.min(1.8,len),o.b*(u?.7:1)); u+=len; } if(list.length===1) X.put(b*3+2,'bass',deep(list[0][0])+7,.8,o.b*.6); if(o.dr){ X.put(b*3,'swish',60,.4,.5*o.dr); X.put(b*3+1,'brush',60,.2,.5*o.dr); X.put(b*3+2,'brush',60,.2,.6*o.dr); X.drum(b,'shaker','x.xxx.xxx.xx',.12*o.dr); X.drum(b,'ride','x...x.x.x...',.2*o.dr); X.put(b*3,'kick',0,.2,.36*o.dr); if(k%2) X.put(b*3+2,'tom',45,.4,.16*o.dr); if(k%8===0) X.put(b*3,'prato',60,2,.09*o.dr); } }); };
    wing(0,['Dmaj9','Dmaj9','Gmaj9#11','Gmaj9#11'],{dr:.5,s:.16}); X.mel(2,"r:3 | r:1 F#6:1 G#6:1",'flute',.16);
    wing(4,CA,{dr:.8}); X.mel(4,TA,'flute',.4); X.mel(4,TA,'vibe',.3); wing(20,CA); X.mel(20,TA,'str',.36); X.mel(20,TA,'sax',.44); X.mel(20,TA,'bell',.12,{tr:12}); X.mel(20,TC,'flute',.18,{tr:12});
    wing(36,CB,{c:68,s:.26}); X.mel(36,TB,'reed',.34); X.mel(36,TB,'vibe',.26); wing(44,CB,{c:68,s:.26}); X.mel(44,TB,'str',.34); X.mel(44,TB,'brass',.18); X.mel(44,"E6:3 | D6:3 | G6:3 | F6:3 | A#5:3 | D#6:3 | B5:3 | C#6:3",'flute',.18);
    wing(52,CU,{dr:1.1,s:.26,b:.74}); X.mel(52,TA,'brass',.24,{tr:2}); X.mel(52,TA,'str',.36,{tr:2}); X.mel(52,TA,'vibe',.24,{tr:14}); X.mel(52,TC,'sax',.3,{tr:2});
    wing(68,['Emaj9','C#m9','Amaj9#11','Emaj9','Dmaj9','Bm9','Gmaj9#11','A7sus4'],{dr:.6,s:.2}); X.mel(68,"B5:2 C#6:1 | G#5:3 | F#5:2 B5:1 | E5:3 | A5:2 B5:1 | F#5:3 | E5:2 A5:1 | D5:3",'bell',.3,{tr:12}); X.mel(72,"A5:2 B5:1 | F#5:3 | E5:2 A5:1 | D5:3",'flute',.2); });
});
