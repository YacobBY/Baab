// SPDX-License-Identifier: GPL-3.0-or-later
// De pagina-kant van de brug (de Godot-kant is kern/brug.gd). Zet window.BaabBrug neer voor Godot start.  (Naar Leesspel.)
// Een JSON-tekst per bericht, in beide richtingen: {"soort": "scherm", "gegevens": {...}}.
// Wat met `oor.` begint is van het oor. Dat is een eigen stuk (oor/oor.js) met een functie:  ontvang({ soort, ...gegevens }, meld)
// De brug haalt het pas op als er een bericht voor is, en weet er verder niets van.
import './opslag.js';                          // voor Godot start
import { OOR } from './bestanden.js';          // zit het oor in deze uitgave? (gereedschap/spel/pagina.sh)

let naarGodot = null, geefStand = null, standTekst = '{}', oor = null, staatEr;
const wachtrij = [], zonderOor = !OOR || new URLSearchParams(location.search).get('oor') === 'geen';

/** Pagina -> spel. Het spel leest het in zijn volgende beeld. */
function meld(soort, gegevens = {}) {
  const tekst = JSON.stringify({ soort, gegevens });
  if (soort === 'oor.mic') dispatchEvent(new CustomEvent(soort, { detail: gegevens }));      // voor toestel.js
  if (naarGodot) naarGodot(tekst); else wachtrij.push(tekst);
}

/** Alle berichten wachten op dezelfde belofte, dus ze komen op volgorde aan. Lukt het ophalen niet, dan probeert het volgende bericht het weer. */
async function naarOor(bericht) {
  try {
    if (zonderOor) throw new Error('er is geen oor');
    await (await (oor ??= import('./oor/oor.js'))).ontvang(bericht, meld);
  } catch (e) {
    if (!zonderOor) { oor = null; console.warn('het oor doet het niet:', bericht.soort, e); }
    meld('oor.toestand', { naam: 'geen' });
  }
}

/** Wat de pagina doet bij een bericht van het spel. straks.js zet er zijn eigen bij. */
export const doe = {
  staat() { staatEr(); },
  scherm({ naam }) { document.documentElement.dataset.scherm = naam; },      // op een telefoon is er alleen bij de titel plaats voor de knop "volledig scherm"
};

window.BaabBrug = {
  /** Wordt waar als de titel van het spel er staat. */
  staat: new Promise((ok) => { staatEr = ok; }),
  /** Godot belt dit een keer, met zijn twee callbacks. */
  verbind(bericht, stand) {
    naarGodot = bericht; geefStand = stand;
    for (const tekst of wachtrij.splice(0)) naarGodot(tekst);
  },
  /** Spel -> pagina. */
  stuur(tekst) {
    const { soort, gegevens } = JSON.parse(tekst);
    if (soort.startsWith('oor.')) naarOor({ ...gegevens, soort }); else doe[soort]?.(gegevens);
  },
  zetStand(tekst) { standTekst = tekst; },
  /** Voor de proefspeler: wat is er NU te zien en te tikken? `knoppen` in css-pixels van het venster; {} = Godot draait nog niet. */
  stand() {
    geefStand?.();                             // belt Godot, en die belt meteen zetStand
    const s = JSON.parse(standTekst), c = document.getElementById('canvas'), r = c.getBoundingClientRect(), fx = r.width / c.width, fy = r.height / c.height;
    for (const [id, [x, y, b, h]] of Object.entries(s.knoppen ?? {})) s.knoppen[id] = [r.x + x * fx, r.y + y * fy, b * fx, h * fy];
    return s;
  },
  meld,
};
