#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Hoe vlug en hoe licht is een bouw? In een browser zonder scherm, met het nagedane kind van speel.mjs. De getallen in docs/TECHNIEK.md komen hiervandaan.
//   node gereedschap/spel/meet.mjs laden <bouw> [nog een bouw ...] [--net 1.5,3,10] [--traag 1,4] [--keer 5]
//        hoe lang duurt het eerste bezoek tot het beginscherm er staat, en dan van de tik op de deur tot het kind binnen is? Leg de uitgave die online staat ernaast. De bouwen gaan
//        om de beurt, dan is het eerlijk als de computer ook iets anders doet; je krijgt het midden van alle keren. "rekent" is hoeveel de pagina zelf rekent tot het beginscherm er
//        staat: dat klopt ook op een drukke computer (alleen op Linux; kijk ernaar met --traag 1)
//   node gereedschap/spel/meet.mjs haperen <bouw> [--hoofdstuk 3] [--traag 4] [--grens 100] [--maat 360x640] [--oor nep|geen] [--zwijg] [--mis] [--vanaf <bestand>:<stap>] [--slot 0] [--tot <stap>]
//        elk beeld dat langer duurt dan de grens (ms), met wat er toen gebeurde. Zonder --hoofdstuk alles achter elkaar, zoals een kind het speelt. Neem een gewone bouw: een debug-bouw
//        is zelf al trager. Meteen naar een hoofdstukje kan alleen met een debug-bouw. --vanaf: begint waar speel.mjs --bewaar het bewaarde. --slot: na het hoofdstukje wacht het kind zoveel
//        tellen bij de knoppen, en speelt dan het volgende (tot --tot): met 0 zie je hoe het gaat als er nog niet alles klaarstaat. Vergelijk oud en nieuw altijd tegelijk, op dezelfde computer
//   node gereedschap/spel/meet.mjs geheugen <debug-bouw> [--lopen 40]
//        MB na elk hoofdstukje, en hoeveel dingen er in het spel hangen. --lopen: het kind loopt in hoofdstukje 3 zo vaak heen en weer; dan hoort er niets te groeien. Alleen op Linux
// Traag 4 = de processor doet er vier keer zo lang over: een gewone telefoon. Tekent de computer zonder grafische kaart, dan duurt elk beeld langer dan op een telefoon.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { open, opties, wacht } from './besturing.mjs';
import { begin_bij, speel } from './speel.mjs';

const o = opties(['net', 'traag', 'keer', 'hoofdstuk', 'grens', 'maat', 'oor', 'lopen', 'vanaf', 'slot', 'tot'], ['zwijg', 'mis']), [wat, ...bouwen] = o._, lijst = (t) => t.split(',').map(Number);
const midden = (l) => [...l].sort((a, b) => a - b)[Math.floor(l.length / 2)], op = ([x, y, b, h]) => [x + b / 2, y + h / 2], s1 = (ms) => (ms / 1000).toFixed(1);
/** De pagina schrijft elk beeld op: wanneer het begon en hoe lang het duurde. */
const kijkMee = (page) => page.addInitScript(() => {
  let was = performance.now(); window.__beelden = []; window.__regels = [];
  const f = () => { const nu = performance.now(); window.__beelden.push([was, nu - was]); was = nu; requestAnimationFrame(f); };
  requestAnimationFrame(f);
  const log = console.log.bind(console); console.log = (...a) => { window.__regels.push([performance.now(), a.join(' ')]); log(...a); };
});
const nu = (spel) => spel.page.evaluate(() => performance.now()), rij = (kolommen) => console.log(kolommen.map((k, i) => (i ? String(k).padStart(15) : String(k).padEnd(28))).join(''));

