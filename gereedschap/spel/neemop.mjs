// SPDX-License-Identifier: GPL-3.0-or-later
// Neemt op wat er uit de luidsprekers komt terwijl het spel in de browser speelt, en schrijft op wanneer elk geluid begon en hoe het heet. `speel.mjs --geluid <map>` doet het:
//   const band = await neemop(page);   ... de pagina openen ...   band.volg(spel);   ... spelen ...   await band.klaar(map)
//     -> map/band.raw    vier sporen (48 kHz, of wat `hz` zegt) die precies gelijk lopen, 16 bits, om en om; 16384 is vol, dus ook wat te hard is staat er nog helemaal op
//          0 alles, zoals het naar de luidsprekers gaat   1 de stemmen   2 al het andere, zoals het onder een stem zakt   3 alleen de laag van de plek (de zee), voor dat zakken
//        map/band.json   { hz, sporen, log: [{ t, soort, ... }] }     t = s op de band
//          soort klinkt: { nr, naam, db, duur, toon, van }   stopt: { nr } = afgezet voor hij uit was   uit: { nr } = vanzelf uit   zegt: { tekst } = een regel "[proef] ..."
//          soort stand: waar het verhaal is: { scherm, plek, hoofdstuk, stap, wacht, wat, zin, oor }       soort klok: { wand } = de gewone klok, om te zien of de band achterliep
// De namen komen van kern/geluid.gd, dat ze in een debug-bouw opschrijft. Gemeten wordt er met gereedschap/geluid/meng.py.
import fs from 'node:fs';
import path from 'node:path';

const SPOREN = ['alles', 'stem', 'rest', 'laag'];

