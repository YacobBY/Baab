#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// De proeven van het oor in de browser: de echte oor.js in Chromium, met een geluidsbestand als microfoon. Ongeveer twee minuten.
//   node oor/proef/proef.mjs                    alles
//   node oor/proef/proef.mjs laden traag        alleen de proeven met een van deze woorden in hun naam
//   node oor/proef/proef.mjs --open [poort]     alleen de server, om zelf te proberen (http://localhost:8793/proef/proef.html?laad)
// Nodig: oor/haal-modellen.sh gedraaid, en Playwright met Chromium (PLAYWRIGHT_PAD als het niet op de standaardplek staat).
import fs from 'node:fs'; import http from 'node:http'; import os from 'node:os'; import path from 'node:path'; import { createRequire } from 'node:module';
import { OOR, geluid, stilte, plak } from './kern.mjs';

const argv = process.argv.slice(2), filter = argv.filter((a) => !a.startsWith('--') && !/^\d+$/.test(a)), HZ = 16000;

// ------------------------------------------------------------------ het servertje: schrijft alles op wat er gevraagd wordt
const SOORT = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm' };
/** Een N keer trager toestel: na elke som wacht de werker tot er N keer zoveel tijd voorbij is. De rem van de browser zelf raakt alleen de pagina. */
const REM = (n) => `\nfor (const [k, f] of [[Herkenner, 'hoor'], [Stem, 'kans']]) { const oud = k.prototype[f]; k.prototype[f] = function (...a) { const t = performance.now(), u = oud.apply(this, a), tot = t + ${n} * (performance.now() - t); while (performance.now() < tot); return u; }; }\n`;
function serveer(poort = 0) {
  const o = { rem: 1, stuk: null, gevraagd: [] };         // stuk: (naam) => true = dat bestand komt niet
  const srv = http.createServer((v, uit) => {
    let bytes = 0;
    v.on('data', (d) => { bytes += d.length; });
    v.on('end', () => o.gevraagd.push({ wat: v.method, naam: v.url, bytes }));
    const naam = path.normalize(decodeURIComponent(v.url.split('?')[0])), pad = path.join(OOR, naam);
    if (!pad.startsWith(OOR) || !fs.existsSync(pad) || !fs.statSync(pad).isFile()) { uit.writeHead(404).end(); return; }
    if (o.stuk?.(naam)) { uit.writeHead(503).end(); return; }
    let data = fs.readFileSync(pad);
    if (o.rem > 1 && naam.endsWith('werker.js')) data = Buffer.concat([data, Buffer.from(REM(o.rem))]);
    uit.writeHead(200, { 'Content-Type': SOORT[path.extname(pad)] || 'application/octet-stream', 'Content-Length': data.length, 'Cache-Control': 'no-cache' }).end(data);
  });
  return new Promise((ok) => { srv.listen(poort, '127.0.0.1', () => ok({ o, url: `http://localhost:${srv.address().port}/proef/proef.html`, dicht: () => srv.close() })); });
}
if (argv.includes('--open')) { console.log((await serveer(+argv.find((a) => /^\d+$/.test(a)) || 8793)).url + '?laad'); await new Promise(() => {}); }

