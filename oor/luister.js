// SPDX-License-Identifier: GPL-3.0-or-later
// Volgt wat de microfoon hoort, en beslist wat er in een beurt gezegd werd.
// Geen browser en geen klok: de tijd is het geluid dat binnenkwam, in blokken van 32 ms. Daarom is dit in node te toetsen (proef/los.mjs).
//
//   const l = new Luister(kaartjes);
//   l.begin({ nr: 1, verwacht: ['naam_baa'], seconden: 6 });
//   l.model = true;                      // de herkenner is er; tot dan telt elke stem
//   l.blok(pcm, kans);                   // 512 monsters, en de kans op een stem (stem.js); null = alleen op hoe hard het is
//   if (l.vraag) ...                     // { nr, pcm, woorden } voor de herkenner; zijn antwoord:  l.antwoord(nr, { leeg, past })
//   if (l.uitslag) ...                   // { nr, soort: 'goed' | 'stem' | 'stil', wie, na }        na = s sinds het eind van de stem
//   l.dicht(true); ... l.dicht(false);   // het spel zegt zelf iets
import { begonnen, gezegd, kies, woordenVan } from './kaart.js';

export const BLOK = 512, HZ = 16000, BLOK_S = BLOK / HZ;
const blokken = (s) => Math.max(1, Math.round(s / BLOK_S));

/** Zo zeker moet de stemdetectie zijn voor een begin, en hieronder is de stem weer weg. Dat is laag: bij "baa" van een kind twijfelt hij vaak, en of het "baa"
 *  was zegt de herkenner wel. */
export const AAN = 0.25, UIT = 0.15;
/** Zo lang duurt een "baa" op zijn minst (gemeten: een op de twintig kinderen is na 0,13 s klaar). Korter is een tik of een smak. */
export const KORT_S = 0.1;
/** Leek het nergens op, of is de herkenner er nog niet, dan is het alleen een stem als het een keer zo zeker was, en zo lang bijna zo zeker. Anders klonk er niets. */
export const ZEKER = 0.5, BIJNA = 0.35, ECHT_S = 0.16;
/** Een kind dat vlak bij de microfoon schreeuwt klinkt zo vervormd dat de stemdetectie er geen stem meer in hoort. Zo hard (-24 dB), en zoveel keer harder dan de
 *  kamer, gaat daarom ook naar de herkenner; hoort die er woorden in, dan was het een stem. */
const LUID = 0.063, LUIDER = 12;
/** Zachter dan dit is geen kind dat iets roept (-55 dB). */
const ZACHT = 0.0018;
/** Zonder stemdetectie: zo hard, en zoveel keer harder dan de kamer. */
const HARD = 0.008, KEER = 4;
/** Is de stem zo lang weg, dan kijken we alvast wat het was ... */
export const EVEN_S = 0.064;
/** ... en zo lang: dan is het woord uit, met de laatste b erbij. */
export const EIND_S = 0.26;
/** Zoveel geluid van voor de stem gaat mee naar de herkenner. */
export const VOOR_S = 0.2;
/** Wie zo lang doorroept krijgt alvast antwoord, en wat nog langer doorgaat is geen roepen meer. */
export const LANG_S = 1.5, MAX_S = 3.5;
/** Was het niets bekends, dan mag het kind nog even: "eh... baa", of eerst een ouder die "toe maar" zegt. Pas zo lang na die stem is het klaar. */
export const NOG_S = 1.5;
/** Rekent dit toestel er zo lang over, dan telt de stem gewoon als goed. */
export const GEDULD_S = 1.4;
/** Zo lang na het laatste woord van het spel is het oor dicht. */
export const DICHT_S = 0.5;
/** Een stem die in die tijd al begon telt ook, als er na het spel eerst zo lang niets klonk: dat is een kind dat vlug antwoordt, geen nagalm. */
export const ECHO_S = 0.2;
/** Het laatste geluid van het spel kan heel kort zijn ("b"), en uit een luidspreker komt het later terug dan het klonk. Een stem telt daarom pas zo lang nadat dat
 *  geluid begon. Gemeten: tot een halve tel vertraging hoort het spel zichzelf dan niet. */
