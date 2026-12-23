// SPDX-License-Identifier: GPL-3.0-or-later
// Geeft het nagedane kind een mond, zodat het echte oor iets te horen krijgt, in elke browser: de microfoon van de pagina wordt een nagedane, en roep("baa") laat er
// een opname in klinken. Gewoonlijk die van het spel zelf (spel/stem/ar), of <wat>.wav uit een eigen map. Een .ogg gaat eerst door ffmpeg; Safari leest hem niet altijd.
//   const roep = await mond(page);   ... de pagina openen ...   await roep('baa')      -> hoe lang het duurt, in tellen; 0 = er luistert niemand
//   await gehoord(page)      -> alles wat het oor het spel vertelde: [{ soort: 'oor.mic', stand: 'mag' }, { soort: 'oor.uitslag', hoe: 'goed' }, ...]
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const AR = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../spel/stem/ar');

export async function mond(page, map = '') {
  await page.addInitScript(() => {
    // Safari laat geluid pas lopen na een tik, tenzij de microfoon echt aanstaat. Dat laatste kan hier niet, dus wekken we bij elke tik alles.
    const alle = [], Echt = AudioContext;
    window.AudioContext = class extends Echt { constructor(...o) { super(...o); alle.push(this); } };
    addEventListener('pointerdown', () => { ctx ??= new AudioContext(); for (const c of alle) if (c.state === 'suspended') c.resume().catch(() => {}); }, true);
    let ctx, bron;                                                   // een bron voor alle stromen: het spel sluit de microfoon en vraagt later een nieuwe
    const vraag = async () => {
      ctx ??= new AudioContext(); bron ??= ctx.createGain(); await Promise.race([ctx.resume(), new Promise((ok) => { setTimeout(ok, 500); })]);
      const uit = ctx.createMediaStreamDestination(); bron.connect(uit); return uit.stream;
    };
    MediaDevices.prototype.enumerateDevices = async () => [{ kind: 'audioinput', deviceId: '', groupId: '', label: '' }];
    MediaDevices.prototype.getUserMedia = vraag;                     // op het prototype: Safari vergeet wat je op navigator.mediaDevices zelf zet
    window.BaabMond = async (b64) => {
      if (!ctx) return 0;
      const geluid = await ctx.decodeAudioData(Uint8Array.from(atob(b64), (c) => c.charCodeAt(0)).buffer), s = ctx.createBufferSource();
      s.buffer = geluid; s.connect(bron); s.start(); return geluid.duration;
    };
    window.BaabGehoord = [];
    const wacht = setInterval(() => {
      const brug = window.BaabBrug; if (!brug) return;
      clearInterval(wacht); const verbind = brug.verbind;            // meeluisteren met wat het spel te horen krijgt
      brug.verbind = (bericht, stand) => verbind((tekst) => { const { soort, gegevens } = JSON.parse(tekst); if (/^oor\.(?!sterkte)/.test(soort)) window.BaabGehoord.push({ soort, ...gegevens }); bericht(tekst); }, stand);
    }, 20);
  });
  const kas = new Map(), lees = (wat) => {
    const eigen = path.join(map, wat + '.wav'); if (map && fs.existsSync(eigen)) return fs.readFileSync(eigen);
    const ogg = ['naam_', 'woord_', 'stuk_'].map((v) => path.join(AR, v + wat + '.ogg')).find((p) => fs.existsSync(p));
    if (!ogg) throw new Error(`geen opname van "${wat}"`);
    return execFileSync('ffmpeg', ['-v', 'error', '-i', ogg, '-ar', '48000', '-c:a', 'pcm_s16le', '-f', 'wav', '-bitexact', '-'], { maxBuffer: 1e8 });
  };
  return async (wat) => { if (!kas.has(wat)) kas.set(wat, lees(wat).toString('base64')); return page.evaluate((b) => window.BaabMond(b), kas.get(wat)); };
}

export const gehoord = (page) => page.evaluate(() => window.BaabGehoord);
