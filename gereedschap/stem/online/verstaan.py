#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Laat Whisper opschrijven wat er in geluidsbestanden gezegd wordt, met tijden per woord. Draait op de processor (int8), dus op elke machine met faster-whisper.
  verstaan.py uit.json a.wav b.mp3 ...        of: verstaan.py uit.json @lijst.txt   (per regel een bestand)
  TAAL=ar (standaard; "zelf" = laat Whisper kiezen)  MODEL=map van het model  DRADEN=16  WENK="tekst die Whisper vooraf leest"
Per bestand: {bestand, taal, zeker, s, stukken: [{t, e, tekst, p, stil, woorden: [{w, t, e, p}]}]}. Al gedane bestanden slaat hij over."""
import glob, json, math, os, sys, time
import numpy as np, soundfile as sf
from faster_whisper import WhisperModel
from scipy.signal import resample_poly
if len(sys.argv) < 3: sys.exit(__doc__)
uit, rij = sys.argv[1], sys.argv[2:]
if rij[0].startswith("@"): rij = [r.strip() for r in open(rij[0][1:], encoding="utf-8") if r.strip()]
MODEL = os.environ.get("MODEL") or glob.glob(os.path.expanduser("~/.cache/huggingface/hub/models--Systran--faster-whisper-large-v3/snapshots/*"))[0]
TAAL = os.environ.get("TAAL", "ar"); WENK = os.environ.get("WENK") or None
klaar = json.load(open(uit, encoding="utf-8")) if os.path.exists(uit) else []
gehad = {r["bestand"] for r in klaar}
def lees(b):                                     # elk geluid wordt 16 kHz mono
    a, sr = sf.read(b, dtype="float32", always_2d=True); a = a.mean(1); g = math.gcd(sr, 16000)
    return a if sr == 16000 else resample_poly(a, 16000 // g, sr // g).astype(np.float32)
w = WhisperModel(MODEL, device="cpu", compute_type="int8", cpu_threads=int(os.environ.get("DRADEN", "16")))
begin = time.time()
for i, b in enumerate(rij):
    if b in gehad: continue
    seg, info = w.transcribe(lees(b), language=None if TAAL == "zelf" else TAAL, beam_size=5, word_timestamps=True, condition_on_previous_text=False, initial_prompt=WENK, vad_filter=bool(os.environ.get("VAD")))
    klaar.append({"bestand": b, "taal": info.language, "zeker": round(info.language_probability, 2), "s": round(info.duration, 2), "stukken": [
        {"t": round(s.start, 2), "e": round(s.end, 2), "tekst": s.text.strip(), "p": round(s.avg_logprob, 2), "stil": round(s.no_speech_prob, 2),
         "woorden": [{"w": q.word.strip(), "t": round(q.start, 2), "e": round(q.end, 2), "p": round(q.probability, 2)} for q in (s.words or [])]} for s in seg]})
    if i % 20 == 0 or i == len(rij) - 1: json.dump(klaar, open(uit + ".half", "w", encoding="utf-8"), ensure_ascii=False, indent=1); os.replace(uit + ".half", uit)
    print(f"{i + 1}/{len(rij)} {round(time.time() - begin)} s  {os.path.basename(b)}: {' '.join(s['tekst'] for s in klaar[-1]['stukken'])[:90]}", flush=True)
json.dump(klaar, open(uit, "w", encoding="utf-8"), ensure_ascii=False, indent=1); print("KLAAR", len(klaar))
