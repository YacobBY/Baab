// SPDX-License-Identifier: GPL-3.0-or-later
// Het oor, in de pagina. Alles gebeurt op het toestel: het geluid gaat nergens heen, en wat er verstaan werd komt niet eens in het spel.
// Het spel (spel/kern/oor.gd) praat ermee met berichten, via de brug:   ontvang({ soort: 'oor.beurt', ... }, meld)
//
// Van het spel:                                                     Naar het spel:
//   oor.laad {}         begin met ophalen; mag vaker                  oor.toestand { naam: 'laadt' | 'klaar', deel: 0..1 }
//   oor.mic {}          vraag om de microfoon (vanuit een tik)        oor.mic { stand: 'vraagt' | 'mag' | 'nee', waarom }
//   oor.beurt { nr, verwacht: ['naam_baa'], seconden }                oor.open { nr }, dan oor.sterkte { nr, hard: 0..1 }, en een keer
//   oor.dicht { ja }    het spel zegt zelf iets, of is net stil       oor.uitslag { nr, hoe: 'goed' | 'stem' | 'stil' | 'geen' | 'weg', wie }
//   oor.stop {}         de beurt hoeft niet meer
//   oor.sluit {}        laat de microfoon los
// ?oor=nep zet er een nagedaan oor voor in de plaats (nep.js), voor de proefspeler.
import { Luister } from './luister.js';
import { Microfoon } from './microfoon.js';
import { nep } from './nep.js';

/** Zo lang na de laatste beurt blijft de microfoon nog open: opengaan duurt op een telefoon een halve tel, en een kind dat vlug roept is dan al klaar. */
const LOS_NA_MS = 120000;
/** Komt er zo lang geen antwoord op de vraag om de microfoon, dan gaat de beurt niet door. */
const VRAAG_MS = 8000;
/** Lukte het laden niet, dan proberen we het na zo lang nog eens, bij de volgende beurt. */
const NOG_EENS_MS = 20000;

let meld = () => {};
let beurt = null;                                // { nr, open: loopt de microfoon, zonder: zoveel tellen kwam er geen geluid, wacht }
let losNa = 0, weg = 0;                          // weg = hoe vaak de app al uit beeld was
let spel = false, zweeg = -1e9;                  // zegt het spel nu iets, en wanneer hield het op
const mic = new Microfoon((pcm) => blok(pcm));
const luister = fetch(new URL('kaartjes.json', import.meta.url)).then((r) => r.json()).catch(() => ({ leeg: 1, vast: [], kaart: {} }))      // zonder kaartjes telt elke stem
  .then((k) => new Luister(k));
let l = null;
luister.then((x) => { l = x; });

// ------------------------------------------------------------------ de twee werkers
const werkers = { stem: null, taal: null };      // { w, klaar, stuk: wanneer }
function start(rol) {
  const oud = werkers[rol];
  if (oud && !(oud.stuk && performance.now() - oud.stuk > NOG_EENS_MS)) return;
  const d = werkers[rol] = { w: null, klaar: false, stuk: 0 };
  const om = (fout) => {
    if (werkers[rol] !== d || d.stuk) return;
    console.warn(`oor (${rol}):`, fout);
    d.w?.terminate();
    d.klaar = false; d.stuk = performance.now();
    if (rol === 'taal' && l) { l.model = false; l.antwoord(d.vraag, null); klaarmaken(); }
  };
  try { d.w = new Worker(new URL('werker.js', import.meta.url), { type: 'module', name: 'oor-' + rol }); } catch (e) { om(e); return; }
  d.w.onerror = (e) => { e.preventDefault?.(); om(e.message || 'start niet'); };
  d.w.onmessage = ({ data: m }) => {
    if (werkers[rol] !== d) return;
    if (m.soort === 'fout') om(m.fout);
    else if (m.soort === 'voortgang') meld('oor.toestand', { naam: 'laadt', deel: m.binnen / m.totaal });
    else if (m.soort === 'geladen') { d.klaar = true; if (rol === 'taal') meld('oor.toestand', { naam: 'klaar', deel: 1 }); }
    else if (m.soort === 'blok') neem(m.pcm, m.kans);
    else if (m.soort === 'gehoord') { laatste = m; l.antwoord(m.nr, m); klaarmaken(); }
  };
  d.w.postMessage({ soort: 'laad', rol });
}
let laatste = null;
/** Alleen voor de proeven: de luisteraar, de microfoon, en het laatste antwoord van de herkenner. */
export const binnenin = () => ({ luister: l, mic, werkers, laatste });

