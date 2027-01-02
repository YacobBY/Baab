// SPDX-License-Identifier: GPL-3.0-or-later
// De service worker van Baab.  (Naar Leesspel.)  Hij doet twee dingen:
//  1. de kleine bestanden bewaren, zodat het spel zonder internet start;
//  2. een nieuwe versie klaarzetten, helemaal: ook de grote bestanden. Pas als alles er is gaat hij in, bij het openen van het spel ('wissel' van waker.js).
//     Valt de lijn intussen weg, dan blijft de oude versie werken, ook zonder internet.
// De koppen COOP en COEP van Leesspel zitten hier met opzet niet in: ons oor rekent met een draad en heeft ze niet nodig, en Safari weigert er een werker om.
// De allereerste keer haalt de pagina de grote bestanden zelf (waker.js, met de voortgang in beeld, en straks.js). Wat groot is en van het oor, bewaart het oor.
// gereedschap/spel/pagina.sh vult de lijsten in. Verandert er een bestand, dan verandert dit bestand mee, en ziet de browser een nieuwe versie.
const KLEIN = {
 "Knopletter.ttf": "8019a6e3198a",
 "bestanden.js": "a22688fb5a44",
 "brug.js": "ed825780f585",
 "icoon-192.png": "d981ccffeff1",
 "icoon-512.png": "36da94d67eb7",
 "index.audio.position.worklet.js": "be33985bc716",
 "index.audio.worklet.js": "5b476a9c9ce6",
 "index.html": "2b326ef02e97",
 "index.js": "9a877f4a2f7f",
 "manifest.json": "93bc8eefe6e2",
 "oefenblad.js": "669f43975a61",
 "oor/BRON.txt": "244208c1415c",
 "oor/bestanden.js": "ccea6f3c2235",
 "oor/haal.js": "e42eefb993ad",
 "oor/herkenner.js": "2ce6b1df210c",
 "oor/kaart.js": "ac641f15f514",
 "oor/kaartjes.json": "370f682ad678",
 "oor/luister.js": "7847ce2fec00",
 "oor/microfoon.js": "ff29561e883a",
 "oor/nep.js": "56656aaf456a",
 "oor/omreken.js": "b9c954ca08ec",
 "oor/oor.js": "8e1230708a95",
 "oor/opname-worklet.js": "0f3111df3f01",
 "oor/stem.js": "e059eddff408",
 "oor/werker.js": "18e4598c6321",
 "opslag.js": "5907752fb6e4",
 "straks.js": "77c09cc52104",
 "toestel.js": "3bf9f4a1a379",
 "wacht.png": "e5751383a298",
 "wachtletters.js": "99ad9137b4eb",
 "wachtnamen.js": "5a41d9c5edc5",
 "wachtspel.js": "57a03b78c4cf",
 "waker.js": "577356ccf599"
};
const GROOT = {
 "index.wasm": "8aaa40f5e568",
 "index.pck": "4e0e46b0aa47",
 "straks.pck": "a0e15c03c622",
 "verhaal2.pck": "8a862cdfe74f",
 "verhaal3.pck": "c606b8f7e349",
 "verhaal4.pck": "02c650972ec7",
 "verhaal5.pck": "6a8debad0a63",
 "verhaal6.pck": "d7f0260169c0",
 "verhaal7.pck": "2cfaea443952",
 "verhaal8.pck": "105e8d0fd58f",
 "verhaal11.pck": "43dc17c696f4",
 "verhaal14.pck": "b8017da168ec",
 "verhaal17.pck": "588aec312c36",
 "verhaal20.pck": "5c86b4168150"
};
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
