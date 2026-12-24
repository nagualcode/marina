// ===== Marina — the four languages. The game is written in Portuguese; whatever reaches the screen passes through T() =====
const I18N=(()=>{
  const LANGS={pt:'Português',en:'English',fr:'Français',ja:'日本語'}, COL={en:0,fr:1,ja:2}, after=[];
  // the book of translations sleeps in the page as plain text and is only opened when it is needed
  let D=null, lang='pt'; const book=()=>{ if(!D){ const e=document.getElementById('dict'); try{ D=JSON.parse(e.textContent); }catch(x){ D={}; } } return D; };
  // T('{n} de {m}',{n:1,m:4}); a mood in front, as in "(happy) ...", stays where it is
  function T(s,v){ if(typeof s!=='string') return s; let out=s; if(lang!=='pt'){ const md=/^\((\w+)\) /.exec(s), k=md?s.slice(md[0].length):s, e=book()[k]; if(e) out=(md?md[0]:'')+e[COL[lang]]; else if(window.__miss) window.__miss(k,lang); }
    if(v) out=out.replace(/\{(\w+)\}/g,(m,k)=>k in v?v[k]:m); return out; }
  // the language chosen before, or the first one of the browser that the game speaks, or English
  function pick(){ let l=null; try{ l=localStorage.getItem('marina.lang'); }catch(x){} if(LANGS[l]) return l; const nav=navigator.languages&&navigator.languages.length?navigator.languages:[navigator.language||'']; return nav.map(x=>String(x).slice(0,2).toLowerCase()).find(x=>LANGS[x])||'en'; }
  function mark(){ const h=document.documentElement; h.lang=lang==='pt'?'pt-BR':lang; document.title=T('Marina Está de Férias'); document.querySelectorAll('[data-aria]').forEach(e=>e.setAttribute('aria-label',T(e.dataset.aria))); document.querySelectorAll('[data-lang]').forEach(b=>b.setAttribute('aria-pressed',b.dataset.lang===lang)); }
  const NOSTART=/[、。，．！？!?…‥・：；:;）)」』】〉》ー～ぁぃぅぇぉっゃゅょゎァィゥェォッャュョヮヵヶ々〜%]/, NOEND=/[（(「『【〈《]/, LATIN=/[0-9A-Za-zÀ-ÿ'’\-]/;
  // Japanese has no spaces: the browser says where the words are, and little endings stay with the word before them
  let SG; const STOP=/[、。，．！？!?…‥・：:；;）)」』】〉》〜]/;
  function pieces(s){ if(!/[\u3040-\u30ff\u4e00-\u9fff]/.test(s)) return s.split(' ').map((w,i)=>[w,i>0]); if(SG===undefined) try{ SG=new Intl.Segmenter('ja',{granularity:'word'}); }catch(e){ SG=null; } const out=[]; s.split(/[ \u3000]/).forEach((w,i)=>{ let cur='', sp=i>0; const put=()=>{ if(cur) out.push([cur,sp]); sp=false; cur=''; }; for(const g of SG?[...SG.segment(w)].map(q=>q.segment):w){ const last=cur[cur.length-1]; if(cur&&!(NOSTART.test(g[0])||NOEND.test(last)||LATIN.test(g[0])&&LATIN.test(last)||SG&&/^[\u3040-\u309f]/.test(g)&&!STOP.test(last)&&cur.length<8)) put(); cur+=g; } put(); }); return out; }
  // cuts a text into lines no wider than max, of about the same length
  function wrap(c,text,max){ const W=pieces(String(text)), fill=m=>{ const out=[]; let cur=''; for(const [w,sp] of W){ const s=cur?cur+(sp?' ':'')+w:w; if(cur&&c.measureText(s).width>m){ out.push(cur); cur=w; } else cur=s; } if(cur) out.push(cur); return out; };
    let L=fill(max); if(L.length>1){ let lo=max*.5, hi=max; for(let k=0;k<6;k++){ const mid=(lo+hi)/2, q=fill(mid); if(q.length<=L.length&&Math.max(...q.map(x=>c.measureText(x).width))<=max) hi=mid; else lo=mid; } L=fill(hi); } return L; }
  // pictures cannot wait for a font by themselves: ask for the letters before painting signs with them
  function fonts(){ try{ return document.fonts.load('800 24px "M PLUS Rounded 1c"',lang==='ja'?'マリーナのなつやすみ日本語':'Marina').catch(()=>0); }catch(x){ return Promise.resolve(); } }
  function set(l,quiet){ if(!LANGS[l]) return Promise.resolve(); lang=l; if(!quiet) try{ localStorage.setItem('marina.lang',l); }catch(x){} mark(); return fonts().then(()=>{ for(const f of after) f(l); }); }
  const sel=()=>`<div class="langs" role="group" aria-label="Language">${Object.keys(LANGS).map(k=>`<button type="button" data-lang="${k}" lang="${k}" aria-pressed="${k===lang}">${LANGS[k]}</button>`).join('')}</div>`;
  document.addEventListener('click',e=>{ const b=e.target.closest&&e.target.closest('[data-lang]'); if(b&&b.dataset.lang!==lang) set(b.dataset.lang); },true);
  lang=pick(); return {T,set,sel,mark,fonts,after,wrap,get lang(){ return lang; }};
})(), T_=I18N.T;
