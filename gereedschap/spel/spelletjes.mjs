#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt een spelletje van het beginscherm in een echte browser, via het broodje, tot de tijd om is:   node spelletjes.mjs <map van een bouw of een adres> <lampjes|memory|vissen|roepen|boot|borden|post|lichtjes|deurtjes|bakkerij|race|mijnletters> [maat] [map voor foto's]
// Het kind moet er al zijn: met --klaar 24 begint het met een spel waarin hoofdstukje 1 tot en met 24 uit zijn (alleen in een debug-bouw). --net 2: er komt 2 MB per tel binnen, dan wacht het kind op het pakket. Doet het goede, met de rust van een kind (ongeveer een zet per tel).
import path from 'node:path';
import { open, wacht } from './besturing.mjs';
import { gehoord, mond } from './mond.mjs';
const { los, o } = (() => { const a = process.argv.slice(2), los = [], o = {}; while (a.length) { const x = a.shift(); if (x.startsWith('--')) o[x.slice(2)] = a.shift(); else los.push(x); } return { los, o }; })();
const [map, naam = 'vissen', maat = '390x844', fotos = ''] = los, breed = +maat.split('x')[0];
const midden = (k) => [k[0] + k[2] / 2, k[1] + k[3] / 2], foto = (wat) => fotos ? spel.foto(path.join(fotos, `${naam}-${wat}-${maat}.png`)) : null;
let spel, code = 0, gefotografeerd = false;
try {
  let roep; const echt = o.oor === 'echt';                  // --oor echt: het kind roept met de opnames van het spel, en het echte oor luistert (alleen bij roepen)
  spel = await open(map, { maat, net: +(o.net || 0), vraag: echt ? {} : { oor: ['roepen', 'race'].includes(naam) ? 'nep' : 'geen' }, voor: async (page) => { if (echt) roep = await mond(page); } });
  await spel.begonnen();
  if (o.klaar) {
    const n = +o.klaar, L = ['baa', 'alif', 'noen', 'raa', 'taa', 'waaw', 'daal', 'jaa', 'kaaf', 'laam', 'miem', 'sien', 'sjien', 'thaa', 'zaaj', 'haa', 'chaa', 'djiem', 'dhaal', 'faa', 'haa_dik', 'qaaf', 'ajn', 'ghajn', 'saad', 'taa_dik', 'dhaa_dik', 'daad'];
    const gegevens = { versie: 1, hoofdstuk: Math.min(35, n + 1), klaar: Array.from({ length: n }, (_, i) => i + 1), thuis: L.slice(0, Math.min(28, Math.ceil(n * 0.8))), tas: [], vlaggen: { kent_stip: true }, ...(naam === 'race' && { geteld: Object.fromEntries(['lampjes', 'memory', 'vissen', 'boot', 'post', 'lichtjes', 'deurtjes'].map((x) => ['spel_' + x, 1])) }) };
    await spel.page.evaluate((g) => window.BaabBrug.meld('speel', { hoofdstuk: 1, gegevens: g }), gegevens);
    await spel.tot((s) => s.scherm === 'wereld' && !s.wisselt, 60000, 'het spel met die letters');
    await spel.page.evaluate(() => window.BaabBrug.meld('ga', { naam: 'titel' })); await wacht(600);
  }
  let s = await spel.tot((q) => q.scherm === 'titel' && !q.wisselt && q.knoppen?.spelletjes, 30000, 'het broodje op het beginscherm');
  await wacht(500); await foto('titel'); await spel.tik(midden(s.knoppen.spelletjes));
  s = await spel.tot((q) => q.scherm === 'spelletjes' && !q.wisselt && q.knoppen?.['spel_' + naam], 30000, 'het kiesscherm'); await wacht(700); await foto('kies');
  await spel.tik(midden(s.knoppen['spel_' + naam]));
  if (naam === 'mijnletters') {                              // drie slapers wakker schrijven; wie wakker is zegt alleen zijn naam
    s = await spel.tot((q) => q.scherm === 'mijnletters' && !q.wisselt && q.mijnletters.er >= q.mijnletters.slapen.length && q.mijnletters.er > 2, 90000, 'mijn letters'); await wacht(1500); await foto('nacht');
    for (let i = 0; i < 3; i++) {
      s = await spel.stand(); const l = s.mijnletters.slapen[0]; await spel.tik(midden(s.knoppen['letter:' + l]));
      s = await spel.tot((q) => q.mijnletters.schrijft === l && q.knoppen.pen_van, 10000, l + ' om te schrijven'); if (!i) await foto('schrijft');
      for (const e = Date.now() + 30000; s.mijnletters.schrijft && Date.now() < e; s = await spel.stand()) {
        const k = s.knoppen; if (k.pen_van) { const punten = [k.pen_van, ...Array.from({ length: 200 }, (_, j) => k['pen_' + (j + 1)]).filter(Boolean), k.pen_naar].filter(Boolean).map(midden); await spel.neer(punten[0]); for (const p of punten.slice(1)) await spel.naar(p); await spel.op(); }
        await wacht(300);
      }
      if (s.mijnletters.schrijft || s.mijnletters.slapen.includes(l)) throw new Error(l + ' wordt niet wakker');
      await wacht(600);
    }
    await wacht(1200); await foto('later'); if (spel.fouten.length) throw new Error('fout in de console: ' + spel.fouten[0]);
    s = await spel.stand(); await spel.tik(midden(s.knoppen.terug)); await spel.tot((q) => q.scherm === 'spelletjes' && !q.wisselt, 20000, 'terug');
    console.log(`SPELLETJE GOED: mijnletters op ${maat}, drie wakker, ${s.mijnletters.slapen.length} slapen nog`); await spel.sluit(); process.exit(0);
  }
  s = await spel.tot((q) => q.scherm === 'spel' && !q.wisselt, 90000, 'het spelletje'); await wacht(900); await foto('uitleg');
  s = await spel.tot((q) => q.spel?.fase === 'speelt', 30000, 'na de uitleg begint het');
  const begin = Date.now(); let laatst = 0, eerste = 0;
  while (s?.spel?.fase === 'speelt' || s?.spel?.fase === 'wissel') {
    if (s.spel.fase === 'wissel') { await wacht(200); s = await spel.stand(); continue; }
    const k = s.knoppen, d = s.spel, nu = d.nu;              // in een race is dat elke ronde een ander
    if (d.aantal > laatst) { laatst = d.aantal; eerste ||= Date.now() - begin; }
    if (!gefotografeerd && d.aantal >= 3) { gefotografeerd = true; await foto('bezig'); }
    if (nu === 'vissen') { const v = k['vis:' + d.doel]; if (v) await spel.tik(midden(v)); await wacht(900); }
    else if (nu === 'lichtjes') { if (!d.bezig && d.er === 0 && d.moet) for (let i = 0; i < d.moet; i++) { await spel.tik(midden(k[d.boven ? 'boven' : 'onder'])); await wacht(260); } await wacht(700); }
    else if (nu === 'roepen') { await wacht(500); if (!echt) await spel.page.evaluate(() => window.BaabNepOor?.zeg('goed')); else if (d.luistert) await roep(d.doel); await wacht(echt ? 900 : 700); }
    else if (nu === 'boot') { const i = d.kisten.findIndex((w, j) => w === d.doel && k['kist:' + j]); if (d.doel && i >= 0) await spel.tik(midden(k['kist:' + i])); await wacht(600); }
    else if (nu === 'post') { if (!d.bezig) await spel.tik(midden(k['huis:' + d.doel])); await wacht(700); }
    else if (nu === 'deurtjes') { if (!d.bezig) await spel.tik(midden(k['deurtje:' + d.doel])); await wacht(700); }
    else if (nu === 'memory') {
      const dicht = d.kaarten.map((w, i) => [w, i]).filter(([, i]) => k['kaart:' + i]), a = dicht[0], b = a && dicht.find(([w, i]) => w === a[0] && i !== a[1]);
      if (a && b && !d.open.length) { await spel.tik(midden(k['kaart:' + a[1]])); await wacht(700); await spel.tik(midden(k['kaart:' + b[1]])); }
      await wacht(800);
    } else {
      if (nu === 'bakkerij' && k['ding:bakoven']) { await spel.tik(midden(k['ding:bakoven'])); await wacht(250); }
      if (k.pen_van) {
        const punten = [k.pen_van, ...Array.from({ length: 200 }, (_, i) => k['pen_' + (i + 1)]).filter(Boolean), k.pen_naar].filter(Boolean).map(midden);
        await spel.neer(punten[0]); for (const p of punten.slice(1)) await spel.naar(p); await spel.op();
      }
      await wacht(300);
    }
    if (spel.fouten.length) throw new Error('fout in de console: ' + spel.fouten[0]);
    if (Date.now() - begin > 180000) throw new Error('er komt geen eind aan');
    s = await spel.stand();
  }
  const duurde = (Date.now() - begin) / 1000;
  if (echt) { const t = {}; for (const b of await gehoord(spel.page)) if (b.soort === 'oor.uitslag') t[b.hoe] = (t[b.hoe] || 0) + 1; console.log('het echte oor: ' + JSON.stringify(t)); }
  s = await spel.tot((q) => q.knoppen?.nog_eens, 20000, 'het eind, met de knop voor nog een keer'); await wacht(500); await foto('eind');
  if (s.spel.aantal < 3) throw new Error(`er waren er maar ${s.spel.aantal}`);
  if (s.spel.beste !== s.spel.aantal) throw new Error('het beste is niet onthouden');
  for (const [n, k] of Object.entries(s.knoppen)) if (k[0] < -0.5 || k[0] + k[2] > breed + 0.5) throw new Error(`${n} past niet in de breedte`);
  await spel.tik(midden(s.knoppen.nog_eens)); await spel.tot((q) => q.scherm === 'spel' && !q.wisselt && q.spel?.aantal === 0, 20000, 'nog een keer'); await wacht(400);
  s = await spel.stand(); await spel.tik(midden(s.knoppen.terug)); s = await spel.tot((q) => q.scherm === 'spelletjes' && !q.wisselt, 20000, 'terug, midden in de uitleg'); await wacht(1500);
  s = await spel.stand(); await spel.tik(midden(s.knoppen.terug)); await spel.tot((q) => q.scherm === 'titel' && !q.wisselt, 20000, 'en weer voor de deur'); await wacht(800);
  if (!(await spel.stand())) throw new Error('het beeld staat stil');
  if (spel.fouten.length) throw new Error('fout in de console: ' + spel.fouten[0]);
  console.log(`SPELLETJE GOED: ${naam} op ${maat}, ${laatst} in ${duurde.toFixed(0)} tellen (de eerste na ${(eerste / 1000).toFixed(1)})`);
} catch (e) { code = 1; console.log(`SPELLETJE FOUT: ${naam} op ${maat}: ${e.message}`); try { await foto('fout'); } catch {} }
await spel?.sluit(); process.exit(code);
