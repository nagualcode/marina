// The drawing code of the page (html/fonte), gathered into one piece without the page: no buttons, no graphics card, no story.
// What is only for the browser is cut out here, by name; everything that draws stays exactly as it is, so that the page and the app
// go on being drawn by the same hand. Used by converter.mjs (which turns it into C++) and by prova.mjs (which runs it as it is, to compare).
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url'; import { createRequire } from 'node:module';
export const HERE = path.dirname(fileURLToPath(import.meta.url)), ROOT = path.join(HERE, '../../'), FONTE = ROOT + 'html/fonte/';
const need = createRequire(process.env.ACORN ? process.env.ACORN + '/' : HERE + '/');
export const acorn = need('acorn');
const read = f => fs.readFileSync(f, 'utf8'), parse = s => acorn.parse(s, { ecmaVersion: 2022 });

function cut(s, from, to, put = '') { const a = s.indexOf(from), b = to == null ? s.length : s.indexOf(to, a); if (a < 0 || b < 0) throw new Error('not found: ' + (a < 0 ? from : to)); return s.slice(0, a) + put + s.slice(b); }
function swap(s, a, b, n = 1) { const k = s.split(a).length - 1; if (k !== n) throw new Error(k + ' times: ' + a.slice(0, 90)); return s.split(a).join(b); }
const between = (s, from, to) => { const a = s.indexOf(from), b = s.indexOf(to, a); if (a < 0 || b < 0) throw new Error('not found: ' + from + ' … ' + to); return s.slice(a, b); };

// some declarations of a bigger file, by name (at the top, or inside the one function that wraps it all)
export function take(file, names) { const s = read(FONTE + file); let L = parse(s).body; if (L.length === 1 && L[0].type === 'ExpressionStatement' && L[0].expression.type === 'CallExpression') L = L[0].expression.callee.body.body; const out = [], left = new Set(names);
  for (const n of L) { if (n.type === 'FunctionDeclaration' && left.has(n.id.name)) { out.push(s.slice(n.start, n.end)); left.delete(n.id.name); }
    if (n.type === 'VariableDeclaration') for (const d of n.declarations) if (d.id.type === 'Identifier' && left.has(d.id.name)) { out.push(n.kind + ' ' + s.slice(d.start, d.end) + ';'); left.delete(d.id.name); }
    if (n.type === 'ExpressionStatement' && n.expression.type === 'AssignmentExpression') { const k = s.slice(n.expression.left.start, n.expression.left.end); if (left.has(k)) { out.push(s.slice(n.start, n.end)); left.delete(k); } } }
  if (left.size) throw new Error(file + ' has no ' + [...left].join(', ')); return out.join('\n'); }

// a module that keeps only some of its doors, and behind them only what they need
export function lean(file, mod, doors, extra = '') { const s = sets(read(FONTE + file)), top = parse(s).body.flatMap(n => n.type === 'VariableDeclaration' ? n.declarations : []).find(d => d.id.name === mod); if (!top) throw new Error(file + ': no ' + mod);
  const body = top.init.callee.body.body, has = new Map(), used = new Map(), keep = new Set(), names = n => n.type === 'Identifier' ? [n.name] : n.type === 'ArrayPattern' ? n.elements.flatMap(e => e ? names(e) : []) : n.type === 'ObjectPattern' ? n.properties.flatMap(p => names(p.value || p.argument)) : n.type === 'AssignmentPattern' ? names(n.left) : [];
  const ids = n => { const o = new Set(); (function go(m, k) { if (!m || typeof m !== 'object') return; if (Array.isArray(m)) { m.forEach(x => go(x)); return; } if (m.type === 'Identifier') { o.add(m.name); return; } if (m.type === 'MemberExpression') { go(m.object); if (m.computed) go(m.property); return; } if (m.type === 'Property') { if (m.computed) go(m.key); go(m.value); return; } for (const q in m) if (q !== 'type' && q !== 'start' && q !== 'end') go(m[q]); })(n); return o; };
  const unit = []; for (const n of body) { if (n.type === 'FunctionDeclaration') unit.push({ names: [n.id.name], txt: s.slice(n.start, n.end), uses: ids(n) }); else if (n.type === 'VariableDeclaration') for (const d of n.declarations) unit.push({ names: names(d.id), txt: n.kind + ' ' + s.slice(d.start, d.end) + ';', uses: ids(d) }); }
  for (const u of unit) for (const k of u.names) has.set(k, u); const todo = [...doors]; while (todo.length) { const u = has.get(todo.pop()); if (!u || keep.has(u)) continue; keep.add(u); todo.push(...u.uses); }
  for (const k of doors) if (!has.has(k)) throw new Error(file + ': ' + mod + ' has no ' + k); return `const ${mod}=(()=>{\n${unit.filter(u => keep.has(u)).map(u => u.txt).join('\n')}\n${extra}  return {${doors.join(',')}};\n})();`; }
