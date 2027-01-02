#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt een hoofdstukje van begin tot eind in een browser zonder scherm, als een kind: tikken, schrijven met een vinger, en roepen naar een nagedaan oor.
//   gereedschap/spel/bouw.sh  &&  node gereedschap/spel/speel.mjs [map van een andere bouw, of het adres van de site] [opties]
//     --maat 360x640     zo groot is het toestel, in css-pixels; 480x640 is een staande tablet; 360x780@3 = drie pixels per css-pixel (anders twee)
//     --oor nep|geen|echt   nep: het kind roept, en het nagedane oor hoort het. geen: er is geen microfoon. echt: het kind roept met de opnames van het spel, en het
//                        echte oor luistert (mond.mjs); is er van een woord nog geen opname, dan zwijgt het daar      --stem <map>   daar staan andere opnames in: baa.wav, ...
//     --hoofdstuk 3      begint daar (alleen in een debug-bouw); anders waar de deur heen gaat      --verder   speelt na het slot door, tot het laatste hoofdstukje dat er is
//     --zwijg            het kind zegt niets
//     --mis              het kind doet steeds eerst iets anders: het tikt ergens anders, trekt een streep dwars door de letter, zet het puntje aan de verkeerde kant, en
//                        roept iets dat het oor niet kent
//     --door-elkaar 7    het kind doet waar het zin in heeft: het tikt op wat het ziet, loopt heen en weer, en gaat midden in het verhaal weg en komt terug. Een ander getal is
//                        een ander kind. Na een minuut of vier doet het wat het verhaal vraagt
//     --foto <map>       een foto van elke stap, en alles bij elkaar op vel.png
//     --film             met --geluid: bewaart ook wat er te zien is (<map>/b/*.jpg en clip.json), om er een filmpje van te maken
//     --geluid <map>     neemt op wat er uit de luidsprekers komt, met de naam van elk geluid erbij (neemop.mjs); gereedschap/geluid/meng.py meet het na
//     --traag 4          een toestel dat vier keer zo traag is        --net 1     er komt maar 1 MB per tel binnen
//     --wachtspel        het kind speelt eerst het spelletje op het wachtvel, tot het spel er is
//     --kies wielamp5_rana   wacht het verhaal op een tik, en is dit ding dan ook aan te tikken, dan kiest het kind dit (bij de drie lantaarns van hoofdstukje 25)
//     --tot <stap>       stop zodra het verhaal bij die stap is        --adres "rust=1"     wat er verder achter het vraagteken staat
//     --bewaar <bestand>          onthoudt hoe het spel er bij elke stap voor staat. Met --vanaf <bestand>:<stap> begint een volgende keer daar, met alles zoals het toen was: dan hoef
//                        je niet steeds het hele hoofdstukje te spelen (alleen in een debug-bouw). Verandert er iets aan wat ervoor gebeurt, bewaar het dan opnieuw
//     --adres "straks=nee"   het tweede pakket (hoofdstukje 2 en verder) komt nooit: zo zie je of hoofdstukje 1 echt zonder kan. Met --verder wil het kind daarna naar 2
// Wat er moet gebeuren leest hij uit BaabBrug.stand() (docs/BOUW.md, "Stand"). Begint er geen verhaal, dan tikt hij op `deur`. Het hoofdstukje is uit als `verhaal`
// weer weg is, als zijn stap "klaar" heet, of als er een ander hoofdstukje begint. Een zin telt als `verhaal.zin` verandert. Speelt het op meer plekken, dan loopt hij
// door de uitgang die het verhaal noemt (`uitgang:kade`).
// Hij stopt bij elke fout in de console, als er 60 tellen niets verandert, en als iets waar het kind op moet tikken kleiner is dan 44 css-pixels.
// Laatste regel: SPEEL GOED, of SPEEL FOUT: <waarom>.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { open, opties, vel, maten, wacht, wachtspel } from './besturing.mjs';
import { gehoord, mond } from './mond.mjs';
import { neemop } from './neemop.mjs';

const STIL_MS = 60000, KLEINST = 44, BLIJFT_MS = 180000, GRILLIG_MS = 240000;
const midden = ([x, y, b, h]) => [x + b / 2, y + h / 2], ver = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1]), s1 = (ms) => (ms / 1000).toFixed(1);

