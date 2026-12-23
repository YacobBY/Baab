// SPDX-License-Identifier: GPL-3.0-or-later
// Opent een bouw in een browser zonder scherm, en is daar de vinger van het kind. Gebruikt door speel.mjs, maten.mjs en bezoek.mjs.  (Naar Leesspel.)
//   const spel = await open(map, { maat: '360x640' });   await spel.begonnen();   const s = await spel.stand();   await spel.tik([180, 320]);   await spel.sluit();
// Playwright: zet PLAYWRIGHT_PAD op de map node_modules/playwright als hij niet vanzelf gevonden wordt.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { createRequire } from 'node:module';
import { serveer, UIT } from './serveer.js';

const nodig = createRequire(import.meta.url);
const { chromium } = nodig([process.env.PLAYWRIGHT_PAD, path.join(os.homedir(), '.cache/leesspel/playwright')].find((p) => p && fs.existsSync(p)) || 'playwright');
export const wacht = (ms) => new Promise((ok) => { setTimeout(ok, ms); });
/** De processor tekent, nooit de grafische kaart: overal hetzelfde beeld, en niemand heeft er last van. */
const TEKENT = ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'];
for (const sein of ['SIGTERM', 'SIGINT', 'SIGHUP']) process.once(sein, () => process.exit(143));      // Playwright ruimt bij `exit` zijn browser op

/** De opdrachtregel: `_` = wat er zonder streepjes staat (de map van een bouw; anders die van bouw.sh zelf), --naam waarde, en --naam alleen voor wie in `vlaggen` staat. */
export function opties(namen = [], vlaggen = []) {
  const o = { _: [] }, a = process.argv.slice(2);
  while (a.length) {
    const w = a.shift(), naam = w.slice(2);
    if (!w.startsWith('--')) o._.push(w);
    else if (vlaggen.includes(naam)) o[naam] = true;
    else if (namen.includes(naam)) o[naam] = a.shift();
    else { console.error(`${w} ken ik niet; wel ${[...namen, ...vlaggen].map((n) => '--' + n).join(' ')}`); process.exit(2); }
  }
  o._[0] ??= UIT;
  return o;
}

/** '360x640' of '360x640@3' -> [breed, hoog, pixels per css-pixel] */
export const maten = (maat) => { const m = /^(\d+)x(\d+)(?:@([\d.]+))?$/.exec(maat); if (!m) throw new Error(`"${maat}" is geen maat; schrijf 360x640`); return [+m[1], +m[2], +(m[3] || 2)]; };

/**
 * maat    in css-pixels; vraag = wat er achter het vraagteken staat; traag = zoveel keer trager is de processor
 * koppen  false = een server als GitHub Pages: dan moet de service worker het doen; profiel = een map: dan onthoudt de browser wat er bewaard is
 */
