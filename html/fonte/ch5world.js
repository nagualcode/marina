// ===== Marina — chapter 5: the day of whispers. A home with a piano, a street with a crossing, a square in flower, and a school that keeps a secret =====
(()=>{
  const S=WORLD.S, PI=Math.PI, Q=PI/4, city=o=>Object.assign({city:1,halo:'rgba(255,255,255,.2)',sea:'#e9dcc8',sea2:'#d8c8ae',path:'#eadcc0',pathEdge:'#cdb995',soil:['#d9ccb4','#c4b59a','#6f7a6a'],water:'#7fc6d6',deep:'#4f9fb8'},o);
  const GR=['#96d65e','#86c950','#5aa23e'], ME=['#b6dc66','#a6cf5a','#74a640'], SA=['#ffe9b4','#f7dba0','#d9b676'];
  const room=(sea,p,pat,o)=>Object.assign({sea,sea2:sea,soil:['#c99a68','#a97a4c','#7a5636'],water:'#5cc4f0',deep:'#43a9de',path:'#eadcc0',pathEdge:'#cdb995',halo:'rgba(0,0,0,0)',sky:['#2a2034','#4a3850','#6a4f5a'],pat:{p:pat},ground:{p}},o);
  Object.assign(BIOME,{
    rua5:city({pat:{p:4,r:0},ground:{p:['#eadfce','#ddd0bc','#b3a48e'],r:['#767d88','#6b727d','#525863'],g:GR,f:GR,m:ME,s:SA}}),
    praca5:city({pat:{p:4,r:8},ground:{p:['#efe2cc','#e2d3ba','#b9a88c'],r:['#e2b493','#d5a481','#a87a5c'],g:GR,f:GR,m:ME,s:SA}}),
    casa5:room('#3a2a3c',['#e2b27c','#d4a26a','#a87a4c'],9), quarto5:room('#33304e',['#e8c496','#dcb584','#b08a5c'],9),
    botica5:room('#26383a',['#f3efe4','#e2dccd','#b5ad9c'],0,{soil:['#b8c4b8','#94a498','#66786c']}), escola5:room('#2c2a4a',['#eec58c','#e0b478','#b38a54'],9)});
  const P=(x,y,w,d,c,o)=>Object.assign({t:'predio',at:[x,y],w,d,c},o), PT=L=>L.map(([x,y])=>({t:'poste5',at:[x,y]})), IP=L=>L.map(([x,y,v,k])=>({t:'ipe5',at:[x,y],v:v|0,k}));

  // ---------- home: the room of the piano and the kitchen, all in one ----------
  S.casa={ id:41, name:'Casa da Marina', biome:'casa5', music:'casa', W:15, H:12, flat:1, dep3:.34, wind:{high:[.1,0],low:[.1,0]}, frame:[[1,1,2.6],[14,1,2.4],[1,11,2.4],[14,11,-.3]],
    ops:[['rect',1,1,14,11,'p']], walk:[{r:[1.55,1.6,13.5,10.5]}],
    props:[{t:'sala5'},{t:'cauda5',id:'piano',at:[4.15,3.35]},{t:'banq5',at:[2.75,3.35]},{t:'estante5',id:'estante',at:[8.75,1.22]},{t:'cozinha5',id:'cozinha',at:[10.1,1.32],L:3.86},{t:'mesa5',id:'cafe',at:[11.3,5.0]},{t:'sofa5',id:'sofa',at:[1.62,6.35]},{t:'abajur5',at:[1.45,4.75]},{t:'fone5',id:'telefone',at:[1.5,8.0]},
      {t:'tapete5',at:[6.0,7.2],R:1.75,c:'#7fc8c0',c2:'#fff6e6'},{t:'tapete5',at:[11.3,5.0],R:1.62,c:'#f3b99a',c2:'#fff0dc'},{t:'mimos5',at:[6.0,7.2]},{t:'planta5',at:[13.3,9.9],v:1},{t:'planta5',at:[7.55,1.5],v:0},{t:'planta5',at:[13.4,6.9],v:2},{t:'capacho5',at:[1.95,9.7]}],
    exits:[{at:[1.5,9.7],to:'rua',entry:'casa',label:'Rua'},{at:[6.65,1.5],to:'quarto',entry:'casa',label:'Quarto'}],
    entries:{start:[8.2,4.6,'y'],rua:[2.9,9.7,'x'],quarto:[6.65,2.9,'y'],mapa:[8.2,4.6,'y'],tapete:[7.6,7.4,'-x']} };

  // ---------- the room of the two sisters ----------
  S.quarto={ id:42, name:'Quarto das meninas', biome:'quarto5', music:'quarto', W:14, H:11, flat:1, dep3:.34, wind:{high:[.1,0],low:[.1,0]}, frame:[[1,1,2.6],[12.4,1,2.4],[1,10,2.4],[12.4,10,-.3]],
    ops:[['rect',1,1,12.4,10,'p']], walk:[{r:[1.55,1.6,11.9,9.5]}],
    props:[{t:'dormi5'},{t:'berco5',id:'berco',at:[2.75,1.95]},{t:'casinha5',id:'casinha',at:[5.05,1.5]},{t:'roupeiro5',id:'roupeiro',at:[7.35,1.4]},{t:'cama5',id:'cama',at:[10.75,2.45],a:PI/2},{t:'livros5',id:'livros',at:[1.3,4.75]},{t:'mesinha5',id:'mesinha',at:[1.5,6.75]},{t:'caixa5',id:'caixa',at:[10.7,5.6]},{t:'cesto5',id:'cesto',at:[4.1,8.3]},
      {t:'tapete5',at:[6.7,5.7],R:1.95,c:'#a98be0',c2:'#ffe9a8'},{t:'planta5',at:[11.7,9.0],v:1},{t:'capacho5',at:[1.95,8.8],c:'#a98be0'}],
    exits:[{at:[1.5,8.8],to:'casa',entry:'quarto',label:'Sala'}], entries:{casa:[2.9,8.8,'x'],mapa:[6.7,7.9,'-y'],start:[6.7,7.9,'-y']} };

  // ---------- the street ----------
  S.rua={ id:43, name:'Rua das Flores Miúdas', biome:'rua5', music:'rua', W:28, H:20, city:1, wind:{high:[.8,-.3],low:[.9,-.2]},
    ops:[['rect',0,0,28,20,'p']], areas:[{k:'r',r:[-40,7.1,70,11.3]},{k:'g',c:[8.6,17.8,5.6,1.7]},{k:'g',c:[22.4,18.0,5.0,1.7]}],
    walk:[{r:[.2,2.75,27.8,6.9]},{r:[12.1,6.4,14.5,12.0]},{r:[2.75,11.5,27.8,15.6]}], frame:[[1,1,3.8],[27,1,3.4],[1,19,2.6],[27,18,0]],
    props:[P(-9.7,-.1,3.0,2.6,'#e8b8a0',{n:4,sac:1}),P(-6.6,-.1,3.2,2.6,'#a8c8dc',{n:5,sac:2,vidro:1}),P(-3.3,-.1,3.2,2.6,'#f0d49a',{n:3,fl:['#ff6b8b','#fff']}),
      P(0,-.1,3.3,2.6,'#9ed0b0',{n:3,sac:1,gr:'#ffffff',top:1,nx:0,y:[{k:'loja',g:'flor',u:1.65,w:3.0,c:'#3f9a62',name:'FLORES',awn:['#7fd05a','#fffaf0'],luz:'#f3ffe0'}]}),
      P(3.4,-.1,3.4,2.6,'#f7cf8c',{n:4,sac:2,c2:'#ee9a5a',fw:.9,y:[{k:'loja',g:'pao',u:1.7,w:3.1,c:'#b8623a',name:'PADARIA',awn:['#ff8f5a','#fff6e6'],luz:'#ffe2a8'}]}),
      P(6.9,-.1,3.4,2.6,'#b9a8dc',{n:3,fl:['#ffd23f','#ff8fa8'],y:[{k:'loja',g:'livro',u:1.7,w:3.0,c:'#4a5f9a',name:'LIVROS',right:1,awn:['#5f7fc0','#fffaf0']}]}),
      P(10.4,-.1,3.9,2.6,'#fdf3e0',{n:4,sac:3,vidro:1,c2:'#7fd0b8',fw:1.1,ny:4,seed:5,y:[{k:'loja',g:'farm',u:1.95,w:3.6,c:'#2f9a6a',name:'FARMÁCIA',right:1,cruz:1,aviso:1,luz:'#eafff4'}]}),
      P(14.4,-.1,3.2,2.6,'#ee9a86',{n:3,sac:1,y:[{k:'loja',g:'disco',u:1.6,w:2.9,c:'#8a4a8f',name:'DISCOS',awn:['#b06ab8','#fff0fa']}]}),
      P(17.7,-.1,3.4,2.6,'#8fc8e0',{n:5,sac:2,gr:'#ffffff',y:[{k:'loja',g:'brinq',u:1.7,w:3.1,c:'#e2574a',name:'BRINQUEDOS',right:1,awn:['#ffd23f','#ff7a5a']}]}),
      P(21.2,-.1,3.2,2.6,'#f3e0a4',{n:3,fl:['#ff6b8b','#fff','#b98bf0'],y:[{k:'entrada',u:.9,w:.8,c:'#7a5ab0',n:'48',tol:'#a98be0'},{k:'garagem',u:2.25,w:1.25,c:'#a9c0cc',arte:1}]}),
      P(24.5,-.1,3.3,2.6,'#a4d4c4',{n:4,sac:1,vidro:1,y:[{k:'loja',g:'pao',u:1.65,w:3.0,c:'#7a4a34',name:'CAFÉ',awn:['#a8683f','#fff0d8']}]}),P(27.9,-.1,3.1,2.6,'#e8a8b4',{n:3,sac:2}),P(31.1,-.1,3.2,2.6,'#bcd0e8',{n:4,sac:1}),
      P(-.1,12.3,2.6,3.6,'#ffd9b0',{n:3,sac:3,ny:0,nx:3,top:1,c2:null,gr:'#ffffff',x:[{k:'jan',u:.62,w:.5,fl:['#ff6b8b','#ffd23f','#ffffff']},{k:'entrada',u:1.8,w:.86,c:'#e2574a',n:'7',tol:'#3f8fb8',v:0},{k:'jan',u:3.0,w:.5,fl:['#ff6b8b','#ffd23f','#ffffff']}]}),P(-.1,16.0,2.6,3.2,'#a8d0e8',{n:4,sac:3,ny:0,nx:3,vidro:1}),P(-.1,19.3,2.6,3.2,'#f0c0a0',{n:3,ny:0,nx:3}),
      {t:'cidade5',seed:43,bands:[{r:[-34,-34,46,-3.0],n:'-y',h:[3.6,7.2]},{r:[-36,12.3,-3.0,44],n:'-x',h:[3.4,6.4]},{r:[34.6,-.6,48,2.5],n:'+x',h:[2.6,3.6]}]},
      {t:'pista5',r:[-22,7.2,52,11.2],z:[12.1,14.5]},{t:'sema5',id:'semaforo',at:[11.6,11.85]},{t:'sema5',at:[15.0,6.65]},{t:'sinal5',at:[15.45,11.9]},...PT([[5.2,6.65],[19.4,6.65],[25.4,6.65],[6.4,11.9],[20.4,11.9]]),...IP([[2.2,6.0,1,.82],[8.3,6.1,0,.82],[22.4,6.0,1,.82],[5.0,17.6,0,1.0],[9.4,18.4,1,1.05],[12.6,17.4,2,.92],[19.4,17.8,1,1.0],[23.6,17.4,0,1.05],[26.6,18.6,1,1.0]]),
      {t:'ponto5',id:'ponto',at:[18.0,12.5]},{t:'banca5',id:'jornais',at:[23.4,13.6]},{t:'orelhao5',id:'orelhao',at:[8.6,12.3]},{t:'caixac5',id:'correio',at:[10.2,12.2]},{t:'hidra5',at:[17.6,6.5]},{t:'bici5',at:[9.0,3.3]},{t:'lixo5',at:[16.4,3.2]},{t:'lixo5',at:[13.6,15.0],c:'#4fb0c4'},{t:'baldes5',id:'flores',at:[1.4,3.15]},{t:'cbench',at:[5.6,13.2]},{t:'cbench',at:[20.8,3.6]},{t:'planta5',at:[3.7,3.0],v:0},{t:'planta5',at:[6.7,3.0],v:2},{t:'terrace',at:[25.2,4.0],list:[[0,0,1],[1.5,.2,2]]},
      {t:'chedge',r:[3.2,15.9,12.2,16.35],h:.42},{t:'chedge',r:[15.2,15.9,27.6,16.35],h:.42},{t:'auto5',at:[24.4,10.5],c:'#7fcb9a',a:PI,v:'van'},{t:'csign',at:[26.4,3.3],text:'Praça',arrow:1}],
    exits:[{at:[2.95,14.1],to:'casa',entry:'rua',label:'Casa da Marina'},{at:[13.55,2.95],to:'farmacia',entry:'rua',label:'Farmácia'},{at:[27.1,4.8],to:'praca',entry:'rua',label:'Praça do Ipê'}],
    entries:{casa:[4.4,14.1,'x'],farmacia:[13.55,4.2,'y'],praca:[25.6,4.8,'-x'],mapa:[9.6,13.9,'x']} };

  // ---------- the pharmacy of Mr. Basílio ----------
  S.farmacia={ id:44, name:'Farmácia do Seu Basílio', biome:'botica5', music:'farmacia', W:12, H:10, flat:1, dep3:.34, wind:{high:[.1,0],low:[.1,0]}, frame:[[1,1,2.6],[11,1,2.4],[1,9,2.4],[11,9,-.3]],
    ops:[['rect',1,1,11,9,'p']], walk:[{r:[1.55,4.1,10.5,8.5]},{r:[8.4,1.6,10.5,8.5]}],
    props:[{t:'botica5'},{t:'xadrez5',r:[1,1,11,9]},{t:'gavetas5',id:'gavetas',at:[3.3,1.26],w:3.66},{t:'potes5',id:'potes',at:[6.95,1.24],w:3.1},{t:'balcao5',id:'balcao',at:[4.9,3.55],w:5.6},{t:'pesa5',id:'balancona',at:[9.9,1.85]},{t:'cad5',at:[10.4,5.0],a:PI},{t:'cad5',at:[10.4,6.0],a:PI,c:'#7fd0b8'},{t:'planta5',at:[10.3,7.9],v:1},{t:'capacho5',at:[1.95,7.2],c:'#2f9a6a'}],
    exits:[{at:[1.5,7.2],to:'rua',entry:'farmacia',label:'Rua'}], entries:{rua:[2.9,7.2,'x'],mapa:[5.4,6.6,'-y'],start:[5.4,6.6,'-y']} };

  // ---------- the square ----------
  S.praca={ id:45, name:'Praça do Ipê', biome:'praca5', music:'praca', W:26, H:24, city:1, still:1, wind:{high:[.8,-.3],low:[.9,-.2]},
    ops:[['rect',0,0,26,24,'p']], areas:[{k:'r',c:[13.0,13.2,4.4]},{k:'p',c:[13.0,13.2,3.3]},{k:'r',c:[13.0,13.2,2.5]},{k:'r',r:[11.6,1.6,14.2,9.4]},{k:'r',r:[-40,3.7,11.8,5.5]},{k:'g',c:[5.4,17.4,3.9,3.3]},{k:'g',c:[21.0,8.4,3.2,2.9]},{k:'g',c:[20.0,18.0,4.7,3.6]},{k:'g',c:[5.2,8.2,2.6,2.2]},{k:'m',c:[12.4,21.4,3.4,1.5]}],
    walk:[{r:[2.7,2.6,25.2,23.2]},{r:[0,3.4,4,6.0]}], frame:[[1,1,3.4],[25,1,3.0],[1,23,2.6],[18,18,0]],
    props:[{t:'escola5',id:'escola',at:[7.2,-1.75]},P(-8.4,-1.5,3.2,2.8,'#a8c8dc',{n:4,sac:1}),P(-5.1,-1.5,3.2,2.8,'#f0c0a0',{n:3,sac:2}),P(-1.8,-1.5,3.0,2.8,'#f3e0a4',{n:4,sac:3,vidro:1}),P(1.3,-1.5,2.8,2.8,'#b9a8dc',{n:3,nx:2,fl:['#ffd23f','#ff8fa8'],y:[{k:'entrada',u:1.4,w:.86,c:'#4f8f6a',n:'21',tol:'#ffb03a'}]}),P(21.4,-1.5,3.2,2.8,'#ee9a86',{n:3,sac:1}),P(24.7,-1.5,3.2,2.8,'#9ed0b0',{n:4,sac:2,vidro:1}),P(28.0,-1.5,3.2,2.8,'#f7cf8c',{n:3,sac:1}),
      P(-.3,6.2,2.6,3.2,'#ffd9b0',{n:4,ny:0,nx:3,sac:3,gr:'#ffffff',x:[{k:'loja',g:'livro',u:1.6,w:3.0,c:'#c9573f',name:'SEBO',awn:['#ff8f5a','#fff6e6']}]}),P(-.3,9.5,2.6,3.0,'#a4d4c4',{n:3,ny:0,nx:3,fl:['#ff6b8b','#fff']}),P(-.3,12.6,2.6,3.2,'#e8a8b4',{n:4,ny:0,nx:3,sac:3,vidro:1,x:[{k:'entrada',u:1.6,w:.86,c:'#3f7f9a',n:'33',tol:'#f2705c'}]}),P(-.3,15.9,2.6,3.0,'#bcd0e8',{n:3,ny:0,nx:3,sac:2}),P(-.3,19.0,2.6,3.2,'#f0d49a',{n:4,ny:0,nx:3,sac:1}),P(-.3,22.3,2.6,3.2,'#c8b8e4',{n:3,ny:0,nx:3}),
      {t:'cidade5',seed:45,bands:[{r:[-34,-36,46,-4.2],n:'-y',h:[3.6,7.0]},{r:[-36,6.2,-3.2,46],n:'-x',h:[3.4,6.2]},{r:[31.4,-1.4,46,1.4],n:'+x',h:[2.6,3.6]}]},
      {t:'concha5',id:'concha',at:[8.2,8.6]},{t:'pipoca5',id:'pipoca',at:[17.0,7.2]},{t:'fonte5',id:'fonte',at:[13.0,13.2]},{t:'balanco5',id:'balanco',at:[20.8,16.2]},{t:'escorrega5',id:'escorrega',at:[17.9,18.3]},{t:'gira5',id:'gira',at:[21.8,19.6]},{t:'areia5',at:[17.8,15.4]},{t:'areal5',list:[]},
      ...IP([[4.2,15.6,0,1.12],[7.0,18.4,1,1.08],[3.9,19.8,0,1.0],[21.4,6.8,0,1.1],[23.4,9.6,1,1.0],[19.6,9.8,2,.96],[23.8,14.2,0,1.0],[23.9,20.6,1,1.05],[10.2,21.6,0,1.02],[14.8,21.4,1,1.0],[4.2,7.4,1,.96]]),{t:'petalas5',list:[[8.6,13.6,3,3,60,0],[17.4,11.6,2.4,3,46,0],[12.4,18.4,4,1.6,60,1],[20.6,12.6,2.4,2,34,1],[6.2,12.0,2,2,40,0]]},
      ...PT([[10.6,5.9],[15.2,5.9],[17.6,12.6],[8.6,16.4],[15.6,17.6]]),{t:'cbench',at:[10.8,11.2]},{t:'cbench',at:[13.4,9.4]},{t:'cbench',at:[16.9,14.0],a:-PI/2},{t:'cbench',at:[9.1,14.4],a:-PI/2},{t:'cbench',at:[13.0,17.6]},{t:'lixo5',at:[15.0,9.5]},{t:'bici5',at:[5.6,3.0]},{t:'bush',at:[6.6,15.2]},{t:'bush',at:[22.6,7.6]},{t:'flowers',at:[5.6,19.8]},{t:'flowers',at:[20.4,8.2]},{t:'flowers',at:[22.2,17.4]},{t:'flowers',at:[5.6,8.8]},{t:'csign',at:[1.9,3.1],text:'Rua',arrow:-1},{t:'csign',at:[15.0,3.3],text:'Escola',arrow:-1}],
    exits:[{at:[.9,4.6],to:'rua',entry:'praca',label:'Rua das Flores Miúdas'},{at:[12.9,2.45],to:'escola',entry:'praca',label:'Escola'}],
    entries:{rua:[2.6,4.6,'x'],escola:[12.9,3.9,'y'],mapa:[13.0,10.6,'y']} };

  // ---------- the hall of the school ----------
  S.escola={ id:46, name:'Escola', biome:'escola5', music:'surpresa', W:17, H:14, flat:1, dep3:.34, wind:{high:[.1,0],low:[.1,0]}, frame:[[1,1,2.8],[16,1,2.4],[1,13,2.4],[16,13,-.3]],
    ops:[['rect',1,1,16,13,'p']], walk:[{r:[1.55,3.4,15.5,12.5]},{r:[12.2,1.6,15.5,4]},{r:[1.7,1.7,5.0,4]}],
    props:[{t:'salao5'},{t:'palco5',id:'palco',at:[8.6,2.1],w:6.8},{t:'escan5',id:'escaninhos',at:[1.25,6.6],L:4.0},{t:'festa5',id:'festa'},{t:'mbolo5',id:'mesabolo',at:[8.6,6.5]},{t:'doces5',id:'doces',at:[4.6,8.6],v:0},{t:'doces5',at:[13.6,7.8],v:1},{t:'doces5',at:[12.2,10.9],v:2},{t:'presentes5',id:'presentes',at:[13.7,3.2]},{t:'capacho5',at:[1.95,11.2],c:'#e2574a'},{t:'planta5',at:[15.2,12.0],v:1},{t:'planta5',at:[5.0,1.7],v:0}],
    exits:[{at:[1.5,11.2],to:'praca',entry:'escola',label:'Praça do Ipê'}], entries:{praca:[2.9,11.2,'x'],mapa:[8.6,10.4,'-y'],start:[2.9,11.2,'x'],bolo:[8.6,8.0,'-y']} };
})();
