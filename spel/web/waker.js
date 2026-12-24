// SPDX-License-Identifier: GPL-3.0-or-later
// De pagina-kant van sw.js: een nieuwe versie, en de twee grote bestanden van Godot.  (Naar Leesspel.)
import { GROOT } from './bestanden.js';        // gemaakt door gereedschap/spel/pagina.sh: { 'index.wasm': '<merk>', 'index.pck': '<merk>' }

const KAS = 'baab-bestanden';
/** Zo lang wacht het begin hoogstens op een nieuwe versie. Is die dan nog niet binnen, dan start de oude; de rest komt onder het spelen. */
const NIEUW_MS = 6000;
const na = (ms) => new Promise((ok) => setTimeout(ok, ms));
const eens = (doel, wat) => new Promise((ok) => doel.addEventListener(wat, ok, { once: true }));

/** Herlaadt hoogstens een keer per minuut; anders zou een browser die niet wil eeuwig rondgaan. */
async function herlaad() {
  if (Date.now() - (+sessionStorage.getItem('baab-herladen') || 0) < 60000) return;
  sessionStorage.setItem('baab-herladen', Date.now());
  console.log('[proef] herlaad: nieuwe versie');
  location.reload();
  await new Promise(() => {});                 // hierna start er niets meer
}

/**
 * Voor het spel begint: neem een nieuwe versie nu in gebruik, niet midden in het verhaal. sw.js meldt haar pas als ze helemaal binnen is.
 * De eerste keer wacht er niemand: dan zet sw.js alles klaar terwijl het spel al begint. Lukt het niet, dan speelt het gewoon van het net.
 */
export async function waker() {
  const sw = navigator.serviceWorker;
  if (!sw) return;
  try {
    const had = !!sw.controller, reg = await sw.register('sw.js', { updateViaCache: 'none' });
    if (!had) return;
    await Promise.race([reg.update().catch(() => {}), na(2500)]);      // zonder net meteen klaar
    const nieuw = reg.installing;
    if (nieuw) await Promise.race([new Promise((ok) => { nieuw.onstatechange = () => { if (nieuw.state !== 'installing') ok(); }; }), na(NIEUW_MS)]);
    if (!reg.waiting) return;
    const wissel = eens(sw, 'controllerchange');
    reg.waiting.postMessage('wissel');
    await Promise.race([wissel, na(4000)]);
    await herlaad();
  } catch (e) {                                  // een browser waarin alle cookies dicht zijn wil dit niet. Godot vraagt er straks ook naar, en dat nee leek dan een spel dat niet binnenkomt
    console.warn('zonder service worker:', e);
    sw.getRegistration = async () => undefined;
  }
}

/** Alleen met de goede inhoud: vlak na een uitgave kan een server nog het oude bestand geven, en dat bleef anders voorgoed staan. */
async function bewaar(kas, url, antwoord, merk) {
  try {
    const som = new Uint8Array(await crypto.subtle.digest('SHA-256', await antwoord.clone().arrayBuffer()));
    if ([...som].map((b) => b.toString(16).padStart(2, '0')).join('').startsWith(merk)) await kas.put(url, antwoord);
    else console.warn('niet bewaard, andere inhoud:', url);
  } catch { /* vol: dan de volgende keer weer van het net */ }
}

/**
 * Godot haalt index.wasm en index.pck met fetch(). Die gaan niet door de service worker (Firefox breekt een stroom door een service worker na 30 s af)
 * maar hier uit de kas, of van het net onder een naam met het merk van de inhoud erin. Zelfde merk = niet opnieuw ophalen, ook niet bij een nieuwe versie.
 */
export function grootUitKas() {
  const echt = window.fetch.bind(window);
  window.fetch = async (bron, opties) => {
    const naam = String(bron?.url || bron).split(/[?#]/)[0].split('/').pop();
    if (!(naam in GROOT)) return echt(bron, opties);
    const url = `${naam}?h=${GROOT[naam]}`, kas = await caches.open(KAS).catch(() => null), ligt = await kas?.match(url);
    console.log(`[proef] groot ${naam} ${ligt ? 'uit de kas' : 'van het net'}`);
    const vast = window.baabVast?.[naam];                                          // de pagina begon er al aan (shell.html)
    if (vast) delete window.baabVast[naam];
    if (ligt) { vast?.stop.abort(); return ligt; }
    const antwoord = await vast?.antwoord.catch(() => null) ?? await echt(url, { ...opties, cache: kas ? 'no-store' : 'default' });
    if (kas && antwoord.ok) bewaar(kas, url, antwoord.clone(), GROOT[naam]);
    return antwoord;
  };
}
