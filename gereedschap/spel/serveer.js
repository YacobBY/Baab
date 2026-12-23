#!/usr/bin/env node
// SPDX-License-Identifier: GPL-3.0-or-later
// Kleine server om een bouw te openen, zonder afhankelijkheden.  (Naar Leesspel.)
//   node gereedschap/spel/serveer.js [map] [poort]             http://localhost:8655/, alleen op deze computer; zonder map: wat bouw.sh het laatst maakte
//   node gereedschap/spel/serveer.js [map] [poort] --lan       voor een telefoon of tablet op hetzelfde netwerk, met een QR-code
// Een telefoon geeft de microfoon alleen aan een beveiligd adres (https), en ook het geluid van Godot start alleen daar. Dus maakt deze computer met --lan zelf een
// certificaat (met openssl, in tmp/certificaat). De telefoon kent het niet en waarschuwt; daar tik je een keer doorheen, en dan doet alles het, behalve spelen
// zonder internet: daarvoor wil een browser een echt certificaat.
'use strict';
const http = require('http'), https = require('https'), fs = require('fs'), os = require('os'), path = require('path'), zlib = require('zlib');
const SOORT = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.mjs': 'text/javascript; charset=utf-8', '.json': 'application/json', '.txt': 'text/plain; charset=utf-8',
  '.wasm': 'application/wasm', '.png': 'image/png', '.ttf': 'font/ttf', '.ogg': 'audio/ogg', '.wav': 'audio/wav', '.gz': 'application/gzip' };
const UIT = path.join(__dirname, '../../tmp/uit');                     // waar bouw.sh zijn bouw neerzet als je niets zegt
const PAKT_IN = ['.html', '.js', '.mjs', '.json', '.txt', '.wasm', '.pck', '.ttf'];

/** Geeft { srv, url }. koppen = de twee waarmee het oor met meer draden mag rekenen; GitHub Pages zet ze niet, daar doet sw.js het. */
function serveer({ map, poort = 0, gast = '127.0.0.1', koppen = true, slot = null }) {
  const ingepakt = new Map();
  const antwoord = (vraag, uit) => {
    let naam; try { naam = decodeURIComponent(vraag.url.split('?')[0]); } catch { uit.writeHead(400).end(); return; }
    const wortel = path.resolve(srv.map), pad = path.join(wortel, path.normalize(naam.endsWith('/') ? naam + 'index.html' : naam)), ext = path.extname(pad);
    if (!pad.startsWith(wortel + path.sep) || !fs.existsSync(pad) || !fs.statSync(pad).isFile()) { uit.writeHead(404).end('niet gevonden'); return; }
    const { size, mtimeMs } = fs.statSync(pad), merk = `"${size}-${mtimeMs}"`;
    const kop = { 'Content-Type': SOORT[ext] || 'application/octet-stream', 'Cache-Control': 'no-cache', ETag: merk,
      ...(koppen && { 'Cross-Origin-Opener-Policy': 'same-origin', 'Cross-Origin-Embedder-Policy': 'require-corp' }) };
    if (vraag.headers['if-none-match'] === merk) { uit.writeHead(304, kop).end(); return; }
    let data = fs.readFileSync(pad);
    if (PAKT_IN.includes(ext) && /gzip/.test(vraag.headers['accept-encoding'])) {
      if (!ingepakt.has(pad + merk)) ingepakt.set(pad + merk, zlib.gzipSync(data, { level: 6 }));
      data = ingepakt.get(pad + merk); kop['Content-Encoding'] = 'gzip';
    }
    uit.writeHead(200, { ...kop, 'Content-Length': data.length }).end(data);
  };
  const srv = slot ? https.createServer(slot, antwoord) : http.createServer(antwoord);
  srv.map = map;                                                     // een proef wisselt hem om voor een nieuwe versie
  return new Promise((ok, mis) => {
    srv.once('error', mis);
    srv.listen(poort, gast, () => ok({ srv, url: `http${slot ? 's' : ''}://${gast === '127.0.0.1' ? 'localhost' : gast}:${srv.address().port}/` }));
  });
}
module.exports = { serveer, UIT };

