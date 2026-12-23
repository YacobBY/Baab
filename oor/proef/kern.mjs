// SPDX-License-Identifier: GPL-3.0-or-later
// Het oor in node, zonder browser: dezelfde rekenkern, stemdetectie en regels, met een opname als microfoon.  Voor los.mjs en meet.mjs.
import fs from 'node:fs'; import zlib from 'node:zlib'; import { fileURLToPath } from 'node:url';
import { Herkenner } from '../herkenner.js'; import { Luister, BLOK, HZ, BLOK_S } from '../luister.js'; import { Stem } from '../stem.js';

export const OOR = fileURLToPath(new URL('../', import.meta.url));
const lees = (naam) => { const b = fs.readFileSync(OOR + naam); return b.buffer.slice(b.byteOffset, b.byteOffset + b.length); };
export const kaartjes = () => JSON.parse(fs.readFileSync(OOR + 'kaartjes.json', 'utf8'));
export const stem = () => new Stem(lees('modellen/stem.bin'));

/** De herkenner, met de rekenkern en het model van de browser. Meet er de tijd bij: hoor(pcm, woorden) -> { leeg, past, ms }. */
export async function herkenner(kern = 'tinyasr-relaxed') {
  const h = await Herkenner.maak(lees(`lib/${kern}.wasm`), zlib.gunzipSync(fs.readFileSync(OOR + 'modellen/ar.tzf.gz')));
  return (...a) => { const t = performance.now(), uit = h.hoor(...a); return { ...uit, ms: performance.now() - t }; };
}

/** 16 kHz: .f32 (ruwe getallen) of .wav (16 bits, mono, 16 kHz). */
export function geluid(pad) {
  const b = fs.readFileSync(pad);
  if (pad.endsWith('.f32')) return new Float32Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.length));
  const i0 = b.indexOf('data') + 8;
  return new Float32Array((b.length - i0) >> 1).map((_, k) => b.readInt16LE(i0 + 2 * k) / 32768);
}
/** Zacht kamergeruis: een echte microfoon geeft nooit precies nul. */
export const stilte = (s, sterkte = 0.0006) => { let z = 1; return new Float32Array(Math.round(s * HZ)).map(() => { z = (z * 1103515245 + 12345) % 2147483648; return (z / 1073741824 - 1) * sterkte; }); };
export function plak(...stukken) {
  const uit = new Float32Array(stukken.reduce((n, s) => n + s.length, 0));
  let o = 0;
  for (const s of stukken) { uit.set(s, o); o += s.length; }
  return uit;
}

/** Een klank die iemand lang aanhoudt: `keer` zo lang, en even hoog. Stukjes van 40 ms, half over elkaar, elk op de plek waar de golf aansluit. */
export function rek(x, keer) {
  const n = 640, half = n / 2, eind = x.length - n, uit = new Float32Array(Math.round(x.length * keer) + n), bol = Float32Array.from({ length: n }, (_, i) => 0.5 - 0.5 * Math.cos(2 * Math.PI * i / n));
  for (let t = 0, vorig = 0; t + n < uit.length; t += half) {
    const daar = Math.min(eind, Math.round(t / keer));
    let b = daar, top = -Infinity;
    for (let q = Math.max(0, daar - 160); t && q <= Math.min(eind, daar + 160); q++) {
      let s = 0;
      for (let i = 0; i < n; i += 4) s += x[q + i] * (x[vorig + half + i] ?? 0);
      if (s > top) { top = s; b = q; }
    }
    for (let i = 0; i < n; i++) uit[t + i] += x[b + i] * bol[i];
    vorig = b;
  }
  return uit;
}

/**
 * Een beurt met `pcm` als wat de microfoon hoort. Geeft { soort, wie, na, tijd, vragen: [{ duur, ms, uit }] }.
 * traag: de herkenner doet er zoveel keer zo lang over als hier; reken: of gewoon zoveel s. bij: { s: (l) => ... } doet iets na zoveel s geluid.
 */
export function beurt({ kaarten, stem: st, hoor }, pcm, { verwacht, seconden = 6, traag = 1, reken = null, model = true, bij = {} }) {
  const l = new Luister(kaarten), vragen = [], bijna = Object.entries(bij).map(([s, doe]) => [+s, doe]).sort((a, b) => a[0] - b[0]);
  l.begin({ nr: 1, verwacht, seconden });
  l.model = model;
  st?.wis();
  let antwoord = null;                           // { nr, uit, op }: komt pas als het rekenen klaar zou zijn
  for (let i = 0; i + BLOK <= pcm.length; i += BLOK) {
    const nu = l.n * BLOK_S;
    while (bijna.length && nu >= bijna[0][0]) bijna.shift()[1](l);
    if (antwoord && nu >= antwoord.op) { const a = antwoord; antwoord = null; l.antwoord(a.nr, a.uit); }
    const blok = pcm.slice(i, i + BLOK);
    if (!l.uitslag) l.blok(blok, st ? st.kans(blok) : null);
    if (l.vraag) {
      const v = l.vraag, uit = hoor(v.pcm, v.woorden);
      l.vraag = null; vragen.push({ duur: v.pcm.length / HZ, ms: uit.ms, uit });
      antwoord = { nr: v.nr, uit, op: l.n * BLOK_S + (reken ?? traag * uit.ms / 1000) };
    }
    if (l.uitslag) return { ...l.uitslag, tijd: l.n * BLOK_S, vragen };
  }
  return { soort: 'geluid op', wie: '', na: 0, tijd: l.n * BLOK_S, vragen };
}