export const NA_BEGIN_S = 0.65;
/** Roept een kind vlak na het spel, dwars door de nagalm heen, dan springt het geluid ineens zoveel keer (15 dB) boven het zachtste van net uit: dat is een nieuwe stem. */
const SPRONG = 5.6, SPRONG_HARD = 0.01;
/** Zoveel eerder dan de beurt mag een stem beginnen. */
const VOORAF_S = 0.6;
/** Een beurt duurt nooit langer dan dit, wat er ook klinkt: een tv praat door. */
const LANGST_S = 8;
/** Zo hard gaat alles naar de herkenner (-20 dB), en zoveel keer harder maken mag. */
const STERK = 0.1, MEER = 40;

export class Luister {
  /** @param {object} kaartjes kaartjes.json */
  constructor(kaartjes) {
    this.kaartjes = kaartjes;
    this.model = false;            // is de herkenner er al?
    this.n = 0;                    // zoveel blokken geluid tot nu toe
    this.sterkte = 0;              // 0..1, voor de oren van Stip
    this.praat = false;            // klinkt er nu een stem?
    this.beurt = null;
    this.vraag = null;
    this.uitslag = null;
    this._geluid = [];             // de laatste blokken: { pcm, kracht, stem }
    this._ruis = 0.01;             // een gok: harder dan dit is meteen een stem, ook in het eerste blok
    this._stem = null;             // de stem die nu klinkt
    this._bezig = 0;               // het nummer van de vraag waar de herkenner nu mee bezig is
    this._spel = false; this._zweeg = -1e9; this._begon = -1e9;      // het spel: zegt het nu iets, wanneer hield het op, en wanneer begon het laatste geluid
    this._dal = null;              // het zachtste sinds het spel zweeg
    this._gehad = -1e9;            // stemmen van voor dit blok hoorden bij een vorige beurt
    this._vraagnr = 0;
  }

  /** De microfoon gaat (weer) open: wat er hiervoor klonk hoort er niet bij. */
  wis() { this._geluid = []; this._stem = null; }

  /** verwacht = ids van kaartjes; leeg = elke stem is goed. zweeg = s geleden dat het spel zelf iets zei (als er intussen geen geluid liep). */
  begin({ nr, verwacht, seconden, zweeg }) {
    this.uitslag = this.vraag = null;
    this._bezig = 0;
    if (zweeg !== undefined) this._zweeg = this.n - Math.round(zweeg / BLOK_S);
    // stemmen = wat er klonk en nog niet beslist is; mis = de laatste stem die nergens op leek; half = het kind zei al het begin van het woord
    this.beurt = { nr, verwacht, seconden: blokken(seconden), begin: this.n, stil: 0, open: 0, stemmen: [], mis: null, half: null };
  }

  stop() { this.beurt = this.vraag = this.uitslag = null; this._gehad = this.n; }

  /** Het spel begint of stopt met praten. */
  dicht(ja) {
    if (this._spel && !ja) this._zweeg = this.n;
    if (ja && !this._spel) this._begon = this.n;
    this._spel = ja;
    if (ja && this.beurt) { this.beurt.stemmen = []; this.beurt.mis = this.beurt.half = this.vraag = null; this._bezig = 0; }      // wat er half klonk telt niet
  }

  get open() { return !!this.beurt && !this._spel && this.n - this._zweeg >= blokken(DICHT_S); }

