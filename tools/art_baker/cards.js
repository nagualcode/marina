// Pages of the story that only the Godot version has. Each one paints a sky and sets a little scene, like ART3's.
(()=>{
  const {sin,cos,PI,max,min}=Math, {shot,sky,mar,cat}=ART3, XF=(w,h)=>w/h*.5/.62;
  return {
    // up the wooden stairs to the attic, on a rainy afternoon: the light comes from the open hatch
    escada(c,w,h,t){ sky(c,w,h,'#6a5866','#c9a27a'); const X=XF(w,h); shot(c,w,h,p=>{
      p.pat(2).c('#c08a5a',.3).box(0,-1,-.3,X*2+2,.2,3.4,.01).pat(0); for(let k=-7;k<=7;k++) p.c('#9a6438',.3).cube(k*.42,-.885,-.04,.02,.02,2.9); p.pat(2).c('#b9824a',.4).box(0,.5,-.36,X*2+2,3.2,.32,.02).pat(0);
      // the window with the rain running down
      MINI.front(p,-X*.62,-.86,1.36).c('#8a5a3a',.5).cyl(0,0,-.05,.42,.42,.1,.03).c('#8fa9bf',.6,.35).cyl(0,0,.04,.35,.35,.04,.01).c('#8a5a3a',.5).box(0,0,.07,.035,.7,.04,.01).box(0,0,.07,.7,.035,.04,.01).pop(); for(let k=0;k<12;k++){ const u=(t*1.2+k*.27)%1; p.c('#e6f4ff',.6,.4).cap(-X*.62-.28+((k*.37)%1)*.58,-.78,1.66-u*.6,-X*.62-.3+((k*.37)%1)*.58,-.78,1.58-u*.6,.008); }
      // the open hatch, a lamp on its cord, a frame with a photo
      p.c('#fff0c8',.3,.85).box(X*.86,-.86,1.06,.62,.05,1.1,.02); p.pat(2).c('#8a5a3a',.5); for(const s of [-1,1]) p.box(X*.86+s*.34,-.84,1.0,.08,.12,1.2,.02); p.box(X*.86,-.84,2.14,.78,.12,.1,.02).pat(0); p.glow(X*.86,-.6,1.55,1.3,'#ffe2a0',.55);
      p.c('#5a4a3a',.5).cap(.1,-.3,2.6,.1,-.3,1.98,.014).c('#c9573f',.5).geo('dome',.1,-.3,1.86,.2,.2,.14).c('#fff0b8',.8,1).sph(.1,-.3,1.85,.075).glow(.1,-.25,1.82,.7,'#ffe2a0',.5);
      MINI.front(p,-.18,-.87,1.5).c('#8a5a3a',.5).box(0,0,-.02,.4,.48,.05,.02).c('#ffe9c8',.3).box(0,0,.03,.3,.38,.01,.002).c('#c9705a',.4).geo('heart',0,0,.04,.1,.1,.02).pop();
      // the steps, from the left up to the right
      p.push().at(-.12,.1,-.02).sc(.8); const n=9, sx=k=>-1.12+k*.33, sz=k=>.02+k*.135; for(let k=0;k<n;k++){ p.pat(2).c(k%2?'#c9925a':'#d39c62',.45).box(sx(k),-.12,sz(k)-.05,.36,1.2,.075,.022).c('#8a5a3a',.4).box(sx(k)-.13,-.12,-.05,.05,1.14,sz(k),.012).pat(0); }
      for(const y of [-.74,.5]) p.pat(2).c('#8a5a3a',.5).cap(sx(0)-.2,y,.0,sx(n-1)+.2,y,sz(n-1)+.02,.06).pat(0);
      for(const y of [-.74]){ p.c('#7a4a2c',.55).cap(sx(0)-.1,y,.72,sx(n-1)+.2,y,sz(n-1)+.76,.045); for(let k=0;k<n;k++) p.c('#a8703f',.45).cap(sx(k),y,sz(k),sx(k),y,sz(k)+.72,.022); p.c('#ffcb4a',.9).sph(sx(0)-.12,y,.76,.085); }
      const wk=t*TAU/1.3; mar(p,sx(4)+.02,.1,sz(4)+.03+Math.abs(sin(wk))*.02,-.62,{mode:'idle',mood:'happy'},t,.98); cat(p,sx(1)+.02,.16,sz(1)+.03,-.5,{mood:'happy'},t,.92); p.pop(); },{y:h*.87,env:{sunC:[.86,.70,.52],sky:[.44,.40,.42],lights:[[.9,.4,2.0,3.4,1.1,.8,.45]]}}); }};
})()