/** De naam onder `knoppen` van iets uit het verhaal: "uitgang:kade" zoals het er staat, en bij "sloep" staat er in de wereld nog ding: voor. Dat gaat voor: "deur" is op het plein de deur van
 *  Baba, en niet het pijltje terug in de balk. */
const vind = (knoppen, wat) => [`ding:${wat}`, wat].find((n) => knoppen[n]) ?? Object.keys(knoppen).find((n) => n.split(':').pop() === wat);

/** Steeds een ander getal van 0 tot 1, en met hetzelfde zaad steeds dezelfde rij. */
const dobbel = (zaad) => () => { zaad = (zaad + 0x6D2B79F5) | 0; let t = Math.imul(zaad ^ (zaad >>> 15), 1 | zaad); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };

/** Midden erop, of ernaast als daar iets anders overheen ligt. Je eigen dier telt niet: dat laat een tik door (`Wereld._wat`). */
function raakpunt(knoppen, naam) {
  const [x, y, b, h] = knoppen[naam], punten = [0, -0.3, 0.3].flatMap((dy) => [0, -0.3, 0.3].map((dx) => [x + b * (0.5 + dx), y + h * (0.5 + dy)]));
  const andere = Object.entries(knoppen).filter(([n, r]) => n !== naam && n !== 'dier:speler' && !(r[0] <= x && r[1] <= y && r[0] + r[2] >= x + b && r[1] + r[3] >= y + h)).map(([, r]) => r);
  return punten.find((p) => !andere.some((r) => p[0] > r[0] && p[0] < r[0] + r[2] && p[1] > r[1] && p[1] < r[1] + r[3])) || punten[0];
}

