// SPDX-License-Identifier: GPL-3.0-or-later
// De microfoon: 16 kHz mono, in blokken van 512 monsters (32 ms). Het geluid blijft op het toestel.  (Naar Leesspel.)
//
// Wat er op telefoons mis kan gaan en wat er dan gebeurt:
//   geweigerd, geen microfoon, bezet      open() geeft een MicrofoonFout met `soort` (en de `name` van de browser)
//   de browser kan geen 16 kHz geven      we nemen zijn eigen tempo en rekenen zelf om (omreken.js)
//   de AudioContext is opgeschort         open() en wek() zetten hem weer aan
//   de microfoon valt weg (telefoontje, oordopjes uit)   `weg` wordt waar; open() haalt een nieuwe
import { Omreken } from './omreken.js';

const HZ = 16000, BLOK = 512;
// Geen filters van de browser: die snijden van een woord van een kwart seconde het begin eraf. Wel vanzelf harder en zachter.
const WENS = { audio: { channelCount: 1, echoCancellation: false, noiseSuppression: false, autoGainControl: true } };

export class MicrofoonFout extends Error {
  /** @param {'geweigerd'|'geen microfoon'|'bezet'|'kan niet'} soort */
  constructor(soort, e) {
    super(e?.message || String(e || soort));
    this.name = e?.name || 'MicrofoonFout';
    this.soort = soort;
  }
}
const SOORT = { NotAllowedError: 'geweigerd', SecurityError: 'geweigerd', NotFoundError: 'geen microfoon', OverconstrainedError: 'geen microfoon',
  NotReadableError: 'bezet', AbortError: 'bezet' };

/** Een poging die al opgegeven is krijgt nog zo lang om af te lopen; dan vragen we het gewoon opnieuw. Zo telt de tik van het kind nog. */
const LAAT_MS = 250;
/** Heeft iets anders de microfoon net vast, dan na zo lang nog een keer. */
const BEZET_MS = 400;
const wacht = (ms) => new Promise((ok) => { setTimeout(ok, ms); });
/** Alleen op een iPhone of iPad: 'playback' klinkt ook als het schuifje op stil staat (toestel.js zet dat), maar dan geeft Safari geen microfoon. */
const sessie = (soort) => { if (navigator.audioSession) navigator.audioSession.type = soort; };

export class Microfoon {
  /** @param {(pcm: Float32Array) => void} opBlok krijgt 512 monsters per keer */
  constructor(opBlok) {
    this.opBlok = opBlok;
    this.hz = 0;                   // het tempo van de AudioContext; 16000 = de browser rekent zelf om
    this._ctx = null; this._knoop = null; this._bron = null; this._stroom = null;
    this._opent = null; this._opentVoor = 0;      // de belofte van een open() die bezig is, en bij welke _beurt hij hoort
    this._beurt = 0;               // sluit() telt door: een open() die nog bezig is wordt daarmee ongeldig
    this._rest = new Float32Array(0);
  }

  /** Geeft de microfoon (nog) geluid? */
  get weg() { return this._stroom?.getAudioTracks()[0]?.readyState !== 'live'; }
  /** Is hij nog aan het opengaan? De browser vraagt het misschien nog. */
  get bezig() { return !!this._opent; }
  /** De telefoon heeft hem even afgepakt (een gesprek): er komt stilte binnen die niets zegt. */
  get gedempt() { return !!this._stroom?.getAudioTracks()[0]?.muted; }

  /** Open de microfoon, of zorg dat hij weer loopt. Mag vaker; de eerste keer vanuit een tik. */
  open() {
    if (this._opent && this._opentVoor === this._beurt) return this._opent;
    if (!this._opent && !this.weg) return this.wek();
    // Gesloten terwijl hij nog openging, en nu toch weer open: eerst het oude openen laten aflopen, maar daar niet op blijven wachten.
    const eerder = this._opent, mijn = this._opentVoor = ++this._beurt;
    const p = (eerder ? Promise.race([eerder.catch(() => {}), wacht(LAAT_MS)]) : Promise.resolve()).then(() => this._open(mijn)).finally(() => { if (this._opent === p) this._opent = null; });
    return this._opent = p;
  }

