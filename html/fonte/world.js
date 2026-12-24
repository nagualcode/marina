// ===== Marina — the five places of chapter 1, painted tile by tile =====
// Ground: . sea   g grass   f grass with flowers   m meadow   s sand   p paving   r rock   d earth   w water (river, lake)
// Coordinates are tiles; x runs down to the right on screen, y down to the left. Buildings are given by their back corner and size.
const WORLD=(()=>{
  // ---------- painting a ground map from a few strokes ----------
  function paint(W,H,ops,seed,areas){ const g=[...Array(H)].map(()=>Array(W).fill('.')), r=seeded(seed||7);
    const each=f=>{ for(let j=0;j<H;j++) for(let i=0;i<W;i++) f(i,j,i+.5,j+.5); };
    const dseg=(px,py,a,b)=>{ const vx=b[0]-a[0], vy=b[1]-a[1], l2=vx*vx+vy*vy||1, u=Math.max(0,Math.min(1,((px-a[0])*vx+(py-a[1])*vy)/l2)); return Math.hypot(px-a[0]-vx*u,py-a[1]-vy*u); };
    for(const op of ops){ const k=op[0];
      if(k==='blob'){ const [,cx,cy,rx,ry,ch,wob]=op; each((i,j,x,y)=>{ const a=Math.atan2(y-cy,x-cx), q=1+(wob||0)*(Math.sin(a*3+cx)*.6+Math.sin(a*5+cy)*.4); if(((x-cx)/rx)**2+((y-cy)/ry)**2<q*q) g[j][i]=ch; }); }
      else if(k==='rect'){ const [,x0,y0,x1,y1,ch]=op; each((i,j,x,y)=>{ if(x>x0&&x<x1&&y>y0&&y<y1) g[j][i]=ch; }); }
      else if(k==='line'){ const [,pts,wd,ch,only]=op; each((i,j,x,y)=>{ if(only&&!only.includes(g[j][i])) return; for(let n=1;n<pts.length;n++) if(dseg(x,y,pts[n-1],pts[n])<wd/2){ g[j][i]=ch; break; } }); }
      else if(k==='on'){ const [,from,to,cx,cy,rx,ry]=op; each((i,j,x,y)=>{ if(from.includes(g[j][i])&&((x-cx)/rx)**2+((y-cy)/ry)**2<1) g[j][i]=to; }); }
      else if(k==='coast'){ const [,ch,dep,only,cond]=op; const near=(i,j)=>{ for(let dj=-dep;dj<=dep;dj++) for(let di=-dep;di<=dep;di++){ const v=(g[j+dj]||[])[i+di]; if(v===undefined||v==='.') return true; } return false; };
        const mark=[]; each((i,j,x,y)=>{ if(g[j][i]!=='.'&&g[j][i]!=='w'&&(!only||only.includes(g[j][i]))&&(!cond||cond(x,y))&&near(i,j)) mark.push([i,j]); }); for(const [i,j] of mark) g[j][i]=ch; }
      else if(k==='spray'){ const [,ch,on,p]=op; each((i,j)=>{ if(on.includes(g[j][i])&&r()<p) g[j][i]=ch; }); } }
    for(const A of areas||[]) each((i,j,x,y)=>{ if(TERR.inArea(A,x,y)) g[j][i]=A.l||A.k; });
    return g.map(row=>row.join('')); }

  // ---------- the places ----------
  // props: {t:type, at:[x,y], ...}; a building's `at` is its back corner, a round thing's `at` its middle
  // exits: walking to `at` leads to `to` (a place) at its entry `entry`; entries: [x,y, the way she faces]
  const S={};
  const TREE=(list,kind)=>list.map(([x,y,v])=>({t:'tree',at:[x,y],k:kind||'round',v:v|0}));

  S.vila={ id:1, name:'Vila Ventania', biome:'vila', music:'vila', W:29, H:23, wind:{high:[.9,-.4],low:[1,-.3]},
    ops:[['blob',14.5,11.2,14.6,11.6,'g',.05],['blob',3.5,4,4.2,4.2,'g'],['blob',25.5,4.5,4,4,'g'],['blob',24,19,5,3.2,'g'],['blob',5,19,5.5,3.3,'g'],
      ['blob',22.4,5,4.4,3.4,'m'],['blob',2.2,13.2,2.6,3,'m'],
      ['line',[[-1,17.7],[5,17.3],[10,18],[14,17.5],[19,17.1],[24,17.7],[30,17.4]],1.75,'w'],
      ['coast','s',1,'gm',(x,y)=>y>18.6],['blob',14.6,10.2,3.3,3,'p'],['spray','f','g',.07],['blob',4.2,8.2,2.2,.9,'f']],
    paths:[[[6.3,5.2],[8.4,7.2],[11.2,8.4],[12.4,9.1]],[[11.1,7.9],[11.4,8.5]],[[17.6,8.1],[16.6,9]],[[16.9,10.2],[21,9.9],[25,9.4],[28.6,9.6]],[[14.4,12.6],[14.3,15.4],[14.25,16.2]],[[14.25,18.9],[14.2,20.6],[14.1,22.6]],
      [[12.6,11.4],[11.6,12.1]],[[14.3,14],[12.4,14.9]],[[16.5,12.1],[19.2,13.6],[22.5,14.5],[24.1,13.9]],[[21,9.9],[22.1,7.3],[22.7,5.9]],[[8.4,7.2],[7.6,9.9]]],
    props:[
      {t:'casa',id:'casa',at:[3,3.6],w:3,d:2.6},{t:'bench',at:[6.6,6.0],dir:'y'},{t:'varal',at:[1.9,8.9],to:[5.8,8.9]},{t:'horta',at:[2.3,6.7],w:2.6,d:.9},
      {t:'fence',pts:[[2,6.5],[2,10.1]]},{t:'fence',pts:[[2,10.1],[6.2,10.1]]},
      {t:'padaria',id:'padaria',at:[9.6,5.2],w:3,d:2.4},{t:'coop',at:[6.4,9.8]},{t:'crates',at:[12.9,6.6]},{t:'barrel',at:[9.3,7.3]},
      {t:'ferramentas',id:'loja',at:[16.2,5.4],w:2.8,d:2.4},{t:'barrel',at:[19.3,7.4]},{t:'tools',at:[19.2,6.4]},
      {t:'moinho',at:[22.8,4.6]},{t:'fonte',at:[14.6,10.2]},{t:'festoon',at:[14.6,10.2]},
      {t:'correio',id:'correio',at:[9,11.2],w:2.2,d:1.9},{t:'mailbox',at:[11.6,13.3]},
      {t:'marcenaria',id:'marcenaria',at:[8.8,13.9],w:2.8,d:2.1},{t:'woodpile',at:[8.3,16.5]},
      {t:'bridge',id:'ponte',at:[14.25,16.1],to:[14.25,19.0]},
      {t:'casinha',at:[23,11.8],w:2,d:1.8,roof:'#e0794a',wall:'#fff1de'},{t:'well',at:[25.6,14.6]},
      {t:'orange',id:'laranjeira',at:[20.5,13.6],big:1},{t:'orange',at:[17.7,13.1]},{t:'orange',at:[19.3,15.6]},{t:'orange',at:[22.6,16.0]},{t:'orange',at:[24.7,16.9]},
      {t:'lpost',at:[12.3,8.1]},{t:'lpost',at:[17.2,8.4]},{t:'lpost',at:[12.5,12.4]},{t:'lpost',at:[16.9,12.4]},{t:'bench',at:[15.9,7.6],dir:'x'},
      {t:'sign',at:[26.9,8.7],text:'Bosque',arrow:1},{t:'sign',at:[15.2,21.2],text:'Praia',arrow:1},
      ...TREE([[1.4,2.4,0],[4.2,1.2,3],[7.4,1.8,0],[9.6,2.2,1],[13.2,2.4,0],[15.6,3.1,3],[19.4,2.6,0],[26.6,6.6,3],[27.2,12.6,0],[26.8,16.6,1],[1.2,11.8,3],[3.5,15.2,0],[6.2,15.4,1],[1.8,17.6,0],[8.6,20.2,3],[18.6,20.4,0],[22.8,20.4,3],[25.6,19.6,0],[11.4,2.6,3],[24.6,2.4,3]]),
      {t:'bush',at:[12.2,4.6]},{t:'bush',at:[20.2,8.6]},{t:'bush',at:[7.9,12.8]},{t:'bush',at:[18.6,11.4]},{t:'bush',at:[26,9]},{t:'bush',at:[4.6,16.6]},{t:'bush',at:[11.6,19.7]},{t:'bush',at:[20.8,19.2]},
      {t:'rock',at:[3,19.6]},{t:'rock',at:[24.2,8.1]},{t:'rock',at:[16.6,19.6]},{t:'flowers',at:[13,13.4]},{t:'flowers',at:[16.4,13.3]},{t:'flowers',at:[21.5,7.5]},{t:'flowers',at:[5.2,11.5]},{t:'reeds',at:[4.2,16.9]},{t:'reeds',at:[22,16.6]},{t:'reeds',at:[10.6,16.8]}],
    exits:[{at:[28.4,9.6],to:'bosque',entry:'vila',label:'Bosque dos Sussurros'},{at:[14.1,22.3],to:'praia',entry:'vila',label:'Praia dos Búzios'}],
    entries:{start:[7.6,5.3,'y'],bosque:[27.6,9.6,'-x'],praia:[14.15,21.3,'-y'],nuvem:[14.6,13.0,'y'],mapa:[14.6,12.6,'y']} };

  S.bosque={ id:2, name:'Bosque dos Sussurros', biome:'bosque', still:1, music:'bosque', W:26, H:22, wind:{high:[.8,-.5],low:[1,-.2]},
    ops:[['blob',13,11,13.4,11.4,'m',.06],['blob',3,10,3.5,4,'m'],['blob',13,20,6,2.6,'m'],['blob',17.2,12.4,5.8,4.6,'w',.05],['blob',18.3,12.2,2.2,1.8,'f'],
      ['blob',7,15.6,3,2,'g'],['blob',8,6.4,3,2.4,'g'],['spray','f','gm',.05],['blob',3.4,10,2.6,1.4,'g']],
    paths:[[[0.5,10],[3.6,10.2],[7.2,11],[10.2,12.4],[11.4,13.1]],[[7.2,11],[6.8,13.2],[6.6,14.9,1]],[[3.6,10.2],[5.8,8.4],[9,7.1,1]]],
    props:[
      {t:'oldoak',id:'carvalho',at:[4.6,6.2]},{t:'trunk',id:'tronco',at:[5.4,15.6],len:2.6},{t:'shrine',at:[2.4,13.1]},{t:'stone',at:[10.3,6.3]},
      {t:'elder',id:'anciã',at:[18.6,11.9]},
      {t:'sign',at:[1.4,11.2],text:'Vila',arrow:-1},
      ...TREE([[1.2,2.6,3],[3.6,1.4,3],[6.4,2.2,0],[9.4,1.6,3],[12.4,2.2,3],[15,2.4,0],[18,2.2,3],[21.2,3.2,3],[23.6,6.2,3],[24.4,10.4,0],[24.6,14.4,3],[23.4,18.4,3],[20.4,20.2,0],[16.4,20.8,3],[12.4,20.6,3],[9.6,19.4,0],[5.4,19.6,3],[2.4,17.2,3],[1.2,6.4,0],[10.6,3.6,0],[13.6,5,3],[2.2,15.4,0],[8.6,17.6,3],[19.6,6.2,0],[11.6,16.6,0],[7.8,3.4,1],[16.6,4.2,1],[21.4,7.4,2],[19.4,18.8,1],[14.4,2.6,2],[4.2,13.6,1],[22.8,16.6,1]],'forest'),
      {t:'fern',at:[11,8]},{t:'fern',at:[6.2,4.4]},{t:'fern',at:[15.2,3.8]},{t:'fern',at:[20.2,5.6]},{t:'fern',at:[18.6,17.6]},{t:'flowers',at:[11.4,3.0]},{t:'flowers',at:[14.6,5.6]},{t:'bush',at:[17.8,4.8]},{t:'bush',at:[2.2,8.6]},
      {t:'bush',at:[3.2,8.2]},{t:'bush',at:[9.2,9.4]},{t:'bush',at:[12.4,8.6]},{t:'bush',at:[14.6,18.4]},{t:'bush',at:[4.6,17.4]},{t:'bush',at:[21.6,17.6]},{t:'fern',at:[7.6,8.8]},{t:'fern',at:[9,14.2]},{t:'fern',at:[3.4,12]},{t:'fern',at:[10.6,18.4]},{t:'fern',at:[16.6,6.8]},
      {t:'mush',at:[6.2,10.2]},...[0,1,2,3,4,5,6,7].map(k=>({t:'mush',at:[9.0+Math.cos(k*.785)*.85,4.4+Math.sin(k*.785)*.85]})),{t:'mush',at:[8.4,16]},{t:'mush',at:[2.8,4.6]},{t:'mush',at:[12.6,15.8]},{t:'rock',at:[14.2,7.4],moss:1},{t:'rock',at:[4,16.4],moss:1},
      {t:'reeds',at:[12.4,10.4]},{t:'reeds',at:[13.4,15.2]},{t:'reeds',at:[16.4,16.8]},{t:'reeds',at:[21.8,9.2]},{t:'reeds',at:[22.4,14.6]},{t:'pads',at:[15.4,13.4]},{t:'pads',at:[20.4,14.6]},{t:'pads',at:[16.6,9.6]}],
    exits:[{at:[0.7,10],to:'vila',entry:'bosque',label:'Vila Ventania'}],
    entries:{vila:[1.6,10.1,'x'],mapa:[2.4,10.1,'x'],ilha:[17.4,13.2,'y']} };

  S.praia={ id:3, name:'Praia dos Búzios', biome:'praia', still:1, music:'praia', W:26, H:20, wind:{high:[.9,-.3],low:[1,0]},
    ops:[['blob',12,8.4,11.6,7.6,'s',.06],['blob',13,2,7,2.6,'g'],['blob',3.4,9,3.6,4.6,'r',.08],['blob',22.2,5,2.8,2.4,'r'],['blob',16,12,5,3,'s'],
      ['blob',9.2,13,1,.6,'w'],['blob',11.4,14,.7,.5,'w'],['blob',12.8,1.6,3,1.6,'m']],
    paths:[[[13,0.4],[13,3],[12.4,5.4],[10,7.4],[6.2,9.4]],[[12.4,5.4],[15.6,6.8],[19.4,6.4],[20.4,5.4]],[[15.6,6.8],[17.4,10.4],[17.5,12.4]]],
    rails:[[[3.6,9.4],[6.4,9.4]]],
    props:[
      {t:'mine',id:'mina',at:[1.2,7.4],w:3.2,d:3.8},{t:'lighthouse',at:[22.6,4.4]},{t:'casinha',id:'casamare',at:[19.4,2.8],w:2,d:1.7,roof:'#3f7fbf',wall:'#fff6ea'},
      {t:'pier',id:'pier',at:[17.5,12.4],to:[17.5,18.6]},{t:'boat',at:[20.6,16.6],col:'#e8553e'},{t:'boat',at:[14.4,16.8],col:'#3f8fd9'},
      {t:'nets',at:[14.4,10.6]},{t:'barrel',at:[16.4,11.2]},{t:'crates',at:[18.8,11.4]},{t:'castle',id:'castelo',at:[10.6,11.4]},{t:'umb',at:[8.4,11.8]},{t:'driftwood',at:[5.6,13.6]},
      {t:'sign',at:[14.2,1.4],text:'Vila',arrow:-1},{t:'sign',at:[7.6,8.2],text:'Mina',arrow:-1},
      {t:'rock',at:[2.6,13]},{t:'rock',at:[20.6,9.2]},{t:'rock',at:[23.4,8.2]},{t:'rock',at:[12,15.8]},{t:'reeds',at:[9.4,2.6]},{t:'reeds',at:[16.4,2.2]},{t:'reeds',at:[18.2,3.6]},{t:'reeds',at:[7.6,4.6]},
      ...TREE([[9.2,1.4,3],[17.6,1.2,3],[6.6,3.6,3],[11,0.8,0]],'pine'),{t:'shell',at:[13.4,13.6]},{t:'shell',at:[6.6,12]},{t:'shell',at:[21,12.6]}],
    exits:[{at:[13,0.6],to:'vila',entry:'praia',label:'Vila Ventania'},{at:[4.9,9.4],to:'tunel',entry:'praia',label:'Túnel da Velha Mina',need:'luz'}],
    entries:{vila:[13,1.5,'y'],tunel:[6.2,9.5,'x'],mapa:[13,2.4,'y']} };

  S.tunel={ id:4, name:'Túnel da Velha Mina', biome:'tunel', music:'tunel', W:23, H:14, cave:1, wind:{high:[0,0],low:[0,0]},
    ops:[['blob',5,7,4.6,3.2,'r'],['line',[[1,7],[9,7]],2.6,'r'],['line',[[9,7],[12.6,4.4],[17,2.8]],2.2,'r'],['blob',17.4,2.8,2.4,1.8,'r'],
      ['line',[[9,7],[11.6,9]],2.4,'r'],['blob',19.6,10.4,2.8,2,'r'],['line',[[16.4,10],[20.4,10.4]],2.2,'r'],['spray','d','r',.18]],
    rails:[[[1.4,7],[9,7]],[[9,7],[12.4,4.8],[16.8,3]],[[9,7],[12,8.8],[14.4,9.5],[17,10],[20.4,10.3]]],
    props:[
      {t:'trestle',at:[12.2,8.9],to:[16.2,9.9]},{t:'rubble',at:[17.8,2.4]},{t:'lever',id:'alavanca',at:[8.4,5.6]},{t:'minesign',at:[7.2,5.4]},
      {t:'crystal',at:[3.4,4.6],col:'#7fd8ff'},{t:'crystal',at:[6.6,9.6],col:'#ff9fd8'},{t:'crystal',at:[13.4,3.4],col:'#a9f0c8'},{t:'crystal',at:[18.6,1.6],col:'#7fd8ff'},{t:'crystal',at:[21.2,9.2],col:'#ffe07a'},{t:'crystal',at:[11.2,6.2],col:'#c9a6ff'},
      {t:'stalag',at:[2.4,5.4]},{t:'stalag',at:[7.6,8.8]},{t:'stalag',at:[15.6,2.2]},{t:'stalag',at:[19.4,11.6]},{t:'beam',at:[4.4,7],dir:'y'},{t:'beam',at:[11.4,5.6],dir:'d'},{t:'beam',at:[18.4,10.2],dir:'y'},
      {t:'crates',at:[3.2,8.6]},{t:'oldcart',at:[15.6,3.6]},{t:'puddle',at:[5.6,6]}],
    exits:[{at:[1.1,7],to:'praia',entry:'tunel',label:'Praia dos Búzios'}],
    entries:{praia:[1.9,7.6,'x'],colina:[19.8,10.8,'-x'],mapa:[2.4,7.6,'x']} };

  S.colina={ id:5, name:'Colina dos Ventos', biome:'colina', music:'colina', W:26, H:20, sky:1, wind:{high:[1,-.5],low:[1,-.4]},
    ops:[['blob',9.6,10,9.6,8.4,'m',.07],['blob',4,15.6,3.6,3,'m'],['blob',14,4.6,3.6,3,'m'],['blob',21.9,7.7,2.7,2.9,'r',.05],['blob',21.6,7.8,1.7,1.6,'g'],
      ['blob',2.4,10.6,2.2,2.4,'r'],['spray','f','m',.09],['blob',11,12,3,2,'f'],['line',[[15.4,7.3],[16.8,7.3]],1.4,'m'],['line',[[18,3],[18,13]],1.9,'.']],
    paths:[[[4.2,10.8],[7,10.4],[10.4,9.4],[13.4,8],[16.2,7.3]],[[7,10.4],[7.6,7.4],[8,5.9]],[[10.4,9.4],[11.6,13.6],[12.8,15.7,1]]],
    rails:[[[0.2,11],[3.8,11]]],
    props:[
      {t:'mouth',at:[0.2,9.4],w:2.6,d:3.2},{t:'platform',at:[2.2,11.6]},{t:'cabana',id:'cabana',at:[6.6,4],w:2.2,d:1.8},{t:'fence',pts:[[12.4,11.2],[12.4,14.6],[13.6,14.6]]},
      {t:'moinho',at:[4.4,16.2]},{t:'moinho',at:[15.4,13.8]},{t:'sock',at:[15.6,6.2]},{t:'sock',at:[20.4,5.6]},
      {t:'ropebridge',id:'pontecorda',at:[16.2,7.3],to:[19.8,7.3]},{t:'chimes',id:'sinos',at:[21.2,8.6]},{t:'spire',id:'pico',at:[22.6,6.4]},
      {t:'sign',at:[14.6,6.6],text:'Pico',arrow:1},{t:'rock',at:[5.6,12.8]},{t:'rock',at:[13.6,11.4]},{t:'rock',at:[9.8,4.6]},{t:'rock',at:[15.8,10]},
      ...TREE([[3.6,5.4,3],[11.6,3,3],[15.6,4.2,0],[2,14.2,3],[8.6,17.2,0],[15.4,11.6,3]],'pine'),{t:'bush',at:[6,8.2]},{t:'bush',at:[12.8,6.6]},{t:'flowers',at:[9.4,12.6]},{t:'flowers',at:[5.6,10.6]},{t:'flowers',at:[13.6,9.6]}],
    exits:[{at:[2.6,11],to:'tunel',entry:'colina',label:'Túnel da Velha Mina',ride:1}],
    entries:{tunel:[4.4,11.2,'x'],mapa:[5,11,'x'],pico:[20.6,8.4,'y']} };

  // ---------- what the renderer and the walker need from a place ----------
  // nets in the shape the ground painter expects (paths, rails, channels as polylines with lengths)
  function nets(sec){ const mk=(name,lines)=>{ const N={name,nodes:[],edges:[],props:[]}; for(const pts of (lines||[])){ const P=pts.map(p=>[p[0],p[1],0]), cum=[0]; for(let i=1;i<P.length;i++) cum.push(cum[i-1]+Math.hypot(P[i][0]-P[i-1][0],P[i][1]-P[i-1][1]));
        const a=N.nodes.length; N.nodes.push({x:P[0][0],y:P[0][1],z:0}); N.props.push({}); N.nodes.push({x:P[P.length-1][0],y:P[P.length-1][1],z:0}); N.props.push({}); N.edges.push({a,b:a+1,pts:P,cum,len:cum[cum.length-1],i:N.edges.length}); } return N; };
    return {nets:{pig:mk('pig',sec.paths),rail:mk('rail',sec.rails),water:mk('water',[]),river:mk('river',[])},flags:{}}; }
  function level(key){ const s=S[key]; if(s.L) return s; s.key=key; s.map=paint(s.W,s.H,s.ops||[],s.id*31+5,s.areas); s.L={id:s.id,W:s.W,H:s.H,frame:s.frame,map:s.map,biome:s.biome,wind:s.wind,head:s.space?120:90,cave:s.cave,sky:s.sky,space:s.space,dep:s.dep}; s.w=nets(s); return s; }
  return {S,paint,level,keys:Object.keys(S)};
})();
const SIM={posOn(e,s,o){ const c=e.cum, n=c.length; if(s<=0){ const p=e.pts[0]; o[0]=p[0]; o[1]=p[1]; o[2]=p[2]||0; return o; } if(s>=e.len){ const p=e.pts[n-1]; o[0]=p[0]; o[1]=p[1]; o[2]=p[2]||0; return o; }
  let i=1; while(i<n-1&&c[i]<s) i++; const t=(s-c[i-1])/(c[i]-c[i-1]||1), a=e.pts[i-1], b=e.pts[i]; o[0]=a[0]+(b[0]-a[0])*t; o[1]=a[1]+(b[1]-a[1])*t; o[2]=(a[2]||0)+((b[2]||0)-(a[2]||0))*t; return o; }};
