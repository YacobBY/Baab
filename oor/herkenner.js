// SPDX-License-Identifier: GPL-3.0-or-later
// De herkenner: hoe goed past elk woord bij deze stem? tinyasr (GPL-3.0-or-later) met een eigen functie erbij, zie tinyasr/LEESMIJ.md.
// Zonder browser te gebruiken, dus ook in node te toetsen.
//   const h = await Herkenner.maak(wasm, model);
//   h.hoor(pcm, ['باء', 'با'])      -> { leeg: -2.4, past: { 'باء': -0.8, 'با': -2.3 } }        wat de getallen betekenen staat in kaart.js

/** Zoveel stilte (16 kHz) komt er voor en achter elke stem. Zonder stilte ervoor denkt hij twee keer zo vaak dat iets anders ook wel past; zonder stilte erachter
 *  schrijft hij het laatste niet op. */
const VOOR = 6400, NA = 4800;

export class Herkenner {
  /** @param {BufferSource} wasm lib/tinyasr.wasm  @param {Uint8Array} model het uitgepakte .tzf-bestand  @param {() => void} over het model is overgenomen en mag weg:
   *  het is 48 MB, en op een telefoon staat het liever geen twee keer in het geheugen */
  static async maak(wasm, model, over = () => {}) {
    const h = new Herkenner();
    h._x = (await WebAssembly.instantiate(await WebAssembly.compile(wasm), {})).exports;
    const m = h._zet(model), t = h._zet(new TextEncoder().encode('ar'));
    over();
    h._oor = h._x.oor_laad(...m, ...t);
    h._vrij(m); h._vrij(t);
    if (!h._oor) throw new Error('het model past niet bij de rekenkern');
    return h;
  }

  _zet(bytes) { const p = this._x.oor_ruimte(bytes.length); new Uint8Array(this._x.memory.buffer).set(bytes, p); return [p, bytes.length]; }
  _vrij([p, n]) { this._x.oor_vrij(p, n); }

  /** pcm = de stem, 16 kHz. beam > 0: geef in `vrij` ook wat hij zelf zou opschrijven (alleen om te meten: het kost tijd). */
  hoor(pcm, woorden, { voor = VOOR, na = NA, beam = 0 } = {}) {
    const alles = new Float32Array(voor + pcm.length);
    alles.set(pcm, voor);
    const a = this._zet(new Uint8Array(alles.buffer)), w = this._zet(new TextEncoder().encode(woorden.join('\n')));
    const p = this._x.oor_hoor(this._oor, a[0], alles.length, na, ...w, beam), g = new Float32Array(this._x.memory.buffer, p, woorden.length + 1);
    const uit = { leeg: g[0], past: Object.fromEntries(woorden.map((t, i) => [t, g[i + 1]])) };
    if (beam) { const m = new Uint8Array(this._x.memory.buffer), q = this._x.oor_tekst(this._oor); uit.vrij = new TextDecoder().decode(m.slice(q, m.indexOf(0, q))); }
    this._vrij(a); this._vrij(w);
    return uit;
  }
}
