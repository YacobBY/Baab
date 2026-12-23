#!/usr/bin/env node
// Proef: wat verstaat het Arabische oor (tinyasr, onze bouw) van losse letters en korte woorden?
// invoer: json-regels {pad (16k f32), zinnen?: [..]}; uitvoer: json-regels {vrij, met}
import fs from 'node:fs'; import zlib from 'node:zlib'; import readline from 'node:readline';
const B = (process.env.LEESSPEL ?? '../leesspel').replace(/\/*$/, '/');   // waar Leesspel staat
const x = new WebAssembly.Instance(new WebAssembly.Module(fs.readFileSync(B + 'oor/lib/tinyasr-relaxed.wasm')), { env: { now: () => performance.now() / 1000 } }).exports;
const mem = () => new Uint8Array(x.memory.buffer);
const str = (p) => { if (!p) return null; const m = mem(); let e = p; while (m[e]) e++; return new TextDecoder().decode(m.slice(p, e)); };
const put = (b) => { const p = x.tinyasr_alloc(b.length); mem().set(b, p); return [p, b.length]; };
const model = put(zlib.gunzipSync(fs.readFileSync(process.env.OOR_MODEL ?? 'ar.tzf.gz'))), vad = put(zlib.gunzipSync(fs.readFileSync(B + 'oor/modellen/silero_vad.onnx.gz')));
const err = x.tinyasr_alloc(256), M = x.tinyasr_load(model[0], model[1], vad[0], vad[1], err, 256);
if (!M) throw new Error(str(err));
const taal = put(new TextEncoder().encode('ar\0'));
function versta(a, zinnen) {
  const stil = new Float32Array(a.length + 24000); stil.set(a, 8000);
  const S = x.tinyasr_session_new(M, taal[0], taal[0], x.tinyasr_clock(), 2, 0), vast = []; let open = [];
  if (zinnen) { const c = put(new TextEncoder().encode(zinnen.join('\n') + '\0')); x.tinyasr_session_set_expected(S, c[0], 0); }
  const op = (ev) => { for (const g of ev) { if (g.type === 'commit') { vast.push(...g.words); open = []; } else if (g.type === 'replace') { vast.splice(0, vast.length, ...g.words); open = []; } else if (g.type === 'partial') open = [...(g.open || []), ...(g.tail || [])]; } };
  for (let i = 0; i < stil.length; i += 640) { const s = stil.subarray(i, i + 640), p = x.tinyasr_alloc(s.length * 4); new Float32Array(x.memory.buffer, p, s.length).set(s); op(JSON.parse(str(x.tinyasr_session_push(S, p, s.length)))); x.tinyasr_dealloc(p, s.length * 4); }
  op(JSON.parse(str(x.tinyasr_session_finish(S)))); x.tinyasr_session_free(S);
  return [...vast, ...open].map((w) => w.text ?? w.word ?? w.w ?? w).join(' ');
}
for await (const r of readline.createInterface({ input: process.stdin })) if (r.trim()) {
  const q = JSON.parse(r), b = fs.readFileSync(q.pad), a = new Float32Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.length));
  if (process.env.HARD) { let m = 0; for (let i = 0; i + 1600 <= a.length; i += 1600) { let s = 0; for (let j = i; j < i + 1600; j++) s += a[j] * a[j]; m = Math.max(m, Math.sqrt(s / 1600)); } const g = Math.min(20, 0.12 / Math.max(m, 1e-5)); for (let i = 0; i < a.length; i++) a[i] = Math.max(-1, Math.min(1, a[i] * g)); }
  process.stdout.write(JSON.stringify({ vrij: versta(a), met: q.zinnen ? versta(a, q.zinnen) : null }) + '\n');
}
