#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Komt het geluid terug, en gaat er geen woord verloren? Midden in een zin pakt iets het geluid af (een telefoontje, een wekker), of klikt het kind weg en weer terug.
//   node gereedschap/spel/onderbroken.mjs [map van een bouw] [--in webkit]       een debug-bouw; webkit = de motor van Safari; firefox kan ook (andere-browser.mjs zegt wat je daarvoor nodig hebt)
// 1. een telefoontje dat voorbijgaat   2. een waarna het geluid pas bij een tik terugkomt   3. geluid dat nooit meer terugkomt: dan gaat het verhaal zonder verder
// 4. wegklikken en terugkomen          5. wegklikken, en bij terugkomst geeft het toestel het geluid pas na een tik
// 6. de verbinding met de opslag valt weg, zoals op een iPad die lang weg was: het spel moet daarna gewoon weer bewaren
// 7. hetzelfde, maar de browser zegt er niets van: dan merkt het spel het pas als het weer iets wil bewaren      8. en er komt geen nieuwe verbinding: dan herlaadt de pagina een keer
// Een echte iPhone doet dit nog net anders: dit doet het na met wat een browser er zelf over zegt. Laatste regel: ONDERBROKEN GOED, of ONDERBROKEN FOUT: <waarom>.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { createRequire } from 'node:module';
import { open, opties, wacht } from './besturing.mjs';
import { neemop } from './neemop.mjs';
import { begin_bij } from './speel.mjs';
import { serveer } from './serveer.js';

const { _: [map], in: naam = '' } = opties(['in']);
if (naam && process.platform === 'linux' && !process.env.BAAB_SCHERM) process.exit(spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1700x1300x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, BAAB_SCHERM: '1', LIBGL_ALWAYS_SOFTWARE: '1', MOZ_ENABLE_WAYLAND: '0' } }).status ?? 1);      // zie andere-browser.mjs
const EERST = 'baba_honderd_borden', DAN = 'baba_allemaal_donker', NOG_EEN = 'roep_je_letters_wakker';      // hoofdstukje 3: Baba zegt twee zinnen, dan Stip een
let band, spel, reden = '';
const moet = (goed, wat) => { if (!goed) throw new Error(wat); };
const wat = () => spel.page.evaluate(() => ({ geluid: BaabBand.ctx.state, t: BaabBand.ctx.currentTime }));
const zin = async () => (await spel.stand()).verhaal.zin;
/** Het toestel pakt het geluid af. `terug`: hoe het terugkomt: "vanzelf" (na het telefoontje), "tik" (pas als het kind iets aantikt), "nooit". */
const pak = () => spel.page.evaluate(() => { const c = BaabBand.ctx; c.echt ??= c.resume; c.resume = () => new Promise(() => {}); return c.suspend(); });
const geef = (vanzelf) => spel.page.evaluate((v) => { const c = BaabBand.ctx; c.resume = c.echt; return v ? c.resume() : null; }, vanzelf);
const beeld = (ja) => spel.page.evaluate((j) => { Object.defineProperty(document, 'visibilityState', { value: j ? 'visible' : 'hidden', configurable: true }); Object.defineProperty(document, 'hidden', { value: !j, configurable: true }); document.dispatchEvent(new Event('visibilitychange')); }, ja);

/** Houdt bij welke verbindingen met de opslag er zijn, om ze dicht te kunnen gooien. */
const vang = (p) => p.addInitScript(() => {
  window.BaabKasten = []; const echt = IDBFactory.prototype.open;
  IDBFactory.prototype.open = function (...a) { if (window.BaabKastStuk) throw new DOMException('de opslag is weg', 'UnknownError'); const v = echt.apply(this, a); v.addEventListener('success', () => BaabKasten.push(v.result)); return v; };
});
/** Wanneer het spel voor het laatst bewaarde, in ms, volgens wat er echt in de opslag staat. (Het getal `laatst` in het bestand zelf telt hele tellen: twee keer in een tel zie je daar niet.) */
const bewaard = () => spel.page.evaluate(() => new Promise((ok) => { const v = indexedDB.open('baab-opslag'); v.onsuccess = () => { const q = v.result.transaction('FILE_DATA').objectStore('FILE_DATA').get('/userfs/godot/app_userdata/Baab/baab.json'); q.onsuccess = () => { v.result.close(); ok(q.result ? +q.result.timestamp : 0); }; }; }));