// a game of memory is here only what it shows: how many things, where, their colours and the drawing (the sounds and the rules live in the app)
function sets(s) { const keep = new Set(['n', 'col', 'pos', 'draw', 'stage', 'kind', 'names']), out = []; (function go(m) { if (!m || typeof m !== 'object') return; if (Array.isArray(m)) { m.forEach(go); return; } if (m.type === 'CallExpression' && (m.callee.name === 'recall' || m.callee.property && m.callee.property.name === 'recall') && m.arguments[0] && m.arguments[0].type === 'ObjectExpression') { out.push([m.start, m.end, '{' + m.arguments[0].properties.filter(p => keep.has(p.key.name)).map(p => s.slice(p.start, p.end)).join(',') + '}']); return; } for (const k in m) if (k !== 'type' && k !== 'start' && k !== 'end') go(m[k]); })(parse(s)); for (const [a, b, t] of out.sort((x, y) => y[0] - x[0])) s = s.slice(0, a) + t + s.slice(b); return s; }

// the engine without the engine: colours and moulds. The pen itself is written in C++ (src/caneta.hpp); for the proof, the page's own is used
function r3(proof) { const s = read(FONTE + 'r3.js'), first = 'const PM=[-1,1];\n' + between(s, 'const S3=', '\nconst R3=');
  // (lists with a name hanging on them do not exist in C++: the versions of a mould go in one list, and whether only its outline counts beside it)
  const moulds = swap(between(s, '  // ---------- colours ----------', '  // ---------- the pen: draws shapes into a tray ----------'), 'q.flat=flat?1:0; VAR[id]=q;', proof ? 'q.flat=flat?1:0; VAR[id]=q;' : 'VAR[id]=[q,flat?1:0];').replace(/q\.reduce\(\(s,p\)=>s\+p\[(\d)\],0\)/g, 'soma(q,$1)').replace('  const sparse=', '  const soma=(q,e)=>{ let s=0; for(const p of q) s+=p[e]; return s; };\n  const sparse=');
  const pen = between(s, '  const T=new Float64Array(12)', '  // ---------- the sheet of labels');
  const photo = `${proof ? '' : 'const pen=__pen();'} const foto=[null], snap=(c,x,y,w,h,fn,o)=>{ foto[0]=o; fn(pen,q=>R3.glass(()=>q(pen))); return true; };`;
  const api = `return {foto,snap,MOB:false,col,lathe,puff,blob,weld,faces,GEO,KEY,VAR,LOW,mesh:(key,a,b,f)=>add(key,0,grid(a,b,f)),geoId:k=>KEY[k],raw:(key,P,N,I)=>add(key,0,{P,N,I}), vary:(key,L)=>vary(KEY[key],L.map(([px,R,k])=>[px,R,KEY[k]])), lower:(key,k)=>{ LOW[KEY[key]]=KEY[k]; },
    ball:(key,a,b)=>add(key,0,grid(a,b,(u,v)=>{ const f=u*TAU, l=(v-.5)*Math.PI, x=Math.cos(l)*Math.cos(f), y=Math.cos(l)*Math.sin(f), z=Math.sin(l); return [x,y,z,0,x,y,z]; })),
    mould:k=>{ const g=need(GEO[k]); return g; }${proof ? ',tape,glass,ghost,textW,pen,sec:()=>{}' : ''}};`;
  if (!proof) return first + `\nconst R3=(()=>{ const R2=Math.SQRT1_2, Z3=[0,0,0];\n${moulds}\n  __moldes(SPH,CAP,CYL,BOX,CUBE,TOR,VAR,KEY,GEO,CHA);\n  ${photo}\n  ${api}\n})();`;
  let p = pen;
  p = swap(p, 'function put(k,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,m10,m11,a,b,c,d){ const q=out.bin(k*3+skin)', 'function put(k,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,m10,m11,a,b,c,d){ TP.push(k,TG,m0,m1,m2,m3,m4,m5,m6,m7,m8,m9,m10,m11,Q[0],Q[1],Q[2],Q[3],a,b,c,d,Q[4],Q[5],pat,Q[6]); return; const q=out.bin(k*3+skin)');
  p = swap(p, 'spr(kind,x,y,z,w,h,c,a,o){ const q=out.sp', 'spr(kind,x,y,z,w,h,c,a,o){ { const k=c?col(c):Z3; TS.push(TP.length/26,T[0]*x+T[1]*y+T[2]*z+T[3],T[4]*x+T[5]*y+T[6]*z+T[7],T[8]*x+T[9]*y+T[10]*z+T[11],kind,w*Q[7],(h==null?w:h)*Q[7],o&&o.rot||0,o&&o.k||0,k[0],k[1],k[2],a==null?1:a); return pen; } const q=out.sp');
  p = swap(p, 'label(t,x,y,z,h,c,o){ const L=label(t,o)', "label(t,x,y,z,h,c,o){ { const q=col(c||'#5b3b44'); TL.push({n:TP.length/26,t:String(t),h,m:[T[0],T[1],T[2],T[0]*x+T[1]*y+T[2]*z+T[3],T[4],T[5],T[6],T[4]*x+T[5]*y+T[6]*z+T[7],T[8],T[9],T[10],T[8]*x+T[9]*y+T[10]*z+T[11]],c:[q[0],q[1],q[2]],em:o&&o.em||0,gl:o&&o.gl!=null?o.gl:.3,a:o&&o.a!=null?o.a:1,img:!!(o&&o.draw)}); return pen; } const L=label(t,o)");
  return first + `\nconst R3=(()=>{ const R2=Math.SQRT1_2, Z3=[0,0,0], FL=24; let out=null, TP=[], TS=[], TL=[], TG=0;\n${moulds}\n${p}
  function tape(fn,lk){ TP=[]; TS=[]; TL=[]; TG=0; LK=lk||1.3; pen.reset(); fn(pen); pen.reset(); return {p:TP,s:TS,l:TL}; }
  const glass=fn=>{ const g=TG; TG=1; fn(pen); TG=g; }, ghost=fn=>fn(pen), textW=(t,h)=>h*(globalThis.LETRAS&&LETRAS[t]||t.length*.55);
  ${photo}
  ${api}\n})();`; }

