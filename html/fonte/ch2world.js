// ===== Marina — chapter 2, the dream: five little worlds floating in space, and the sky around them =====
// Same ground letters as chapter 1, painted in the colours of a strange planet (lilac moss, mint grass, blue meadows,
// pink sand, violet glass). The islands float: their cliffs go deep and hang with rock and crystal.
(()=>{
  const space=(o)=>Object.assign({halo:'rgba(170,140,255,.26)',rim:'rgba(232,215,255,.55)',space:1},o);
  Object.assign(BIOME,{
    cratera:space({sea:'#1b1440',sea2:'#3a2266',soil:['#9a7cc8','#7a5ca8','#563c86'],water:'#6ff3e2',deep:'#2fc4c0',path:'#f6e2ff',pathEdge:'#cfa9ec',tuft:'#efdcff',sky:['#120c2e','#2a1852','#5c2a6e'],
      ground:{g:['#c9a8f2','#bb95ea','#916dcb'],m:['#9fe6da','#8ad9cc','#61b5a8'],d:['#8a68b8','#7c5aa8','#5a3e86'],r:['#9298bf','#8389b1','#61678e'],f:['#c9a8f2','#bb95ea','#916dcb']},
      sprout:['#7ff6ff','#ffe27a','#ff9ae0']}),
    feira:space({sea:'#1d1236',sea2:'#3d1f5c',soil:['#e39a72','#c47a5a','#9a5a46'],water:'#7ff0ff',deep:'#3fc4e0',path:'#fff1d6',pathEdge:'#f0c28e',tuft:'#d8fff0',sky:['#160d30','#33184f','#6a2a62'],
      ground:{g:['#86e6c6','#74d8b6','#52b494'],m:['#a8efce','#96e4c0','#6dc49e'],p:['#ffcfe4','#f7bcd6','#d896b4'],d:['#e9a882','#dc9672','#bd7656'],f:['#86e6c6','#74d8b6','#52b494']},
      sprout:['#ffe27a','#ff9ae0','#ffffff']}),
    jardim:space({over:'s',sea:'#141838',sea2:'#26305e',soil:['#8a7ade','#6c5cc0','#4e429c'],water:'#ff9fd9',deep:'#e472bd',path:'#fff4e0',pathEdge:'#e6c49a',tuft:'#cfe8ff',sky:['#0f1430','#1f2a5c','#4a2f78'],halo:'rgba(150,190,255,.26)',
      ground:{g:['#86c4ff','#74b4f6','#5292dc'],m:['#a2d4ff','#90c6fa','#6aa4e2'],f:['#86c4ff','#74b4f6','#5292dc'],p:['#f2e6ff','#e6d8fa','#c2b2e0'],s:['#ffd9ec','#f6c8e0','#dba4c4']},
      sprout:['#ff7fd0','#ffffff','#ffe27a']}),
    deserto2:space({over:'d',pat:{s:7},sea:'#22123a',sea2:'#4a1e4a',soil:['#e89482','#cc7666','#a85a52'],water:'#7fe0ff',deep:'#4fb8e0',path:'#fff0e0',pathEdge:'#eab8a0',tuft:'#ffe0b8',sky:['#1c0f33','#4a1c4c','#9a3c5a'],halo:'rgba(255,170,160,.24)',rim:'rgba(255,225,210,.55)',
      ground:{s:['#ffcdb0','#f8bb9c','#e29a80'],d:['#f2a68a','#e69478','#c8765e'],r:['#dc9494','#cd8282','#a96262'],a:['#ffd88a','#f5c876','#d9a856']},
      sprout:['#ffd27a','#ffffff']}),
    piramide:space({pat:{p:6},glow:'#ff7ff0',sea:'#100a26',sea2:'#2a0f45',soil:['#4a3888','#36286c','#241a4e'],water:'#ff7ff0',deep:'#c050d0',path:'#ffb8f4',pathEdge:'#d26ad8',tuft:'#b8a8ff',sky:['#0b0620','#22103f','#4a1460'],halo:'rgba(255,120,240,.24)',rim:'rgba(255,200,250,.6)',
      ground:{p:['#3e2e78','#37286c','#271c52'],r:['#2e2458','#28204e','#1a1438'],g:['#6a58b8','#5e4ca8','#423688'],m:['#6a58b8','#5e4ca8','#423688']},
      sprout:['#ff7ff0','#7ff6ff']})});

  const S=WORLD.S;
  // ---------- Cratera do Pouso: where the music box came down ----------
  S.cratera={ id:11, still:1, name:'Cratera do Pouso', biome:'cratera', music:'cratera', W:24, H:20, space:1, lowg:1, dep:2.3, wind:{high:[.6,-.4],low:[.5,-.3]},
    ops:[['blob',12,10,11.4,9.4,'g',.07],['blob',8.6,8.8,3.9,3.2,'d',.05],['blob',16.6,4.9,2.2,1.5,'w'],['blob',18.2,15,3.2,2.6,'m'],['blob',4.6,14.6,3,2.4,'m'],['blob',19.8,6.4,1.8,1.6,'r'],['spray','f','g',.06],['line',[[18,11.2],[24,11.2]],2.6,'g']],
    paths:[[[11.6,10.8],[14,11.1],[17.4,11.2],[21,11.2],[23.6,11.2]],[[14,11.1],[15.2,8.4],[16.1,6.4,1]],[[11.6,10.8],[10,13.2],[8.6,15.6],[6.8,16.5]]],
    props:[
      {t:'ship',id:'nave',at:[8.6,8.7]},{t:'tele',id:'tele',at:[6.1,16.9]},{t:'sign2',at:[21.6,10],text:'Feira',arrow:1},
      {t:'mush2',at:[3.6,4.4],v:0},{t:'mush2',at:[20.6,16.6],v:1},{t:'mush2',at:[3.4,12.4],v:2},{t:'mush2',at:[21.4,4.6],v:1},{t:'mush2',at:[13.2,17.4],v:0},
      {t:'crystal2',at:[15,16.4],col:'#7fe8ff'},{t:'crystal2',at:[2.6,9.2],col:'#ff9ae0'},{t:'crystal2',at:[20.4,8.6],col:'#c9a6ff'},{t:'crystal2',at:[10.8,3.4],col:'#ffe27a'},
      {t:'debris',at:[12.4,6.8],k:0},{t:'debris',at:[6,11.6],k:1},{t:'debris',at:[13.6,13.8],k:2},{t:'reeds2',at:[15.1,5.8]},{t:'reeds2',at:[18.2,4.2]},{t:'bottle',id:'garrafa',at:[16.9,5.1]},
      {t:'orbs',at:[10.4,15.4]},{t:'orbs',at:[17.4,13.4]},{t:'tuft2',at:[5,6.4]},{t:'tuft2',at:[16.2,9]},{t:'tuft2',at:[7.6,13.2]},{t:'tuft2',at:[19.2,13]}],
    exits:[{at:[23.6,11.2],to:'feira',entry:'cratera',label:'Feira Funk'}],
    entries:{start:[11,10.6,'x'],feira:[22.4,11.2,'-x'],mapa:[12.8,11,'x'],tele:[7.1,16.2,'x']} };

  // ---------- Feira Funk de Zuzubá: domes, neon and a band that lost its groove ----------
  S.feira={ id:12, name:'Feira Funk', biome:'feira', music:'feira', W:28, H:22, space:1, lowg:1, dep:2.3, wind:{high:[.6,-.3],low:[.5,-.2]},
    ops:[['blob',14,11,13.6,10.4,'g',.06],['blob',14.2,10.8,5.2,3.8,'p',.04],['line',[[0,11],[9.6,11]],2.4,'p'],['blob',23.6,16,3.4,2.8,'p',.05],['blob',4.6,4.6,3,2.4,'d'],['spray','f','g',.05]],
    paths:[[[18.4,12],[20.6,14.2],[22.6,15.6]],[[14.2,8.4],[14.2,5.2]],[[11.6,12.6],[9,15.4],[8.2,16.2]]],
    props:[
      {t:'oficina',id:'oficina',at:[3.6,3.2]},{t:'padaria2',id:'padaria2',at:[10.2,2.6]},{t:'palco',id:'palco',at:[17.6,2.8]},{t:'kiosk',id:'quiosque',at:[7.2,16.6]},
      {t:'busstop',id:'ponto',at:[24.4,14.6]},{t:'stall',at:[17.4,16.6]},{t:'sign2',at:[2.2,12.6],text:'Cratera',arrow:-1},
      {t:'lamp2',at:[9.6,8.6]},{t:'lamp2',at:[18.8,8.6]},{t:'lamp2',at:[9.6,13.2]},{t:'lamp2',at:[18.8,13.4]},{t:'lamp2',at:[22,13.4]},
      {t:'tree2',at:[2.6,16.8],v:0},{t:'tree2',at:[5.6,19],v:1},{t:'tree2',at:[24.6,6.4],v:2},{t:'tree2',at:[26,10.6],v:0},{t:'tree2',at:[12.4,19.4],v:1},{t:'tree2',at:[20.6,19.6],v:2},{t:'tree2',at:[1.8,7.4],v:1},
      {t:'mush2',at:[15.6,19.6],v:2},{t:'crystal2',at:[25.4,19.2],col:'#ffe27a'},{t:'tuft2',at:[8,6.2]},{t:'tuft2',at:[21.6,10.6]},{t:'tuft2',at:[6.4,13.8]}],
    exits:[{at:[0.4,11],to:'cratera',entry:'feira',label:'Cratera do Pouso'},{at:[25.2,16.9],to:'jardim',entry:'feira',label:'Jardim dos Gigantes',ride:1}],
    entries:{cratera:[1.6,11,'x'],jardim:[23,15.8,'-x'],mapa:[12.4,11.8,'y']} };

  // ---------- Jardim dos Gigantes: blue meadows, flowers taller than houses, a giant who meditates ----------
  S.jardim={ id:13, still:1, name:'Jardim dos Gigantes', biome:'jardim', music:'jardim', W:28, H:24, space:1, lowg:1, dep:2.4, wind:{high:[.7,-.4],low:[.6,-.3]},
    ops:[['blob',14,12,13.4,11.4,'g',.07],['blob',17.8,15.8,4.6,3.6,'w',.06],['blob',7.6,7.4,4.2,3.4,'m',.05],['blob',3,17.2,2.4,2,'p'],['blob',24.6,20.6,2.6,2.2,'s',.05],['spray','f','g',.07]],
    paths:[[[2.8,17.2],[6,15.4],[9.2,12.8],[11.8,11.6]],[[9.2,12.8],[9,10.2,1]],[[11.8,11.6],[16,9.8],[18.9,8.2,1]],[[16,9.8],[21.2,11.8],[23.4,16.4],[24.6,20]]],
    props:[
      {t:'bubbletree',id:'arvorebolha',at:[19.8,6.6]},{t:'busstop',id:'ponto2',at:[2.2,15.6],flip:1},{t:'sign2',at:[22.4,18.4],text:'Deserto',arrow:1},
      {t:'flora',at:[3.4,5],k:'spiral'},{t:'flora',at:[12.6,4.4],k:'bulb'},{t:'flora',at:[24.4,9],k:'umbrella'},{t:'flora',at:[13,17.8],k:'tall'},{t:'flora',at:[5.4,21],k:'umbrella'},{t:'flora',at:[22.8,4.2],k:'tall'},
      {t:'flora',at:[26,14.6],k:'spiral'},{t:'flora',at:[9.6,20.8],k:'bulb'},{t:'flora',at:[2.4,11],k:'tall'},{t:'flora',at:[15.6,2.6],k:'spiral'},
      {t:'lily',at:[16.4,15.2]},{t:'lily',at:[19.2,17]},{t:'lily',at:[17.6,13.6]},{t:'tuft2',at:[11.2,8.4]},{t:'tuft2',at:[20.4,13.8]},{t:'tuft2',at:[7.2,17.6]},{t:'crystal2',at:[25.6,17.8],col:'#ff9fd9'}],
    exits:[{at:[2.2,17.8],to:'feira',entry:'jardim',label:'Feira Funk',ride:1},{at:[25.2,21.2],to:'deserto',entry:'jardim',label:'Deserto Rosa',ride:1}],
    entries:{feira:[3.8,16.6,'x'],deserto:[23.6,19.2,'-y'],mapa:[11.2,11.8,'x']} };

  // ---------- Deserto Rosa: dunes that sing, a stone face that dreams, rocks that float ----------
  S.deserto={ id:14, name:'Deserto Rosa', biome:'deserto2', music:'deserto', W:30, H:22, space:1, lowg:1, dep:2.3, wind:{high:[.9,-.2],low:[.8,-.1]},
    ops:[['blob',15,11,14.4,10.2,'s',.06],['blob',5.8,5.8,3,2.4,'d',.05],['blob',20.6,7.6,4,3.2,'d',.05],['blob',24.2,16.2,3,2,'r',.08],['blob',14.4,11.6,3.4,3,'d',.04],['line',[[0,11],[3,11]],2.4,'s'],['line',[[26,13.4],[30,13.4]],2.4,'s']],
    paths:[[[0.6,11],[3,10.8],[5.4,9],[5.7,7.2]],[[3,10.8],[7.6,11.6],[12.4,11.7]],[[18.2,11.9],[19.6,10.4],[20.1,9]],[[16.4,11.4],[18.2,11.9],[21,13.6],[25,13.6],[29.6,13.4]]],
    props:[
      {t:'statue',id:'rosto',at:[20.8,7]},{t:'tent',id:'tenda',at:[5,4.4]},{t:'sign2',at:[27.4,12.2],text:'Pirâmide',arrow:1},
      ...[0,1,2,3,4].map(k=>({t:'dune',id:'duna'+k,c:k,at:[14.4+Math.cos(k*1.2566-1.2)*2.5,11.6+Math.sin(k*1.2566-1.2)*2.2]})),
      {t:'floatrock',at:[9.4,4.4],s:1},{t:'floatrock',at:[24.6,4.6],s:1.3},{t:'floatrock',at:[11.6,18.4],s:.9},{t:'floatrock',at:[26.6,18.4],s:.8},
      {t:'spire2',at:[3.4,15.4]},{t:'spire2',at:[25.6,9.6]},{t:'spire2',at:[18.4,18.6]},{t:'bones',at:[8.6,15.8]},{t:'tuft2',at:[12,6.6]},{t:'tuft2',at:[22.6,16.6]},{t:'crystal2',at:[6.4,18.6],col:'#ffd27a'}],
    exits:[{at:[0.5,11],to:'jardim',entry:'deserto',label:'Jardim dos Gigantes',ride:1},{at:[29.6,13.4],to:'piramide',entry:'deserto',label:'Pirâmide do Ritmo'}],
    entries:{jardim:[1.8,11,'x'],piramide:[28.4,13.4,'-x'],mapa:[6.4,10.6,'x']} };

  // ---------- Pirâmide do Ritmo: a dance floor that needs its lights, two robots who need a party ----------
  S.piramide={ id:15, name:'Pirâmide do Ritmo', biome:'piramide', music:'piramide', W:24, H:22, space:1, lowg:1, dep:2.4, wind:{high:[.3,-.2],low:[.2,-.1]},
    ops:[['blob',12,12,11.6,10,'p',.05],['blob',12,4.6,6.4,3.2,'r'],['line',[[0,13],[5,13]],2.6,'p'],['blob',19.6,18,2.4,2,'r'],['blob',4,18.6,2.6,2,'g'],['blob',20.4,7.8,2.2,2,'g']],
    paths:[[[15.8,14],[18,16.4],[19.4,17.6]]],
    props:[
      {t:'pyramid',id:'piramide',at:[12,4.4]},{t:'booth',id:'cabine',at:[11.2,8.4]},{t:'floor',id:'pista',at:[9.6,10.6]},{t:'gate',id:'portao',at:[4.4,13]},
      {t:'tele',id:'tele',at:[19.8,18.2]},{t:'speaker',at:[7.6,8.6]},{t:'speaker',at:[16.6,8.4]},{t:'neonpalm',at:[3.4,17.8]},{t:'neonpalm',at:[20.8,7.2]},{t:'neonpalm',at:[5.4,19.6]},{t:'neonpalm',at:[21.6,13.2]},
      {t:'sign2',at:[2.4,14.6],text:'Deserto',arrow:-1},{t:'crystal2',at:[2.8,8.6],col:'#ff7ff0'},{t:'crystal2',at:[21,16.4],col:'#7ff6ff'}],
    exits:[{at:[0.5,13],to:'deserto',entry:'piramide',label:'Deserto Rosa'}],
    entries:{deserto:[1.7,13,'x'],tele:[18.8,17.4,'-x'],mapa:[2.6,13,'x']} };

})();