/** Het adres van deze computer op het netwerk in huis: van een echte netwerkkaart (geen VPN of docker), en liefst een met een weg naar buiten. */
function thuisadres() {
  const kaart = '/sys/class/net', echt = (naam) => !fs.existsSync(kaart) || fs.existsSync(`${kaart}/${naam}/device`);
  const wegen = fs.existsSync('/proc/net/route') ? fs.readFileSync('/proc/net/route', 'utf8').split('\n').map((r) => r.split('\t')) : [], buiten = (naam) => wegen.some((r) => r[0] === naam && r[1] === '00000000');
  return Object.entries(os.networkInterfaces()).flatMap(([naam, l]) => l.filter((a) => a.family === 'IPv4' && !a.internal && echt(naam)).map((a) => ({ naam, adres: a.address })))
    .sort((a, b) => buiten(b.naam) - buiten(a.naam))[0]?.adres;
}

/** Een certificaat voor dit ene adres, een jaar geldig, met wat een iPhone ervan eist. Het blijft liggen: zo hoeft de telefoon niet elke keer te waarschuwen. */
function certificaat(adres) {
  const map = path.join(__dirname, '../../tmp/certificaat'), sleutel = path.join(map, adres + '.key'), kaart = path.join(map, adres + '.crt');
  if (!fs.existsSync(kaart) || Date.now() - fs.statSync(kaart).mtimeMs > 360 * 864e5) {
    fs.mkdirSync(map, { recursive: true, mode: 0o700 });
    const r = require('child_process').spawnSync('openssl', ['req', '-x509', '-newkey', 'ec', '-pkeyopt', 'ec_paramgen_curve:prime256v1', '-nodes', '-days', '365', '-subj', '/CN=Baab',
      '-addext', 'subjectAltName=IP:' + adres, '-addext', 'extendedKeyUsage=serverAuth', '-keyout', sleutel, '-out', kaart], { encoding: 'utf8' });
    if (r.status !== 0) throw new Error('openssl maakt geen certificaat: ' + (r.error?.message || r.stderr));
  }
  return { key: fs.readFileSync(sleutel), cert: fs.readFileSync(kaart) };
}

async function begin() {
  const los = process.argv.slice(2), lan = los.includes('--lan'), [map = UIT, poort = 8655] = los.filter((x) => x !== '--lan');
  if (!fs.existsSync(path.join(map, 'index.html')) || !(+poort > 0)) throw new Error('zo:  node gereedschap/spel/serveer.js [map van een bouw] [poort] [--lan]');
  const gast = lan ? thuisadres() : '127.0.0.1';
  if (!gast) throw new Error('deze computer zit niet op een netwerk');
  const { url } = await serveer({ map, poort: +poort, gast, slot: lan ? certificaat(gast) : null }).catch((e) => { throw e.code === 'EADDRINUSE' ? new Error(`poort ${poort} is bezet; zet een andere achter de map`) : e; });
  if (!lan) { console.log(`Baab staat op ${url}  (alleen op deze computer; met --lan ook voor een telefoon)`); return; }
  const { qr, inTerminal } = require('./qr.js');
  console.log(`
Baab staat op ${url}  voor elk toestel op hetzelfde netwerk, zolang dit venster open is.

${inTerminal(qr(url))}
De telefoon zegt dat dit adres niet te vertrouwen is. Hier is dat goed: het certificaat is van deze computer zelf.
  Android (Chrome):  Geavanceerd, en dan "Doorgaan naar ${gast}"
  iPhone (Safari):   Toon details, en dan "bezoek deze website"
Daarna doen het geluid en de microfoon het. Zonder beveiligd adres geeft een telefoon de microfoon niet. Spelen zonder internet kan zo niet:
daarvoor moet het spel op een adres met een echt certificaat staan.
Komt de telefoon er niet op? Dan zit hij op een ander netwerk (gast-wifi, 4G), of een firewall of VPN op deze computer houdt hem tegen.`);
}
if (require.main === module) begin().catch((e) => { console.error(e.message); process.exit(1); });
