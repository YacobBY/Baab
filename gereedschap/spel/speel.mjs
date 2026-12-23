#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt een hoofdstukje van begin tot eind in een browser zonder scherm, als een kind: tikken, schrijven met een vinger, en roepen naar een nagedaan oor.
//   gereedschap/spel/bouw.sh  &&  node gereedschap/spel/speel.mjs [map van een andere bouw, of het adres van de site] [opties]
//     --maat 360x640     zo groot is het toestel, in css-pixels; 480x640 is een staande tablet; 360x780@3 = drie pixels per css-pixel (anders twee)
//     --oor nep|geen|echt   nep: het kind roept, en het nagedane oor hoort het. geen: er is geen microfoon. echt: het kind roept met de opnames van het spel, en het
//                        echte oor luistert (mond.mjs)      --stem <map>   daar staan andere opnames in: baa.wav, alif.wav, ...
//     --zwijg            het kind zegt niets
//     --mis              het kind doet steeds eerst iets anders: het tikt ergens anders, trekt een streep dwars door de letter, zet het puntje aan de verkeerde kant, en
//                        roept iets dat het oor niet kent
//     --foto <map>       een foto van elke stap, en alles bij elkaar op vel.png
//     --traag 4          een toestel dat vier keer zo traag is        --net 1     er komt maar 1 MB per tel binnen
//     --wachtspel        het kind speelt eerst het spelletje op het wachtvel, tot het spel er is
//     --tot <stap>       stop zodra het verhaal bij die stap is        --adres "rust=1"     wat er verder achter het vraagteken staat
// Wat er moet gebeuren leest hij uit BaabBrug.stand() (docs/BOUW.md, "Stand"). Begint er geen verhaal, dan tikt hij op `deur`. Het hoofdstukje is uit als `verhaal`
// weer weg is, als zijn stap "klaar" heet, of als er een ander hoofdstukje begint. Een zin telt als `verhaal.zin` verandert.
// Hij stopt bij elke fout in de console, als er 60 tellen niets verandert, en als iets waar het kind op moet tikken kleiner is dan 44 css-pixels.
// Laatste regel: SPEEL GOED, of SPEEL FOUT: <waarom>.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { open, opties, vel, maten, wacht, wachtspel } from './besturing.mjs';
import { gehoord, mond } from './mond.mjs';

const STIL_MS = 60000, KLEINST = 44, BLIJFT_MS = 180000;
const midden = ([x, y, b, h]) => [x + b / 2, y + h / 2], ver = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1]), s1 = (ms) => (ms / 1000).toFixed(1);

/** De naam onder `knoppen` van iets uit het verhaal. In de wereld staat er ding: of dier: voor. */
const vind = (knoppen, wat) => [wat, ...Object.keys(knoppen)].find((n) => knoppen[n] && n.split(':').pop() === wat);

/** Midden erop, of ernaast als daar iets anders overheen ligt. */
function raakpunt(knoppen, naam) {
  const [x, y, b, h] = knoppen[naam], punten = [0, -0.3, 0.3].flatMap((dy) => [0, -0.3, 0.3].map((dx) => [x + b * (0.5 + dx), y + h * (0.5 + dy)]));
  const andere = Object.entries(knoppen).filter(([n, r]) => n !== naam && !(r[0] <= x && r[1] <= y && r[0] + r[2] >= x + b && r[1] + r[3] >= y + h)).map(([, r]) => r);
  return punten.find((p) => !andere.some((r) => p[0] > r[0] && p[0] < r[0] + r[2] && p[1] > r[1] && p[1] < r[1] + r[3])) || punten[0];
}

