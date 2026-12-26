// SPDX-License-Identifier: GPL-3.0-or-later
// Het rekenwerk, naast de pagina. Er draaien er twee van: `stem` zegt of er een stem klinkt (klein, en vlug binnen), `taal` zegt wat er gezegd werd.
//
// Naar hier:   laad { rol: 'stem' | 'taal' }        blok { pcm }  (stem)              hoor { nr, pcm, woorden }  (taal)
// Terug:       voortgang { binnen, totaal }  geladen {}  fout { fout }      blok { pcm, kans }        gehoord { nr, leeg, past: { woord: getal }, ms }
import { BESTANDEN } from './bestanden.js';
import { haal, laatLos } from './haal.js';
import { Herkenner } from './herkenner.js';
import { Stem } from './stem.js';

const hier = (map) => new URL(map, import.meta.url);
let stem = null, taal = null;

// Kan deze browser relaxed SIMD (vlugger), of alleen gewone SIMD?
const KOP = [0, 97, 115, 109, 1, 0, 0, 0, 1, 5, 1, 96, 0, 1, 123, 3, 2, 1, 0, 10], kan = (...rest) => WebAssembly.validate(new Uint8Array([...KOP, ...rest]));
const kanSimd = () => kan(10, 1, 8, 0, 65, 0, 253, 15, 253, 98, 11), kanRelaxed = () => kan(15, 1, 13, 0, 65, 1, 253, 15, 65, 2, 253, 15, 253, 128, 2, 11);

async function laadTaal() {
  if (typeof WebAssembly !== 'object' || !kanSimd()) throw new Error('deze browser is te oud (geen WebAssembly SIMD)');
  const kern = BESTANDEN[kanRelaxed() ? 'tinyasr-relaxed.wasm' : 'tinyasr.wasm'], totaal = kern.bytes + BESTANDEN.model.bytes;
  let binnen = 0, vorig = 0;
  const erbij = (n) => { binnen += n; if (binnen - vorig > totaal / 100 || binnen < vorig) postMessage({ soort: 'voortgang', binnen: vorig = binnen, totaal }); };
  const [code, model] = await Promise.all([haal(hier('lib/'), kern, erbij), haal(hier('modellen/'), BESTANDEN.model, erbij)]);
  taal = await Herkenner.maak(code, model, () => laatLos(model));
}

function hoor({ nr, pcm, woorden }) {
  const t = performance.now(), uit = taal.hoor(pcm, woorden);
  postMessage({ soort: 'gehoord', nr, ...uit, ms: Math.round(performance.now() - t) });
}

const doe = {
  async laad({ rol }) {
    if (rol === 'taal') await laadTaal(); else stem = new Stem((await haal(hier('modellen/'), BESTANDEN.stem)).slice().buffer);
    postMessage({ soort: 'geladen' });
  },
  blok({ pcm }) { postMessage({ soort: 'blok', pcm, kans: stem ? stem.kans(pcm) : null }, [pcm.buffer]); },
  hoor,
};
onmessage = async ({ data }) => {
  try { await doe[data.soort](data); } catch (e) { postMessage({ soort: 'fout', bij: data.soort, fout: String(e?.message || e) }); }
};