function land() { let s = read(FONTE + 'land3.js'); s = cut(s, '  function upload(){', '  R3.lathe(\'blade\'');
  s = cut(s, '  const KEPT=new Map(); function build(', '  function make(', '  function build(s,trails,props){ S=s; B=BIOME[s.biome]; make(s,trails,props); return F; }\n');
  // (the app sorts the ground in its own way, src/chao.cpp: of the page's neighbourhoods it only needs to know which sides nobody ever sees)
  s = cut(s, '    { const hid=[], a=quarters(V,I,0,nFull)', '\n', '    const hid=[], lados=quarters(V,I,nTop,I.length,1,hid), I9=I.slice(0,lados.end); nSide=I9.length; for(const k of hid) I9.push(k);'); s = swap(s, 'i:mkIdx(I,V.length/10)', 'i:mkIdx(I9,V.length/10)'); s = swap(s, '[...M.values()].sort', '[...M].map(q=>q[1]).sort'); s = swap(s, 'nFull=0, nTop=0,', 'nFull=0, nTop=0, nSide=0,');
  s = swap(s, 'return {build,shadow,scatter,get F(){ return F; }', 'return {build,scatter,get F(){ return F; },get U(){ return U; },get cnt(){ return {nFull,nTop,nSide,nW,nSea}; }'); return s; }
function items() { const s = read(FONTE + 'items3.js'); const a = s.indexOf('  const PIC=new Map();'), b = s.indexOf('\n', a); return swap(s.slice(0, a) + '  const pic=()=>null;' + s.slice(b), '  R3.onRestore.push(()=>PIC.clear());\n', ''); }