/** Speelt door tot het hoofdstukje uit is, of tot de stap `tot`. Geeft { stappen: [{ stap, soort, wat, ms }], zinnen, fotos }. */
export async function speel(spel, { oor = 'nep', zwijg = false, mis = false, tot = '', foto = '', breed = 360, zeg = () => {}, elkaar = 0, verder = false, bewaar = null, kies = '' } = {}) {
  const t0 = Date.now(), stappen = [], zinnen = [], fotos = [], eerst = new Set(), stom = new Set(), plekken = [];      // eerst: waar dit kind al iets anders deed. stom: wat het niet kan zeggen, want er is nog geen opname van
  let vorige = '', sinds = t0, hoofdstuk = null, halen = [];
  const lot = elkaar ? dobbel(+elkaar) : null;
  spel.page.on('domcontentloaded', () => spel.fouten.push('de pagina begon opnieuw'));

  const kijk = async () => {
    const s = await spel.stand() ?? {}, v = s.verhaal?.stap ? s.verhaal : null, nu = Date.now(), k = s.knoppen ?? {};
    if (spel.fouten.length) throw new Error('fout in de console: ' + spel.fouten[0]);
    const kern = JSON.stringify([s.scherm, s.plek, s.blad, v?.hoofdstuk, v?.stap, v?.wacht, v?.zin, k.pen_van, k.pen_naar]), stap = stappen.at(-1), soort = v?.wacht?.soort ?? '', wat = soort && v.wacht.wat;
    if (kern !== vorige) { vorige = kern; sinds = nu; }
    const waar = `stap "${v?.stap ?? s.scherm}", wacht op ${soort ? `${soort} "${wat}"` : 'niets'}; te tikken: ${Object.keys(k).join(' ') || 'niets'}`;
    if (nu - sinds > STIL_MS) throw new Error(`er verandert 60 tellen niets. ${waar}`);
    if (v?.zin && v.zin !== zinnen.at(-1)) zinnen.push(v.zin);
    if (v && s.plek && s.plek !== plekken.at(-1)) { plekken.push(s.plek); if (plekken.length > 1) zeg(`${s1(nu - t0).padStart(6)} s  op ${s.plek}`); }
    if (v && (!stap || stap.stap !== v.stap || stap.soort !== soort || stap.wat !== wat)) {
      if (stap) stap.ms = nu - stap.t;
      stappen.push({ stap: v.stap, soort, wat, t: nu, ms: 0 }); halen = [];
      if (bewaar && s.gegevens?.gebleven?.tot) bewaar[v.stap] ??= s.gegevens;      // wat er voor deze stap al af was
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

  /** Het bakspel: midden in een letter gaat de bel van de oven, en dan tikt een kind daar eerst op. Een kind dat fouten maakt laat er een donker worden, en tikt ook een keer te vroeg. */
  const oven = async (s) => {
    if (mis && !eerst.has('oven te vroeg') && s.knoppen['bak:oven0'] && !s.knoppen['ding:bakoven'] && eerst.has('oven')) { eerst.add('oven te vroeg'); await spel.tik(midden(s.knoppen['bak:oven0'])); await wacht(400); return true; }
    if (!s.knoppen['ding:bakoven']) return false;
    if (mis && eerst.has('oven') && !eerst.has('oven donker')) { await wacht(1500); if (!(await kijk()).knoppen['ding:bakoven']) { eerst.add('oven donker'); await plaatje('oven donker'); } return true; }
    eerst.add('oven');
    await plaatje('oven klaar');
    await spel.tik(midden(s.knoppen['ding:bakoven'])); await wacht(300); return true;
  };

  const doe = {
    async tik(s) {
      const haal = async (punten, ms = 30) => { await spel.neer(punten[0]); for (const q of punten.slice(1)) { await spel.naar(q); await wacht(ms); } await spel.op(); };
      if (s.wat === 'naambord' && !zwijg && !eerst.has('naambord') && s.knoppen['ding:naambord']) {      // je eigen naam: een krul en een streep, en dan pas het vinkje
        eerst.add('naambord');
        const [x, y, b, h] = s.knoppen['ding:naambord'];
        await haal(Array.from({ length: 40 }, (_, i) => [x + b * (0.2 + 0.4 * i / 39), y + h * (0.5 + 0.2 * Math.sin(i / 3))]));
        await haal([[x + b * 0.7, y + h * 0.3], [x + b * 0.72, y + h * 0.5], [x + b * 0.71, y + h * 0.7]]);
        await wacht(400); await plaatje(`${s.v.stap} naam`); return;
      }
      if (s.wat === 'plank' && !zwijg && s.knoppen['ding:plank']) {      // de plank onder de druppel: de ene keer het glas, de andere keer de trommel
        const p = midden(s.knoppen['ding:plank']), kant = breed * (eerst.has('plank') ? 0.14 : -0.14);
        eerst.has('plank') ? eerst.delete('plank') : eerst.add('plank');
        await haal([0, 0.25, 0.5, 0.75, 1].map((d) => [breed * 0.5 + (p[0] - breed * 0.5) + (kant - (p[0] - breed * 0.5)) * d, p[1]]), 45);
        await wacht(1100); return;
      }
      if (s.wat === 'wiel' && !zwijg && s.knoppen['ding:wiel']) {      // het lampje: twee vegen opzij en een paar rondjes, en dan loslaten
        if (eerst.has(s.v.stap + ' wiel')) { await wacht(500); return; }
        eerst.add(s.v.stap + ' wiel');
        const [x, y, b, h] = s.knoppen['ding:wiel'];
        for (let k = 0; k < 2; k++) await haal(Array.from({ length: 12 }, (_, i) => [x + b * i / 11, y + h * (0.5 - 0.3 * Math.sin(i / 11 * Math.PI))]), 25);
        await haal(Array.from({ length: 60 }, (_, i) => [x + b / 2 + 45 * Math.sin(i / 4), y - 60 - 45 * Math.cos(i / 4)]), 16);
        await plaatje(`${s.v.stap} draait`); return;
      }
      if (s.wat === 'bakoven' && s.knoppen['bak:oven0']) { if (!await oven(s)) await wacht(150); return; }      // er is even niets te schrijven: wachten op de bel
      if (s.knoppen.toeter_klaar) { await spel.tik(midden(s.knoppen.toeter_klaar)); await wacht(500); return; }      // het kind speelde met de toeter, en is daar nu klaar mee: het vinkje
      if (mis && !eerst.has(s.v?.stap)) {
        eerst.add(s.v?.stap);
        const rond = Object.entries(s.knoppen).filter(([n]) => n.includes(':') && n !== vind(s.knoppen, s.wat)).slice(0, 2).map(([n]) => raakpunt(s.knoppen, n));
        for (const p of [...rond, [breed * 0.5, breed * 1.1]]) { await spel.tik(p); if (await anders(1500)) return; }
      }
      if (Object.keys(s.knoppen).some((n) => n.startsWith('plekjes:'))) { await wacht(500); return; }      // het kind speelt met de plekjes van een letter; die gaan na acht tellen vanzelf dicht
      const [knoppen, naam] = await ligtStil(s.wat);
      if (!naam) { await wacht(200); return; }                       // nog niet in beeld
      const [, , b, h] = knoppen[naam];
      const klein = KLEINST * Math.min(1, breed / 360);             // op een heel klein toestel is alles kleiner, ook de tikvlakken
      if (Math.min(b, h) < klein) throw new Error(`"${naam}" is ${Math.round(b)} x ${Math.round(h)} css-pixels; dat moet minstens ${Math.round(klein)} x ${Math.round(klein)} zijn`);
      const p = raakpunt(knoppen, naam), ligt = await spel.page.evaluate(([x, y]) => document.elementFromPoint(x, y)?.closest('[id]')?.id, p);
      if (ligt !== 'canvas') throw new Error(`over "${naam}" ligt iets van de pagina: #${ligt}`);
      const daar = s.wat === 'schelp' && !zwijg && knoppen['schelp:naar'] && midden(knoppen['schelp:naar']);      // de schelpen: eerst luisteren, dan de ene tegen de andere leggen
      const los = s.wat === 'lichtje' && !zwijg && knoppen['lichtje:naar'] && midden(knoppen['lichtje:naar']);      // het lichtje van de honingpot: eraf, en ergens neerleggen
      if (los) { await spel.neer(p); for (const d of [0.3, 0.7, 1]) { await spel.naar([p[0] + (los[0] - p[0]) * d, p[1] + (los[1] - p[1]) * d]); await wacht(60); } await spel.op(); await anders(2500); return; }
      if (daar && eerst.has('schelp') || ['water', 'straal'].includes(s.wat) && !zwijg) {      // de walvis en de straal volgen een vinger
        const naar = daar || (s.wat === 'straal' ? [p[0] + breed * 0.2, p[1] - 20] : p);
        await spel.neer(p);
        for (const d of [0.3, 0.6, 0.9]) { await spel.naar([p[0] + (naar[0] - p[0]) * d, p[1] + (naar[1] - p[1]) * d]); await wacht(60); }
        await wacht(s.wat === 'schelp' ? 100 : 700);
        await spel.op();
        await anders(s.wat === 'water' ? 300 : 2500);
        return;
      }
      if (s.wat === 'schelp') eerst.add('schelp');
      await spel.tik(p);
      await anders(4000);
    },
    /** Een haal. Loopt de streek daarna gewoon door, dan blijft de vinger op het glas. */
    async schrijf(s) {
      if (await oven(s)) return;
      if (!s.knoppen.pen_van) { await wacht(100); return; }
      let van = midden(s.knoppen.pen_van), naar = midden(s.knoppen.pen_naar);
      const stip = ver(van, naar) < 10 && !s.knoppen.pen_1, sleutel = `${s.v.stap} ${s.wat} ${stip ? 'stip' : 'romp'}`;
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
    /** Twee letters geven elkaar een hand: een veeg over de puntjes. Een kind dat zwijgt doet hier ook niets; dan gaat het na vier tellen vanzelf. */
    async hand(s) {
      if (zwijg || !s.knoppen.pen_van) { await wacht(100); return; }
      const van = midden(s.knoppen.pen_van), naar = midden(s.knoppen.pen_naar);
      if (mis && !eerst.has('hand')) { eerst.add('hand'); await spel.tik(van); await wacht(700); return; }      // een tik is geen veeg: zijn arm zwaait nog eens
      await spel.neer(van);
      for (const d of [0.3, 0.6, 1]) await spel.naar([van[0] + (naar[0] - van[0]) * d, van[1] + (naar[1] - van[1]) * d]);
      await spel.op();
      await plaatje(`${s.v.stap} hand`);
      await anders(1000);
    },
    async roep(s) {
      const hoe = zwijg ? 'stil' : mis && !eerst.has(s.v.stap) ? 'stem' : 'goed';
      await wacht(500);
      if (oor === 'nep') await spel.page.evaluate((h) => window.BaabNepOor?.zeg(h), hoe);
      if (oor === 'echt' && hoe !== 'stil') await spel.roep(hoe === 'stem' ? 'noen' : s.wat).catch((e) => {
        if (!/^geen opname van/.test(e.message)) throw e;
        if (!stom.has(s.wat)) zeg(`let op: ${e.message}, dus dit kind zwijgt daar`);
        stom.add(s.wat);
      });
      if (await anders(oor === 'echt' ? 1800 : 3000)) eerst.add(s.v.stap);      // niet gehoord? Dan roept een kind het gewoon nog eens
    },
  };

  /** Iets wat het verhaal niet vroeg: een tik op iets in beeld, een andere plek op, of weg en weer terug. */
  const zomaar = async (s) => {
    if (lot() < 0.06 && s.knoppen.deur) {
      zeg(`${s1(Date.now() - t0).padStart(6)} s  het kind gaat weg, en komt terug`);
      for (const eind = Date.now() + 20000; Date.now() < eind; await wacht(400)) {      // de eerste tik laat het pijltje wiebelen, de tweede gaat. Loopt het kind net een deur door, dan nog eens
        const q = await spel.stand();
        if (q?.scherm === 'titel') break;
        if (q?.verhaal?.stap === 'klaar') return;                    // het hoofdstukje was net uit: daar is het pijltje weg, en staan de grote knoppen
        if (q?.knoppen.deur && !q.wisselt) await spel.tik(midden(q.knoppen.deur));
      }
      await spel.tot((q) => q.scherm === 'titel' && !q.wisselt && q.knoppen.deur, 20000, 'de deur');
      await spel.tik(midden((await spel.stand()).knoppen.deur));
      await spel.tot((q) => q.verhaal?.stap && !q.wisselt, 30000, 'het verhaal gaat verder');
      return;
    }
    const n = Object.keys(s.knoppen).filter((k) => k.includes(':') || k === 'toeter_klaar'), k = n[Math.floor(lot() * n.length)];
    if (k) await spel.tik(raakpunt(s.knoppen, k));
    await wacht(200 + lot() * 2500);
  };

  for (let gefotografeerd = 0; ;) {
    const s = await kijk();
    if (s.v) hoofdstuk ??= s.v.hoofdstuk;
    if (hoofdstuk !== null && s.v?.hoofdstuk < hoofdstuk) throw new Error(`het kind speelt ineens hoofdstukje ${s.v.hoofdstuk}, en het was nog bezig met ${hoofdstuk}`);
    if (s.scherm && hoofdstuk !== null && (!s.v || s.v.hoofdstuk !== hoofdstuk || s.v.stap === 'klaar') || tot && s.v?.stap === tot) {
      await wacht(500); await plaatje(tot || 'klaar');
      if (tot || !verder) break;
      const na = await spel.tot((q) => q.knoppen?.verder && !q.wisselt, 60000, 'de knop verder aan het eind');
      await wacht(400); await plaatje('slot');
      await spel.tik(midden(na.knoppen.verder));
      const nu = await spel.tot((q) => !q.wisselt && (q.scherm === 'titel' || q.verhaal?.stap && q.verhaal.stap !== 'klaar'), 30000, 'het volgende hoofdstukje, of de deur');
      if (nu.scherm === 'titel') { await wacht(900); await plaatje('titel'); break; }
      hoofdstuk = nu.verhaal.hoofdstuk; zeg(`hoofdstukje ${hoofdstuk}`);
      continue;
    }
    if (stappen.length > gefotografeerd) { gefotografeerd = stappen.length; if (foto) { await anders(500); const t = stappen.at(-1); gefotografeerd = stappen.length; await plaatje([t.stap, t.soort, t.wat].join(' ').trim()); } continue; }
    if (s.wisselt) await wacht(80);
    else if (!s.v) { if (s.scherm === 'titel' && s.knoppen.deur) { if (foto && !fotos.length) await plaatje('titel'); await doe.tik({ ...s, wat: s.knoppen.mic ? 'mic' : 'deur' }); } else await wacht(100); }
    else if (lot && s.soort !== 'schrijf' && Date.now() - t0 < GRILLIG_MS && lot() < (s.soort === 'tik' ? 0.7 : 0.05)) await zomaar(s);
    else if (kies && s.soort === 'tik' && !eerst.has(kies) && vind(s.knoppen, kies)) { eerst.add(kies); await doe.tik({ ...s, wat: kies }); }
    else if (doe[s.soort]) await doe[s.soort](s);
    else await wacht(80);
  }
  if (oor === 'echt' && !zwijg) {
    const oren = await gehoord(spel.page), wat = oren.filter((b) => b.soort === 'oor.uitslag').map((b) => b.hoe), keer = new Set(stappen.filter((t) => t.soort === 'roep' && !stom.has(t.wat)).map((t) => t.stap)).size;
    zeg(`het echte oor vond: ${wat.join(', ') || 'niets'}`);
    if (!keer) throw new Error('er werd nooit geluisterd: ' + JSON.stringify(oren.filter((b) => !/laadt/.test(b.naam)).slice(0, 6)));
    if (wat.filter((h) => h === 'goed').length < keer) throw new Error(`het kind riep in ${keer} stappen het goede; het oor vond: ${wat.join(', ')}`);
  }
  return { stappen, zinnen, fotos, plekken };
}

/** Meteen naar een hoofdstukje, zonder de deur. Het oor moet dan wel eerst mogen. */
export async function begin_bij(spel, nr, oor = 'nep', gegevens = null) {
  if (oor !== 'geen') { await spel.page.evaluate(() => window.BaabBrug.stuur(JSON.stringify({ soort: 'oor.mic', gegevens: {} }))); await wacht(300); }
  await spel.page.evaluate(([n, g]) => window.BaabBrug.meld('speel', { hoofdstuk: n, ...(g && { gegevens: g }) }), [nr, gegevens]);
  await spel.tot((s) => s.verhaal?.hoofdstuk === nr && s.verhaal.stap && !s.wisselt, 30000, `hoofdstukje ${nr} (is dat er, en is dit een debug-bouw?)`);
}

async function begin() {
  const o = opties(['maat', 'oor', 'stem', 'foto', 'geluid', 'traag', 'net', 'tot', 'adres', 'hoofdstuk', 'door-elkaar', 'bewaar', 'vanaf', 'kies'], ['zwijg', 'mis', 'wachtspel', 'verder', 'film']), { _: [map], maat = '360x640', oor = 'nep', stem = '', zwijg, mis, tot, traag = 1, net = 0, adres = '' } = o, foto = o.foto && path.resolve(o.foto);
  if (foto) { fs.mkdirSync(foto, { recursive: true }); for (const f of fs.readdirSync(foto)) if (/^(\d{3}-.*|vel(-\d+)?)\.png$/.test(f)) fs.rmSync(path.join(foto, f)); }
  let spel = null, uit = null, reden = '', band = null, film = null;
  const bewaar = o.bewaar && {};
  try {
    let vanaf = null;
    if (o.vanaf) {
      const [bestand, stap] = [o.vanaf.slice(0, o.vanaf.lastIndexOf(':')), o.vanaf.slice(o.vanaf.lastIndexOf(':') + 1)], er = JSON.parse(fs.readFileSync(bestand, 'utf8'));
      vanaf = er[stap];
      if (!vanaf) throw new Error(`"${stap}" staat niet in ${bestand}; wel ${Object.keys(er).join(' ')}`);
    }
    const breed = maten(maat)[0], t0 = Date.now();
    let roep;
    spel = await open(map, { maat, traag: +traag, net: +net, vraag: { ...(oor !== 'echt' && { oor }), ...(bewaar && { bewaar: 1 }), ...Object.fromEntries(new URLSearchParams(adres)) }, voor: async (page) => { if (oor === 'echt') roep = await mond(page, stem); if (o.geluid) band = await neemop(page); } });
    spel.roep = roep;
    band?.volg(spel);
    if (o.film && o.geluid) {                                                  // elk tweede beeld, met zijn tijd: het geluid past er later precies onder
      fs.mkdirSync(path.join(o.geluid, 'b'), { recursive: true }); film = { beelden: [], cdp: await spel.ctx.newCDPSession(spel.page) };
      film.cdp.on('Page.screencastFrame', ({ data, metadata, sessionId }) => { film.cdp.send('Page.screencastFrameAck', { sessionId }).catch(() => {}); const f = `b/${String(film.beelden.length).padStart(6, '0')}.jpg`; fs.writeFileSync(path.join(o.geluid, f), Buffer.from(data, 'base64')); film.beelden.push({ f, t: metadata.timestamp }); });
      await film.cdp.send('Page.startScreencast', { format: 'jpeg', quality: 86, everyNthFrame: 2 });
    }
    if (o.wachtspel) {
      const w = await wachtspel(spel.page, spel.tik, { foto: foto && path.join(foto, '000-wachtspel.png') });
      console.log(`het spelletje op het wachtvel: ${w.tikken} tikken, ${w.thuis} lichtjes thuis, ${w.goud} letters goud; een tik wachtte hoogstens ${w.traagst} ms`);
      if (w.tikken > 4 && w.thuis < w.tikken / 2) throw new Error('de lichtjes op het wachtvel vliegen niet naar hun letter');
    }
    await spel.begonnen();
    console.log(`de titel staat er na ${s1(Date.now() - t0)} s`);
    if (vanaf || o.hoofdstuk) await begin_bij(spel, vanaf?.gebleven.hoofdstuk ?? +o.hoofdstuk, oor, vanaf);
    uit = await speel(spel, { oor, zwijg, mis, tot, foto, breed, zeg: console.log, elkaar: o['door-elkaar'], verder: o.verder, bewaar, kies: o.kies });
    const weg = spel.regels.find((r) => /Geluid: '.*' is er niet|Platen: '.*' staat niet in/.test(r));
    if (weg) throw new Error('er ontbreekt een geluid of een plaatje: ' + weg.trim());
    const per = new Map();
    for (const { stap, soort, ms } of uit.stappen) { const p = per.get(stap) ?? { verhaal: 0, kind: 0 }; p[soort ? 'kind' : 'verhaal'] += ms; per.set(stap, p); }
    console.log(`\n${'stap'.padEnd(24)}${'verhaal'.padStart(9)}${'kind'.padStart(9)}`);
    for (const [stap, { verhaal, kind }] of per) console.log(`${stap.padEnd(24)}${(s1(verhaal) + ' s').padStart(9)}${(s1(kind) + ' s').padStart(9)}`);
    if (new Set(uit.plekken).size > 1) console.log(`plekken: ${uit.plekken.join(', ')}`);
    console.log(`samen ${s1(uit.stappen.reduce((n, p) => n + p.ms, 0))} s in ${per.size} stappen; ${uit.zinnen.length ? `${uit.zinnen.length} zinnen` : 'zinnen niet geteld (verhaal.zin ontbreekt)'}`);
    const b = (await spel.stand())?.beeld_ms; if (b?.p95) console.log(`een beeld duurt ${b.midden.toFixed(0)} ms, 1 op de 20 langer dan ${b.p95.toFixed(0)} ms (zonder grafische kaart)`);
  } catch (e) { reden = e.message.split('\n')[0]; if (foto) await spel?.foto(path.join(foto, '999-FOUT.png')).catch(() => {}); }
  if (bewaar && Object.keys(bewaar).length) { fs.writeFileSync(o.bewaar, JSON.stringify(bewaar)); console.log(`bewaard: ${Object.keys(bewaar).join(' ')}; begin daar met --vanaf ${o.bewaar}:<stap>`); }
  if (foto && spel) {
    const alle = fs.readdirSync(foto).filter((f) => /^\d{3}-/.test(f)).sort().map((f) => ({ bestand: path.join(foto, f), naam: f.slice(4, -4), breed: maten(maat)[0] }));
    await vel(spel, alle, path.join(foto, 'vel.png'), { schaal: Math.min(0.6, 230 / maten(maat)[0]) }).then(() => console.log('foto\'s: ' + path.join(foto, 'vel.png')), (e) => { reden ||= 'geen vel: ' + e.message; });
  }
  if (film) { await film.cdp.send('Page.stopScreencast').catch(() => {}); fs.writeFileSync(path.join(o.geluid, 'clip.json'), JSON.stringify({ oorsprong: await spel.page.evaluate(() => performance.timeOrigin / 1000), beelden: film.beelden })); console.log(`gefilmd: ${film.beelden.length} beelden`); }
  if (band) { const b = await band.klaar(path.resolve(o.geluid)); console.log(`opgenomen: ${s1(b.s * 1000)} s, ${b.geluiden} geluiden; de band liep ${b.achter.toFixed(2)} s achter op de klok`); }
  await spel?.sluit();
  console.log(reden ? 'SPEEL FOUT: ' + reden : 'SPEEL GOED');
  process.exit(reden ? 1 : 0);
}
if (process.argv[1] === fileURLToPath(import.meta.url)) await begin();