  blok(pcm, kans) {
    let som = 0;
    for (let i = 0; i < pcm.length; i++) som += pcm[i] * pcm[i];
    const kracht = Math.sqrt(som / pcm.length);
    let s = this._stem;
    this.n++;
    this._ruis = Math.max(0.0005, Math.min(this._ruis * 1.006, kracht));             // het zachtste van de laatste tijd, en langzaam weer omhoog
    const luid = kracht > Math.max(LUID, LUIDER * this._ruis);
    const stem = kans === null ? kracht > Math.max(HARD, KEER * this._ruis) : luid || kans > (s ? UIT : AAN) && kracht > ZACHT;
    this.praat = stem;
    if (stem && s && this._doorheen(kracht, s)) { s.uit = true; s = this._stem = null; }
    this.sterkte = Math.min(1, Math.max(4 * kracht, 0.8 * this.sterkte));
    this._geluid.push({ pcm, kracht, stem });
    if (this._geluid.length > blokken(LANG_S + 2)) this._geluid.shift();
    if (stem) {
      if (!s) this._stem = this._nieuw(kans ?? 1);
      else { s.laatst = this.n; s.blokken++; s.zeker += (kans ?? 1) >= BIJNA; s.top = Math.max(s.top, kans ?? 1); }
    } else if (s && this.n - s.laatst >= blokken(EIND_S)) { s.uit = true; this._stem = null; }
    this._kijk();
  }

  /** Praat er iemand dwars door de nagalm van het spel heen? Alleen in de halve tel erna, en alleen als wat er klinkt nog bij het spel hoort. */
  _doorheen(kracht, s) {
    const sinds = this.n - this._zweeg;
    if (this._spel || sinds <= 0 || sinds > blokken(DICHT_S)) { this._dal = null; return false; }
    const sprong = this._dal !== null && kracht > SPRONG * this._dal && kracht > SPRONG_HARD && s.van < this._zweeg + blokken(ECHO_S);
    this._dal = Math.min(this._dal ?? 1, Math.max(kracht, ZACHT));
    return sprong;
  }

  /** van, laatst = nummers van blokken; blokken, zeker = zoveel met stem, en zoveel waar dat bijna zeker was; top = de grootste kans; uit = het is stil geworden;
   *  gevraagd = bij welk blok; heel = met het eind van het woord erbij */
  _nieuw(kans = 0) { return { van: this.n, laatst: this.n, blokken: 1, zeker: +(kans >= BIJNA), top: kans, uit: false, gevraagd: 0, heel: false }; }
  /** Was het een stem, ook als het nergens op leek? Een schreeuw die de stemdetectie niet kent is er een als de herkenner er zeker woorden in hoort. */
  _echt(s, uit = null) { return s.top >= ZEKER && s.zeker >= blokken(ECHT_S) || !!uit && s.blokken >= blokken(ECHT_S) && gezegd(this.kaartjes, uit); }

  _kijk() {
    const b = this.beurt;
    if (!b) return;
    if (!this.open) { b.stil = 0; return; }
    b.open++;
    let s = this._stem;
    if (s && !b.stemmen.includes(s)) {
      if (s.van >= Math.max(this._zweeg + blokken(ECHO_S), this._begon + blokken(NA_BEGIN_S), this._gehad, b.begin - blokken(VOORAF_S))) b.stemmen.push(s);
      // Die klonk al voor het oor openging. Gaat hij nog lang door, dan is het niet het spel dat naklinkt.
      else if (this.n - Math.max(this._zweeg + blokken(DICHT_S), this._gehad, b.begin) >= blokken(DICHT_S)) b.stemmen.push(s = this._stem = this._nieuw());
    }
    b.stemmen = b.stemmen.filter((x) => !x.uit || x.blokken >= blokken(KORT_S));     // te kort: er klonk niets
    for (const x of b.stemmen) if (x.blokken >= blokken(KORT_S) && this.beurt) this._volg(b, x);
    if (!this.beurt) return;
    if (b.stemmen.length) b.stil = 0;
    else if (b.mis || b.half) {
      const laatst = Math.max(b.mis?.laatst ?? 0, b.half?.laatst ?? 0);
      if (this.n - laatst >= blokken(NOG_S)) { if (b.half && b.mis?.laatst > b.half.laatst) this._klaar('goed', b.verwacht[0], b.half); else this._klaar('stem', '', b.mis ?? b.half); }
    }
    else if (++b.stil >= b.seconden) this._klaar('stil');
    if (this.beurt && b.open >= Math.max(blokken(LANGST_S), b.seconden + blokken(2))) { const x = b.stemmen.find((y) => this._echt(y)) ?? b.mis ?? b.half; this._klaar(x ? 'stem' : 'stil', '', x); }
  }

