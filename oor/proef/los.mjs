#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// De proeven van het oor zonder browser: de regels van een beurt met nagedane stemmen, en daarna met de echte rekenkern en opnames.  node oor/proef/los.mjs
import assert from 'node:assert/strict'; import fs from 'node:fs';
import { Luister, BLOK, BLOK_S, KORT_S, EIND_S, NOG_S, GEDULD_S, DICHT_S, NA_BEGIN_S } from '../luister.js'; import { begonnen, kies, past, woordenVan } from '../kaart.js'; import { Omreken } from '../omreken.js';
import { OOR, beurt, geluid, herkenner, kaartjes, plak, rek, stem, stilte } from './kern.mjs';

let n = 0, mis = 0;
async function proef(naam, doe) {
  n++;
  try { const zegt = await doe(); console.log(`  goed  ${naam}${zegt ? '  ' + zegt : ''}`); } catch (e) { mis++; console.log(`  FOUT  ${naam}\n        ${String(e.message).split('\n').slice(0, 6).join('\n        ')}`); }
}
const K = { leeg: -1, kaart: { a: { zo: ['a', 'aa'], grens: -6, naast: { n: 1, b: -2 } }, b: { zo: ['b'], grens: -9, naast: { a: 0 } } } };
const uit = (g, leeg = -3) => ({ leeg, past: { a: -20, aa: -20, b: -20, n: -20, ...g } });

await proef('de kaartjes: wat gaat er mee, en wat past er', () => {
  assert.deepEqual(woordenVan(K, ['a']), ['a', 'aa', 'n', 'b']);
  assert.deepEqual(woordenVan(K, ['a', 'b']), ['a', 'aa', 'n', 'b'], 'niets dubbel');
  assert.deepEqual(woordenVan(K, ['onbekend']), []);
  assert.equal(kies(K, ['a'], uit({ a: -5.9 })), 'a');
  assert.equal(kies(K, ['a'], uit({ a: -6.5, aa: -6.5 })), 'a', 'twee schrijfwijzen tellen op');
  assert.equal(kies(K, ['a'], uit({ a: -6.5 })), '');
  assert.equal(kies(K, ['a'], uit({ a: -5.5 }, -0.1)), '', 'waarschijnlijk werd er niets gezegd: dan moet het beter passen');
  assert.equal(kies(K, ['a'], uit({ a: -4.5 }, -0.1)), 'a');
  assert.equal(kies(K, ['a'], uit({ a: -4, n: -4.5 })), '', 'wat erop lijkt paste bijna even goed');
  assert.equal(kies(K, ['a'], uit({ a: -4, n: -5.1 })), 'a');
  assert.equal(kies(K, ['a'], uit({ a: -4, b: -2.1 })), 'a', 'onder nul: iets slechter dan dat mag ook');
  assert.equal(kies(K, ['a', 'b'], uit({ a: -4, b: -2.1 })), 'b', 'maar is b er ook, dan was het b');
  assert.equal(kies(K, ['a', 'b'], uit({ a: -4, b: -6 })), 'a');
  assert.equal(kies(K, ['a', 'b'], uit({ a: -3, b: -2.9 })), 'a', 'allebei genoeg: dan wat het meest boven zijn eigen lat uitkomt');
  assert.equal(kies(K, ['a'], uit({ a: -Infinity, aa: -Infinity, n: -Infinity, b: -Infinity })), '', 'niets past');
  assert.equal(kies(K, ['onbekend'], uit({})), 'onbekend', 'een kaartje dat we niet kennen: elke stem telt');
  assert.deepEqual(past(K, ['a'], uit({ a: -4 })).map(Math.round), [2]);
  assert.equal(kies({ leeg: 1, kaart: {} }, ['a'], uit({})), 'a', 'helemaal geen kaartjes: elke stem telt');
  for (const [id, k] of Object.entries(kaartjes().kaart)) {
    assert.ok(k.zo.length && k.grens < 0 && Object.values(k.naast).every(Number.isFinite), id);
    assert.ok(!k.zo.some((w) => w in k.naast), `${id} staat naast zichzelf`);
  }
});

