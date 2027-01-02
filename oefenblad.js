// SPDX-License-Identifier: GPL-3.0-or-later
// Oefenbladen en een diploma om te printen, uit "Voor grote mensen". Een oefenblad: per letter een voorbeeld met pijltjes, een regel om over te trekken, en een lege regel. Vier letters op een blad. De streken komen uit het spel
// zelf, dus op papier gaat de pen precies zoals op het scherm. Alles blijft op dit toestel: het toestel print, of maakt er een pdf van.
//   print({ letters: [{ naam: 'Baa', zegt: 'b', streken: [[x, y, x, y, ...], ...], puntjes: [[x, y], ...] }], adres: '...' })      maten in letterhonderdsten: Alif is er 150 hoog, y omlaag, 0 = de schrijfregel
const S = 'http://www.w3.org/2000/svg';
const el = (soort, eigen = {}, ...in_) => { const e = document.createElementNS(S, soort); for (const [k, v] of Object.entries(eigen)) e.setAttribute(k, v); e.append(...in_); return e; };
const punten = (s) => { const uit = []; for (let i = 0; i + 1 < s.length; i += 2) uit.push([s[i], s[i + 1]]); return uit; };
const lijn = (p) => 'M' + p.map(([x, y]) => `${x.toFixed(1)} ${y.toFixed(1)}`).join('L');

/** Een letter met zijn midden op x, op de schrijfregel. soort: 'voorbeeld' (met pijltjes), 'stippels' (om over te trekken) of 'licht'. */
function letter(l, x, y, schaal, soort, wijst = true) {
  const alle = l.streken.map(punten), xs = [...alle.flat(), ...l.puntjes].map((p) => p[0]), midden = (Math.min(...xs) + Math.max(...xs)) / 2;
  const g = el('g', { transform: `translate(${x} ${y}) scale(${schaal}) translate(${-midden} 0)`, fill: 'none', 'stroke-linecap': 'round', 'stroke-linejoin': 'round' });
  const vol = soort === 'voorbeeld', kleur = vol ? '#4b3f52' : soort === 'licht' ? '#dcd6e0' : '#c9c0d0';
  for (const p of alle) {
    g.append(el('path', { d: lijn(p), stroke: kleur, 'stroke-width': vol ? 17 : 15 }));
    if (soort === 'stippels') g.append(el('path', { d: lijn(p), stroke: '#6b5876', 'stroke-width': 2.4, 'stroke-dasharray': '0.1 7' }));
  }
  for (const [a, b] of l.puntjes) g.append(vol ? el('circle', { cx: a, cy: b, r: 11, fill: kleur }) : el('circle', { cx: a, cy: b, r: 10, fill: soort === 'licht' ? '#f1edf3' : '#fff', stroke: kleur, 'stroke-width': 2.5 }));
  if (vol && wijst) alle.forEach((p, i) => {                           // waar je begint, en welke kant op: een pijltje op de lijn, en een nummer ernaast als er meer streken zijn
    const [a, b] = p[0]; let j = 1; while (j < p.length - 1 && Math.hypot(p[j][0] - a, p[j][1] - b) < 26) j++;
    const [c, d] = p[j], n = Math.hypot(c - a, d - b) || 1, u = [(c - a) / n, (d - b) / n], t = [a + u[0] * 26, b + u[1] * 26];
    g.append(el('path', { d: `M${a} ${b}L${t[0]} ${t[1]}`, stroke: '#fff', 'stroke-width': 3.2 }));
    g.append(el('path', { d: `M${t[0] + u[0] * 6} ${t[1] + u[1] * 6}L${t[0] - u[1] * 6} ${t[1] + u[0] * 6}L${t[0] + u[1] * 6} ${t[1] - u[0] * 6}Z`, fill: '#fff' }));
    if (alle.length > 1) g.append(el('text', { x: a - u[0] * 24, y: b - u[1] * 24 + 7, fill: '#6b5876', 'font-size': 22, 'font-weight': 700, 'text-anchor': 'middle', 'font-family': 'system-ui, sans-serif' }, String(i + 1)));
  });
  return g;
}

