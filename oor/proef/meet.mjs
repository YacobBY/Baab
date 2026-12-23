#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Meet het oor op een lijst opnames: hele beurten, met dezelfde code als in het spel. Zo zijn de grenzen in kaartjes.json bepaald.
//   node oor/proef/meet.mjs lijst.tsv            per kaartje: hoe vaak goed, stem of stil; en hoe vaak iets anders toch goed is
//   node oor/proef/meet.mjs lijst.tsv --grens    ... en welke grens erbij hoort als dat een op de zeven keer mag
// lijst.tsv: een opname per regel, met een tab ertussen: het bestand (.wav of .f32, 16 kHz, mono), en wat er gezegd wordt (naam_baa), of - als het geen kaartje is.
// Opnames van kinderen blijven op je eigen computer: zet ze niet in git, en hun namen ook niet in de lijst.
import fs from 'node:fs'; import os from 'node:os'; import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads';
import { beurt, geluid, herkenner, kaartjes, plak, stem, stilte } from './kern.mjs'; import { past } from '../kaart.js';

const EEN_OP = 7;
/** Klinkt het bijna hetzelfde (dezelfde laatste klinker), dan mag het best goed zijn: dat telt niet mee voor de grens. */
const klank = (id) => id.split('_')[1]?.match(/aa|ie|oe|a|i/g)?.at(-1) ?? id;

if (!isMainThread) {
  // `alles` = kaartjes zonder grens: dan is niets ooit goed, en zien we van elk kaartje hoe hoog het kwam.
  const { rij, grens } = workerData, kaarten = kaartjes(), ids = Object.keys(kaarten.kaart), o = { kaarten, stem: stem(), hoor: await herkenner() };
  const nul = structuredClone(kaarten), hoog = structuredClone(kaarten);
  for (const id of ids) { nul.kaart[id].grens = 0; hoog.kaart[id].grens = 1e9; }
  for (const { pad, id } of rij) {
    const x = plak(stilte(0.6), geluid(pad), stilte(7)), u = beurt(grens ? { ...o, kaarten: hoog } : o, x, { verwacht: grens ? ids : [id === '-' ? 'naam_baa' : id] });
    parentPort.postMessage({ id, soort: u.soort, ...(grens && { top: ids.map((d) => Math.max(-99, ...u.vragen.map((v) => past(nul, [d], v.uit)[0]))) }) });
  }
} else {
  const rij = fs.readFileSync(process.argv[2], 'utf8').split('\n').filter(Boolean).map((r) => { const [pad, id = '-'] = r.split('\t'); return { pad, id }; }), grens = process.argv.includes('--grens'), k = kaartjes(), ids = Object.keys(k.kaart), n = Math.max(1, os.availableParallelism() >> 1);
  const uit = (await Promise.all(Array.from({ length: n }, (_, i) => new Promise((ok, mis) => { const l = [], w = new Worker(new URL(import.meta.url), { workerData: { rij: rij.filter((_, j) => j % n === i), grens } }); w.on('message', (m) => l.push(m)); w.on('error', mis); w.on('exit', () => ok(l)); })))).flat();
  const pct = (l, f) => (l.length ? `${Math.round(100 * l.filter(f).length / l.length)} %` : '-').padStart(6);
  for (const [i, id] of ids.entries()) {
    const zelf = uit.filter((u) => u.id === id), anders = uit.filter((u) => klank(u.id) !== klank(id));
    if (!grens) { if (zelf.length) console.log(`${id.padEnd(16)} ${String(zelf.length).padStart(5)} keer gezegd: goed ${pct(zelf, (u) => u.soort === 'goed')}  stem ${pct(zelf, (u) => u.soort === 'stem')}  stil ${pct(zelf, (u) => u.soort === 'stil')}`); continue; }
    const top = anders.map((u) => u.top[i]).sort((a, b) => b - a), g = Math.max(-15, Math.round(2 * (top[Math.floor(top.length / EEN_OP)] ?? 0)) / 2), nu = k.kaart[id].grens;
    console.log(`${id.padEnd(16)} grens nu ${String(nu).padStart(5)}: goed ${pct(zelf, (u) => u.top[i] >= nu)}, iets anders ${pct(anders, (u) => u.top[i] >= nu)}   voorstel ${String(g).padStart(5)}: goed ${pct(zelf, (u) => u.top[i] >= g)}, iets anders ${pct(anders, (u) => u.top[i] >= g)}`);
  }
}
