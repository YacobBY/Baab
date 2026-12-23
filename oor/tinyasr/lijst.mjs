// SPDX-License-Identifier: GPL-3.0-or-later
// Maakt oor/bestanden.js: grootte en sha256 van de rekenkern, het model en de stemdetectie. bouw.sh draait dit; met de hand mag ook.
import fs from 'node:fs'; import zlib from 'node:zlib'; import { createHash } from 'node:crypto';
const oor = new URL('../', import.meta.url), sha = (b) => createHash('sha256').update(b).digest('hex');
const kijk = (naam, map, uit) => {
  const b = fs.readFileSync(new URL(map + naam, oor)), r = { naam, bytes: b.length, sha: sha(b) };
  if (uit) { const u = zlib.gunzipSync(b); r.uit = { bytes: u.length, sha: sha(u) }; }
  return r;
};
const lijst = Object.fromEntries(['tinyasr.wasm', 'tinyasr-relaxed.wasm'].map((n) => [n, kijk(n, 'lib/')]));
lijst.model = kijk('ar.tzf.gz', 'modellen/', true);
lijst.stem = kijk('stem.bin', 'modellen/');
fs.writeFileSync(new URL('bestanden.js', oor), `// Gemaakt door tinyasr/lijst.mjs: wat het oor ophaalt, en hoe het eruit hoort te zien (\`uit\` = uitgepakt).
export const BESTANDEN = ${JSON.stringify(lijst, null, 1)};\n`);
console.log('oor/bestanden.js gemaakt');