  /** Er klinkt een stem, of hij klonk net: is het al duidelijk wat het was? */
  _volg(b, s) {
    const stil = this.n - s.laatst, duur = this.n - s.van;
    if (!this.model || !b.verwacht.length) {
      if (this._echt(s) && (stil >= blokken(2 * EVEN_S) || duur >= blokken(LANG_S))) this._klaar('goed', b.verwacht[0], s);
      else if (s.uit) this._weg(b, s);
      return;
    }
    if (stil >= blokken(GEDULD_S) && this._echt(s)) { this._klaar('goed', b.verwacht[0], s); return; }
    if (this._bezig) return;
    if (s.uit) this._vraag(b, s, true);
    else if (stil >= blokken(EVEN_S)) { if (s.gevraagd < s.laatst) this._vraag(b, s, false); }
    else if (duur >= blokken(MAX_S)) {
      if (this._echt(s)) { this._klaar('stem', '', s); return; }
      this._weg(b, s); this._stem = null;          // zo lang, en geen stem: een stofzuiger, de wind. Dat hoort voortaan bij de kamer
      this._ruis = Math.min(...this._geluid.map((x) => x.kracht));
    }
    else if (duur >= blokken(LANG_S) && this.n - s.gevraagd >= blokken(LANG_S / 2)) this._vraag(b, s, false);
  }

  _vraag(b, s, heel) {
    this._bezig = ++this._vraagnr; s.wacht = this._bezig; s.heel = heel; s.gevraagd = this.n;
    const eerste = this.n - this._geluid.length + 1, van = Math.max(eerste, s.van - blokken(VOOR_S), this.n - blokken(LANG_S + VOOR_S)), rij = this._geluid.slice(van - eerste);
    // Een kind dat fluistert en een kind dat schreeuwt gaan even hard naar de herkenner.
    const st = rij.filter((x) => x.stem), kracht = Math.sqrt(st.reduce((q, x) => q + x.kracht * x.kracht, 0) / Math.max(1, st.length)), keer = Math.min(MEER, STERK / Math.max(1e-5, kracht));
    const pcm = new Float32Array(rij.length * BLOK);
    rij.forEach((x, i) => { for (let j = 0; j < x.pcm.length; j++) pcm[i * BLOK + j] = Math.max(-1, Math.min(1, x.pcm[j] * keer)); });
    this.vraag = { nr: s.wacht, pcm, woorden: woordenVan(this.kaartjes, b.verwacht) };
  }

  /** Het antwoord van de herkenner: `leeg` en per woord `past` (logaritmes van kansen, zie kaart.js). null = hij viel om. */
  antwoord(nr, uit) {
    if (nr !== this._bezig) return;
    this._bezig = 0;
    const b = this.beurt, s = b?.stemmen.find((x) => x.wacht === nr);
    if (!s) return;
    if (uit && begonnen(this.kaartjes, b.verwacht[0], uit)) { if (s.heel) { this._weg(b, s); if (!b.half) b.half = s; else b.mis = s; } return; }
    const wie = uit ? kies(this.kaartjes, b.verwacht, uit) : b.verwacht[0];
    if (wie) this._klaar('goed', wie, s, uit);
    else if (s.heel) { this._weg(b, s); if (this._echt(s, uit)) b.mis = s; }
  }
  _weg(b, s) { b.stemmen = b.stemmen.filter((x) => x !== s); }

  _klaar(soort, wie = '', s = null, uit = null) {
    const b = this.beurt;
    this.uitslag = { nr: b.nr, soort, wie, na: s ? (this.n - s.laatst) * BLOK_S : 0, duur: s ? s.blokken * BLOK_S : 0, uit };
    this.beurt = this.vraag = null;
    this._gehad = this.n;
  }
}
