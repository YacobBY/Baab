// SPDX-License-Identifier: GPL-3.0-or-later
// Is dit een stem, of ander geluid? Silero VAD (v6, het deel voor 16 kHz; MIT, zie tinyasr/BRON.txt), hier uitgeschreven in gewoon JavaScript.
// Zo werkt het ook als de rekenkern van de herkenner er nog niet is, of niet kan. Kost op een gewone computer 1 % van een processor.
//   const s = new Stem(await (await fetch('modellen/stem.bin')).arrayBuffer());
//   const kans = s.kans(blok);        // 512 monsters van 16 kHz (32 ms) -> 0..1
//   s.wis();                          // vergeet wat er voor dit moment klonk
// stem.bin maakt haal-modellen.sh uit silero_vad.onnx: dezelfde gewichten, als halve floats, zonder het deel voor 8 kHz.

/** Zoveel monsters gaan er per keer in. */
export const BLOK = 512;
const VOOR = 64;                                 // het model ziet ook het staartje van het vorige blok
const N = 256, STAP = 128, BAK = N / 2 + 1, H = 128;
/** De lagen: kanalen in, kanalen uit, stap. Overal drie tijdstappen breed. */
export const LAGEN = [[BAK, 128, 1], [128, 64, 2], [64, 64, 2], [64, 128, 1]];
/** Wat er in stem.bin staat, op volgorde: naam in de onnx, en hoeveel getallen. */
export const DELEN = [
  ...LAGEN.flatMap(([van, naar], i) => [[`encoder.${i}.reparam_conv.weight`, naar * van * 3], [`encoder.${i}.reparam_conv.bias`, naar]]),
  ['decoder.rnn.weight_ih', 4 * H * H], ['decoder.rnn.weight_hh', 4 * H * H], ['decoder.rnn.bias_ih', 4 * H], ['decoder.rnn.bias_hh', 4 * H],
  ['decoder.decoder.2.weight', H], ['decoder.decoder.2.bias', 1],
];
export const GETALLEN = DELEN.reduce((n, [, k]) => n + k, 0);

/** Halve floats -> gewone. */
function heel(buf) {
  const h = new Uint16Array(buf), uit = new Float32Array(h.length);
  for (let i = 0; i < h.length; i++) {
    const v = h[i], e = v >> 10 & 31, m = v & 1023;
    const g = e === 0 ? m * 2 ** -24 : e === 31 ? NaN : (1 + m / 1024) * 2 ** (e - 15);
    uit[i] = v & 32768 ? -g : g;
  }
  return uit;
}

const sigmoid = (x) => 1 / (1 + Math.exp(-x));
/** De som van w[o + i] * x[i]. Vier tegelijk: dat rekent een processor bijna drie keer zo vlug uit. */
function maal(w, o, x, n) {
  let a = 0, b = 0, c = 0, d = 0, i = 0;
  for (; i + 3 < n; i += 4) { a += w[o + i] * x[i]; b += w[o + i + 1] * x[i + 1]; c += w[o + i + 2] * x[i + 2]; d += w[o + i + 3] * x[i + 3]; }
  for (; i < n; i++) a += w[o + i] * x[i];
  return a + b + c + d;
}

export class Stem {
  /** @param {ArrayBuffer} buf stem.bin */
  constructor(buf) {
    if (buf.byteLength !== 2 * GETALLEN) throw new Error('stem.bin heeft niet de goede lengte');
    const w = heel(buf), deel = {};
    let o = 0;
    for (const [naam, n] of DELEN) { deel[naam] = w.subarray(o, o + n); o += n; }
    this._lagen = LAGEN.map(([van, naar, stap], i) => ({ van, naar, stap, w: deel[`encoder.${i}.reparam_conv.weight`], b: deel[`encoder.${i}.reparam_conv.bias`] }));
    this._ih = deel['decoder.rnn.weight_ih']; this._hh = deel['decoder.rnn.weight_hh'];
    this._b = deel['decoder.rnn.bias_ih'].map((v, i) => v + deel['decoder.rnn.bias_hh'][i]);
    this._uw = deel['decoder.decoder.2.weight']; this._ub = deel['decoder.decoder.2.bias'][0];
    this._hann = new Float32Array(N).map((_, i) => 0.5 - 0.5 * Math.cos(2 * Math.PI * i / N));
    this._cos = new Float32Array(N / 2).map((_, i) => Math.cos(2 * Math.PI * i / N));
    this._sin = new Float32Array(N / 2).map((_, i) => -Math.sin(2 * Math.PI * i / N));
    this._om = new Uint8Array(N).map((_, i) => { let r = 0; for (let b = 1, k = i; b < N; b <<= 1, k >>= 1) r = r << 1 | k & 1; return r; });
    this._re = new Float32Array(N); this._im = new Float32Array(N);
    this._a = new Float32Array(VOOR + BLOK + VOOR);
    this._g = new Float32Array(4 * H);
    this.wis();
  }

