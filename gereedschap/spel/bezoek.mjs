#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Komt het spel terug zonder internet, komt een nieuwe versie vanzelf, en gaat het goed als de andere pakketten (straks.pck: hoofdstukje 2 en verder, en dan verhaal2.pck en verder) er nog niet zijn?
//   node gereedschap/spel/bezoek.mjs [map van een bouw] [map met een nieuwere bouw] [--foto <map>]
// 1. het eerste bezoek; 2. nog eens, met de server uit; en met een tweede map: 3. de server is terug met de nieuwe versie; 4. die nog eens, met de server uit.
// Daarna, met een debug-bouw (alleen die kan meteen naar hoofdstukje 2), in een verse browser: 5. de lijn valt weg voor het tweede pakket er is, en komt later terug;
// 6. de lijn is traag, en het kind is er eerder: dan komt het vel met de lichtjes terug, en daarop is te spelen. Bij 1 tot en met 4 begint dan ook hoofdstukje 2 even,
// en het eerste hoofdstukje van elk volgend verhaal dat er is (6, 11, 16, 21, 26, 31).
// En 7. hoofdstukje 1 van begin tot eind, zonder dat het tweede pakket ooit komt: zo valt het op als het begin iets nodig heeft wat splits.py bij straks zette. Dat duurt drie minuten.
// En 8. een browser die niets mag bewaren, omdat een groot mens alle cookies dichtzette: dan speelt het spel ook, alleen weet het de volgende keer niets meer.
// Laatste regel: BEZOEK GOED, of BEZOEK FOUT: <waarom>.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { open, opties, wacht, wachtspel } from './besturing.mjs';
import { serveer } from './serveer.js';
import { speel } from './speel.mjs';

