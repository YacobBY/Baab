#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Maakt de drie foto's van het spel in README.md opnieuw, uit het spel zelf. Doe dat als er iets te zien is dat er toen anders uitzag.
//   gereedschap/spel/bouw.sh  &&  node gereedschap/spel/leesmijfotos.mjs [map van een andere bouw] [--tegelijk 5] [--naar docs/beeld] [--proef tmp/leesmijfotos]
// Een nagedaan kind speelt alle vijf de hoofdstukjes (een kwartier; met --tegelijk 5 vier minuten). Op elk moment hieronder komt er een rijtje foto's in de proefmap, en daaruit gaat er
// een mee. Bekijk ze daarna zelf: knippert er net iemand, of is het licht net uit, zet dan achteraan het nummer van een andere, en draai het nog eens met --kies (dan speelt er niemand).
// Nodig: Playwright en ffmpeg. Laatste regel: FOTO'S GOED, of FOTO'S FOUT: <waarom>.
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { open, opties, wacht } from './besturing.mjs';
import { begin_bij, speel } from './speel.mjs';

// hoofdstukje, stap, de zin die dan klinkt ("" = zodra de stap begint), zoveel ms later, zoveel ms tussen twee foto's, en welke het wordt (0 = de eerste)
const LIJST = {
  'hoofdstuk1.png': [
    [1, 'titel', '', 1500, 600, 1],
    [1, 'sloep', 'roep_zijn_naam', 300, 150, 0],
    [1, 'baa_gieten', 'giet_hem_vol', 900, 150, 10],
    [1, 'bootje_baa', 'klank_baa', 100, 150, 2],
    [1, 'bord_lezen', 'baab_dat_is_een_deur', 300, 150, 2],
    [1, 'kijkje', '', 0, 350, 3]],                          // wat je door de poort ziet, als het verhaal al uit is
  'verhaal1-dag.png': [
    [2, 'raam', 'baba_mijn_deur', 100, 150, 1],
    [2, 'deur', 'hier_hoort_baa', 300, 250, 4],
    [3, 'rana_kast', 'baba_niet_van_de_leuning', 0, 70, 3],
    [3, 'fornuis', 'noen_geeft_een_hand', 300, 200, 4],
    [4, 'toeter_lang', 'hij_mist_zijn_streepje', 200, 120, 17],
    [4, 'hutbord', 'groet:rana:anaa_ranaa', 200, 150, 0]],
  'verhaal1-nacht.png': [
    [5, 'lucht_noen', 'nu_noen', 400, 110, 23],
    [5, 'boten', 'daar_komen_ze', 500, 200, 2],
    [5, 'bord', 'stuk_na', 200, 120, 10],
    [5, 'bord_lezen', '', 2400, 150, 1],                     // eerst vraagt Stip "Nu jij.", dan leest het kind, en dan staat de slagtand van licht er
    [5, 'dank', 'nabil_naab_dat_ben_ik', 400, 200, 2],
    [5, 'nacht', 'baba_eerst_slapen', 1500, 300, 6]],
};
const MAAT = '360x780@1.5', ERTUSSEN = 14;                  // een telefoon van nu; zo is elke kunstpixel precies twee bij twee beeldpunten

const WORTEL = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const { _: [map], tegelijk = 1, kies, naar = path.join(WORTEL, 'docs/beeld'), proef = path.join(WORTEL, 'tmp/leesmijfotos') } = opties(['tegelijk', 'naar', 'proef'], ['kies']);
const pad = ([nr, stap, zin], i) => path.join(proef, `${nr}-${stap}-${zin.replace(/\W+/g, '_') || 'begin'}-${String(i).padStart(2, '0')}.png`);
const af = new Set(), mis = [];

async function rijtje(spel, m) {
  af.add(m);
  await wacht(m[3]);
  for (let i = 0; i < m[5] + 4; i++) { await spel.foto(pad(m, i)); await wacht(m[4]); }      // nog een paar erna, om uit te kiezen
}

async function hoofdstukje(nr) {
  const wens = Object.values(LIJST).flat().filter((m) => m[0] === nr), spel = await open(map, { maat: MAAT, vraag: { oor: 'nep' } });
  let klaar = false, kijkt = null;
  try {
    await spel.begonnen();
    for (const m of wens.filter((q) => q[1] === 'titel')) await rijtje(spel, m);
    await begin_bij(spel, nr);
    kijkt = (async () => {
      while (!klaar) {
        const v = (await spel.stand())?.verhaal, m = v && wens.find((q) => !af.has(q) && q[1] === v.stap && (!q[2] || q[2] === v.zin));
        if (m) await rijtje(spel, m); else await wacht(40);
      }
    })();
    await speel(spel);
    for (const m of wens.filter((q) => q[1] === 'kijkje')) await rijtje(spel, m);
  } catch (e) { mis.push(`hoofdstukje ${nr}: ${e.message.split('\n')[0]}`); }
  klaar = true; await kijkt?.catch(() => {});
  await spel.sluit();
  for (const m of wens.filter((q) => !af.has(q))) mis.push(`hoofdstukje ${nr}: "${m[1]}" met "${m[2]}" kwam niet voorbij`);
  console.log(`hoofdstukje ${nr} is gespeeld`);
}

if (!kies) {
  fs.mkdirSync(proef, { recursive: true });
  const rij = [1, 2, 3, 4, 5];
  await Promise.all(Array.from({ length: +tegelijk }, async () => { while (rij.length) await hoofdstukje(rij.shift()); }));
}
if (!mis.length) for (const [naam, lijst] of Object.entries(LIJST)) {
  const uit = path.join(naar, naam), wit = `,pad=iw+${ERTUSSEN}:ih:0:0:white`;
  execFileSync('ffmpeg', ['-v', 'error', '-y', ...lijst.flatMap((m) => ['-i', pad(m, m[5])]), '-filter_complex',
    `${lijst.map((_, i) => `[${i}]format=rgb24${i < lijst.length - 1 ? wit : ''}[f${i}];`).join('')}${lijst.map((_, i) => `[f${i}]`).join('')}hstack=${lijst.length}`,
    '-frames:v', '1', '-compression_level', '100', '-pred', 'mixed', uit]);
  console.log(`${uit}: ${Math.round(fs.statSync(uit).size / 1000)} kB`);
}
console.log(mis.length ? `FOTO'S FOUT: ${mis.join('; ')}` : "FOTO'S GOED");
process.exit(mis.length ? 1 : 0);
