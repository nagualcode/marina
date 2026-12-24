// ===== Marina — chapter 3: Paris in October 1906, and the attic where the journey begins =====
// Cities have no sea around them: the ground goes on under the houses (city:1), walls of façades close the view behind,
// and in front a street with lower roofs lets us look in. Shapes on the ground (areas) are drawn with ruler and compass.
(()=>{
  const S=WORLD.S, city=o=>Object.assign({city:1,halo:'rgba(255,255,255,.2)',sea:'#e9d9bf',sea2:'#d9c6a8',path:'#eadcc0',pathEdge:'#cdb995',soil:['#d9ccb4','#c4b59a','#6f7a6a'],water:'#7fb6bd',deep:'#4f8f9e'},o);
  Object.assign(BIOME,{
    paris:city({pat:{p:8,r:4,s:2},ground:{p:['#d3c6b3','#c4b5a0','#978a77'],r:['#e8decd','#ddd0bb','#b5a893'],s:['#eed8ab','#e4c996','#caa86e'],g:['#9ccb62','#8dbf55','#649a3c'],f:['#9ccb62','#8dbf55','#649a3c'],m:['#b3d06a','#a4c45c','#7a9c40'],a:['#e8b765','#dda552','#b87f38']}}),
    sotao:{sea:'#2a1c1c',sea2:'#2a1c1c',soil:['#b9824a','#9a683a','#7a4f2c'],water:'#5cc4f0',deep:'#43a9de',path:'#eadcc0',pathEdge:'#cdb995',halo:'rgba(0,0,0,0)',sky:['#1c1320','#3a2430','#5a3a34'],pat:{p:9},ground:{p:['#d9a267','#c98f54','#a06f3e']}},
    torres:{sea:'#c9b79a',sea2:'#c9b79a',soil:['#e6dabf','#d6c8aa','#bfb092'],water:'#7fb6bd',deep:'#4f8f9e',path:'#eadcc0',pathEdge:'#cdb995',halo:'rgba(0,0,0,0)',sky:['#f2b58a','#f6c99a','#e9d0b0'],pat:{r:8},ground:{r:['#e2d6bd','#d3c5a8','#a8997c']}}});
  BIOME.parque=Object.assign({},BIOME.paris,{ground:Object.assign({},BIOME.paris.ground,{g:['#a9c65c','#9ab851','#72923a'],f:['#a9c65c','#9ab851','#72923a'],m:['#c6c86a','#b8ba5c','#8f9040']})});
  const near=(x,y,w,d,o)=>Object.assign({t:'haus',at:[x,y],w,d},o);

  const HW=(x,y,w,o)=>near(x,y,w,2.4,o), HX=(x,y,d,o)=>near(x,y,2.4,d,o), T=(L,o)=>L.map(([x,y,v])=>Object.assign({t:'ctree',at:[x,y],v:v|0},o)), LP=L=>L.map(([x,y])=>({t:'lampost',at:[x,y]}));

  // ---------- Grandma's attic: a trunk, a round window, forty years of dust ----------
  S.sotao={ id:21, name:'Sótão da Vovó', biome:'sotao', music:'sotao', W:13, H:11, flat:1, dep3:.34, wind:{high:[.1,0],low:[.1,0]}, frame:[[1,1,2.6],[12,1,2.2],[1,10,2.2],[12,10,-.3]],
    ops:[['rect',1,1,12,10,'p']], walk:[{r:[1.7,1.7,11.7,9.7]}],
    props:[{t:'attic'},{t:'chest',id:'bau',at:[6.6,4.4]},{t:'th',k0:'trunks',at:[2.0,8.4],w:.8,d:1.2,a:Math.PI/2},{t:'th',k0:'mannequin',at:[3.0,2.2]},{t:'th',k0:'clock',id:'relogio',at:[4.6,1.45],w:.7,d:.6},{t:'th',k0:'gramo',id:'gramofone',at:[11.0,3.6],w:.8,d:.8},
      {t:'th',k0:'rocking',id:'cavalinho',at:[9.7,8.0],w:1.3,d:.7},{t:'th',k0:'globe',id:'globo',at:[1.9,5.6],w:.6,d:.6},{t:'th',k0:'lamp',at:[2.05,8.3],z:.98,w:.3,d:.3},{t:'th',k0:'trunks',at:[11.1,6.4],w:.9,d:1.1,a:-Math.PI/2,k:.8}],
    exits:[], entries:{start:[6.6,6.6,'-y'],mapa:[6.6,6.6,'-y']} };

  // ---------- Place Dauphine: two rows of brick and stone that meet in a point ----------
  S.dauphine={ id:22, name:'Place Dauphine', biome:'paris', music:'dauphine', W:22, H:22, city:1, wind:{high:[.9,-.4],low:[1,-.35]},
    ops:[['rect',0,0,22,22,'p']], areas:[{k:'r',r:[2.3,2.3,40,3.35]},{k:'r',r:[2.3,4.1,3.35,40]},{k:'s',poly:[[4.7,5.4],[5.4,4.7],[16.6,4.7],[16.9,5.4],[5.4,16.9],[4.7,16.6]]}],
    walk:[{poly:[[2.45,2.45],[21.4,2.45],[21.4,3.8],[3.8,21.4],[2.45,21.4]]},{r:[0,2.5,3,4]},{r:[18,2.5,22,5.4]}], frame:[[1,1,3.2],[22,1,0],[1,22,0],[14.4,14.4,0]],
    props:[
      HW(3.2,-.1,3.1,{st:1,v:0,h:3.0,y:[{k:'arch',u:.62,w:.72,c:'#5a7a8a'},{k:'door',u:1.55,w:.5,c:'#3f6f8f'},{k:'arch',u:2.48,w:.72,c:'#5a7a8a'}]}),
      HW(6.36,-.1,3.7,{st:0,v:1,h:3.3,y:[{k:'shop',u:1.85,w:3.3,c:'#b5483c',name:'CAFÉ MARGOT',awn:['#d9503f','#fff6e6'],goods:['#e8a24c','#f2c46f','#d98a3a']}]}),
      HW(10.1,-.1,3.1,{st:1,v:1,h:3.05,y:[{k:'arch',u:.62,w:.72,c:'#6a8a6a'},{k:'arch',u:1.55,w:.72,c:'#6a8a6a'},{k:'arch',u:2.48,w:.72,c:'#6a8a6a'}]}),
      HW(13.26,-.1,3.1,{st:1,v:2,h:2.95,y:[{k:'shop',u:1.55,w:2.6,c:'#2f6b5a',name:'BRINQUEDOS',goods:['#ef5a4d','#5fa8e8','#ffd23f','#7ac86a']}]}),
      HW(16.4,-.1,3.7,{st:0,v:4,h:3.35,y:[{k:'win',u:.7,w:.5},{k:'door',u:1.85,w:.66,c:'#7a4a3a'},{k:'win',u:3,w:.5}]}), HW(20.2,-.1,3.1,{st:1,v:3,h:3}), HW(23.4,-.1,3.1,{st:0,v:0,h:3.3}),
      HX(-.1,4.1,3.1,{st:1,v:3,h:3.0,x:[{k:'arch',u:.62,w:.72,c:'#5a7a8a'},{k:'arch',u:1.55,w:.72,c:'#5a7a8a'},{k:'arch',u:2.48,w:.72,c:'#5a7a8a'}]}),
      HX(-.1,7.26,3.1,{st:0,v:2,h:3.3,x:[{k:'win',u:.6,w:.46,box:['#ff6b8b','#ffffff']},{k:'door',u:1.55,w:.6,c:'#4a7a5a'},{k:'win',u:2.5,w:.46,box:['#ff6b8b','#ffffff']}]}),
      HX(-.1,10.4,3.1,{st:1,v:0,h:2.95,x:[{k:'shop',u:1.55,w:2.6,c:'#3f5f8f',name:'ALFAIATE',right:1}]}),
      HX(-.1,13.56,3.1,{st:1,v:2,h:3.05,x:[{k:'arch',u:.62,w:.72,c:'#8a6a5a'},{k:'door',u:1.55,w:.5,c:'#7a4a3a'},{k:'arch',u:2.48,w:.72,c:'#8a6a5a'}]}),
      HX(-.1,16.7,3.7,{st:0,v:3,h:3.35,x:[{k:'win',u:.7,w:.5,shut:'#7f97a6'},{k:'door',u:1.85,w:.6,c:'#3f6f8f'},{k:'win',u:3,w:.5,shut:'#7f97a6'}]}), HX(-.1,20.5,3.1,{st:1,v:1,h:3}), HX(-.1,23.7,3.1,{st:0,v:1,h:3.3}),
      {t:'town',seed:22,bands:[{r:[-32,-30,40,-1.3],n:'-y',h:[2.9,4]},{r:[-34,-1.2,-1.4,2.3],n:'-x',h:[2.9,3.6]},{r:[-34,4.1,-1.3,40],n:'-x',h:[2.9,3.9]},{r:[26.6,-1.2,46,1.6],n:'+x',h:[2.6,3.4]},{diag:29.4,x:[-6,46],h:[1.0,1.6]}]},
      ...T([[6.4,5.7,0],[9.6,5.7,1],[12.8,5.7,3],[5.7,8.6,2],[5.7,11.7,1],[5.7,14.6,4]]),{t:'cbench',at:[11.2,5.3]},{t:'cbench',at:[5.3,10.2],a:-Math.PI/2},...LP([[4.2,4.2],[17.6,4.1],[4.1,17.6]]),{t:'wallace',id:'fonte',at:[13.4,7.4]},{t:'morris',id:'cartaz',at:[18.9,4.3],v:0},
      {t:'terrace',at:[7.4,3.9],list:[[0,0,0],[1.3,.1,1]]},{t:'boules',id:'bochas',at:[8.6,11.4],fp:[1.2,1.0]},{t:'jornais',id:'banca',at:[15.4,6.0],fp:[1.3,1.3]},{t:'fiacre',at:[4.6,20.6],id:'fiacre'},{t:'leafheap',id:'folhas',at:[10.8,8.8],fp:[.2,.2]},
      {t:'cleaves',list:[[8,8,3.4,3.4,70],[6,13,1.4,3,40],[13,6,3,1.4,40],[12,3.4,8,.8,26],[3.4,13,.8,8,26]],seed:3}],
    exits:[{at:[.9,3.2],to:'cais',entry:'dauphine',label:'Cais do Relógio'},{at:[21.1,4.4],to:'notredame',entry:'dauphine',label:'Notre-Dame'}],
    entries:{start:[10.9,9.7,'y'],cais:[2.8,3.4,'x'],notredame:[19.8,4.4,'-x'],mapa:[9.4,8.4,'y']} };

  // ---------- Cais do Relógio: the river, the oldest clock of Paris, books in green boxes, a king on a horse ----------
  S.cais={ id:23, name:'Cais do Relógio', biome:'paris', music:'cais', W:28, H:20, city:1, wz:-.95, still:0, flow:[1,-.02], wind:{high:[1,-.2],low:[1,-.25]},
    ops:[['rect',0,0,28,20,'p'],['rect',0,8,28,14.6,'w']], areas:[{k:'w',r:[-40,8,70,14.6]},{k:'r',r:[-40,2.3,70,3.4]},{k:'r',r:[-40,6.3,70,7.9]},{k:'r',r:[-40,14.7,70,16]}],
    walk:[{r:[0,2.45,27.6,7.6]},{r:[6.7,0,8.1,3]},{r:[1.4,7.4,5,15.4]}], frame:[[0,1,3.4],[27,1,3.4],[0,15,0],[27,15,0]],
    props:[
      HW(-6.4,-.1,3.7,{st:0,v:2,h:3.3}),HW(-2.6,-.1,3.1,{st:1,v:1,h:3}),HW(.54,-.1,3.1,{st:1,v:2,h:3.05,y:[{k:'arch',u:.62,w:.72,c:'#5a7a8a'},{k:'arch',u:1.55,w:.72,c:'#5a7a8a'},{k:'arch',u:2.48,w:.72,c:'#5a7a8a'}]}),HW(3.7,-.1,2.9,{st:1,v:0,h:2.95,y:[{k:'win',u:.6,w:.46,box:['#ff6b8b','#fff']},{k:'door',u:1.45,w:.5,c:'#4a7a5a'},{k:'win',u:2.3,w:.46,box:['#ff6b8b','#fff']}]}),
      HW(8.2,-.1,3.7,{st:0,v:0,h:3.3,y:[{k:'shop',u:1.85,w:3.2,c:'#2f4f8f',name:'MAURICE · RELÓGIOS',goods:['#ffcb4a','#fff6e0','#e8b04a']}]}),
      {t:'concier',id:'concier',at:[12.2,-.1]}, HW(23.6,-.1,3.7,{st:0,v:3,h:3.4,y:[{k:'win',u:.8,w:.5},{k:'door',u:1.85,w:.6,c:'#7a4a3a'},{k:'win',u:2.9,w:.5}]}), HW(27.4,-.1,3.1,{st:1,v:1,h:3}), HW(30.6,-.1,3.7,{st:0,v:4,h:3.3}),
      {t:'town',seed:23,bands:[{r:[-32,-30,46,-1.3],n:'-y',h:[2.9,4]},{r:[-36,-1.2,-6.6,2.3],n:'-x',h:[2.9,3.6]},{r:[34.6,-1.2,52,2.3],n:'+x',h:[2.9,3.6]},{r:[-36,18.6,56,52],n:'+y',h:[1.2,1.9],low:1}]},
      {t:'pontneuf',at:[3.2,7.7],L:7.4,w:3.9,n:2},{t:'horseman',id:'estatua',at:[3.2,8.9]},
      {t:'parapet',pts:[[-14,7.75],[1.2,7.75]]},{t:'parapet',pts:[[5.2,7.75],[15.2,7.75]]},{t:'parapet',pts:[[17.2,7.75],[42,7.75]]},{t:'parapet',pts:[[-14,14.9],[1.2,14.9]]},{t:'parapet',pts:[[5.2,14.9],[42,14.9]]},
      {t:'stalls',id:'livros',at:[7.6,7.72],n:4,gap:1.62},{t:'steamer',id:'barco',at:[16.4,9.3]},{t:'plank',at:[16.2,7.8]},
      ...T([[6.6,5.9,1],[10.4,5.9,3],[14.0,5.9,0],[19.4,5.9,2],[23.4,5.9,1]]),...T([[-1.6,16.4,0],[8,16.6,2],[12.6,16.4,1],[18,16.6,4],[23,16.4,0]],{}),...LP([[1.4,6.9],[12.2,6.9],[21.4,6.9]]),{t:'cbench',at:[8.6,5.5]},{t:'cbench',at:[21.4,5.5]},{t:'csign',at:[15.0,6.8],text:'Barco',arrow:1},{t:'csign',at:[25.6,6.4],text:'Notre-Dame',arrow:1},
      {t:'cleaves',list:[[8,5,5,1.4,46],[20,5,5,1.6,46]],seed:5}],
    exits:[{at:[7.4,.9],to:'dauphine',entry:'cais',label:'Place Dauphine'},{at:[27.1,4.6],to:'notredame',entry:'cais',label:'Notre-Dame'}],
    entries:{dauphine:[7.4,3.4,'y'],notredame:[25.2,4.6,'-x'],marte:[15.6,6.6,'-y'],mapa:[16.2,5.3,'y']} };

  // ---------- Notre-Dame: the great square, the flower cart, a thousand pigeons ----------
  S.notredame={ id:24, name:'Notre-Dame', biome:'paris', music:'notredame', W:26, H:22, city:1, wz:-.95, flow:[-.02,1], wind:{high:[.6,-.6],low:[.7,-.5]},
    ops:[['rect',0,0,26,22,'p'],['rect',22.4,0,26,22,'w']], areas:[{k:'w',r:[22.4,-50,29.6,70]},{k:'r',r:[2.3,-6,3.4,40]},{k:'r',poly:[[6.2,9.2],[17.4,9.2],[17.4,17.6],[6.2,17.6]]},{k:'g',r:[17.6,-14,20.9,8.4],rad:.6},{k:'r',r:[21.1,-50,22.3,70]},{k:'r',r:[29.7,-50,31,70]}],
    walk:[{r:[2.45,8.35,21.9,20.4]},{r:[0,11.2,3,12.8]},{r:[17.4,2.4,21.9,9]}], frame:[[1,7,1.4],[8,6,6.6],[22.6,4,0],[2,20.6,0],[22,20.6,0]],
    props:[
      {t:'notredame',id:'catedral',at:[8.4,8.0]}, HW(-.4,4.4,3.7,{st:0,v:1,h:3.3,y:[{k:'shop',u:1.85,w:3,c:'#6a4a8f',name:'VITRAIS',goods:['#5f8fd8','#e8574a','#ffcb4a']}]}), HW(3.4,4.4,3.1,{st:0,v:3,h:3.5,y:[{k:'win',u:.7,w:.46},{k:'door',u:1.55,w:.56,c:'#3f6f8f'},{k:'win',u:2.4,w:.46}]}),
      HX(-.1,7.0,4.0,{st:0,v:0,h:3.4,x:[{k:'win',u:.8,w:.5},{k:'door',u:2,w:.66,c:'#7a4a3a'},{k:'win',u:3.2,w:.5}]}), HX(-.1,13.0,3.7,{st:0,v:4,h:3.35,x:[{k:'shop',u:1.85,w:3,c:'#2f6b5a',name:'PADARIA',awn:['#e0a63e','#fff6e6'],goods:['#e8a24c','#d98a3a'],right:1}]}), HX(-.1,16.8,3.7,{st:0,v:2,h:3.3,x:[{k:'win',u:.7,w:.5},{k:'door',u:1.85,w:.6,c:'#4a7a5a'},{k:'win',u:3,w:.5}]}),HX(-.1,20.6,3.1,{st:0,v:1,h:3.3}),HX(-.1,23.8,3.7,{st:0,v:0,h:3.4}),
      {t:'town',seed:24,bands:[{r:[-34,-34,6.4,4.3],n:'-y',h:[3,4]},{r:[-34,4.4,-1.4,11],n:'-x',h:[3,3.8]},{r:[-34,12.8,-1.4,46],n:'-x',h:[3,3.9]},{r:[31.6,-34,52,46],n:'+x',h:[1.6,2.6]},{r:[1.4,24.6,21,52],n:'+y',h:[1.1,1.7],low:1}]},
      {t:'parapet',pts:[[22.2,-30],[22.2,46]]},{t:'parapet',pts:[[29.8,-30],[29.8,46]]},...T([[18.8,2.6,0],[18.8,5.8,1],[20.2,9.6,3],[20.2,13.4,2],[20.2,17.2,1]]),...T([[31,-4,1],[31,3,2],[31,9,0],[31,15,4],[31,21,1]],{}),
      {t:'flowercart',id:'flores',at:[5.4,15.2],fp:[1.7,1.1]},...LP([[6.2,9.4],[17.4,9.4],[6.2,18.6],[17.4,18.6]]),{t:'cbench',at:[10,18.6]},{t:'cbench',at:[14,18.6]},{t:'cfence',pts:[[4.4,20.8],[20.6,20.8]],st:1,posts:[0,4,8,12,16.2]},{t:'csign',at:[4.0,10.6],text:'Cais do Relógio',arrow:-1},
      {t:'bed3',at:[18.9,.6],rx:1.1,ry:.8,cols:['#ff6b8b','#ffffff','#ffd0dc']},{t:'cleaves',list:[[19,6,2,4,50],[19.6,14,1.6,5,40]],seed:8}],
    exits:[{at:[.9,12],to:'cais',entry:'notredame',label:'Cais do Relógio'},{at:[10,20.2],to:'dauphine',entry:'notredame',label:'Place Dauphine',ride:1}],
    entries:{cais:[2.9,12,'x'],dauphine:[4.4,12.4,'x'],torres:[9.8,9.4,'y'],mapa:[11.9,12.6,'-y']} };

  // ---------- up there: the gallery of the chimeras ----------
  S.torres={ id:25, name:'Galeria das Quimeras', biome:'torres', music:'torres', W:18, H:11, flat:1, high:1, dep3:.5, wind:{high:[1,-.6],low:[1,-.5]}, frame:[[1,1,3.4],[17,1,3.4],[1,9,0],[17,9,0]],
    ops:[['rect',1,3,17,9,'r']], walk:[{r:[1.6,4.8,16.4,8.2]},{r:[6.0,3.3,12,6]}],
    props:[{t:'below',bands:[{r:[-40,-46,60,20.6],n:'-y',h:[2.6,4.2]},{r:[-40,27.4,60,60],n:'+y',h:[2.6,4.2]}],seed:25},{t:'towertop',at:[1.2,.6],w:4.2,d:3.7,h:4.6},{t:'towertop',at:[12.6,.6],w:4.2,d:3.7,h:4.6},{t:'belfry',id:'sinos',at:[9,4.0]},{t:'spire3',at:[15.4,-7.2]},
      {t:'cfence',pts:[[1.2,8.6],[16.8,8.6]],st:1,posts:[0,3.9,7.8,11.7,15.6]},{t:'cfence',pts:[[16.75,8.6],[16.75,4.4]],st:1,posts:[]},{t:'cfence',pts:[[1.25,8.6],[1.25,4.4]],st:1,posts:[]},{t:'gwall'},{t:'gargo',id:'gargulinha',at:[16.3,8.0],v:1,a:.6,s:1.15},{t:'gargo',at:[1.6,8.62],v:2,a:2.0,z:.68,s:1.3},{t:'gargo',at:[9.0,8.62],v:0,a:1.57,z:.68,s:1.3},{t:'gargo',at:[12.9,8.62],v:1,a:1.3,z:.68,s:1.3}],
    exits:[], entries:{notredame:[5.2,6.0,'x'],mapa:[7.6,6.6,'x']} };

  // ---------- Champ de Mars: the yellow tower, the carousel, a man with his head under a black cloth ----------
  S.marte={ id:26, name:'Champ de Mars', biome:'parque', music:'marte', W:32, H:28, city:1, wz:-.95, flow:[.02,1], wind:{high:[.8,-.5],low:[.8,-.45]},
    ops:[['rect',0,0,32,28,'s'],['rect',0,0,1,28,'w']], areas:[{k:'w',r:[-7,-60,1.2,80]},{k:'r',r:[1.3,-60,3.2,80]},{k:'r',r:[-9,-60,-7.1,80]},{k:'p',r:[4.6,-1.6,19.6,13.4],rad:1.2},{k:'g',r:[5.4,15.4,10.6,19.8],rad:.9},{k:'g',r:[13.6,15.4,18.8,19.8],rad:.9},{k:'g',r:[5.4,22,10.6,25.6],rad:.9},{k:'g',r:[13.6,22,18.8,25.6],rad:.9},{k:'g',r:[22,2,31,6.4],rad:1},{k:'g',r:[21.4,20.2,28,25.4],rad:1},{k:'g',r:[-60,30,80,80]},{k:'g',r:[34,-60,80,80]},{k:'g',r:[3.4,-60,80,-4]}],
    walk:[{r:[1.4,4.6,30.9,27.2]}], frame:[[2,1,1],[12,1,8],[31,2,0],[2,27,0],[29,26,0]],
    props:[{t:'eiffel',id:'torre',at:[12.1,5.9]},{t:'carousel',id:'carrossel',at:[25.4,13.4]},{t:'camera',id:'camera',at:[8.4,14.2],a:-Math.PI/4,fp:[.7,.7]},{t:'cottoncart',id:'algodao',at:[20.6,14.6],fp:[1.3,.9]},{t:'basin',at:[12.1,20.9],r0:1.5},{t:'balloon3',at:[27.6,22.6]},{t:'wheel',at:[17,-9]},{t:'metro',id:'metro',at:[26.4,5.0]},
      {t:'parapet',pts:[[1.4,-30],[1.4,14.8]]},{t:'parapet',pts:[[1.4,17.0],[1.4,50]]},{t:'parapet',pts:[[-7.3,-30],[-7.3,50]]},{t:'steamer',id:'barco',at:[-.2,15.8],a:-Math.PI/2},{t:'plank',at:[1.7,15.8],a:Math.PI/2},
      ...[[8,17.6],[16.2,17.6]].map(([x,y],i)=>({t:'bed3',at:[x,y],rx:1.7,ry:1.2,n:70,cols:i?['#ffd23f','#ff9a3a','#fff3b0']:['#ff6b8b','#ffffff','#e8485a']})),...[[8,23.8],[16.2,23.8]].map(([x,y],i)=>({t:'bed3',at:[x,y],rx:1.7,ry:1.0,n:60,cols:i?['#b79af0','#ffffff','#7a5ad0']:['#ffd23f','#ff9a3a','#fff3b0']})),
      ...T([[4.6,18.2,1],[4.5,21.4,0],[4.4,24.6,3],[20.2,18.8,2],[20.2,24.6,1],[21.6,9.4,0],[29.4,8.8,4],[30.2,18.2,1],[23.4,2.6,0],[29.4,2.8,2]]),...LP([[4.4,14.2],[20,16.4],[21.8,17.6],[24,8.4],[12.1,14.6]]),{t:'cbench',at:[12.1,18.2]},{t:'cbench',at:[23.4,18.4]},{t:'csign',at:[29.6,21.0],text:'Bagatelle',arrow:1},{t:'csign',at:[3.2,17.2],text:'Barco',arrow:-1},
      {t:'chedge',r:[3.4,26.9,21,27.5],h:.42},{t:'chedge',r:[23,26.9,31.4,27.5],h:.42},{t:'chedge',r:[31.0,-2,31.6,18.6],h:.42},{t:'chedge',r:[31.0,23.4,31.6,27.4],h:.42},
      {t:'grove',seed:6,list:[[3,29.4,34,44,46,1.05],[33,-14,50,44,60,1.1],[4,-20,33,-5.4,46,1.1],[-14,-20,-10,40,18,1]]},{t:'town',seed:26,bands:[{r:[-36,-40,-14.6,60],n:'-x',h:[2.8,3.8]},{r:[-12,-50,60,-21],n:'-y',h:[2.8,3.8]}]},{t:'cleaves',list:[[4.6,20,1.6,5,40],[20,20,2,5,40],[25,8,4,2,30]],seed:9}],
    exits:[{at:[31.1,21.0],to:'bagatelle',entry:'marte',label:'Bagatelle'}],
    entries:{cais:[3.0,15.8,'x'],bagatelle:[29.2,20.6,'-x'],montmartre:[26.4,7.2,'y'],mapa:[12.1,16.4,'-y']} };

  // ---------- Montmartre at the blue hour: stairs, a windmill, a cabaret with a cat ----------
  S.montmartre={ id:27, name:'Montmartre', biome:'paris', music:'montmartre', W:26, H:24, city:1, wind:{high:[.8,-.5],low:[.9,-.4]},
    ops:[['rect',0,0,26,24,'p']], areas:[{k:'r',r:[2.3,9.6,3.4,60]},{k:'g',r:[25.2,-40,60,60]}],
    walk:[{r:[2.45,1.4,23.4,22.6]}], frame:[[1,2,2.6],[23,1,3.6],[1,22,0],[24,22,0]],
    props:[{t:'butte',id:'butte',r:[2.2,1.2,23.4,9.6],h:1.6,stairs:[10.4,9.6,13.4,14.2],n:11},{t:'mill3',id:'moinho',at:[18.6,4.0],z:1.62},{t:'on',k0:'easel',id:'cavalete',at:[7.4,7.0],z:1.62,a:Math.PI/2*0},
      Object.assign(HW(2.2,-1.3,3.7,{st:0,v:1,h:4.4,gf:2.7,bal:1}),{}),HW(6,-1.3,3.1,{st:0,v:4,h:4.7,gf:2.7}),HW(9.16,-1.3,3.7,{st:0,v:0,h:4.3,gf:2.7}),HW(12.9,-1.3,3.1,{st:0,v:3,h:4.5,gf:2.7}),
      HX(-.1,-1.4,3.7,{st:0,v:2,h:4.6,gf:2.7}),HX(-.1,2.4,3.1,{st:0,v:4,h:4.3,gf:2.7}),HX(-.1,5.6,3.9,{st:0,v:3,h:4.6,gf:2.7}),
      HX(-.1,9.9,4.4,{st:0,v:1,c:'#8f4a52',h:3.2,rc:'#4f4a6a',x:[{k:'shop',u:2.2,w:3.7,c:'#3a2f5a',name:'O GATO DE FRAQUE',awn:['#7a3f8f','#f2c94e'],fg:'#ffe27a'}]}),
      HX(-.1,14.4,3.1,{st:0,v:0,h:3.3,x:[{k:'win',u:.7,w:.46},{k:'door',u:1.55,w:.56,c:'#4a7a5a'},{k:'win',u:2.4,w:.46}]}),HX(-.1,17.6,3.7,{st:0,v:2,h:3.4,x:[{k:'shop',u:1.85,w:3,c:'#8a3a4a',name:'CHAPÉUS',goods:['#ff8fb1','#ffe0a0','#9ad0c0'],right:1}]}),HX(-.1,21.4,3.1,{st:0,v:4,h:3.2}),HX(-.1,24.6,3.7,{st:0,v:1,h:3.3}),
      {t:'catsign',at:[2.4,9.9],z:2.1},{t:'on',k0:'piano',id:'piano',at:[4.6,16.0],fp:[1.7,1.1]},{t:'terrace',at:[5.4,11.4],list:[[0,0,0],[.4,1.6,1]]},{t:'metro',id:'metro',at:[21.0,17.0]},{t:'morris',id:'cartaz2',at:[8.2,19.6],v:2},
      {t:'strings',pts:[[2.6,10.4,2.5],[9.6,13.2,2.04],[14.4,17.8,2.04],[21.4,12.8,2.04]]},{t:'strings',pts:[[2.6,14.6,2.5],[9.6,13.2,2.04]]},{t:'strings',pts:[[9.4,8.8,3.62],[14.4,8.8,3.62],[22.4,8.2,3.62]]},...[[9.6,13.2],[14.4,17.8],[21.4,12.8]].map(q=>({t:'lampost',at:q})),{t:'lampost',at:[4.4,20.4]},{t:'lampost',at:[9.4,8.8],z:1.62},{t:'lampost',at:[14.4,8.8],z:1.62},{t:'lampost',at:[22.4,8.2],z:1.62},
      ...T([[4.4,4.4,2],[13.4,3.2,0],[22.0,2.6,3]],{z:1.62,grid:0}),{t:'on',k0:'terrain3',at:[9.8,3.4],z:1.62,fp:[2.6,1.4]},{t:'on',k0:'gallery',at:[4.0,8.2],z:1.62,fp:[1.8,.5]},{t:'on',k0:'gallery',at:[17.2,8.2],z:1.62,fp:[1.8,.5]},{t:'on',k0:'bench1',at:[14.8,6.2],z:1.62,fp:[1.1,.5]},...T([[17.4,12.6,4]]),...[[22.5,21.9,4],[21.5,22.2,0],[22.8,20.9,1]].map(([x,y,v])=>({t:'th',k0:'rosebush',at:[x,y],v,w:.7,d:.7})),{t:'cfence',pts:[[4.4,22.9],[24,22.9]],st:1,posts:[0,5,10,15,19.6]},{t:'cfence',pts:[[24,22.9],[24,9.8]],st:1,posts:[]},{t:'cbench',at:[12.4,21.8]},{t:'cbench',at:[16.8,21.8]},
      {t:'town',seed:27,bands:[{r:[-34,-34,16,-1.5],n:'-y',h:[3.6,4.8]},{r:[-34,-1.4,-1.4,60],n:'-x',h:[3,4.2]},{r:[3,26.2,60,60],n:'+y',h:[.5,1.2],low:1},{r:[27.6,-34,60,26],n:'+x',h:[.6,1.4],low:1}]}],
    exits:[], entries:{marte:[21.0,19.2,'y'],mapa:[12,16.6,'-y']} };

  // ---------- Bagatelle: a lawn, roses, a hangar, a machine that wants to be a bird ----------
  S.bagatelle={ id:28, name:'Bagatelle', biome:'parque', music:'bagatelle', W:30, H:26, city:1, wind:{high:[.9,-.4],low:[1,-.4]},
    ops:[['rect',0,0,30,26,'g'],['spray','f','g',.05]], areas:[{k:'s',r:[-30,10.6,8.6,13.4]},{k:'s',r:[2.2,7.6,13,11.4],rad:.8},{k:'m',r:[11.4,13.8,60,19.4],rad:1.2},{k:'s',c:[23.4,7.2,4.0,3.0]},{k:'g',c:[23.4,7.2,2.9,2.0]},{k:'s',r:[23.0,-10,23.8,9]},{k:'s',poly:[[8,11.2],[9.4,10.6],[14.6,14],[13.6,15]]}],
    walk:[{r:[0,10.6,2,13.4]},{r:[1.4,7.3,28.4,24.4]},{r:[12.3,3.2,28.4,8]},{r:[3.6,6.2,9.8,7.6]}], frame:[[1,1,2.4],[27,1,1],[1,24,0],[28,24,0]],
    props:[{t:'hangar',id:'hangar',at:[3.2,2.6]},{t:'aero',id:'aero',at:[15.0,16.4]},{t:'airship',id:'baladeuse',at:[11.8,5.4],z:4.0},{t:'bench2',id:'bancada',at:[12.6,9.0],fp:[2.3,1.0]},{t:'mesalta',id:'mesalta',at:[17.0,9.4],fp:[2.9,1.1]},{t:'folly',at:[23.4,-3.2]},{t:'gate3',at:[1.2,12]},
      ...[[20.8,6.2,0],[21.6,8.6,1],[25.2,8.6,2],[26,6.2,3],[23.4,9.4,4],[21.8,5.2,3],[25,5.2,0]].map(([x,y,v])=>({t:'th',k0:'rosebush',at:[x,y],v,w:.7,d:.7})),{t:'bed3',at:[23.4,7.2],rx:1.6,ry:1.0,n:70,cols:['#ffb0c4','#ffffff','#ff6b8b']},
      {t:'gardenwall',pts:[[1.2,1.2],[1.2,10.3]]},{t:'gardenwall',pts:[[1.2,13.7],[1.2,25]]},{t:'chedge',r:[13.4,.6,21.8,1.3],h:.6,c:'#5a8f46'},{t:'chedge',r:[25,.6,29,1.3],h:.6,c:'#5a8f46'},{t:'chedge',r:[1.6,24.6,29.6,25.2],h:.36,c:'#5a8f46'},{t:'chedge',r:[28.9,1.4,29.5,24.6],h:.36,c:'#5a8f46'},
      ...T([[3.6,16.2,1],[4.4,21.6,0],[9.4,22.6,3],[27.2,11.6,2],[26.6,21.6,4],[17.2,3.4,1]],{grid:0}),{t:'cbench',at:[20.4,11.0]},{t:'cbench',at:[26.0,10.8]},{t:'csign',at:[3.2,14.4],text:'Champ de Mars',arrow:-1},{t:'cleaves',list:[[5,18,3,5,60],[24,14,5,5,50],[12,21,8,3,50]],seed:12},
      {t:'grove',seed:28,list:[[-16,-14,0,9.6,34,1.1],[-16,14.4,0,34,34,1.1],[0,-14,20,-1,40,1.15],[27,-14,46,0,28,1.15],[30.8,1,46,34,50,1.1],[1,26.6,31,42,46,1.05]]}],
    exits:[{at:[.9,12],to:'marte',entry:'bagatelle',label:'Champ de Mars'}],
    entries:{marte:[3.0,12,'x'],mapa:[11.4,12.6,'x']} };
})();
