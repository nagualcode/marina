// Plays a song of the page without a page: node tocar.mjs song from seconds out.f32 ['{"cal":[1,1],"flat":1}']
// (32 kHz, two channels, 32-bit numbers one after the other; the workshop is the one in html/fonte/audio.js)
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const H = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../'), [id, from, secs, out, opt] = process.argv.slice(2), read = f => fs.readFileSync(H + f, 'utf8');
const scores = ['capitulos_1_e_2', 'capitulo_3', 'capitulo_4', 'capitulo_5'].map(f => read('tools/musica/partituras/' + f + '.js')).join('\n'), page = read('html/fonte/audio.js');
const T = JSON.parse(read('html/fonte/banda.json')); T.cal = fs.existsSync(H + 'html/fonte/volume.json') ? JSON.parse(read('html/fonte/volume.json')) : {};
const [BOOK, SHOP] = new Function('window', scores + '\n' + page.slice(page.indexOf('const OFICINA='), page.indexOf('const AUDIO=')) + '\nreturn [SONGBOOK,OFICINA];')({});
if (id === '?') { console.log(JSON.stringify(Object.fromEntries(BOOK.ids.map(i => [i, BOOK.build(i).dur])))); process.exit(); }
const O = opt ? JSON.parse(opt) : {}; if (O.fx != null) T.fx = O.fx;
const o = BOOK.build(id), names = [], ev = new Float64Array(o.events.length * 5);
o.events.sort((a, b) => a.t - b.t).forEach((e, i) => { let k = names.indexOf(e.ins); if (k < 0) k = names.push(e.ins) - 1; ev.set([e.t, k, e.n || 0, e.d || 0, e.v || 0], i * 5); });
const w = SHOP(T, new Uint8Array(fs.readFileSync(H + 'html/fonte/banda.bin'))), t0 = performance.now(), n = Math.ceil(+secs * 2), R = new Float32Array(n * 32000);
w(['song', Object.assign({ id, names, ev, dur: o.dur, spb: o.spb, tone: o.tone, pump: o.pump ? 1 : 0, from: +from, bare: 1 }, O)]);
for (let k = 0; k < n; k++) { const [L, M] = w(['piece', id]); for (let i = 0; i < 16000; i++) { R[2 * (k * 16000 + i)] = L[i]; R[2 * (k * 16000 + i) + 1] = M[i]; } }
fs.writeFileSync(out, Buffer.from(R.buffer)); console.log(id, ((performance.now() - t0) / 10 / +secs).toFixed(1) + '% of one processor');
