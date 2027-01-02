// SPDX-License-Identifier: GPL-3.0-or-later
// Het toestel om het spel heen: geluid op een iPhone, de terugknop, cameragat en veegbalk, het scherm aan houden, volledig scherm, en de opslag laten staan.  (Naar Leesspel.)
import './brug.js';
const schil = window.baabSchil, meld = window.BaabBrug.meld;

// --- Een iPhone of iPad laat een pagina zwijgen als het schuifje op stil staat, behalve als ze zegt dat het om het geluid gaat. Hier gaat het om het geluid: een kind
// dat niet kan lezen hoort alles van Stip. Gaat de microfoon open, dan heet het anders (oor/microfoon.js).
if (navigator.audioSession) navigator.audioSession.type = 'playback';

// --- Zet de motor een beeld op het scherm, dan vraagt hij eerst of de schaar aanstaat (SCISSOR_TEST). Chrome weet dat zelf niet, en wacht dan elk beeld tot de grafische kaart met alles
// klaar is: op een toestel dat vier keer zo traag is gemiddeld 4 van de 16 ms die een beeld mag duren. Hier houden we het zelf bij.
const GL = window.WebGL2RenderingContext?.prototype, SCHAAR = 0x0c11;
if (GL) {
  const { enable, disable, getParameter } = GL, aan = new WeakMap();
  GL.enable = function (wat) { if (wat === SCHAAR) aan.set(this, true); enable.call(this, wat); };
  GL.disable = function (wat) { if (wat === SCHAAR) aan.set(this, false); disable.call(this, wat); };
  GL.getParameter = function (wat) { return wat === SCHAAR ? aan.get(this) ?? false : getParameter.call(this, wat); };
}

// --- De terugknop. Een eigen stap in de geschiedenis ligt bovenop; "terug" haalt hem eraf en is dan een bericht aan het spel.
// Chrome slaat een stap over die er voor de eerste tik lag, dus pas bij een tik leggen.
const eigen = () => history.state?.baab === 'terug';
function legStap() {
  if (eigen()) return;
  history.replaceState({ baab: 'basis' }, ''); history.pushState({ baab: 'terug' }, '');
}
addEventListener('popstate', () => { if (!eigen()) { legStap(); meld('terug'); } });

// --- Op het beginscherm zetten. Chrome en zijn familie zeggen wanneer dat kan, en vragen het zelf een keer (dat houden we niet tegen). Bij "Voor grote mensen" staat dan ook een knop: die
// stelt dezelfde vraag nog eens. In Firefox en Safari komt dit bericht nooit, en is er geen knop.
let instal = null;
addEventListener('beforeinstallprompt', (e) => { instal = e; });
addEventListener('appinstalled', () => { instal = null; meld('beginscherm', { ja: true }); });
window.BaabThuis = {
  kan: () => !!instal,
  async vraag() { const e = instal; if (!e) return; instal = null; try { await e.prompt(); meld('beginscherm', { ja: (await e.userChoice)?.outcome === 'accepted' }); } catch { meld('beginscherm', { ja: false }); } },
};

// --- Het scherm blijft aan zolang er gespeeld wordt: tot drie minuten na de laatste tik. Luisteren naar Stip is ook spelen.
const AAN_MS = 180000;
let slot = null, vraagt = false, tot = 0, klok = 0;
async function houdAan() {
  if (slot || vraagt || !navigator.wakeLock || document.visibilityState !== 'visible' || Date.now() > tot) return;
  vraagt = true;
  slot = await navigator.wakeLock.request('screen').catch(() => null);      // een bijna lege accu mag nee zeggen
  vraagt = false;
  slot?.addEventListener('release', () => { slot = null; });
}
document.addEventListener('visibilitychange', houdAan);

// --- Bij elke tik; en een keer vragen we de browser om het verhaal en het spraakmodel niet weg te gooien. De meeste browsers beslissen dat zelf. Firefox laat er een
// vraag voor zien: daar wachten we tot de microfoon geregeld is, want dan zit er een groot mens bij.
let gevraagd = false;
const metVraag = /firefox|fxios/i.test(navigator.userAgent);
function bewaar() {
  if (gevraagd) return;
  gevraagd = true;
  navigator.storage?.persist?.().catch(() => {});
}
if (metVraag) addEventListener('oor.mic', (e) => { if (e.detail.stand !== 'vraagt') setTimeout(bewaar, 1500); });
function gebaar() {
  legStap();
  tot = Date.now() + AAN_MS;
  clearTimeout(klok); klok = setTimeout(() => slot?.release(), AAN_MS);
  houdAan();
  if (!metVraag) bewaar();
}
for (const wat of ['pointerup', 'keydown']) addEventListener(wat, gebaar, { capture: true, passive: true });

// --- Cameragat en veegbalk: links, boven, rechts, onder, in css-pixels; alleen wat er over het spel zelf heen valt.
const meter = document.createElement('div');
meter.style.cssText = 'position:fixed;visibility:hidden;pointer-events:none;padding:env(safe-area-inset-top,0) env(safe-area-inset-right,0) env(safe-area-inset-bottom,0) env(safe-area-inset-left,0)';
document.body.appendChild(meter);
let vorige = '';
function randen() {
  const { x, b, w, eenheden } = schil, c = getComputedStyle(meter);
  const [links, boven, rechts, onder] = [c.paddingLeft, c.paddingTop, c.paddingRight, c.paddingBottom].map((v) => Math.round(parseFloat(v) || 0));
  const g = { vier: [Math.max(0, links - x), boven, Math.max(0, rechts - (w - x - b)), onder], breed: b, maat: eenheden }, nu = JSON.stringify(g);
  if (nu === vorige) return;
  vorige = nu;
  meld('randen', g);
}
addEventListener('resize', () => { randen(); setTimeout(randen, 350); });
randen();

// --- Volledig scherm. De knop is van de pagina en niet van het spel: een browser staat het alleen toe vanuit de tik zelf (Safari is daar streng in).
// Een iPhone kan het niet; daar blijft de knop weg. Weer eruit kan ook met Escape, een veeg of de terugknop.
const vol = document.getElementById('vol'), blad = document.documentElement, wilVol = blad.requestFullscreen || blad.webkitRequestFullscreen;
const isVol = () => !!(document.fullscreenElement || document.webkitFullscreenElement);
if (wilVol && (document.fullscreenEnabled || document.webkitFullscreenEnabled)) {
  const toon = () => {
    vol.classList.toggle('aan', isVol());
    vol.title = isVol() ? 'Volledig scherm uit' : 'Volledig scherm';
    vol.setAttribute('aria-label', vol.title);
    schil.leg(); setTimeout(schil.leg, 300);                         // niet elke browser meldt de nieuwe maat op tijd
  };
  vol.addEventListener('click', () => {
    const p = isVol() ? (document.exitFullscreen || document.webkitExitFullscreen).call(document) : wilVol.call(blad, { navigationUI: 'hide' });
    p?.catch?.((e) => console.log('volledig scherm gaat niet: ' + e.message));
    document.getElementById('canvas').focus({ preventScroll: true });
  });
  for (const wat of ['fullscreenchange', 'webkitfullscreenchange']) document.addEventListener(wat, toon);
  vol.hidden = false;
}
