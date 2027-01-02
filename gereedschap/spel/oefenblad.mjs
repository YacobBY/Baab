#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// De oefenbladen (spel/web/oefenblad.js) als pdf, via de knop bij "Voor grote mensen":   node oefenblad.mjs <map van een debug-bouw> <uit.pdf> [zoveel hoofdstukjes uit] [diploma]
import { open, wacht } from './besturing.mjs';
const [map, uit, n = '24', wat = 'oefenblad'] = process.argv.slice(2), midden = (k) => [k[0] + k[2] / 2, k[1] + k[3] / 2];
const L = ['baa', 'alif', 'noen', 'raa', 'taa', 'waaw', 'daal', 'jaa', 'kaaf', 'laam', 'miem', 'sien', 'sjien', 'thaa', 'zaaj', 'haa', 'chaa', 'djiem', 'dhaal', 'faa', 'haa_dik', 'qaaf', 'ajn', 'ghajn', 'saad', 'taa_dik', 'dhaa_dik', 'daad'];
const spel = await open(map, { maat: '390x844', vraag: { oor: 'geen' } }); await spel.begonnen();
await spel.page.evaluate((g) => window.BaabBrug.meld('speel', { hoofdstuk: 1, gegevens: g }), { versie: 1, hoofdstuk: Math.min(35, +n + 1), klaar: Array.from({ length: +n }, (_, i) => i + 1), thuis: L.slice(0, Math.min(28, Math.ceil(+n * 0.8))), tas: [], vlaggen: { kent_stip: true } });
await spel.tot((s) => s.scherm === 'wereld' && !s.wisselt, 60000, 'spel'); await spel.page.evaluate(() => { window.print = () => { window.geprint = (window.geprint || 0) + 1; }; window.BaabBrug.meld('ga', { naam: 'ouder' }); });
let s = await spel.tot((q) => q.scherm === 'ouder' && !q.wisselt, 20000, 'grote mensen'); await wacht(600);
for (let i = 0; i < 20; i++) { s = await spel.stand(); const k = s.knoppen[wat]; if (k && k[1] > 60 && k[1] < 680) break; await spel.neer([195, 600]); await spel.naar([195, 400]); await spel.op(); await wacht(400); }
await spel.tik(midden(s.knoppen[wat])); await wacht(1200);
const [keer, bladen, blokken] = await spel.page.evaluate(() => [window.geprint, document.querySelectorAll('#oefenblad section').length, document.querySelectorAll('#oefenblad .blok, #oefenblad .rij svg').length]), moet = Math.min(28, Math.ceil(+n * 0.8));
const goed = keer === 1 && blokken >= moet && blokken <= moet + 1 && bladen === (wat === 'diploma' ? 1 : Math.ceil(blokken / 4)) && !spel.fouten.length;
await spel.page.pdf({ path: uit, preferCSSPageSize: true, printBackground: true }); await spel.sluit();
console.log(`OEFENBLAD ${goed ? 'GOED' : 'FOUT'}: ${blokken} letters op ${bladen} bladen, ${keer} keer geprint ${spel.fouten[0] ?? ''}`); process.exit(goed ? 0 : 1);
