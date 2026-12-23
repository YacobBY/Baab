// SPDX-License-Identifier: GPL-3.0-or-later
// Geeft het geluid van de microfoon door aan de pagina, in stukjes van 32 ms, op het tempo van de AudioContext.  (Naar Leesspel.)
const STUK = Math.round(sampleRate * 0.032);
class Opname extends AudioWorkletProcessor {
  constructor() { super(); this.buf = new Float32Array(STUK); this.n = 0; }
  process(inputs) {
    const kanaal = inputs[0]?.[0];
    if (!kanaal) return true;                    // even geen microfoon aan de knoop: blijven leven
    for (let i = 0; i < kanaal.length;) {
      const k = Math.min(kanaal.length - i, STUK - this.n);
      this.buf.set(kanaal.subarray(i, i + k), this.n);
      this.n += k; i += k;
      if (this.n === STUK) { this.port.postMessage(this.buf, [this.buf.buffer]); this.buf = new Float32Array(STUK); this.n = 0; }
    }
    return true;
  }
}
registerProcessor('opname', Opname);
