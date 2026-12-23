#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Komt het spel terug zonder internet, en komt een nieuwe versie vanzelf?
//   node gereedschap/spel/bezoek.mjs [map van een bouw] [map met een nieuwere bouw]
// 1. het eerste bezoek; 2. nog eens, met de server uit; en met een tweede map: 3. de server is terug met de nieuwe versie; 4. die nog eens, met de server uit.
// Laatste regel: BEZOEK GOED, of BEZOEK FOUT: <waarom>.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { open, opties, wacht } from './besturing.mjs';
import { serveer } from './serveer.js';

const { _: [map, nieuw] } = opties(), profiel = fs.mkdtempSync(path.join(os.tmpdir(), 'baab-bezoek-'));
const versie = (m) => /"index\.pck": "(\w+)"/.exec(fs.readFileSync(path.join(m, 'bestanden.js'), 'utf8'))[1];
let spel, reden = '';
const moet = (goed, wat) => { if (!goed) throw new Error(wat); };
const uit = async (srv) => { srv.closeAllConnections(); await new Promise((ok) => { srv.close(ok); }); };
/** Het spel staat er. Welke versie is het, en waar kwam hij vandaan? */
async function bekijk(naam, m) {
  const t0 = Date.now(); await spel.begonnen();
  const is = await spel.page.evaluate(async () => (await import('./bestanden.js')).GROOT['index.pck']);
  const groot = spel.regels.splice(0).filter((r) => r.includes('[proef] groot')).slice(-2).map((r) => r.split(' ').slice(2).join(' ')).join(', ');
  console.log(`${naam}: de titel na ${((Date.now() - t0) / 1000).toFixed(1)} s; ${groot}`);
  moet(is === versie(m), `${naam}: er draait een andere versie`);
  return groot;
}
const zonderNet = async (naam, m) => {
  await spel.page.reload({ waitUntil: 'commit' });
  moet(!(await bekijk(naam, m)).includes('van het net'), `${naam}: er kwam iets van het net`);
  spel.fouten.splice(0);                       // de browser meldt zelf dat hij geen nieuwe sw.js kon halen
};
try {
  spel = await open(map, { profiel, vraag: { oor: 'geen' } });
  await bekijk('eerste bezoek', map);
  // sw.js zet alles klaar terwijl het spel al loopt
  const klaar = () => spel.page.evaluate(async () => !!navigator.serviceWorker.controller && (await (await caches.open('baab-bestanden')).keys()).filter((k) => /index\.(wasm|pck)/.test(k.url)).length === 2);
  for (let i = 0; !(await klaar()); i++) { moet(i < 150, 'na een halve minuut is nog niet alles bewaard'); await wacht(200); }
  const { port } = spel.srv.address();
  await uit(spel.srv);
  await zonderNet('zonder internet', map);
  if (nieuw) {
    const { srv } = await serveer({ map: nieuw, poort: port });
    await spel.page.reload({ waitUntil: 'commit' });
    await bekijk('nieuwe versie', nieuw);
    await uit(srv);
    await zonderNet('nieuwe versie zonder internet', nieuw);
  }
} catch (e) { reden = e.message.split('\n')[0]; }
await spel?.sluit();
fs.rmSync(profiel, { recursive: true, force: true });
console.log(reden ? 'BEZOEK FOUT: ' + reden : 'BEZOEK GOED');
process.exit(reden ? 1 : 0);
