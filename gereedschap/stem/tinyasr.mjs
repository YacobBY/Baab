#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Laat opnames terug verstaan door tinyasr, het oor van het spel (zie oor/):   node tinyasr.mjs nl|ar
// Leest van stdin per regel JSON: {"pad": "klank.f32" (16 kHz mono float32), "kaartjes": ["...", ...] of null}; schrijft per regel de verstane tekst, als JSON.
import fs from 'node:fs'; import zlib from 'node:zlib'; import readline from 'node:readline';
const L = process.env.STEM_WERK + '/tinyasr/', T = process.argv[2] ?? 'nl';
const x = new WebAssembly.Instance(new WebAssembly.Module(fs.readFileSync(L + 'tinyasr-relaxed.wasm')), { env: { now: () => performance.now() / 1000 } }).exports;
const mem = () => new Uint8Array(x.memory.buffer);
const str = (p) => { if (!p) return null; const m = mem(); let e = p; while (m[e]) e++; return new TextDecoder().decode(m.slice(p, e)); };
const put = (b) => { const p = x.tinyasr_alloc(b.length); mem().set(b, p); return [p, b.length]; };
const model = put(zlib.gunzipSync(fs.readFileSync(L + { nl: 'nl-sv-no-da-is-af.tzf.gz', ar: 'ar.tzf.gz' }[T]))), vad = put(zlib.gunzipSync(fs.readFileSync(L + 'silero_vad.onnx.gz')));
const err = x.tinyasr_alloc(256), M = x.tinyasr_load(model[0], model[1], vad[0], vad[1], err, 256);
if (!M) throw new Error(str(err));
const taal = put(new TextEncoder().encode(T + '\0'));
function versta(pad, kaartjes) {
  const b = fs.readFileSync(pad), a = new Float32Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.length)), stil = new Float32Array(a.length + 24000); stil.set(a, 8000);
  const S = x.tinyasr_session_new(M, taal[0], taal[0], x.tinyasr_clock(), 1, 0), vast = []; let open = [];
  if (kaartjes) { const c = put(new TextEncoder().encode(kaartjes.join('\n') + '\0')); x.tinyasr_session_set_expected(S, c[0], 0); }
  const op = (ev) => { for (const g of ev) { if (g.type === 'commit') { vast.push(...g.words); open = []; } else if (g.type === 'replace') { vast.splice(0, vast.length, ...g.words); open = []; } else if (g.type === 'partial') open = [...(g.open || []), ...(g.tail || [])]; } };
  for (let i = 0; i < stil.length; i += 1600) {
    const s = stil.subarray(i, i + 1600), p = x.tinyasr_alloc(s.length * 4);
    new Float32Array(x.memory.buffer, p, s.length).set(s);
    op(JSON.parse(str(x.tinyasr_session_push(S, p, s.length)))); x.tinyasr_dealloc(p, s.length * 4);
  }
  op(JSON.parse(str(x.tinyasr_session_finish(S)))); x.tinyasr_session_free(S);
  return [...vast, ...open].map((w) => w.text ?? w.word ?? w.w ?? w).join(' ');
}
for await (const r of readline.createInterface({ input: process.stdin })) if (r.trim()) { const q = JSON.parse(r); process.stdout.write(JSON.stringify(versta(q.pad, q.kaartjes)) + '\n'); }