export async function open(map, { maat = '360x640', vraag = {}, traag = 1, koppen = true, profiel = '' } = {}) {
  const site = /^https?:/.test(map);                         // geen map maar een adres: dan de echte site
  if (!site && !fs.existsSync(path.join(map, 'index.wasm'))) throw new Error(`in ${map} staat geen bouw; maak hem met gereedschap/spel/bouw.sh`);
  const [breed, hoog, dpr] = maten(maat), { srv, url } = site ? { srv: null, url: map.replace(/\/*$/, '/') } : await serveer({ map, koppen });
  const ctx = await chromium.launchPersistentContext(profiel, { headless: true, args: TEKENT, viewport: { width: breed, height: hoog }, screen: { width: breed, height: hoog }, deviceScaleFactor: dpr, hasTouch: true, isMobile: true });
  const page = ctx.pages()[0], cdp = await ctx.newCDPSession(page), fouten = [], regels = [];
  if (traag > 1) await cdp.send('Emulation.setCPUThrottlingRate', { rate: traag });
  page.on('console', (m) => { regels.push(m.text()); if (m.type() === 'error') fouten.push(`${m.text().trim()}${/^Failed to load/.test(m.text()) ? ' ' + m.location().url : ''}`); });
  page.on('pageerror', (e) => fouten.push(String(e)));
  page.on('crash', () => fouten.push('de pagina is omgevallen'));
  ctx.on('request', (r) => { if (!r.url().startsWith(url) && !/^(data|blob):/.test(r.url())) fouten.push('er gaat iets naar buiten: ' + r.url()); });      // het spel praat met niemand
  await page.goto(url + '?' + new URLSearchParams(vraag), { waitUntil: 'commit' });

  let plek = [0, 0];
  const raak = (type, p) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: p ? [{ x: p[0], y: p[1], radiusX: 9, radiusY: 9, force: 0.5 }] : [] }).catch(() => {});      // de browser ging dicht
  const spel = {
    page, ctx, srv, url, fouten, regels,
    /** Wat er nu te zien en te tikken is (docs/BOUW.md, "Stand"); null zolang Godot nog niet draait. */
    stand: () => page.evaluate(() => { const s = window.BaabBrug?.stand(); return s?.scherm ? s : null; }).catch(() => null),
    async tot(test, ms, wat) {
      for (const eind = Date.now() + ms; ; await wacht(100)) {
        const s = await spel.stand();
        if (s && test(s)) return s;
        if (fouten.length) throw new Error('fout in de console: ' + fouten[0]);
        if (Date.now() > eind) throw new Error(`na ${ms / 1000} tellen nog niet: ${wat}`);
      }
    },
    /** Het spel staat er, en het wachtvel van de pagina is weg. */
    async begonnen() { const s = await spel.tot((q) => q.scherm && !q.wisselt, 120000, 'het spel is begonnen'); await page.waitForSelector('#wacht', { state: 'detached' }); return s; },
    // De vinger, in css-pixels van het venster. Hij schuift zo'n 300 per tel en wacht niet op het spel: hapert het, dan komen er minder punten binnen, zoals op een echt toestel.
    async neer(p) { plek = p; await raak('touchStart', p); },
    async naar(p) {
      const van = plek, n = Math.max(1, Math.ceil(Math.hypot(p[0] - van[0], p[1] - van[1]) / 5));
      let laatst;
      for (let i = 1; i <= n; i++) { plek = [0, 1].map((k) => van[k] + (p[k] - van[k]) * i / n); laatst = raak('touchMove', plek); await wacht(16); }
      await laatst;
    },
    op: () => raak('touchEnd'),
    async tik(p) { await spel.neer(p); await wacht(70); await spel.op(); },
    foto: (pad) => page.screenshot({ path: pad }),
    async sluit() { await Promise.race([ctx.close(), wacht(5000)]); srv?.closeAllConnections(); srv?.close(); },
  };
  return spel;
}

/** Foto's met hun naam eronder op een vel, in de browser van `spel`. `schaal` = zo groot wordt een css-pixel; `rij` = zoveel naast elkaar. */
export async function vel(spel, fotos, pad, { schaal = 0.6, rij = 8 } = {}) {
  const page = await spel.ctx.newPage(), veilig = (t) => t.replace(/[<&]/g, (c) => `&#${c.charCodeAt(0)};`);
  const plaatjes = fotos.map(({ bestand, naam, breed }) => `<figure><img src="data:image/png;base64,${fs.readFileSync(bestand).toString('base64')}" width="${Math.round(breed * schaal)}"><figcaption>${veilig(naam)}</figcaption></figure>`);
  await page.setContent(`<!DOCTYPE html><meta name="viewport" content="width=device-width"><style>body { margin: 0; padding: 12px; background: #333; color: #fff; font: 13px/1.3 sans-serif; width: max-content }
    div { display: flex; gap: 12px; align-items: flex-start; margin-bottom: 12px } figure { margin: 0 } img { display: block } figcaption { padding-top: 4px; width: min-content; min-width: 100% }</style>
    ${plaatjes.map((p, i) => (i % rij === 0 ? '<div>' : '') + p + (i % rij === rij - 1 || i === plaatjes.length - 1 ? '</div>' : '')).join('')}`);
  await page.locator('body').screenshot({ path: pad });
  await page.close();
}