/** Speelt door tot het hoofdstukje uit is, of tot de stap `tot`. Geeft { stappen: [{ stap, soort, wat, ms }], zinnen, fotos }. */
export async function speel(spel, { oor = 'nep', zwijg = false, mis = false, tot = '', foto = '', breed = 360, zeg = () => {} } = {}) {
  const t0 = Date.now(), stappen = [], zinnen = [], fotos = [], eerst = new Set();      // eerst: waar dit kind al iets anders deed
  let vorige = '', sinds = t0, hoofdstuk = null, halen = [];
  spel.page.on('domcontentloaded', () => spel.fouten.push('de pagina begon opnieuw'));

  const kijk = async () => {
    const s = await spel.stand() ?? {}, v = s.verhaal?.stap ? s.verhaal : null, nu = Date.now(), k = s.knoppen ?? {};
    if (spel.fouten.length) throw new Error('fout in de console: ' + spel.fouten[0]);
    const kern = JSON.stringify([s.scherm, s.blad, v?.hoofdstuk, v?.stap, v?.wacht, v?.zin, k.pen_van, k.pen_naar]), stap = stappen.at(-1), soort = v?.wacht?.soort ?? '', wat = soort && v.wacht.wat;
    if (kern !== vorige) { vorige = kern; sinds = nu; }
    const waar = `stap "${v?.stap ?? s.scherm}", wacht op ${soort ? `${soort} "${wat}"` : 'niets'}; te tikken: ${Object.keys(k).join(' ') || 'niets'}`;
    if (nu - sinds > STIL_MS) throw new Error(`er verandert 60 tellen niets. ${waar}`);
    if (v?.zin && v.zin !== zinnen.at(-1)) zinnen.push(v.zin);
    if (v && (!stap || stap.stap !== v.stap || stap.soort !== soort || stap.wat !== wat)) {
      if (stap) stap.ms = nu - stap.t;
      stappen.push({ stap: v.stap, soort, wat, t: nu, ms: 0 }); halen = [];
      zeg(`${s1(nu - t0).padStart(6)} s  ${v.stap}${soort ? `: ${soort} ${wat}` : ''}`);
    } else if (stap) { stap.ms = nu - stap.t; if (soort && stap.ms > BLIJFT_MS) throw new Error(`deze stap lukt maar niet. ${waar}`); }
    return { ...s, knoppen: k, v, soort, wat };
  };
  /** Wacht tot het verhaal iets anders wil, hoogstens zo lang. */
  const anders = async (ms) => { const n = stappen.length; for (const eind = Date.now() + ms; Date.now() < eind && stappen.length === n; await wacht(80)) await kijk(); return stappen.length > n; };
  const plaatje = async (naam) => {
    if (!foto) return;
    const bestand = path.join(foto, `${String(fotos.length + 1).padStart(3, '0')}-${naam.replace(/\W+/g, '-')}.png`);
    await spel.foto(bestand); fotos.push({ bestand, naam, breed });
  };
  /** Schuift het nog, dan wacht een kind even. */
  const ligtStil = async (wat) => {
    for (let oud = '', i = 0; i < 40; i++, await wacht(60)) { const s = await kijk(), n = vind(s.knoppen, wat), nu = n && String(s.knoppen[n].map(Math.round)); if (nu && nu === oud) return [s.knoppen, n]; oud = nu; }
    const s = await kijk(); return [s.knoppen, vind(s.knoppen, wat)];
  };

  const doe = {
    async tik(s) {
      if (mis && !eerst.has(s.v?.stap)) {
        eerst.add(s.v?.stap);
        const rond = Object.entries(s.knoppen).filter(([n]) => n.includes(':') && n !== vind(s.knoppen, s.wat)).slice(0, 2).map(([n]) => raakpunt(s.knoppen, n));
        for (const p of [...rond, [breed * 0.5, breed * 1.1]]) { await spel.tik(p); if (await anders(1500)) return; }
      }
      const [knoppen, naam] = await ligtStil(s.wat);
      if (!naam) { await wacht(200); return; }                       // nog niet in beeld
      const [, , b, h] = knoppen[naam];
      if (Math.min(b, h) < KLEINST) throw new Error(`"${naam}" is ${Math.round(b)} x ${Math.round(h)} css-pixels; dat moet minstens ${KLEINST} x ${KLEINST} zijn`);
      const p = raakpunt(knoppen, naam), ligt = await spel.page.evaluate(([x, y]) => document.elementFromPoint(x, y)?.closest('[id]')?.id, p);
      if (ligt !== 'canvas') throw new Error(`over "${naam}" ligt iets van de pagina: #${ligt}`);
      await spel.tik(p);
      await anders(4000);
    },
    /** Een haal. Loopt de streek daarna gewoon door, dan blijft de vinger op het glas. */
    async schrijf(s) {
      if (!s.knoppen.pen_van) { await wacht(100); return; }
      let van = midden(s.knoppen.pen_van), naar = midden(s.knoppen.pen_naar);
      const stip = ver(van, naar) < 10, sleutel = `${s.v.stap} ${s.wat} ${stip ? 'stip' : 'romp'}`;
      if (mis && !eerst.has(sleutel)) {
        eerst.add(sleutel);
        const romp = halen.flat();
        if (!stip) { const l = ver(van, naar), dwars = [(naar[1] - van[1]) / l * 50, (van[0] - naar[0]) / l * 50]; await spel.neer([van[0] - dwars[0], van[1] - dwars[1]]); await spel.naar([van[0] + dwars[0], van[1] + dwars[1]]); await spel.op(); }
        else if (romp.length) {                                      // aan de andere kant van de romp: onder wordt boven, en andersom
          const bij = romp.reduce((a, b) => (Math.abs(a[0] - van[0]) < Math.abs(b[0] - van[0]) ? a : b));
          await spel.tik([van[0], Math.min(2 * bij[1] - van[1], Math.max(...romp.map((p) => p[1])) + 25)]);
        }
        await plaatje(`${s.v.stap} mis`);
        await anders(2500);
        return;
      }
      halen.push([van]);
      await spel.neer(van);
      if (stip) await wacht(70);
      else for (let k = s.knoppen; ;) {
        for (const n of Object.keys(k).filter((q) => /^pen_\d+$/.test(q)).sort((a, b) => a.slice(4) - b.slice(4))) await spel.naar(midden(k[n]));      // de punten onderweg
        await spel.naar(naar); halen.at(-1).push(naar);
        await wacht(60);
        const t = await kijk(); k = t.knoppen;
        if (t.soort !== 'schrijf' || !k.pen_van) break;
        const [v2, n2] = [midden(k.pen_van), midden(k.pen_naar)];
        if (ver(v2, naar) > 70 || ver(v2, n2) < 10 || ver(v2, van) < 3) break;      // een nieuwe streek, een puntje, of het spel zag deze haal niet
        van = v2; naar = n2;
        await spel.naar(van);
      }
      await spel.op();
      await wacht(150);
      if (!(await kijk()).knoppen.pen_van) await plaatje(`${s.v.stap} geschreven`);
    },
    async roep(s) {
      const hoe = zwijg ? 'stil' : mis && !eerst.has(s.v.stap) ? 'stem' : 'goed';
      await wacht(500);
      if (oor === 'nep') await spel.page.evaluate((h) => window.BaabNepOor?.zeg(h), hoe);
      if (oor === 'echt' && hoe !== 'stil') await spel.roep(hoe === 'stem' ? 'noen' : s.wat);
      if (await anders(oor === 'echt' ? 1800 : 3000)) eerst.add(s.v.stap);      // niet gehoord? Dan roept een kind het gewoon nog eens
    },
  };

  for (let gefotografeerd = 0; ;) {
    const s = await kijk();
    if (s.v) hoofdstuk ??= s.v.hoofdstuk;
    if (s.scherm && hoofdstuk !== null && (!s.v || s.v.hoofdstuk !== hoofdstuk || s.v.stap === 'klaar') || tot && s.v?.stap === tot) { await wacht(500); await plaatje(tot || 'klaar'); break; }
    if (stappen.length > gefotografeerd) { gefotografeerd = stappen.length; if (foto) { await anders(500); const t = stappen.at(-1); gefotografeerd = stappen.length; await plaatje([t.stap, t.soort, t.wat].join(' ').trim()); } continue; }
    if (s.wisselt) await wacht(80);
    else if (!s.v) { if (s.scherm === 'titel' && s.knoppen.deur) { if (foto && !fotos.length) await plaatje('titel'); await doe.tik({ ...s, wat: s.knoppen.mic ? 'mic' : 'deur' }); } else await wacht(100); }
    else if (doe[s.soort]) await doe[s.soort](s);
    else await wacht(80);
  }
  if (oor === 'echt' && !zwijg) {
    const oren = await gehoord(spel.page), wat = oren.filter((b) => b.soort === 'oor.uitslag').map((b) => b.hoe), keer = new Set(stappen.filter((t) => t.soort === 'roep').map((t) => t.stap)).size;
    zeg(`het echte oor vond: ${wat.join(', ') || 'niets'}`);
    if (!keer) throw new Error('er werd nooit geluisterd: ' + JSON.stringify(oren.filter((b) => !/laadt/.test(b.naam)).slice(0, 6)));
    if (wat.filter((h) => h === 'goed').length < keer) throw new Error(`het kind riep in ${keer} stappen het goede; het oor vond: ${wat.join(', ')}`);
  }
  return { stappen, zinnen, fotos };
}

