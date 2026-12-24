// ===== Marina — the songs of chapter 4: three days in Salvador =====
// An afoxé for the lighthouse, an ijexá for the market, a samba-reggae that rehearses by day and takes the whole hill at night, a calm
// tide with the twelve-beat bell of the old drums under it, a race where the ring of the strokes closes on the first and on the third
// beat of the surdos, a slow afoxé with a raised fourth for the dunes, a choro that says goodbye until the drums come to fetch it.
// The agogô, with its two mouths, goes from one end of the city to the other. The mother's lullaby of chapter 1 comes back in the hammock, and once more
// above the clouds: Marina knows that handwriting. Every tune here is new; the rhythms belong to everybody.
SONGBOOK.more(({S,compose:compose0,trio,block,segs,at,deep,broken,low,mel,chord})=>{
  const MIX={reed:2.2,str:2.2,brass:2.2,organ:2.4,pad:1.4,vox:1.7,harp:1.5}, compose=(o,f)=>compose0(Object.assign({mix:MIX},o),f);
  const up=(L,k)=>{ const N=['C','Db','D','Eb','E','F','Gb','G','Ab','A','Bb','B'], f=q=>q.replace(/^([A-G])(#|b)?/,(m,a,b)=>N[(({C:0,D:2,E:4,F:5,G:7,A:9,B:11})[a]+(b==='#'?1:b==='b'?-1:0)+k+12)%12]); return L.map(c=>Array.isArray(c)?c.map(([q,l])=>[f(q),l]):f(c)); };
  // the nylon guitar and the bass of a bossa, the clave on the rim, a shaker that hardly touches the air
  const bossa=(X,bar,L,o)=>{ o=Object.assign({g:.26,b:.6,d:1,ins:'harp',c:60},o); segs(L,4).forEach((list,k)=>{ const b=(bar+k)*4, odd=(bar+k)&1; let u=0; for(const [j,[c,len]] of list.entries()){ const r=deep(c), nx=deep((list[j+1]||segs(L,4)[(k+1)%L.length][0])[0]), fi=chord(c).iv.includes(6)&&!chord(c).iv.includes(7)?6:7; X.put(b+u,'bass',r,1.4,o.b); if(len>=4){ X.put(b+u+1.5,'bass',r+(r+fi>45?fi-12:fi),.45,o.b*.66); X.put(b+u+2,'bass',r+(r+fi>45?fi-12:fi),1.4,o.b*.86); X.put(b+u+3.5,'bass',nr(r,nx),.45,o.b*.62); } else X.put(b+u+1.5,'bass',nr(r,nx),.45,o.b*.62); u+=len; }
      for(const q of odd?[.5,1.5,3]:[0,1.5,2.5,3.5]) X.ch(b+q,o.ins,at(L,k*4+q,4),o.c,.7,o.g*(q===0||q===1.5?1.1:.9),4);
      if(o.d){ X.drum(bar+k,'rim',odd?'..x..x..':'x..x..x.',.42*o.d); X.drum(bar+k,'shaker','xoxoxoxoxoxoxoxo',.3*o.d); X.drum(bar+k,'kick','x..xx..x',.3*o.d); } }); };
  const nr=(r,n)=>n+(n>r?-1:1);
  // the bells of the ijexá: two low, two high, two low, three high, sixteen steps that never fall where one expects
  const agogo=(X,bar,n,v)=>{ for(let k=0;k<n;k++){ X.drum(bar+k,'agogo','x.x....x.x......',v*1.25,69); X.drum(bar+k,'agogo','....x.x....x.x.x',v*1.3,76); } };
  // the twelve beats of the old bell, over two bars of three
  const sino=(X,bar,n,v)=>{ for(let k=0;k<n;k+=2) X.drum(bar+k,'agogo','x.x.xx.x.x.x',v,72,6); };
  // afoxé: the three hand drums, the beads of the xequerê, a guitar that answers the bells
  const afoxe=(X,bar,L,o)=>{ o=Object.assign({k:1,g:.26,b:.6,c:62,bell:1},o); if(o.bell) agogo(X,bar,L.length,.26*o.k*o.bell); segs(L,4).forEach((list,k)=>{ const b=(bar+k)*4; let u=0; for(const [j,[c,len]] of list.entries()){ const r=deep(c), nx=deep((list[j+1]||segs(L,4)[(k+1)%L.length][0])[0]), fi=chord(c).iv.includes(6)&&!chord(c).iv.includes(7)?6:7, f=r+fi>45?r+fi-12:r+fi; X.put(b+u,'bass',r,.7,o.b); X.put(b+u+.75,'bass',f,.6,o.b*.6); X.put(b+u+1.5,'bass',r,.45,o.b*.7); if(len>=4){ X.put(b+u+2,'bass',f,.7,o.b*.86); X.put(b+u+2.75,'bass',r,.6,o.b*.6); X.put(b+u+3.5,'bass',nr(r,nx),.45,o.b*.66); } u+=len; }
      for(const [q,v] of [[.5,1],[1.25,.8],[1.75,.7],[2.5,1],[3.25,.8],[3.75,.7]]) X.ch(b+q,'harp',at(L,k*4+q,4),o.c,.42,o.g*v,4);
      X.drum(bar+k,'conga','x..x..x.x..x..x.',.5*o.k,53); X.drum(bar+k,'conga','..x..x....x..x.x',.42*o.k,62); X.drum(bar+k,'bongo','....x.xx....x.xx',.3*o.k,69); X.drum(bar+k,'shaker','XoxoXoxoXoxoXoxo',.5*o.k); X.drum(bar+k,'kick','x.....x.x.....x.',.4*o.k); }); };
  // samba-reggae: the surdos (one asks, the deepest one answers on the second beat, the third one weaves between them, all three
  // tuned to the song), the clave of the caixa, the repiques, the timbal. k: how near the drums are
  const olodum=(X,bar,n,k,o)=>{ o=o||{}; const [lo,hi,third]=o.n||[35,40,47]; for(let q=0;q<n;q++){ const b=bar+q, turn=o.turn&&(q%4===3); X.drum(b,'surdo','x.......x.......',.66*k,hi); X.drum(b,'surdo','....X.......X...',.84*k,lo); X.drum(b,'surdo',turn?'......x..x.xx.xx':'......x..x....x.',.5*k,third); X.drum(b,'kick2','....x.......x...',.26*k);
      X.drum(b,'snare',turn?'x..x..x.x.xxxxxx':'x..x..x...x..x..',.4*k); X.drum(b,'snare','.o.oo.oo.o.oo.oo',.24*k); X.drum(b,'bongo','..xx..xx..xx.xxx',.42*k,70); X.drum(b,'conga','x.xx.x.xx.xx.x.x',.34*k,57); if(o.clap) X.drum(b,'clap','x..x..x...x..x..',.3*k); if(o.sh!==0) X.drum(b,'shaker','xoXoxoXoxoXoxoXo',.36*k); } };
  const pads=(X,bar,L,v,c,ins)=>segs(L,X.B).forEach((list,k)=>{ let u=0; for(const [s,len] of list){ X.pad(bar+k,s,len,v,c||60,ins||'pad',u); u+=len; } });
  const LU="E5:1 G5:1 A5:1 | G5:2 E5:1 | D5:2 E5:1 | C5:3 | E5:1 G5:1 A5:1 | G5:2 E5:1 | D5:1 E5:1 G5:1 | C5:3";

  // ---- Farol da Barra: where the bay meets the open sea, an afoxé goes by ----
  const FA="F#5:1.5 A5:.5 E5:1.5 F#5:.5 | D5:1 E5:.5 F#5:1.5 A5:1 | B5:1.5 A5:.5 G#5:1 B5:1 | A5:3 r:.5 G#5:.5 | G#5:1.5 F#5:.5 D#5:1 F#5:1 | G5:1.5 F#5:.5 E5:1 B4:1 | Bb5:1.5 A5:.5 G5:1 D5:1 | E5:2 r:1 F#5:.5 A5:.5",
    FA2="F#5:1.5 A5:.5 E5:1.5 F#5:.5 | D5:1 E5:.5 F#5:1.5 A5:1 | B5:1.5 A5:.5 G#5:1 B5:1 | A5:3 r:.5 B5:.5 | G5:1 F#5:.5 E5:.5 B5:2 | A5:1.5 F#5:.5 G5:1 C#5:1 | D5:3 r:1 | r:4",
    FB="B5:1.5 A5:.5 B5:1 D6:1 | Bb5:2 G5:1 E5:1 | A5:1.5 G#5:.5 A5:1 C#6:1 | C6:2 A5:1 F#5:1 | G5:1 B5:1 D6:1 F#6:1 | E6:1.5 D6:.5 Bb5:2 | A5:1 C#6:1 E6:1 C#6:1 | B5:2 G5:1 F#5:1",
    FC="C#5:4 | F#5:4 | E5:2 F5:2 | E5:4 | C#5:4 | D5:4 | D5:2 E5:2 | C#5:2 D#5:2",
    CFA=['Dmaj9','Dmaj9',[['G#m7b5',2],['C#7b9',2]],'F#m9','B13','Em9',[['Gm6',2],['C9',2]],[['F#m7',2],['B7b9',2]]], CFA2=['Dmaj9','Dmaj9',[['G#m7b5',2],['C#7b9',2]],'F#m9','Em9','A13','D69',[['Em9',2],['A7b9',2]]], CFB=['Gmaj9','C9','F#m9','B7b9','Em9','Gm6','F#m7',[['Em9',2],['A13',2]]];
  S.barra=()=>compose({gain:1.2,bpm:112,meter:4,bars:60,key:2,tone:6400,air:10500,title:'Afoxé do Farol',human:1,seed:411},X=>{
    agogo(X,0,2,.3); afoxe(X,2,['Dmaj9',[['Em9',2],['A13',2]]],{k:.7}); X.mel(0,"r:2 F#6:.5 A6:.5 E6:1 | r:4 | r:2 F#6:.5 E6:.5 B5:1 | r:4",'bell',.24);
    afoxe(X,4,CFA); X.mel(4,FA,'flute',.46); X.mel(4,FC,'vibe',.18); afoxe(X,12,CFA2); X.mel(12,FA2,'flute',.46); X.mel(12,FA2,'vibe',.2); X.mel(18,"r:1 A5:.5 B5:.5 D6:1 F#6:1 | E6:3 r:1",'vibe',.26);
    afoxe(X,20,CFB); X.mel(20,FB,'sax',.5,{tr:0}); pads(X,20,CFB,.24,58); X.mel(20,FB,'vibe',.16,{tr:-12});
    afoxe(X,28,CFA); block(X,28,FA,CFA,'pno',.32,{oct:0}); X.mel(28,FC,'flute',.2,{tr:12});
    // the vibraphone walks along the sea wall
    afoxe(X,36,CFA2); X.mel(36,"A5:.5 C#6:.5 E6:1 D6:.5 C#6:.5 A5:1 | F#5:.5 A5:.5 C#6:.5 E6:1.5 r:1 | D6:.5 B5:.5 G#5:.5 F#5:.5 F5:.5 G#5:.5 B5:1 | C#6:1.5 A5:.5 G#5:1 E5:1 | G5:.5 B5:.5 D6:.5 F#6:1 E6:.5 D6:1 | C#6:.5 B5:.5 A5:.5 G5:.5 F#5:1 G5:1 | A5:2 F#5:1 E5:1 | r:4",'vibe',.38);
    afoxe(X,44,CFB); X.mel(44,FB,'flute',.42); pads(X,44,CFB,.3,58,'str'); X.mel(44,"D5:4 | D5:2 E5:2 | E5:4 | D#5:4 | D5:4 | D5:4 | E5:4 | D5:2 C#5:2",'sax',.24);
    afoxe(X,52,CFA2); X.mel(52,FA2,'flute',.44); X.mel(52,FA2,'bell',.14,{tr:12}); X.mel(52,"C#5:4 | F#5:4 | E5:2 F5:2 | E5:4 | D5:4 | C#5:4 | F#5:4 | r:4",'vibe',.2); });

  // ---- Mercado Modelo: fruit, wet rope and sea ----
  const MA="D5:.5 G5:.5 B5:.75 A5:.25 G5:.5 B5:1 r:.5 | E5:.5 G5:.5 B5:.75 A5:.25 G5:1.5 r:.5 | C6:.5 B5:.5 A5:.75 G5:.25 F#5:.5 E5:.5 F#5:1 | D5:1 F#5:.5 A5:.5 G#5:1.5 r:.5 | G5:.5 B5:.5 E6:.75 D6:.25 B5:.5 G5:1 r:.5 | Eb6:.5 D6:.5 C6:.75 G5:.25 A5:1.5 r:.5 | B5:.5 A5:.5 F#5:.75 D5:.25 G#5:1 B5:1 | A5:.5 C6:.5 B5:.75 A5:.25 F#5:2",
    MA2="D5:.5 G5:.5 B5:.75 A5:.25 G5:.5 B5:1 r:.5 | E5:.5 G5:.5 B5:.75 A5:.25 G5:1.5 r:.5 | C6:.5 B5:.5 A5:.75 G5:.25 F#5:.5 E5:.5 F#5:1 | D5:1 F#5:.5 A5:.5 G#5:1.5 r:.5 | G5:.5 B5:.5 E6:.75 D6:.25 B5:.5 G5:1 r:.5 | Eb6:.5 D6:.5 C6:.75 G5:.25 A5:1.5 r:.5 | A5:.5 C6:.5 B5:.75 A5:.25 F#5:1 A5:1 | G5:3 r:1",
    MB="E6:1 D6:.5 B5:.5 G5:1 E5:1 | D6:1 B5:.5 A5:.5 F#5:2 | C6:1 B5:.5 G5:.5 E5:1 G5:1 | B5:1.5 A5:.5 F5:1 B5:1 | E6:1 D6:.5 B5:.5 G5:1 B5:1 | G5:1 B5:.5 E6:.5 C#6:2 | D6:1 F#5:1 F5:1 G#5:1 | G5:1 C6:1 B5:1 A5:1",
    CMA=['Gmaj9','Em9',[['Am9',2],['D13',2]],[['Bm7',2],['E7b9',2]],'Cmaj9',[['Cm6',2],['F9',2]],[['Bm7',2],['E7b9',2]],[['Am9',2],['D13',2]]], CMA2=['Gmaj9','Em9',[['Am9',2],['D13',2]],[['Bm7',2],['E7b9',2]],'Cmaj9',[['Cm6',2],['F9',2]],[['Am9',2],['D13',2]],'G69'], CMB=['Cmaj9','Bm7','Am9',[['G69',2],['G13',2]],'Cmaj9','C#m7b5',[['Bm7',2],['E7b9',2]],[['Am9',2],['D7sus4',2]]];
  const ijexa=(X,bar,L,o)=>{ o=Object.assign({k:1},o); agogo(X,bar,L.length,.25*o.k); segs(L,4).forEach((list,k)=>{ const b=(bar+k)*4; let u=0; for(const [j,[c,len]] of list.entries()){ const r=low(c,2), nx=low((list[j+1]||segs(L,4)[(k+1)%L.length][0])[0],2); X.put(b+u,'fbass',r,.7,.62); X.put(b+u+.75,'fbass',r+7,.3,.4); X.put(b+u+1.5,'fbass',r+12,.4,.44); if(len>=4){ X.put(b+u+2,'fbass',r+7,.7,.54); X.put(b+u+2.75,'fbass',r,.3,.4); X.put(b+u+3.5,'fbass',nr(r,nx),.4,.46); } u+=len; }
      for(const q of [.5,1.25,2.5,3.25]) X.ch(b+q,'rub',at(L,k*4+q,4),66,.3,q%1===.5?.3:.2,3); X.drum(bar+k,'conga','x..x..x.x..x..xx',.5*o.k,57); X.drum(bar+k,'conga','....x.....x.....',.5*o.k,64); X.drum(bar+k,'shaker','xoXoxoXoxoXoxoXo',.46*o.k); X.drum(bar+k,'kick','x.....x.x.......',.44*o.k); }); };
  S.mercado=()=>compose({gain:1.0,bpm:104,meter:4,bars:52,key:7,tone:7000,air:11500,title:'Ijexá do Mercado',human:1,seed:421},X=>{
    agogo(X,0,2,.26); ijexa(X,2,['Gmaj9',[['Am9',2],['D13',2]]],{k:.8}); X.mel(2,"D6:.5 B5:.5 G5:.5 B5:.5 D6:1 r:1 | C6:.5 A5:.5 F#5:.5 A5:.5 B5:1 r:1",'pan',.26);
    ijexa(X,4,CMA); X.mel(4,MA,'reed',.4); ijexa(X,12,CMA2); X.mel(12,MA2,'reed',.4); X.mel(12,MA2,'flute',.2,{tr:12});
    ijexa(X,20,CMB); X.mel(20,MB,'flute',.42); pads(X,20,CMB,.22,59); X.mel(20,"G5:4 | F#5:4 | E5:4 | D5:2 F5:2 | E5:4 | E5:4 | D5:2 D5:2 | E5:2 G5:2",'vibe',.2);
    ijexa(X,28,CMA); block(X,28,MA,CMA,'pan',.34,{oct:0}); X.mel(28,"B4:4 | D5:4 | E5:2 F#5:2 | D5:2 D5:2 | B4:4 | Eb5:4 | D5:2 D5:2 | C5:4",'sax',.24);
    // the accordion bargains
    ijexa(X,36,CMB); X.mel(36,"G5:.5 E5:.5 B5:.5 D6:.5 G6:1 E6:.5 D6:.5 | F#6:.5 D6:.5 A5:.5 B5:.5 F#5:1 A5:1 | G5:.25 A5:.25 B5:.25 C6:.25 E6:.5 D6:.5 B5:.5 G5:.5 A5:1 | D6:.5 B5:.5 A5:.5 G5:.5 B5:.5 A5:.5 F5:1 | G5:.5 B5:.5 D6:.5 E6:.5 G6:1 D6:1 | E6:.5 C#6:.5 B5:.5 G5:.5 E5:1 G5:1 | F#5:.5 A5:.5 D6:.5 F#6:.5 F6:.5 D6:.5 B5:.5 G#5:.5 | C6:.5 B5:.5 A5:.5 G5:.5 E5:1 F#5:1",'reed',.38);
    ijexa(X,44,CMA2); X.mel(44,MA2,'flute',.38); X.mel(44,MA2,'reed',.3); X.mel(44,MA2,'bell',.12,{tr:12}); });

  // ---- Pelourinho by day: colours all the way up the hill, and somebody practising behind a door ----
  const PA="B5:.75 G5:.25 E5:.5 G5:.5 A5:1 B5:.5 G5:.5 | F#5:1.5 E5:.5 C#5:1 r:1 | B5:.75 G5:.25 E5:.5 G5:.5 B5:1 D6:.5 B5:.5 | A5:2 F#5:1 r:1 | G5:.75 B5:.25 E6:.5 D6:.5 B5:1 G5:1 | A5:.75 F#5:.25 D#5:.5 F#5:.5 A5:1 C6:1 | B5:3 r:1 | A5:1 G5:1 F#5:1 D#5:1",
    PB="D6:1.5 B5:.5 G5:1 B5:1 | C6:1.5 A5:.5 F#5:1 A5:1 | B5:1 G5:.5 E5:.5 D5:1 G5:1 | E5:2 G5:1 A5:1 | E6:1.5 D6:.5 B5:1 G5:1 | F#6:1 E6:1 C#6:1 A5:1 | G5:1 A5:1 B5:1 E6:1 | D#6:2 B5:1 r:1",
    CPA=['Em9','A13','Em9','A13','Cmaj9','B7b9','Em9',[['F#m7b5',2],['B7b9',2]]], CPB=['Gmaj9','D13','Em9','Cmaj9','Cmaj9','A13','Em9','B7b9'];
  const riff=(X,bar,L,v,ins)=>L.forEach((c,k)=>X.arp(bar+k,Array.isArray(c)?c[0][0]:c,[0,2,1,3,2,1,null,2,0,2,1,3,null,2,1,3],.25,ins||'kal',v,68,.4,0));
  const step=(X,bar,L,v)=>segs(L,4).forEach((list,k)=>{ const b=(bar+k)*4; let u=0; for(const [j,[c,len]] of list.entries()){ const r=low(c,2), nx=low((list[j+1]||segs(L,4)[(k+1)%L.length][0])[0],2); X.put(b+u,'fbass',r,.6,v); X.put(b+u+.75,'fbass',r,.3,v*.7); X.put(b+u+1.5,'fbass',r+7,.4,v*.74); if(len>=4){ X.put(b+u+2.5,'fbass',r+12,.4,v*.7); X.put(b+u+3.25,'fbass',r+7,.3,v*.6); X.put(b+u+3.5,'fbass',nr(r,nx),.4,v*.7); } u+=len; } });
  S.pelourinho=()=>compose({gain:1.05,bpm:96,meter:4,bars:48,key:4,minor:1,tone:6200,air:10800,title:'Ladeira das Cores',human:1,seed:431},X=>{
    olodum(X,0,4,.7,{sh:0,turn:1}); riff(X,0,CPA.slice(0,4),.2); X.mel(2,"r:2 B5:.5 G5:.5 E5:1 | r:4",'flute',.24);
    olodum(X,4,8,.82,{turn:1}); riff(X,4,CPA,.16); step(X,4,CPA,.5); X.mel(4,PA,'flute',.44);
    olodum(X,12,8,.82,{turn:1}); riff(X,12,CPA,.14,'rub'); step(X,12,CPA,.5); block(X,12,PA,CPA,'vibe',.3,{oct:0}); X.mel(12,"G5:4 | E5:4 | G5:4 | F#5:4 | E5:4 | D#5:4 | G5:4 | E5:2 D#5:2",'sax',.24);
    olodum(X,20,8,.78,{turn:1}); step(X,20,CPB,.5); pads(X,20,CPB,.26,59); X.mel(20,PB,'pan',.42); X.mel(20,PB,'vox',.12);
    olodum(X,28,8,.82,{turn:1}); riff(X,28,CPA,.16); step(X,28,CPA,.5); X.mel(28,PA,'pan',.4); X.mel(28,PA,'flute',.22,{tr:12});
    olodum(X,36,8,.78,{turn:1}); step(X,36,CPB,.5); pads(X,36,CPB,.3,59); X.mel(36,PB,'flute',.42); X.mel(36,"B4:4 | A4:4 | G4:4 | G4:4 | E5:4 | C#5:4 | B4:4 | F#5:4",'sax',.28);
    agogo(X,20,8,.2); agogo(X,36,8,.22); olodum(X,44,4,.72,{sh:0,turn:1}); riff(X,44,CPA.slice(0,4),.18); });

  // ---- the same hill at night, with every drum awake ----
  const OA="E5:.5 A5:.5 C6:.5 A5:.5 r:.5 A5:.5 C6:.5 D6:.5 | E6:1 D6:.5 C6:.5 A5:1 r:1 | F5:.5 A5:.5 C6:.5 A5:.5 r:.5 A5:.5 C6:.5 D6:.5 | C6:1 B5:.5 G5:.5 E5:1 r:1 | E5:.5 A5:.5 C6:.5 A5:.5 r:.5 A5:.5 C6:.5 D6:.5 | E6:1 G6:.5 E6:.5 D6:1 C6:1 | A5:.5 C6:.5 F6:.5 E6:.5 D6:1 C6:1 | B5:1 G#5:1 A5:2",
    OB="C6:1.5 A5:.5 F5:1 r:1 | D6:1.5 B5:.5 G5:1 r:1 | E6:1.5 C6:.5 G5:1 r:1 | E6:1 D6:.5 C6:.5 A5:1 r:1 | F6:1.5 E6:.5 C6:1 A5:1 | G6:1 F6:.5 E6:.5 D6:1 B5:1 | C6:1 D6:1 E6:2 | E6:3 r:1",
    COA=['Am9','Am9','Fmaj9',[['C69',2],['Em7',2]],'Am9',[['C69',2],['G13',2]],[['Fmaj9',2],['Dm9',2]],[['E7b9',2],['Am9',2]]], COB=['Fmaj9','G13','C69','Am9','Fmaj9','G13',[['Am9',2],['D9',2]],'E7#9'];
  S.olodum=()=>compose({gain:1.05,bpm:96,meter:4,bars:52,key:9,minor:1,tone:7600,air:12500,title:'A Noite Inteira num Tambor',human:1,seed:441},X=>{
    const N=[33,40,45]; olodum(X,0,4,1.0,{turn:1,sh:0,n:N}); X.mel(3,"r:3 E5:.5 G5:.5",'brass',.4);
    olodum(X,4,8,.96,{turn:1,n:N}); step(X,4,COA,.62); X.mel(4,OA,'brass',.44); X.mel(4,OA,'sax',.32,{tr:-12}); riff(X,4,COA,.13);
    agogo(X,12,8,.24); olodum(X,12,8,.96,{turn:1,clap:1,n:N}); step(X,12,COA,.62); X.mel(12,OA,'vox',.4); X.mel(12,OA,'flute',.3); block(X,12,OA,COA,'pan',.2,{oct:0});
    olodum(X,20,8,.98,{turn:1,n:N}); step(X,20,COB,.64); X.mel(20,OB,'vox',.46); pads(X,20,COB,.3,60,'str'); const an="r:2.5 A5:.5 C6:.5 A5:.5 | r:2.5 B5:.5 D6:.5 B5:.5 | r:2.5 C6:.5 E6:.5 C6:.5 | r:2.5 E5:.5 G5:.5 A5:.5 | r:2.5 A5:.5 C6:.5 A5:.5 | r:2.5 B5:.5 D6:.5 F6:.5 | r:2 C6:.5 A5:.5 F#5:1 | G#5:1 B5:1 D6:1 r:1"; X.mel(20,an,'brass',.38);
    // only the drums and the hands
    olodum(X,28,3,1.1,{turn:1,clap:1,n:N}); for(const q of [0,.75,1.5,2,2.5]) for(const [m,v] of [[N[0],.9],[N[1],.8],[N[2],.7]]) X.put(31*4+q,'surdo',m,.4,v); X.drum(31,'snare','x..x..x.x.x.XXXX',.6); X.drum(31,'bongo','x..x..x.x.x.xxxx',.5,72); agogo(X,28,3,.3); X.mel(28,"r:4 | r:2 A5:.5 C6:.5 A5:1 | r:4 | r:2 E5:.5 G5:.5 A5:1",'vox',.34);
    olodum(X,32,8,.96,{turn:1,n:N}); step(X,32,COA,.62); X.mel(32,"A5:.5 C6:.5 E6:.5 G6:.5 E6:.5 C6:.5 A5:1 | r:.5 G5:.5 A5:.5 C6:.5 D6:.5 E6:.5 C6:1 | A5:.5 C6:.5 F6:.5 E6:.5 C6:.5 A5:.5 G5:1 | E6:.5 D6:.5 C6:.5 G5:.5 B5:.5 G5:.5 E5:1 | A5:.25 B5:.25 C6:.5 E6:.5 A6:1 G6:.5 E6:1 | G6:.5 E6:.5 D6:.5 C6:.5 B5:.5 D6:.5 F6:1 | E6:.5 C6:.5 A5:.5 C6:.5 F6:.5 E6:.5 D6:.5 C6:.5 | B5:.5 G#5:.5 F5:.5 G#5:.5 A5:2",'flute',.44); pads(X,32,COA,.22,60);
    agogo(X,40,8,.24); olodum(X,40,8,1.0,{turn:1,clap:1,n:N}); step(X,40,COB,.64); X.mel(40,OB,'vox',.46); X.mel(40,OB,'brass',.3,{tr:-12}); X.mel(40,an,'pan',.34); pads(X,40,COB,.3,60,'str');
    olodum(X,48,4,1.05,{turn:1,sh:0,n:N}); });

  // ---- Porto da Barra: calm water ----
  const TA="F5:1 A5:1 C6:1 | D6:2 C6:1 | A5:1 G5:1 F5:1 | G5:3 | F5:1 A5:1 C6:1 | Eb6:2 D6:1 | Bb5:1 A5:1 G5:1 | A5:3 | D6:1.5 C6:.5 A5:1 | Bb5:2 G5:1 | C6:1.5 Bb5:.5 G5:1 | A5:2 F5:1 | G5:1 A5:1 Bb5:1 | D6:1 C6:1 G5:1 | F5:3 | r:3",
    TB="Db6:2 C6:1 | Ab5:1 F5:1 Eb5:1 | Bb5:2 Ab5:1 | G5:3 | C6:2 Bb5:1 | G5:1 Eb5:1 F5:1 | A5:1.5 Bb5:.5 C6:1 | D6:3",
    CTA=['Bbmaj9','Bbmaj9','Gm9','Cm9','Bbmaj9','Cm9','Ebmaj9','F7sus4','Dm7','Gm9','Cm9','F13','Ebmaj9','F7sus4','Bb69','F7sus4'], CTB=['Gbmaj9','Dbmaj9','Ebm9','Cm9','Abmaj9','Ebmaj9','F13','F7sus4'];
  S.porto=()=>compose({gain:1.4,bpm:100,meter:3,bars:56,key:10,tone:5200,air:9200,title:'Maré Mansa',human:1,seed:451},X=>{
    const wave=(bar,L,v)=>L.forEach((c,k)=>{ const vs=broken(c,62); [0,1,2,3,4,3].forEach((i,q)=>X.put((bar+k)*3+q*.5,'harp',vs[i%4]+12*Math.floor(i/4),Math.min(1.6,(6-q)*.5+.1),v*(q===0?1.2:.85))); }), sea=(bar,n)=>{ for(let q=0;q<n;q+=4) X.put((bar+q)*3,'whisper',60,8,.5); }, bs=(bar,L,v)=>L.forEach((c,k)=>{ const r=deep(c); X.put((bar+k)*3,'bass',r,2.4,v); if(k%2) X.put((bar+k)*3+2,'bass',r+7>45?r-5:r+7,.9,v*.6); });
    sea(0,56); sino(X,4,16,.17); sino(X,28,24,.2); for(let k=4;k<52;k++){ X.drum(k,'conga',k&1?'..x.xx':'x..x..',.34,57); X.drum(k,'shaker','xoxoxo',.3); } wave(0,['Bbmaj9','Bbmaj9','Gm9','F7sus4'],.2); X.mel(2,"F6:1 D6:1 C6:1 | A5:3",'bell',.2);
    wave(4,CTA,.2); bs(4,CTA,.5); X.mel(4,TA,'vibe',.42); pads(X,4,CTA,.16,58);
    wave(20,CTB,.2); bs(20,CTB,.5); X.mel(20,TB,'flute',.42); pads(X,20,CTB,.26,58,'str');
    wave(28,CTA,.17); bs(28,CTA,.5); X.mel(28,TA,'flute',.42); X.mel(28,"D5:3 | F5:3 | D5:3 | Eb5:3 | D5:3 | G5:3 | F5:3 | Eb5:3 | F5:3 | F5:3 | Eb5:3 | C5:3 | D5:3 | Eb5:3 | D5:3 | Eb5:3",'sax',.24); for(let b=28;b<44;b++) X.drum(b,'rim',b&1?'..x.x.':'x..x..',.24);
    wave(44,CTB,.18); bs(44,CTB,.5); block(X,44,TB,CTB,'pno',.28,{oct:0}); X.mel(44,TB,'bell',.14,{tr:12});
    wave(52,['Bbmaj9','Bbmaj9','Gm9','F7sus4'],.18); X.mel(52,"F6:1 D6:1 C6:1 | A5:3 | r:3 | r:3",'bell',.18); });

  // ---- the race: one breath every bar, two strokes ----
  const RA="D5:.5 F#5:.5 A5:.5 B5:.5 A5:1 F#5:1 | E5:.5 G5:.5 B5:.5 D6:.5 C#6:1 A5:1 | D6:.5 C#6:.5 B5:.5 A5:.5 F#5:1 B5:1 | A5:1.5 G5:.5 E5:1 r:1 | D5:.5 F#5:.5 A5:.5 B5:.5 D6:1 F#6:1 | E6:.5 D6:.5 B5:.5 G5:.5 Bb5:1 D6:1 | C#6:.5 B5:.5 A5:.5 G5:.5 F#5:1 E5:1 | D5:3 r:1",
    RB="G5:1 B5:1 D6:1.5 B5:.5 | A5:1 C#6:1 E6:1.5 C#6:.5 | F#6:1 E6:.5 D6:.5 C#6:1 A5:1 | B5:3 r:1 | G5:1 B5:1 E6:1.5 D6:.5 | C#6:1 A5:1 G5:1 E5:1 | F#5:1 A5:1 C6:1 F#6:1 | E6:2 C#6:1 A5:1",
    CRA=['D69','A13','Bm9',[['Em9',2],['A7sus4',2]],'D69',[['Gmaj9',2],['Gm6',2]],[['A13',2],['A7b9',2]],'D69'], CRB=['Gmaj9','A13','F#m7','Bm9','Em9','A13','D13',[['A7sus4',2],['A7b9',2]]];
  const row=(X,bar,L,k)=>{ segs(L,4).forEach((list,q)=>{ const b=(bar+q)*4; let u=0; for(const [c,len] of list){ const r=low(c,2); for(let i=0;i<len*2;i++) X.put(b+u+i*.5,'fbass',r+(i%4===3?7:i%4===2?12:0),.34,.56*(i%2?.72:1)); u+=len; } X.drum(bar+q,'kick2','X.....x.X.......',.5*k); });  olodum(X,bar,L.length,.86*k,{turn:1,n:[38,45,50]}); agogo(X,bar,L.length,.2*k); riff(X,bar,L,.24*k,'rub'); };
  S.prova=()=>compose({gain:0.98,bpm:100,meter:4,bars:44,key:2,tone:7800,air:12500,title:'Braçada',human:1,seed:461},X=>{
    row(X,0,['D69','D69','Gmaj9',[['Em9',2],['A7sus4',2]]],.9); X.mel(2,"D6:.5 B5:.5 G5:.5 B5:.5 D6:1 r:1 | E6:.5 D6:.5 B5:.5 G5:.5 A5:1 r:1",'pan',.3);
    row(X,4,CRA,1); X.mel(4,RA,'pan',.44); X.mel(4,RA,'flute',.22,{tr:12}); row(X,12,CRB,1); X.mel(12,RB,'brass',.42); X.mel(12,RB,'str',.2); pads(X,12,CRB,.24,60);
    row(X,20,CRA,1); X.mel(20,RA,'brass',.4); block(X,20,RA,CRA,'pan',.24,{oct:0}); X.mel(20,"A5:4 | E5:4 | F#5:4 | E5:4 | F#5:4 | D5:2 D5:2 | C#5:4 | F#5:4",'vox',.24);
    // the last twenty strokes, a tone higher
    row(X,28,up(CRB,2),1.05); X.mel(28,RB,'flute',.42,{tr:2}); X.mel(28,RB,'brass',.3,{tr:-10}); pads(X,28,up(CRB,2),.28,60,'str');
    row(X,36,up(CRA,2).slice(0,6).concat([[['Em9',2],['A13',2]],[['A7sus4',2],['A7b9',2]]]),1.05); X.mel(36,RA.split('|').slice(0,6).join('|')+"| r:4 | r:4",'brass',.42,{tr:2}); X.mel(36,RA.split('|').slice(0,6).join('|')+"| r:4 | r:4",'pan',.34,{tr:2}); X.mel(42,"G5:.5 B5:.5 E6:.5 D6:.5 C#6:1 A5:1 | B5:.5 C#6:.5 D6:.5 E6:.5 G6:1 r:1",'brass',.4); });

  // ---- the dunes of Itapuã: a slow afoxé looks for its way ----
  const DA="E5:.5 E5:.25 C#5:.25 E5:.5 F#5:.5 G5:1 E5:1 | D#5:.5 E5:.5 F#5:.5 A5:.5 E5:1.5 r:.5 | A5:.5 A5:.25 F#5:.25 A5:.5 B5:.5 C#6:1 A5:1 | G5:.5 F#5:.5 E5:.5 D#5:.5 E5:1.5 r:.5 | C#6:.5 C#6:.25 A5:.25 C#6:.5 D#6:.5 E6:1 C#6:1 | B5:.5 C#6:.5 A5:.5 F#5:.5 G5:1.5 r:.5 | E5:.5 G5:.5 F#5:.5 E5:.5 C#5:1 B4:1 | A4:3 r:1",
    DB="F#5:1 A5:1 D6:1.5 C#6:.5 | B5:1 A5:.5 F#5:.5 E5:2 | G5:1 B5:1 E6:1.5 D6:.5 | C#6:1 B5:.5 G5:.5 A5:2 | F#6:1 E6:1 D6:1 A5:1 | B5:1 D6:1 G5:1 B5:1 | A5:1 G5:.5 E5:.5 F#5:1 D#5:1 | E5:3 r:1",
    CDA=['A9','A9',[['D69',2],['A9',2]],'Em9','A9','G69',[['Em9',2],['A9',2]],'A9'], CDB=['Dmaj9','Dmaj9','Em9','A13','Dmaj9','Gmaj9',[['Em9',2],['B7b9',2]],'E7sus4'];
  S.dunas=()=>compose({gain:1.25,bpm:100,meter:4,bars:52,key:9,tone:6000,air:9800,title:'Afoxé do Caminho',human:1,seed:471},X=>{
    X.pad(0,'A5',16,.4,57,'reed'); X.mel(0,"r:4 | r:1 E5:.5 G5:.5 A5:2 | r:4 | r:1 C#6:.5 B5:.5 A5:2",'sax',.3); agogo(X,0,2,.24); afoxe(X,2,['A9','A9'],{k:.8});
    afoxe(X,4,CDA,{k:1}); X.mel(4,DA,'reed',.44); afoxe(X,12,CDA,{k:1}); X.mel(12,DA,'reed',.36); X.mel(12,DA,'sax',.32); 
    afoxe(X,20,CDB,{k:1}); X.mel(20,DB,'sax',.42); pads(X,20,CDB,.2,58,'str'); X.mel(20,"r:3 D5:.5 F#5:.5 | A5:2 r:2 | r:3 E5:.5 G5:.5 | A5:2 r:2 | r:3 F#5:.5 A5:.5 | D6:2 r:2 | r:4 | B5:1 A5:1 F#5:1 D5:1",'flute',.24);
    afoxe(X,28,CDA,{k:1}); block(X,28,DA,CDA,'pno',.32,{oct:0}); X.mel(28,DA,'bell',.14,{tr:12});
    afoxe(X,36,CDB,{k:1}); X.mel(36,DB,'reed',.42); X.mel(36,DB,'sax',.24,{tr:12}); afoxe(X,44,CDA.slice(0,7).concat(['A9']),{k:.9}); X.mel(44,DA,'sax',.4); X.mel(44,DA,'reed',.22,{tr:-12}); });

  // ---- the airport: a choro, which is how Brazil says goodbye smiling ----
  const EA="G5:.25 E5:.25 G5:.25 C6:.25 E6:.5 D6:.25 C6:.25 B5:.25 C6:.25 A5:.5 G5:1 | F5:.25 E5:.25 F5:.25 A5:.25 D6:.5 C6:.25 A5:.25 G#5:.25 A5:.25 F5:.5 D5:1 | B4:.25 D5:.25 F5:.25 A5:.25 G5:.5 F5:.25 D5:.25 B4:.5 G5:.5 F5:1 | E5:.25 G5:.25 C6:.25 B5:.25 A5:.5 G5:.5 E5:1 r:1 | C#5:.25 E5:.25 G5:.25 Bb5:.25 A5:.5 G5:.25 E5:.25 C#5:.5 E5:.5 G5:1 | F5:.25 A5:.25 D6:.25 C6:.25 B5:.5 A5:.25 F5:.25 D5:.5 F5:.5 A5:1 | G5:.25 F#5:.25 G5:.25 B5:.25 D6:.5 B5:.25 G5:.25 F5:.25 D5:.25 B4:.5 D5:1 | C5:.5 E5:.5 G5:.5 B5:.5 C6:1 r:1",
    EB="A5:1 C6:.5 E6:.5 D6:.5 C6:.5 A5:1 | G#5:1 B5:.5 E6:.5 D6:.5 B5:.5 G#5:1 | G5:1 B5:.5 D6:.5 C6:.5 B5:.5 G5:1 | F#5:1 A5:.5 C6:.5 B5:.5 A5:.5 F#5:1 | F5:1 A5:.5 C6:.5 E6:.5 D6:.5 C6:1 | E6:.5 D6:.5 C6:.5 A5:.5 G5:1 E5:1 | D5:.5 F5:.5 A5:.5 C6:.5 F6:1 D6:1 | D6:.5 B5:.5 G#5:.5 F5:.5 E5:2",
    CEA=['Cmaj9','Dm9','G13','C69','A7b9','Dm9','G7b9','C69'], CEB=['Am9','E7b9','Gm6','D13','Fmaj9',[['C69',2],['A7b9',2]],'Dm9',[['E7b9',2],['E7#9',2]]];
  const choro=(X,bar,L,k)=>{ segs(L,4).forEach((list,q)=>{ const b=(bar+q)*4; let u=0; for(const [j,[c,len]] of list.entries()){ const r=deep(c), ch=chord(c), th=ch.iv[1], nx=deep((list[j+1]||segs(L,4)[(q+1)%L.length][0])[0]); X.put(b+u,'bass',r,.9,.6*k); X.put(b+u+1,'bass',r+(r+7>45?-5:7),.9,.46*k); if(len>=4){ X.put(b+u+2,'bass',r,.9,.54*k); [th,0,-2].forEach((i,z)=>X.put(b+u+3+z*.25,'harp',r+12+(z===2?nr(r,nx)-r:i),.3,.26*k)); } u+=len; } for(const w of [.5,.75,1.5,1.75,2.5,2.75,3.5,3.75]) X.ch(b+w,'harp',at(L,q*4+w,4),67,.2,(w%1===.5?.26:.15)*k,3); X.drum(bar+q,'pand','XoxxXoxxXoxxXoxx',.5*k); X.drum(bar+q,'conga','....x..x....x...',.4*k,53); X.drum(bar+q,'kick','x...x..xx...x..x',.2*k); X.drum(bar+q,'rim','....x.......x..x',.16*k); }); };
  S.aeroporto=()=>compose({gain:1.2,bpm:88,meter:4,bars:36,key:0,tone:6600,air:11000,title:'Choro de Até Logo',human:1,seed:481},X=>{
    choro(X,0,['C69',[['Dm9',2],['G13',2]]],.8); X.mel(0,"r:2 G5:.5 E5:.5 C5:1 | r:4",'vibe',.24);
    choro(X,2,CEA,1); X.mel(2,EA,'flute',.44); choro(X,10,CEB,1); X.mel(10,EB,'sax',.44); pads(X,10,CEB,.2,58);
    choro(X,18,CEA,.55); olodum(X,18,8,.7,{turn:1,n:[36,43,48]}); agogo(X,18,8,.2); X.mel(18,EA,'reed',.38); X.mel(18,"E5:4 | F5:4 | F5:4 | E5:4 | G5:4 | F5:4 | F5:4 | E5:4",'vibe',.2);
    choro(X,26,CEB.slice(0,7).concat([[['Dm9',2],['G13',2]]]),.55); olodum(X,26,8,.78,{turn:1,n:[33,40,45]}); agogo(X,26,8,.22); X.mel(26,EB.split('|').slice(0,7).join('|')+"| C6:.5 A5:.5 F5:.5 D5:.5 E5:2",'flute',.42); X.mel(26,"C5:4 | D5:4 | Bb4:4 | C5:4 | C5:4 | E5:2 G5:2 | F5:4 | F5:2 B4:2",'sax',.26); choro(X,34,['C69',[['Dm9',2],['G13',2]]],.8); X.mel(34,"G5:.5 E5:.5 G5:.5 B5:.5 C6:2 | r:4",'vibe',.26); });

  // ---- the hammock: the mother's lullaby, with the sea breathing under it ----
  S.noite=()=>compose({gain:1.5,bpm:72,meter:3,bars:20,key:0,tone:4200,air:7400,title:'Rede na Varanda',human:1,seed:491},X=>{
    const C1=['Cmaj9','Am7',[['Dm7',2],['G13',1]],'Cmaj9','Fmaj9',[['Em7',2],['A7',1]],[['Dm7',2],['G7sus4',1]],'C69'], C2=['Abmaj9','Ebmaj9','Fm7','G7sus4','Fmaj9',[['Em7',2],['A7',1]],[['Dm7',2],['Db9',1]],'Cmaj9'];
    const go=(bar,L,v)=>segs(L,3).forEach((list,k)=>{ for(let q=0;q<6;q++){ const c=at(L,k*3+q*.5,3), vs=broken(c,60); X.put((bar+k)*3+q*.5,'harp',vs[[0,2,3,1,2,3][q]],Math.min(1.5,(6-q)*.5+.1),v*(q===0?1.25:.85)); } X.put((bar+k)*3,'bass',deep(list[0][0]),2.6,.42); });
    for(let b=0;b<20;b+=4) X.put(b*3,'whisper',60,9,.6); go(0,['Cmaj9','Fmaj9'],.2); go(2,C1,.2); X.mel(2,LU,'bell',.34,{tr:12}); X.mel(2,LU,'vibe',.26); pads(X,2,C1,.2,58);
    go(10,C2,.2); X.mel(10,"Eb5:1 G5:1 Bb5:1 | Bb5:2 G5:1 | Ab5:1 G5:1 F5:1 | D5:3 | A5:1 C6:1 D6:1 | B5:2 G5:1 | F5:1 E5:1 Eb5:1 | D5:3",'flute',.34); pads(X,10,C2,.26,58,'str'); go(18,['Cmaj9','G7sus4'],.18); X.mel(18,"r:1 G6:1 E6:1 | D6:3",'bell',.18); });

  // ---- over the bay, homewards: the lighthouse from above, and the lullaby answering ----
  S.voo4=()=>compose({gain:1.15,bpm:138,meter:4,bars:48,key:2,tone:7200,air:11800,title:'Por Cima da Baía',human:1,seed:501},X=>{
    const fly=(bar,L,v)=>L.forEach((c,k)=>[0,1,2,3,4,3,2,1].forEach((i,q)=>{ const vs=broken(at([c],q*.5,4),66); X.put((bar+k)*4+q*.5,'harp',vs[i%4]+12*Math.floor(i/4),Math.min(1.2,((q<4?4:8)-q)*.5+.1),v*(q%2?.85:1)); })), beat=(bar,n,k)=>{ if(bar>=28) olodum(X,bar,n,.6*k,{turn:1,n:[38,45,50],sh:0}); agogo(X,bar,n,.2*k); for(let q=0;q<n;q++){ X.drum(bar+q,'conga','x..x..x.x..x..xx',.4*k,57); X.drum(bar+q,'shaker','xoXoxoXoxoXoxoXo',.3*k); X.drum(bar+q,'kick','x..x..x.',.32*k); X.drum(bar+q,'rim',(bar+q)&1?'..x..x..':'x..x..x.',.26*k); } };
    fly(0,['Dmaj9','Gmaj9','Dmaj9','A7sus4'],.22); pads(X,0,['Dmaj9','Gmaj9','Dmaj9','A7sus4'],.3,60,'str'); X.mel(2,"r:2 A5:1 B5:1 | A5:4",'bell',.24);
    fly(4,CFA,.2); bossa(X,4,CFA,{g:.14,d:0}); beat(4,8,1); X.mel(4,FA,'sax',.5); pads(X,4,CFA,.26,60,'str'); fly(12,CFB,.2); bossa(X,12,CFB,{g:.14,d:0}); beat(12,8,1); X.mel(12,FB,'flute',.42); X.mel(12,FB,'str',.34); 
    // the lullaby, in four, with all the sky under it
    const CL=['Dmaj9','Bm9','Em9','A7sus4','Gmaj9','F#m7','Em9','D69'], ML="F#5:2 A5:1 B5:1 | A5:3 F#5:1 | E5:3 F#5:1 | D5:4 | F#5:2 A5:1 B5:1 | A5:3 F#5:1 | E5:1 F#5:1 A5:2 | D5:4";
    fly(20,CL,.2); bossa(X,20,CL,{g:.12,d:0}); beat(20,8,.8); X.mel(20,ML,'bell',.36,{tr:12}); X.mel(20,ML,'vox',.26); pads(X,20,CL,.32,60,'str'); X.mel(20,"D6:4 | C#6:4 | B5:4 | A5:2 B5:2 | D6:4 | E6:2 C#6:2 | B5:4 | A5:4",'flute',.22);
    fly(28,CFB,.2); bossa(X,28,CFB,{g:.14,d:0}); beat(28,8,1); X.mel(28,FB,'sax',.46); X.mel(28,FB,'str',.3,{tr:12}); fly(36,CFA2,.2); bossa(X,36,CFA2,{g:.14,d:0}); beat(36,8,1); X.mel(36,FA2,'flute',.44); X.mel(36,FA2,'sax',.3,{tr:-12}); pads(X,36,CFA2,.3,60,'str');
    fly(44,['D69','Gmaj9','D69','A7sus4'],.22); pads(X,44,['D69','Gmaj9','D69','A7sus4'],.3,60,'str'); X.mel(44,"r:1 F#6:1 A6:1 B6:1 | A6:4 | r:4 | r:4",'bell',.2); });
});
