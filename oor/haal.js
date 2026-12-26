// SPDX-License-Identifier: GPL-3.0-or-later
// Haalt de grote bestanden van het oor op, in een werker: op een vaste versie, met controle, en bewaard op het toestel.  (Naar Leesspel.)
//   const bytes = await haal(new URL('modellen/', import.meta.url), BESTANDEN.model, (n) => { binnen += n; });
// b = { naam, bytes, sha, uit?: { bytes, sha } }; `uit` = het uitgepakte bestand van een .gz.
// Alleen ophalen (GET), en alleen van de eigen map: er gaat nooit iets naar buiten.

const KAS = 'baab-oor';
const slaap = (ms) => new Promise((ok) => { setTimeout(ok, ms); });

async function klopt(bytes, sha) {
  if (!self.crypto?.subtle) return true;         // een gewoon http-adres in huis
  const h = new Uint8Array(await crypto.subtle.digest('SHA-256', bytes));
  return [...h].map((b) => b.toString(16).padStart(2, '0')).join('') === sha;
}

/** Een stroom gzip -> de bytes van het uitgepakte bestand. Is dat korter, langer of kapot, dan is het een fout. */
async function pakUit(stroom, uit) {
  const vol = new Uint8Array(uit.bytes), lezer = stroom.pipeThrough(new DecompressionStream('gzip')).getReader();
  let n = 0;
  for (;;) {
    const { done, value } = await lezer.read();
    if (done) break;
    vol.set(value, n); n += value.length;
  }
  if (n !== uit.bytes) throw new Error(`uitgepakt ${n} van ${uit.bytes} bytes`);
  return vol;
}
const alsStroom = (bytes) => {
  let n = 0;
  return new ReadableStream({ pull(s) { if (n >= bytes.length) s.close(); else { s.enqueue(bytes.slice(n, n + 262144)); n += 262144; } } });
};
/** Het model is 31 MB, ingepakt. Zo'n stuk is weg zodra het niet meer nodig is: de browser ruimt het anders pas minuten later op. */
export const laatLos = (bytes) => { try { bytes.buffer.transfer?.(0); } catch { /* dan ruimt de browser hem later op */ } };

/** Van het net. Valt de lijn weg, dan gaat hij verder waar hij was. */
async function download(url, bytes, ruimte, vers, erbij) {
  const uit = new Uint8Array(ruimte);
  let n = 0, fout;
  for (let keer = 0; keer < 4; keer++) {
    if (keer) await slaap(500 * 3 ** (keer - 1));
    const af = new AbortController();
    let wekker = setTimeout(() => af.abort(), 30000);
    try {
      const r = await fetch(url, { signal: af.signal, cache: vers ? 'reload' : 'default', headers: n ? { Range: `bytes=${n}-` } : {} });
      if (!r.ok) { const e = new Error(`${url.pathname.split('/').pop()}: ${r.status}`); e.vast = r.status === 404; throw e; }
      if (n && r.status !== 206) { erbij(-n); n = 0; }
      const lezer = r.body.getReader();
      for (;;) {
        const { done, value } = await lezer.read();
        clearTimeout(wekker);
        if (done) break;
        wekker = setTimeout(() => af.abort(), 30000);                         // een halve minuut niets: opnieuw proberen
        if (n + value.length > ruimte) { af.abort(); return uit.subarray(0, n); }      // een ander bestand; dat ziet de controle
        uit.set(value, n); n += value.length; erbij(value.length);
      }
      if (n < bytes) throw new Error(`${url.pathname.split('/').pop()}: ${n} van ${bytes} bytes`);
      return uit.subarray(0, n);
    } catch (e) { fout = e; if (e.vast) break; } finally { clearTimeout(wekker); }
  }
  throw fout;
}

export async function haal(map, b, erbij = () => {}) {
  const kas = await self.caches?.open(KAS).catch(() => null);
  // Op naam en inhoud, niet op adres: een nieuwe versie komt zo altijd binnen, en wat gelijk bleef hoeft niet nog eens.
  const sleutel = new URL(`/${KAS}/${b.naam}?${b.sha}`, location.origin).href, ligt = await kas?.match(sleutel).catch(() => null);
  if (ligt) {
    const bytes = await (b.uit ? pakUit(ligt.body, b.uit) : ligt.arrayBuffer().then((x) => new Uint8Array(x))).catch(() => null);
    if (bytes?.length === (b.uit ?? b).bytes) { erbij(b.bytes); return bytes; }                    // anders is het beschadigd: opnieuw ophalen
  }
  for (const vers of [false, true]) {
    const url = new URL(`${b.naam}?${b.sha.slice(0, 12)}`, map), bytes = await download(url, Math.min(b.bytes, b.uit?.bytes ?? Infinity), Math.max(b.bytes, b.uit?.bytes ?? 0), vers, erbij);
    if (await klopt(bytes, b.sha)) {
      if (kas) {
        await kas.put(sleutel, new Response(bytes)).catch(() => {});          // geen plek: dan de volgende keer opnieuw ophalen
        for (const k of await kas.keys()) if (k.url.split('?')[0] === sleutel.split('?')[0] && k.url !== sleutel) kas.delete(k);
      }
      if (!b.uit) return bytes;
      const vol = await pakUit(alsStroom(bytes), b.uit);
      laatLos(bytes);
      return vol;
    }
    if (b.uit && await klopt(bytes, b.uit.sha)) return bytes;                 // de server pakte het al uit
    erbij(-bytes.length);
  }
  throw new Error(`${b.naam} komt beschadigd binnen`);
}
