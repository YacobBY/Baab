// SPDX-License-Identifier: GPL-3.0-or-later
// Een klein spelletje op het wachtvel, voor zolang het spel nog binnenkomt. Er hangen drie letters in de nacht zonder hun lichtjes, en die lichtjes zweven rond. Tik er een
// aan, en het vliegt naar de letter waar het hoort. Heeft een letter ze allemaal, dan wordt hij goud en zegt hij zijn naam; zijn ze alle drie goud, dan komen er andere.
// Er is niets te lezen, te winnen of te verliezen. Kijkt een kind alleen maar, dan vliegt er af en toe een uit zichzelf: zo zie je wat er kan. Een tik op de deur klopt aan, en een tik in de
// nacht geeft een sterretje.
// Wacht een kind later op een hoofdstukje dat nog onderweg is, dan komt het vel terug, en begint het spelletje opnieuw (wachtspelBegin).
// shell.html haalt dit los van de rest op, dus het is er al voor de motor binnen is. Start die, dan kan de pagina soms een seconde niets doen. Daarom bewegen de lichtjes met
// transform en opacity (dat gaat dan gewoon door), en krijgt een toon zijn tijd al bij de tik.
import { GAT, LETTERS, LICHT, PLAAT, VAK } from './wachtletters.js';

const schil = window.baabSchil, vel = document.getElementById('wacht'), plaat = document.getElementById('plaat'), deur = document.getElementById('deur');
const rustig = matchMedia('(prefers-reduced-motion: reduce)').matches;
const NACHT = [[30, 262], [241, 300], [28, 372], [243, 412], [92, 488], [182, 496]];      // hier zweven ze, in kunstpixels van #plaat: naast de deur en eronder
const VLIEGT_MS = 650, STIL_MS = 6000, MIS = 26;                             // MIS: zoveel css-pixels mag een kleine vinger ernaast zitten
const RUIMTE = 70, BOVEN = 178;                                                           // tussen twee letters; en waar de vijf lichtjes van het laden beginnen
// Welke drie er na elkaar hangen, van rechts naar links: wie Arabisch leest, leest ze samen als een woord (meisje, huis, olie, snor, en twee keer niets). Daarom een vaste rij: zomaar
// door elkaar stond er een op de zes keer iets grofs. gereedschap/woorden/arabisch_proef.py kijkt het na.
const RIJTJES = ['baa noen taa', 'jaa zaaj sjien', 'baa jaa taa', 'noen zaaj sjien', 'zaaj jaa taa', 'sjien noen baa'];
const wacht = (ms) => new Promise((ok) => setTimeout(ok, ms)), hussel = (l) => l.map((q) => [Math.random(), q]).sort((a, b) => a[0] - b[0]).map((q) => q[1]);

// ---------------------------------------------------------------- tekenen

const vak = (kolom, rij, b, h) => `background-position:${-kolom * VAK[0]}px ${-rij * VAK[1]}px;width:${b}px;height:${h}px;`;
function maak(soort, stijl, bij) {
  const e = document.createElement('i');
  e.className = soort;
  e.style.cssText = stijl;
  return bij.appendChild(e);
}
plaat.style.setProperty('--letters', `url(${PLAAT})`);
const rij = maak('rij', '', plaat);
const midden = (e) => { const r = e.getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; };
/** Van css-pixels op het scherm naar kunstpixels van #plaat. */
const opPlaat = ([x, y]) => { const r = plaat.getBoundingClientRect(), a = r.width / 270; return [(x - r.left) / a, (y - r.top) / a]; };
let drie = [];                                                                            // de letters die er nu hangen
/** De letters hangen tussen de bovenkant van het scherm en de vijf lichtjes; op een tablet is daar minder plaats, en dan zijn ze iets kleiner. */
function leg() {
  const a = schil.b / 270, top = 300 - window.innerHeight / 2 / a + (parseFloat(getComputedStyle(vel).getPropertyValue('--boven')) || 0) / a, hoog = BOVEN - top;
  rij.style.transform = `translate(135px, ${Math.round(top + hoog / 2)}px) scale(${Math.min(1, (hoog - 6) / Math.max(...drie.map((l) => l.hoog)))})`;
}

// ---------------------------------------------------------------- geluid: een klokje, pas na de eerste tik (eerder mag het niet van de browser)

