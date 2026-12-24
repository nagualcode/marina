// ===== Marina — chapter 2: O sonho das estrelas =====
// After the festival Marina falls asleep at the window with Mingau in her lap; the music box turns into a rocket and comes
// down on a planet of floating islands. Four parts of it are scattered: the crank, the golden spring, the music cylinder
// and the star of the lid. In the dream Mingau talks (mostly about breakfast) and the people she knows turn up as aliens.
// The journey: the call (the crash), refusal (she wants to go home), the mentor (Mingau, the giant, Grandma Dune),
// the threshold (the bubble bus), trials (a band without groove, a meditation, singing dunes, a dark dance floor),
// and the way home on the mother's lullaby.
const STORY2=(()=>{
  const say=(w,t)=>A.say(w,t), narr=t=>A.narr(t), wait=s=>A.wait(s), npc=id=>A.npc(id);
  const pick=(id,list)=>list[(A.talked(id)-1)%list.length];
  const port=who=>ALIEN.portrait(who);
  const WHO={
    marina:{name:'Marina',port:'ppl',look:'marina2',col:'#ff5f7e',voice:{o:2,k:'r'}},
    mingau:{name:'Mingau',port:'ppl',look:'mingau',col:'#8a9ab8',voice:{o:2,k:'w'}},
    bolinha:{name:'Bolinha',port:port('bolinha'),col:'#ff7fb0',voice:{o:2,k:'r'}},
    parafuso:{name:'Seu Parafuso',port:port('parafuso'),col:'#5f9aac',voice:{o:1,k:'w'}},
    grave:{name:'Grave',port:port('grave'),col:'#9a6ad0',voice:{o:0,k:'r'}},
    tumtum:{name:'Tum-Tum',port:port('tumtum'),col:'#c47a3a',voice:{o:0,k:'w'}},
    quitute:{name:'Dona Quitute',port:port('quitute'),col:'#5fae5a',voice:{o:1,k:'r'}},
    tuti:{name:'Tuti',port:'ppl',look:'tuti',col:'#e06aa0',voice:{o:2,k:'w'}},
    lili:{name:'Lili',port:'ppl',look:'lili',col:'#3fa4b8',voice:{o:2,k:'r'}},
    vodisco:{name:'Vó Disco',port:'ppl',look:'vodisco',col:'#c05ad0',voice:{o:1,k:'r'}},
    mochibu:{name:'Mochibu',port:'fauna',look:'mochibu',col:'#ff8fb0',voice:{o:2,k:'r'}},
    calmo:{name:'Mestre Calmo',port:port('calmo'),col:'#4f7fd8',voice:{o:-1,k:'r'},mood:'awake'},
    bebe:{name:'Bebezão',port:port('bebe'),col:'#5f8fe8',voice:{o:1,k:'r'}},
    pernalta:{name:'Pernalta',port:port('pernalta'),col:'#e8774a',voice:{o:2,k:'w'}},
    duna:{name:'Vó Duna',port:'ppl',look:'duna',col:'#9a6ad0',voice:{o:1,k:'w'}},
    rosto:{name:'O Rosto que Sonha',port:(c,W,H,o)=>R3.snap(c,0,0,W,H,p=>{ p.rz(-Math.PI/4+.12); PROP2.statueHead(p,A.F.rosto_acordado?1:0,{cilindro_saiu:1},o.t||0); },{s:W*.4,x:W/2,y:H*1.12,el:.14,D:12,dpr:o.dpr}),col:'#9a8072',voice:{o:-1,k:'w'}},
    lux:{name:'DJ Lux',port:port('lux'),col:'#e06ad8',voice:{o:2,k:'w'}},
    volt:{name:'DJ Volt',port:port('volt'),col:'#c8963a',voice:{o:0,k:'w'}},
    narr:{name:'',port:null,col:'#5b3b44',voice:null}};
  const ITEMS={
    frutabolha:{name:'Frutas-bolha',desc:()=>'Uma fruta que flutua. Se eu soltar, ela sobe! O Seu Parafuso quer três, a Pernalta quer uma.'},
    disco:{name:'Disquinho do Groove',desc:()=>'O groove da banda do Tum-Tum, gravado num disquinho. Onde toca, abre porta e acende luz.'},
    paoestrela:{name:'Pão-estrela',desc:()=>'Quentinho e brilhante. Tem gosto de domingo.'},
    manivela:{name:'Manivela',desc:()=>'A manivela da caixinha. Gira pra frente, nunca na direção do bigode.'},
    mola:{name:'Mola de ouro',desc:()=>'A mola que guarda a corda da caixinha. Ficou bem calminha depois da meditação.'},
    cilindro:{name:'Cilindro de música',desc:()=>'O cilindro com os pininhos que tocam a canção da mamãe.'},
    estrela:{name:'Estrela da tampa',desc:()=>'A estrelinha que fica em cima da caixinha. Ela brilha no escuro.'}};
  const ORDER=['manivela','mola','cilindro','estrela','frutabolha','disco','paoestrela'];
  const PARTS=['manivela','mola','cilindro','estrela'];
  const EGGS=10;
  const tod=()=>({tint:null});
  const lantern=()=>false;
  const music=key=>({cratera:A.F.cap2?'voo':'cratera',feira:A.F.groove?'feira':'feira0',jardim:'jardim',deserto:'deserto',piramide:A.F.festa?'piramide':'piramide0'}[key]||'cratera');
  const wipeCol=key=>({cratera:'#2a1852',feira:'#33184f',jardim:'#1f2a5c',deserto:'#4a1c4c',piramide:'#22103f'}[key]||'#2a1852');
  const cant=()=>['Hmm, por ali não dá.','Até no sonho tem lugar onde não se chega.','Não consigo chegar até lá.'][Math.floor(Math.random()*3)];
  const installed=()=>PARTS.filter(k=>A.F['p_'+k]).length;
  const carrying=()=>PARTS.filter(k=>A.has(k));

  // ---------- Mingau knows what comes next (tap on him or on Marina) ----------
  function hint(){ const f=A.F, k=A.here(), n=A.count('frutabolha');
    if(f.cap2) return 'Eu? Falando? Que ideia. Miau.';
    if(installed()===4) return 'Tudo no lugar! Agora é dar corda na caixinha. Na nave, Marina!';
    if(carrying().length&&(installed()+carrying().length===4||k==='cratera')) return f.tele?'Tem peça na mochila! Leva tudo pra nave, lá na Cratera. O tele-transportador encurta o caminho.':'Tem peça na mochila! Leva tudo pra nave, lá na Cratera.';
    if(!f.bolinha1) return 'Aquela bolinha cor-de-rosa não tira o olho da gente. Pergunta pra ela.';
    if(!f.nave_vista) return 'Dá uma olhada na nave, Marina. Vê o que está faltando.';
    if(!f.parafuso_pediu) return 'A Feira Funk fica logo ali, seguindo a trilha. Feira sempre tem oficina.';
    if(!f.groove) return f.grave1?'O bolhônibus só flutua com groove. E o baterista travou... Vai lá dar uma força pro Tum-Tum.':'Tem um ponto de ônibus na feira. Ônibus de bolha! Pergunta pro moço do baixo.';
    if(!S0().seen.jardim) return 'O bolhônibus já flutua! O ponto fica perto da feira.';
    if(!f.mola_dada&&k==='jardim') return 'O gigante azul está com a mola de ouro. Fala baixinho com ele.';
    if(!f.manivela_dada&&n>=3) return 'Três frutas-bolha! Bora trocar com o Seu Parafuso, na feira. De bolhônibus.';
    if(!f.manivela_dada&&n<3&&(!f.pernalta_ok?n<4:true)) return f.pernalta1&&!f.pernalta_ok?'O Seu Parafuso quer três frutas-bolha e a Pernalta quer uma. A árvore-bolha fica no alto do Jardim.':'O Seu Parafuso quer três frutas-bolha. A árvore-bolha fica no alto do Jardim.';
    if(!f.mola_dada) return 'Falta a mola de ouro. O Mestre Calmo, lá no Jardim, está meditando com ela.';
    if(!f.cilindro_saiu){ if(!f.pernalta_ok) return n?'A Pernalta leva a gente pro deserto por uma fruta-bolha. Ela fica perto da placa do Deserto, no Jardim.':'A Pernalta quer uma fruta-bolha. Chacoalha a árvore-bolha, no Jardim.';
      if(!f.duna1) return 'No Deserto Rosa, a senhora da tenda deve saber do cilindro.';
      return 'As dunas cantam quando a gente para em cima delas. A canção da caixinha: amarelo, verde, azul, verde, amarelo... e laranja.'; }
    if(!f.estrela_dada){ if(!f.portao) return A.has('disco')?'A Porta do Ritmo tem um encaixe do tamanho do disquinho do Tum-Tum.':'A Porta do Ritmo quer groove. O Tum-Tum deu um disquinho, lembra?';
      return 'A pista acende quando a gente para num quadrado. Os robôs disseram: primeiro o canto apagado, depois o meio.'; }
    return 'Leva as peças pra nave, na Cratera!'; }
  const S0=()=>A.G.SAVE();
  const think=async()=>{ A.G.M.mode='idle'; const m=npc('mingau'); if(m){ AUDIO.sfx('meow'); await say('mingau',hint()); } else await say('marina','(think) '+T_(hint())); };
  // Mingau goes where she goes
  function follow(e,dt,G){ if(e.hold) return; const m=G.M, d=Math.hypot(m.x-e.x,m.y-e.y); if(d>1.4&&(!e.path||G.t-(e.pt||0)>1.2)){ e.pt=G.t; const W=window.__G, a=Math.atan2(e.y-m.y,e.x-m.x), tx=m.x+Math.cos(a)*.8, ty=m.y+Math.sin(a)*.8; const r=W.findPath(e.x,e.y,tx,ty); if(r&&r.pts.length){ e.path=r.pts; e.spd=d>4?4.4:3; } else if(d>6){ e.x=tx; e.y=ty; } } }

  // ---------- the people of each place ----------
  const P=(id,x,y,o)=>Object.assign({id,look:id,x,y,seed:x*3+y,solid:true,rad:.25},o||{});
  const A2=(id,x,y,draw,o)=>Object.assign({id,x,y,seed:x*3+y,solid:true,rad:.3,draw},o||{});
  function people(key,G){ const f=A.F, L=[], E=G&&G.S&&G.S.entries;
    const mg=E&&(G.M?[G.M.x+.7,G.M.y+.5]:[3,3]);
    L.push({id:'mingau',look:'mingau',x:0,y:0,solid:false,rad:.12,draw:PPL.cat,talk:talkMingau,hz:.5,update:follow,dream:1,placeNear:1});
    if(key==='cratera'){ L.push(A2('bolinha',14.4,7.4,ALIEN.bolinha,{talk:talkBolinha,solid:false,hz:1.6,hr:30,flat:1,dk:2}));
      if(f.cap2){ L.push(A2('bolinha2',12.4,13.4,ALIEN.bolinha,{solid:false,flat:1,dk:2,seed:7})); } }
    if(key==='feira'){ L.push(A2('parafuso',6.4,6.8,ALIEN.parafuso,{talk:talkParafuso,hz:1.7,hr:30,face:[1,1]}));
      L.push(A2('grave',19.4,4.4,ALIEN.grave,{talk:talkGrave,hz:2.4,hr:32,z:.5,flip:true,solid:false,dk:2}),A2('tumtum',21.2,3.4,ALIEN.tumtum,{talk:talkTumtum,hz:1.8,hr:34,z:.5,solid:false,dk:2}));
      L.push(A2('quitute',12.4,6,ALIEN.quitute,{talk:talkQuitute,hz:1.6,hr:28}));
      L.push(P('tuti',15.4,15,{talk:talkTwins,mode:'kite',jelly:1}),P('lili',16.3,15.6,{talk:talkTwins,flip:true}));
      L.push(P('vodisco',13.4,11.4,{talk:talkVoDisco,mode:f.groove?'dance':'idle',seed:4}));
      L.push(P('mochibu',8.6,17.6,{talk:talkMochibu,draw:FAUNA.mochibu,hz:.8}));
      L.push({id:'onibus',x:25.2,y:16.9,solid:false,rad:.6,draw:ALIEN.bus,talk:talkBus,hz:1,hr:40,noturn:1,flat:1});
      if(f.groove) for(const [id,x,y,lk] of [['d1',12.2,12.6,'danca1'],['d2',15.8,10.2,'danca2'],['d3',16.4,12.4,'danca3']]) L.push(P(id,x,y,{look:lk,mode:'dance',solid:false,seed:x})); }
    if(key==='jardim'){ L.push(A2('calmo',7.4,7.4,ALIEN.calmo,{talk:talkCalmo,hz:5.2,hr:70,solid:1.6,rad:1.4,noturn:1}));
      L.push(A2('bebe',15.4,12,ALIEN.bebe,{talk:talkBebe,hz:2.4,hr:40,solid:.8,noturn:1}));
      L.push(A2('pernalta',f.pernalta_ok?24.4:23.4,f.pernalta_ok?19.6:17.6,ALIEN.pernalta,{talk:talkPernalta,hz:2.6,hr:36,flip:true,solid:.5}));
      L.push({id:'onibus',x:2.2,y:18.3,solid:false,rad:.6,draw:ALIEN.bus,talk:talkBus,hz:1,hr:40,noturn:1,flat:1}); }
    if(key==='deserto'){ L.push(P('duna',6.6,7.2,{talk:talkDuna,face:[1,1]})); L.push({id:'baleia2',x:22,y:17.6,solid:false,rad:.1,draw:()=>{},talk:async()=>{ await say('marina','(surprised) Uma baleia de areia! Ela nada nas dunas!'); await A.egg('baleia'); },canTalk:()=>{ const w=npc('baleia'); return !!w&&w.up>.35; },hz:.6,hr:46,noturn:1,flat:1});
      L.push(A2('pernalta',2.4,9.8,ALIEN.pernalta,{talk:talkPernalta,hz:2.6,hr:36,solid:.5})); }
    if(key==='piramide'){ L.push(A2('lux',12.1,8.1,ALIEN.lux,{talk:talkDJ,hz:2.2,hr:30,z:.9,solid:false,dk:1.2}),A2('volt',13.4,8.1,ALIEN.volt,{talk:talkDJ,hz:2.2,hr:30,z:.9,solid:false,dk:1.2}));
      if(f.festa) for(const [id,x,y,lk] of [['d1',7.6,12.6,'danca1'],['d2',16.4,11.2,'danca2'],['d3',15.8,15.6,'danca3'],['d4',8.6,15.8,'vodisco']]) L.push(P(id,x,y,{look:lk,mode:'dance',solid:false,seed:x*2})); }
    return L; }

  // ---------- talks ----------
  async function talkMingau(){ AUDIO.sfx('meow'); const m=npc('mingau'); if(m) FX.heart(m.x,m.y,1); await say('mingau',hint()); }
  async function talkBolinha(){ const f=A.F;
    if(!f.bolinha1){ f.bolinha1=1; await say('bolinha','Oi! Oi! Você caiu do céu! Eu vi! Fez assim: fiuuuu... PUF!'); await say('marina','Oi! Eu sou a Marina. E este é o Mingau. A nossa nave perdeu umas peças...');
      await say('bolinha','Peças brilhantes! Choveram peças! Uma rolou pra *Feira Funk*, seguindo a trilha. As outras voaram longe: pro *Jardim dos Gigantes*, pro *Deserto Rosa* e pra *Pirâmide do Ritmo*!');
      await say('bolinha','Mas só se chega lá de *bolhônibus*... ou de pernas compridas!'); await say('mingau','Ótimo. Eu tenho pernas curtas e nenhum dinheiro.'); return; }
    if(A.talked('bolinha3')===3){ const b=npc('bolinha'); await say('bolinha','Quer ver o meu truque? Eu fecho o olho e... SUMI!'); if(b){ b.hidden=true; AUDIO.sfx('pop'); await wait(1.2); b.hidden=false; AUDIO.sfx('pop'); } await say('marina','(happy) Você estava aí o tempo todo!'); await say('bolinha','Shhh! Não conta pra ninguém.'); return A.egg('bolinha'); }
    if(f.cap2) return say('bolinha',pick('bol2',['Você vai voltar? Promete? Traz aquele gato que fala!','A sua nave cantou tão bonito que eu chorei de um olho só.']));
    return say('bolinha',pick('bol',['Você tem cheiro de planeta azul!','Eu tenho um olho só, mas vejo o dobro.','Aqui na cratera chove meteoro de morango. Uma vez por ano.','O seu gato fala? O meu peixe canta. Desafinado.'])); }
  async function talkParafuso(){ const f=A.F, n=A.count('frutabolha');
    if(f.manivela_dada) return say('parafuso',pick('par2',['E a manivela? Girando bem? Pra frente, nunca na direção do bigode!','Com três frutas-bolha eu fiz um suco que me deu ideia pra um robô novo.','Parafuso, porca, arruela... e paciência, que é a peça mais cara.']));
    if(!f.parafuso1){ f.parafuso1=1; await say('parafuso','Bzzz! Freguesa nova! Bem-vinda à Oficina do Parafuso. Se não tem aqui, é porque ainda não inventaram. Ou porque eu perdi.');
      await say('marina','(surprised) O senhor parece muito o Seu Prego, lá da minha vila...'); await say('parafuso','Prego? Nunca ouvi falar. Bigode de robô é tudo igual.'); }
    if(n>=3){ await say('marina','(happy) Três frutas-bolha, Seu Parafuso! Fresquinhas, flutuando!'); A.take('frutabolha',3); await say('parafuso','Que perfume de bolha! Negócio fechado.'); f.manivela_dada=1; await A.give('manivela'); await say('parafuso','Gira pra frente, nunca na direção do bigode. Repete comigo!'); await say('marina','Pra frente, nunca na direção do bigode!'); return; }
    if(!f.parafuso_pediu){ f.parafuso_pediu=1; await say('marina','A minha nave perdeu a *manivela*. Uma pecinha de ouro, de girar...'); await say('parafuso','Esta aqui? Caiu do céu hoje cedo, quase no meu bigode. Pode ficar com ela... por *três frutas-bolha*.');
      await say('marina','(think) Fruta-bolha? Laranja não serve?'); await say('parafuso','Laranja? Que fruta mais estranha. Aqui é fruta-bolha! Dá lá no *Jardim dos Gigantes*. Três! Nem duas e meia, nem quatro menos uma.'); return; }
    return say('parafuso',pick('par1',['Três frutas-bolha, terráquea. Nem duas e meia, nem quatro menos uma.','Esta semana: promoção de porca. Leve dez, pague dez.','Meu bigode é minha ferramenta mais antiga. É de lã de aço.'])); }
  async function talkGrave(){ const f=A.F;
    if(f.groove) return say('grave',pick('gra2',['Agora sim! O bolhônibus te espera no ponto. Próxima parada: Jardim dos Gigantes.','O baixo é o coração da banda. A bateria é o pé. E o pé estava dormindo.','Quando a gente toca, até as bolhas dançam. Olha lá.']));
    if(!f.grave1){ f.grave1=1; await say('grave','E aí, pequena terráquea. Quer ir pro Jardim? O bolhônibus vai... quando tiver groove.'); await say('marina','Groove?');
      await say('grave','O bolhônibus flutua no ritmo. Sem música, ele murcha. E a nossa banda... travou. O Tum-Tum enguiçou num compasso só.'); return; }
    return say('grave','Fala com o Tum-Tum. Ele precisa de alguém que mostre um groove novo.'); }
  async function talkTumtum(){ const f=A.F;
    if(f.groove&&A.talked('tumsolo')===3){ await say('tumtum','Quer ouvir o meu solo? Segura o chapéu!'); for(let k=0;k<12;k++){ AUDIO.note(['kick2','snare','tom','ohat'][k%4],[60,60,43+k,60][k%4],.8); await wait(.11); } AUDIO.note('ohat',60,1); await say('marina','(surprised) Uau! Doze braços? Não... eram quatro!'); return A.egg('tumsolo'); }
    if(f.groove) return say('tumtum',pick('tum2',['BUM-TSS-TUM-PÁ! Obrigado, terráquea! Tum-PÁ!','Com quatro braços eu toco quatro tambores. E coço quatro narizes.','Leva o disquinho! Onde ele toca, abre porta, acende luz, enche bolha!']));
    if(!f.tumtum1){ f.tumtum1=1; await say('tumtum','Tum-tum-PÁ. Tum-tum-PÁ. Tum-tum-PÁ. Tum-tum... PÁ? Não consigo sair desse compasso!'); }
    const go=await A.ask('marina','Quer ajuda? Eu toco um pedacinho, você repete. Ou ao contrário!',['Vamos tocar!','Agora não']); if(go!==0) return;
    await say('tumtum','Eu toco, você repete! Bumbo, caixa e prato. Tum, PÁ e TSS!'); const ok=await MINI2.rhythm(); if(!ok){ await say('tumtum','Tum... tum... Quase! Quando quiser, a gente tenta de novo.'); return; }
    f.groove=1; await MINI2.party('feira'); await say('tumtum','BUM-TSS-TUM-PÁ! Voltou! O groove voltou!'); await say('grave','Aí sim! O bolhônibus já está cheio de groove. Pode subir, terráquea!');
    await say('tumtum','Toma, leva esse disquinho. Tem o nosso groove gravado. Onde ele toca, abre porta, acende luz, enche bolha!'); await A.give('disco'); }
  async function talkQuitute(){ const f=A.F;
    if(!f.quitute1){ f.quitute1=1; await say('quitute','Marina, meu bem! Prova esse pão-estrela... ah, não, esse é o meu. Mas tem outro!'); await A.give('paoestrela');
      await say('marina','(surprised) A senhora parece a Dona Broa!'); await say('quitute','Broa? Que nome lindo. Parece nome de pão.'); return; }
    return say('quitute',pick('qui',['Pão-estrela, pão-cometa, pão-de-lua... e pão-duro é o Seu Parafuso.','O segredo da massa é a gravidade baixa. Cresce que é uma beleza.','Com quatro braços eu sovo, asso, embrulho e ainda dou tchau.'])); }
  async function talkTwins(){ const f=A.F, k=A.talked('twins');
    if(k===1) { await say('tuti','Olha a nossa pipa-água-viva! Ela voa sozinha, mas a gente segura pra ela não ir embora.'); return say('lili','Você caiu do céu? Que sorte! A gente só cai da cama.'); }
    if(k===2) return say('lili','Se você for no Jardim, fala com o Mestre Calmo. Ele sabe tudo. Mas fala baixinho, que ele está meditando.');
    if(k===3){ const t=npc('tuti'); if(t) t.kiteFly=A.G.t; AUDIO.sfx('wind'); await say('tuti','EPA! A pipa escapou! ... Ufa, voltou. Ela sempre volta.'); A.egg('pipa'); return; }
    return say(k%2?'tuti':'lili',pick('tw',['A gente é gêmeo. Eu sou o mais velho por três segundos.','Quando a pipa-água-viva fica com fome, ela come nuvem.','Você tem antena? Não? Como você escuta as estrelas?'])); }
  async function talkVoDisco(){ const f=A.F, v=npc('vodisco');
    if(!f.groove) return say('vodisco',pick('vd0',['Sem música não tem dança. E sem dança, meus joelhos enferrujam.','Na minha época a gente dançava até o planeta girar mais rápido.']));
    const done=!!S0().eggs.danca; if(A.talked('vodisco2')===1) await say('vodisco','Dança comigo, terráquea! Eu faço o passinho, você repete. Um pra cá, um pra lá!');
    const go=await A.ask('vodisco',done?pick('vd1',['Uh! Ah! Mais uma rodada?','Dança é que nem sonho: ninguém precisa entender, só sentir. Vamos?']):'Pronta pra pista?',['Dançar!','Agora não']); if(go!==0) return say('vodisco','A pista não foge. Eu é que rebolo.');
    const ok=await MINI2.dance(); if(!ok) return say('vodisco','Joelho mole, coração firme! Volta quando quiser.'); if(v) FX.heart(v.x,v.y,2); await say('vodisco','(happy) Isso! Você tem groove no pé!'); if(!done) await A.egg('danca'); }
  async function talkMochibu(){ const k=A.talked('mochibu2');
    if(k===3){ await A.egg('mochibu2'); return say('mochibu','Psiu... eu também estou sonhando. Ou será que você está no meu sonho? Oinc.'); }
    return say('mochibu',pick('mo2',['Oinc! Correio Intergaláctico! Já entreguei carta em oito ilhas... agora em oito planetas!','Trem, barco, balão, foguete... Pra porquinho carteiro, tudo é caminho.','Se chegar carta da sua mãe, eu entrego primeiro. Prometo.'])); }
  async function talkBus(){ const f=A.F; if(!f.groove) return say('marina','(sad) O bolhônibus está murcho... Sem groove, ele não flutua.'); return say('marina','O bolhônibus! Fica no ponto me esperando.'); }
  async function talkCalmo(){ const f=A.F, c=npc('calmo');
    if(f.mola_dada) return say('calmo',pick('cal2',['Quando o vento passa entre os meus dedos, eu escuto o planeta.','Você respira bem para alguém tão pequeno.','O deserto canta. Escute com os pés.']));
    if(!f.calmo1){ f.calmo1=1; await narr('O gigante está de olhos fechados. Respira devagar... muito devagar.'); await say('marina','(whisper) Com licença, senhor gigante?'); if(c) c.mode='awake';
      await say('calmo','Shhh... Respire comigo, pequena. Inspire... e solte.'); await say('marina','(surprised) A mola de ouro da minha nave... está na sua bolha!');
      await say('calmo','Ela caiu do céu no meio da minha meditação. Ficou tão tranquila aqui... Eu devolvo, se você me acompanhar em três respirações.'); }
    const go=await A.ask('calmo','Respira comigo?',['Respirar','Depois']); if(go!==0){ if(c) c.mode='idle'; return; }
    await narr('Toque e segure para encher a bolha de ar. Solte para esvaziar. Acompanhe a respiração do gigante.'); const ok=await MINI2.breath(); if(!ok){ await say('calmo','Sem pressa. A respiração espera por você.'); if(c) c.mode='idle'; return; }
    f.mola_dada=1; await say('calmo','Muito bem. Quem respira com calma encontra o caminho.'); await A.give('mola');
    await say('calmo','O *cilindro* foi parar no *Deserto Rosa*, na boca do Rosto que Sonha. Só a *Pernalta* atravessa as dunas. E ela adora fruta-bolha.'); if(c) c.mode='idle'; }
  async function talkBebe(){ const b=npc('bebe');
    if(A.has('paoestrela')){ await say('marina','Quer um pedacinho de pão-estrela?'); A.take('paoestrela'); AUDIO.sfx('nham'); if(b) FX.heart(b.x,b.y,3); await say('bebe','NHAM! Bubu... GOSTOSO! Bolha! Bolha!'); return A.egg('bebe'); }
    return say('bebe',pick('beb',['Bubu! Bolha!','Ihihi! (sopra uma bolha do tamanho da Marina)','Mamã... papá... MINGAU!'])); }
  async function talkPernalta(){ const f=A.F, here=A.here();
    if(here==='deserto') return say('pernalta','Quando quiser voltar pro Jardim, é só subir. Sem cócegas no pescoço!');
    if(f.pernalta_ok) return say('pernalta','Sobe quando quiser. Placa do Deserto, ali na beira do jardim. Sem cócegas!');
    if(!f.pernalta1){ f.pernalta1=1; await say('marina','(surprised) Uma ave de pernas compridas... e de tênis!'); await say('pernalta','Hmpf. Ninguém atravessa as dunas cantantes a pé. Só eu, com meus tênis de sola de nuvem.'); await say('marina','Você me leva até o Deserto Rosa?'); }
    if(!A.has('frutabolha')) return say('pernalta','Levo. Por uma fruta-bolha. Das fresquinhas, que ainda flutuam.');
    await say('marina','Uma fruta-bolha fresquinha pra você!'); A.take('frutabolha'); AUDIO.sfx('nham'); const p=npc('pernalta'); if(p) FX.heart(p.x,p.y,4); f.pernalta_ok=1;
    await say('pernalta','Hum! Explode na boca! Combinado: sobe quando quiser. Eu espero ali, perto da placa do Deserto.'); if(p){ await A.walk(p,24.4,19.6); p.flip=true; } }
  async function talkDuna(){ const f=A.F;
    if(f.cilindro_saiu) return say('duna',pick('dun2',['O Rosto acordou depois de mil anos e a primeira coisa que fez foi sorrir. Bom sinal.','A canção da sua mãe agora mora no deserto também.','Volte quando quiser ouvir as dunas cantarem.']));
    if(!f.duna1){ f.duna1=1; await say('duna','Uma visitante! E veio de Pernalta, ainda por cima. Sente, sente. Eu sou a Vó Duna.'); await say('marina','(surprised) A senhora parece a Dona Maré...'); await say('duna','Todo mundo parece alguém, no sonho de alguém.');
      await say('marina','Eu preciso do cilindro de música. Disseram que está com o Rosto que Sonha.'); await say('duna','O Rosto dorme há mil anos com o cilindro na boca. Só acorda com uma canção: a que as dunas cantam quando alguém para em cima delas.');
      await say('duna','Cada duna tem uma nota. Pare nelas na ordem certa e o deserto inteiro canta.'); await say('marina','(think) A ordem certa... Será a canção da caixinha?');
      await say('duna','Uma canção de mãe? Hmm... Eu ouvi uma assim, faz tempo, de uma moça de vestido vermelho. Começava no *amarelo*, subia pro *verde*, chegava no *azul*... e voltava, devagarinho, até o *laranja*.'); return; }
    return say('duna','Amarelo, verde, azul... e volta, devagarinho, até o laranja. As dunas sabem o resto.'); }
  async function talkDJ(){ const f=A.F;
    if(f.festa) return say(Math.random()<.5?'lux':'volt',pick('dj2',['A festa voltou! Bip-bop! Dança, terráquea!','Se quiser voltar pra Cratera, o tele-transportador está ligado. Zuuum!','Robô também sente o grave. Bem aqui, no parafuso do peito.']));
    if(!f.dj1){ f.dj1=1; await say('lux','Bip... A pista apagou. Sem pista, sem festa. Sem festa, sem estrela.'); await say('volt','A estrela da tampa caiu bem no topo da pirâmide. Ela só desce quando a pista inteira acender.');
      await say('lux','Cada quadrado em que você para acende ele e os vizinhos. Ou apaga. É complicado. Robôs adoram complicado.'); await say('volt','Dica de robô: primeiro o canto apagado. Depois, o meio.'); return; }
    const r=await A.ask('lux','Quer que eu reinicie a pista? Bip?',['Reiniciar','Não precisa']); if(r===0){ MINI2.floorReset(); AUDIO.sfx('clank'); return say('volt','Pronto. Do começo! Primeiro o canto apagado. Depois, o meio.'); } }

  // ---------- the ship ----------
  async function talkNave(){ const f=A.F;
    if(f.cap2) return say('marina','(happy) A caixinha voltou a tocar. E nos trouxe pra casa... quer dizer, vai trazer.');
    if(!f.nave_vista){ f.nave_vista=1; await say('marina','A caixinha-nave... toda torta!'); await MINI2.parts(); await say('marina','Faltam a *manivela*, a *mola de ouro*, o *cilindro de música* e a *estrela da tampa*!'); await say('mingau','E o meu café da manhã. Mas esse não cai do céu.'); }
    const have=carrying(); if(have.length){ for(const k of have){ A.take(k); f['p_'+k]=1; AUDIO.sfx('build'); const P=A.prop('nave'); FX.burst(P.x,P.y,1.6,12,['#ffd23f','#fffdf8'],1.2); await say('marina',{manivela:'A manivela, no lugar!',mola:'A mola de ouro, bem guardadinha!',cilindro:'O cilindro de música, de volta na janelinha!',estrela:'A estrela da tampa, lá no alto!'}[k]); } }
    if(installed()<4){ if(!have.length){ await MINI2.parts(); } return say('marina','(think) '+T_(installed()===3?'Ainda falta uma peça.':'Ainda faltam {n} peças.',{n:4-installed()})); }
    await say('marina','(happy) Tudo no lugar! Agora é dar corda na caixinha... e torcer!'); await say('mingau','Gira pra frente. Nunca na direção do gato.');
    const ok=await MINI2.crank(); if(!ok) return say('marina','(think) Preciso girar a manivela até a canção tocar inteirinha.');
    await MINI2.launch(); }
  async function talkTele(){ const f=A.F, here=A.here(); if(!f.tele) return say('marina',here==='cratera'?'Um tele-transportador... apagado. Será que liga em algum lugar?':'Um tele-transportador... sem energia.');
    await MINI2.teleport(here==='cratera'?'piramide':'cratera'); }

  // ---------- things to tap in each place ----------
  const S=(id,at,o)=>Object.assign({id,at},o);
  function spots(key,G){ const f=A.F, L=[];
    if(key==='cratera'){ L.push(S('nave',[8.6,8.7,1.6],{r:52,stand:[10.1,9.8],use:talkNave}),S('tele',[6.1,16.9,.2],{r:36,stand:[6.4,16.6],use:talkTele}),
        S('garrafa',[16.9,5.1,.2],{r:24,stand:[15.6,6.4],use:async()=>{ await say('marina','Uma garrafa boiando, com um bilhete...'); await narr('"Socorro, estou preso numa garrafa. Assinado: o primo do Seu Anzol."'); await say('marina','(surprised) Até no sonho ele está preso!'); A.egg('garrafa'); }}),
        S('orbs',[10.4,15.4,.3],{r:26,use:()=>say('marina','Sementes de cometa! Quentinhas, feito pão.')}),S('cogumelo',[3.4,12.4,2.6],{r:40,stand:[4.1,13.1],use:async()=>{ await say('marina','Um cogumelo gigante e fofo... Será que pula?'); await MINI2.bounce(3.4,12.4); await A.egg('cogumelo'); await say('mingau','Gravidade baixa, Marina. Aqui até um suspiro voa.'); }}),S('debris',[12.4,6.8,.2],{r:22,use:()=>say('marina','Uma engrenagem torta. Não é da caixinha... acho.')})); }
    if(key==='feira'){ L.push(S('ponto',[24.4,14.6,1.6],{r:34,stand:[23.4,15.6],use:talkBus}),S('oficina',[5.1,4.5,2],{r:44,stand:[6,6.6],use:()=>say('marina','A Oficina do Parafuso. Tem engrenagem até no telhado.')}),
        S('padaria2',[11.6,3.8,1.8],{r:40,stand:[12,5.6],use:()=>say('marina','Cheiro de pão-estrela! Igual à padaria da Dona Broa, só que com mais brilho.')}),
        S('palco',[19.8,3.8,1.6],{r:40,stand:[19.4,7.2],use:()=>f.groove?say('marina','(happy) A banda está tocando! Até o chão balança.'):say('marina','Um palco... mas ninguém tocando direito.')})); }
    if(key==='jardim'){ L.push(S('arvorebolha',[19.8,6.6,3.6],{r:56,stand:[18.6,8.4],use:async()=>{ if(A.count('frutabolha')>=5) return say('marina','Já tenho frutas-bolha de sobra. Deixa o resto pros passarinhos-bolha.');
          if(!f.arvore1){ f.arvore1=1; await say('marina','Uma árvore cheia de frutas-bolha! Será que se eu chacoalhar...'); } await MINI2.fruits(); }}),
        S('flor',[13,17.8,4],{r:30,use:()=>say('marina','Uma flor-sino maior que o Vovô. Ela badala quando venta.')}),S('lago',[17.8,15.8,0],{r:40,use:async()=>{ await say('marina','Um lago cor-de-rosa. Tem cheiro de chiclete!'); if(A.talked('lago')===2){ await narr('Lá no fundo, boiando, uma bota velha.'); await say('marina','A bota do Seu Anzol! Ela foi parar no meu sonho!'); A.egg('bota2'); } }})); }
    if(key==='deserto'){ L.push(S('rosto',[20.8,7,2.2],{r:60,stand:[19.4,9.4],use:async()=>{ if(f.cilindro_saiu) return say('marina','O Rosto sorri de olhos abertos. Agora ele guarda o deserto acordado.'); return say('marina','Um rosto de pedra gigante, dormindo... Tem alguma coisa brilhando na boca dele!'); }}),
        S('tenda',[6.2,5.5,1.6],{r:40,stand:[6.4,8],use:()=>say('marina','A tenda da Vó Duna. Tem cheiro de chá de areia.')}));
      for(let k=0;k<5;k++){ const pr=WORLD.S.deserto.props.find(p=>p.id==='duna'+k); L.push(S('duna'+k,[pr.at[0],pr.at[1],.3],{r:30,stand:[pr.at[0],pr.at[1]],use:()=>{}})); } }
    if(key==='piramide'){ L.push(S('portao',[4.4,13,1.6],{r:42,stand:[3.2,13],when:()=>!A.F.portao,use:async()=>{ if(!A.has('disco')) return say('marina',f.portao_visto?'A Porta do Ritmo quer groove... O Tum-Tum tinha um disquinho, lembra?':(f.portao_visto=1,'A Porta do Ritmo... Tem um encaixe redondo, do tamanho de um disquinho!'));
          await say('marina','O disquinho do Tum-Tum! Será que encaixa?'); A.take('disco'); await MINI2.gate(); }}),S('tele',[19.8,18.2,.2],{r:36,stand:[19.4,17.8],use:talkTele}),
        S('piramide',[12,4.4,4],{r:70,stand:[12,9.8],use:()=>say('marina',f.festa?'A pirâmide inteira está dançando!':'Uma pirâmide de luz... apagada.')}));
      for(let k=0;k<9;k++){ const i=k%3, j=Math.floor(k/3), x=9.6+i*1.6+.72, y=10.6+j*1.6+.72; L.push(S('quad'+k,[x,y,.1],{r:24,stand:[x,y],when:()=>!A.F.pista_ok&&!!A.F.portao,use:()=>{}})); } }
    return L; }

  // ---------- going places ----------
  async function exit(x){ const f=A.F, here=A.here();
    if(here==='feira'&&x.to==='jardim'){ if(!f.groove){ await say('marina','(sad) O bolhônibus está murcho... Sem groove, ele não flutua.'); return; } return MINI2.busRide('jardim'); }
    if(here==='jardim'&&x.to==='feira') return MINI2.busRide('feira');
    if(here==='jardim'&&x.to==='deserto'){ if(!f.pernalta_ok){ await say('marina','(think) Dunas cantantes... a pé a gente afunda. A Pernalta atravessa.'); return; } return MINI2.birdRide('deserto'); }
    if(here==='deserto'&&x.to==='jardim') return MINI2.birdRide('jardim');
    if(here==='piramide'&&x.to==='deserto'&&!f.portao&&A.G.M.x>4.6){ return say('marina','A porta está fechada.'); }
    await A.leave(x); return A.travel(x.to,x.entry); }
  async function arrive(key,entry){ const S1=S0(), first=!S1.seen[key]; S1.seen[key]=1; A.save(); const names={cratera:'onde a caixinha caiu',feira:'domos, neon e um baixo grave',jardim:'flores maiores que casas',deserto:'dunas que cantam',piramide:'uma festa esperando'};
    if(first) UI.toast(WORLD.S[key].name,names[key],3);
    if(key==='feira'&&first){ await wait(.3); await say('marina','(surprised) Uma feira de alienígenas! E todo mundo... meio parado.'); await say('mingau','Música ruim deixa qualquer um parado. Escuta só essa bateria.'); }
    if(key==='jardim'&&first){ await wait(.3); await say('marina','(surprised) Que flores enormes! Eu pareço uma formiguinha.'); await say('mingau','Eu pareço um grão de arroz. Um grão de arroz lindo.'); }
    if(key==='deserto'&&first){ await wait(.3); await say('marina','O deserto é cor-de-rosa! E as pedras... flutuam!'); }
    if(key==='piramide'&&first){ await wait(.3); await say('marina','(surprised) Uma pirâmide de luz! E está tudo... apagado.'); } }

  // ---------- the beginning: the window, the box, the stars, the fall ----------
  // the bedroom window at night: Marina on the sill, Mingau asleep beside her, mother's music box playing; the moon and stars outside
  async function opening(){ A.cinema(0); UI.hud(false); A.G.shipHidden=1; const M0=A.G.M, m0=npc('mingau'); if(M0) M0.hidden=true; if(m0){ m0.hidden=true; m0.hold=1; }
    await A.page('Depois da festa, a <b>Marina</b> ficou na janela contando estrelas, com o <b>Mingau</b> enroladinho ao lado... até adormecer.<br><br>A caixinha de música da mamãe tocava baixinho...',{art:ART3.asleep});
    await A.page('...até que a caixinha começou a girar, girar, e virou uma <b>nave</b>! E lá foram os dois, estrelas adentro, para longe, muito longe.',{art:ART3.fly,btn:'Voar'});
    UI.hud(true); await MINI2.crash();
    await say('marina','(surprised) Ai, ai, ai... que pouso!'); await say('mingau','Pouso? Isso foi um tombo, Marina. Um tombo com estrelas.');
    await say('marina','(surprised) MINGAU?! Você... está FALANDO?'); await say('mingau','É um sonho. Nos sonhos os gatos falam. Eu falo o tempo todo, aliás. Vocês é que não entendem.');
    await say('marina','(think) Um sonho... Então a caixinha virou nave, e a nave caiu num planeta estranho.'); await say('marina','(sad) Eu quero voltar pra casa...');
    await say('mingau','Então vamos consertar essa caixinha. Sem ela, nada de voltar pra casa. Nem de café da manhã.');
    await narr('Toque no chão para a Marina andar. Toque nas pessoas e nas coisas para interagir. Toque no Mingau para uma dica.'); A.F.intro=1; A.save(); }
  async function resume(){ if(!A.F.intro&&A.here()==='cratera') return opening(); }
  function fix(key,pos){ const f=A.F, S1=A.G.SAVE(); if(!S1) return; if(f.voo&&!f.cap2){ f.voo=0; f.lancado=0; } }
  const island=()=>false;
  // ---------- the end of the dream ----------
  async function ending(){ const f=A.F; f.cap2=1; A.save();
    await A.page('A Marina acordou com o sol na janela. O Mingau ronronava no travesseiro, e a caixinha de música estava ali, quietinha...<br><br>...com um grãozinho de areia cor-de-rosa preso na tampa.',{art:ART3.bed,btn:'Acordar'});
    await say('marina','(think) Mingau... você falou comigo esta noite?'); await say('mingau','Miau.'); await narr('E piscou um olho só.');
    const S1=S0(), mins=Math.max(1,Math.round(S1.time/60)), eggs=Object.keys(S1.eggs).length;
    UI.cardOpen(`<h2>${T_('Fim do Capítulo {n}',{n:2})}</h2><p class="story">${T_('A caixinha voltou a tocar, o planeta dos sonhos ganhou uma festa e a Marina trouxe de volta uma canção um pouco mais corajosa.<br><b>Continua...</b>')}</p><div class="totals"><span>${T_('{n} min de sonho',{n:mins})}</span><span>${T_('{n} de {m} segredos',{n:eggs,m:EGGS})}</span></div><div class="btns"><button class="main" id="ecst">${T_('Passear pelo sonho')}</button><button id="ecti">${T_('Tela inicial')}</button></div>`,'page');
    await new Promise(res=>{ document.getElementById('ecst').onclick=()=>{ AUDIO.sfx('tap'); UI.cardClose(); res(); }; document.getElementById('ecti').onclick=()=>{ AUDIO.sfx('tap'); UI.cardClose(); A.wipe(()=>A.G.toTitle()); res(); }; }); }

  // ---------- the map of the dream ----------
  const MAP={title:'Mapa do sonho',space:1,keys:['cratera','feira','jardim','deserto','piramide'],spots:{cratera:[.2,.55],feira:[.42,.3],jardim:[.76,.3],deserto:[.74,.74],piramide:[.36,.8]}, wide:{cratera:[.17,.5],feira:[.4,.25],jardim:[.76,.27],deserto:[.79,.7],piramide:[.47,.75]},
    lands:[['cratera',1,'#c9a8f2'],['feira',1.05,'#86e6c6'],['jardim',1.05,'#86c4ff'],['deserto',1,'#ffcdb0'],['piramide',.9,'#6a58b8']],links:[['cratera','feira'],['feira','jardim'],['jardim','deserto'],['deserto','piramide'],['piramide','cratera']]};
  return {WHO,ITEMS,ORDER,EGGS,MAP,PARTS,START:'cratera',LOOK:'marina2',tod,lantern,music,wipeCol,cant,think,hint,people,spots,exit,arrive,opening,resume,fix,island,ending,installed,carrying};
})();
STORY.use=n=>{ const src=n===2?STORY2:STORY1; for(const k of Object.keys(STORY)) if(k!=='use') delete STORY[k]; Object.assign(STORY,src,{ch:n}); };
