// ===== Marina — the songs of chapter 5: one day of whispers, told by a jazz group =====
// A piano trio that wakes up on tiptoe, a stride for a castle that is going to fall, a walk round the block with a mute in the
// trumpet, five beats among the drawers of a pharmacy, a trio without a piano in the square, a ballad for an empty street, a big
// band for a room full of people, and a lullaby for two sisters. The tunes are new; one is not: the one from 1893 that everybody
// knows peeps out here and there all day long, and papai always stops before it can be recognised.
SONGBOOK.more(({S,compose:compose0,trio,block,segs,at,deep,broken,low,mel,chord,midi})=>{
  const MIX={brass:2.0,str:2.0,pad:1.3,reed:2.0}, compose=(o,f)=>compose0(Object.assign({mix:MIX,human:1},o),f);
  const pads=(X,bar,L,v,c,ins)=>segs(L,X.B).forEach((list,k)=>{ let u=0; for(const [s,len] of list){ X.pad(bar+k,s,len,v,c||60,ins||'pad',u); u+=len; } });
  // the left hand and the drums of a swing in four: feather on the kick, two and four on the hat, a ride that skips
  const four=(X,bar,n,o)=>{ o=Object.assign({r:1,h:1,k:.5,s:.4},o); for(let q=0;q<n;q++){ const b=(bar+q)*4; for(const [u,v] of [[0,.42],[1,.6],[1.5,.3],[2,.44],[3,.6],[3.5,.3]]) if(o.r) X.put(b+u,'ride',60,.4,v*o.r); for(const u of [1,3]) if(o.h) X.put(b+u,'hat',60,.1,.3*o.h); for(const u of [0,1,2,3]) if(o.k) X.put(b+u,'kick',0,.2,.26*o.k); if(o.s) for(const u of [1.5,2.5,3.5,.5]) if(X.R()<.3) X.put(b+u,'snare',60,.1,.16*o.s); if(o.br){ X.put(b,'swish',60,.4,.5*o.br); X.put(b+2,'swish',60,.4,.45*o.br); X.put(b+1,'brush',60,.2,.6*o.br); X.put(b+3,'brush',60,.2,.6*o.br); } } };
  // a bass that walks: root, a step or a third, the fifth, and a half step into what comes next
  const walk=(X,bar,L,v)=>{ const SG=segs(L,4); SG.forEach((list,k)=>{ let u=0; list.forEach(([c,len],j)=>{ const nx=(list[j+1]||SG[(k+1)%SG.length][0])[0], r=deep(c), nr=deep(nx), iv=chord(c).iv.map(i=>i%12), th=iv.includes(4)?4:3, fi=iv.includes(6)&&!iv.includes(7)?6:7, sv=iv.includes(10)?10:iv.includes(11)?11:9, up=r<38, W=len>=4?(k%2?[0,th,fi,null]:[0,up?fi:fi-12,up?sv:th,null]):[0,null]; for(let q=0;q<len;q++){ const last=q>=len-1, n=last&&len>1?(nr+(((k+j)&1)?1:-1)):r+(W[q]||0); X.put((bar+k)*4+u+q,'bass',Math.max(28,n),.94,v*(q%2?.86:1)); } u+=len; }); }); };
  const comp=(X,bar,L,H,v,o)=>{ o=Object.assign({ins:'pno',c:61,len:.4,n:4},o); segs(L,X.B).forEach((_,k)=>{ const P=H[k%H.length]; for(const [q,d] of P) X.ch((bar+k)*X.B+q,o.ins,at(L,k*X.B+q,X.B),o.c,d||o.len,v*(.86+X.R()*.24),o.n); }); };
  const C1=[[[0,1.2],[1.5]],[[1],[2.5,1.1]],[[0,.8],[2.5]],[[1.5,1.4],[3.5]]], C2=[[[1.5]],[[0,.6],[2.5]],[[1.5],[3]],[[.5]]];

  // ---- home, before breakfast: everybody on tiptoe ----
  { const A="A5:1 C6:.5 A5:.5 G5:1 | F5:1.5 G5:.5 A5:1 | Bb5:1 D6:.5 Bb5:.5 A5:1 | G5:2 r:1 | C6:1 E6:.5 C6:.5 A5:1 | F#5:1 A5:.5 C6:.5 Eb6:1 | D6:1.5 Bb5:.5 G5:1", A1=A+" | E5:2 r:.5 G5:.5", A2=A+" | F5:3",
      B="D6:1.5 C6:.5 Bb5:1 | Db6:1.5 C6:.5 Bb5:1 | C6:1 A5:1 G5:1 | F#5:1 Eb6:1 D6:1 | Bb5:1.5 A5:.5 G5:1 | G5:1 Bb5:1 Db6:1 | C6:1 A5:1 F5:1 | D5:1 E5:1 G5:1",
      LA=['Fmaj9','Dm9','Gm9','C13','Am7','D7b9',[['Gm9',2],['C13',1]]], L1=LA.concat(['C7sus4']), L2=LA.concat(['F69']), LB=['Bbmaj9','Bbm6','Am7','D7b9','Gm9','Eb9','Dm9',[['Gm9',2],['C13',1]]],
      SO="r:.5 A5:.5 C6:.5 E6:.5 D6:.5 C6:.5 | A5:.5 F5:.5 G5:.5 A5:.5 C6:1 | Bb5:.5 A5:.5 G5:.5 Bb5:.5 D6:.5 F6:.5 | E6:.5 D6:.5 Bb5:.5 G5:.5 A5:1 | G5:.5 A5:.5 C6:.5 E6:.5 G6:1 | F#6:.5 Eb6:.5 C6:.5 A5:.5 F#5:1 | G5:.5 Bb5:.5 D6:.5 F6:.5 E6:.5 D6:.5 | C6:1 r:2 | r:.5 C6:.5 F6:1 E6:.5 C6:.5 | D6:1.5 A5:.5 F5:1 | G5:.5 Bb5:.5 A5:.5 G5:.5 D6:1 | Bb5:.5 D6:.5 E6:1 D6:1 | C6:.5 B5:.5 C6:.5 E6:.5 A5:1 | Eb6:.5 D6:.5 C6:.5 A5:.5 F#5:.5 A5:.5 | Bb5:.5 A5:.5 G5:.5 F5:.5 E5:.5 G5:.5 | F5:2 r:1";
    const w=(b,L,o)=>trio(X_,b,L,Object.assign({g:[3],cv:.2,bv:.62,br:.75,ride:.7,c:59,len:.6},o)); let X_;
    S.casa=()=>compose({gain:1.2,bpm:148,meter:3,bars:68,key:5,tone:6400,air:10500,title:'Valsa na Ponta dos Pés',swing:.3,seed:511},X=>{ X_=X;
      w(0,['Fmaj9','Gm9','Am7','C7sus4'],{cv:.22,br:.4,ride:0}); X.mel(0,"C6:.5 r:.5 A5:.5 r:1.5 | D6:.5 r:.5 Bb5:.5 r:1.5 | E6:.5 r:.5 C6:.5 r:1.5 | r:3",'pno',.3);
      w(4,L1); block(X,4,A1,L1,'pno',.4,{oct:0}); w(12,L2); block(X,12,A2,L2,'pno',.36,{oct:0}); X.mel(12,A2,'vibe',.3);
      w(20,LB,{pad:.2}); X.mel(20,B,'sax',.44,{tr:0}); X.mel(20,"A5:3 | G5:3 | E5:3 | C6:3 | D5:3 | F5:3 | E5:3 | Bb5:2 A5:1",'vibe',.18);
      w(28,L2); block(X,28,A2,L2,'pno',.38,{oct:0}); X.mel(28,A2,'sax',.24,{tr:0});
      w(36,L1,{walk:1,cv:.15}); w(44,L2,{walk:1,cv:.15}); X.mel(36,SO,'pno',.42);
      w(52,LB,{pad:.22}); X.mel(52,B,'vibe',.42); X.mel(52,"F5:3 | F5:3 | G5:3 | A5:3 | F5:3 | Db5:3 | F5:3 | Bb4:2 D5:1",'sax',.28,{tr:0});
      // papai begins the song he must not play, and stops
      w(60,L1.slice(0,4),{cv:.16}); X.mel(60,"r:2 C5:.75 C5:.25 | D5:1 C5:1 F5:1 | E5:2 r:1 | r:3",'pno',.44); w(64,['Am7','D7b9',[['Gm9',2],['C13',1]],'C7sus4']); X.mel(64,"C6:1 E6:.5 C6:.5 A5:1 | F#5:1 A5:.5 C6:.5 Eb6:1 | D6:1.5 Bb5:.5 G5:1 | E5:2 r:1",'pno',.38); X.mel(64,"r:3 | r:3 | r:3 | G6:.5 r:.5 E6:.5 r:1.5",'vibe',.22); }); }

  // ---- the girls' room: stride, blocks, and gravity ----
  { const A="F5:.5 G5:.5 Bb5:.5 D6:.5 r:.5 Bb5:.5 G5:1 | Ab5:.5 G5:.5 F5:.5 Ab5:.5 B5:1 G5:1 | C6:.5 D6:.5 Eb6:.5 C6:.5 r:.5 G5:.5 A5:1 | Bb5:.5 A5:.5 G5:.5 A5:.5 Eb5:1 r:1 | F5:.5 G5:.5 Bb5:.5 D6:.5 r:.5 F6:.5 D6:1 | G6:1 F6:.5 Eb6:.5 C6:.5 Bb5:.5 G5:1",
      A1=A+" | F5:1 A5:.5 C6:.5 B5:.5 Ab5:.5 F5:1 | Eb5:.5 G5:.5 Bb5:.5 D6:.5 C6:1 r:1", A2=A+" | D6:.5 C6:.5 A5:.5 F5:.5 Ab5:.5 G5:.5 F5:.5 D5:.5 | Bb5:1 r:.5 F5:.5 Bb5:1 r:1",
      B="F#5:.5 A5:.5 C6:.5 A5:.5 F#6:1 D6:1 | E6:.5 D6:.5 C6:.5 A5:.5 F#5:1 r:1 | F5:.5 G5:.5 B5:.5 G5:.5 F6:1 D6:1 | E6:.5 D6:.5 B5:.5 G5:.5 F5:1 r:1 | E5:.5 G5:.5 Bb5:.5 D6:.5 C6:1 G5:1 | Bb5:.5 C6:.5 D6:.5 E6:.5 G6:1 r:1 | Eb6:.5 D6:.5 C6:.5 A5:.5 G5:1 Eb6:1 | F6:.5 E6:.5 Eb6:.5 D6:.5 C6:.5 A5:.5 F5:1",
      CA=['Bb69','G7b9','Cm9','F13','Bb69',[['Ebmaj9',2],['Ebm6',2]]], L1=CA.concat([[['Dm7',2],['G7b9',2]],[['Cm9',2],['F13',2]]]), L2=CA.concat([[['Cm9',2],['F13',2]],'Bb69']), LB=['D7','D7','G7','G7','C9','C9','F13','F7b9'];
    // the left hand jumps: a low note, a handful of chord
    const stride=(X,bar,L,v,o)=>{ o=o||{}; L.forEach((_,k)=>{ for(let q=0;q<4;q++){ const c=at(L,k*4+q,4), r=deep(c), f=chord(c).iv.includes(7)?7:chord(c).iv.includes(9)&&!chord(c).iv.includes(10)?7:6; if(q%2===0){ const n=q===0||at(L,k*4,4)!==c?r:(r+f>43?r+f-12:r+f); X.put((bar+k)*4+q,'bass',n,.6,v*1.5); X.put((bar+k)*4+q,'pno',n+(n<36?12:0),.4,v*.8); } else X.ch((bar+k)*4+q,'pno',c,57,.26,v*.86,4); } if(o.d!==0){ const b=(bar+k)*4; for(const q of [0,1,2,3]) X.put(b+q,q%2?'brush':'swish',60,.2,(q%2?.7:.4)*(o.d||1)); for(const q of [1.5,3.5]) X.put(b+q,'brush',60,.1,.3*(o.d||1)); if(k%4===3) X.drum(bar+k,'wood','......xx....x...',.26,72); } }); };
    const tumble=(X,bar)=>{ const T="Bb6:.25 A6:.25 G6:.25 F6:.25 Eb6:.25 D6:.25 C6:.25 Bb5:.25 A5:.25 G5:.25 F5:.25 Eb5:.25 D5:.25 C5:.25 Bb4:.25 A4:.25"; X.mel(bar,T,'rub',.3); X.mel(bar,T,'kal',.18); for(const [q,n,v] of [[0,50,.3],[.75,47,.34],[1.5,45,.4],[2.25,43,.46],[3,40,.56]]) X.put(bar*4+q,'tom',n,.5,v); X.put(bar*4+3.5,'wood',60,.2,.5); };
    S.quarto=()=>compose({gain:1.1,bpm:172,meter:4,bars:58,key:10,tone:6600,air:11000,title:'Blocos e Tombos',swing:.26,seed:521},X=>{
      stride(X,0,L1.slice(0,2),.32,{d:.5}); stride(X,2,L1,.34); X.mel(2,A1,'pno',.44); X.mel(2,A1,'rub',.16,{tr:12}); stride(X,10,L2,.34); X.mel(10,A2,'pno',.44); X.mel(10,A2,'sax',.26,{tr:0});
      stride(X,18,LB,.32); X.mel(18,B,'sax',.46,{tr:0}); X.mel(18,"C5:4 | A4:4 | B4:4 | D5:4 | E5:4 | D5:4 | A4:4 | A4:4",'vibe',.18); stride(X,26,L2,.34); X.mel(26,A2,'pno',.44); X.mel(26,A2,'rub',.18,{tr:12});
      // up goes the castle, one floor at a time...
      const UP=['Bb69','Bb69','B69','B69','Cmaj9','Cmaj9']; UP.forEach((c,k)=>{ const b=34+k; X.arp(b,c,[0,1,2,3,null,4,null,5],.5,'pno',.36,62+k*2,.4,4); X.put(b*4,'bass',deep(c),.6,.5); X.put(b*4+2,'bass',deep(c)+7-(deep(c)>38?12:0),.6,.4); X.drum(b,'wood','x...x...x.x.x...',.22+k*.03,70+k*2); X.drum(b,'swish','x...x...',.4); }); pads(X,34,UP,.16,62,'str');
      X.drum(40,'snare','oooooooooxoxxxXX',.36); X.ch(160,'pno','F7b9',62,3.4,.34,4); X.put(160,'bass',29,3,.6); tumble(X,41);
      stride(X,42,L1,.34); block(X,42,A1,L1,'pno',.32,{oct:0}); X.mel(42,A1,'sax',.3,{tr:0}); stride(X,50,L2,.34); X.mel(50,A2,'pno',.44); X.mel(50,A2,'sax',.28,{tr:0}); X.mel(50,A2,'rub',.16,{tr:12}); }); }

  // ---- the street: once round the block, a mute in the trumpet and the shoes of the bass ----
  { const A="G5:1.5 E5:.5 r:.5 G5:.5 A5:.5 G5:.5 | Bb5:1.5 A5:.5 G5:.5 E5:.5 C#5:1 | D5:.5 F5:.5 A5:.5 C6:.5 r:.5 A5:.5 F5:1 | E5:.5 F5:.5 A5:.5 B5:.5 D6:1 r:1 | E6:1 D6:.5 B5:.5 G5:1 E5:1 | Bb5:.5 A5:.5 G5:.5 E5:.5 F5:.5 G5:.5 C#5:1", A1=A+" | D5:.5 E5:.5 F5:.5 A5:.5 C6:1 A5:1 | B5:1 A5:.5 F5:.5 D5:1 r:1", A2=A+" | F5:.5 A5:.5 C6:.5 E6:.5 D6:.5 B5:.5 A5:.5 F5:.5 | G5:1 E5:.5 G5:.5 C5:1 r:1",
      B="C6:1.5 A5:.5 F5:1 E5:1 | F5:.5 Ab5:.5 C6:.5 Eb6:.5 D6:1 Bb5:1 | B5:1.5 G5:.5 E5:1 D5:1 | E5:.5 G5:.5 Bb5:.5 D6:.5 C#6:1 A5:1 | A5:1.5 F5:.5 D5:1 C5:1 | F#5:.5 A5:.5 C6:.5 E6:.5 D6:1 A5:1 | F5:1 A5:1 C6:1 E6:1 | D6:1 B5:1 Ab5:1 F5:1",
      CA=['C69','A7b9','Dm9','G13','Em7',[['A13',2],['A7b9',2]]], L1=CA.concat(['Dm9','G13']), L2=CA.concat([[['Dm9',2],['G13',2]],'C69']), LB=['Fmaj9',[['Fm9',2],['Bb13',2]],'Em7','A7b9','Dm9','D9','Dm9','G7b9'],
      SO="r:.5 G5:.5 A5:.5 C6:.5 E6:.5 D6:.5 C6:.5 A5:.5 | G5:.5 Bb5:.5 C#6:.5 E6:.5 G6:1 r:1 | F6:.5 E6:.5 D6:.5 C6:.5 A5:.5 F5:.5 E5:.5 F5:.5 | A5:.5 B5:.5 D6:.5 F6:.5 E6:1 r:1 | r:.5 B5:.5 D6:.5 G6:.5 F#6:.5 E6:.5 D6:.5 B5:.5 | G5:.5 A5:.5 Bb5:.5 C#6:.5 E6:.5 C#6:.5 Bb5:.5 G5:.5 | F5:1 A5:.5 C6:.5 E6:1 C6:1 | B5:.5 A5:.5 F5:.5 D5:.5 E5:1 r:1 | E6:1 r:.5 D6:.5 E6:.5 G6:.5 r:1 | C#6:.5 D6:.5 E6:.5 G6:.5 Bb6:1 G6:1 | A6:.5 F6:.5 D6:.5 C6:.5 E6:1 r:1 | D6:.5 E6:.5 F6:.5 E6:.5 B5:1 A5:1 | G5:.5 B5:.5 D6:.5 F#6:.5 E6:1 B5:1 | C#6:.5 Bb5:.5 A5:.5 G5:.5 E5:.5 F5:.5 G5:.5 C#5:.5 | D5:.5 F5:.5 A5:.5 C6:.5 B5:.5 G#5:.5 F5:.5 D5:.5 | E5:1 G5:1 C6:1 r:1";
    S.rua=()=>compose({gain:1.15,bpm:164,meter:4,bars:68,key:0,tone:7000,air:11500,title:'Volta no Quarteirão',swing:.27,seed:531},X=>{
      four(X,0,4,{r:.6,s:0}); walk(X,0,['C69','A7b9','Dm9','G13'],.62); X.mel(0,"r:4 | r:2 E6:.5 r:.5 E6:.5 r:.5 | r:4 | r:2 D6:.5 r:.5 D6:.5 r:.5",'vibe',.3);
      four(X,4,16); walk(X,4,L1,.7); walk(X,12,L2,.7); comp(X,4,L1,C1,.24); comp(X,12,L2,C1,.24); X.mel(4,A1,'sax',.6,{tr:0}); X.mel(12,A2,'sax',.6,{tr:0}); X.mel(12,A2,'vibe',.24);
      four(X,20,8,{r:.8}); walk(X,20,LB,.68); comp(X,20,LB,C2,.24); X.mel(20,B,'vibe',.48); X.mel(20,"A5:4 | C6:2 F5:2 | G5:4 | G5:4 | F5:4 | E5:4 | A5:4 | F5:4",'sax',.26,{tr:0}); four(X,28,8); walk(X,28,L2,.7); comp(X,28,L2,C1,.24); X.mel(28,A2,'sax',.58,{tr:0}); X.mel(28,A2,'flute',.2);
      // the vibraphone crosses the street
      four(X,36,16,{r:1.05}); walk(X,36,L1,.72); walk(X,44,L2,.72); comp(X,36,L1.concat(L2),C2,.2); X.mel(36,SO,'vibe',.5);
      four(X,52,8,{r:.8}); walk(X,52,LB,.68); comp(X,52,LB,C1,.24); X.mel(52,B,'sax',.54,{tr:0}); X.mel(52,B,'flute',.24); four(X,60,8); walk(X,60,L2,.7); comp(X,60,L2,C1,.24); block(X,60,A2,L2,'vibe',.3,{oct:0}); X.mel(60,A2,'sax',.54,{tr:0}); }); }

  // ---- the pharmacy: five beats, a cool head and six drawers ----
  { const A="D6:1 r:.5 Bb5:.5 C6:1 A5:1 G5:1 | F5:.5 G5:.5 A5:1 D5:3 | D6:1 r:.5 Bb5:.5 C6:1 D6:1 F6:1 | E6:3 C6:2 | Bb5:1 r:.5 G5:.5 A5:1 F5:1 D5:1 | Eb5:.5 F5:.5 G5:1 Bb5:3 | A5:1 C6:1 Eb6:1 D6:1 F#5:1 | G5:3 r:2",
      B="F6:2 D6:1 Bb5:2 | A5:1 C6:1 D6:3 | Eb6:2 C6:1 G5:2 | F5:1 A5:1 C6:3 | D6:2 Bb5:1 F5:2 | G5:1 Bb5:1 D6:3 | C6:2 A5:1 Eb5:2 | D5:1 F#5:1 A5:3",
      LA=['Gm9','C9','Gm9','C9','Ebmaj9','Cm9',[['Am7b5',3],['D7b9',2]],'Gm9'], LB=['Bbmaj9','F13','Cm9','F13','Bbmaj9','Gm9','Am7b5','D7b9'],
      SO="r:1 G5:.5 A5:.5 Bb5:.5 D6:.5 F6:1 D6:1 | E6:.5 D6:.5 C6:.5 Bb5:.5 G5:1 A5:.5 Bb5:.5 C6:1 | D6:.5 F6:.5 A6:1 G6:.5 F6:.5 D6:1 Bb5:1 | G5:.5 A5:.5 Bb5:.5 C6:.5 E6:2 r:1 | D6:.5 Bb5:.5 G5:.5 F5:.5 Eb5:.5 G5:.5 Bb5:1 D6:1 | Eb6:.5 D6:.5 C6:.5 G5:.5 F5:.5 G5:.5 Bb5:2 | A5:.5 C6:.5 Eb6:.5 G6:.5 F#6:1 Eb6:.5 C6:.5 A5:1 | Bb5:.5 A5:.5 G5:2 r:2";
    // two and three: a drawer that opens, a drawer that shuts
    const bed=(X,b,L,o)=>{ o=Object.assign({v:.24,d:1,ins:'pno',b:.66},o); segs(L,5).forEach((list,k)=>{ const q0=(b+k)*5, c=q=>at([list],q,5), r=deep(c(0)), r2=deep(c(3)); X.put(q0,'bass',r,1.6,o.b); X.put(q0+2,'bass',r+(r>38?-5:7),.8,o.b*.74); X.put(q0+3,'bass',list.length>1?r2:r+12-(r>40?12:0),.8,o.b*.84); X.put(q0+4,'bass',list.length>1?r2+5:r+(r>38?-5:7),.8,o.b*.66); for(const [q,d,v] of [[.5,.3,.8],[1.5,.4,.9],[3,.9,1],[4.5,.3,.7]]) X.ch(q0+q,o.ins,c(q),60,d,o.v*v,4); if(o.d){ for(const [q,v] of [[0,.5],[1,.62],[1.5,.28],[2,.5],[3,.62],[4,.5],[4.5,.28]]) X.put(q0+q,'ride',60,.4,v*o.d); for(const q of [2,4]) X.put(q0+q,'rim',60,.1,.3*o.d); X.put(q0,'swish',60,.4,.5*o.d); X.put(q0+3,'swish',60,.4,.5*o.d); for(const q of [1,2,4]) X.put(q0+q,'brush',60,.2,.42*o.d); X.put(q0,'kick',0,.2,.3*o.d); X.put(q0+3,'kick',0,.2,.24*o.d); if(k%4===3) X.drum(b+k,'wood','.......x.x',.2,79); } }); };
    S.farmacia=()=>compose({gain:1.25,bpm:158,meter:5,bars:50,key:7,minor:1,tone:6000,air:10000,title:'Seis Gavetas em Cinco',swing:.2,seed:541},X=>{
      bed(X,0,['Gm9','C9'],{d:.6}); bed(X,2,LA); X.mel(2,A,'vibe',.52); bed(X,10,LA); X.mel(10,A,'vibe',.46); X.mel(10,"F5:5 | E5:5 | F5:5 | G5:5 | G5:5 | G5:5 | G5:3 C5:2 | D5:5",'sax',.3,{tr:0});
      bed(X,18,LB,{v:.2}); pads(X,18,LB,.2,59); X.mel(18,B,'sax',.5,{tr:0}); X.mel(18,"D5:5 | F5:5 | G5:5 | A5:5 | F5:5 | Bb5:5 | G5:5 | C6:5",'vibe',.18); bed(X,26,LA); X.mel(26,SO,'vibe',.5);
      bed(X,34,LB,{v:.2}); block(X,34,B,LB,'pno',.3,{oct:0}); X.mel(34,B,'vibe',.28); bed(X,42,LA); X.mel(42,A,'sax',.48,{tr:0}); X.mel(42,A,'vibe',.34); }); }

  // ---- the bandstand: saxophone, bass and drums, twelve bars at a time. Without the reed there are two of them, and a hole ----
  { const H="r:.5 A5:.5 D6:.5 A5:.5 F5:.5 D5:.5 r:1 | r:.5 A5:.5 D6:.5 F6:.5 E6:.5 D6:.5 A5:1 | r:.5 A5:.5 D6:.5 A5:.5 F5:.5 D5:.5 F5:.5 G5:.5 | A5:1.5 F5:.5 D5:1 r:1 | r:.5 Bb5:.5 D6:.5 Bb5:.5 G5:.5 D5:.5 r:1 | r:.5 Bb5:.5 D6:.5 F6:.5 E6:.5 D6:.5 Bb5:1 | r:.5 A5:.5 D6:.5 A5:.5 F5:.5 D5:.5 F5:.5 G5:.5 | A5:2 r:2 | E6:1 D6:.5 C6:.5 Bb5:.5 A5:.5 G5:1 | C#6:1 Bb5:.5 A5:.5 G5:.5 E5:.5 C#5:1 | D5:1 r:.5 A5:.5 D6:1 r:1 | r:4",
      L=['Dm9','Dm9','Dm9','D7b9','Gm9','Gm9','Dm9','Dm9','Em7b5','A7b9','Dm9',[['Em7b5',2],['A7b9',2]]],
      S1="r:1 D5:.5 F5:.5 A5:.5 C6:.5 E6:.5 D6:.5 | C6:.5 A5:.5 F5:.5 E5:.5 D5:1 r:1 | r:.5 A5:.5 C6:.5 D6:.5 F6:1 D6:1 | F#6:.5 Eb6:.5 C6:.5 A5:.5 F#5:1 r:1 | G5:.5 Bb5:.5 D6:.5 F6:.5 A6:1 G6:1 | F6:.5 D6:.5 Bb5:.5 G5:.5 E5:1 D5:1 | F5:.5 A5:.5 C6:.5 E6:.5 D6:2 | C6:.5 B5:.5 A5:.5 F5:.5 D5:1 r:1 | Bb5:.5 D6:.5 G6:.5 E6:.5 Bb5:.5 G5:.5 E5:1 | C#6:.5 E6:.5 G6:.5 Bb5:.5 A5:.5 G5:.5 E5:.5 C#5:.5 | D5:1.5 F5:.5 A5:.5 D6:.5 F6:1 | E6:1 Bb5:1 A5:2",
      S2="A6:1 r:.5 F6:.5 D6:.5 A5:.5 r:1 | A6:1 r:.5 F6:.5 D6:.5 A5:.5 F5:1 | E6:.5 F6:.5 E6:.5 D6:.5 C6:.5 A5:.5 G5:.5 F5:.5 | F#5:.5 A5:.5 C6:.5 Eb6:.5 D6:1 C6:1 | Bb5:1 r:.5 D6:.5 G6:1 r:1 | F6:.5 E6:.5 D6:.5 C6:.5 Bb5:.5 A5:.5 G5:.5 F5:.5 | A5:.5 D6:.5 F6:.5 A6:.5 r:1 F6:1 | E6:.5 D6:.5 A5:.5 F5:.5 D5:2 | E5:.5 G5:.5 Bb5:.5 D6:.5 G6:1 E6:1 | C#6:.5 Bb5:.5 G5:.5 E5:.5 A5:1 C#5:1 | D5:1 r:3 | r:4";
    const drums=(X,b,n,o)=>{ o=Object.assign({r:1.1,k:.6,s:.7},o); four(X,b,n,o); for(let k=0;k<n;k++){ if(k%4===3) X.drum(b+k,'snare','..........o.xoxX',.4*(o.s||1)); if((b+k)%12===0) X.put((b+k)*4,'prato',60,2,.2); if(k%2) X.put((b+k)*4+3.5,'kick',0,.2,.42); } };
    S.praca0=()=>compose({gain:1.1,bpm:186,meter:4,bars:24,key:2,minor:1,tone:6000,air:10000,title:'Três Menos Um',swing:.24,seed:550},X=>{ drums(X,0,24,{r:.9,s:.5}); walk(X,0,L,.8); walk(X,12,L,.8);
      // where the tune should be there is only air
      for(const b of [0,2,4,6,12,14,16,18]) X.put(b*4+.5,'swish',60,.4,.5); X.put(8*4,'swish',60,.8,.7); X.put(20*4,'swish',60,.8,.7); X.put(9*4+2,'wood',72,.2,.3); });
    S.praca=()=>compose({gain:1.15,bpm:190,meter:4,bars:72,key:2,minor:1,tone:7400,air:12000,title:'Três no Coreto',swing:.24,seed:551},X=>{ const K=(b,o)=>{ drums(X,b,12,o); walk(X,b,L,.76); };
      K(0); X.mel(0,H,'sax',.62,{tr:0}); K(12); X.mel(12,H,'sax',.62,{tr:0}); X.mel(12,H,'bass',.2,{tr:-24}); K(24,{r:1.2}); X.mel(24,S1,'sax',.62,{tr:0}); K(36,{r:1.25,s:.9}); X.mel(36,S2,'sax',.64,{tr:0});
      // they talk: four bars of drums, four of saxophone, four of drums
      X.drum(48,'snare','x.xoX.oxx.oxX.o.',.5); X.drum(49,'tom','x..x..x.x...x.x.',.5,47); X.drum(50,'snare','oxoxX.x.oxoxX.x.',.5); X.drum(51,'tom','xxx.xxx.x.x.xxxx',.5,43); for(let k=48;k<52;k++) for(const q of [1,3]) X.put(k*4+q,'hat',60,.1,.34);
      drums(X,52,4); walk(X,52,L.slice(4,8),.76); X.mel(52,"D6:.5 F6:.5 G6:1 F6:.5 D6:.5 Bb5:1 | r:.5 G5:.5 Bb5:.5 D6:.5 F6:1 E6:1 | D6:.5 C6:.5 A5:.5 F5:.5 D5:1 F5:1 | A5:1 r:3",'sax',.6,{tr:0});
      X.drum(56,'tom','x...x..x..x.x...',.5,50); X.drum(57,'snare','X.oxX.oxx.x.X...',.5); X.drum(58,'tom','x.x.xx.xx.x.xxx.',.5,45); X.drum(59,'snare','oooooxoxoxxxxxXX',.55); for(let k=56;k<60;k++) for(const q of [1,3]) X.put(k*4+q,'hat',60,.1,.34);
      K(60); X.mel(60,H,'sax',.62,{tr:0}); }); }

  // ---- "back soon" on every door: a ballad with its hands in its pockets ----
  { const A="G5:1.5 Bb5:.5 D6:1 C6:1 | Bb5:1 G5:.5 F5:.5 Eb5:2 | Ab5:1.5 C6:.5 Eb6:1 D6:1 | C6:2 Ab5:1 F5:1 | G5:1.5 Bb5:.5 D6:1 F6:1 | E6:.5 D6:.5 Bb5:.5 G5:.5 E5:2 | F5:1 Ab5:.5 C6:.5 Bb5:1 G5:1 | F5:2 r:2",
      L=['Ebmaj9','Cm9','Fm9','Bb13','Ebmaj9',[['C7b9',4]],[['Fm9',2],['Bb7b9',2]],[['Fm9',2],['Bb13',2]]], B="Eb6:1.5 D6:.5 C6:1 Ab5:1 | Cb6:1.5 Bb5:.5 Ab5:2 | Bb5:1 G5:.5 Bb5:.5 D6:2 | B5:1 A5:.5 F5:.5 D5:2".replace('Cb6','B5'), LB=['Abmaj9','Abm6','Gm7','G7b9'];
    const night=(X,b,l,o)=>{ o=Object.assign({cv:.2,b:.52,br:1},o); segs(l,4).forEach((list,k)=>{ const q0=(b+k)*4; let u=0; for(const [c,len] of list){ X.put(q0+u,'bass',deep(c),len*.9,o.b); if(len>=4) X.put(q0+u+3,'bass',deep(c)+(deep(c)>38?-5:7),.9,o.b*.6); X.ch(q0+u,'pno',c,58,len*.95,o.cv,4); if(len>=4) X.ch(q0+u+2,'pno',c,64,1.8,o.cv*.7,3); u+=len; } if(o.br){ X.put(q0,'swish',60,1,.5*o.br); X.put(q0+2,'swish',60,1,.44*o.br); for(const q of [1,3]) X.put(q0+q,'brush',60,.3,.44*o.br); for(const q of [1.5,3.5]) X.put(q0+q,'brush',60,.2,.2*o.br); } }); };
    S.balada=()=>compose({gain:1.3,bpm:66,meter:4,bars:26,key:3,tone:5200,air:9000,title:'Volto Já',swing:.3,seed:561},X=>{
      night(X,0,['Ebmaj9',[['Fm9',2],['Bb13',2]]],{br:.6}); X.mel(0,"r:2 Bb5:.5 G5:.5 F5:1 | r:4",'pno',.26);
      night(X,2,L); X.mel(2,A,'sax',.56,{tr:0}); night(X,10,LB); X.mel(10,B,'vibe',.36); X.mel(10,"C5:4 | Eb5:4 | F5:4 | F5:4",'sax',.24,{tr:0});
      // somewhere a window is open: a piano tries the tune that nobody wants to say. It stops half way
      night(X,14,['Ebmaj9','Bb13','Bb13',[['Ebmaj9',2],['C7b9',2]]],{cv:.12}); X.mel(14,"r:.5 Bb4:.35 Bb4:.15 C5:1 Bb4:1 Eb5:1 | D5:2 r:.5 Bb4:.35 Bb4:.15 C5:1 | Bb4:1 F5:1 Eb5:2 | r:4",'pno',.38);
      night(X,18,L); X.mel(18,A,'pno',.34,{tr:0}); X.mel(18,"r:4 | r:2 G5:.5 Bb5:.5 C6:1 | r:4 | r:2 D5:.5 F5:.5 Ab5:1 | r:4 | r:2 Bb5:.5 G5:.5 E5:1 | C5:4 | D5:2 Bb4:1 D5:1",'sax',.38,{tr:0}); }); }

  // ---- the light goes on: a big band in a school hall ----
  { const HB="r:3 F5:.5 F5:.5 | G5:1 F5:1 Bb5:2 | A5:3 F5:.5 F5:.5 | G5:1 F5:1 C6:2 | Bb5:3 F5:.5 F5:.5 | F6:1 D6:1 Bb5:2 | A5:1 G5:2 Eb6:.5 Eb6:.5 | D6:1 Bb5:1 C6:2 | Bb5:3 r:1", LH=['F13','Bb69','F13','F13','Bb69','Bb9','Eb69',[['Bb69',2],['F13',2]],'Bb69'],
      A="D6:.5 r:.5 D6:.5 Bb5:.5 r:.5 G5:.5 Bb5:1 | C6:.5 r:.5 C6:.5 A5:.5 r:.5 F5:.5 A5:1 | D6:.5 Db6:.5 C6:.5 Bb5:.5 G5:1 Bb5:1 | A5:.5 C6:.5 Eb6:.5 G6:.5 F6:1 r:1 | F6:.5 r:.5 F6:.5 D6:.5 r:.5 Bb5:.5 D6:1 | Eb6:1 G6:.5 Eb6:.5 Db6:1 Bb5:1", LA0=['Bb69','G7b9','Cm9','F13','Bb9',[['Eb69',2],['Ebm6',2]]], A1=A+" | D6:.5 C6:.5 Bb5:.5 G5:.5 F5:1 G5:1 | A5:.5 Bb5:.5 C6:.5 Eb6:.5 D6:1 r:1", L1=LA0.concat([[['Dm7',2],['G7b9',2]],[['Cm9',2],['F13',2]]]), A2=A+" | F6:.5 D6:.5 C6:.5 Bb5:.5 Eb6:.5 C6:.5 A5:1 | Bb5:1 r:.5 F5:.5 Bb5:1 r:1", L2=LA0.concat([[['Bb69',2],['Cm9',1],['F13',1]],'Bb69']),
      SO="r:.5 F5:.5 Bb5:.5 D6:.5 F6:.5 D6:.5 Bb5:1 | Ab5:.5 B5:.5 D6:.5 F6:.5 Eb6:1 D6:1 | C6:.5 Eb6:.5 G6:.5 F6:.5 Eb6:.5 C6:.5 G5:1 | A5:.5 G5:.5 F5:.5 A5:.5 C6:.5 Eb6:.5 D6:1 | Ab6:1 F6:.5 D6:.5 Bb5:1 r:1 | G6:.5 Eb6:.5 C6:.5 Bb5:.5 Gb5:1 Bb5:1 | A5:.5 C6:.5 F6:.5 D6:.5 B5:.5 Ab5:.5 F5:1 | Eb5:.5 G5:.5 Bb5:.5 D6:.5 C6:1 r:1";
    // the section answers: short, together, on the wrong side of the beat
    const HIT=[[[1.5,.3],[2.5,.3]],[[.5,.3],[3.5,.4]],[[1.5,.3],[2.5,.8]],[[0,.3],[1.5,.3],[3,.6]]];
    const band=(X,b,L,o)=>{ o=Object.assign({r:1.2,k:.9,s:.8,h:1.3},o); four(X,b,L.length,o); walk(X,b,L,.8); comp(X,b,L,C1,.2); for(let k=0;k<L.length;k++){ X.put((b+k)*4+1,'snare',60,.1,.36); X.put((b+k)*4+3,'snare',60,.1,.4); if(o.clap) for(const q of [1,3]) X.put((b+k)*4+q,'clap',60,.1,.4); if(k%4===3) X.drum(b+k,'snare','........x.xoxxXX',.44); } X.put(b*4,'prato',60,2,.3); if(o.hits) segs(L,4).forEach((_,k)=>{ for(const [q,d] of HIT[k%4]) X.ch((b+k)*4+q,'brass',at(L,k*4+q,4),66,d,o.hits,4); }); };
    S.surpresa=()=>compose({gain:1.0,bpm:172,meter:4,bars:69,key:10,tone:8200,air:13000,title:'Trinta Cochichos e um Grito',swing:.25,seed:571},X=>{
      // three knocks, and everybody at once
      X.drum(0,'snare','oooooooxoxoxxxXX',.5); X.drum(0,'kick2','............x...',.7); X.mel(0,HB,'brass',.52); X.mel(0,HB,'sax',.42,{tr:0}); X.mel(0,HB,'brass',.24,{tr:-12}); band(X,1,LH.slice(1),{clap:1}); comp(X,1,LH.slice(1),C2,.18);
      band(X,9,L1); block(X,9,A1,L1,'brass',.32,{oct:0}); band(X,17,L2,{hits:.2}); X.mel(17,A2,'sax',.56,{tr:0}); X.mel(17,A2,'vibe',.24);
      band(X,25,L1,{hits:.24}); X.mel(25,SO,'sax',.62,{tr:0}); band(X,33,L2,{hits:.2}); X.mel(33,A2,'pno',.44); X.mel(33,A2,'pno',.2,{tr:12});
      // only feet, hands and the bass: this is where the statues are made
      four(X,41,8,{r:.7,k:1.2,h:1.6,s:0}); walk(X,41,L1,.84); for(let k=41;k<49;k++){ X.drum(k,'clap','....x..x....x...',.5); X.drum(k,'pand','x.xxx.xxx.xxx.xx',.4); } X.mel(41,"D6:.5 r:.5 D6:.5 Bb5:.5 r:2 | r:4 | D6:.5 Db6:.5 C6:.5 Bb5:.5 G5:1 r:1 | r:4 | F6:.5 r:.5 F6:.5 D6:.5 r:2 | r:4 | D6:.5 C6:.5 Bb5:.5 G5:.5 F5:1 r:1 | r:2 F6:1 F6:1",'vibe',.4);
      band(X,49,L1,{hits:.22,clap:1}); block(X,49,A1,L1,'brass',.3,{oct:0}); X.mel(49,A1,'sax',.5,{tr:0}); band(X,57,L2,{hits:.2,clap:1}); block(X,57,A2,L2,'brass',.32,{oct:0}); X.mel(57,A2,'sax',.52,{tr:0}); X.mel(57,A2,'flute',.24,{tr:0});
      band(X,65,['Bb69','G7b9','Cm9','F13'],{clap:1}); X.mel(65,"F6:1 r:.5 D6:.5 Bb5:1 r:1 | F6:1 r:.5 D6:.5 B5:1 r:1 | G6:.5 F6:.5 Eb6:.5 C6:.5 Bb5:1 G5:1 | A5:1 C6:1 r:2",'brass',.5); X.mel(65,"D6:4 | F5:4 | Eb6:4 | Eb5:2 r:2",'sax',.34,{tr:0}); }); }

  // ---- the lullaby again, in two voices: one of them has only just learned to laugh ----
  { const LU="E5:1 G5:1 A5:1 | G5:2 E5:1 | D5:2 E5:1 | C5:3 | E5:1 G5:1 A5:1 | G5:2 E5:1 | D5:1 E5:1 G5:1 | C5:3", LB="A5:1 C6:1 A5:1 | G5:2 E5:1 | F5:1 E5:1 D5:1 | E5:3 | A5:1 C6:1 D6:1 | C6:2 A5:1 | F5:1 E5:1 D5:1 | C5:3",
      TE="r:1 C6:.5 B5:.5 E6:1 | r:1 D6:1 B5:1 | A5:.5 B5:.5 C6:1 B5:1 | G5:1 E6:1 D6:1 | r:1 C6:.5 B5:.5 E6:1 | r:1 C6:1 A5:1 | B5:1 C6:1 D6:1 | E6:1 D6:1 G5:1", TB="E5:3 | D5:3 | A4:2 B4:1 | B4:2 D5:1 | F5:3 | E5:3 | A4:2 F4:1 | G4:3",
      CA=['Cmaj9','Em7',[['Dm9',2],['G13',1]],'Am9','Cmaj9','Fmaj9',[['Dm9',2],['G13',1]],'C69'], CB=['Fmaj9','Em7',[['Dm9',2],['G13',1]],[['Cmaj9',2],['E7b9',1]],'Fmaj9','Am9',[['Dm9',2],['G7b9',1]],'C69'];
    const soft=(X,b,L,o)=>{ o=Object.assign({v:.2,p:.18},o); L.forEach((_,k)=>{ [0,1,2,3,2,1].forEach((i,q)=>{ const vs=broken(at(L,k*3+q*.5,3),57); X.put((b+k)*3+q*.5,'pno',vs[i%4],1.1,o.v*(q?.8:1.15)); }); const c=at(L,k*3,3); X.put((b+k)*3,'bass',deep(c),2.6,.34); }); pads(X,b,L,o.p,59); };
    S.ninar=()=>compose({gain:1.3,bpm:82,meter:3,bars:34,key:0,tone:5200,air:9000,title:'Canção para Duas Irmãs',seed:581},X=>{
      soft(X,0,CA); X.mel(0,LU,'bell',.44,{tr:12}); X.mel(0,LU,'kal',.2); soft(X,8,CA); X.mel(8,LU,'sax',.42,{tr:0}); X.mel(8,TE,'celesta',.3); soft(X,16,CB,{p:.26}); X.mel(16,LB,'flute',.38); X.mel(16,TB,'sax',.26,{tr:0});
      soft(X,24,CA); block(X,24,LU,CA,'pno',.26,{oct:0}); X.mel(24,TE,'bell',.26); X.mel(24,LU,'flute',.24,{tr:0}); soft(X,32,['Fmaj9','C69'],{v:.14}); X.mel(32,"r:3 | r:1 G6:1 E6:1",'celesta',.26,{fade:.3}); }); }
});