const LADDER = [523.25, 587.33, 659.25, 783.99, 880, 1046.5];
let oor = null, tree = 0;
function klok(hz, na = 0, hard = 0.13, lang = 0.9) {
  if (!oor) return;
  const t = oor.currentTime + na;
  for (const [f, v, l] of [[hz, hard, lang], [hz * 3, hard * 0.2, lang * 0.3]]) {
    const o = oor.createOscillator(), g = oor.createGain();
    o.frequency.value = f;
    g.gain.setValueAtTime(0, t);
    g.gain.linearRampToValueAtTime(v, t + 0.006);
    g.gain.exponentialRampToValueAtTime(0.0001, t + l);
    o.connect(g).connect(oor.destination);
    o.start(t);
    o.stop(t + l + 0.05);
  }
}
function klop(na) {
  if (!oor) return;
  const t = oor.currentTime + na, o = oor.createOscillator(), g = oor.createGain();
  o.frequency.setValueAtTime(190, t);
  o.frequency.exponentialRampToValueAtTime(70, t + 0.09);
  g.gain.setValueAtTime(0.5, t);
  g.gain.exponentialRampToValueAtTime(0.0001, t + 0.12);
  o.connect(g).connect(oor.destination);
  o.start(t);
  o.stop(t + 0.14);
}
let namen = {}, praat = 0;                                                                // praat: tot dan klinkt er al een naam
import('./wachtnamen.js').then((m) => { namen = m.NAMEN; }, () => {});                    // komt na de rest: tot dan klinkt alleen het klokje
/** De letter zegt over `na` s hoe hij heet. Na elkaar, nooit door elkaar; loopt het te ver achter, dan liever niet. */
async function noem(naam, na) {
  if (!oor || !namen[naam]) return;
  const t = oor.currentTime + na;
  try {
    if (typeof namen[naam] === 'string') namen[naam] = oor.decodeAudioData(Uint8Array.from(atob(namen[naam]), (c) => c.charCodeAt(0)).buffer);
    const geluid = await namen[naam], begin = Math.max(t, praat, oor.currentTime);
    if (begin - t > 1 || uit && begin - t > 0.3) return;
    praat = begin + geluid.duration + 0.08;
    const s = oor.createBufferSource();
    s.buffer = geluid;
    s.connect(oor.destination);
    s.start(begin);
  } catch { /* dan zonder naam */ }
}
const wek = () => { try { oor ||= new AudioContext(); if (oor.state === 'suspended') oor.resume().catch(() => {}); } catch { /* dan zonder geluid */ } };

// ---------------------------------------------------------------- het spelletje

let letters = [], lichtjes = [], ronde = 0, getikt = 0, stil = performance.now(), uit = false;

function nieuweRonde() {
  drie = RIJTJES[ronde++ % RIJTJES.length].split(' ').map((naam) => LETTERS.find((l) => l.naam === naam));
  leg();
  tree = 0;
  letters = drie.map((l, i) => {                                                          // de eerste hangt rechts: zo lees je Arabisch
    const k = LETTERS.indexOf(l), e = maak('wl', `left:${RUIMTE * (1 - i) - VAK[0] / 2}px;top:${-VAK[1] / 2}px;width:${VAK[0]}px;height:${VAK[1]}px;animation-delay:${i * 120}ms`, rij);
    maak('dof', vak(k, 0, ...VAK), e);
    maak('goud', vak(k, 1, ...VAK), e);
    const gaten = l.lichtjes.map(([x, y]) => {
      const g = maak('gat', vak(LETTERS.length, 1, GAT, GAT) + `left:${x - (GAT - 1) / 2}px;top:${y - (GAT - 1) / 2}px;`, e);
      return { gat: g, vol: maak('vol', vak(LETTERS.length, 0, LICHT, LICHT) + `left:${x - (LICHT - 1) / 2}px;top:${y - (LICHT - 1) / 2}px;`, e) };
    });
    return { e, gaten, naam: l.naam, mist: gaten.length, komt: gaten.length };                // mist: zoveel zijn er nog niet; komt: zoveel zijn er nog niet eens onderweg
  });
  const onder = 300 + window.innerHeight / 2 / (schil.b / 270) - 20, plekken = hussel(NACHT);
  lichtjes = hussel(letters.flatMap((l) => l.gaten.map((g) => ({ l, g })))).map((q, i) => {
    const [x, y] = plekken[i], zij = (Math.random() < 0.5 ? -1 : 1) * (8 + Math.random() * 6), op = 9 + Math.random() * 7;
    const e = maak('zweef', `left:${x - LICHT / 2}px;top:${Math.min(y, onder) - LICHT / 2}px;--zij:${zij}px;animation-duration:${3 + Math.random() * 1.6}s;animation-delay:${-Math.random() * 3}s`, plaat);
    const b = maak('wip', `--op:${op}px;animation-duration:${2.2 + Math.random() * 1.4}s;animation-delay:${-Math.random() * 3}s`, e);
    return { ...q, e, licht: maak('licht2', vak(LETTERS.length, 0, LICHT, LICHT) + `animation-delay:${300 + i * 110}ms`, b) };
  });
  stil = performance.now() - STIL_MS / 2;                                                 // het eerste gaat al gauw uit zichzelf: zo zie je wat er kan
}