function blok(pcm) {
  if (mic.gedempt || document.hidden) return;    // een telefoontje: die stilte is geen stilte van het kind
  if (beurt) beurt.zonder = 0;
  if (werkers.stem?.klaar) werkers.stem.w.postMessage({ soort: 'blok', pcm }, [pcm.buffer]); else neem(pcm, null);
}

function neem(pcm, kans) {
  if (!l) return;
  l.model = !!werkers.taal?.klaar;
  l.blok(pcm, kans);
  if (l.vraag) {
    const v = l.vraag, d = werkers.taal;
    l.vraag = null; d.vraag = v.nr;
    d.w.postMessage({ soort: 'hoor', ...v }, [v.pcm.buffer]);
  }
  klaarmaken();
  if (beurt?.open && l.n % 3 === 0) meld('oor.sterkte', { nr: beurt.nr, hard: Math.round(100 * l.sterkte) / 100 });
}

/** Is de beurt beslist, dan hoort het spel dat meteen. */
function klaarmaken() {
  if (!l?.uitslag) return;
  const { nr, soort: hoe, wie, na } = l.uitslag;
  l.uitslag = null;
  if (beurt?.nr === nr) rond({ hoe, wie, na: Math.round(1000 * na) / 1000 });
}

// ------------------------------------------------------------------ een beurt
function rond(uit) {
  const b = beurt;
  if (!b) return;
  beurt = null;
  clearInterval(b.wacht);
  l?.stop();
  straksLos();
  meld('oor.uitslag', { nr: b.nr, wie: '', ...uit });
}

function straksLos() { clearTimeout(losNa); losNa = setTimeout(() => { if (!beurt) mic.sluit(); }, LOS_NA_MS); }

/** Elke seconde. Er horen dertig blokken per tel te komen; blijft dat weg, dan eerst wekken, dan opnieuw openen, dan opgeven. */
function waak(b) {
  if (beurt !== b || document.hidden) return;
  b.zonder++;
  if (!b.open) return;
  if (b.zonder === 2) mic.wek();
  else if (b.zonder === 4) { mic.sluit(); mic.open().catch(() => { if (beurt === b) rond({ hoe: 'geen' }); }); } else if (b.zonder >= 8) rond({ hoe: 'geen' });
}

/** Belt `vraagt` als de browser nu een vraag laat zien. Zegt hij dat niet, dan is een halve seconde wachten het antwoord. */
function alsHijVraagt(vraagt) {
  const stand = navigator.permissions?.query({ name: 'microphone' }).then((m) => m.state).catch(() => '') ?? Promise.resolve('');
  stand.then((m) => { if (m === 'prompt') vraagt(); else if (!m) setTimeout(vraagt, 500); });
}
const terugInBeeld = () => new Promise((ok) => {
  const kijk = () => { if (document.hidden) return; document.removeEventListener('visibilitychange', kijk); ok(); };
  document.addEventListener('visibilitychange', kijk); kijk();
});

