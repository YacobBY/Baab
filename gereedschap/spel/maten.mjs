#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Een scherm op alle maten naast elkaar, van een kleine telefoon tot een grote staande tablet: het spel blijft open, en het toestel verandert van maat.
//   gereedschap/spel/bouw.sh  &&  node gereedschap/spel/maten.mjs [map van een andere bouw] [opties]        zonder opties: de titel
//     --tot zoek_sloep          speel eerst tot die stap van het verhaal (speel.mjs)
//     --ga 'wereld {"plek": "kade", "speler": "konijn", "maatje": "stip"}'          of ga meteen naar een scherm (alleen in een debug-bouw)
//     --uit maten.png           waar het vel komt; anders maten.png naast de map
//     --maten 360x640,480x640   andere maten
// Onder elke foto staat hoe breed en hoog het spel zichzelf ziet, in eenheden.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { open, opties, vel, maten, wacht } from './besturing.mjs';
import { speel } from './speel.mjs';

const { _: [map], tot, ga, uit = path.join(map, '../maten.png'), maten: lijst = '360x640,360x780,412x915,480x640,600x960,768x1024,800x1280' } = opties(['tot', 'ga', 'uit', 'maten']), alle = lijst.split(',');
const klad = fs.mkdtempSync(path.join(os.tmpdir(), 'baab-maten-')), spel = await open(map, { maat: alle[0], vraag: { oor: 'nep' } });
await spel.begonnen();
if (tot) await speel(spel, { tot, breed: maten(alle[0])[0], zeg: console.log });
if (ga) {
  const [, naam, gegevens = '{}'] = /^(\S+)\s*(\{.*\})?$/.exec(ga);
  await spel.page.evaluate(([n, g]) => window.BaabBrug.meld('ga', { naam: n, gegevens: g }), [naam, JSON.parse(gegevens)]);
  await spel.tot((s) => s.scherm === naam && !s.wisselt, 20000, `het scherm ${naam}`);
  await wacht(1500);
}
const fotos = [];
for (const maat of alle) {
  const [breed, hoog] = maten(maat), bestand = path.join(klad, maat + '.png');
  await spel.page.setViewportSize({ width: breed, height: hoog });
  await wacht(1200);                             // de pagina legt twee keer opnieuw, en daarna schuift het spel
  await spel.foto(bestand);
  const eenheden = await spel.page.evaluate(() => { const { eenheden: e, b } = window.baabSchil, h = window.innerHeight, w = Math.max(e, 640 * b / h); return `${Math.round(w)} x ${Math.round(w * h / b)}`; });
  fotos.push({ bestand, naam: `${maat}: ${eenheden} eenheden`, breed });
}
await vel(spel, fotos, uit, { schaal: 0.5, rij: 7 });
fs.rmSync(klad, { recursive: true });
const { fouten } = spel;
await spel.sluit();
console.log(uit + (fouten.length ? `\nFOUT in de console: ${fouten[0]}` : ''));
process.exit(fouten.length ? 1 : 0);