/** Een lichtje vliegt met een boog naar zijn letter. */
function vlieg(q, hard = 0.13, ms = rustig ? 1 : VLIEGT_MS) {
  lichtjes = lichtjes.filter((l) => l !== q);
  const [x, y] = opPlaat(midden(q.licht)), [x2, y2] = opPlaat(midden(q.g.gat)), mx = (x + x2) / 2 + (x < 135 ? -26 : 26), my = Math.min(y, y2) - 24;
  const weg = [...Array(13).keys()].map((k) => {
    const t = k / 12, u = 1 - t;
    return { transform: `translate(${u * u * x + 2 * u * t * mx + t * t * x2}px, ${u * u * y + 2 * u * t * my + t * t * y2}px) scale(${1 + 0.4 * Math.sin(Math.PI * t)})` };
  });
  q.e.remove();
  for (const [na, dun] of [[90, 0.25], [45, 0.5], [0, 1]]) {                                 // met een staartje
    const v = maak('vliegt', vak(LETTERS.length, 0, LICHT, LICHT) + `opacity:${dun}`, plaat), a = v.animate(weg, { duration: ms, delay: rustig ? 0 : na, easing: 'cubic-bezier(.5,.05,.45,1)', fill: 'both' });
    a.onfinish = () => { v.remove(); if (dun === 1) thuis(q); };
  }
  klok(LADDER[Math.min(tree++, LADDER.length - 1)], ms / 1000, hard);
  if (--q.l.komt === 0) noem(q.l.naam, ms / 1000 + 0.2);
}

function thuis({ l, g }) {
  g.vol.classList.add('aan');
  if (--l.mist) return;
  l.e.classList.add('af');
  if (uit || letters.some((q) => q.mist)) return;
  const na = Math.max(0.95, oor ? praat - oor.currentTime : 0);                            // alle drie goud: een sprongetje, na de naam van de laatste. Wie vlug tikt hoort er soms nog twee achter elkaar
  letters.forEach((q, i) => {
    klok(LADDER[[2, 3, 5][i]], na + i * 0.14, 0.09);
    if (!rustig) q.e.animate([{ transform: 'none' }, { transform: 'translateY(-8px)' }, { transform: 'none' }], { duration: 380, delay: na * 1000 + i * 140, easing: 'ease-out' });
  });
  const oud = letters;
  setTimeout(() => {
    if (uit || oud !== letters) return;
    oud.forEach((q) => q.e.classList.add('weg'));
    setTimeout(() => { oud.forEach((q) => q.e.remove()); if (!uit) nieuweRonde(); }, 450);
  }, na * 1000 + 1050);
}

vel.addEventListener('pointerdown', (e) => {
  wek();
  if (uit) return;
  getikt = stil = performance.now();
  const p = [e.clientX, e.clientY], af = (q) => { const r = q.licht.getBoundingClientRect(); return Math.hypot(r.left + r.width / 2 - p[0], r.top + r.height / 2 - p[1]) - r.width * 0.3; };
  const dichtst = lichtjes.map((q) => [af(q), q]).sort((a, b) => a[0] - b[0])[0];
  if (dichtst && dichtst[0] < MIS) return vlieg(dichtst[1]);
  const d = deur.getBoundingClientRect();
  if (p[0] > d.left && p[0] < d.right && p[1] > d.top && p[1] < d.bottom) {
    klop(0);
    klop(0.16);
    if (!rustig) deur.animate([0, 1.5, -1, 1, 0].map((x) => ({ transform: `translate(calc(-50% + ${x}px), -50%)` })), { duration: 260 });
    return;
  }
  const [x, y] = opPlaat(p), s = maak('ster', `left:${x - 4}px;top:${y - 4}px`, plaat);
  klok(LADDER[Math.floor(Math.random() * 6)] * 2, 0, 0.04, 0.4);
  setTimeout(() => s.remove(), 600);
});
addEventListener('resize', () => setTimeout(leg));

let zelf = 0, dicht = 0;
schil.wachtspelBegin = () => {
  clearTimeout(dicht);
  uit = false;
  getikt = 0;
  rij.replaceChildren();
  plaat.querySelectorAll('.zweef, .vliegt').forEach((e) => e.remove());
  addEventListener('pointerup', wek);                                                     // een iPhone geeft pas geluid als de vinger weer los is
  nieuweRonde();
  clearInterval(zelf);
  zelf = setInterval(() => { if (lichtjes.length && performance.now() - stil > STIL_MS) { stil = performance.now(); vlieg(lichtjes[0], 0.05); } }, 500);
};
if (!vel.hidden && !vel.classList.contains('weg')) schil.wachtspelBegin();                // was dit bestand er later dan het spel zelf, dan hangt het vel er al niet meer

/** Het spel is binnen. Speelde er net een kind, dan vliegen de laatste lichtjes eerst nog snel naar huis; anders hoeft er niemand te wachten. */
schil.wachtspelKlaar = async () => {
  uit = true;
  clearInterval(zelf);
  removeEventListener('pointerup', wek);
  if (getikt && performance.now() - getikt < 5000) {
    const over = lichtjes.length;
    lichtjes.forEach((q, i) => setTimeout(() => vlieg(q, 0.08, 420), i * 50));
    await wacht(over ? 420 + 50 * over + 200 : 250);
  }
  dicht = setTimeout(() => { oor?.close().catch(() => {}); oor = null; praat = 0; }, Math.max(1500, oor ? (praat - oor.currentTime) * 1000 + 100 : 0));      // de laatste naam mag uitklinken
};
