// SPDX-License-Identifier: GPL-3.0-or-later
// De pakketten die na het begin komen (gereedschap/spel/splits.py): straks.pck met hoofdstukje 2 en verder, en dan een per verhaal: verhaal2.pck tot en met verhaal7.pck. Ligt er een al op het toestel, dan krijgt het spel het
// meteen. Anders haalt dit ze na elkaar op zodra het beginscherm er staat: het eerste bezoek hoeft er niet op te wachten. Ze gaan in dezelfde kas als de rest, voor spelen zonder
// internet; een nieuwe uitgave haalt sw.js zelf helemaal op. Het spel opent ze (kern/straks.gd).
//   straks(motor)               een keer, als de motor loopt
// Van het spel:   straks { nodig }         er wacht een kind op: haal het nu, en zeg hoe ver het is. false = het wacht niet meer
//                 wacht { ja }             hang het wachtvel met het spelletje ervoor, of haal het weg. Het antwoord is hetzelfde bericht terug
// Naar het spel:  straks { deel: 0.4 }     zoveel is er binnen      straks { pad, nr }   het ligt klaar      straks { mis }   het lukte net niet; straks probeert de pagina het weer
// Achter het vraagteken: straks=nee: er komt er nooit een. Zo ziet de proefspeler of hoofdstukje 1 echt zonder kan. En verhaal2=nee: alleen het eerste komt; verhaal3=nee: alleen de eerste twee; verhaal4=nee: alleen de eerste drie; verhaal5=nee: alleen de eerste vier; verhaal6=nee: alleen de eerste vijf; verhaal7=nee: alleen de eerste zes.
import { doe } from './brug.js';
import { STRAKS } from './bestanden.js';       // [{ naam, merk, bytes }, ...], in de volgorde waarin ze komen; leeg: dan zit alles in index.pck (gereedschap/spel/pagina.sh)

const KAS = 'baab-bestanden', STIL_MS = 20000;                               // komt er zo lang niets binnen, dan begint het opnieuw
const schil = window.baabSchil, { meld, staat } = window.BaabBrug, wil = new URLSearchParams(location.search);
const PAKKETTEN = wil.get('straks') === 'nee' ? [] : STRAKS.slice(0, [2, 3, 4, 5].find((v) => wil.get(`verhaal${v}`) === 'nee') - 1 || undefined), nooit = PAKKETTEN.length < STRAKS.length;
let komt = PAKKETTEN.length;                                                 // zoveel pakketten zijn er nog onderweg
const na = (ms) => new Promise((ok) => setTimeout(ok, ms));
let wachtEr = false, vraag, gevraagd;
const luister = () => { gevraagd = new Promise((ok) => { vraag = ok; }); };
luister();

doe.wacht = async ({ ja }) => {
  if (ja) doe.scherm({ naam: 'wacht' });                                     // op een telefoon hangt de knop "volledig scherm" anders over de letters
  await schil.wachtvel(ja);
  meld('wacht', { ja });
};
doe.straks = ({ nodig }) => {
  wachtEr = nodig;
  if (!nodig) return;
  if (nooit && !komt) for (let i = 0; i < 3; i++) meld('straks', { mis: 'mag niet' });
  vraag(); luister();
};

/** Alleen met de goede inhoud: vlak na een uitgave kan de server nog het oude bestand geven, of al dat van de volgende. */
async function klopt(bytes, merk) {
  if (!window.crypto?.subtle) return true;                                   // een gewoon http-adres in huis
  const som = new Uint8Array(await crypto.subtle.digest('SHA-256', bytes));
  return [...som].map((b) => b.toString(16).padStart(2, '0')).join('').startsWith(merk);
}

async function vanHetNet(url, { naam, merk, bytes: groot }) {
  const af = new AbortController(), bytes = new Uint8Array(groot);
  let klok = setTimeout(() => af.abort(), STIL_MS), n = 0;
  try {
    const a = await fetch(url, { cache: 'no-store', signal: af.signal });
    if (!a.ok) throw new Error(`${naam}: ${a.status}`);
    for (const lezer = a.body.getReader(); ;) {
      const { done, value } = await lezer.read();
      if (done) break;
      clearTimeout(klok); klok = setTimeout(() => af.abort(), STIL_MS);
      if (n + value.length > bytes.length) { af.abort(); throw new Error(`${naam}: te groot`); }
      bytes.set(value, n); n += value.length;
      schil.toonDeel(n / bytes.length);
      if (wachtEr) meld('straks', { deel: n / bytes.length });
    }
  } finally { clearTimeout(klok); }
  if (n < bytes.length || !await klopt(bytes, merk)) throw new Error(`${naam}: andere inhoud`);
  return bytes;
}

async function haal(motor, pakket, nr) {
  const { naam, merk } = pakket, pad = `/tmp/${naam}`;
  const url = `${naam}?h=${merk}`, kas = await window.caches?.open(KAS).catch(() => null), ligt = await kas?.match(url).catch(() => null);
  let bytes = ligt && new Uint8Array(await ligt.arrayBuffer());
  if (!bytes && !wachtEr) await Promise.race([staat, gevraagd]);
  for (let pauze = 3000; !bytes; pauze = Math.min(60000, pauze * 2)) {
    try {
      bytes = await vanHetNet(url, pakket);
      kas?.put(url, new Response(bytes)).catch(() => {});                    // vol: dan de volgende keer weer van het net
    } catch (e) {
      console.warn('straks:', e.message);
      const nogEens = gevraagd;
      meld('straks', { mis: e.message });
      await Promise.race([na(wachtEr ? 1500 : pauze), nogEens, new Promise((ok) => addEventListener('online', ok, { once: true }))]);
    }
  }
  console.log(`[proef] ${naam.split('.')[0]} ${ligt ? 'uit de kas' : 'van het net'} ms=${Math.round(performance.now())}`);
  motor.copyToFS(pad, bytes);
  komt--;
  meld('straks', { pad, nr });
}

/** Na elkaar: wie op een later verhaal wacht heeft de pakketten van ervoor ook nodig. */
export async function straks(motor) { for (const [nr, pakket] of PAKKETTEN.entries()) await haal(motor, pakket, nr); }