export const MODULES = ['core', 'r3', 'mould3', 'land3', 'items3', 'world', 'ch2world', 'ch3world', 'ch4world', 'ch5world', 'prop3', 'ch2props3', 'city3', 'monum3', 'ch3props3', 'bahia3', 'ch4props3', 'urb3', 'ch5props3', 'people3', 'fauna3', 'ch2people3', 'ch3people3', 'ch4people3', 'ch5people3', 'trecos', 'amb3'];
// the pages of chapter 3 live among its rides: only they are brought, with what they need
function cards3() { const t = take('ch3sky3.js', ['crew', 'XF', 'st3', 'window.CARDS3']).replace(/MINI3\.crew\(/g, 'crew('); return "const CARDS3=(()=>{ const sin=Math.sin, cos=Math.cos, PI=Math.PI, max=Math.max, min=Math.min, GOLD='#ffcb4a', {shot,sky,cloud,mar,cat}=ART3;\n" + t.replace('window.CARDS3=', 'const CARTAS=') + '\n  return CARTAS;\n})();'; }
const own = f => read(HERE + '/../' + f), sound = () => "const AUDIO={LUL:" + /const LUL=(\{[^}]*\})/.exec(read(FONTE + 'audio.js'))[1] + "};\n";
// lists with a name hanging on them do not exist in C++: what blocks the way while the light is red is said in the other way the page knows
function rua() { return swap(read(FONTE + 'ch5props3.js'), "const w=()=>!F().verde5; o.blocks=[Object.assign([p.z[0]-.6,b-.1,p.z[1]+.6,b+.5],{when:w}),Object.assign([p.z[0]-.6,d-.5,p.z[1]+.6,d+.1],{when:w})];", "o.blocks=[]; o.dynBlocks=()=>F().verde5?[]:[[p.z[0]-.6,b-.1,p.z[1]+.6,b+.5],[p.z[0]-.6,d-.5,p.z[1]+.6,d+.1]];"); }
// what goes in the bag in chapters 4 and 5 is drawn next to their stories: only the drawings are brought
const sacola = (f, name) => `const ${name}=(()=>{\n${between(read(FONTE + f), '  const D={}', '  return {WHO')}  return D;\n})();`;
export function pack(proof) { return MODULES.map(m => ({ name: m, src: m === 'r3' ? r3(proof) : m === 'land3' ? land() : m === 'items3' ? items() : m === 'ch5props3' ? rua() : read(FONTE + m + '.js') })).concat([
  { name: 'minis3', src: sound() + lean('minis3.js', 'MINI', ['chimes', 'front', 'sign', 'CH', 'CHC', 'SYM', 'SEQ', 'cartDraw', 'chimesPlay', 'musicbox', 'cook', 'frogs', 'boxSet']) + '\nconst BOX3=(p,g,st)=>MINI.boxSet(p,g,st);' },
  { name: 'ch2minis3', src: lean('ch2minis3.js', 'MINI2', ['dance']) }, { name: 'ch3minis3', src: lean('ch3minis3.js', 'MINI3', ['OB', 'dial', 'PD', 'fig', 'EN', 'bells']) },
  { name: 'art3d', src: read(FONTE + 'art3d.js') }, { name: 'cartas3', src: cards3() }, { name: 'cartas4', src: 'const CARTAS4=' + read(FONTE + 'cartas4.js').replace(/^(\/\/.*\n)+/, '').trim().replace(/;?$/, ';') }, { name: 'cartas5', src: 'const CARTAS5=' + read(FONTE + 'cartas5.js').replace(/^(\/\/.*\n)+/, '').trim().replace(/;?$/, ';') }, { name: 'jogos', src: 'const JOGOS=' + read(FONTE + 'desafios.js').replace(/^(\/\/.*\n)+/, '').trim().replace(/;?$/, ';') },
  { name: 'sacola4', src: sacola('ch4story.js', 'SACOLA4') }, { name: 'sacola5', src: sacola('ch5story.js', 'SACOLA5') },
  { name: 'maquetes', src: "const MAQUETES=(()=>{\n" + between(read(FONTE + 'ui.js'), '  const SET={ vila(p)', '\n  // ---------- per frame') + '\n  return Object.assign(SET,ALIEN.SET,ALIEN3.SET);\n})();' },
  { name: 'mundo', src: mundo() }, { name: 'cenas', src: own('cenas.js') }]).concat(process.env.PROVA ? [{ name: 'provacenas', src: own('conversor/prova.js') }] : []); }
function mundo() { return own('mundo.js').replace('/*GAME*/', take('game.js', ['LUX', 'trailFor', 'ent', 'G.wind'])); }