// ------------------------------------------------------------------ de browser
const nodig = createRequire(import.meta.url), { chromium } = nodig([process.env.PLAYWRIGHT_PAD, path.join(os.homedir(), '.cache/leesspel/playwright')].find((p) => p && fs.existsSync(p)) || 'playwright');
const map = fs.mkdtempSync(path.join(os.tmpdir(), 'oor-proef-')), srv = await serveer();
function schrijfWav(pad, x) {
  const b = Buffer.alloc(44 + 2 * x.length);
  b.write('RIFF', 0); b.writeUInt32LE(36 + 2 * x.length, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22);
  b.writeUInt32LE(HZ, 24); b.writeUInt32LE(2 * HZ, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(2 * x.length, 40);
  x.forEach((v, i) => b.writeInt16LE(Math.max(-32768, Math.min(32767, Math.round(v * 32767))), 44 + 2 * i));
  fs.writeFileSync(pad, b);
}
async function browser({ mic, mag = true, apparaat = true, profiel, vooraf }) {
  const args = [apparaat ? '--use-fake-device-for-media-stream' : '--disable-audio-input', '--use-fake-ui-for-media-stream' + (mag ? '' : '=deny')];
  if (mic) { const pad = path.join(map, `mic-${Math.random().toString(36).slice(2)}.wav`); schrijfWav(pad, mic); args.push(`--use-file-for-fake-audio-capture=${pad}%noloop`); }
  const ctx = await chromium.launchPersistentContext(path.join(map, profiel ?? 'gewoon'), { headless: true, args, viewport: { width: 360, height: 780 }, permissions: mag ? ['microphone'] : [] });
  const page = ctx.pages()[0] ?? await ctx.newPage(), fouten = [], buiten = [];
  page.on('console', (m) => { if (m.type() === 'error') fouten.push(m.text()); });
  page.on('pageerror', (e) => fouten.push('paginafout: ' + e.message));
  page.on('websocket', (w) => buiten.push('websocket ' + w.url()));
  ctx.on('request', (r) => { if (r.method() !== 'GET' || !/^(blob:|data:)/.test(r.url()) && !r.url().startsWith(srv.url.replace('/proef/proef.html', '/'))) buiten.push(`${r.method()} ${r.url()}`); });
  if (vooraf) await page.addInitScript(vooraf);
  return { ctx, page, fouten, buiten, cdp: await ctx.newCDPSession(page) };
}

// ------------------------------------------------------------------ de proeven
const W = Object.fromEntries(['baa', 'alif', 'baab', 'noen', 'raa', 'qamar', 'baa_man'].map((n) => [n, geluid(`${OOR}proef/wav/${n}.wav`)]));
/** Waar het woord in het bestand echt ophoudt (s): het laatste stukje van 10 ms dat boven een twintigste van het hardste uitkomt. */
const eind = (x) => { const n = 160, e = []; for (let i = 0; i + n <= x.length; i += n) e.push(Math.sqrt(x.subarray(i, i + n).reduce((s, v) => s + v * v, 0) / n)); const top = Math.max(...e); return (e.findLastIndex((v) => v > top / 20) + 1) * n / HZ; };
let mis = 0;
const eis = (ja, wat) => { if (!ja) throw new Error(wat); };
async function proef(naam, o, doe) {
  if (filter.length && !filter.some((f) => naam.includes(f))) return;
  Object.assign(srv.o, { rem: o.rem ?? 1, stuk: o.stuk ?? null, gevraagd: [] });
  const b = await browser(o), t0 = Date.now(), uit = await Promise.race([
    (async () => {
      await b.page.goto(srv.url + (o.adres ?? ''));
      await b.page.waitForFunction('window.staat', null, { timeout: 10000 });
      const zegt = await doe(b);
      if (!o.magFout) eis(!b.fouten.length, 'fouten in de console: ' + b.fouten.join(' | '));
      eis(!b.buiten.length, 'er ging iets naar buiten: ' + b.buiten.join(' '));
      const vreemd = srv.o.gevraagd.filter((v) => v.wat !== 'GET' || v.bytes);
      eis(!vreemd.length, 'er ging iets naar de server: ' + JSON.stringify(vreemd));
      return `  goed  ${naam.padEnd(46)} ${zegt ?? ''}`;
    })().catch((e) => { mis++; return `  FOUT  ${naam}  (${((Date.now() - t0) / 1000).toFixed(0)} s)\n        ${String(e.message || e).split('\n').slice(0, 5).join('\n        ')}${b.fouten.length ? '\n        console: ' + b.fouten.join(' | ').slice(0, 400) : ''}`; }),
    new Promise((ok) => { setTimeout(() => ok(null), 90000); })]);
  if (uit === null) { mis++; console.log(`  FOUT  ${naam}: niet klaar na 90 s`); } else console.log(uit);
  await b.ctx.close();
}
/** Laden, en dan de microfoon open. Het bestand begint te lopen als de microfoon opengaat. */
const klaar = (page) => page.evaluate(async () => { const t = performance.now(), k = tot('toestand', 60000, (m) => m.naam === 'klaar'); zeg('laad'); await k; const ms = performance.now() - t, m = tot('mic', 9000, (x) => x.stand !== 'vraagt'); zeg('mic'); return { ms, mic: (await m).stand }; });
const beurt = (page, verwacht, s) => page.evaluate(([v, t]) => beurt(v, t), [verwacht, s]);
const verberg = (page, weg) => page.evaluate((w) => { Object.defineProperty(document, 'hidden', { configurable: true, get: () => w }); document.dispatchEvent(new Event('visibilitychange')); }, weg);

try {
  await proef('van begin tot eind', { mic: plak(stilte(1.2), W.baa, stilte(2.5), W.qamar, stilte(9)) }, async ({ page }) => {
    const k = await klaar(page); eis(k.mic === 'mag', 'microfoon ' + k.mic);
    const a = await beurt(page, ['naam_baa']); eis(a.hoe === 'goed' && a.wie === 'naam_baa', 'baa: ' + JSON.stringify(a));
    const c = await beurt(page, ['naam_baa']); eis(c.hoe === 'stem' && c.wie === '', 'qamar in plaats van baa: ' + JSON.stringify(c));
    const d = await beurt(page, ['naam_baa'], 2); eis(d.hoe === 'stil', 'stilte: ' + JSON.stringify(d));
    const weg = page.evaluate(() => beurt(['naam_baa'])); await page.waitForTimeout(400); await verberg(page, true);
    const e = await weg; eis(e.hoe === 'weg', 'app weg: ' + JSON.stringify(e)); eis(await page.evaluate(() => binnenin().mic.weg), 'de microfoon bleef aan');
    await verberg(page, false);
    const f = await beurt(page, ['naam_baa'], 1); eis(f.hoe === 'stil' || f.hoe === 'goed', 'daarna gewoon verder: ' + JSON.stringify(f));
    return `geladen in ${(k.ms / 1000).toFixed(1)} s; baa na ${a.na} s, qamar na ${c.na} s`;
  });
  await proef('elke letter en elk woord', { mic: plak(stilte(1), ...['alif', 'noen', 'raa', 'baab', 'baa_man'].flatMap((n) => [W[n], stilte(2.2)])) }, async ({ page }) => {
    await klaar(page); const uit = [];
    for (const v of ['naam_alif', 'naam_noen', 'naam_raa', 'woord_baab', 'naam_baa']) { const u = await beurt(page, [v]); eis(u.hoe === 'goed' && u.wie === v, `${v}: ${JSON.stringify(u)}`); uit.push(`${v.split('_')[1]} ${u.na}`); }
    return uit.join('  ') + ' s';
  });
  await proef('bootjes: het oor kiest', { mic: plak(stilte(1), W.alif, stilte(2.2), W.baa, stilte(2.2), W.noen, stilte(3)) }, async ({ page }) => {
    await klaar(page); const l = ['naam_baa', 'naam_alif', 'naam_noen'], uit = [];
    for (let i = 0; i < 3; i++) uit.push((await beurt(page, l)).wie);
    eis(String(uit) === 'naam_alif,naam_baa,naam_noen', 'gekozen: ' + uit); return uit.join(' ');
  });
  await proef('nog niet geladen: elke stem telt', { mic: plak(stilte(1), W.qamar, stilte(3)), stuk: (n) => n.includes('ar.tzf'), profiel: 'zonder', magFout: true }, async ({ page }) => {
    const u = await page.evaluate(async () => { zeg('laad'); await new Promise((ok) => { setTimeout(ok, 700); }); const m = tot('mic'); zeg('mic'); await m; return { u: await beurt(['naam_baa']), stem: !!binnenin().werkers.stem?.klaar, taal: !!binnenin().werkers.taal?.klaar }; });
    eis(u.stem && !u.taal, 'geladen: ' + JSON.stringify(u)); eis(u.u.hoe === 'goed' && u.u.wie === 'naam_baa', JSON.stringify(u.u)); return `na ${u.u.na} s`;
  });
  await proef('ook de stemdetectie ontbreekt: op volume', { mic: plak(stilte(1), W.qamar, stilte(3)), stuk: (n) => n.includes('modellen/'), profiel: 'niets', magFout: true }, async ({ page }) => {
    const u = await page.evaluate(async () => { zeg('laad'); const m = tot('mic'); zeg('mic'); await m; return beurt(['naam_baa']); });
    eis(u.hoe === 'goed', JSON.stringify(u)); return `na ${u.na} s`;
  });
  await proef('het spel hoort zichzelf niet', { mic: plak(stilte(1), W.baa, stilte(.95), W.baa_man, stilte(3)) }, async ({ page }) => {
    await klaar(page);                                       // het eerste "baa" is het spel zelf, het tweede begint 0,3 tel nadat het zweeg: een vlug kind
    const u = await page.evaluate(async (stilNa) => { const { luister } = binnenin(); zeg('dicht', { ja: true }); const uit = beurt(['naam_baa']); await new Promise((ok) => { const kijk = setInterval(() => { if (luister.n * .032 > stilNa) { clearInterval(kijk); ok(); } }, 10); }); zeg('dicht', { ja: false }); const zweeg = luister.n; const r = await uit; return { ...r, stil: (luister.n - zweeg) * .032 }; }, 1 + eind(W.baa) + .65);
    eis(u.hoe === 'goed' && u.stil > .5, JSON.stringify(u)); return `antwoord ${u.stil.toFixed(2)} s nadat het spel zweeg`;
  });
  await proef('alleen het spel praat: dan blijft het stil', { mic: plak(stilte(1), W.baa, stilte(6)) }, async ({ page }) => {
    await klaar(page);
    const u = await page.evaluate(async () => { zeg('dicht', { ja: true }); const uit = beurt(['naam_baa'], 2); setTimeout(() => zeg('dicht', { ja: false }), 1900); return uit; });
    eis(u.hoe === 'stil', JSON.stringify(u));
  });
  for (const rem of [1, 4, 8]) await proef(`traag: ${rem} keer`, { rem, mic: plak(stilte(1), W.baa, stilte(2.6), W.baab, stilte(2.6), W.alif, stilte(2.6), W.baa_man, stilte(3)) }, async ({ page, cdp }) => {
    await klaar(page);
    if (rem > 1) await cdp.send('Emulation.setCPUThrottlingRate', { rate: rem });
    // Vanaf het echte eind van het woord in het bestand: het eerste harde blok op de pagina hoort bij het eerste harde stukje van de opname.
    await page.evaluate(() => { const { luister: l } = binnenin(), oud = l.blok.bind(l); window.hard = null; l.blok = (pcm, kans) => { const top = Math.max(...pcm.map(Math.abs)); if (window.hard === null && top > .02) window.hard = performance.now(); oud(pcm, kans); }; });
    const uit = [];
    for (const [w, v] of [['baa', 'naam_baa'], ['baab', 'woord_baab'], ['alif', 'naam_alif'], ['baa_man', 'naam_baa']]) {
      const begin = W[w].findIndex((x) => Math.abs(x) > .02) / HZ, u = await page.evaluate(async (x) => { window.hard = null; const r = await beurt([x]); return { ...r, van: window.hard, ms: binnenin().laatste?.ms }; }, v);
      eis(u.hoe === 'goed', `${w}: ${JSON.stringify(u)}`);
      uit.push({ w, s: (u.t - u.van) / 1000 - (eind(W[w]) - begin), ms: u.ms });
      await page.waitForTimeout(300);
    }
    // Het rekenen zelf hangt van deze computer af (en van wat er nog meer draait); wat eromheen zit niet. Doel: samen binnen 0,7 s op een gewone telefoon, zeg vier keer zo traag.
    const erom = Math.max(...uit.map((x) => x.s - (x.ms ?? 1400) / 1000));
    eis(erom < .35, 'te laat, los van het rekenen: ' + JSON.stringify(uit));
    return `na het eind van het woord: ${uit.map((x) => `${x.w} ${x.s.toFixed(2)} s (rekenen ${x.ms ?? 'te lang, dan telt de stem'}${x.ms ? ' ms' : ''})`).join(', ')}`;
  });
  await proef('uit de opslag, zonder net', { profiel: 'opslag', mic: plak(stilte(1), W.baa, stilte(3)) }, async ({ page }) => {
    await klaar(page); srv.o.gevraagd = [];
    srv.o.stuk = (n) => n.includes('modellen/') || n.includes('lib/');
    await page.reload(); await page.waitForFunction('window.staat');
    const k = await klaar(page), kas = await page.evaluate(async () => { const n = await caches.keys(), c = await caches.open('baab-oor'); return { n, wat: (await c.keys()).map((x) => x.url.split('/').pop().split('?')[0]).sort() }; });
    eis(!srv.o.gevraagd.some((v) => /modellen|\.wasm/.test(v.naam)), 'toch opgehaald'); eis(String(kas.n) === 'baab-oor' && kas.wat.length === 3, JSON.stringify(kas));
    return `${(k.ms / 1000).toFixed(1)} s; in de opslag: ${kas.wat.join(' ')}`;
  });
  const EIGENWIJS = (hz) => `{ const Echt = AudioContext; window.AudioContext = class extends Echt { constructor(o = {}) { super(o.sampleRate ? o : { sampleRate: ${hz} }); this.vast = !!o.sampleRate; } createMediaStreamSource(s) { if (this.vast) throw new DOMException('ander tempo', 'NotSupportedError'); return super.createMediaStreamSource(s); } }; }`;
  for (const hz of [48000, 44100]) await proef(`de microfoon geeft alleen ${hz} Hz`, { mic: plak(stilte(1), W.baa, stilte(3)), vooraf: EIGENWIJS(hz) }, async ({ page }) => { await klaar(page); const u = await beurt(page, ['naam_baa']); eis(u.hoe === 'goed', JSON.stringify(u)); eis(await page.evaluate(() => binnenin().mic.hz) === hz, 'ander tempo'); return `na ${u.na} s`; });
  await proef('de microfoon mag niet', { mag: false }, async ({ page }) => {
    const m = await page.evaluate(async () => { const x = tot('mic'); zeg('mic'); return [await x, await beurt(['naam_baa'])]; });
    eis(m[0].stand === 'nee' && m[0].waarom === 'geweigerd' && m[1].hoe === 'geen', JSON.stringify(m)); return JSON.stringify(m[0].waarom);
  });
  await proef('er is geen microfoon', { apparaat: false }, async ({ page }) => {
    const m = await page.evaluate(async () => { const x = tot('mic'); zeg('mic'); return [await x, await beurt(['naam_baa'])]; });
    eis(m[0].stand === 'nee' && m[1].hoe === 'geen', JSON.stringify(m)); return JSON.stringify(m[0].waarom);
  });
  /** Een klok die lange wachttijden tien keer zo vlug laat gaan. */
  const VLUG = '{ const echt = window.setTimeout; window.setTimeout = (f, ms, ...a) => echt(f, ms >= 60000 ? ms / 40 : ms >= 8000 ? ms / 10 : ms, ...a); }';
  await proef('niemand beantwoordt de vraag', { vooraf: VLUG + 'navigator.mediaDevices.getUserMedia = () => new Promise(() => {});' }, async ({ page }) => {
    const u = await page.evaluate(() => beurt(['naam_baa'])); eis(u.hoe === 'geen', JSON.stringify(u));
  });
  await proef('na een tijd gaat de microfoon dicht', { vooraf: VLUG, mic: stilte(20) }, async ({ page }) => {
    await page.evaluate(async () => { const x = tot('mic'); zeg('mic'); await x; await beurt(['naam_baa'], 1); });
    eis(!await page.evaluate(() => binnenin().mic.weg), 'meteen al dicht'); await page.waitForTimeout(3600); eis(await page.evaluate(() => binnenin().mic.weg), 'nog open');
  });
  await proef('stoppen, en de microfoon valt weg', { mic: stilte(20) }, async ({ page }) => {
    const u = await page.evaluate(async () => { const x = tot('mic'); zeg('mic'); await x; const a = beurt(['naam_baa']); setTimeout(() => zeg('stop'), 300); const eerste = (await a).hoe;
      navigator.mediaDevices.getUserMedia = () => Promise.reject(new DOMException('weg', 'NotFoundError')); const c = beurt(['naam_baa'], 20); setTimeout(() => binnenin().mic._stroom.getTracks()[0].stop(), 200); return [eerste, (await c).hoe]; });
    eis(String(u) === 'weg,geen', String(u));
  });
  await proef('een telefoontje: de microfoon is er, maar zwijgt', { mic: stilte(30) }, async ({ page }) => {
    const u = await page.evaluate(async () => { const x = tot('mic'); zeg('mic'); await x; Object.defineProperty(binnenin().mic, 'gedempt', { get: () => true }); return beurt(['naam_baa'], 5); });
    eis(u.hoe === 'geen', JSON.stringify(u));
  });
  await proef('de herkenner valt om, midden in een vraag', { mic: plak(stilte(1), W.qamar, stilte(3)), rem: 6, magFout: true }, async ({ page }) => {
    await klaar(page);
    const u = await page.evaluate(async () => { const { luister, werkers } = binnenin(), a = beurt(['naam_baa']); await new Promise((ok) => { const kijk = setInterval(() => { if (luister._bezig) { clearInterval(kijk); ok(); } }, 5); }); werkers.taal.w.onerror(new ErrorEvent('error', { message: 'nagedaan' })); const eerste = await a; return [eerste, !!binnenin().werkers.taal.klaar]; });
    eis(u[0].hoe === 'goed' && !u[1], JSON.stringify(u)); return 'dan telt de stem als goed';
  });
  await proef('het nagedane oor', { adres: '?oor=nep' }, async ({ page }) => {
    const u = await page.evaluate(async () => {
      const uit = [], doe = async (v, f) => { const a = beurt(v, .3); await 0; f?.(); const r = await a; uit.push(r.hoe + (r.wie && ':' + r.wie)); };
      zeg('laad'); const m = tot('mic'); zeg('mic'); uit.push((await m).stand, BaabNepOor.zeg('goed'));
      await doe(['naam_baa'], () => BaabNepOor.zeg('goed')); await doe(['naam_baa', 'naam_alif'], () => BaabNepOor.zeg('goed', 'naam_alif')); await doe(['naam_baa'], () => BaabNepOor.zeg('stem')); await doe(['naam_baa'], () => BaabNepOor.zeg('stil')); await doe(['naam_baa']);
      const t = performance.now(); zeg('dicht', { ja: true }); setTimeout(() => zeg('dicht', { ja: false }), 200); await doe(['naam_baa'], () => BaabNepOor.zeg('goed')); uit.push(performance.now() - t > 650); return uit;
    });
    eis(String(u) === 'mag,false,goed:naam_baa,goed:naam_alif,stem,stil,stil,goed:naam_baa,true', String(u));
  });
} finally { srv.dicht(); fs.rmSync(map, { recursive: true, force: true }); }
console.log(mis ? `\n${mis} FOUT` : '\nalles goed');
process.exit(mis ? 1 : 0);
