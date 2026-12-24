// Turns the songbook (partituras/*.js) into lists of timed notes: node exportar.mjs pasta [música música ...]
// Each file: {title, dur, bpm, meter, key, minor, tone, air, pump, gain, events: [[t, instrument, note, length, strength], ...]}
import fs from 'node:fs'; import path from 'node:path'; import vm from 'node:vm'; import { fileURLToPath } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url)), [out, ...only] = process.argv.slice(2);
const files = fs.readdirSync(here + '/partituras').filter(f => f.endsWith('.js')).sort((a, b) => b.localeCompare(a));
const src = files.map(f => fs.readFileSync(path.join(here, 'partituras', f), 'utf8')).join('\n') + '\nglobalThis.__book = SONGBOOK;';
const box = vm.createContext({ console, window: { __chk: 1 } }); vm.runInContext(src, box);
fs.mkdirSync(out, { recursive: true });
for (const id of box.__book.ids) {
  if (only.length && !only.includes(id)) continue;
  const s = box.__book.build(id), r = x => Math.round(x * 1e4) / 1e4;
  fs.writeFileSync(path.join(out, id + '.json'), JSON.stringify({ id, title: s.title, dur: r(s.dur), bpm: r(60 / s.spb), meter: s.meter, key: s.key, minor: s.minor, tone: s.tone, air: s.air, pump: s.pump, gain: s.gain,
    events: s.events.map(e => [r(e.t), e.ins, e.n, r(e.d), r(e.v)]) }));
  console.log(id.padEnd(12), (s.title || '').padEnd(28), s.dur.toFixed(1) + ' s', s.events.length + ' notes', [...new Set(s.events.map(e => e.ins))].join(' '));
}