/** Speelt een rijtje [s, kans, kracht] af. `antwoord(vraag)` geeft wat de herkenner zegt; hij doet er `reken` s over. Geeft de uitslag met `t` = wanneer. */
function speel(rij, { verwacht = ['a'], seconden = 6, model = true, antwoord = () => uit({ a: -1 }), reken = 0.1, l = new Luister(K), nr = 1, begin = true, bij = {} } = {}) {
  if (begin) l.begin({ nr, verwacht, seconden });
  const wacht = [], vragen = [], t0 = l.n, doen = Object.entries(bij).map(([s, f]) => [+s, f]).sort((a, b) => a[0] - b[0]);
  l.model = model;
  for (const [s, kans, kracht = kans > 0.2 ? 0.1 : 0.001] of rij) {
    for (let i = Math.round(s / BLOK_S); i > 0; i--) {
      const t = (l.n - t0) * BLOK_S;
      while (doen.length && t >= doen[0][0]) doen.shift()[1](l);
      while (wacht.length && t >= wacht[0].op - 1e-9) { const w = wacht.shift(); l.antwoord(w.nr, w.uit); }
      if (!l.uitslag) l.blok(new Float32Array(BLOK).fill(kracht), kans);
      if (l.vraag) { const v = l.vraag; l.vraag = null; vragen.push(v); wacht.push({ nr: v.nr, uit: antwoord(v, vragen.length), op: (l.n - t0) * BLOK_S + reken }); }
      if (l.uitslag && l.uitslag.nr === nr) { const u = l.uitslag; l.uitslag = null; return { soort: u.soort, wie: u.wie, t: (l.n - t0) * BLOK_S, na: u.na, vragen, l }; }
    }
  }
  return { soort: 'niets', wie: '', vragen, l };
}
const RUIS = -1, dicht = (l) => l.dicht(true), open = (l) => l.dicht(false);