  wis() { this._h = new Float32Array(H); this._c = new Float32Array(H); this._ctx = new Float32Array(VOOR); }

  /** @param {Float32Array} x 512 monsters @returns {number} de kans dat hier een stem klinkt */
  kans(x) {
    const a = this._a, n = VOOR + BLOK;
    a.set(this._ctx); a.set(x, VOOR);
    for (let i = 0; i < VOOR; i++) a[n + i] = a[n - 2 - i];          // gespiegeld verder
    this._ctx.set(x.subarray(BLOK - VOOR));
    let t = (a.length - N) / STAP + 1, h = new Float32Array(t * BAK);
    for (let i = 0; i < t; i++) this._sterkte(i * STAP, h, i * BAK);
    for (const l of this._lagen) [h, t] = laag(l, h, t);
    return this._geheugen(h);
  }

  /** Hoe hard klinkt elke toon in 256 monsters vanaf `van`? */
  _sterkte(van, uit, o) {
    const re = this._re, im = this._im;
    for (let i = 0; i < N; i++) re[this._om[i]] = this._a[van + i] * this._hann[i];
    im.fill(0);
    for (let b = 1; b < N; b <<= 1) {
      const s = N / (2 * b);
      for (let i = 0; i < N; i += 2 * b) for (let k = 0; k < b; k++) {
        const c = this._cos[k * s], d = this._sin[k * s], p = i + k, q = p + b, r = re[q] * c - im[q] * d, j = re[q] * d + im[q] * c;
        re[q] = re[p] - r; im[q] = im[p] - j; re[p] += r; im[p] += j;
      }
    }
    for (let k = 0; k < BAK; k++) uit[o + k] = Math.sqrt(re[k] * re[k] + im[k] * im[k]);
  }

  /** De LSTM: wat klonk er tot nu toe? */
  _geheugen(x) {
    const g = this._g, { _h: h, _c: c, _ih: ih, _hh: hh } = this;
    for (let i = 0, o = 0; i < 4 * H; i++, o += H) {
      g[i] = this._b[i] + maal(ih, o, x, H) + maal(hh, o, h, H);
    }
    let z = this._ub;
    for (let j = 0; j < H; j++) {
      c[j] = sigmoid(g[H + j]) * c[j] + sigmoid(g[j]) * Math.tanh(g[2 * H + j]);
      h[j] = sigmoid(g[3 * H + j]) * Math.tanh(c[j]);
      if (h[j] > 0) z += h[j] * this._uw[j];
    }
    return sigmoid(z);
  }
}

/** Een laag: drie tijdstappen breed, met een rand van nullen, en alles onder nul wordt nul. x = tijd na tijd alle kanalen. */
function laag({ van, naar, stap, w, b }, x, t) {
  const tu = Math.floor((t - 1) / stap) + 1, uit = new Float32Array(tu * naar), k = new Float32Array(van * 3);
  for (let i = 0; i < tu; i++) {
    k.fill(0);
    for (let j = 0; j < 3; j++) {
      const s = i * stap + j - 1;
      if (s >= 0 && s < t) for (let c = 0, o = s * van; c < van; c++) k[c * 3 + j] = x[o + c];
    }
    for (let u = 0, o = 0; u < naar; u++, o += van * 3) {
      const s = b[u] + maal(w, o, k, van * 3);
      if (s > 0) uit[i * naar + u] = s;
    }
  }
  return [uit, tu];
}
