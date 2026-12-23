// SPDX-License-Identifier: GPL-3.0-or-later
// Een QR-code voor een kort adres (tot 106 tekens), zonder afhankelijkheden:   qr('http://...') -> rijen met 0 en 1     inTerminal(rijen) -> tekst
// De maten 1 tot 5 met de lichtste foutcorrectie (L): daar is alles een blok, en meer heeft een adres in huis niet nodig.
'use strict';
const INHOUD = [19, 34, 55, 80, 108], NAKIJK = [7, 10, 15, 20, 26];      // bytes per maat: de tekst, en om fouten te herstellen

/** De bytes waarmee een lezer fouten herstelt (Reed-Solomon, in GF(256) met 0x11D). */
function nakijk(bytes, n) {
  const keer = (a, b) => { let r = 0; for (; b; b >>= 1) { if (b & 1) r ^= a; a = a << 1 ^ (a > 127 ? 0x11D : 0); } return r; };
  let deler = [1];
  for (let i = 0, macht = 1; i < n; i++, macht = keer(macht, 2)) deler = [...deler, 0].map((d, k) => d ^ (k ? keer(deler[k - 1], macht) : 0));
  const rest = [...bytes, ...Array(n).fill(0)];
  for (let i = 0; i < bytes.length; i++) { const f = rest[i]; deler.forEach((d, k) => { rest[i + k] ^= keer(d, f); }); }
  return rest.slice(-n);
}

function qr(tekst) {
  const b = Buffer.from(tekst), maat = INHOUD.findIndex((n) => b.length + 2 <= n) + 1, zij = 17 + 4 * maat;
  if (!maat) throw new Error('te lang voor een QR-code: ' + tekst);
  // 0100 (bytes), de lengte, de tekst, 0000; dan opvullen
  const hex = '4' + b.length.toString(16).padStart(2, '0') + b.toString('hex') + '0', bytes = [...Buffer.from(hex, 'hex')];
  for (let i = 0; bytes.length < INHOUD[maat - 1]; i++) bytes.push(i % 2 ? 0x11 : 0xEC);
  const bits = [...bytes, ...nakijk(bytes, NAKIJK[maat - 1])].flatMap((x) => [...x.toString(2).padStart(8, '0')].map(Number));

  const vel = Array.from({ length: zij }, () => Array(zij).fill(null)), zet = (r, k, v) => { if (r >= 0 && k >= 0 && r < zij && k < zij) vel[r][k] = +v; };
  const vierkant = (r, k, straal, dicht) => { for (let y = -straal; y <= straal; y++) for (let x = -straal; x <= straal; x++) zet(r + y, k + x, dicht(Math.max(Math.abs(y), Math.abs(x)))); };
  for (const [r, k] of [[3, 3], [3, zij - 4], [zij - 4, 3]]) vierkant(r, k, 4, (d) => d !== 2 && d !== 4);      // de drie hoeken
  if (maat > 1) vierkant(zij - 7, zij - 7, 2, (d) => d !== 1);
  for (let i = 8; i < zij - 8; i++) { zet(6, i, i % 2 === 0); zet(i, 6, i % 2 === 0); }
  // welk masker, en welke foutcorrectie: twee keer. Masker 0 is het schaakbord.
  const vorm = [...'111011111000100'].map(Number);
  for (let i = 0; i < 15; i++) {
    zet(i < 6 ? i : i < 8 ? i + 1 : zij - 15 + i, 8, vorm[14 - i]);
    zet(8, i < 8 ? zij - 1 - i : i < 9 ? 7 : 14 - i, vorm[14 - i]);
  }
  zet(zij - 8, 8, 1);
  let n = 0;                                                         // van rechtsonder omhoog en weer omlaag, twee kolommen tegelijk, om het streepjeslijntje heen
  for (let k = zij - 1, op = true; k > 0; k -= k === 8 ? 3 : 2, op = !op) for (let i = 0; i < zij; i++) for (const x of [k, k - 1]) {
    const r = op ? zij - 1 - i : i;
    if (vel[r][x] === null) vel[r][x] = (bits[n++] || 0) ^ +((r + x) % 2 === 0);
  }
  return vel;
}

/** Twee rijen per regel, zwart op wit met een witte rand, wat de kleuren van de terminal ook zijn. */
function inTerminal(vel) {
  const rand = 2, zij = vel.length + 2 * rand, zwart = (r, k) => vel[r - rand]?.[k - rand] === 1;
  let uit = '';
  for (let r = 0; r < zij; r += 2) uit += '\x1b[30;107m' + Array.from({ length: zij }, (_, k) => ' ▀▄█'[zwart(r, k) + 2 * zwart(r + 1, k)]).join('') + '\x1b[0m\n';
  return uit;
}
module.exports = { qr, inTerminal };