async function begin() {
  const o = opties(['maat', 'oor', 'stem', 'foto', 'traag', 'net', 'tot', 'adres'], ['zwijg', 'mis', 'wachtspel']), { _: [map], maat = '360x640', oor = 'nep', stem = '', zwijg, mis, tot, traag = 1, net = 0, adres = '' } = o, foto = o.foto && path.resolve(o.foto);
  if (foto) { fs.mkdirSync(foto, { recursive: true }); for (const f of fs.readdirSync(foto)) if (/^(\d{3}-.*|vel)\.png$/.test(f)) fs.rmSync(path.join(foto, f)); }
  let spel = null, uit = null, reden = '';
  try {
    const breed = maten(maat)[0], t0 = Date.now();
    let roep;
    spel = await open(map, { maat, traag: +traag, net: +net, vraag: { ...(oor !== 'echt' && { oor }), ...Object.fromEntries(new URLSearchParams(adres)) }, voor: async (page) => { if (oor === 'echt') roep = await mond(page, stem); } });
    spel.roep = roep;
    if (o.wachtspel) {
      const w = await wachtspel(spel.page, spel.tik, { foto: foto && path.join(foto, '000-wachtspel.png') });
      console.log(`het spelletje op het wachtvel: ${w.tikken} tikken, ${w.thuis} lichtjes thuis, ${w.goud} letters goud; een tik wachtte hoogstens ${w.traagst} ms`);
      if (w.tikken > 4 && w.thuis < w.tikken / 2) throw new Error('de lichtjes op het wachtvel vliegen niet naar hun letter');
    }
    await spel.begonnen();
    console.log(`de titel staat er na ${s1(Date.now() - t0)} s`);
    uit = await speel(spel, { oor, zwijg, mis, tot, foto, breed, zeg: console.log });
    const per = new Map();
    for (const { stap, soort, ms } of uit.stappen) { const p = per.get(stap) ?? { verhaal: 0, kind: 0 }; p[soort ? 'kind' : 'verhaal'] += ms; per.set(stap, p); }
    console.log(`\n${'stap'.padEnd(24)}${'verhaal'.padStart(9)}${'kind'.padStart(9)}`);
    for (const [stap, { verhaal, kind }] of per) console.log(`${stap.padEnd(24)}${(s1(verhaal) + ' s').padStart(9)}${(s1(kind) + ' s').padStart(9)}`);
    console.log(`samen ${s1(uit.stappen.reduce((n, p) => n + p.ms, 0))} s in ${per.size} stappen; ${uit.zinnen.length ? `${uit.zinnen.length} zinnen` : 'zinnen niet geteld (verhaal.zin ontbreekt)'}`);
    const b = (await spel.stand())?.beeld_ms; if (b?.p95) console.log(`een beeld duurt ${b.midden.toFixed(0)} ms, 1 op de 20 langer dan ${b.p95.toFixed(0)} ms (zonder grafische kaart)`);
  } catch (e) { reden = e.message.split('\n')[0]; if (foto) await spel?.foto(path.join(foto, '999-FOUT.png')).catch(() => {}); }
  if (foto && spel) {
    const alle = fs.readdirSync(foto).filter((f) => /^\d{3}-/.test(f)).sort().map((f) => ({ bestand: path.join(foto, f), naam: f.slice(4, -4), breed: maten(maat)[0] }));
    await vel(spel, alle, path.join(foto, 'vel.png'), { schaal: Math.min(0.6, 230 / maten(maat)[0]) }).then(() => console.log('foto\'s: ' + path.join(foto, 'vel.png')), (e) => { reden ||= 'geen vel: ' + e.message; });
  }
  await spel?.sluit();
  console.log(reden ? 'SPEEL FOUT: ' + reden : 'SPEEL GOED');
  process.exit(reden ? 1 : 0);
}
if (process.argv[1] === fileURLToPath(import.meta.url)) await begin();