  async _open(mijn) {
    if (mijn !== this._beurt) throw new MicrofoonFout('kan niet', 'de microfoon is alweer gesloten');
    if (!navigator.mediaDevices?.getUserMedia) throw new MicrofoonFout('kan niet', 'deze pagina mag de microfoon niet gebruiken (geen https?)');
    let stroom;
    sessie('play-and-record');                   // blijft zo, ook als de microfoon straks dicht is: teruggaan terwijl hij loopt zet hem uit
    for (let keer = 1; !stroom; keer++) {
      try { stroom = await navigator.mediaDevices.getUserMedia(WENS); }
      catch (e) {
        const soort = SOORT[e?.name] || 'kan niet';
        if (soort !== 'bezet' || keer > 1 || mijn !== this._beurt) { if (mijn === this._beurt) sessie('playback'); throw new MicrofoonFout(soort, e); }
        await wacht(BEZET_MS);
      }
    }
    try {
      if (mijn === this._beurt) await this._sluitAan(stroom);
      if (mijn !== this._beurt) throw new MicrofoonFout('kan niet', 'de microfoon is alweer gesloten');
    } catch (e) {
      stroom.getTracks().forEach((t) => t.stop());
      if (this._stroom === stroom) this._stroom = null;
      throw e instanceof MicrofoonFout ? e : new MicrofoonFout('kan niet', e);
    }
    await this.wek();
  }

  /** De eerste AudioContext die deze microfoon aanneemt. Firefox weigert een ander tempo dan dat van de microfoon. */
  async _sluitAan(stroom) {
    const eigen = stroom.getAudioTracks()[0]?.getSettings?.().sampleRate;
    let fout;
    for (const hz of [null, HZ, undefined, eigen]) {      // null = de context die er nog is van de vorige keer
      if (hz === null && !this._ctx) continue;
      try {
        if (hz !== null) await this._maak(hz);
        this._bron?.disconnect();
        this._bron = this._ctx.createMediaStreamSource(stroom);
        this._bron.connect(this._knoop);
        this._stroom = stroom;
        return;
      } catch (e) { fout = e; }
    }
    throw fout;
  }

  async _maak(hz) {
    this._ctx?.close().catch(() => {});
    this._ctx = this._bron = null;
    const ctx = new AudioContext(hz ? { sampleRate: hz } : {});
    try {
      await ctx.audioWorklet.addModule(new URL('opname-worklet.js', import.meta.url).href);
      const knoop = new AudioWorkletNode(ctx, 'opname', { numberOfOutputs: 1, channelCount: 1, channelCountMode: 'explicit' });
      const stil = ctx.createGain();
      stil.gain.value = 0;                       // niets terug naar de luidspreker; zonder uitgang rekent de browser de knoop niet uit
      knoop.connect(stil).connect(ctx.destination);
      const om = ctx.sampleRate === HZ ? null : new Omreken(ctx.sampleRate);
      knoop.port.onmessage = (e) => { if (this._ctx === ctx && !this.weg) this._stuk(om ? om.voed(e.data) : e.data); };
      this._ctx = ctx; this._knoop = knoop; this.hz = ctx.sampleRate;
    } catch (e) { ctx.close().catch(() => {}); throw e; }
  }

  /** Maakt er blokken van precies 512 van. */
  _stuk(x) {
    if (this._rest.length || x.length !== BLOK) {
      const alles = new Float32Array(this._rest.length + x.length);
      alles.set(this._rest); alles.set(x, this._rest.length);
      let i = 0;
      for (; i + BLOK <= alles.length; i += BLOK) this.opBlok(alles.slice(i, i + BLOK));
      this._rest = alles.slice(i);
    } else this.opBlok(x);
  }

  /** Zet de AudioContext weer aan als de browser hem heeft opgeschort. Blijft nooit hangen: buiten een tik mag hij soms niet. */
  async wek() {
    const ctx = this._ctx;
    if (ctx && ctx.state !== 'running') await Promise.race([ctx.resume().catch(() => {}), wacht(1500)]);
  }

  /** Laat de microfoon los: het lampje gaat uit. De AudioContext blijft bewaard, dan is de volgende keer openen snel; `helemaal` = die ook weg, want de app is uit
   *  beeld, en anders zet de pagina hem bij terugkomst weer aan. */
  sluit(helemaal = false) {
    this._beurt++;
    this._bron?.disconnect();
    this._stroom?.getTracks().forEach((t) => t.stop());
    this._bron = this._stroom = null;
    this._rest = new Float32Array(0);
    if (helemaal) { this._ctx?.close().catch(() => {}); this._ctx = null; } else if (this._ctx?.state === 'running') this._ctx.suspend().catch(() => {});
  }
}