export async function neemop(page) {
  await page.addInitScript(() => {
    const T = window.BaabBand = { ctx: null, stukken: [], log: [] }, verbind = AudioNode.prototype.connect, voor = new WeakMap();
    let naam = null, bron = null, nr = 0, master = null, straks = [];
    const nu = () => T.ctx?.currentTime ?? 0, schrijf = (soort, wat) => T.log.push({ t: nu(), soort, ...wat });

    /** De vier sporen: elk een ingang, samen een knoop die alles bewaart. Alles in de draad van het geluid zelf, dus een traag beeld maakt geen gaten. */
    function maak(ctx) {
      T.ctx = ctx;
      const samen = ctx.createChannelMerger(4);
      T.in = [0, 1, 2, 3].map((k) => {
        const g = ctx.createGain(), s = ctx.createChannelSplitter(2);
        g.channelCount = 2; g.channelCountMode = 'explicit';
        verbind.call(g, s); verbind.call(s, samen, 0, k);
        return g;
      });
      const code = `registerProcessor('baab-band', class extends AudioWorkletProcessor {
        constructor() { super(); this.b = new Int16Array(4 * 4800); this.n = 0; this.van = -1; }
        process([x]) {
          if (this.van < 0) this.van = currentFrame;
          for (let i = 0; i < 128; i++) {
            for (let k = 0; k < 4; k++) this.b[4 * this.n + k] = Math.max(-32768, Math.min(32767, Math.round((x[k]?.[i] ?? 0) * 16384)));
            if (++this.n === 4800) { this.port.postMessage({ van: this.van, b: this.b.buffer }, [this.b.buffer]); this.b = new Int16Array(4 * 4800); this.n = 0; this.van = currentFrame + i + 1; }
          }
          return true;
        } });`;
      ctx.audioWorklet.addModule(URL.createObjectURL(new Blob([code], { type: 'text/javascript' }))).then(() => {
        const w = new AudioWorkletNode(ctx, 'baab-band', { channelCount: 4, channelCountMode: 'explicit', channelInterpretation: 'discrete' });
        w.port.onmessage = ({ data }) => T.stukken.push(data);
        verbind.call(samen, w); verbind.call(w, ctx.destination);      // er komt niets uit; zonder uitgang rekent de browser hem niet uit
      });
    }
    const tap = (ctx, k, knoop) => { if (ctx === T.ctx) verbind.call(knoop, T.in[k]); };

    // De kranen van de motor: elke bus is versterker -> solo -> demper. Die naar de luidspreker gaat is de hoofdkraan; wat daar rechtstreeks in gaat is een stem of de andere bus.
    AudioNode.prototype.connect = function (naar, ...rest) {
      const uit = verbind.call(this, naar, ...rest);
      if (naar instanceof AudioDestinationNode) {
        const eerste = this instanceof GainNode && voor.get(voor.get(this));
        if (eerste && !T.ctx) { master = eerste; maak(this.context); for (const [c, k] of straks.splice(0)) tap(c, 0, k); }
        if (T.ctx) tap(this.context, 0, this); else straks.push([this.context, this]);
      } else if (naar instanceof GainNode && this instanceof GainNode) {
        if (!voor.has(naar)) voor.set(naar, this);
        if (naar === master) tap(this.context, 2, this);
      } else if (naar instanceof GainNode && this instanceof ChannelMergerNode) {
        if (naar === master) tap(this.context, 1, this);
        else if (bron?.buffer?.duration > 14) tap(this.context, 3, this);      // zo lang is alleen een laag
      }
      return uit;
    };

    const maakBron = BaseAudioContext.prototype.createBufferSource;
    BaseAudioContext.prototype.createBufferSource = function () {
      const s = maakBron.call(this);
      if (this === T.ctx) { bron = s; s.baab = { nr: ++nr, ...naam }; naam = null; }
      return s;
    };
    const { start, stop } = AudioBufferSourceNode.prototype;
    AudioBufferSourceNode.prototype.start = function (wanneer, van = 0, ...rest) {
      if (this.baab) {
        const b = this.baab;
        b.loopt = true;
        schrijf('klinkt', { nr: b.nr, naam: b.naam ?? '?', db: b.db ?? 0, duur: this.buffer?.duration ?? 0, toon: this.playbackRate.value, van });
        this.addEventListener('ended', () => { if (b.loopt) schrijf('uit', { nr: b.nr }); b.loopt = false; });
      }
      return start.call(this, wanneer, van, ...rest);
    };
    AudioBufferSourceNode.prototype.stop = function (...a) {
      if (this.baab?.loopt) schrijf('stopt', { nr: this.baab.nr });
      if (this.baab) this.baab.loopt = false;
      return stop.apply(this, a);
    };

    const zeg = console.log;
    console.log = function (...a) {
      const m = /^\[(geluid|proef)\] (.*)/.exec(a.join(' '));
      if (m?.[1] === 'geluid') { const [, n, db] = /^(.*) (\S+)$/.exec(m[2]); naam = { naam: n, db: +db }; return; }
      if (m && !m[2].startsWith('vooruit')) schrijf('zegt', { tekst: m[2] });
      zeg.apply(console, a);
    };
    setInterval(() => schrijf('klok', { wand: performance.now() / 1000 }), 500);
  });

  const stukken = [], log = [];
  let klok = null, vorige = '';
  /** Haalt op wat er klaarligt; het geluid gaat als tekst, dat is hier vlug genoeg. */
  const haal = async () => {
    const u = await page.evaluate(async () => {
      const T = window.BaabBand, s = T.stukken.splice(0), log = T.log.splice(0);
      const b64 = await new Promise((ok) => { const f = new FileReader(); f.onload = () => ok(f.result.split(',')[1] ?? ''); f.readAsDataURL(new Blob(s.map((q) => q.b))); });
      return { van: s.map((q) => q.van), b64, log, hz: T.ctx?.sampleRate ?? 0 };
    }).catch(() => null);
    if (!u) return;
    const b = Buffer.from(u.b64, 'base64');
    u.van.forEach((van, i) => stukken.push({ van, b: b.subarray(i * 38400, (i + 1) * 38400) }));
    log.push(...u.log);
    band.hz = u.hz || band.hz;
  };
  const band = {
    hz: 48000,
    /** Schrijft bij elke stand die de proefspeler leest op waar het verhaal is, met de tijd van de band erbij. */
    volg(spel) {
      spel.stand = () => page.evaluate(() => { const s = window.BaabBrug?.stand(); return s?.scherm ? { ...s, t: window.BaabBand?.ctx?.currentTime ?? 0 } : null; }).then((s) => {
        if (!s) return s;
        const v = s.verhaal, nu = { scherm: s.scherm, plek: s.plek ?? '', hoofdstuk: v?.hoofdstuk ?? 0, stap: v?.stap ?? '', wacht: v?.wacht?.soort ?? '', wat: String(v?.wacht?.wat ?? ''), zin: v?.zin ?? '', oor: s.oor ?? '' }, k = JSON.stringify(nu);
        if (k !== vorige) { vorige = k; log.push({ t: s.t, soort: 'stand', ...nu }); }
        return s;
      }).catch(() => null);
      klok = setInterval(haal, 1000);
    },
    async klaar(map) {
      clearInterval(klok);
      await haal();
      fs.mkdirSync(map, { recursive: true });
      const eind = stukken.length ? stukken.at(-1).van + 4800 : 0, alles = Buffer.alloc(eind * 8);
      for (const { van, b } of stukken) b.copy(alles, van * 8);
      fs.writeFileSync(path.join(map, 'band.raw'), alles);
      log.sort((a, b) => a.t - b.t);
      fs.writeFileSync(path.join(map, 'band.json'), JSON.stringify({ hz: band.hz, sporen: SPOREN, log }));
      const k = log.filter((q) => q.soort === 'klok' && q.t > 0), [a, z] = [k[0], k.at(-1)];
      return { s: eind / band.hz, geluiden: log.filter((q) => q.soort === 'klinkt').length, achter: a && z ? (z.wand - a.wand) - (z.t - a.t) : 0 };
    },
  };
  return band;
}
