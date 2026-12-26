// SPDX-License-Identifier: GPL-3.0-or-later
// De opslag van het spel, aan de kant van de pagina.  (Naar bewaar.js van Leesspel.)
// Godot houdt zijn bestanden in het geheugen, en maakt bij elke keer bewaren de database "/userfs" daar precies gelijk aan. Wat een ander er neerlegde
// is dan weg. Daarom drie dingen:
//  - Baab heeft een eigen database: "/userfs" is van elk Godot-spel op hetzelfde adres, ook van Leesspel.
//  - Valt de verbinding met de database weg, dan komt er een nieuwe. Een iPad kan dat doen als het spel lang uit beeld was. Godot houdt de oude vast, en bewaart dan tot
//    het herladen niets meer, zonder dat iemand het merkt. Lukt een nieuwe niet, dan herlaadt de pagina: het verhaal staat er nog, op het laatste stukje na.
//  - Twee ramen met Baab: wie het laatst opent speelt, het andere raam staat stil en bewaart niets meer.

const OPSLAG = 'baab-opslag';
let elders = false;
const open = window.indexedDB?.open.bind(window.indexedDB);
if (open) window.indexedDB.open = (naam, ...rest) => {
  if (naam !== '/userfs') return open(naam, ...rest);
  const vraag = open(OPSLAG, ...rest);
  vraag.addEventListener('success', () => houOpen(vraag.result, ...rest));
  return vraag;
};

const verbinding = (versie) => new Promise((ok, mis) => {
  const vraag = open(OPSLAG, versie);
  vraag.onupgradeneeded = () => vraag.result.createObjectStore('FILE_DATA').createIndex('timestamp', 'timestamp');      // iemand wiste hem: zo maakt Godot hem ook
  vraag.onsuccess = () => ok(vraag.result);
  vraag.onerror = () => mis(vraag.error);
});

/** `db` is de verbinding die Godot vasthoudt. Wat hij daar vraagt gaat naar de verbinding die het nu doet. */
function houOpen(db, versie) {
  let nu = db, laatst = -1e9;
  const vers = async () => {
    if (document.hidden) { document.addEventListener('visibilitychange', vers, { once: true }); return; }
    if (elders || performance.now() - laatst < 3000) return;
    laatst = performance.now();
    const v = await verbinding(versie).catch(() => new Promise((ok) => setTimeout(ok, 500)).then(() => verbinding(versie))).catch(() => null);
    if (v) { nu = v; nu.onclose = vers; window.BaabBrug.meld('bewaar'); return; }
    if (Date.now() - (+sessionStorage.getItem('baab-opslag-weg') || 0) < 60000) return;
    sessionStorage.setItem('baab-opslag-weg', Date.now());
    location.reload();
  };
  db.onclose = vers;
  db.transaction = (...wat) => { try { return IDBDatabase.prototype.transaction.apply(nu, wat); } catch (e) { if (e.name === 'InvalidStateError') vers(); throw e; } };
}

let omroep = null;
try { omroep = new BroadcastChannel('baab-raam'); } catch { /* Firefox met alle cookies dicht wil dit niet; dan speelt het spel zonder iets te bewaren */ }
if (omroep) {
  omroep.onmessage = () => {
    omroep.close();
    elders = true;
    window.requestAnimationFrame = () => 0;                          // Godot vraagt elk beeld opnieuw aan: nu staat het stil
    window.baabSchil.slaap('elders', true);
    window.baabSchil.fout('Je speelt nu in een ander raam.', 'Speel hier verder');
  };
  omroep.postMessage('hier');
}