const { _: [map, nieuw], foto } = opties(['foto']), profiel = fs.mkdtempSync(path.join(os.tmpdir(), 'baab-bezoek-'));
const lijst = (m) => fs.readFileSync(path.join(m, 'bestanden.js'), 'utf8'), versie = (m) => /"index\.pck": "(\w+)"/.exec(lijst(m))[1], inTweeen = (m) => /STRAKS = \[?\{/.test(lijst(m)), verhalen = (m) => [...lijst(m).matchAll(/"naam": "verhaal(\d)\.pck"/g)].map((r) => +r[1]);
let spel, reden = '';
const moet = (goed, wat) => { if (!goed) throw new Error(wat); };
const uit = async (srv) => { srv.closeAllConnections(); await new Promise((ok) => { srv.close(ok); }); };
const plaatje = async (naam) => { if (foto) { fs.mkdirSync(foto, { recursive: true }); await spel.foto(path.join(foto, naam + '.png')); } };
/** Wacht op een regel in de console die zo begint. */
async function regel(begin, ms, wat) {
  for (const eind = Date.now() + ms; ; await wacht(50)) { const r = spel.regels.find((q) => q.startsWith(begin)); if (r) return r; moet(Date.now() < eind, wat); }
}
const naar = (nr) => spel.page.evaluate((n) => window.BaabBrug.meld('speel', { hoofdstuk: n }), nr), naar2 = () => naar(2);
const is_in = (nr, ms, naam) => spel.tot((s) => s.verhaal?.hoofdstuk === nr && s.verhaal.stap && s.verhaal.stap !== 'klaar' && !s.wisselt, ms, `${naam}: hoofdstukje ${nr} begint`), in2 = (ms, naam) => is_in(2, ms, naam);
const hetVel = () => spel.page.evaluate(() => { const w = document.getElementById('wacht'); return !!w && !w.hidden && !w.classList.contains('weg'); });
/** Het spel staat er. Welke versie is het, en waar kwam hij vandaan? Is het in tweeen, dan moet het tweede pakket er ook komen, en opengaan. */
async function bekijk(naam, m) {
  const t0 = Date.now(), { debug } = await spel.begonnen();
  const is = await spel.page.evaluate(async () => (await import('./bestanden.js')).GROOT['index.pck']), titel = ((Date.now() - t0) / 1000).toFixed(1);
  let vandaan = '';
  if (inTweeen(m)) {
    await regel('[proef] straks open', 40000, `${naam}: het tweede pakket komt niet`);
    const kwam = (n) => `, ${n}.pck ` + spel.regels.find((r) => new RegExp(`\\[proef\\] ${n} (uit|van)`).test(r)).split(' ').slice(2, -1).join(' ');
    vandaan = kwam('straks');
    for (const v of verhalen(m)) { await regel(`[proef] verhaal${v}`, 40000, `${naam}: het pakket van verhaal ${v} komt niet`); vandaan += kwam(`verhaal${v}`); }
  }
  vandaan = spel.regels.splice(0).filter((r) => r.includes('[proef] groot')).slice(-2).map((r) => r.split(' ').slice(2).join(' ')).join(', ') + vandaan;
  if (inTweeen(m) && debug) for (const nr of [2, ...verhalen(m).map((v) => 5 * v - 4)]) { await naar(nr); await is_in(nr, 20000, naam); vandaan += `; hoofdstukje ${nr} begint`; }
  console.log(`${naam}: de titel na ${titel} s; ${vandaan}`);
  moet(is === versie(m), `${naam}: er draait een andere versie`);
  return vandaan;
}
const zonderNet = async (naam, m) => {
  await spel.page.reload({ waitUntil: 'commit' });
  moet(!(await bekijk(naam, m)).includes('van het net'), `${naam}: er kwam iets van het net`);
  spel.fouten.splice(0);                       // de browser meldt zelf dat hij geen nieuwe sw.js kon halen
};
const vraag = { oor: 'geen', proef: 1 };
/** Alles ligt op het toestel. sw.js en de pagina zetten het klaar terwijl het spel al loopt. */
const bewaard = async () => {
  const klaar = () => spel.page.evaluate(async () => { const b = await import('./bestanden.js'), moet = [...Object.keys(b.GROOT), ...[b.STRAKS ?? []].flat().map((p) => p.naam)], er = (await (await caches.open('baab-bestanden')).keys()).map((k) => new URL(k.url).pathname.split('/').pop());
    return !!navigator.serviceWorker.controller && moet.every((n) => er.includes(n)); });
  for (let i = 0; !(await klaar()); i++) { moet(i < 150, 'na een halve minuut is nog niet alles bewaard'); await wacht(200); }
};

/** 5. Vlak voor de titel valt de lijn weg. Hoofdstukje 1 kan gewoon; hoofdstukje 2 komt later, en dat zegt Stip. Is de lijn terug, dan komt het vanzelf. */
async function lijnWeg(m) {
  spel = await open(m, { vraag });
  await regel('[proef] godot', 60000, 'de motor loopt niet');
  const { port } = spel.srv.address();
  await uit(spel.srv);
  if (!(await spel.begonnen()).debug) { console.log('geen debug-bouw: de lijn die wegvalt en de trage lijn zijn niet geprobeerd'); return false; }
  await naar2();
  for (const eind = Date.now() + 5000; !(await hetVel()); await wacht(50)) moet(Date.now() < eind, 'zonder lijn: het vel met de lichtjes komt niet');
  await wacht(700); await plaatje('zonder-lijn-wachten');
  const t0 = Date.now(), s = await spel.page.waitForSelector('#wacht', { state: 'hidden', timeout: 40000 }).then(() => spel.stand());
  await plaatje('zonder-lijn-daarna');
  moet(s.scherm === 'titel' && s.knoppen.deur, `zonder lijn: het kind staat niet voor de deur maar op ${s.scherm}`);
  console.log(`de lijn valt weg voor het tweede pakket er is: na ${((Date.now() - t0) / 1000).toFixed(1)} s staat het kind weer voor de deur`);
  spel.fouten.splice(0);
  const { srv } = await serveer({ map: m, poort: port });
  await regel('[proef] straks open', 70000, 'de lijn is terug, maar het tweede pakket komt niet');
  spel.fouten.splice(0);
  await naar2(); await in2(20000, 'de lijn is terug');
  console.log('de lijn is terug: het tweede pakket kwam vanzelf, en hoofdstukje 2 begint');
  await uit(srv); await spel.sluit();
  return true;
}
/** 6. Er komt een halve MB per tel binnen. Het kind wil meteen naar hoofdstukje 2, en speelt zolang met de lichtjes. */
async function trageLijn(m) {
  spel = await open(m, { vraag });
  await spel.page.evaluate(() => 0);
  const cdp = await spel.ctx.newCDPSession(spel.page);
  await regel('[proef] godot', 60000, 'de motor loopt niet');
  await cdp.send('Network.enable'); await cdp.send('Network.emulateNetworkConditions', { offline: false, latency: 40, downloadThroughput: 5e5, uploadThroughput: 5e5 });
  await spel.begonnen();
  await naar2();
  for (const eind = Date.now() + 5000; !(await hetVel()); await wacht(50)) moet(Date.now() < eind, 'trage lijn: het vel met de lichtjes komt niet');
  const t0 = Date.now(), w = await wachtspel(spel.page, spel.tik, { foto: foto && path.join(foto, 'trage-lijn-wachten.png') });
  await in2(20000, 'trage lijn');
  moet(w.tikken > 2 && w.thuis >= w.tikken / 2, `trage lijn: op het vel is niet te spelen (${JSON.stringify(w)})`);
  console.log(`een trage lijn: het kind speelt ${((Date.now() - t0) / 1000).toFixed(1)} s met de lichtjes (${w.tikken} tikken, ${w.thuis} thuis, ${w.goud} letters goud; een tik wachtte hoogstens ${w.traagst} ms), en dan begint hoofdstukje 2`);
  await plaatje('trage-lijn-daarna');
  moet(!spel.fouten.length, 'trage lijn: ' + spel.fouten[0]);
}
/** 7. Het tweede pakket komt nooit. Aan het eind wil het kind naar hoofdstukje 2, en dan staat het weer voor de deur. */
async function zonder(m) {
  spel = await open(m, { vraag: { ...vraag, oor: 'nep', straks: 'nee' } });
  await spel.begonnen();
  const { stappen } = await speel(spel, { verder: true }), weg = spel.regels.find((r) => /Geluid: '.*' is er niet|Platen: '.*' staat niet in/.test(r));
  moet(!weg, 'hoofdstukje 1 zonder het tweede pakket: ' + weg);
  moet((await spel.stand()).scherm === 'titel', 'hoofdstukje 1 zonder het tweede pakket: het kind staat daarna niet voor de deur');
  console.log(`hoofdstukje 1 zonder het tweede pakket: ${new Set(stappen.map((s) => s.stap)).size} stappen, en alles was er`);
}
/** 8. Zo zeggen Chrome en Firefox nee als alle cookies dicht zijn (nagekeken op 24 december 2026). */
async function nietsBewaren(m) {
  spel = await open(m, { vraag: { ...vraag, film: 'nee' }, voor: (page) => page.addInitScript(() => {
    const nee = () => { throw new DOMException('dit mag niet', 'SecurityError'); }, later = async () => nee();
    IDBFactory.prototype.open = nee; CacheStorage.prototype.open = later;
    ServiceWorkerContainer.prototype.register = later; ServiceWorkerContainer.prototype.getRegistration = later;
    window.BroadcastChannel = class { constructor() { nee(); } };
    Object.defineProperty(window, 'sessionStorage', { get: nee });
  }) });
  await spel.begonnen();
  const { knoppen: { deur: [x, y, b, h] } } = await spel.tot((s) => s.knoppen?.deur && !s.wisselt, 20000, 'niets bewaren: de deur');
  await wacht(500); await spel.tik([x + b / 2, y + h / 2]);
  await spel.tot((s) => s.verhaal?.stap && !s.wisselt, 30000, 'niets bewaren: het verhaal begint');
  console.log('een browser die niets mag bewaren: het verhaal begint');
}
try {
  spel = await open(map, { profiel, vraag });
  await bekijk('eerste bezoek', map);
  await bewaard();
  const { port } = spel.srv.address();
  await uit(spel.srv);
  await zonderNet('zonder internet', map);
  if (nieuw) {
    const { srv } = await serveer({ map: nieuw, poort: port });
    await spel.page.reload({ waitUntil: 'commit' });
    await bekijk('nieuwe versie', nieuw);
    await bewaard();
    await uit(srv);
    await zonderNet('nieuwe versie zonder internet', nieuw);
  }
  await spel.sluit();
  await nietsBewaren(nieuw ?? map);
  await spel.sluit();
  if (inTweeen(nieuw ?? map)) {
    if (await lijnWeg(nieuw ?? map)) await trageLijn(nieuw ?? map);
    await spel.sluit();
    await zonder(nieuw ?? map);
  }
} catch (e) { reden = e.message.split('\n')[0]; await plaatje('FOUT').catch(() => {}); }
await spel?.sluit();
fs.rmSync(profiel, { recursive: true, force: true });
console.log(reden ? 'BEZOEK FOUT: ' + reden : 'BEZOEK GOED');
process.exit(reden ? 1 : 0);