const bewaart_weer = async (was, tellen) => { for (const eind = Date.now() + tellen * 1000; Date.now() < eind; await wacht(300)) if (await bewaard() > was) return true; return false; };
/** De browser gooit elke verbinding met de opslag dicht, en zegt dat wel of niet. */
const opslag_weg = (zegt) => spel.page.evaluate((z) => { for (const k of BaabKasten) { k.close(); if (z) k.dispatchEvent(new Event('close')); } }, zegt);

/** Dezelfde speler in een andere browser: genoeg om te kijken, te tikken en op te nemen. */
async function anders() {
  const browsers = createRequire(import.meta.url)([process.env.PLAYWRIGHT_PAD, path.join(os.homedir(), '.cache/leesspel/playwright')].find((p) => p && fs.existsSync(p)) || 'playwright'), { srv, url } = await serveer({ map });
  const browser = await browsers[naam].launch({ headless: process.platform !== 'linux' }), page = await (await browser.newContext({ viewport: { width: 360, height: 640 } })).newPage(), fouten = [];
  page.on('console', (m) => { if (m.type() === 'error' && !m.text().includes('glBlitFramebuffer')) fouten.push(m.text()); }); page.on('pageerror', (e) => fouten.push(String(e)));
  band = await neemop(page); await vang(page); await page.goto(url + '?oor=nep', { waitUntil: 'commit' });
  const s = {
    page, fouten, stand: () => null, tik: async ([x, y]) => { await page.mouse.move(x, y); await page.mouse.down(); await wacht(70); await page.mouse.up(); },
    async tot(test, ms, w) { for (const eind = Date.now() + ms; ; await wacht(60)) { const q = await s.stand(); if (q && test(q)) return q; if (fouten.length) throw new Error('fout in de console: ' + fouten[0]); if (Date.now() > eind) throw new Error('komt niet: ' + w); } },
    async begonnen() { await s.tot((q) => q.scherm && !q.wisselt, 120000, 'het spel is begonnen'); await page.waitForSelector('#wacht', { state: 'hidden' }); }, async sluit() { await browser.close(); srv.closeAllConnections(); srv.close(); },
  };
  return s;
}

/** Tot midden in de eerste zin van Baba. Een tik op de titel vooraf: anders mag er in een gewone browser nog niets klinken. */
async function begin() {
  spel = naam ? await anders() : await open(map, { maat: '360x640@0.75', vraag: { oor: 'nep' }, voor: async (p) => { band = await neemop(p); await vang(p); } });
  band.volg(spel);
  await spel.begonnen();
  const g = (await spel.stand()).knoppen.groot; await spel.tik([g[0] + g[2] / 2, g[1] + g[3] / 2]);      // "Voor grote mensen": daar begint geen verhaal
  await wacht(500);
  await begin_bij(spel, 3);
  await spel.tot((s) => s.verhaal?.zin === EERST, 40000, 'Baba praat');
  await wacht(700);
  moet((await wat()).geluid === 'running', 'er klinkt al niets voor het begint');
}

/** Klonken de zinnen helemaal, en om de beurt? */
async function heel(nr, kopie) {
  await spel.tot((s) => s.verhaal?.zin === NOG_EEN, 20000, 'het verhaal gaat verder');
  await wacht(1800); await band.klaar(kopie);
  const { log } = JSON.parse(fs.readFileSync(path.join(kopie, 'band.json'), 'utf8')), stemmen = [];
  for (const q of log) { if (q.soort === 'klinkt' && q.naam.startsWith('stem/')) stemmen.push({ ...q, tot: q.t + q.duur }); if (q.soort === 'stopt') { const s = stemmen.find((z) => z.nr === q.nr); if (s) s.tot = q.t; } }
  const rij = [EERST, DAN, NOG_EEN].map((i) => stemmen.find((s) => s.naam === 'stem/nl/' + i));
  rij.forEach((s, i) => {
    moet(s, `${nr}: zin ${i + 1} klonk niet`);
    moet(s.tot - s.t > s.duur - 0.1, `${nr}: van zin ${i + 1} klonk maar ${(s.tot - s.t).toFixed(1)} van de ${s.duur.toFixed(1)} tellen`);
    if (i) moet(s.t > rij[i - 1].tot - 0.05, `${nr}: zin ${i + 1} begon ${(rij[i - 1].tot - s.t).toFixed(1)} s te vroeg, door de vorige heen`);
  });
  const tegelijk = Math.max(...log.filter((q) => q.soort === 'klinkt').map((q) => log.filter((z) => z.soort === 'klinkt' && Math.abs(z.t - q.t) < 0.02).length));
  moet(tegelijk <= 3, `${nr}: er begonnen ${tegelijk} geluiden tegelijk`);
}

