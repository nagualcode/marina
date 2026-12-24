// ===== Marina — chapter 1: "O gatinho e o vento". Who is who, what everyone says, what each thing does =====
const A={}; // the actions the story can call (filled in by the game and the interface)
const STORY1=(()=>{
  const F=()=>A.F, say=(w,t)=>A.say(w,t), narr=t=>A.narr(t), wait=s=>A.wait(s), M=()=>A.G.M, npc=id=>A.npc(id);
  const pick=(id,list)=>list[(A.talked(id)-1)%list.length];
  // ---------- who talks ----------
  const WHO={
    marina:{name:'Marina',port:'ppl',look:'marina',col:'#ff5f7e',voice:{o:2,k:'r'}},
    vovo:{name:'Vovô Tonico',port:'ppl',look:'vovo',col:'#5f9e64',voice:{o:0,k:'w'}},
    tito:{name:'Tito',port:'ppl',look:'tito',col:'#4f7fc9',voice:{o:2,k:'w'}},
    lia:{name:'Lia',port:'ppl',look:'lia',col:'#e3aa24',voice:{o:2,k:'r'}},
    broa:{name:'Dona Broa',port:'ppl',look:'broa',col:'#e98aa0',voice:{o:1,k:'r'}},
    prego:{name:'Seu Prego',port:'ppl',look:'prego',col:'#5d7f99',voice:{o:1,k:'w'}},
    cepilho:{name:'Mestre Cepilho',port:'ppl',look:'cepilho',col:'#c9412f',voice:{o:0,k:'w'}},
    flor:{name:'Dona Flor',port:'ppl',look:'flor',col:'#5fae6a',voice:{o:1,k:'r'}},
    mochibu:{name:'Mochibu',port:'fauna',look:'mochibu',col:'#31ad9f',voice:{o:2,k:'r'}},
    anzol:{name:'Seu Anzol',port:'ppl',look:'anzol',col:'#2f4f7f',voice:{o:0,k:'w'}},
    mare:{name:'Dona Maré',port:'ppl',look:'mare',col:'#3f5f8f',voice:{o:1,k:'r'}},
    capitao:{name:'Capitão',port:'fauna',look:'capitao',col:'#3fbf6a',voice:{o:2,k:'w'}},
    raposo:{name:'Raposa',port:'fauna',look:'raposo',col:'#f08a3a',voice:{o:1,k:'w'}},
    tartaruga:{name:'Dona Tartaruga',port:'fauna',look:'tartaruga',col:'#8f7a52',voice:{o:-1,k:'r'}},
    zeca:{name:'Zeca',port:'ppl',look:'zeca',col:'#6b8a4e',voice:{o:2,k:'w'}},
    sopro:{name:'Sopro',port:'fauna',look:'sopro',col:'#7fb2e8',voice:{o:3,k:'r'}},
    mingau:{name:'Mingau',port:'ppl',look:'mingau',col:'#7fb2e8',voice:{o:3,k:'r'}},
    galinha:{name:'Galinha',port:'fauna',look:'galinha',col:'#e8453c',voice:{o:2,k:'w'}},
    cabra:{name:'Cabra',port:'fauna',look:'cabra',col:'#9a8f88',voice:{o:1,k:'r'}},
    biscoito:{name:'Biscoito',port:'fauna',look:'biscoito',col:'#f0a35a',voice:{o:1,k:'w'}},
    narr:{name:'',port:null}};
  // ---------- what goes in the bag ----------
  const ITEMS={
    laranja:{name:'Laranja',desc:()=>A.count('laranja')>=3?'Três laranjas cheirosas da Dona Laranjona. Moeda oficial do Seu Prego.':'Uma laranja madura. O Seu Prego quer três.'},
    machadinha:{name:'Machadinha',desc:()=>'Uma machadinha leve e afiada. Vovô sempre diz: corta pra frente, nunca na direção do dedo.'},
    toras:{name:'Toras de madeira',desc:()=>'Toras secas do tronco caído. Cheiram a floresta. O Mestre Cepilho vai adorar.'},
    broinha:{name:'Broinha de milho',desc:()=>'Uma broinha quentinha da Dona Broa. Dá vontade de comer... mas as galinhas da vila iam gostar ainda mais das migalhas.'},
    bolinho:{name:'Bolinhos de chuva',desc:()=>'Bolinhos de chuva que eu fiz com a Dona Broa! As galinhas da vila iam adorar as migalhas.'},
    pena:{name:'Pena de galinha',desc:()=>'Uma pena branquinha e macia. Perfeita pra fazer cócegas em alguém.'},
    lanterna:{name:'Lanterna da mina',desc:()=>'A lanterna do avô da Dona Maré. Não usa vela nem óleo: só acende com luminhos.'},
    lanternaacesa:{name:'Lanterna de luminhos',desc:()=>'Cinco luminhos dançam aqui dentro. Ela faz tlim-tlim quando eu ando.'},
    concha:{name:'Concha cantante',desc:()=>'Se eu encosto no ouvido, ouço o mar... e alguém cantarolando bem longe.'},
    penaazul:{name:'Pena do Vento',desc:()=>'O presente do Sopro. Leve como um assobio. Quando eu seguro, sinto um ventinho na mão.'},
    carta:{name:'Carta da mamãe',desc:()=>'"Quando as pipas do outono voarem, procure o Porto das Nuvens. Estarei esperando." Eu já sei de cor.'}};
  const ORDER=['laranja','machadinha','toras','broinha','bolinho','pena','lanterna','lanternaacesa','concha','penaazul','carta'];
  const EGGS=10;
  // ---------- the hour and the light ----------
  function tod(key){ const f=A.F; if(key==='tunel') return {tint:null,cave:1}; if(f&&f.final&&key==='vila') return {tint:'#8f93d8',grad:['#8a8ad6','#d9a6bf'],glow:1,night:1}; if(key==='colina') return {tint:'#ffe6cc'}; if(key==='bosque') return {tint:'#eef7e6'}; return {tint:null}; }
  const lantern=()=>A.has('lanternaacesa');
  const music=key=>({vila:A.F&&A.F.final?'festa':'vila',bosque:'bosque',praia:'praia',tunel:'tunel',colina:A.F&&A.F.final_pico?'title':'colina'}[key]||'vila');
  const wipeCol=key=>({vila:'#fff3dc',bosque:'#2f6a48',praia:'#bfeaf5',tunel:'#08050c',colina:'#cfeaff'}[key]||'#fff3dc');
  const cant=()=>['Hmm, não dá pra chegar lá por aqui.','Por ali não passa nem gato. Bom... talvez passe.','Não consigo chegar até lá.'][Math.floor(Math.random()*3)];
  // ---------- Marina thinks (tap on her) ----------
  function hint(){ const f=A.F, k=A.here(), h=A.has, n=A.count('laranja');
    if(f.final) return 'O Porto das Nuvens... Será que a mamãe sabe que o Mingau voltou?';
    if(k==='colina'||k==='tunel'){ if(k==='tunel') return f.desvio?'Os trilhos agora vão pra saída do morro. Vamos de trolinho!':'O trolinho anda nos trilhos... mas pra que lado fica a saída? Aquela placa velha deve saber.';
      if(!f.zeca1) return 'Aquele menino com as cabras deve saber do Mingau!'; if(!f.pico) return 'O Mingau está no Pico do Vento, do outro lado da ponte de cordas.';
      if(!f.caixinha) return 'A canção dos sinos... é a canção da caixinha de música da mamãe! Preciso ouvi-la de novo, lá em casa, na janela.'; return 'A canção da caixinha: amarelo, verde, azul... Vou tocar nos sinos do Pico!'; }
    if(!f.vovo1) return 'O Vovô está no banco lá fora. Ele sempre sabe por onde começar.';
    if(!f.kids1&&!f.ponte_vista) return 'Alguém na vila deve ter visto o Mingau... O Tito e a Lia vivem soltando pipa lá no alto do moinho!';
    if(!f.ponte_ok){ if(!f.ponte_vista) return 'A praia fica do outro lado do rio, descendo pela ponte.';
      if(h('toras')) return 'Toras! O Mestre Cepilho precisa delas pra consertar a ponte.';
      if(!f.cepilho_pediu) return 'A ponte quebrou... Quem conserta coisas de madeira aqui na vila?';
      if(h('machadinha')) return 'Com a machadinha, dá pra cortar o tronco seco lá no Bosque.';
      if(!f.tronco_visto) return 'O Mestre Cepilho disse que tem um tronco seco caído no Bosque, perto da trilha.';
      if(!f.prego_pediu) return 'Preciso de uma ferramenta pra cortar o tronco. A loja do Seu Prego tem de tudo!';
      if(n>=3) return 'Já tenho três laranjas! Agora é trocar com o Seu Prego.';
      if(!f.flor_ok) return 'Laranjas... O pomar da Dona Flor fica perto do rio. Melhor pedir antes de pegar.';
      return 'A Dona Flor deixou: é só chacoalhar a Dona Laranjona, a laranjeira grande!'; }
    if(!f.anzol1) return 'A ponte está pronta! Na praia, alguém deve ter visto o Mingau.';
    if(h('lanternaacesa')) return 'Com a lanterna acesa, o túnel da mina não me assusta mais. Quase.';
    if(!f.tunel_escuro) return 'O Seu Anzol disse que o Mingau entrou no Túnel da Velha Mina, nas pedras da praia.';
    if(!f.mare1) return 'O túnel é escuro demais... A Dona Maré, do farol, cuida de luzes a vida inteira.';
    if(!f.ilha_vista) return 'Os luminhos vivem na ilha do lago, no Bosque. Será que dá pra chegar lá?';
    if(!f.tartaruga_acordada){ if(h('pena')) return 'Uma pena! Perfeita pra fazer cócegas no nariz da Dona Tartaruga.'; if(h('broinha')||h('bolinho')) return 'As galinhas fogem de mim... mas com umas migalhas de bolinho elas chegam pertinho!';
      if(f.tartaruga_vista&&!f.galinhas) return 'Cócegas no nariz da Dona Tartaruga! Uma pena seria perfeita... As galinhas da vila têm um monte, mas fogem de mim. Com migalhas dos *bolinhos de chuva* da Dona Broa...';
      if(!f.tartaruga_vista) return 'A ilha fica no meio do lago... Aquela pedra enorme na beira da água é mesmo uma pedra?';
      return 'A Dona Tartaruga dorme tão fundo... Cócegas no nariz! Uma pena seria perfeita. As galinhas da vila têm um monte.'; }
    return 'Os luminhos estão na ilha. Vou pedir um pouquinho de luz pra lanterna!'; }
  const think=async()=>{ A.G.M.mode='idle'; await A.say('marina','(think) '+hint()); };
  // ---------- the people of each place ----------
  const P=(id,x,y,o)=>Object.assign({id,look:id,x,y,seed:x*3+y,solid:true,rad:.25},o||{});
  function people(key,G){ const f=A.F, L=[];
    if(key==='vila'){ if(!f.final){ L.push(P('vovo',6.95,6.05,{mode:'sit',view:'front',face:[1,.2],talk:talkVovo,work:'knife'}));
        L.push(P('tito',20.3,7.5,{talk:talkKids,mode:'kite',update:kiteUpd}),P('lia',21.3,8.2,{talk:talkKids,flip:true}));
        L.push(P('broa',11.7,8.5,{talk:talkBroa,mode:'work'}),P('prego',18.6,8.5,{talk:talkPrego,flip:true}),P('cepilho',12.6,15.1,{talk:talkCepilho,mode:'work'}),P('flor',22.9,14.8,{talk:talkFlor,mode:'work',flip:true}));
        L.push(P('mochibu',12.1,12.7,{talk:talkMochibu,draw:FAUNA.mochibu,hz:.8})); }
      else { // the evening of the festival: everyone came to the square
        L.push(P('vovo',13.2,12.1,{talk:endTalk('vovo'),face:[1,0]}),P('tito',16.4,8.8,{talk:endTalk('tito')}),P('lia',17.1,9.5,{talk:endTalk('lia'),flip:true}),P('broa',12.2,9.4,{talk:endTalk('broa')}),P('prego',16.9,11.6,{talk:endTalk('prego'),flip:true}),P('cepilho',12.4,10.8,{talk:endTalk('cepilho')}),P('flor',15.8,12.6,{talk:endTalk('flor'),flip:true}),P('mochibu',15.1,12.8,{talk:endTalk('mochibu'),draw:FAUNA.mochibu,hz:.8}));
        L.push({id:'mingau',look:'mingau',x:14.2,y:12.6,solid:false,rad:.12,draw:PPL.cat,talk:async()=>{ const m=npc('mingau'); AUDIO.sfx('meow'); FX.heart(m.x,m.y,1); await say('mingau','Miau! (prrrr...)'); },hz:.5,update:follow});
        L.push({id:'sopro',x:14.6,y:12.4,z:1.8,size:1,solid:false,rad:.1,draw:FAUNA.sopro,talk:async()=>{ AUDIO.sfx('wind'); FX.wind(npc('sopro').x,npc('sopro').y,3); await say('sopro','Fufufu!'); },hz:0,hr:24,flat:1,dk:4,update:orbit}); } }
    if(key==='bosque'){ L.push(P('raposo',11,7,{talk:talkRaposa,draw:FAUNA.fox,flip:true,hz:.7,solid:.4}));
      L.push({id:'tartaruga',look:'tartaruga',x:f.tart_ilha?15.3:11.1,y:f.tart_ilha?13.4:13.3,swim:f.tart_ilha?1:0,mode:f.tartaruga_acordada?'idle':'sleep',solid:f.tart_ilha?false:1.15,rad:1,draw:FAUNA.tortoise,talk:talkTartaruga,hz:.9,hr:40,noturn:1,flip:!!f.tart_ilha,dk:-.4});
      for(let k=0;k<6;k++) L.push({id:'lum'+k,kind:'lum',x:18.6+Math.cos(k)*1.4,y:11.9+Math.sin(k*1.3)*1.2,z:1.6,seed:k*2.3,flat:1,draw:FAUNA.luminho,dk:3,update:lumUpd,hidden:!!f.luminhos&&k>2}); }
    if(key==='praia'){ L.push(P('anzol',17.5,17.9,{talk:talkAnzol,mode:'sit',work:'fish',face:[0,1],noturn:1,update:fishUpd}));
      L.push(P('mare',20.9,6.5,{talk:talkMare,flip:true})); }
    if(key==='tunel'){ L.push({id:'trolinho',x:f.trol_fim?20.2:2.6,y:f.trol_fim?10.3:7,solid:false,rad:.4,draw:MINI.cartDraw,talk:talkTrolinho,hz:.6,hr:32,noturn:1}); }
    if(key==='colina'){ if(!f.final_pico){ L.push(P('zeca',9.6,9.3,{talk:talkZeca}));
        L.push({id:'mingau',look:'mingau',x:22.6,y:6.4,z:6.25,mode:'scared',solid:false,rad:.1,draw:PPL.cat,talk:talkMingau,hz:.5,hr:30,dk:6,flat:1});
        L.push({id:'sopro',x:21.6,y:7.4,z:4.6,solid:false,rad:.1,draw:FAUNA.sopro,talk:talkSopro,hz:0,hr:26,dk:6,flat:1,update:soproUpd}); }
      else L.push(P('zeca',9.6,9.3,{talk:talkZeca})); }
    for(const e of L){ if(e.face){ const W=window.__G; } }
    return L; }
  // little lives: the kite of the twins, the luminhos dancing, the fishing line
  function kiteUpd(e,dt,G){ e.mode='kite'; }
  function follow(e,dt,G){ if(e.hold) return; const m=G.M, d=Math.hypot(m.x-e.x,m.y-e.y); if(d>1.5&&(!e.path||G.t-(e.pt||0)>1.5)){ e.pt=G.t; const W=window.__G, a=Math.atan2(e.y-m.y,e.x-m.x), tx=m.x+Math.cos(a)*.8, ty=m.y+Math.sin(a)*.8; const r=W.findPath(e.x,e.y,tx,ty); if(r&&r.pts.length){ e.path=r.pts; e.spd=d>4?4.2:3; } } }
  function orbit(e,dt,G){ if(e.hold) return; const m=G.M, t=G.t; e.x+=(m.x+Math.cos(t*1.1)*1.3-e.x)*Math.min(1,dt*2); e.y+=(m.y+Math.sin(t*1.1)*1.3-.3-e.y)*Math.min(1,dt*2); e.z=1.7+Math.sin(t*2)*.3; e.flip=Math.cos(t*1.1+1.57)<0; }
  function lumUpd(e,dt,G){ if(e.caught) return; const t=G.t+e.seed, cx=18.6, cy=11.9; if(e.free){ e.x+=Math.cos(t*1.3)*dt*.7; e.y+=Math.sin(t*1.1)*dt*.7; } else { e.x=cx+Math.cos(t*.45+e.seed)*1.7+Math.sin(t*1.3)*.3; e.y=cy+Math.sin(t*.38+e.seed*1.7)*1.4; e.z=1.4+Math.sin(t*.9+e.seed)*.5; }
    // while she is asking for light, none of them ever leaves the picture
    if(G.mini&&G.mini.kind==='lum') for(let k=0;k<2;k++){ const q=A.toScr(e.x,e.y,e.z||1.4), l=G.lay, m=52, top=Math.min(160,l.vh*.32), dx=q[0]<m?m-q[0]:q[0]>l.vw-m?l.vw-m-q[0]:0, dy=q[1]<top?top-q[1]:q[1]>l.vh-m?l.vh-m-q[1]:0; if(!dx&&!dy) break; const a=dx/32/l.s, b=dy/20/l.s; e.x+=(a+b)/2; e.y+=(b-a)/2; } }
  function fishUpd(e,dt,G){ e.mode='sit'; }
  function soproUpd(e,dt,G){ if(e.hold) return; const t=G.t; e.x=21.8+Math.cos(t*1.6)*1.1; e.y=7.2+Math.sin(t*1.6)*.9; e.z=4.4+Math.sin(t*2.3)*.6; e.flip=Math.cos(t*1.6+1.57)<0; }
  // ---------- the village ----------
  async function talkVovo(){ const f=A.F; if(!f.vovo1){ f.vovo1=1;
      await say('vovo','Bom dia, passarinho! Acordou com o vento, foi?'); await say('marina','(sad) Vovô, o Mingau sumiu! A caminha dele está vazia e a janela ficou aberta a noite inteira.');
      await say('vovo','Hmm. Ontem à noite o vento soprou diferente... assobiava feito criança chamando pra brincar.'); await say('vovo','Gato que segue o vento sempre volta. Mas eu te conheço: você não vai sossegar.');
      await say('vovo','Então pergunte por aí. Nesta vila ninguém espirra sem que alguém diga *saúde*.'); await say('vovo','Ah, e dá uma olhada na *caixinha de música* da sua mãe, ali na janela. O Mingau dormia sempre do ladinho dela.');
      await say('vovo','E quando ficar sem ideia, pare e pense um pouquinho. A resposta costuma estar mais perto do que parece.'); await narr('Toque na *Marina* sempre que precisar de uma ideia.'); return; }
    if(f.ponte_vista&&!f.ponte_ok&&!f.cepilho_pediu) return say('vovo','Ponte quebrada? O Mestre Cepilho conserta até coração partido. Desde que tenha madeira.');
    if(f.tunel_escuro&&!A.has('lanternaacesa')) return say('vovo','Medo do escuro? Eu tenho até hoje. Por isso durmo de meia: o pé fica corajoso.');
    if(A.has('lanterna')) return say('vovo','A lanterna da Maré! Ela te deu? Hmm... então a coisa é séria. Vá, passarinho. Mas volte pro jantar.');
    return say('vovo',pick('vovo',['Estou entalhando um passarinho de madeira. Já é o terceiro. Os outros dois voaram... pro fogão.','Cenoura conversa, sabia? Mas só fala de terra.','O vento sopra diferente quando alguém vai embora... e diferente quando alguém volta.','Sua mãe também subia em tudo quando tinha a sua idade. Uma vez dormiu em cima do moinho.'])); }
  async function talkKids(){ const f=A.F, tito=npc('tito'), lia=npc('lia'); A.face(tito,A.pos()); A.face(lia,A.pos());
    if(!f.kids1){ f.kids1=1; await say('tito','Marina! Você perdeu o melhor da noite!'); await say('lia','Deixa que eu conto! Tinha uma *nuvenzinha* descendo do céu! Pequenininha! Com olhinhos!');
      await say('tito','E o Mingau correu atrás dela! Pulou o muro, atravessou a ponte e foi direto pra *praia*!'); await say('lia','A nuvem dava risadinha. Assim: fufufu.'); await say('tito','Ninguém acredita na gente. Nem a nossa mãe.');
      await say('marina','(happy) Eu acredito! Obrigada, vocês dois!'); await say('lia','Se achar a nuvenzinha, pergunta se ela quer ser a nossa pipa!'); return; }
    if(f.ponte_ok) return say(Math.random()<.5?'tito':'lia',pick('kids2',['A ponte nova balança quando a gente pula! Não conta pro Mestre Cepilho.','Hoje a pipa subiu até as nuvens. Nenhuma tinha olhinho.','Você vai mesmo atrás da nuvenzinha? Que inveja!']));
    return say(Math.random()<.5?'tito':'lia',pick('kids',['O Mingau foi pra praia! Pela ponte! A gente viu com esses olhos aqui.','A nossa pipa se chama Esperança. A outra se chamava Teimosa, mas ela fugiu.','Lia, segura a linha direito! — Tô segurando, Tito!'])); }
  async function talkBroa(){ const f=A.F; if(!f.broa1){ f.broa1=1;
      await say('broa','Marina, meu bem! Bom dia! Prova esse pão de queijo... ah, não, esse é o meu. Mas tem outro!'); await say('marina','Dona Broa, a senhora viu o Mingau?');
      await say('broa','O Mingau? Passou aqui ontem à noite, com o narizinho rosa grudado na vitrine. Depois saiu correndo atrás de... um *sopro*?'); await say('broa','Quem procura gato precisa de energia! Hoje é dia de *bolinho de chuva*... e a minha ajudante faltou.'); return recipe(); }
    if(!f.receita&&!f.galinhas&&!A.has('broinha')) return recipe();
    if((A.has('bolinho')||A.has('broinha'))&&!A.has('pena')&&!f.galinhas) return say('broa','Se for jogar migalha pras galinhas, joga longe da minha porta. Elas me cobram juros.');
    if(A.talked('cozinha')%4===3){ const go=await A.ask('broa','Bateu vontade de cozinhar de novo?',['Vamos!','Hoje não']); if(go===0){ await MINI.cook(); return say('broa','Mais uma fornada! A vila inteira agradece.'); } return; }
    return say('broa',pick('broa',['Pão doce, pão de mel, pão de ló... e pão-duro é o Seu Prego.','O segredo da massa é paciência. E manteiga. Mais manteiga que paciência.','Ontem o forno assobiou a noite toda. Nunca vi forno assobiar.'])); }
  // the recipe is a song: each ingredient has a sound, and the order matters
  async function recipe(){ const f=A.F, again=A.talked('receita')>1; const go=await A.ask('broa',again?'E então, me ajuda com os bolinhos de chuva? É só lembrar a ordem!':'Me ajuda, meu bem? Receita é que nem música: se troca a ordem, desanda. Olhe, escute e faça igual!',['Vamos cozinhar!','Agora não']);
    if(go!==0) return say('broa','Quando quiser, é só chamar. A massa não foge. Ainda.'); const ok=await MINI.cook(); if(!ok) return say('broa','Sem pressa, meu bem. Bolinho bom espera a cozinheira.');
    f.receita=1; await say('broa','(happy) Ovo, açúcar, leite, farinha e canela... Ficou melhor que o meu! Leve os seus pra viagem.'); await A.give('bolinho'); return say('marina','(happy) Eu que fiz! Quase sozinha!'); }
  async function talkPrego(){ const f=A.F; const n=A.count('laranja');
    if(!f.prego1){ f.prego1=1; await say('prego','Bem-vinda à Ferramentas Prego! Se não tem aqui, é porque ainda não inventaram.'); await say('marina','Seu Prego, o senhor viu o Mingau?'); await say('prego','Um gato branco? Vi uma coisa branca passar voando ontem à noite... mas acho que era uma meia do varal do seu avô.'); if(!f.tronco_visto) return; }
    if(A.has('machadinha')||f.tronco_cortado) return say('prego',pick('prego2',['E a machadinha? Cortou bem? Corta pra frente, nunca na direção do dedo!','Com três laranjas eu fiz um suco que me deu ideia pra um martelo novo.','Martelo, prego, serrote... e paciência, que é a ferramenta mais cara.']));
    if(f.tronco_visto&&!f.prego_pediu){ f.prego_pediu=1; await say('marina','Seu Prego, eu preciso de uma ferramenta pra cortar um tronco seco. É pra consertar a ponte!');
      await say('prego','Uma *machadinha*! Tenho uma levinha, afiada, do tamanho certo pra você.'); await say('marina','Quanto custa?'); await say('prego','Dinheiro? Não, não, não. Eu só aceito *laranjas*. Dinheiro perde o valor; laranja só fica mais gostosa.'); await say('prego','Três laranjas e a machadinha é sua.'); if(n<3) return; }
    if(f.prego_pediu&&n>=3){ await say('marina','(happy) Três laranjas, Seu Prego! Fresquinhas!'); A.take('laranja',3); await say('prego','Ah, que perfume! Negócio fechado.'); await A.give('machadinha'); await say('prego','Corta pra frente, nunca na direção do dedo. Repete comigo!'); await say('marina','Corta pra frente, nunca na direção do dedo!'); return; }
    if(f.prego_pediu) return say('prego','Três laranjas, Marina. Nem duas e meia, nem quatro menos uma.');
    return say('prego',pick('prego',['Esta semana: promoção de parafusos. Leve dez, pague dez.','Meu bigode é minha ferramenta mais antiga. Herdei do meu pai. O bigode, não... a ideia.'])); }
  async function talkCepilho(){ const f=A.F; const c=npc('cepilho');
    if(A.has('toras')){ await say('cepilho','Toras! E das boas! Sequinhas, cheirosas... Você cortou isso sozinha?'); await say('marina','(happy) Com a machadinha do Seu Prego! Pra frente, nunca na direção do dedo!'); A.take('toras'); await say('cepilho','Então segura o chapéu que agora é comigo!'); await fixBridge(); return; }
    if(f.ponte_ok) return say('cepilho',pick('cep2',['A ponte ficou tão bonita que dá vontade de atravessar duas vezes.','Madeira boa é igual amigo: quanto mais velha, melhor.','Lixei tanto hoje que fiquei com as mãos lisas de saudade.']));
    if(f.ponte_vista&&!f.cepilho_pediu){ f.cepilho_pediu=1; await say('cepilho','A ponte? Eu vi! A ventania arrancou as tábuas e levou tudo rio abaixo.'); await say('cepilho','Pra consertar, preciso de madeira boa. Só que a minha acabou: gastei tudo no barco do Seu Anzol. Que, cá entre nós, ainda não sei se boia.');
      await say('cepilho','Lá no *Bosque* tem um *tronco seco* caído perto da trilha. Me traz umas toras e eu conserto num piscar de serrote!'); return; }
    if(f.cepilho_pediu) return say('cepilho','Tronco seco, lá no Bosque, perto da trilha. Seco! Árvore viva a gente não corta, não.');
    await say('cepilho','Opa, Marina! Precisando de uma prateleira? Um banquinho? Um barco? Faço tudo de madeira. Menos piada: essas saem tortas.'); await say('marina','O senhor viu o Mingau?'); await say('cepilho','Gato? Vi não. Tô aqui desde cedo lixando este banco. Ele não sai do lugar. O banco, digo.'); }
  async function fixBridge(){ const c=npc('cepilho'), pr=A.prop('ponte'); A.cinema(1); await A.walk(c,14.25,15.4); A.face(c,[14.25,18]); await A.cam(14.25,17.4,0,A.zoom(1.15),.9); c.mode='work';
    for(let k=0;k<12;k++){ pr.build=k/11; AUDIO.sfx(k%3?'hammer':'saw'); FX.chips(14.25,15.8+k*.27,.2,3,'#e6c89a'); if(k%4===0) A.shake(1.5,.2); await wait(.28); }
    A.F.ponte_ok=1; pr.build=null; A.rebuild(); AUDIO.sfx('build'); FX.burst(14.25,17.5,.6,14,['#ffd23f','#fffdf8'],1.4); c.mode='idle'; await wait(.4);
    await say('cepilho','Pronto! Pode pular, pisar, dançar. Só não pode reclamar.'); await say('marina','(happy) Obrigada, Mestre Cepilho! Agora sim: praia!'); A.cinema(0); A.follow(); await A.walk(c,12.6,15.1); c.mode='work'; }
  async function talkFlor(){ const f=A.F, n=A.count('laranja');
    if(!f.flor1){ f.flor1=1; await say('flor','Bom dia, Marina querida! Veio ver minhas meninas? Esta grandona aqui é a *Dona Laranjona*, a mais antiga do pomar.'); await say('marina','Dona Flor, a senhora viu o Mingau?'); await say('flor','Gato? Não... Mas ontem à noite as folhas cantaram um vento esquisito. E gato adora vento esquisito.'); }
    if(f.prego_pediu&&n<3&&!f.flor_ok){ f.flor_ok=1; await say('marina','Dona Flor, posso pegar umas laranjas? É pra trocar por uma machadinha... pra cortar um tronco... pra consertar a ponte... pra achar o Mingau!');
      await say('flor','Que corrente de favores mais bonita! Pode, sim.'); await say('flor','As maduras estão lá no alto da Dona Laranjona. É só dar um *chacoalhão* no tronco que elas descem sozinhas.'); return; }
    if(f.flor1>1||f.flor_ok) return say('flor',pick('flor',['Converso com as plantas todo dia. A Laranjona é a única que responde. Com laranjas.','Rega pouco, conversa muito. Esse é o segredo.','Se cair laranja na sua cabeça, é sinal de sorte. Ou de laranja.']));
    f.flor1=2; }
  async function talkMochibu(){ const n=A.talked('mochibu');
    if(n===1){ await say('mochibu','Oinc! Bom dia! Correio da Vila Ventania, entregando sorrisos desde... desde ontem. Eu sou novo aqui.'); await say('marina','(surprised) Um porquinho carteiro?');
      await say('mochibu','Já atravessei oito ilhas pra entregar uma carta, sabia? Trem, barco, balão... Uma ponte quebrada não me assusta.'); await say('mochibu','Mas hoje é minha folga. Então vou ficar aqui assustado mesmo.'); await say('marina','Tem carta pra mim?'); await say('mochibu','Hmm... (procura na bolsa) Ainda não. Mas o vento anda trazendo novidades. Sinto no focinho.'); return; }
    if(n===3){ await say('mochibu','Psiu... Sabia que eu já fui personagem principal? Era só andar pra frente e confiar nos outros. Bons tempos.'); await A.egg('mochibu'); return; }
    return say('mochibu',pick('moc',['Carta registrada, carta urgente, carta de amor... A minha preferida é carta que ninguém esperava.','Oinc! Esse vento de hoje tem cheiro de mar e de saudade.','Se você achar a nuvenzinha, me avisa. Quero mandar um cartão pra ela.'])); }
  async function talkHen(e){ const f=A.F; AUDIO.sfx('cluck');
    if(A.has('pena')||f.galinhas){ FX.bark(e,'Có!',1.2); return say('marina',pick('hen2',['As galinhas me olham como quem pergunta se sobrou bolinho.','Obrigada pela pena, dona galinha!'])); }
    const cr=A.has('bolinho')?'bolinho':A.has('broinha')?'broinha':null; if(!cr){ f.hen_foge=1; e.path=null; FX.bark(e,'Cóóó!',1.4); e.flee=A.G.t; const M0=M(); e.path=[[e.x+(e.x-M0.x)*1.2,e.y+(e.y-M0.y)*1.2]]; await wait(.3); return say('marina','(sad) As galinhas fogem toda vez que eu chego perto!'); }
    // crumbs: they all come close, peck, and one lets go of a feather
    f.galinhas=1; A.take(cr); A.cinema(1); await say('marina',cr==='bolinho'?'Piu, piu, piu! Migalhas de bolinho de chuva pra vocês!':'Piu, piu, piu! Migalhas de broinha pra vocês!'); const hens=A.ents().filter(q=>q.kind==='hen'), m=M();
    for(const h of hens){ h.busy=1; h.path=[[m.x+(Math.random()-.5)*1.2+(h.x-m.x)*.1,m.y+(Math.random()-.5)*1.2+.4]]; h.spd=1.6; } FX.chips(m.x,m.y+.4,.5,10,'#f2c06b'); await wait(1.6); for(const h of hens) FX.bark(h,'Có có!',1);
    await wait(1); hens[0].flee=A.G.t; AUDIO.sfx('cluck'); FX.puff(hens[0].x,hens[0].y,.4,6,'#ffffff',{sp:.5,up:.6,r:3}); await wait(.6); await A.give('pena'); for(const h of hens) h.busy=0; A.cinema(0); await say('marina','(happy) Uma pena branquinha! Fofinha que só.'); }
  async function talkDog(e){ const n=A.talked('biscoito'); AUDIO.sfx('woof'); if(n<3){ FX.heart(e.x,e.y,1); return say('marina',pick('dog',['O Biscoito ronca alto até pra um cachorro.','Ele mexe as patinhas dormindo. Deve estar sonhando que corre atrás do Mingau.'])); }
    e.mode='roll'; e.modeT=A.G.t; FX.heart(e.x,e.y,1.2); await say('marina','(happy) Ele virou de barriga pra cima! Quer carinho na barriga!'); if(n===3) await A.egg('biscoito'); await wait(1.2); e.mode='sleep'; }
  // ---------- the forest ----------
  async function talkRaposa(){ const n=A.talked('raposo'), f=A.F;
    if(n===1){ await say('raposo','(sly) Ora, ora... uma menina no bosque. Procurando algo branquinho, miador, de coleira azul, talvez?'); await say('marina','(surprised) Você viu o Mingau?!');
      await say('raposo','Raposas veem tudo e contam a metade. A metade que eu conto é esta: o seu gato seguiu um *ventinho filhote* até onde o vento mora.'); await say('marina','E onde o vento mora?'); await say('raposo','Ah... isso já é a outra metade.'); return; }
    if(A.has('lanterna')) return say('raposo','Essa lanterna está com fome de luz. E os luminhos da ilha adoram uma lanterna vazia... Se você conseguir chegar até eles.');
    if(n===2) return say('raposo','Uma dica de graça, porque hoje acordei generosa: *para atravessar o escuro, leve a luz de quem nunca dorme*.');
    if(n===5){ await narr('A raposa olha para os lados, sobe na pedra e dá três rodopios com o rabo levantado.'); await say('raposo','Raposas também dançam. Só não na frente de ninguém. Você não viu nada.'); await A.egg('raposa'); return; }
    if(f.tartaruga_vista&&!f.tartaruga_acordada) return say('raposo','A velha tartaruga? Dorme desde a primavera. Dizem que só acorda espirrando.');
    return say('raposo',pick('rap',['Hmm? Já te dei a minha metade de hoje.','O vento conta segredos pras folhas. As folhas contam pra mim. Eu conto pra quem merece.','Tem gente que procura com os olhos. Os melhores procuram com o nariz.'])); }
  async function talkTartaruga(e){ const f=A.F;
    if(!f.tartaruga_acordada){ f.tartaruga_vista=1;
      if(!A.has('pena')){ if(!f.tart1){ f.tart1=1; await say('marina','(surprised) Isso não é uma pedra... é uma tartaruga gigante! Com uma árvore nas costas!'); } await say('marina',f.ilha_vista?'Dona Tartaruga? ... Ela dorme tão fundo que nem a arvorezinha dela acorda. Se ela acordasse, será que me levaria até a ilha?':'Dona Tartaruga? ... Ela dorme tão fundo que nem a arvorezinha dela acorda.'); return; }
      // the feather: tickles, a gigantic sneeze, and she wakes up
      A.cinema(1); await say('marina','Desculpa, Dona Tartaruga... só umas cocegazinhas.'); await A.cam(e.x+1.4,e.y,.6,A.zoom(1.25),.7); M().mode='lift'; for(let k=0;k<3;k++){ AUDIO.sfx('tick'); await wait(.35); }
      await wait(.5); AUDIO.sfx('sneeze'); A.shake(6,.6); FX.splash(e.x+1.9,e.y+.2,1); FX.leaves(e.x,e.y,2,14); FX.puff(e.x+1.6,e.y,.6,10,'#ffffff',{sp:1.4,up:.2,r:5}); M().mode='idle'; e.mode='idle'; f.tartaruga_acordada=1; A.take('pena'); await wait(.8);
      await say('tartaruga','Hmmmm... quem... ousa... fazer... cocegazinhas... numa senhora... de trezentos... anos?'); await say('marina','(happy) Desculpa! Eu sou a Marina. Preciso chegar na ilha do lago.'); await say('tartaruga','A ilha... dos Luminhos... Sobe. Mas segura... firme. Eu vou... depressa.');
      await narr('(Ela não foi depressa.)'); A.cinema(0); A.follow(); await MINI.turtle('ilha'); return; }
    if(A.here()==='bosque') return MINI.turtle(f.tart_ilha?'volta':'ilha'); }
  async function talkElder(){ const f=A.F; f.ilha_vista=1;
    if(A.has('lanternaacesa')) return say('marina','Os luminhos dançam em volta da árvore anciã... e dentro da minha lanterna também.');
    if(!A.has('lanterna')){ await say('marina','(surprised) A árvore mais velha do mundo... e esses pontinhos de luz com carinha!'); await say('marina','São os *luminhos*. Parecem vaga-lumes, mas sorriem. Como eu levaria um pouquinho dessa luz comigo?'); return; }
    await say('marina','Luminhos, vocês me emprestam um pouquinho de luz? É pra atravessar o escuro e achar o Mingau.'); await narr('Os luminhos rodopiam, curiosos. Alguns chegam pertinho... e fogem rindo.'); await MINI.luminhos();
    A.take('lanterna'); await A.give('lanternaacesa'); f.luminhos=1; await narr('As folhas da árvore anciã farfalham como quem diz: *vá com coragem*.'); }
  async function talkTronco(){ const f=A.F;
    if(f.tronco_cortado) return say('marina','Só sobrou o toco. Daqui a pouco um cogumelo vai morar aí.');
    if(!A.has('machadinha')){ if(f.cepilho_pediu){ f.tronco_visto=1; await say('marina','Um tronco seco caído, bem como o Mestre Cepilho falou!'); return say('marina','(sad) Mas não dá pra cortar com as mãos... Preciso de uma ferramenta.'); }
      return say('marina','Um tronco velho caído. Os besouros fizeram um castelo aqui dentro.'); }
    A.cinema(1); const tr=A.prop('tronco'); await A.cam(tr.x,tr.y,.4,A.zoom(1.2),.6); await say('marina','Corta pra frente, nunca na direção do dedo...');
    for(let k=0;k<4;k++){ M().mode='chop'; M().modeT=A.G.t; await wait(.32); AUDIO.sfx('chop'); FX.chips(tr.x+.6,tr.y,.4,6,'#e6c89a'); A.shake(2,.15); await wait(.28); }
    f.tronco_cortado=1; M().mode='idle'; FX.puff(tr.x,tr.y,.3,10,'#f0e2c4',{sp:1,up:.4,r:4.5}); AUDIO.sfx('build'); await wait(.5); await A.give('toras'); A.cinema(0); A.follow(); await say('marina','(happy) Toras! Agora é levar pro Mestre Cepilho.'); }
  async function talkOak(){ if(A.has('machadinha')&&!A.F.tronco_cortado){ await narr('Marina levanta a machadinha... e um pontinho de luz espia de dentro do buraco do tronco, assustado.'); await say('marina','(surprised) Ai! Desculpa, árvore! Você está bem viva. Eu vou cortar só o tronco *seco*.'); return; }
    return say('marina',pick('oak',['Esse carvalho deve ter mil anos. O buraco no tronco parece um rosto dormindo.','Se eu encosto o ouvido, parece que ele ronca.'])); }
  async function talkShrine(){ const n=A.talked('shrine'); if(n===1){ await narr('Marina junta as mãos diante do altarzinho de pedra.'); await say('marina','Que o Mingau esteja bem, quentinho e de barriga cheia.'); return; } return say('marina','Alguém deixou uma flor fresca aqui. O bosque cuida de quem cuida dele.'); }
  async function talkFrogs(){ const n=A.talked('sapos'), done=!!A.G.SAVE().eggs.sapos; AUDIO.sfx('croak',{n}); const s=A.ents().filter(q=>q.kind==='frog'); for(const q of s) q.u=.001; FX.note(s[0].x,s[0].y,.6,'#3f9c4c');
    if(n===1) await say('marina','(happy) Os sapos estão ensaiando um coral! Cada um só sabe uma nota...');
    const go=await A.ask('marina',done?'(happy) O coral quer cantar de novo?':'(think) Será que eu consigo reger?',['Reger o coral','Só escutar']); if(go!==0) return; const ok=await MINI.frogs(); if(!ok) return;
    await narr('Os sapos coaxam juntos, afinadinhos: um acorde inteiro!'); if(!done) await A.egg('sapos'); }
  // ---------- the beach ----------
  async function talkAnzol(){ const f=A.F, n=A.talked('anzol');
    if(!f.anzol1){ f.anzol1=1; await say('anzol','Ahoy, Marina! Pescando desde a madrugada. Até agora: uma bota, um guarda-chuva e uma ideia.'); await say('marina','Seu Anzol, o senhor viu o Mingau?');
      await say('anzol','Vi, sim! De madrugadinha, um gatinho branco correndo atrás de uma nuvenzinha que ventava ao contrário.'); await say('anzol','Os dois entraram no *Túnel da Velha Mina*, ali nas pedras. Ninguém entra lá há anos. É escuro feito barriga de baleia.');
      await say('anzol','Do outro lado do morro fica a *Colina dos Ventos*. Dizem que é lá que o vento faz ninho.'); return; }
    if(n===4){ await narr('A vara verga! Seu Anzol puxa com toda a força...'); AUDIO.sfx('splash'); FX.splash(17.5,19,1); await say('anzol','Fisguei! ... É a mesma bota de hoje cedo. Acho que ela gosta de mim.'); await A.egg('bota'); return; }
    return say('anzol',pick('anz',['Peguei uma garrafa com um bilhete: "Socorro, estou preso numa garrafa". É do meu primo. Ele é assim.','O barco que o Mestre Cepilho fez boia, sim. De lado, mas boia.','Peixe é que nem gato: some quando você chama e aparece quando você desiste.'])); }
  async function talkMare(){ const f=A.F;
    if(f.tunel_escuro&&!f.mare1){ f.mare1=1; A.cinema(1); await say('marina','(sad) Dona Maré... o Mingau entrou no túnel da mina. Eu tentei ir atrás, mas é escuro demais. Eu não consegui.');
      await say('mare','Ah, o escuro. Ele é grande por fora e pequenininho por dentro.'); await say('mare','Coragem não é não ter medo, Marina. Coragem é levar uma luzinha junto.');
      await say('mare','Tome. Era a lanterna do meu avô, que trabalhou na mina a vida inteira.'); await A.give('lanterna'); await say('mare','Ela não usa vela, nem óleo. Só acende com *luminhos*, os espíritos de luz do Bosque.');
      await say('mare','Eles vivem na *ilha do lago*, em volta da árvore mais velha do mundo. Peça com jeitinho.'); await say('capitao','Luminhos! Luminhos! Craaac!'); await say('mare','Sua mãe também tinha medo do escuro, sabia? E mesmo assim atravessou o mar inteiro.'); A.cinema(0); return; }
    if(!f.mare1){ if(!f.mare0){ f.mare0=1; await say('mare','Olá, pequena. O vento me contou que você viria.'); await say('marina','O vento... fala com a senhora?'); await say('mare','Fala com todo mundo. Pouca gente escuta.'); return say('mare','Seu gatinho passou correndo pela praia de madrugada. Tão branquinho que parecia espuma.'); }
      return say('capitao',pick('cap',['Terra à vista! Craaac!','Biscoito! Biscoito! ... Não o cachorro. O de comer.','Craaac! Lava a louça! Craaac!'])); }
    if(A.has('lanternaacesa')) return say('mare','Que luz bonita. Igualzinha à da sua mãe quando ela ria.');
    return say('mare','A lanterna ainda está com fome de luz? Os luminhos vivem na ilha do lago, no Bosque.'); }
  async function talkCastle(){ const p=A.prop('castelo'), n=A.talked('castelo'); if(n<3){ p.lvl=n; AUDIO.sfx('build'); FX.puff(p.x,p.y,.2,5,'#efd391',{sp:.4,up:.4,r:3}); return say('marina',n===1?'Mais uma torre! Um castelo pra quando o Mingau voltar.':'E uma bandeirinha no topo! Ficou lindo.'); }
    if(n===3){ await narr('Uma onda caprichosa sobe a areia...'); AUDIO.sfx('splash'); FX.splash(p.x+.4,p.y+.4,1); p.lvl=-1; await wait(.5); await say('marina','(sad) ...e levou o castelo inteirinho.'); await say('marina','(happy) Tudo bem. Castelo de areia é feito pra isso mesmo.'); await A.egg('castelo'); setTimeout(()=>{ p.lvl=0; },8000); return; } }
  async function talkShell(){ if(A.has('concha')) return say('marina','Já tenho a concha mais bonita da praia.'); await say('marina','Uma concha com espiral cor-de-rosa! Se eu encosto no ouvido...'); AUDIO.sfx('lullaby',{soft:1}); await narr('...ouve-se o mar. E, bem longe, alguém cantarolando uma canção conhecida.'); await A.give('concha'); }
  // the tunnel mouth: the first time it is too dark; with the luminhos, she goes in
  async function mine(){ const f=A.F; if(!A.has('lanternaacesa')){ A.cinema(1); f.tunel_escuro=1; M().mode='scared'; AUDIO.sfx('bats'); await say('marina','(scared) Tá tão escuro lá dentro... E se tiver morcegos?'); await wait(.5); AUDIO.sfx('bats'); await say('marina','(scared) ...Tem morcegos.');
      await say('marina','(sad) Não... Eu não consigo. Preciso de luz. Muita luz.'); M().mode='idle'; await A.walk(M(),6.3,9.6); A.cinema(0); return; }
    if(!f.tunel1){ f.tunel1=1; await say('marina','(happy) Com os luminhos comigo, o escuro fica pequenininho. Mingau, estou indo!'); } return A.travel('tunel','praia'); }
  // ---------- the old mine ----------
  async function talkTrolinho(){ const f=A.F; if(!f.trol0){ f.trol0=1; await say('marina','Um trolinho de mina! Igual ao do livro do Vovô. É só bombear a alavanca que ele anda.'); }
    return MINI.ride(); }
  async function talkLever(){ const f=A.F; f.desvio=f.desvio?0:1; AUDIO.sfx('clank'); A.shake(1.5,.2); FX.puff(8.4,5.6,.4,4,'#9a8f9e',{sp:.4,up:.3,r:3}); await wait(.3);
    return say('marina',f.desvio?'Clanc! Agora os trilhos descem pra direita.':'Clanc! Os trilhos voltaram a subir pra esquerda.'); }
  async function talkMineSign(){ await say('marina','A placa diz: "Veio velho, pra cima. Saída do morro, pra baixo."'); return say('marina','(think) Então, pra sair, os trilhos precisam ir... pra baixo. Pela alavanca!'); }
  async function talkCrystal(){ const n=A.talked('cristal'); AUDIO.sfx('crystal',{n}); if(n===4){ await narr('Os cristais respondem uns aos outros, tlim, tlom, tlim... como um sino de vento debaixo da terra.'); await A.egg('cristais'); } }
  // ---------- the hill of the winds ----------
  async function talkZeca(){ const f=A.F;
    if(!f.zeca1){ f.zeca1=1; await say('zeca','Ei! Quem é você? Veio pelo túnel da mina? Corajosa!'); await say('zeca','Eu sou o Zeca. Eu cuido das cabras e as cabras cuidam de mim.'); await say('marina','Eu sou a Marina. Estou procurando o meu gatinho, o Mingau.');
      await say('zeca','Um gatinho branco de coleira azul? Passou aqui correndo atrás do *Sopro*!'); await say('marina','Sopro?'); await say('zeca','É um ventinho filhote. Brincalhão, mas não faz por mal. Ele mora no *Pico do Vento*, do outro lado da ponte de cordas.');
      await say('zeca','Cuidado na ponte: quando vier a rajada, segure firme e espere passar.'); return; }
    if(!f.zeca2){ f.zeca2=1; await say('zeca','Lá no Pico tem os *sinos de vento*. Diz a lenda que quem toca a canção certa acalma até tempestade.'); await say('zeca','Tinha uma moça que vinha tocar os sinos, faz tempo. De vestido vermelho, que nem o seu. Cantava sempre a mesma canção...');
      await say('marina','(surprised) ...uma moça de vestido vermelho?'); await say('zeca','Depois ela foi embora, num navio de velas. Nunca mais ouvi aquela canção.'); await say('marina','(think) A mamãe...'); return; }
    if(f.final_pico) return say('zeca','O Sopro agora vem brincar com as minhas cabras toda tarde. Elas adoram ventinho no pelo.');
    return say('zeca',pick('zec',['A Fofoca é a cabra mais esperta. Ela come até o que não deve. Principalmente o que não deve.','Daqui de cima dá pra ver o mar inteiro... e mais um pouco.','Quando o vento está calmo, dá pra ouvir os sinos lá do Pico. Tlim... tlom...'])); }
  async function talkGoat(e){ const n=A.talked('cabras'); AUDIO.sfx('baa',{n}); FX.bark(e,['Béé!','Méé?','Bééé...','Mééé!'][n%4],1.2); e.seenB=1; const all=A.ents().filter(q=>q.kind==='goat'); if(all.every(q=>q.seenB)&&!A.G.SAVE().eggs.cabras){ await wait(.6); await narr('As quatro cabras berram juntas, cada uma numa nota. Um coral de cabras!'); await A.egg('cabras'); } }
  async function talkMingau(){ const f=A.F; if(f.final_pico) return; if(!f.pico) return;
    AUDIO.sfx('meow'); await say('mingau','(scared) Miau! Miaaau!'); return say('marina','(sad) Calma, Mingau! Eu vou dar um jeito!'); }
  async function talkSopro(){ if(!A.F.pico) return; AUDIO.sfx('wind'); await say('sopro','Fufufu!'); return say('marina','Sopro, por favor, para de rodopiar! O Mingau está com medo!'); }
  async function arrivePico(){ const f=A.F; if(f.pico||f.final_pico) return; f.pico=1; A.cinema(1); const m=npc('mingau'), s=npc('sopro'); await A.cam(22.2,6.8,4,A.zoom(1.1),.9);
    AUDIO.sfx('meow'); await say('marina','(surprised) MINGAU!'); await say('mingau','(scared) Miaaau!'); await say('marina','Ele está lá no alto da pedra, todo arrepiado com o vento!');
    s.hold=1; s.x=21.4; s.y=7.8; s.z=2.6; AUDIO.sfx('wind'); FX.wind(21.6,7.6,6); await say('sopro','Fufufu!'); await say('marina','Você é o Sopro! Foi você que trouxe o Mingau até aqui?'); await say('sopro','Fu... fufu! (rodopia)'); s.hold=0;
    await narr('Quanto mais o Sopro se agita, mais o vento sopra. E mais o Mingau se encolhe lá em cima.'); await say('marina','(think) Os sinos de vento... a canção que acalma até tempestade...'); A.cinema(0); A.follow(); }
  async function talkChimes(){ const f=A.F; if(f.final_pico) return say('marina','Os sinos agora tocam sozinhos, bem baixinho, com o vento calmo.');
    if(!f.caixinha){ await say('marina','(think) Cinco sinos, cinco cores... A canção que a mamãe cantava é a da caixinha de música!'); return say('marina','(sad) Mas eu não lembro direito como era. Preciso ouvir de novo, lá em casa, na janela.'); }
    await say('marina','A canção da caixinha... Amarelo... depois verde... Vou tentar!'); const ok=await MINI.chimesPlay(); if(ok) await finale(); else await say('marina','(think) Se eu esquecer a canção, é só tocar no botão da notinha: eu lembro a melodia.'); }
  async function finale(){ const f=A.F, m=npc('mingau'), s=npc('sopro'); f.final_pico=1; A.cinema(1); A.G.gust=.2; AUDIO.playSong('title');
    await narr('Os sinos cantam a canção da caixinha. O vento vai se aquietando, devagarinho, como quem escuta.'); s.hold=1; s.x=22; s.y=7; s.z=3.6; await wait(.6);
    await narr('O Sopro para de rodopiar. Fecha os olhos. E sorri.'); for(let k=0;k<30;k++){ s.x+=(22.6-s.x)*.1; s.y+=(6.6-s.y)*.1; s.z+=(5.6-s.z)*.1; await wait(.03); }
    m.mode='idle'; AUDIO.sfx('meow'); await wait(.4); for(let k=0;k<40;k++){ const u=k/39; m.z=6.25*(1-u)+0; m.x=22.6+(M().x+.4-22.6)*u; m.y=6.4+(M().y-.2-6.4)*u; s.z=m.z+.6; s.x=m.x; s.y=m.y; await wait(.035); }
    m.z=0; FX.heart(M().x,M().y,1.6); FX.heart(m.x,m.y,1.2); AUDIO.sfx('item'); M().mode='hug'; await wait(.4);
    await say('marina','(happy) Mingau! Meu Mingauzinho!'); await say('mingau','Miau... (prrrrr)'); await say('marina','(happy2) Nunca mais me assusta assim, ouviu?'); M().mode='idle';
    s.z=1.8; await say('sopro','Fu... fufu? (bem baixinho)'); await say('marina','Tudo bem, Sopro. Você só queria um amigo pra brincar, né?'); await narr('O Sopro faz que sim, inteirinho, de cima a baixo.');
    await narr('Então ele sopra de levinho na mão da Marina. E ali fica uma pena azul, leve como um assobio.'); await A.give('penaazul');
    await say('sopro','FUUUUU!'); FX.wind(s.x,s.y,10); AUDIO.sfx('wind'); for(let k=0;k<40;k++){ s.size=1+k/39*5; await wait(.03); }
    await say('marina','(surprised) Você ficou enorme! Você vai... levar a gente pra casa?!'); await MINI.flight(); }
  // ---------- the evening, at home ----------
  function endTalk(id){ const L={vovo:['Eu disse: gato que segue o vento sempre volta. Só não disse que voltava de nuvem!','Vou fazer um passarinho de madeira pro Sopro. Esse não vai pro fogão.'],tito:['A NUVENZINHA! Eu disse! Eu disse que ela tinha olhinho!','Mãe! Mãe! A nuvem de olhinho!'],lia:['Será que o Sopro quer ser a nossa pipa?','Ele é tão fofinho que dá vontade de morder.'],
      broa:['Pão doce pra todo mundo! Até pra nuvem, se nuvem comer.','Fiz uma broinha em formato de gato. Ficou parecendo um pão.'],prego:['Uma nuvem que carrega gente! Preciso inventar uma dessas. Quanto será que custa? Umas mil laranjas?','A ponte aguentou a vila inteira dançando. Bom trabalho do Cepilho.'],
      cepilho:['Vou fazer um banquinho pro Mingau. Com almofada!','Quando quiser viajar, me avisa. Faço até barco. E esse boia!'],flor:['A Laranjona mandou dizer que está orgulhosa de você.','As folhas estão cantando bonito hoje. Vento bom é vento de volta.'],mochibu:['Oinc! Entreguei a carta mais importante do dia!','Porto das Nuvens? Eu conheço o caminho! Bom... conheço o primeiro pedaço.']}[id];
    return async()=>say(id,L[(A.talked('end'+id)-1)%L.length]); }
  async function homecoming(){ const f=A.F; A.cinema(1); const v=npc('vovo'), mb=npc('mochibu'); await A.cam(14.2,11.6,0,A.zoom(1.05),.6);
    await say('vovo','Eu disse: gato que segue o vento sempre volta. Só não disse que voltava de nuvem!'); await say('lia','A NUVENZINHA! Eu disse! Eu disse que ela tinha olhinho!'); await say('broa','Pão doce pra todo mundo! Até pra nuvem, se nuvem comer!');
    AUDIO.sfx('oink'); await A.walk(mb,14.9,12.9); await say('mochibu','Oinc! Correio! Carta pra Marina! Chegou com o vento, agorinha mesmo!'); await A.give('carta');
    await narr('"Minha Marina, o vento daqui me contou que você ficou corajosa. Sinto saudade do seu riso e do ronronar do Mingau."'); await narr('"Quando as pipas do outono voarem, procure o *Porto das Nuvens*. Estarei esperando. — Mamãe"');
    await say('marina','(surprised) O Porto das Nuvens...'); await say('sopro','Fufu!'); await say('marina','(happy) Vovô... acho que eu vou precisar de uma mochila maior.'); await say('vovo','(happy) Ha! Mochila, sanduíche e meia de dormir. O resto, a coragem leva.');
    f.cap1=1; A.cinema(0); A.save(); await wait(.6); await endCard(); }
  async function endCard(){ const S=A.G.SAVE(), mins=Math.max(1,Math.round(S.time/60)), eggs=Object.keys(S.eggs).length;
    UI.cardOpen(`<h2>${T_('Fim do Capítulo {n}',{n:1})}</h2><p class="story">${T_('O Mingau voltou para casa, o Sopro ganhou uma amiga e a Marina ganhou um caminho: o Porto das Nuvens.<br>Naquela noite, a caixinha de música tocou até ela dormir... e a Marina sonhou.')}</p><div class="totals"><span>${T_('{n} min de aventura',{n:mins})}</span><span>${T_('{n} de {m} segredos',{n:eggs,m:EGGS})}</span></div><div class="btns"><button class="main" id="ecc2">${T_('Capítulo 2: o sonho')}</button><button id="ecst">${T_('Passear pela vila')}</button><button id="ecti">${T_('Tela inicial')}</button></div>`,'page');
    const G1=A.G; document.getElementById('ecc2').onclick=()=>{ AUDIO.sfx('tap'); UI.cardClose(); A.wipe(()=>{ G1.hasSave(2)?G1.cont(2):G1.newGame(2); }); };
    document.getElementById('ecst').onclick=()=>{ AUDIO.sfx('tap'); UI.cardClose(); }; document.getElementById('ecti').onclick=()=>{ AUDIO.sfx('tap'); UI.cardClose(); A.wipe(()=>A.G.toTitle()); }; }
  // ---------- things to tap in each place ----------
  const S=(id,at,o)=>Object.assign({id,at},o);
  function spots(key,G){ const f=A.F, L=[];
    if(key==='vila'){ L.push(S('janela',[4.05,6.25,1.2],{r:26,stand:[4.1,7.05],use:async()=>{ if(f.final) return say('marina','A caixinha de música da mamãe. Hoje ela vai tocar até eu dormir.'); await say('marina','A caixinha de música da mamãe...'); const heard=await MINI.musicbox(); if(!heard&&!f.caixinha) return say('marina','(think) Depois eu escuto com calma até o fim.'); const first=!f.caixinha; f.caixinha=1; if(first){ await say('marina','(sad) A canção que a mamãe cantava pra gente dormir. Amarelo, verde, azul, verde, amarelo, laranja...'); await say('marina','O Mingau adorava essa música. Ele ronronava no compasso.'); } }}));
      L.push(S('porta',[6.05,5.05,.7],{r:22,stand:[6.6,5.4],use:()=>say('marina',f.final?'Casa! E o Mingau já está procurando a caminha dele.':'Lá dentro só tem a caminha vazia do Mingau. Ele não está em casa.')}));
      L.push(S('ponte',[14.25,17.5,.3],{r:40,stand:[14.25,15.55],when:()=>!A.F.ponte_ok,use:async()=>{ if(!f.ponte_vista){ f.ponte_vista=1; await say('marina','(surprised) A ponte! A ventania de ontem levou metade das tábuas!'); } return say('marina','Não dá pra pular... Quem conserta coisas de madeira aqui na vila?'); }}));
      L.push(S('laranjeira',[20.5,13.6,2.2],{r:44,stand:[21.35,14.55],use:async()=>{ if(f.final) return say('marina','A Dona Laranjona dormindo debaixo das estrelas.'); if(!f.flor_ok){ return say('marina',f.prego_pediu?'A Dona Laranjona, cheia de laranjas maduras! Mas é da Dona Flor... Melhor pedir antes.':'A Dona Laranjona, a laranjeira mais antiga do pomar da Dona Flor.'); } if(A.count('laranja')>=3||A.has('machadinha')||f.tronco_cortado) return say('marina','Ela já me deu laranjas suficientes. Obrigada, Dona Laranjona!'); await MINI.shake(A.prop('laranjeira')); }}));
      L.push(S('fonte',[14.6,10.2,.8],{r:36,use:()=>say('marina',pick('fonte',['Eu ia jogar uma moeda pra fazer um desejo... mas só tenho um botão. Serve botão?','Desejo que o Mingau esteja bem. Pronto. A fonte guarda segredo.']))}));
      L.push(S('poco',[25.6,14.6,.7],{r:26,use:async()=>{ await say('marina','Mingau? Mingaaau?'); await narr('...gaaau... gau... au...'); await say('marina','(surprised) O poço respondeu!'); await A.egg('poco'); }}));
      L.push(S('moinho',[22.8,4.6,3],{r:44,use:async()=>{ const p=A.G.props.find(q=>q.t==='moinho'); const n=A.talked('moinho'); p.spin=(p.spin||0)+3; AUDIO.sfx('wind'); if(n<4) return say('marina',pick('moi',['O moinho gira com o vento. Quando ele para, o Vovô diz que o vento foi tomar café.','Se eu sopro com força, ele gira mais! ...Acho.','Vush!'])); await narr('Marina sopra com toda a força... e o moinho dispara a girar!'); for(let k=0;k<30;k++){ p.spin+=.4; await wait(.03); } await A.egg('moinho'); }}));
      L.push(S('varal',[3.8,8.9,1.3],{r:30,use:()=>say('marina','As roupas do Vovô dançando no vento. Aquela meia amarela ali é minha!')}));
      L.push(S('horta',[3.6,7.2,.2],{r:26,use:()=>say('marina','As cenouras do Vovô. Ele conversa com elas toda manhã. Elas nunca respondem, mas ficam gordinhas.')}));
      L.push(S('loja',[17.6,7.8,.9],{r:26,use:()=>talkPrego()}),S('padaria',[11.1,7.6,.9],{r:26,use:()=>talkBroa()}),S('correio',[11.2,12.1,.9],{r:24,use:()=>say('marina','O correio da vila. Toda carta da mamãe passa por aquela porta.')}));
      L.push(S('orange',[17.7,13.1,1.8],{r:34,use:()=>say('marina','Uma laranjeira novinha. Ainda tem mais flor do que laranja.')}));
      for(const e of G.ents){ if(e.kind==='hen'){ e.talk=()=>talkHen(e); e.hr=20; e.hz=.4; } if(e.kind==='dog'){ e.talk=()=>talkDog(e); e.hr=24; e.hz=.4; } } }
    if(key==='bosque'){ L.push(S('tronco',[6.7,15.6,.6],{r:40,stand:[6.6,16.6],use:talkTronco}),S('carvalho',[4.6,6.2,2.6],{r:50,stand:[5.6,7.4],use:talkOak}),S('altar',[2.4,13.1,.8],{r:26,use:talkShrine}),S('anciã',[18.6,11.9,3],{r:60,stand:[17.7,12.9],when:()=>A.G.M.x>15.6,use:talkElder}));
      L.push(S('roda',[9.0,4.4,.1],{r:36,stand:[9.0,4.5],use:async()=>{ const f=A.F; FX.burst(9.0,4.4,.3,12,['#fffbe0','#d8ff9a','#ffd6f0'],1.1); AUDIO.sfx('chime',{d:4});
        await say('marina','(happy) Uma roda de cogumelos! O Vovô diz que é aqui que as fadas dançam quando ninguém está olhando.');
        await A.narr(f.final?'Um sussurro passa pelas folhas: "Obrigado... a canção voltou para o vento..."':(f.colina?'Um sussurro passa pelas folhas: "Mais alto, Marina... onde os sinos cantam..."':'Um sussurro passa pelas folhas: "Siga o vento, Marina... siga o vento..."'));
        await say('marina',f.final?'(happy) De nada, bosque!':'(surprised) O bosque... falou comigo?!'); }}),
        S('sapos',[14.4,16.8,.3],{r:40,use:talkFrogs}),S('coruja',[1.97,15.63,1.6],{r:24,use:async()=>{ const o=(A.ents().find(q=>q.id==='coruja')); if(o) o.peek=A.G.t; AUDIO.sfx('voice',{o:1,k:-5}); await say('marina','Uma coruja cochilando! Ela abriu um olho só... e fechou de novo. De dia ela finge que é enfeite de árvore.'); }})); }
    if(key==='praia'){ L.push(S('castelo',[10.6,11.4,.4],{r:26,use:talkCastle}),S('concha',[13.4,13.6,.1],{r:18,when:()=>!A.has('concha'),use:talkShell}),S('farol',[22.6,4.4,4.6],{r:50,use:()=>say('marina','O farol da Dona Maré. À noite ele pisca devagarinho, como quem conta história pros barcos.')}));
      L.push(S('barcos',[19.2,15.6,.2],{r:30,use:()=>say('marina','"Esperança" e "Teimosa". Os barcos têm o mesmo nome das pipas do Tito e da Lia.')}),S('redes',[14.4,10.6,1],{r:30,use:()=>say('marina','Redes secando no vento. Cheiram a mar e a sopa de peixe.')})); }
    if(key==='tunel'){ L.push(S('alavanca',[8.4,5.6,.6],{r:26,use:talkLever}),S('placa',[7.2,5.4,1.6],{r:26,use:talkMineSign}),S('cristal',[3.4,4.6,.6],{r:24,use:talkCrystal}),S('cristal2',[6.6,9.6,.6],{r:24,use:talkCrystal}),S('cristal3',[11.2,6.2,.6],{r:24,use:talkCrystal}),S('entulho',[17.8,2.4,.6],{r:40,use:()=>say('marina','Desmoronou faz muito tempo. Por aqui só passa morcego.')})); }
    if(key==='colina'){ L.push(S('sinos',[21.2,8.6,1.4],{r:44,stand:[20.5,9.7],use:talkChimes}),S('cabana',[7.7,4.9,1],{r:34,use:()=>say('marina','A cabana do Zeca. Tem mais cabra do que gente morando aí.')}),S('moinhoc',[15.4,13.8,3],{r:40,use:()=>say('marina','Aqui em cima os moinhos giram sem parar. O vento mora pertinho.')}));
      for(const e of G.ents) if(e.kind==='goat'){ e.talk=()=>talkGoat(e); e.hr=26; e.hz=.6; } }
    return L; }
  // ---------- exits ----------
  async function exit(x){ if(x.to==='tunel'&&A.here()==='praia') return mine(); if(A.here()==='colina') return A.travel('tunel','colina'); await A.leave(x); return A.travel(x.to,x.entry); }
  // ---------- arriving somewhere ----------
  async function arrive(key,entry){ const S0=A.G.SAVE(), first=!S0.seen[key]; S0.seen[key]=1; A.save(); if(first||A.F.final&&key==='vila'&&!A.F.cap1) UI.toast(WORLD.S[key].name,{vila:'onde o vento mora nos bolsos',bosque:'onde as árvores cochicham',praia:'areia, conchas e um farol',tunel:'escuro como barriga de baleia',colina:'acima das nuvens'}[key],3);
    if(key==='tunel'&&first){ await wait(.5); await say('marina','(scared) Os luminhos iluminam só um pouquinho em volta de mim... Fica pertinho, lanterna.'); await say('marina','Trilhos... e um trolinho de mina!'); }
    if(key==='colina'&&first){ await wait(.4); await say('marina','(surprised) O céu está debaixo dos meus pés! A Colina dos Ventos fica acima das nuvens!'); }
    if(key==='bosque'&&first){ await wait(.3); await say('marina','O Bosque dos Sussurros... As folhas parecem conversar baixinho.'); }
    if(key==='praia'&&first){ await wait(.3); await say('marina','A praia! O cheiro de mar sempre me lembra a mamãe.'); } }
  // ---------- beginning ----------
  async function opening(){ A.cinema(0); UI.hud(false); await A.page('Na <b>Vila Ventania</b>, onde o vento sopra até dentro dos bolsos, mora a <b>Marina</b> com o Vovô Tonico.<br><br>A mamãe dela trabalha num navio de velas, longe, muito longe. Para a Marina não se sentir sozinha, deixou com ela um presente: o <b>Mingau</b>, um gatinho branco feito nuvem.',{art:ART3.hill});
    await A.page('Mas hoje de manhã... a caminha do Mingau estava vazia.<br><br>Só ficou uma trilha de patinhas na janela e um redemoinho de vento que girava, girava, como quem dá risadinha.',{art:ART3.window1,btn:'Procurar o Mingau'});
    UI.hud(true); A.cinema(1); await wait(.6); await say('marina','(sad) Mingau? Mingauzinho...?'); await say('marina','(sad) Ele nunca some assim. Nem pra caçar borboleta.'); A.cinema(0);
    await narr('Toque no chão para a Marina andar. Toque nas pessoas e nas coisas para interagir.'); A.F.intro=1; A.save(); }
  async function resume(){ if(A.F.final&&A.here()==='vila'&&!A.F.cap1) return homecoming(); if(!A.F.intro&&!A.F.vovo1&&A.here()==='vila') return opening(); }
  // the world agrees with where Marina stands: the tortoise waits where she left it, the cart waits on her side of the mine,
  // and a finale that never finished is played again from the chimes
  function fix(key,pos){ const f=A.F, S0=A.G.SAVE(); if(!S0) return;
    if(f.final_pico&&!f.final){ f.final_pico=0; delete S0.inv.penaazul; }
    if(key==='bosque') f.tart_ilha=island('bosque',pos[0],pos[1])?1:0;
    if(key==='tunel') f.trol_fim=island('tunel',pos[0],pos[1])?1:0; }
  function island(key,x,y){ if(key==='bosque') return Math.hypot(x-18.3,y-12.2)<2.6; if(key==='tunel') return x>15.5&&y>8; return false; }
  // the map of the region for this chapter
  const MAP={keys:['vila','bosque','praia','tunel','colina'],spots:{vila:[.52,.47],bosque:[.8,.32],praia:[.62,.79],tunel:[.22,.67],colina:[.2,.24]}, wide:{vila:[.49,.45],bosque:[.82,.32],praia:[.6,.76],tunel:[.24,.72],colina:[.17,.3]},
    lands:[['vila',1.15,'#9be06b'],['bosque',1,'#5fae5a'],['praia',1,'#f7e4b0'],['tunel',.8,'#b9ab98'],['colina',.9,'#a2dd6e']],clouds:['colina'],links:[['vila','bosque'],['vila','praia'],['praia','tunel'],['tunel','colina']],bg:'#bfe6f5'};
  return {WHO,ITEMS,ORDER,EGGS,MAP,START:'vila',LOOK:'marina',tod,lantern,music,wipeCol,cant,think,hint,people,spots,exit,arrive,opening,resume,homecoming,endCard,arrivePico,finale,talkElder,fix,island};
})();
// the chapter being played lends its story to everyone else (switched by STORY.use)
const STORY=Object.assign({ch:1},STORY1);