/** Een blok van 180 bij 62 mm: rechts het voorbeeld, links ervan twee regels. Je begint rechts. */
function blok(l) {
  const v = el('svg', { viewBox: '0 0 1800 620', class: 'blok' });
  v.append(el('rect', { x: 1400, y: 10, width: 390, height: 590, rx: 24, fill: '#fff7ec', stroke: '#cbb9e6', 'stroke-width': 4 }));
  const alle = [...l.streken.flatMap(punten), ...l.puntjes], boven = Math.min(...alle.map((p) => p[1])), onder = Math.max(...alle.map((p) => p[1])), breed = Math.max(...alle.map((p) => p[0])) - Math.min(...alle.map((p) => p[0]));
  const groot = Math.min(1.75, 330 / (breed + 40), 400 / (onder - boven + 40));
  v.append(letter(l, 1595, 245 - ((boven + onder) / 2) * groot, groot, 'voorbeeld'));
  v.append(el('text', { x: 1595, y: 560, 'text-anchor': 'middle', 'font-size': 50, 'font-weight': 700, fill: '#4b3f52', 'font-family': 'system-ui, sans-serif' }, l.naam));
  const klein = Math.min(1.0, 230 / (onder - boven + 24)), hoe = Math.max(210, breed * klein + 70), aantal = Math.min(6, Math.floor(1340 / hoe));
  for (const [r, soort] of [[0, 'stippels'], [1, 'licht']]) {
    const top = 10 + r * 300, regel = top + 135 - ((boven + onder) / 2) * klein;
    v.append(el('path', { d: `M20 ${top + 280}H1370`, stroke: '#e7dfea', 'stroke-width': 3 }));
    v.append(el('path', { d: `M20 ${regel.toFixed(1)}H1370`, stroke: '#b9aac6', 'stroke-width': 3, 'stroke-dasharray': '14 12' }));
    for (let i = 0; i < (r ? 1 : aantal); i++) v.append(letter(l, 1370 - hoe * (i + 0.5), regel, klein, soort));
  }
  return v;
}

const NAGEKEKEN = 'Het Arabisch is nog niet nagekeken door iemand die het van huis uit spreekt.';
const STIJL = `@media screen { #oefenblad { display: none } }
@media print { @page { size: A4 portrait; margin: 12mm } html, body { height: auto !important; min-height: 0 !important; overflow: visible !important; position: static !important; background: #fff !important; display: block !important }
 body > *:not(#oefenblad) { display: none !important } #oefenblad { display: block; font-family: system-ui, sans-serif; color: #4b3f52 }
 #oefenblad section { break-after: page; break-inside: avoid; width: 180mm; margin: 0 auto } #oefenblad section:last-of-type { break-after: auto }
 #oefenblad header { display: flex; justify-content: space-between; align-items: baseline; font-size: 13pt; margin: 0 0 3mm } #oefenblad header b { font-size: 17pt }
 #oefenblad .blok { display: block; width: 180mm; height: 62mm } #oefenblad footer { font-size: 7.5pt; color: #7d6f8e; margin-top: 2mm } * { -webkit-print-color-adjust: exact; print-color-adjust: exact }
 #oefenblad .diploma { box-sizing: border-box; height: 268mm; padding: 9mm; border: 2mm solid #6b5876; outline: 0.8mm solid #e8a92e; outline-offset: -4.5mm; text-align: center; display: flex; flex-direction: column; align-items: center; justify-content: space-between }
 #oefenblad .diploma img { width: 44mm; image-rendering: pixelated } #oefenblad .diploma h1 { font-size: 40pt; margin: 0; letter-spacing: 1mm } #oefenblad .diploma p { font-size: 15pt; margin: 0 }
 #oefenblad .diploma .naam { font-size: 30pt; font-weight: 700; min-width: 120mm; min-height: 14mm; border-bottom: 0.6mm dotted #6b5876 } #oefenblad .diploma .rij { display: flex; flex-wrap: wrap; flex-direction: row-reverse; justify-content: center; gap: 2mm; max-width: 160mm }
 #oefenblad .diploma .rij svg { width: 20mm; height: 22mm } }`;