await proef('stil: na precies zoveel tellen', () => { const u = speel([[10, 0.01]], { seconden: 6 }); assert.equal(u.soort, 'stil'); assert.ok(Math.abs(u.t - 6) < 0.1, `na ${u.t}`); });
await proef('een stem die klopt: meteen', () => {
  const u = speel([[1, 0.01], [0.4, 0.9], [3, 0.01]]);
  assert.deepEqual([u.soort, u.wie, u.vragen.length], ['goed', 'a', 1]); assert.ok(u.na < 0.25, `na ${u.na}`);
  const v = u.vragen[0].pcm; assert.ok(v.length / 16000 > 0.55 && v.length / 16000 < 0.8, 'met een stukje ervoor'); assert.ok(Math.abs(Math.max(...v) - 0.1) < 0.02, 'even hard gemaakt');
});
await proef('een stem die nergens op lijkt: een vraag alvast, een met het eind erbij, en dan stem', () => {
  const u = speel([[1, 0.01], [0.4, 0.9], [3, 0.01]], { antwoord: () => uit({ b: -1 }) });
  assert.deepEqual([u.soort, u.vragen.length], ['stem', 2]); assert.ok(u.na >= NOG_S - 0.04 && u.na < NOG_S + 0.15, `na ${u.na}`); assert.ok(u.vragen[1].pcm.length > u.vragen[0].pcm.length);
});
await proef('de laatste b hoort er pas bij de tweede vraag bij', () => { const u = speel([[1, 0.01], [0.4, 0.9], [3, 0.01]], { antwoord: (v, i) => uit({ a: i === 2 ? -1 : -20 }) }); assert.equal(u.soort, 'goed'); assert.ok(u.na < EIND_S + 0.2, `na ${u.na}`); });
await proef('"eh... baa": het kind mag het afmaken', () => { const u = speel([[1, 0.01], [0.3, 0.9], [0.4, 0.01], [0.4, 0.9], [2, 0.01]], { antwoord: (v, i) => uit({ a: i > 2 ? -1 : -20 }) }); assert.deepEqual([u.soort, u.vragen.length], ['goed', 3]); });
await proef('alleen het begin van een woord ("baa..." bij baab): het kind mag het afmaken', () => {
  const W2 = { leeg: -1, kaart: { ab: { zo: ['ab'], grens: -6, begin: 'a' }, a: { zo: ['a'], grens: -6, naast: { n: 1 } } } }, half = uit({ a: -1, ab: -9 }), heel = uit({ a: -3, ab: -2 }), niets = uit({ ab: -20 });
  assert.deepEqual(woordenVan(W2, ['ab']), ['ab', 'a', 'n']); assert.ok(begonnen(W2, 'ab', half) && !begonnen(W2, 'ab', heel) && !begonnen(W2, 'ab', niets) && !begonnen(W2, 'a', half));
  const zeg = (rij, zegt) => speel(rij, { l: new Luister(W2), verwacht: ['ab'], antwoord: (v, i) => zegt[Math.min(i, zegt.length) - 1] }), een = [[1, 0.01], [0.4, 0.9]], twee = [...een, [0.5, 0.01], [0.2, 0.9], [4, 0.01]];
  const u = zeg([...een, [4, 0.01]], [half]); assert.equal(u.soort, 'stem', 'er kwam niets meer achter'); assert.ok(u.na >= NOG_S - 0.04 && u.na < NOG_S + 0.15, `na ${u.na}`);
  assert.deepEqual([zeg(twee, [half, half, niets]).soort, zeg(twee, [half, half, niets]).wie], ['goed', 'ab'], 'er kwam nog een b achter');
  assert.equal(zeg(twee, [half, half, heel]).soort, 'goed', 'of het hele woord'); assert.equal(zeg(twee, [niets]).soort, 'stem', 'twee keer iets anders is geen woord');
});
await proef('een tv die maar doorpraat houdt de beurt niet eeuwig op', () => {
  const tv = Array.from({ length: 60 }, () => [[0.5, 0.9], [0.4, 0.01]]).flat(), u = speel(tv, { antwoord: () => uit({ b: -1 }), seconden: 5 }); assert.equal(u.soort, 'stem'); assert.ok(u.t < 8.3, `na ${u.t}`);
});
await proef('te kort, of niet zeker een stem: niets', () => {
  assert.equal(speel([[1, 0.01], [0.064, 0.9], [2, 0.01], [0.064, 0.95], [6, 0.01]], { seconden: 4 }).vragen.length, 0, `korter dan ${KORT_S} s`);
  const u = speel([[1, 0.01], [0.3, 0.35], [6, 0.01]], { seconden: 4, antwoord: () => uit({}, -0.05) });
  assert.deepEqual([u.soort, u.vragen.length], ['stil', 2], 'de herkenner hoorde er ook geen woord in'); assert.ok(u.t > 4.8, 'en dan begint het tellen opnieuw');
  assert.equal(speel([[1, 0.01], [0.3, 0.35], [6, 0.01]], {}).soort, 'goed', 'maar was het het goede, dan telt het wel');
});
await proef('een schreeuw die de stemdetectie niet kent', () => {
  const roep = [[1, 0.01], [0.35, 0.08, 0.3], [6, 0.01]];
  assert.equal(speel(roep).soort, 'goed'); assert.equal(speel(roep, { antwoord: () => uit({ b: -1 }, -4) }).soort, 'stem'); assert.equal(speel(roep, { seconden: 3, antwoord: () => uit({}, -0.05) }).soort, 'stil', 'een klap op tafel');
});
await proef('zonder herkenner telt elke stem, en geen tik', () => {
  assert.deepEqual([speel([[1, 0.01], [0.3, 0.9], [2, 0.01]], { model: false }).soort], ['goed']);
  assert.equal(speel([[1, 0.01], [0.3, 0.35], [6, 0.01]], { model: false, seconden: 4 }).soort, 'stil', 'niet zeker');
  assert.equal(speel([[1, null, 0.001], [0.3, null, 0.1], [2, null, 0.001]], { model: false }).soort, 'goed', 'ook zonder stemdetectie, op volume');
  assert.equal(speel([[1, null, 0.001], [0.064, null, 0.3], [6, null, 0.001]], { model: false, seconden: 4 }).soort, 'stil', 'een tik');
});
await proef('niets verwacht ("zeg eens hoi"): elke stem, zonder herkenner', () => { const u = speel([[1, 0.01], [0.3, 0.9], [2, 0.01]], { verwacht: [] }); assert.deepEqual([u.soort, u.wie, u.vragen.length], ['goed', '', 0]); });
await proef('een traag toestel, of een herkenner die omvalt: de stem telt', () => {
  const u = speel([[1, 0.01], [0.4, 0.9], [9, 0.01]], { reken: 5 }); assert.equal(u.soort, 'goed'); assert.ok(Math.abs(u.na - GEDULD_S) < 0.1, `na ${u.na}`);
  assert.equal(speel([[1, 0.01], [0.4, 0.9], [9, 0.01]], { antwoord: () => null }).soort, 'goed');
});
await proef('wie maar doorroept krijgt ook antwoord, en geruis houdt nooit eeuwig op', () => {
  const u = speel([[0.5, 0.01], [9, 0.9]]); assert.equal(u.soort, 'goed'); assert.ok(u.t < 2.4, `na ${u.t}`);
  const v = speel([[0.5, 0.01], [9, 0.9]], { antwoord: () => uit({ b: -1 }) }); assert.equal(v.soort, 'stem'); assert.ok(v.t < 4.5, `na ${v.t}`);
  const st = speel([[1, 0.01], [12, 0.05, 0.2]], { antwoord: () => uit({}, -0.05) }); assert.equal(st.soort, 'stil', 'een stofzuiger'); assert.ok(st.t < 12, `na ${st.t}`);
  const w = speel(Array.from({ length: 200 }, () => [[0.3, 0.3], [0.3, 0.01]]).flat(), { antwoord: () => uit({}, -0.05) }); assert.equal(w.soort, 'stil'); assert.ok(w.t < 31, `na ${w.t}`);
});
await proef('zolang het spel praat is het oor dicht, en nog een halve tel erna', () => {
  const praat = (rij) => { const l = new Luister(K); l.dicht(true); return speel(rij, { l, seconden: 3, bij: { 1: open } }); };
  assert.equal(praat([[0.3, 0.01], [0.6, 0.9], [9, 0.01]]).soort, 'stil', 'dat was het spel zelf');
  const na = praat([[0.3, 0.01], [0.85, 0.9], [9, 0.01]]); assert.equal(na.soort, 'stil', 'en zijn nagalm'); assert.ok(Math.abs(na.t - 1 - DICHT_S - 3) < 0.15, `het stil zijn telt pas daarna: ${na.t}`);
  const vlug = praat([[1.3, 0.01], [0.35, 0.9], [9, 0.01]]); assert.equal(vlug.soort, 'goed', 'een kind dat na 0,3 s al roept'); assert.ok(vlug.t >= 1 + DICHT_S);
  const lang = praat([[0.8, 0.01], [2.5, 0.9], [9, 0.01]]); assert.equal(lang.soort, 'goed', 'begonnen door het spel heen, en nog lang bezig');
});
await proef('een heel kort geluid van het spel, dat later uit de luidspreker komt', () => {
  const kort = (rij) => { const l = new Luister(K); return speel(rij, { l, seconden: 3, bij: { 1: dicht, 1.13: open } }); };
  assert.equal(kort([[1.4, 0.01], [0.13, 0.9], [9, 0.01]]).soort, 'stil', 'de "b" van Baa zelf, 0,4 s later te horen'); assert.equal(kort([[1.1 + NA_BEGIN_S, 0.01], [0.3, 0.9], [9, 0.01]]).soort, 'goed', 'maar dit was het kind');
});
await proef('een kind dat roept dwars door de nagalm heen', () => {
  const galm = [[0.96, 0.9, 0.1], [0.1, 0.6, 0.03], [0.1, 0.5, 0.012], [0.1, 0.4, 0.006]], met = (rij) => { const l = new Luister(K); l.dicht(true); return speel(rij, { l, seconden: 3, bij: { 1: open } }); };
  assert.equal(met([...galm, [9, 0.01]]).soort, 'stil', 'alleen nagalm'); assert.equal(met([...galm, [0.35, 0.9, 0.1], [9, 0.01]]).soort, 'goed', 'ineens veel harder: dat is een nieuwe stem');
});
await proef('midden in een beurt zegt het spel iets', () => {
  const u = speel([[1, 0.01], [0.4, 0.9], [5, 0.01]], { seconden: 2, bij: { 1.2: dicht, 2: open } }); assert.equal(u.soort, 'stil', 'wat er half klonk telt niet'); assert.ok(Math.abs(u.t - 2 - DICHT_S - 2) < 0.15, `na ${u.t}`);
});
await proef('twee beurten achter elkaar: een stem telt maar een keer', () => {
  const a = speel([[1, 0.01], [0.4, 0.9], [0.3, 0.01]]); assert.equal(a.soort, 'goed');
  assert.equal(speel([[4, 0.01]], { l: a.l, nr: 2, seconden: 2 }).soort, 'stil');
  const l = new Luister(K); for (let i = 0; i < 40; i++) l.blok(new Float32Array(BLOK).fill(i > 30 ? 0.1 : 0.001), i > 30 ? 0.9 : 0.01);
  assert.equal(speel([[0.2, 0.9], [2, 0.01]], { l }).soort, 'goed', 'net voor de beurt begonnen telt wel');
});
await proef('stoppen', () => { const l = new Luister(K); l.begin({ nr: 1, verwacht: ['a'], seconden: 1 }); l.stop(); const u = speel([[3, 0.01]], { l, begin: false }); assert.equal(u.soort, 'niets'); l.antwoord(1, uit({ a: 0 })); assert.equal(l.uitslag, null); });

