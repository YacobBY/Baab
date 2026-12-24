// SPDX-License-Identifier: GPL-3.0-or-later
// De service worker van Baab.  (Naar Leesspel.)  Hij doet twee dingen:
//  1. de kleine bestanden bewaren, zodat het spel zonder internet start;
//  2. een nieuwe versie klaarzetten, helemaal: ook de grote bestanden. Pas als alles er is gaat hij in, bij het openen van het spel ('wissel' van waker.js).
//     Valt de lijn intussen weg, dan blijft de oude versie werken, ook zonder internet.
// De koppen COOP en COEP van Leesspel zitten hier met opzet niet in: ons oor rekent met een draad en heeft ze niet nodig, en Safari weigert er een werker om.
// De allereerste keer haalt de pagina de grote bestanden zelf (waker.js, met de voortgang in beeld, en straks.js). Wat groot is en van het oor, bewaart het oor.
// gereedschap/spel/pagina.sh vult de lijsten in. Verandert er een bestand, dan verandert dit bestand mee, en ziet de browser een nieuwe versie.
const KLEIN = /*KLEIN*/{};
const GROOT = /*GROOT*/{};
const KAS = 'baab-bestanden';
const MAP = new URL(self.registration.scope).pathname;
const url = (naam, merk) => `${MAP}${naam}?h=${merk}`;

/** Haalt een bestand op en bewaart het, als het er nog niet is. Alleen met de goede inhoud: vlak na een uitgave geeft een server soms nog even het oude
 *  bestand, en dat zou hier voorgoed onder de nieuwe naam blijven staan. */
async function haal(kas, naam, merk) {
  if (await kas.match(url(naam, merk))) return;
  const a = await fetch(url(naam, merk), { cache: 'no-store' });     // nooit een oude kopie uit de gewone kas van de browser
  if (!a.ok) throw new Error(`${naam}: ${a.status}`);
  const som = new Uint8Array(await crypto.subtle.digest('SHA-256', await a.clone().arrayBuffer()));
  if (![...som].map((b) => b.toString(16).padStart(2, '0')).join('').startsWith(merk)) throw new Error(`${naam}: andere inhoud`);
  await kas.put(url(naam, merk), a);
}

self.addEventListener('install', (e) => e.waitUntil((async () => {
  const kas = await caches.open(KAS), eerste = !self.registration.active;
  await Promise.all(Object.entries(KLEIN).map(([naam, merk]) => haal(kas, naam, merk)));
  if (eerste) await self.skipWaiting();                              // de allereerste keer: meteen aan het werk
  else for (const [naam, merk] of Object.entries(GROOT)) await haal(kas, naam, merk);
})()));

self.addEventListener('activate', (e) => e.waitUntil((async () => {
  const kas = await caches.open(KAS), houden = new Set(Object.entries({ ...KLEIN, ...GROOT }).map(([naam, merk]) => new URL(url(naam, merk), location.href).href));
  await Promise.all((await kas.keys()).filter((k) => !houden.has(k.url)).map((k) => kas.delete(k)));
  await self.clients.claim();
})()));

self.addEventListener('message', (e) => { if (e.data === 'wissel') self.skipWaiting(); });

self.addEventListener('fetch', (e) => {
  const v = e.request, u = new URL(v.url);
  if (v.method !== 'GET' || u.origin !== location.origin || !u.pathname.startsWith(MAP)) return;
  const naam = u.pathname.slice(MAP.length) || 'index.html';
  if (!(naam in KLEIN)) return;                                      // groot of onbekend: rechtstreeks van het net
  e.respondWith((async () => await (await caches.open(KAS)).match(url(naam, KLEIN[naam])) || fetch(v))());
});
