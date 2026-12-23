// SPDX-License-Identifier: GPL-3.0-or-later
// De kaartjes: wat het oor kan verwachten, en wanneer iets er genoeg op lijkt.  (kaartjes.json)
//
// De herkenner schrijft hier geen woorden op die we dan vergelijken. Een "baa" van een kwart seconde leest hij vaak als niets, terwijl باء het eerste was waar hij
// verder aan dacht. Daarom geeft hij per woord een getal: de logaritme van de kans dat hij precies dat zou opschrijven. 0 = zeker, -3 = een op de twintig,
// -10 = bijna niet. Hoe beter de klank past, hoe hoger; zo is het vanzelf een soepele vergelijking. Bij elk kaartje staat:
//   zo       zo schrijft hij het zelf op, als een kind of een juf het zegt. De kansen tellen op
//   grens    hierboven lijkt het er genoeg op. Dat is laag: ook een zacht of kort "baa" telt
//   naast    een paar andere woorden, en hoeveel beter het kaartje moet passen dan dat (onder nul: zoveel slechter mag ook). Bij iets anders komt elk kaartje
//            een beetje mee omhoog: "taa" past ook bij Baa. Maar طا past dan nog beter, en daaraan is te horen dat het geen Baa was
//   begin    alleen bij een woord: het kaartje van zijn eerste stuk. Zegt een kind "baa..." en dan pas de b, dan is het nog niet klaar (luister.js)
// En voor alles samen:
//   leeg     is de kans dat er niets gezegd werd kleiner dan dit, dan zijn het zeker woorden. Is ze groter (een kuch, een lach), dan moet het beter passen

/** Zoveel beter, per stap boven `leeg`. Meer laat zachte roepen vallen, minder laat bij Alif kuchen en lachen door. */
const TWIJFEL = 1.5;

const som = (l) => { const h = Math.max(...l); return h === -Infinity ? h : h + Math.log(l.reduce((s, x) => s + Math.exp(x - h), 0)); };

/** Alle woorden die mee moeten naar de herkenner. */
export function woordenVan(k, verwacht) {
  const kaartjes = verwacht.flatMap((id) => [id, k.kaart[id]?.begin]).map((id) => k.kaart[id]).filter(Boolean);
  return [...new Set(kaartjes.flatMap(({ zo, naast = {} }) => [...zo, ...Object.keys(naast)]))];
}

/** Werd er zeker iets gezegd? */
export const gezegd = (k, uit) => uit.leeg < k.leeg;

/** Hoeveel zit elk verwacht kaartje boven zijn lat? Vanaf 0 lijkt het er genoeg op. uit = { leeg, past: { woord: getal } } */
export function past(k, verwacht, uit) {
  const kans = (w) => uit.past[w] ?? -Infinity, twijfel = TWIJFEL * Math.max(0, uit.leeg - k.leeg);
  return verwacht.map((id) => {
    if (!k.kaart[id]) return gezegd(k, uit) ? 0 : -Infinity;        // dit kaartje kennen we niet: dan telt alles wat gezegd wordt
    const { zo, grens, naast = {} } = k.kaart[id], h = som(zo.map(kans));
    return h === -Infinity ? h : Math.min(h - grens - twijfel, ...Object.entries(naast).map(([w, meer]) => h - kans(w) - meer));
  });
}

/** Welk kaartje was het? '' = geen. Bij bootjes het kaartje dat het meest boven zijn eigen lat uitkomt. */
export function kies(k, verwacht, uit) {
  const p = past(k, verwacht, uit), top = Math.max(...p);
  return top >= 0 ? verwacht[p.indexOf(top)] : '';
}

/** Klonk alleen het begin van dit woord? */
export function begonnen(k, id, uit) {
  const b = k.kaart[id]?.begin;
  return !!b && !kies(k, [id], uit) && kies(k, [b], uit) === b;
}
