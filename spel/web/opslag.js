// SPDX-License-Identifier: GPL-3.0-or-later
// De opslag van het spel, aan de kant van de pagina.  (Naar bewaar.js van Leesspel.)
// Godot houdt zijn bestanden in het geheugen, en maakt bij elke keer bewaren de database "/userfs" daar precies gelijk aan. Wat een ander er neerlegde
// is dan weg. Daarom twee dingen:
//  - Baab heeft een eigen database: "/userfs" is van elk Godot-spel op hetzelfde adres, ook van Leesspel.
//  - Twee ramen met Baab: wie het laatst opent speelt, het andere raam staat stil en bewaart niets meer.

const open = window.indexedDB?.open.bind(window.indexedDB);
if (open) window.indexedDB.open = (naam, ...rest) => open(naam === '/userfs' ? 'baab-opslag' : naam, ...rest);

const omroep = window.BroadcastChannel ? new BroadcastChannel('baab-raam') : null;
if (omroep) {
  omroep.onmessage = () => {
    omroep.close();
    window.requestAnimationFrame = () => 0;                          // Godot vraagt elk beeld opnieuw aan: nu staat het stil
    window.baabSchil.slaap('elders', true);
    window.baabSchil.fout('Je speelt nu in een ander raam.', 'Speel hier verder');
  };
  omroep.postMessage('hier');
}
