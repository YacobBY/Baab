// SPDX-License-Identifier: GPL-3.0-or-later
// De kaartjes: wat het oor kan verwachten, en wanneer iets er genoeg op lijkt.  (kaartjes.json)
//
// De herkenner schrijft hier geen woorden op die we dan vergelijken. Een "baa" van een kwart seconde leest hij vaak als niets, terwijl باء het eerste was waar hij
// verder aan dacht. Daarom geeft hij per woord een getal: de logaritme van de kans dat hij precies dat zou opschrijven. 0 = zeker, -3 = een op de twintig,
// -10 = bijna niet. Hoe beter de klank past, hoe hoger; zo is het vanzelf een soepele vergelijking. Bij elk kaartje staat:
//   zo       zo schrijft hij het zelf op, ook als een Nederlands kind het zegt. De kansen tellen op
//   grens    hierboven lijkt het er genoeg op. Bij iets heel anders komt een op de tien keer toch zo hoog; meer mag niet
// En voor alles samen:
//   leeg     is de kans dat er niets gezegd werd groter dan dit, dan was het een kuch, een tik of muziek
//   vast     twee woorden die er niet op lijken, en altijd meegaan: past er een daarvan beter, dan was het dat

const som = (l) => { const h = Math.max(...l); return h === -Infinity ? h : h + Math.log(l.reduce((s, x) => s + Math.exp(x - h), 0)); };
const vast = (k, verwacht) => k.vast.filter((id) => !verwacht.includes(id)).slice(0, 2);

/** Alle woorden die mee moeten naar de herkenner. */
export function woordenVan(k, verwacht) {
  return [...new Set([...verwacht, ...vast(k, verwacht)].flatMap((id) => k.kaart[id]?.zo ?? []))];
}

/** Werd er iets gezegd, denkt de herkenner? */
export const gezegd = (k, uit) => uit.leeg < k.leeg;

/** Hoe goed past elk verwacht kaartje? Vanaf 0 lijkt het er genoeg op. uit = { leeg, past: { woord: getal } } */
export function past(k, verwacht, uit) {
  const hoog = (id) => som(k.kaart[id].zo.map((w) => uit.past[w] ?? -Infinity)), anders = Math.max(...vast(k, verwacht).map(hoog));
  return verwacht.map((id) => {
    if (!k.kaart[id]) return 0;                  // dit kaartje kennen we niet: dan telt elke stem
    const h = hoog(id);
    return h > anders ? h - k.kaart[id].grens : -Infinity;
  });
}

/** Welk kaartje was het? '' = geen. Bij bootjes het kaartje dat het meest boven zijn eigen grens uitkomt. */
export function kies(k, verwacht, uit) {
  if (!gezegd(k, uit)) return '';
  const p = past(k, verwacht, uit), top = Math.max(...p);
  return top >= 0 ? verwacht[p.indexOf(top)] : '';
}
