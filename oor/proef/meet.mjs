#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Meet het oor op een lijst opnames: hele beurten, met dezelfde code als in het spel.
//   node oor/proef/meet.mjs lijst.tsv                    per kaartje: hoe vaak goed, stem of stil; en hoe vaak iets anders toch goed is
//   node oor/proef/meet.mjs lijst.tsv --kies naam_baa    zoekt wat er `naast` dat kaartje moet staan, bij de `zo` en de `grens` die het heeft (kaart.js)
// lijst.tsv: een opname per regel, met een tab ertussen: het bestand (.wav of .f32, 16 kHz, mono), en wat er gezegd wordt (naam_baa), of - als het geen kaartje is.
// Opnames van kinderen blijven op je eigen computer: zet ze niet in git, en hun namen ook niet in de lijst.   DRADEN=4 zegt hoeveel er tegelijk rekent.
import fs from 'node:fs'; import os from 'node:os'; import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads';
import { beurt, geluid, herkenner, kaartjes, plak, stem, stilte } from './kern.mjs'; import { past, woordenVan } from '../kaart.js';

/** Zoveel woorden komen er hoogstens naast een kaartje: elk woord kost rekentijd. Zoveel erger is een goede roep missen dan iets anders goed vinden. En van zoveel
 *  opnames van iets anders kijken we of ze toch goed zijn, per kaartje. */
const HOOGSTENS = 5, ZWAAR = 12, ANDERS = 100;

if (!isMainThread) {
  const { rij, kies } = workerData, k = kaartjes(), hoor = await herkenner(), st = stem();
  // Kiezen: dan is niets ooit goed, en gaan bij elke vraag alle woorden mee die ernaast zouden kunnen staan.
  const doof = structuredClone(k), alle = woordenVan(k, Object.keys(k.kaart));
  if (kies) { doof.kaart[kies].grens = 1e9; doof.kaart[kies].naast = {}; }
  for (const { pad, id, vraag } of rij) {
    const u = beurt({ kaarten: kies ? doof : k, stem: st, hoor: kies ? (pcm) => hoor(pcm, alle) : hoor }, plak(stilte(0.6), geluid(pad), stilte(7)), { verwacht: [vraag] });
    parentPort.postMessage({ id, vraag, soort: u.soort, ...(kies && { uit: u.vragen.map((v) => v.uit) }) });
  }
} else {
  const [lijst, , kies] = process.argv.slice(2), k = kaartjes(), rij = fs.readFileSync(lijst, 'utf8').split('\n').filter(Boolean).map((r) => { const [pad, id = '-'] = r.split('\t'); return { pad, id }; });
  const draai = async (r) => { const n = Math.min(r.length, +(process.env.DRADEN ?? Math.max(1, os.availableParallelism() >> 1))); return (await Promise.all(Array.from({ length: n }, (_, i) => new Promise((ok, mis) => { const l = [], w = new Worker(new URL(import.meta.url), { workerData: { rij: r.filter((_, j) => j % n === i), kies } }); w.on('message', (m) => l.push(m)); w.on('error', mis); w.on('exit', () => ok(l)); })))).flat(); };
  const pct = (l, f) => (l.length ? `${(100 * l.filter(f).length / l.length).toFixed(1)} %` : '-').padStart(7), goed = (u) => u.soort === 'goed';
  if (!kies) {
    const ids = [...new Set(rij.map((r) => r.id))].filter((id) => k.kaart[id]), zelf = await draai(rij.filter((r) => k.kaart[r.id]).map((r) => ({ ...r, vraag: r.id })));
    const anders = await draai(ids.flatMap((id) => { const a = rij.filter((r) => r.id !== id), stap = Math.max(1, a.length / ANDERS); return Array.from({ length: Math.min(ANDERS, a.length) }, (_, i) => ({ ...a[Math.floor(i * stap)], vraag: id })); }));
    for (const id of ids) { const z = zelf.filter((u) => u.id === id), a = anders.filter((u) => u.vraag === id); console.log(`${id.padEnd(16)} ${String(z.length).padStart(5)} keer gezegd: goed ${pct(z, goed)}  stem ${pct(z, (u) => u.soort === 'stem')}  stil ${pct(z, (u) => u.soort === 'stil')}   iets anders gezegd (${a.length}): toch goed ${pct(a, goed)}`); }
  } else {
    const uit = await draai(rij.map((r) => ({ ...r, vraag: kies }))), nu = k.kaart[kies], proef = structuredClone(k), kaart = proef.kaart[kies];
    const hoogst = (u) => Math.max(-99, ...u.uit.map((x) => past(proef, [kies], x)[0])), zelf = uit.filter((u) => u.id === kies), ander = uit.filter((u) => u.id !== kies);
    // Een zachte rand: wie net boven de lat zit telt half, anders ligt de lat precies langs de laatste goede van deze lijst.
    const boven = (l) => l.reduce((s, u) => s + 1 / (1 + Math.exp(-1.7 * hoogst(u))), 0) / Math.max(1, l.length), prijs = () => boven(ander) + ZWAAR * (1 - boven(zelf));
    const zeg = (naam) => console.log(`${naam.padEnd(8)} goed ${pct(zelf, (u) => hoogst(u) >= 0)}  iets anders ${pct(ander, (u) => hoogst(u) >= 0)}   "naast": ${JSON.stringify(kaart.naast)}`);
    zeg('nu'); kaart.naast = {}; zeg('zonder');
    for (let best = prijs(); Object.keys(kaart.naast).length < HOOGSTENS;) {
      let top = null; const vorig = kaart.naast;
      for (const w of woordenVan(k, Object.keys(k.kaart))) if (!nu.zo.includes(w) && !(w in vorig)) for (let meer = -6; meer <= 12; meer += 0.5) { kaart.naast = { ...vorig, [w]: meer }; const p = prijs(); if (!top || p < top.p) top = { p, naast: kaart.naast }; }
      if (top.p > best - 0.002) { kaart.naast = vorig; break; }
      best = top.p; kaart.naast = top.naast; zeg(`met ${Object.keys(kaart.naast).length}`);
    }
  }
}