const klad = fs.mkdtempSync(path.join(os.tmpdir(), 'baab-onderbroken-'));
const proeven = {
  'een telefoontje': async () => {
    await pak(); await wacht(6000);
    moet(await zin() === EERST, 'het verhaal liep door terwijl er niets te horen was');
    await geef(true); await wacht(300); moet((await wat()).geluid === 'running', 'het geluid kwam niet terug');
  },
  'terug bij een tik': async () => {
    await pak(); await wacht(3000); await geef(false); await wacht(1500);
    moet(await zin() === EERST, 'het verhaal liep door terwijl er niets te horen was');
    await spel.tik([180, 200]); await wacht(500); moet((await wat()).geluid === 'running', 'een tik zette het geluid niet aan');
  },
  'het komt nooit terug': async () => {
    await pak(); await wacht(1000); await spel.tik([180, 200]);
    await spel.tot((s) => s.verhaal?.zin === NOG_EEN, 20000, 'het verhaal gaat zonder geluid verder');
    return true;
  },
  'wegklikken en terug': async () => {
    await beeld(false); await wacht(400); const a = await wat(); await wacht(4000); const b = await wat();
    moet(b.t - a.t < 0.05, 'het geluid liep door terwijl de app weg was'); moet(await zin() === EERST, 'het verhaal liep door terwijl de app weg was');
    await beeld(true); await wacht(400); moet((await wat()).geluid === 'running', 'het geluid kwam niet terug');
  },
  'wegklikken, en terug bij een tik': async () => {
    await beeld(false); await wacht(300); await spel.page.evaluate(() => { const c = BaabBand.ctx; c.echt ??= c.resume; c.resume = () => new Promise(() => {}); });
    await beeld(true); await wacht(3000); moet(await zin() === EERST, 'het verhaal liep door terwijl er niets te horen was');
    await geef(false); await spel.tik([180, 200]); await wacht(500); moet((await wat()).geluid === 'running', 'een tik zette het geluid niet aan');
  },
  'de opslag valt weg': async () => {
    const was = await bewaard(); moet(was > 0, 'er was nog niets bewaard');
    await opslag_weg(true); await wacht(3000);
    moet(await bewaard() > was, 'er wordt niets meer bewaard');
  },
  'de opslag valt weg, en niemand zegt het': async () => {
    const was = await bewaard(); await opslag_weg(false);
    await spel.page.evaluate(() => BaabBrug.meld('bewaar'));         // het spel wil weer iets bewaren, en merkt het nu pas. (Wachten tot het verhaal dat zelf doet duurt op een trage computer te lang)
    moet(await bewaart_weer(was, 12), 'er wordt niets meer bewaard');
    spel.fouten.splice(0, Infinity, ...spel.fouten.filter((f) => !f.includes('Failed to save IDB file system')));      // die eerste keer lukt het niet, en dat zegt de motor ook
  },
  'de opslag komt niet terug': async () => {
    const was = await bewaard(); await spel.page.evaluate(() => { window.BaabKastStuk = true; }); await opslag_weg(true);
    await spel.page.waitForFunction(() => window.BaabKasten && !window.BaabKastStuk, null, { timeout: 20000 }).catch(() => moet(false, 'de pagina herlaadt niet, en bewaart niets meer'));
    spel.fouten.length = 0; await spel.begonnen(); moet(await bewaard() >= was, 'wat er bewaard was is weg');
    const eerst = await bewaard(); await opslag_weg(true); moet(await bewaart_weer(eerst, 6), 'na het herladen bewaart het niet');
    return true;
  },
};
for (const [i, [w, f]] of Object.entries(proeven).entries()) {
  try { await begin(); if (!(await f())) await heel(w, path.join(klad, String(i))); console.log(`goed  ${w}`); } catch (e) { reden ||= `${w}: ${e.message.split('\n')[0]}`; console.log(`FOUT  ${w}: ${e.message.split('\n')[0]}`); }
  await band?.klaar(path.join(klad, String(i))).catch(() => {}); await spel?.sluit().catch(() => {});
}
fs.rmSync(klad, { recursive: true, force: true });
console.log(reden ? 'ONDERBROKEN FOUT: ' + reden : 'ONDERBROKEN GOED');
process.exit(reden ? 1 : 0);
