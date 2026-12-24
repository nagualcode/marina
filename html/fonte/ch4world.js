// ===== Marina — chapter 4: Salvador da Bahia, from the striped lighthouse to the tunnel of bamboo =====
(()=>{
  const S=WORLD.S, PI=Math.PI, city=o=>Object.assign({city:1,halo:'rgba(255,255,255,.2)',sea:'#efdcb8',sea2:'#dcc59a',path:'#efe0c0',pathEdge:'#d2bd94',soil:['#e2cda4','#cbb286','#8a7a5a'],water:'#4fc0d6',deep:'#2593b8'},o);
  const SAND=['#ffe9b4','#f7dba0','#d9b676'], GR=['#93d65c','#83c94e','#58a23c'], ME=['#b2dc62','#a2cf56','#72a63e'];
  Object.assign(BIOME,{
    orla:{rockOver:1,sea:'#63dcdc',sea2:'#22a9d2',soil:['#ecc78a','#d8aa66','#b5834a'],water:'#5fd6ea',deep:'#35b7d9',path:'#f7e6bd',pathEdge:'#d9bd84',halo:'rgba(255,255,255,.3)',pat:{p:3},ground:{p:['#efe6da','#e2d6c6','#bfae9a'],g:GR,f:GR,m:ME,s:SAND,r:['#b7a08a','#a58e78','#7a6656']}},
    salvador:city({pat:{p:4,r:8,s:2},ground:{p:['#d3c3b4','#c2b0a1','#94857a'],r:['#e9ddca','#dccdb7','#b3a48e'],s:SAND,g:GR,f:GR,m:ME}}),
    duna:city({sea:'#fbf0d8',sea2:'#efdfbd',water:'#4a7384',deep:'#274b5e',soil:['#f3e2bd','#dfc898','#b79a6a'],pat:{s:2,d:5},ground:{s:['#fff7e6','#f9ecd2','#e0cba2'],d:['#f0cf98','#e4bd80','#bd9258'],g:['#a9d06a','#99c25c','#6f9a42'],f:['#a9d06a','#99c25c','#6f9a42'],m:['#c5d678','#b5c768','#87994a']}}),
    aero:city({pat:{p:3,r:8},ground:{p:['#ece3d6','#ded3c3','#b8ab98'],r:['#9aa1aa','#8c939d','#6f7680'],d:['#e9c78e','#dcb678','#b58c54'],s:SAND,g:GR,f:GR,m:ME}}) });
  const COQ=(L,o)=>L.map(([x,y,v,s])=>Object.assign({t:'coqueiro',at:[x,y],v:v==null?Math.round(x*3+y):v,s:s||1},o)), LP=L=>L.map(([x,y])=>({t:'lampost',at:[x,y]})), CX=(L,k)=>L.map(([x,y,v])=>({t:k||'bush',at:[x,y],v:v|0}));
  const casa=(x,y,w,d,c,o)=>Object.assign({t:'casarao',at:[x,y],w,d,c},o);

  // ---------- Farol da Barra: the point where the bay meets the open sea ----------
  S.barra={ id:31, name:'Farol da Barra', biome:'orla', still:1, music:'barra', W:27, H:21, wind:{high:[.9,-.3],low:[1,-.1]},
    ops:[['blob',13.4,8.6,13.4,8.2,'g',.05],['blob',3.4,8.6,4.6,5,'g'],['blob',23.8,8.6,4.4,4.6,'g'],['rect',-1,10.3,28,13.3,'p'],['coast','s',2,'g',(x,y)=>y>13],['blob',12,15.4,9,2.2,'s',.08],['blob',23.8,15.2,2.6,1.7,'r',.08],['blob',5.4,8.8,2.5,1.9,'m'],['blob',20.6,7.6,2.8,2,'m'],['blob',15.7,9.2,1.1,1.9,'p'],['spray','f','gm',.05]],
    paths:[],
    props:[{t:'farolb',id:'farol',at:[14.2,5.2]},{t:'calcada',r:[-1,11.15,28,12.5]},{t:'quiosque',id:'quiosque',at:[6.2,8.6]},{t:'pcocos',id:'cocos',at:[8.1,9.7]},{t:'carrinho',id:'carrinho',at:[11.2,10.0]},{t:'mangueira',id:'mangueira',at:[20.6,7.4]},
      ...COQ([[2.0,6.0],[3.6,3.8],[8.2,3.4],[9.8,6.0,3],[19.4,3.4,2],[23.2,4.8],[25.0,8.0,5],[2.4,9.6,1],[4.6,14.6,4],[9.0,15.6,7],[15.2,15.6,2],[19.2,14.6,6],[24.6,9.6,3]]),
      {t:'gsol',at:[7.0,15.4],c:'#ff7f96',c2:'#fff6e6'},{t:'gsol',at:[12.6,15.6],c:'#38b8c9',c2:'#ffd23f'},{t:'gsol',at:[17.2,15.0],c:'#ffc93a',c2:'#ff7f96'},{t:'castle',at:[10.6,16.2]},{t:'canoa',at:[20.6,14.6],c:'#ff8f5a',dry:1,a:-.6},{t:'shell',at:[8.6,16.6]},{t:'shell',at:[14.6,16.8]},
      {t:'bench',at:[4.0,9.7],dir:'x'},{t:'bench',at:[17.6,9.7],dir:'x'},{t:'bench',at:[23.0,9.6],dir:'x'},...LP([[1.4,10.2],[9.6,13.5],[14.0,9.9],[18.9,13.5],[23.6,10.2]]),{t:'rock',at:[22.6,14.6]},{t:'rock',at:[24.6,15.8]},{t:'stone',at:[25.0,14.2]},{t:'rock',at:[2.4,14.4]},{t:'bush',at:[10.9,3.4]},{t:'bush',at:[17.6,2.6]},{t:'bush',at:[18.2,8.0]},{t:'bush',at:[9.0,8.0]},{t:'bush',at:[3.2,7.6]},{t:'flowers',at:[12.4,8.8]},{t:'flowers',at:[18.6,8.9]},{t:'flowers',at:[8.4,5.2]},{t:'flowers',at:[22.4,8.6]},{t:'muda',at:[13.2,9.9]},{t:'muda',at:[17.0,9.0],v:1},
      {t:'csign',at:[1.9,13.6],text:'Mercado',arrow:-1},{t:'csign',at:[25.2,13.4],text:'Porto da Barra',arrow:1},{t:'saveiro',at:[5.6,20.6],c:'#e2574a',a:.5},{t:'saveiro',at:[25.8,19.8],c:'#3f9a6a',sail:'#fff0d0',a:-.4},{t:'canoa',at:[15.4,19.8],c:'#4fc3e8',a:.3}],
    exits:[{at:[.9,11.8],to:'mercado',entry:'barra',label:'Mercado Modelo'},{at:[26.1,11.8],to:'porto',entry:'barra',label:'Porto da Barra'}],
    entries:{start:[13.2,12.0,'y'],mercado:[2.4,11.8,'x'],porto:[24.5,11.8,'-x'],mapa:[13.2,12.0,'y']} };

  // ---------- the lower city: the market, the lift, the boats that bring fruit from across the bay ----------
  S.mercado={ id:32, name:'Mercado Modelo', biome:'salvador', music:'mercado', W:28, H:20, city:1, wz:-.85, still:1, flow:[.12,.05], wind:{high:[1,-.2],low:[1,-.25]},
    ops:[['rect',0,0,28,20,'p'],['rect',0,12.8,28,20,'w']], areas:[{k:'w',r:[-40,12.8,70,64]},{k:'r',r:[-40,11.5,70,12.7]},{k:'r',r:[10.4,4.8,20.4,6.2]},{k:'r',c:[5.2,6.4,2.2,1.5]}],
    walk:[{r:[0,4.8,27.6,12.4]}], frame:[[0,1,5.6],[27,1,3.4],[0,15,0],[27,16,0]],
    props:[{t:'encosta',x0:-24,x1:42,y:-1.2,h:5.6,skip:[3.6,6.8],seed:8,bands:[{r:[-24,-12,42,-3.2],n:'-y',h:[1.9,2.7],z:5.2}]},{t:'elev',id:'elevador',at:[5.2,2.4]},{t:'modelo',id:'modelo',at:[11.2,.7]},
      casa(-9.4,.3,2.9,2.4,'rosa',{n:2,ny:3}),casa(-6.4,.3,2.7,2.4,'azul',{n:3,ny:3}),casa(-3.6,.3,2.9,2.4,'amar',{n:2,ny:3,plat:1}),casa(-.6,.3,3.0,2.4,'verde',{n:2,ny:3,dc:'#c9573f',y:[{k:'loja',u:1.5,w:2.5,c:'#e2574a',name:'REDES',panos:['#ffd23f','#ff7f96','#4fc3e8','#fff6e0','#7fcb6a']}]}),
      casa(20.6,.3,2.8,2.6,'coral',{n:2,ny:3,dc:'#2f7f6a',y:[{k:'loja',u:1.4,w:2.4,c:'#2f7f6a',name:'CESTOS',goods:['#d9a45c','#c98f4a','#e8c078']}]}),casa(23.5,.3,2.9,2.6,'lilas',{n:3,ny:3,dc:'#5a4a9a'}),casa(26.5,.3,2.8,2.6,'creme',{n:2,ny:3,dc:'#3f7fb8'}),casa(29.4,.3,2.8,2.6,'azul',{n:3,ny:3,dc:'#fff0d8'}),casa(32.3,.3,2.8,2.6,'ocre',{n:2,ny:3}),
      {t:'banca',id:'banca',at:[9.4,8.4]},{t:'balaio',at:[7.2,8.0],f:'umbu'},{t:'balaio',at:[7.0,8.9],f:'mangaba'},{t:'balaio',at:[12.3,8.2],f:'caja'},{t:'caixas',at:[13.6,7.6],list:['coco','abacaxi']},{t:'fitas',id:'fitas',at:[16.2,7.2],L:3.2,n:34},{t:'balaio',at:[24.6,8.0],f:'manga'},{t:'nets',at:[23.6,11.0]},{t:'crates',at:[18.4,11.0]},{t:'barrel',at:[14.6,11.4]},{t:'barrel',at:[15.1,11.7]},{t:'crates',at:[3.0,11.4]},{t:'muda',at:[10.6,5.4]},{t:'muda',at:[20.0,5.4],v:1},
      {t:'mureta',pts:[[-14,12.55],[2.0,12.55]]},{t:'mureta',pts:[[27.0,12.55],[42,12.55]]},...LP([[2.6,9.8],[17.0,11.3],[21.6,7.4],[26.6,10.6]]),{t:'cbench',at:[7.6,6.0]},{t:'cbench',at:[22.2,5.6]},{t:'plank',at:[20.6,12.5]},{t:'saveiro',id:'saveiro',at:[20.8,15.0],c:'#2f7fa8',h0:-1.0,a:0},{t:'saveiro',at:[8.6,16.0],c:'#e2574a',sail:'#fff0d0',h0:-1.0,a:.12},{t:'canoa',at:[14.0,14.6],c:'#ffd23f',a:.3},{t:'canoa',at:[3.4,15.0],c:'#7fcb6a',a:-.4},{t:'redondo',id:'saomarcelo',at:[17.4,24.4]},{t:'saveiro',at:[28.4,20.6],c:'#3f9a6a',h0:-1.0,a:-.5},
      {t:'csign',at:[1.4,7.4],text:'Barra',arrow:-1},{t:'csign',at:[7.6,5.0],text:'Pelourinho',arrow:-1}],
    exits:[{at:[.9,9.4],to:'barra',entry:'mercado',label:'Farol da Barra'},{at:[5.2,4.5],to:'pelourinho',entry:'mercado',label:'Pelourinho'}],
    entries:{barra:[2.6,9.4,'x'],pelourinho:[5.2,6.4,'y'],mapa:[12.6,10.0,'y']} };

  // ---------- Pelourinho: the painted square ----------
  S.pelourinho={ id:33, name:'Pelourinho', biome:'salvador', music:'pelourinho', W:24, H:24, city:1, wind:{high:[.6,-.6],low:[.7,-.5]},
    ops:[['rect',0,0,24,24,'p']], areas:[{k:'r',r:[2.4,2.5,60,3.5]},{k:'r',r:[2.4,2.5,3.5,60]},{k:'r',c:[14.4,8.8,2.6]},{k:'r',poly:[[8.6,3.4],[13.4,3.4],[14.4,5.6],[7.6,5.6]]}],
    walk:[{r:[2.6,2.6,24,24]}], frame:[[1,1,4.4],[23,1,3.4],[1,23,3.4],[14.6,14.6,0]],
    props:[{t:'igreja',id:'igreja',at:[8.7,-1.0]},
      casa(-8.6,-.1,2.9,2.5,'verde',{n:2,ny:3}),casa(-5.6,-.1,2.8,2.5,'coral',{n:3,ny:3}),casa(-.4,-.1,2.8,2.5,'lilas',{n:2,ny:3,nx:2}),casa(2.5,-.1,2.9,2.5,'amar',{n:3,ny:3,dc:'#2f7f6a',fl:['#ff5f7e','#fff']}),casa(5.5,-.1,2.9,2.5,'rosa',{n:2,ny:3,dc:'#3f6fb0',plat:1}),
      casa(13.7,-.1,3.0,2.5,'terra',{n:3,ny:3,dc:'#fff0d8',fl:['#ffd23f','#ff7f96']}),casa(16.8,-.1,2.9,2.5,'azul',{n:2,ny:3,dc:'#e2574a',y:[{k:'loja',u:1.45,w:2.5,c:'#e2574a',name:'TAMBORES',goods:['#ffd23f','#2f9a4f','#e2483f','#4fc3e8']}]}),casa(19.8,-.1,2.8,2.5,'ocre',{n:3,ny:3,dc:'#2f7f6a'}),casa(22.7,-.1,2.9,2.5,'menta',{n:2,ny:3,dc:'#b5483c',plat:1}),casa(25.7,-.1,2.9,2.5,'rosa',{n:3,ny:3}),casa(28.7,-.1,2.9,2.5,'azul',{n:2,ny:3}),
      casa(-.1,3.0,2.5,2.9,'azul',{n:3,ny:0,nx:3,dc:'#fff0d8',fl:['#ff5f7e','#ffd23f']}),casa(-.1,6.0,2.5,2.9,'creme',{n:2,ny:0,nx:3,dc:'#c9573f',x:[{k:'loja',u:1.45,w:2.5,c:'#3f7fb8',name:'RENDAS',panos:['#ffffff','#fff6e6','#ffe3ea','#ffffff']}]}),casa(-.1,9.0,2.5,2.8,'coral',{n:3,ny:0,nx:3,dc:'#2f6f9a'}),casa(-.1,11.9,2.5,3.0,'verde',{n:2,ny:0,nx:3,dc:'#5a4a9a',plat:1}),casa(-.1,15.0,2.5,2.9,'amar',{n:3,ny:0,nx:3,dc:'#e2574a',fl:['#ffffff','#ff7f96']}),casa(-.1,18.0,2.5,2.9,'lilas',{n:2,ny:0,nx:3,dc:'#2f7f6a'}),casa(-.1,21.0,2.5,2.8,'terra',{n:3,ny:0,nx:3,dc:'#fff0d8'}),casa(-.1,23.9,2.5,2.9,'menta',{n:2,ny:0,nx:3}),casa(-.1,26.9,2.5,2.9,'rosa',{n:3,ny:0,nx:3}),
      {t:'bairro',seed:33,bands:[{r:[-30,-26,40,-3.2],n:'-y',h:[2.2,3.4]},{r:[-32,-.6,-3.0,2.3],n:'-x',h:[2.2,3]},{r:[-32,3.0,-1.4,42],n:'-x',h:[2.2,3.2]},{r:[31.8,-.6,46,2.3],n:'+x',h:[2.2,3]}]},
      {t:'casarao',at:[26.6,5.4],w:2.8,d:2.6,c:'coral',n:1,ny:3,nx:2},{t:'casarao',at:[5.6,26.4],w:2.6,d:2.8,c:'azul',n:1,ny:3,nx:2},
      {t:'cruzeiro',id:'cruzeiro',at:[17.6,5.6]},{t:'tabuleiro',id:'tabuleiro',at:[7.4,9.0]},{t:'roda',at:[14.4,8.8],R:1.75},{t:'berims',id:'berims',at:[12.0,6.2]},{t:'tambores',id:'tambores',at:[8.4,15.6],list:[[-.8,0,0,.36,.5],[0,.1,0,.4,.56],[.86,0,'t',0],[1.42,.24,'t',1],[-.3,.86,0,.28,.32],[.5,.92,0,.28,.32]]},{t:'quadros',id:'quadros',at:[3.0,11.0],a:1,n:4},{t:'quadros',at:[3.0,18.6],a:1,n:3,v:2},
      {t:'bandeir',L:[[[2.5,6.4,2.7],[7.0,2.5,2.5]],[[2.5,12.6,2.7],[14.4,2.5,3.2]]],sag:.045},{t:'bandeir',L:[[[14.0,2.94,2.16],[16.9,2.94,2.16]],[[16.9,2.94,2.16],[19.8,2.94,2.16]],[[19.8,2.94,2.16],[22.7,2.94,2.16]],[[2.94,5.9,2.16],[2.94,8.9,2.16]],[[2.94,8.9,2.16],[2.94,11.8,2.16]],[[2.94,11.8,2.16],[2.94,14.8,2.16]],[[2.94,14.8,2.16],[2.94,17.8,2.16]],[[2.94,17.8,2.16],[2.94,20.8,2.16]]],sag:.1},{t:'luzes',at:[11,11],L:[[[2.5,9.4,2.9],[10.4,2.5,2.9]],[[2.5,14.6,3.0],[16.6,2.5,3.0]],[[14.0,3.0,1.98],[16.9,3.0,1.98]],[[16.9,3.0,1.98],[19.8,3.0,1.98]],[[19.8,3.0,1.98],[22.7,3.0,1.98]],[[3.0,5.9,1.98],[3.0,8.9,1.98]],[[3.0,8.9,1.98],[3.0,11.8,1.98]],[[3.0,11.8,1.98],[3.0,14.8,1.98]],[[3.0,14.8,1.98],[3.0,17.8,1.98]],[[3.0,17.8,1.98],[3.0,20.8,1.98]]],copas:[[20.6,14.8],[13.4,18.8]]},
      {t:'muda',at:[4.0,4.0]},{t:'muda',at:[12.6,3.4],v:1},{t:'muda',at:[3.8,14.8],v:2},...LP([[6.8,5.8],[20.6,4.2],[4.2,8.4],[12.0,12.0],[4.2,17.8],[18.6,9.0]]),{t:'cbench',at:[13.6,12.6]},{t:'cbench',at:[20.4,6.4]},{t:'terrace',at:[17.2,12.4],list:[[0,0,0],[1.7,.5,1],[.5,1.9,2]]},{t:'tree',at:[20.6,14.8],k:'round',v:0},{t:'tree',at:[13.4,18.8],k:'round',v:1},{t:'cbench',at:[13.4,17.6]},{t:'fitas',at:[8.4,18.4],L:2.6,n:24,seed:9},{t:'quadros',at:[17.4,2.95],n:3,v:1},{t:'muda',at:[16.4,3.2]},{t:'muda',at:[20.2,3.2],v:2},{t:'balaio',at:[9.0,8.2],f:'mangaba'},{t:'kombi',id:'kombi',at:[5.8,20.8],a:PI/2},
      {t:'csign',at:[22.4,4.6],text:'Elevador',arrow:1}],
    exits:[{at:[23.1,3.8],to:'mercado',entry:'pelourinho',label:'Mercado Modelo'}],
    entries:{mercado:[21.4,3.8,'-x'],dunas:[6.6,18.6,'-y'],mapa:[11.0,9.6,'y'],festa:[10.6,14.2,'y']} };

  // ---------- Porto da Barra: calm water, the race ----------
  S.porto={ id:34, name:'Porto da Barra', biome:'orla', still:1, music:'porto', W:28, H:25, wind:{high:[.9,-.2],low:[1,0]},
    ops:[['blob',13.6,7.4,14.4,7.6,'s',.04],['rect',-1,-1,29,6.2,'p'],['blob',3,2,5,5,'p'],['blob',25,2.4,5,4.6,'p'],['blob',23.6,9.6,3.6,3.2,'s'],['blob',24.6,10.6,2.4,2.2,'r',.06],['blob',4.6,9.4,4.6,4.4,'s']],
    paths:[],
    props:[casa(1.4,-.1,2.8,2.3,'amar',{n:2,ny:3,nx:0,dc:'#2f6f9a'}),casa(4.3,-.1,2.9,2.3,'azul',{n:3,ny:3,dc:'#fff0d8',fl:['#ff5f7e','#ffd23f']}),casa(7.3,-.1,2.8,2.3,'coral',{n:2,ny:3,dc:'#2f7f6a',plat:1}),casa(10.2,-.1,2.9,2.3,'menta',{n:3,ny:3,dc:'#c9573f'}),casa(16.4,-.1,2.9,2.3,'rosa',{n:2,ny:3,dc:'#3f6fb0'}),casa(19.4,-.1,2.8,2.3,'creme',{n:3,ny:3,dc:'#e2574a',fl:['#ff7f96','#fff']}),casa(22.3,-.1,2.9,2.3,'verde',{n:2,ny:3,nx:2,dc:'#5a4a9a',plat:1}),
      {t:'calcada',r:[0,3.6,28,4.9]},{t:'mureta',pts:[[.6,6.0],[11.8,6.0]]},{t:'mureta',pts:[[15.8,6.0],[27.2,6.0]]},{t:'fortim',id:'fortim',at:[24.8,9.4]},{t:'arquib',id:'arquib',at:[4.6,8.8]},{t:'podio',id:'podio',at:[9.0,8.6]},{t:'portalb',id:'portal',at:[15.4,12.4],text:'LARGADA',c:'#ff7f96'},{t:'salva',id:'salva',at:[19.4,11.8]},
      {t:'flut',at:[13.4,14.6],w:4.0,d:1.3,z:-.12},{t:'raias',L:[[[12.6,16.2],[12.6,24.6]],[[14.5,16.2],[14.5,24.6]],[[16.4,16.2],[16.4,24.6]],[[18.3,16.2],[18.3,24.6]]]},{t:'boia',at:[11.2,17.6]},{t:'boia',at:[20.0,18.2],c:'#ffc93a'},{t:'barcot',at:[23.6,17.0],c:'#ff8f5a',a:.4},{t:'barcot',at:[6.6,18.4],c:'#4fc3e8',a:-.2},
      {t:'gsol',at:[2.0,11.2],c:'#38b8c9',c2:'#ffd23f'},{t:'gsol',at:[7.4,11.6],c:'#ff7f96',c2:'#fff6e6'},{t:'gsol',at:[21.2,8.0],c:'#ffc93a',c2:'#ff7f96'},{t:'gsol',at:[11.0,11.4],c:'#7fcb6a',c2:'#ffffff'},{t:'canoa',at:[21.8,12.6],c:'#ff8f5a',dry:1,a:-.5},{t:'canoa',at:[3.8,13.0],c:'#7fcb6a',dry:1,a:.4},{t:'garrafa',id:'garrafa',at:[1.6,13.0]},{t:'castle',at:[9.4,13.2]},{t:'shell',at:[6.4,13.6]},{t:'shell',at:[20.4,13.8]},
      ...COQ([[1.4,7.6,2],[8.6,7.0,4],[18.6,7.4,6],[26.8,6.9,2],[14.6,.8,5],[13.6,2.2,3],[26.4,2.6,1]]),...LP([[2.6,5.4],[9.6,5.4],[18.0,5.4],[24.6,5.4]]),{t:'bench',at:[6.2,5.3],dir:'x'},{t:'bench',at:[21.4,5.3],dir:'x'},{t:'bandeir',L:[[[2.6,5.4,1.7],[9.6,5.4,1.7]],[[18.0,5.4,1.7],[24.6,5.4,1.7]]],sag:.06},{t:'muda',at:[11.6,5.2]},{t:'muda',at:[16.0,5.2],v:1},
      {t:'csign',at:[2.2,3.0],text:'Farol da Barra',arrow:-1}],
    exits:[{at:[.9,4.3],to:'barra',entry:'porto',label:'Farol da Barra'}],
    entries:{barra:[2.6,4.3,'x'],mapa:[13.8,7.6,'y'],largada:[15.4,13.4,'y'],podio:[10.4,9.6,'-x']} };

  // ---------- the race: a long blue street of water ----------
  S.raia={ id:35, name:'A prova', biome:'orla', still:1, music:'prova', W:76, H:18, wind:{high:[1,-.2],low:[1,-.1]},
    ops:[['blob',2.0,8.6,3.4,5.6,'s',.06],['blob',72.6,8.8,4.2,6,'s',.06],['blob',72.8,8.6,3,3.6,'g'],['blob',20,1.2,3.4,1.5,'s',.1],['blob',20,.9,2.2,.9,'g'],['blob',44,.8,4,1.5,'s',.1],['blob',44,.6,2.8,.9,'g'],['blob',33,17.4,2.4,1.1,'s',.1],['blob',60,17.2,2.6,1.1,'r',.1]],
    paths:[], walk:[{r:[0,0,76,18]}],
    props:[{t:'portalb',at:[4.6,9.0],text:'LARGADA',c:'#ff7f96',a:-PI/2},{t:'portalb',at:[70.4,9.0],text:'CHEGADA',c:'#38b8c9',a:-PI/2},{t:'raias',L:[[[6.4,4.6],[69,4.6]],[[6.4,6.8],[69,6.8]],[[6.4,9.0],[69,9.0]],[[6.4,11.2],[69,11.2]],[[6.4,13.4],[69,13.4]]]},
      ...COQ([[1.0,5.4,1],[.8,11.6,4],[19.2,.9,2],[21.2,1.1,5],[42.6,.7,3],[45.2,.8,6],[33.2,17.4,1],[72.6,5.0,2],[74.4,7.6,3],[73.6,12.0,4]]),{t:'fortim',at:[44.2,-3.6]},{t:'barcot',at:[13.4,1.9],c:'#ff8f5a',a:.2},{t:'barcot',at:[27.6,2.0],c:'#4fc3e8',a:-.2},{t:'barcot',at:[37.2,1.8],c:'#ffd23f',a:.1},{t:'barcot',at:[52.6,2.0],c:'#7fcb6a',a:.2},{t:'barcot',at:[62.2,1.8],c:'#ff7f96',a:-.1},{t:'barcot',at:[23.4,16.6],c:'#ffffff',a:.3},{t:'barcot',at:[49.6,16.8],c:'#ff8f5a',a:-.2},{t:'saveiro',at:[31.6,-2.6],c:'#2f7fa8',a:.1},{t:'saveiro',at:[57.6,-3.0],c:'#e2574a',sail:'#fff0d0',a:-.1},{t:'saveiro',at:[9.0,-2.6],c:'#3f9a6a',a:.2},
      {t:'boia',at:[17.6,15.6],c:'#ffc93a'},{t:'boia',at:[40.6,15.4]},{t:'boia',at:[56.4,15.6],c:'#38b8e0'},{t:'boia',at:[66.4,15.2],c:'#ffc93a'},{t:'arquib',at:[73.2,3.4]},{t:'gsol',at:[72.0,13.0],c:'#ffc93a',c2:'#ff7f96'},{t:'gsol',at:[2.0,13.0],c:'#38b8c9',c2:'#ffd23f'}],
    exits:[],entries:{start:[7.4,7.9,'x'],mapa:[7.4,7.9,'x']} };

  // ---------- the dunes of Itapuã: white sand, a dark lake, four roads ----------
  S.dunas={ id:36, name:'Dunas de Itapuã', biome:'duna', music:'dunas', W:24, H:22, city:1, wz:-.35, still:1, flow:[.1,.05], wind:{high:[1,-.3],low:[1,-.2]},
    ops:[['rect',0,0,24,22,'s']], areas:[{k:'d',r:[-40,9.9,70,12.1]},{k:'d',r:[10.9,-40,13.1,70]},{k:'d',c:[12,11,2.5]},{k:'g',c:[5.6,5.4,5.0,3.6]},{k:'w',c:[5.4,5.2,3.9,2.5]},{k:'m',c:[18.6,16.8,3.0,2.2]},{k:'m',c:[18.4,4.6,2.6,1.8]},{k:'m',c:[5.4,17.2,2.8,2.0]}],
    walk:[{r:[0,9.7,24,12.3]},{r:[10.7,0,13.3,22]},{c:[12,11,3.6]},{r:[8.4,7.6,11,10]}],
    props:[{t:'dunas',list:[[18.6,-2.6,5.4,3.0,1.9,.1],[27.6,3.6,4.8,3.2,2.2,.3],[4.6,-1.2,5.6,2.4,2.0,-.1],[-5.0,4.0,4.2,3.6,2.3,.2],[-4.0,17.0,4.6,3.4,1.7,-.2],[17.4,20.4,3.0,1.9,.9,.2],[29.0,17.6,5.4,3.6,1.5,.1],[5.2,24.8,5.6,2.6,1.1,0],[21.4,7.4,1.9,1.3,.95,.2],[2.4,14.4,1.9,1.4,.85,-.2],[15.8,7.0,1.7,1.2,.7,.1],[-12,11,4.0,7,.5,0,0,0],[12,-13,7,4,.5,0,0,0]]},
      {t:'restinga',list:[[9.4,7.0],[2.0,7.6],[8.8,3.0],[1.8,3.2],[15.4,14.0],[8.4,14.2],[20.4,13.6],[15.0,17.6],[8.8,18.4],[14.8,3.4],[8.6,1.4],[22.0,9.0],[3.6,12.9],[19.6,2.2],[6.4,14.6]]},
      ...COQ([[16.6,15.6,2],[19.6,18.0,4],[21.0,15.4,1],[4.0,16.4,3],[6.8,18.2,5],[17.0,3.6,6],[20.2,5.2,1],[1.2,5.6,2],[9.2,4.6,3],[5.0,1.6,5]]),{t:'varal',at:[7.0,8.2],to:[9.8,6.6]},{t:'canoa',at:[4.6,5.4],c:'#c98f5c',a:.6},{t:'placa4',id:'placa',at:[13.9,9.2],spin:1,L:[['AEROPORTO',0,'#e2574a'],['?',.1,'#2f7f6a'],['PRAIA',-.06,'#3f7fb8']]},{t:'kombi',id:'kombi',at:[9.6,12.9],a:0},{t:'reeds',at:[8.6,6.4]},{t:'reeds',at:[2.2,4.4]},{t:'reeds',at:[6.0,8.0]}],
    exits:[{at:[.9,11],to:'pelourinho',entry:'dunas',label:'Pelourinho'},{at:[12,.9],to:'aeroporto',entry:'dunas',label:'Estrada do coqueiro'},{at:[23.1,11],to:'aeroporto',entry:'dunas',label:'Estrada da cerca'},{at:[12,21.1],to:'aeroporto',entry:'dunas',label:'Estrada do vento'}],
    entries:{start:[9.4,11,'x'],pelourinho:[2.6,11,'x'],aeroporto:[12,12.6,'y'],mapa:[11.4,11.4,'x']} };

  // ---------- the airport at the end of the bamboo ----------
  S.aeroporto={ id:37, name:'Aeroporto', biome:'aero', music:'aeroporto', W:28, H:20, city:1, wind:{high:[1,-.2],low:[1,-.2]},
    ops:[['rect',0,0,28,20,'g']], areas:[{k:'d',r:[-40,7.7,9.4,10.5]},{k:'p',r:[8.6,4.4,22.6,13.4],rad:1.2},{k:'g',c:[18.6,12.0,2.0,1.05]},{k:'r',r:[22.6,-40,70,70]},{k:'p',r:[22.3,-40,22.9,70]},{k:'m',c:[4.4,14.6,3.4,2.4]},{k:'m',c:[14.6,16.8,4,2]}],
    walk:[{r:[0,8,10,10.2]},{r:[8.8,5.8,22.4,13.0]},{r:[22,7.4,24.4,10.8]}],
    props:[{t:'bambuzal',id:'bambu',at:[-4.4,9.1],L:10.4,w:1.85,seed:5},{t:'terminal',id:'terminal',at:[10.6,1.2]},{t:'aviao',id:'aviao',at:[27.6,9.0],a:PI*.5+.35},{t:'cfence',pts:[[22.7,-8],[22.7,7.0]],h:.8},{t:'cfence',pts:[[22.7,11.2],[22.7,26]],h:.8},
      {t:'placa4',id:'chegadas',at:[9.8,6.4],L:[['EMBARQUE',0,'#3f7fb8'],['TÁXI',.05,'#e0a030']]},{t:'malas',id:'malas',at:[19.6,8.4],list:[[0,0,0],[.6,.2,2],[1.1,-.1,1]]},{t:'malas',at:[12.6,7.2],list:[[0,0,3],[.5,.16,4]]},{t:'cbench',at:[15.4,12.4]},{t:'cbench',at:[12.4,12.4]},{t:'bed3',at:[18.6,12.0],rx:1.5,ry:.6,n:30,cols:['#ff5f7e','#ffd23f','#ffffff','#ff9a3f']},{t:'muda',at:[14.0,6.2]},{t:'muda',at:[18.2,6.2],v:1},{t:'muda',at:[21.6,6.4],v:2},...LP([[9.4,12.6],[21.6,12.4]]),
      ...COQ([[3.0,13.2,2],[6.4,15.4,4],[11.4,15.8,1],[16.6,17.8,3],[20.4,15.6,6],[2.4,4.4,5],[6.2,3.0,2],[8.0,.6,1],[19.6,-1.0,3]]),{t:'bush',at:[4.6,16.8]},{t:'bush',at:[8.4,14.4]},{t:'bush',at:[18.4,15.4]},{t:'bush',at:[4.2,3.0]},{t:'flowers',at:[13.6,15.0]},{t:'flowers',at:[8.2,12.4]},{t:'dunas',list:[[-4,20,5,3,1.2,0],[10,24,6,3,1.3,.1],[4,-5,6,3,1.6,0],[16,-7,7,3,1.8,.1]]}],
    exits:[{at:[.9,9.1],to:'dunas',entry:'aeroporto',label:'Dunas de Itapuã'}],
    entries:{dunas:[2.8,9.1,'x'],mapa:[13.4,9.6,'y'],start:[2.8,9.1,'x']} };
  for(const k of ['barra','mercado','pelourinho','porto','raia','dunas','aeroporto']) WORLD.S[k].key=k;
})();
