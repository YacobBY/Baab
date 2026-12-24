#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt het hoofdstukje in Firefox of in WebKit (waar Safari op draait), met een muis: dezelfde speler als speel.mjs, in een andere browser.
//   node gereedschap/spel/andere-browser.mjs [map van een bouw, of een adres] [--in firefox|webkit] [--maat 360x640] [--oor nep|geen|echt] [--stem <map>] [--foto <map>] [--adres "film=nee"] [--wachtspel] [--hoofdstuk 3] [--verder] [--zwijg] [--mis] [--door-elkaar 7]
//     --negeer glBlitFramebuffer      deze melding telt niet. WebKit op Linux geeft die bij elke bouw, ook bij een leeg beginscherm; op een Mac komt hij niet
// Nodig: die browser voor Playwright (npx playwright install firefox webkit) en op Linux xvfb-run: zonder scherm tekenen ze daar geen WebGL, dus dit maakt zelf
// een scherm dat je niet ziet. WebKit hier is niet Safari op een iPhone: geluid, microfoon en geheugen gaan daar anders. Laatste regel: SPEEL GOED, of SPEEL FOUT: <waarom>.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { createRequire } from 'node:module';
import { opties, maten, wacht, wachtspel } from './besturing.mjs';
import { mond } from './mond.mjs';
import { begin_bij, speel } from './speel.mjs';
import { serveer } from './serveer.js';

if (process.platform === 'linux' && !process.env.BAAB_SCHERM) process.exit(spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1700x1300x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, BAAB_SCHERM: '1', LIBGL_ALWAYS_SOFTWARE: '1', MOZ_ENABLE_WAYLAND: '0' } }).status ?? 1);
const browsers = createRequire(import.meta.url)([process.env.PLAYWRIGHT_PAD, path.join(os.homedir(), '.cache/leesspel/playwright')].find((p) => p && fs.existsSync(p)) || 'playwright');
const { _: [map], in: naam = 'firefox', maat = '360x640', oor = 'geen', stem = '', foto = '', adres = '', wachtspel: eerst, hoofdstuk, verder, zwijg, mis, 'door-elkaar': elkaar, negeer = '' } = opties(['in', 'maat', 'oor', 'stem', 'foto', 'adres', 'hoofdstuk', 'door-elkaar', 'negeer'], ['wachtspel', 'verder', 'zwijg', 'mis']), [breed, hoog, dpr] = maten(maat);
const { srv, url } = /^https?:/.test(map) ? { srv: null, url: map.replace(/\/*$/, '/') } : await serveer({ map });
const vos = { 'webgl.force-enabled': true, 'webgl.disable-fail-if-major-performance-caveat': true, 'media.navigator.streams.fake': true, 'media.navigator.permission.disabled': true, 'media.autoplay.default': 0 };
const browser = await browsers[naam].launch({ headless: process.platform !== 'linux', ...(naam === 'firefox' && { firefoxUserPrefs: vos }) });
const page = await (await browser.newContext({ viewport: { width: breed, height: hoog }, deviceScaleFactor: dpr })).newPage(), fouten = [], regels = [];
page.on('console', (m) => { regels.push(m.text()); if (m.type() === 'error' && !(negeer && m.text().includes(negeer))) fouten.push(m.text().trim()); });
page.on('pageerror', (e) => fouten.push(String(e)));
page.on('request', (r) => { if (!r.url().startsWith(url) && !/^(data|blob):/.test(r.url())) fouten.push('er gaat iets naar buiten: ' + r.url()); });
if (foto) fs.mkdirSync(foto, { recursive: true });
let plek = [0, 0], reden = '';
const roep = oor === 'echt' && await mond(page, stem);
const spel = {
  page, url, fouten, regels, roep,
  stand: () => page.evaluate(() => { const s = window.BaabBrug?.stand(); return s?.scherm ? s : null; }).catch(() => null),
  async tot(test, ms, wat) { for (const eind = Date.now() + ms; ; await wacht(100)) { const s = await spel.stand(); if (s && test(s)) return s; if (fouten.length) throw new Error('fout in de console: ' + fouten[0]); if (Date.now() > eind) throw new Error(`na ${ms / 1000} tellen nog niet: ${wat}`); } },
  async neer(p) { plek = p; await page.mouse.move(...p); await page.mouse.down(); },
  async naar(p) { const van = plek, n = Math.max(1, Math.ceil(Math.hypot(p[0] - van[0], p[1] - van[1]) / 5)); for (let i = 1; i <= n; i++) { plek = [0, 1].map((k) => van[k] + (p[k] - van[k]) * i / n); await page.mouse.move(...plek); await wacht(12); } },
  op: () => page.mouse.up(),
  async tik(p) { await spel.neer(p); await wacht(70); await spel.op(); },
  foto: (pad) => page.screenshot({ path: pad }),
};
try {
  const t0 = Date.now();
  await page.goto(`${url}?${new URLSearchParams({ ...(oor !== 'echt' && { oor }), ...Object.fromEntries(new URLSearchParams(adres)) })}`, { waitUntil: 'commit' });
  if (eerst) { const w = await wachtspel(page, spel.tik); console.log(`het spelletje op het wachtvel: ${w.tikken} tikken, ${w.thuis} lichtjes thuis, ${w.goud} letters goud; een tik wachtte hoogstens ${w.traagst} ms`); }
  await spel.tot((s) => s.scherm && !s.wisselt, 120000, 'het spel is begonnen');
  await page.waitForSelector('#wacht', { state: 'hidden' });                              // het wachtvel gaat rustig weg; tot dan ligt het nog over de deur
  console.log(`${naam} ${browser.version()}: de titel staat er na ${((Date.now() - t0) / 1000).toFixed(1)} s`);
  if (hoofdstuk) await begin_bij(spel, +hoofdstuk, oor);
  await speel(spel, { oor, foto, breed, verder, zwijg, mis, elkaar, zeg: console.log });
} catch (e) { reden = e.message.split('\n')[0]; if (foto) await spel.foto(path.join(foto, '999-FOUT.png')).catch(() => {}); }
await browser.close(); srv?.closeAllConnections(); srv?.close();
if (!reden && fouten.length) reden = fouten[0];
console.log(reden ? 'SPEEL FOUT: ' + reden : 'SPEEL GOED');
process.exit(reden ? 1 : 0);
