// SPDX-License-Identifier: GPL-3.0-or-later
// De pagina-kant van de brug (de Godot-kant is kern/brug.gd). Zet window.BaabBrug neer voor Godot start.  (Naar Leesspel.)
// Een JSON-tekst per bericht, in beide richtingen: {"soort": "scherm", "gegevens": {...}}.
// Wat met `oor.` begint is van het oor. Dat is een eigen stuk (oor/oor.js) met een functie:  ontvang({ soort, ...gegevens }, meld)
// De brug haalt het pas op als er een bericht voor is, en weet er verder niets van.
import './opslag.js';                          // voor Godot start
import { OOR } from './bestanden.js';          // zit het oor in deze uitgave? (gereedschap/spel/pagina.sh)

// Firefox zegt "de pagina gaat weg" zodra er een bestand bewaard wordt, ook al blijft de pagina staan. Godot stopt het spel als het dat hoort, en dan staat alles stil tot je
// herlaadt. Daarom hoort Godot het niet. Gaat de pagina echt weg, dan mist het spel niets: het bewaart al bij elke verandering.
window.addEventListener('beforeunload', (e) => e.stopImmediatePropagation(), true);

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
  /** "Voor grote mensen": het spel van een profiel als bestand op dit toestel zetten. Het gaat nergens heen. */
  bewaar_bestand({ naam, tekst }) {
    const a = document.createElement('a'), adres = URL.createObjectURL(new Blob([tekst], { type: 'application/json' }));
    a.href = adres; a.download = naam; a.hidden = true; document.body.append(a); a.click(); a.remove();
    setTimeout(() => URL.revokeObjectURL(adres), 60000);
  },
  /** Oefenbladen met de letters die het kind kent, om te printen (oefenblad.js). Het blad wordt hier gemaakt, en gaat nergens heen. */
  oefenblad(g) { import('./oefenblad.js').then((m) => m.print_(g)); },
  /** Een profiel krijgt een naam: het toestel vraagt erom met zijn eigen toetsenbord. De naam blijft op dit toestel. */
  vraag_naam({ nu }) {
    const t = prompt('Naam van dit profiel', nu ?? '');
    if (t !== null) meld('naam', { tekst: t.slice(0, 40) });
  },
  /** En zo'n bestand weer openen. Het toestel vraagt alleen welk bestand als een mens zelf op een knop van de pagina tikt (in Firefox telt een tik in het spel daar niet voor):
   *  daarom komt er een vel met die knop. Alleen de tekst van het bestand gaat naar het spel, en die blijft hier. */
  open_bestand() {
    document.getElementById('kiesbestand')?.remove();
    const vel = document.createElement('div'), kies = document.createElement('label'), nee = document.createElement('button'), i = document.createElement('input');
    vel.id = 'kiesbestand';
    vel.style.cssText = 'position:fixed;inset:0;z-index:9;display:flex;flex-direction:column;gap:16px;align-items:center;justify-content:center;background:rgba(75,63,82,.6);font:600 20px system-ui,sans-serif';
    const vorm = 'box-sizing:border-box;width:min(280px,80vw);padding:16px 20px;border-radius:12px;border:3px solid #6b5876;color:#4b3f52;text-align:center;cursor:pointer;font:inherit;';
    kies.textContent = 'Kies het bestand'; kies.style.cssText = vorm + 'background:#cbb9e6';
    nee.textContent = 'Toch niet'; nee.type = 'button'; nee.style.cssText = vorm + 'background:#fffaf0';
    i.type = 'file'; i.accept = '.json,application/json'; i.style.cssText = 'position:absolute;width:1px;height:1px;opacity:0;pointer-events:none';
    i.addEventListener('change', async () => {
      const f = i.files?.[0];
      vel.remove();
      if (f) meld('bestand', { tekst: f.size > 4e6 ? '' : await f.text() });
    });
    nee.addEventListener('click', () => vel.remove());
    kies.append(i); vel.append(kies, nee); document.body.append(vel);
  },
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