async function laden() {
  const uit = new Map();
  for (let keer = 0; keer < +(o.keer ?? 5); keer++) for (const net of lijst(o.net ?? '1.5,3,10')) for (const traag of lijst(o.traag ?? '1,4')) for (const bouw of bouwen) {
    const naam = `${net} MB, traag ${traag}  ${path.basename(bouw)}`, r = uit.get(naam) ?? { titel: [], rekent: [], binnen: [], lang: [], mb: [] };
    uit.set(naam, r);
    const profiel = fs.mkdtempSync(path.join(os.tmpdir(), 'baab-laden-')), spel = await open(bouw, { traag, net, profiel, vraag: { oor: 'geen', proef: 1 }, voor: kijkMee });
    await spel.begonnen();
    for (let i = 0; i < 40 && !spel.regels.some((q) => q.startsWith('[proef] titel ms=')); i++) await wacht(50);
    r.rekent.push(rekent(processen(profiel, 'renderer')));
    r.titel.push(+/ms=(\d+)/.exec(spel.regels.find((q) => q.startsWith('[proef] titel ms=')))[1]);
    r.mb.push(await spel.page.evaluate(() => performance.getEntriesByType('resource').filter((e) => !/(straks|verhaal\d)\.pck/.test(e.name)).reduce((n, e) => n + e.transferSize, 0) / 1e6));
    const van = await nu(spel);
    await spel.tik(op((await spel.stand()).knoppen.deur));
    await spel.tot((s) => s.scherm === 'wereld' && !s.wisselt && s.verhaal?.stap, 60000, 'het kind is binnen');
    r.binnen.push(await nu(spel) - van);
    r.lang.push(Math.max(...(await spel.page.evaluate(() => window.__beelden)).filter(([t]) => t > van).map(([, d]) => d)));
    await spel.sluit(); fs.rmSync(profiel, { recursive: true, force: true });
  }
  rij(['lijn per tel', 'MB vooraf', 'beginscherm s', 'rekent s', 'dan binnen s', 'langst beeld ms']);
  for (const [naam, r] of uit) rij([naam, midden(r.mb).toFixed(1), s1(midden(r.titel)), (midden(r.rekent) / 1000).toFixed(2), s1(midden(r.binnen)), Math.round(midden(r.lang))]);
}

async function haperen() {
  const { traag = 4, grens = 100, maat = '360x640', oor = 'nep', zwijg, mis, hoofdstuk, vanaf = '', slot, tot = '' } = o;
  const spel = await open(bouwen[0], { maat, traag: +traag, vraag: { oor, proef: 1 }, voor: kijkMee }), gebeurt = [];
  await spel.begonnen(); await wacht(1500);
  await spel.page.evaluate(() => {                                   // de proefspeler vraagt steeds hoe het ervoor staat. Dat doet een kind niet, dus wat dat kost telt niet mee
    const b = window.BaabBrug, vraag = b.stand; window.__vroeg = [];
    b.stand = (...a) => { const t = performance.now(), s = vraag.apply(b, a); window.__vroeg.push([t, performance.now() - t]); return s; };
  });
  let bezig = true, reden = '';
  const volg = (async () => {                                        // wat is er te zien, en wat klinkt er
    for (; bezig; await wacht(100)) {
      const s = await spel.stand(), v = s?.verhaal, t = await nu(spel).catch(() => 0);
      const wat = [v && `hoofdstukje ${v.hoofdstuk}`, s?.plek && v ? s.plek : s?.scherm, s?.wisselt && 'het doek is dicht', v?.stap, v?.wacht?.soort && `${v.wacht.soort} ${v.wacht.wat}`, v?.zin && `"${v.zin}"`].filter(Boolean).join(', ');
      if (wat !== gebeurt.at(-1)?.[1]) gebeurt.push([t, wat]);
    }
  })();
  const [, bestand, stap] = /^(.*):([^:]*)$/.exec(vanaf) ?? [], gegevens = bestand ? JSON.parse(fs.readFileSync(bestand, 'utf8'))[stap] : null;
  if (gegevens || hoofdstuk > 1) await begin_bij(spel, gegevens?.gebleven.hoofdstuk ?? +hoofdstuk, oor, gegevens);      // meteen erheen, zonder de deur: dat is niet klaargezet, dus de eerste beelden tellen niet mee
  const van = await nu(spel);
  try {
    await speel(spel, { oor, zwijg, mis, verder: !hoofdstuk && !gegevens, tot: slot === undefined ? tot : '' });
    if (slot !== undefined) {                                        // even kijken bij de knoppen, en dan verder
      await spel.tot((s) => s.knoppen?.verder && !s.wisselt, 60000, 'de knop verder');
      console.log(`${s1(await nu(spel) - van).padStart(8)} s de knoppen staan er`);
      await wacht(+slot * 1000); await spel.tik(op((await spel.stand()).knoppen.verder));
      await spel.tot((s) => s.verhaal?.stap && s.verhaal.stap !== 'klaar' && !s.wisselt, 60000, 'het volgende hoofdstukje');
      await speel(spel, { oor, zwijg, mis, tot });
    }
  } catch (e) { reden = e.message.split('\n')[0]; }
  await wacht(2500);
  const [beelden, regels, vroeg] = await spel.page.evaluate(() => [window.__beelden, window.__regels, window.__vroeg]);
  const mijn = beelden.filter(([t]) => t > van).map(([t, d]) => [t, d - vroeg.filter(([s]) => s >= t && s < t + d).reduce((som, [, q]) => som + q, 0)]), duur = mijn.map(([, d]) => d).sort((a, b) => a - b), lang = mijn.filter(([, d]) => d >= +grens);
  bezig = false; await volg;
  console.log(`${traag} keer zo traag, ${s1(beelden.at(-1)[0] - van)} s gespeeld: een beeld duurt ${duur[Math.floor(duur.length / 2)].toFixed(0)} ms, 1 op de 100 langer dan ${duur[Math.floor(duur.length * 0.99)].toFixed(0)} ms; ${lang.length} langer dan ${grens} ms${reden && '; FOUT: ' + reden}`);
  for (const [t, d] of lang) {
    const bij = gebeurt.filter(([s]) => s <= t + d + 30).at(-1)?.[1] ?? '', erbij = regels.filter(([s, q]) => s >= t - 5 && s <= t + d + 40 && q.startsWith('[proef]')).map(([, q]) => q.slice(8));
    console.log(`${s1(t - van).padStart(8)} s ${String(Math.round(d)).padStart(5)} ms  ${bij}${erbij.length ? `  (${erbij.join(' | ')})` : ''}`);
  }
  await spel.sluit();
}