function leeg() {
  document.getElementById('oefenblad')?.remove();
  const alles = document.createElement('div'), stijl = document.createElement('style'); alles.id = 'oefenblad'; stijl.textContent = STIJL; alles.append(stijl); document.body.append(alles);
  return alles;
}

export function maak({ letters, adres = '' }) {
  const alles = leeg();
  for (let i = 0; i < letters.length; i += 4) {
    const blad = document.createElement('section'), kop = document.createElement('header'), voet = document.createElement('footer'), titel = document.createElement('b'), naam = document.createElement('span');
    titel.textContent = 'Baab'; naam.textContent = 'Naam: ................................................'; kop.append(titel, naam);
    voet.textContent = `Begin bij het pijltje, en schrijf van rechts naar links. Eerst de letter, dan zijn puntjes. ${NAGEKEKEN} ${adres}`;
    blad.append(kop, ...letters.slice(i, i + 4).map(blok), voet); alles.append(blad);
  }
  return alles;
}

/** Het diploma: wie het is (of een lijn om zelf een naam op te schrijven), Stip, en alle letters die het kind kent in goud. stip = haar kop, als data-url. */
export function diploma({ naam = '', letters, stip = '', adres = '' }) {
  const alles = leeg(), blad = document.createElement('section'), maak_ = (soort, tekst = '', klas = '') => { const e = document.createElement(soort); e.textContent = tekst; e.className = klas; return e; };
  blad.className = 'diploma'; const rij = maak_('div', '', 'rij');
  for (const l of letters) {
    const v = el('svg', { viewBox: '0 0 200 220' }), a = [...l.streken.flatMap(punten), ...l.puntjes], x = a.map((p) => p[0]), y = a.map((p) => p[1]), breed = Math.max(...x) - Math.min(...x), hoog = Math.max(...y) - Math.min(...y), k = Math.min(0.85, 140 / (breed + 20), 125 / (hoog + 20));
    v.append(el('rect', { x: 4, y: 4, width: 192, height: 212, rx: 18, fill: '#fff3cf', stroke: '#e8a92e', 'stroke-width': 6 }), letter(l, 100, 88 - ((Math.max(...y) + Math.min(...y)) / 2) * k, k, 'voorbeeld', false),
      el('text', { x: 100, y: 198, 'text-anchor': 'middle', 'font-size': l.naam.length > 8 ? 20 : 27, 'font-weight': 700, fill: '#4b3f52', 'font-family': 'system-ui, sans-serif' }, l.naam));
    rij.append(v);
  }
  const plaatje = document.createElement('img'); plaatje.src = stip; plaatje.alt = '';
  blad.append(maak_('h1', 'Diploma'), ...(stip ? [plaatje] : []), maak_('p', 'Dit diploma is voor'), maak_('div', naam, 'naam'), maak_('p', letters.length === 28 ? 'die alle 28 Arabische letters kan schrijven!' : `die al ${letters.length} Arabische letters kan schrijven!`), rij,
    maak_('p', new Date().toLocaleDateString('nl-NL', { day: 'numeric', month: 'long', year: 'numeric' })), maak_('footer', `Baab. ${NAGEKEKEN} ${adres}`));
  alles.append(blad);
  return alles;
}

export function print_(gegevens) {
  const alles = gegevens.diploma ? diploma(gegevens) : maak(gegevens);
  addEventListener('afterprint', () => setTimeout(() => alles.remove(), 1000), { once: true });
  setTimeout(() => window.print(), 60);                       // het plaatje moet er staan
}