const doe = {
  laad() { start('stem'); start('taal'); },
  /** Alleen om toestemming vragen. De microfoon blijft daarna nog even open, want er wordt zo geluisterd. */
  async mic() {
    let af = false;
    alsHijVraagt(() => { if (!af) meld('oor.mic', { stand: 'vraagt' }); });
    for (;;) {
      const keer = weg;
      try { await mic.open(); af = true; if (!beurt) straksLos(); meld('oor.mic', { stand: 'mag' }); return; }
      catch (e) {
        if (keer !== weg) { await terugInBeeld(); continue; }                  // de app was even weg terwijl de vraag er stond: dat is geen nee
        af = true;
        meld('oor.mic', { stand: 'nee', waarom: e?.soort || 'kan niet' });
        return;
      }
    }
  },
  async beurt({ nr, verwacht, seconden }) {
    rond({ hoe: 'weg' });
    clearTimeout(losNa);
    doe.laad();                                  // mislukte het laden eerder, dan nu nog eens
    const b = beurt = { nr, zonder: 0, open: false, wacht: 0 };
    if (document.hidden) { rond({ hoe: 'weg' }); return; }
    await luister;
    const wekker = setTimeout(() => { if (beurt === b && !b.open) { mic.sluit(); rond({ hoe: 'geen' }); } }, VRAAG_MS);
    if (mic.weg) l.wis();
    try { await mic.open(); } catch (e) { if (beurt === b) rond({ hoe: 'geen', waarom: e?.soort }); return; } finally { clearTimeout(wekker); }
    if (beurt !== b) { if (!beurt) straksLos(); return; }
    b.open = true; b.zonder = 0;
    b.wacht = setInterval(() => waak(b), 1000);
    l.begin({ nr, verwacht, seconden, ...(!spel && { zweeg: Math.min(60, (performance.now() - zweeg) / 1000) }) });
    meld('oor.open', { nr });
  },
  dicht({ ja }) { if (spel && !ja) zweeg = performance.now(); spel = !!ja; luister.then((x) => x.dicht(spel)); },
  stop() { rond({ hoe: 'weg' }); },
  sluit() { rond({ hoe: 'weg' }); clearTimeout(losNa); mic.sluit(); },
};

// ------------------------------------------------------------------ de app gaat weg, of de toestemming verandert
document.addEventListener('visibilitychange', () => {
  if (!document.hidden) return;
  weg++;
  rond({ hoe: 'weg' });
  mic.sluit(true);                               // het lampje van de microfoon gaat uit
});
let mocht = '';
/** Zit er een microfoon op dit toestel? Dat mag een pagina weten zonder te vragen; alleen niet welke. Weet de browser het niet, dan doen we alsof. */
const isErEen = async () => { try { return (await navigator.mediaDevices.enumerateDevices()).some((d) => d.kind === 'audioinput'); } catch { return true; } };
/** Mag de microfoon al, of zet een groot mens hem later aan bij het slotje: dan hoort het spel dat meteen. */
function kijkOfHetMag() {
  navigator.permissions?.query({ name: 'microphone' }).then((m) => {
    const kijk = async () => {
      const was = mocht;
      mocht = m.state;
      if (m.state === 'denied') { if (was !== 'denied') meld('oor.mic', { stand: 'nee', waarom: 'geweigerd' }); return; }
      if (was === 'granted') return;
      const er = await isErEen();
      if (!er) meld('oor.mic', { stand: 'nee', waarom: 'geen microfoon' });      // dan hoeft er niemand gehaald te worden
      else if (m.state === 'granted') meld('oor.mic', { stand: 'mag' });
    };
    m.onchange = kijk; kijk();
  }).catch(() => {});
}

const nepOor = new URLSearchParams(location.search).get('oor') === 'nep' ? nep() : null;
let eerste = true;
/** Een bericht van het spel. Hier komt nooit een fout uit: een oor dat stuk is, is hooguit doof. */
export async function ontvang(bericht, meld_) {
  meld = meld_;
  const wat = bericht.soort.replace(/^oor\./, '');
  if (nepOor) { nepOor.ontvang(wat, bericht, meld); return; }
  if (eerste) { eerste = false; kijkOfHetMag(); }
  try { await doe[wat]?.(bericht); } catch (e) { console.warn('oor:', wat, e); if (wat === 'beurt') rond({ hoe: 'geen' }); }
}