const lees = (p) => { try { return fs.readFileSync(p, 'utf8'); } catch { return ''; } };
/** De processen van deze browser: `renderer` is de pagina zelf, `gpu-process` tekent. */
function processen(profiel, soort) {
  const alle = fs.readdirSync('/proc').filter((d) => /^\d+$/.test(d)).map((pid) => ({ pid, regel: lees(`/proc/${pid}/cmdline`), ouder: /^PPid:\s+(\d+)/m.exec(lees(`/proc/${pid}/status`))?.[1] }));
  const mijn = new Set(alle.filter((p) => p.regel.includes(profiel)).map((p) => p.pid));
  for (let n = -1; n !== mijn.size;) { n = mijn.size; for (const p of alle) if (mijn.has(p.ouder)) mijn.add(p.pid); }
  return alle.filter((p) => mijn.has(p.pid) && p.regel.includes('--type=' + soort)).map((p) => p.pid);
}
/** MB, zoals Linux het telt: wat twee processen delen telt half. */
const mb = (pids) => pids.reduce((n, pid) => n + (+/^Pss:\s+(\d+)/m.exec(lees(`/proc/${pid}/smaps_rollup`))?.[1] || 0) / 1024, 0);
/** Zoveel ms rekende de draad van de pagina al. Wie er nog meer op de computer bezig is telt niet mee. */
const rekent = (pids) => Math.max(0, ...pids.map((pid) => +lees(`/proc/${pid}/task/${pid}/schedstat`).split(' ')[0] / 1e6));

async function geheugen() {
  const profiel = fs.mkdtempSync(path.join(os.tmpdir(), 'baab-geheugen-')), spel = await open(bouwen[0], { maat: o.maat ?? '360x780@3', profiel, vraag: { oor: 'nep' } });
  const cdp = await spel.ctx.newCDPSession(spel.page);
  const meet = async (naam) => {
    await wacht(4000); await cdp.send('HeapProfiler.collectGarbage'); await wacht(300);
    const [pagina, tekenaar] = ['renderer', 'gpu-process'].map((soort) => mb(processen(profiel, soort))), g = (await spel.stand()).geheugen;
    if (!g) throw new Error('dit kan alleen met een debug-bouw');
    rij([naam, `${Math.round(pagina + tekenaar)} MB`, `${g.motor.toFixed(0)} MB`, `${g.beeld.toFixed(0)} MB`, g.dingen, g.knopen, g.wezen]);
  };
  rij(['', 'de browser', 'het spel', 'beeld', 'dingen', 'in beeld', 'losgeraakt']);
  await spel.begonnen(); await meet('het beginscherm');
  if (!o.lopen) for (const nr of [1, 2, 3, 4, 5]) { await begin_bij(spel, nr); await speel(spel); await meet(`hoofdstukje ${nr} is uit`); }
  else {
    await begin_bij(spel, 3); await speel(spel, { tot: 'ketel' }); await meet('het kind mag rondlopen');
    for (let i = 1; i <= +o.lopen; i++) {
      const naar = i % 2 ? 'plein' : 'werkplaats';
      for (const eind = Date.now() + 30000; ; await wacht(150)) {
        const s = await spel.stand(), k = s.knoppen[`uitgang:${naar}`];
        if (s.plek === naar && !s.wisselt) break;
        if (Date.now() > eind) throw new Error(`het kind komt niet op ${naar}`);
        if (k && !s.wisselt) { await spel.tik(op(k)); await wacht(1500); }
      }
      if (i % 20 === 0 || i === +o.lopen) await meet(`${i} keer een plek op`);
    }
  }
  await spel.sluit(); fs.rmSync(profiel, { recursive: true, force: true });
}

const doe = { laden, haperen, geheugen }[wat];
if (!doe || !bouwen.length) { console.error('zo:  node gereedschap/spel/meet.mjs laden|haperen|geheugen <map van een bouw>'); process.exit(2); }
await doe().then(() => process.exit(0), (e) => { console.log('MEET FOUT: ' + e.message.split('\n')[0]); process.exit(1); });
