// SPDX-License-Identifier: GPL-3.0-or-later
// Het tweede pakket van het spel, straks.pck: alles van hoofdstukje 2 en verder (gereedschap/spel/splits.py). Ligt het al op het toestel, dan krijgt het spel het meteen. Anders haalt
// dit het op zodra het beginscherm er staat: het eerste bezoek hoeft er niet op te wachten. Het gaat in dezelfde kas als de rest, voor spelen zonder internet; een nieuwe uitgave haalt
// sw.js zelf helemaal op. Het spel opent het pakket (kern/straks.gd).
//   straks(motor)               een keer, als de motor loopt
// Van het spel:   straks { nodig }         er wacht een kind op: haal het nu, en zeg hoe ver het is. false = het wacht niet meer
//                 wacht { ja }             hang het wachtvel met het spelletje ervoor, of haal het weg. Het antwoord is hetzelfde bericht terug
// Naar het spel:  straks { deel: 0.4 }     zoveel is er binnen      straks { pad }   het ligt klaar      straks { mis }   het lukte net niet; straks probeert de pagina het weer
// Achter het vraagteken: straks=nee: het komt nooit. Zo ziet de proefspeler of hoofdstukje 1 echt zonder kan.
import { doe } from './brug.js';
import { STRAKS } from './bestanden.js';       // { naam, merk, bytes }, of null: dan zit alles in index.pck (gereedschap/spel/pagina.sh)

const KAS = 'baab-bestanden', PAD = '/tmp/straks.pck', STIL_MS = 20000;      // komt er zo lang niets binnen, dan begint het opnieuw
const schil = window.baabSchil, { meld, staat } = window.BaabBrug, nooit = new URLSearchParams(location.search).get('straks') === 'nee';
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
  if (nooit) for (let i = 0; i < 3; i++) meld('straks', { mis: 'mag niet' });
  vraag(); luister();
};

/** Alleen met de goede inhoud: vlak na een uitgave kan de server nog het oude bestand geven, of al dat van de volgende. */
async function klopt(bytes) {
  if (!window.crypto?.subtle) return true;                                   // een gewoon http-adres in huis
  const som = new Uint8Array(await crypto.subtle.digest('SHA-256', bytes));
  return [...som].map((b) => b.toString(16).padStart(2, '0')).join('').startsWith(STRAKS.merk);
}

async function vanHetNet(url) {
  const af = new AbortController(), bytes = new Uint8Array(STRAKS.bytes);
  let klok = setTimeout(() => af.abort(), STIL_MS), n = 0;
  try {
    const a = await fetch(url, { cache: 'no-store', signal: af.signal });
    if (!a.ok) throw new Error(`${STRAKS.naam}: ${a.status}`);
    for (const lezer = a.body.getReader(); ;) {
      const { done, value } = await lezer.read();
      if (done) break;
      clearTimeout(klok); klok = setTimeout(() => af.abort(), STIL_MS);
      if (n + value.length > bytes.length) { af.abort(); throw new Error(`${STRAKS.naam}: te groot`); }
      bytes.set(value, n); n += value.length;
      schil.toonDeel(n / bytes.length);
      if (wachtEr) meld('straks', { deel: n / bytes.length });
    }
  } finally { clearTimeout(klok); }
  if (n < bytes.length || !await klopt(bytes)) throw new Error(`${STRAKS.naam}: andere inhoud`);
  return bytes;
}

export async function straks(motor) {
  if (!STRAKS || nooit) return;
  const url = `${STRAKS.naam}?h=${STRAKS.merk}`, kas = await window.caches?.open(KAS).catch(() => null), ligt = await kas?.match(url).catch(() => null);
  let bytes = ligt && new Uint8Array(await ligt.arrayBuffer());
  if (!bytes && !wachtEr) await Promise.race([staat, gevraagd]);
  for (let pauze = 3000; !bytes; pauze = Math.min(60000, pauze * 2)) {
    try {
      bytes = await vanHetNet(url);
      kas?.put(url, new Response(bytes)).catch(() => {});                    // vol: dan de volgende keer weer van het net
    } catch (e) {
      console.warn('straks:', e.message);
      const nogEens = gevraagd;
      meld('straks', { mis: e.message });
      await Promise.race([na(wachtEr ? 1500 : pauze), nogEens, new Promise((ok) => addEventListener('online', ok, { once: true }))]);
    }
  }
  console.log(`[proef] straks ${ligt ? 'uit de kas' : 'van het net'} ms=${Math.round(performance.now())}`);
  motor.copyToFS(PAD, bytes);
  meld('straks', { pad: PAD });
}