await proef('omrekenen van 48000 en 44100 naar 16000', () => {
  for (const van of [48000, 44100]) {
    const o = new Omreken(van), x = new Float32Array(van).map((_, i) => 0.5 * Math.sin(2 * Math.PI * 440 * i / van)), y = []; for (let i = 0; i < x.length; i += 1500) y.push(...o.voed(x.subarray(i, i + 1500)));
    let top = 0; for (let i = 2000; i < 14000; i++) top = Math.max(top, Math.abs(y[i])); assert.ok(Math.abs(y.length - 16000) < 40 && Math.abs(top - 0.5) < 0.01, `${y.length} monsters, top ${top}`);
  }
});
await proef('niets in het oor stuurt iets weg', () => {
  const eigen = fs.readdirSync(OOR).filter((f) => f.endsWith('.js'));
  for (const f of eigen) {
    const t = fs.readFileSync(OOR + f, 'utf8').replace(/^\s*\/\/.*$/gm, '');
    assert.ok(!/XMLHttpRequest|sendBeacon|WebSocket|RTCPeer|EventSource|MediaRecorder|method:|https?:\/\//.test(t), `${f} praat met iets buiten`);
    assert.ok((t.match(/fetch\(/g) ?? []).length <= ({ 'haal.js': 1, 'oor.js': 1 }[f] ?? 0), `${f} haalt iets op`);
  }
  return `${eigen.length} bestanden`;
});

const st = stem(), W = Object.fromEntries(['baa', 'alif', 'baab', 'noen', 'raa', 'qamar', 'baa_man'].map((w) => [w, geluid(`${OOR}proef/wav/${w}.wav`)]));
await proef('de stemdetectie', () => {
  const kans = (x) => { st.wis(); let top = 0; for (let i = 0; i + BLOK <= x.length; i += BLOK) top = Math.max(top, st.kans(x.subarray(i, i + BLOK))); return top; };
  const tik = stilte(1); tik.set(new Float32Array(200).map((_, i) => 0.8 * Math.sin(i) * Math.exp(-i / 40)), 8000);
  assert.ok(kans(stilte(2)) < 0.2 && kans(tik) < 0.3, `stil ${kans(stilte(2))}, tik ${kans(tik)}`);
  for (const [w, x] of Object.entries(W)) assert.ok(kans(plak(stilte(0.5), x, stilte(0.5))) > 0.5, w);
  const t = performance.now(); for (let i = 0; i < 300; i++) st.kans(W.baa.subarray(0, BLOK)); return `${((performance.now() - t) / 300).toFixed(2)} ms per 32 ms`;
});
if (!fs.existsSync(OOR + 'modellen/ar.tzf.gz')) console.log('  het model is er niet (oor/haal-modellen.sh): de rest slaan we over');
else for (const kern of ['tinyasr-relaxed', 'tinyasr']) await proef(`echte beurten met ${kern}.wasm`, async () => {
  const o = { kaarten: kaartjes(), stem: st, hoor: await herkenner(kern) }, ms = [];
  const zeg = (x, verwacht) => { const u = beurt(o, plak(stilte(1), x, stilte(8)), { verwacht, reken: 0.1, seconden: 3 }); ms.push(...u.vragen.map((v) => v.ms)); return [u.soort, u.wie].join(' ').trim(); };
  const ZEGT = { baa: 'naam_baa', baa_man: 'naam_baa', alif: 'naam_alif', noen: 'naam_noen', raa: 'naam_raa', baab: 'woord_baab', qamar: 'woord_qamar' };
  for (const [w, id] of Object.entries(ZEGT)) for (const ander of ['naam_baa', 'naam_alif', 'naam_noen', 'naam_raa', 'woord_baab']) assert.equal(zeg(W[w], [ander]), id === ander ? 'goed ' + id : 'stem', `${w}, en gevraagd was ${ander}`);
  for (const w of ['baa', 'alif', 'baab']) for (const keer of [2, 4]) assert.equal(zeg(rek(W[w], keer), [ZEGT[w]]), 'goed ' + ZEGT[w], `${w}, ${keer} keer zo lang aangehouden`);
  for (const w of ['baa', 'alif', 'noen']) assert.equal(zeg(W[w], ['naam_alif', 'naam_noen', 'naam_baa']), `goed naam_${w}`, 'bootjes');
  assert.equal(zeg(stilte(1), ['naam_baa']), 'stil');
  return `rekenen: midden ${ms.sort((a, b) => a - b)[ms.length >> 1].toFixed(0)} ms, langst ${ms.at(-1).toFixed(0)} ms`;
});
console.log(mis ? `\n${mis} van de ${n} FOUT` : `\n${n} proeven goed`);
process.exit(mis ? 1 : 0);
