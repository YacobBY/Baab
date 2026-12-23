// SPDX-License-Identifier: GPL-3.0-or-later
// Het nagedane oor (?oor=nep): dezelfde berichten als het echte, zonder microfoon en zonder model. De proefspeler zegt wat er klonk:
//   BaabNepOor.zeg('goed')                      het kind zei het goede (bij bootjes: het eerste van de lijst)
//   BaabNepOor.zeg('goed', 'naam_alif')         ... of juist dat
//   BaabNepOor.zeg('stem')  zeg('stil')         een stem die nergens op lijkt, of niets
//   BaabNepOor.beurt                            { nr, verwacht, seconden, open } van de beurt die nu loopt, of null
// Zegt het spel zelf net iets, dan wacht het antwoord tot het oor opengaat. Loopt er geen beurt, dan gebeurt er niets, en geeft zeg() false.
// ?mic=nee   de microfoon mag niet       ?mic=stil   niemand geeft antwoord op de vraag       ?laadt=nooit   het model komt nooit binnen

/** Zo lang na het laatste woord van het spel is het oor dicht; het echte telt dat in geluid (luister.js). */
const DICHT_MS = 500;

export function nep() {
  const adres = new URLSearchParams(location.search);
  let meld = () => {}, beurt = null, straks = null, spel = false, zweeg = -1e9, wekker = 0;

  function klaar(hoe, wie = '') {
    const b = beurt;
    if (!b) return;
    clearTimeout(wekker); clearInterval(b.hart);
    beurt = straks = null;
    meld('oor.uitslag', { nr: b.nr, hoe, wie });
  }
  /** Gaat het oor open, dan komt het antwoord dat er al lag, of begint het stil zijn te tellen. */
  function kijk() {
    clearTimeout(wekker);
    if (!beurt || spel) return;
    const nog = zweeg + DICHT_MS - performance.now();
    if (nog > 0) { wekker = setTimeout(kijk, nog + 1); return; }
    if (!beurt.open) { beurt.open = true; meld('oor.open', { nr: beurt.nr }); }
    if (straks) klaar(straks.hoe, straks.hoe === 'goed' ? straks.wie || beurt.verwacht[0] || '' : '');
    else wekker = setTimeout(() => klaar('stil'), beurt.seconden * 1000);
  }
  window.BaabNepOor = {
    zeg(hoe, wie = '') { if (!beurt) return false; straks = { hoe, wie }; kijk(); return true; },
    get beurt() { return beurt; },
  };
  const doe = {
    laad() { if (adres.get('laadt') !== 'nooit') meld('oor.toestand', { naam: 'klaar', deel: 1 }); },
    mic() {
      const mag = adres.get('mic') ?? 'ja';
      if (mag === 'stil') meld('oor.mic', { stand: 'vraagt' }); else meld('oor.mic', mag === 'nee' ? { stand: 'nee', waarom: 'geweigerd' } : { stand: 'mag' });
    },
    beurt({ nr, verwacht, seconden }) { klaar('weg'); straks = null; beurt = { nr, verwacht, seconden, open: false, hart: setInterval(() => meld('oor.sterkte', { nr, hard: 0 }), 1000) }; kijk(); },
    dicht({ ja }) { if (spel && !ja) zweeg = performance.now(); spel = !!ja; if (ja && beurt) beurt.open = false; kijk(); },
    stop() { klaar('weg'); },
    sluit() { klaar('weg'); },
  };
  document.addEventListener('visibilitychange', () => { if (document.hidden) klaar('weg'); });
  return { ontvang(wat, bericht, meld_) { meld = meld_; doe[wat]?.(bericht); } };
}
