#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Maakt stem.bin (0,5 MB) uit silero_vad.onnx.gz (1,9 MB): alleen de gewichten voor 16 kHz, als halve floats.  Gebruikt door haal-modellen.sh.
//   node maak-stem.mjs modellen/silero_vad.onnx.gz modellen/stem.bin
import fs from 'node:fs'; import zlib from 'node:zlib';
import { DELEN, GETALLEN } from './stem.js';

const [van, naar] = process.argv.slice(2), ruw = fs.readFileSync(van), b = van.endsWith('.gz') ? zlib.gunzipSync(ruw) : ruw;

// Net genoeg van het onnx-formaat (protobuf) om de gewichten te vinden: model 7 = graaf; graaf 1 = knoop, 5 = gewicht; knoop 5 = eigenschap; eigenschap 5 = gewicht,
// 6 = graaf. Een gewicht heeft een naam (8), of heet naar de uitkomst (2) van zijn knoop.
const gewicht = new Map();
function* velden(p, tot) {
  const getal = () => { let v = 0, s = 1, c; do { c = b[p++]; v += (c & 127) * s; s *= 128; } while (c & 128); return v; };
  while (p < tot) {
    const k = getal(), soort = k & 7;
    let v;
    if (soort === 0) v = getal(); else if (soort === 2) { const n = getal(); v = [p, p + n]; p += n; } else { v = [p, p + (soort === 1 ? 8 : 4)]; p = v[1]; }
    yield [Math.floor(k / 8), v];
  }
}
const tekst = ([p, q]) => b.toString('utf8', p, q);
function tensor([p, q], anders) {
  let naam = anders, type = 0, data = null;
  for (const [n, v] of velden(p, q)) { if (n === 2) type = v; else if (n === 8) naam = tekst(v) || anders; else if (n === 9) data = v; }
  if (type === 1 && data && naam) gewicht.set(naam, new Float32Array(b.buffer.slice(b.byteOffset + data[0], b.byteOffset + data[1])));
}
function graaf([p, q]) { for (const [n, v] of velden(p, q)) { if (n === 5) tensor(v); else if (n === 1) knoop(v); } }
function knoop([p, q]) {
  let naam = '';
  for (const [n, v] of velden(p, q)) {
    if (n === 2 && !naam) naam = tekst(v);
    if (n === 5) for (const [m, w] of velden(...v)) { if (m === 5) tensor(w, naam); else if (m === 6) graaf(w); }
  }
}
for (const [n, v] of velden(0, b.length)) if (n === 7) graaf(v);

/** Naar de dichtstbijzijnde halve float. */
function half(x) {
  const s = x < 0 || Object.is(x, -0) ? 32768 : 0, a = Math.abs(x);
  if (!(a < 65520)) throw new Error('een gewicht past niet in een halve float');
  let e = a < 2 ** -14 ? -14 : Math.floor(Math.log2(a)), m = Math.round(a / 2 ** (e - 10));
  if (m === 2048) { m = 1024; e++; }
  return s | (m >= 1024 ? (e + 15) << 10 | m - 1024 : m);
}
const uit = new Uint16Array(GETALLEN);
let o = 0;
for (const [naam, n] of DELEN) {
  const w = gewicht.get('16k/' + naam);
  if (w?.length !== n) throw new Error(`${naam}: ${w ? w.length : 'geen'} in plaats van ${n} getallen (Silero VAD v6 verwacht)`);
  for (const x of w) uit[o++] = half(x);
}
fs.writeFileSync(naar, Buffer.from(uit.buffer));
