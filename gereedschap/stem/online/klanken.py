#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Schrijft op welke KLANKEN er in een opname zitten, niet welk woord. Zo zie je of "baa" kort of lang is, en of er een hikje (hamza) aan het eind zit.
  klanken.py uit.json a.wav b.wav ...      of: klanken.py uit.json @lijst.txt      per regel: bestand, of bestand<tab>mogelijkheid<tab>mogelijkheid ...
Twee luisteraars: `ar` kent de klanken van het Arabisch van school (a kort, aa lang, < is het hikje, AA/T/S/D de dikke klanken), `ipa` kent de klanken van tientallen talen.
Staan er mogelijkheden bij ("b aa <", "b aa", "b a"), dan zegt `ar` ook hoeveel beter de ene past dan de andere (in log-kans; 0 = de beste)."""
import json, math, os, sys, numpy as np, soundfile as sf, torch
from scipy.signal import resample_poly
from transformers import AutoFeatureExtractor, Wav2Vec2BertForCTC, Wav2Vec2ForCTC
from huggingface_hub import hf_hub_download
AR, IPA = "MostafaMaroof/w2v-bert-2.0-arabic-phoneme-asr", "facebook/wav2vec2-xlsr-53-espeak-cv-ft"
if len(sys.argv) < 3: sys.exit(__doc__)
uit, rij = sys.argv[1], sys.argv[2:]
if rij[0].startswith("@"): rij = [r.rstrip("\n") for r in open(rij[0][1:], encoding="utf-8") if r.strip()]
torch.set_num_threads(int(os.environ.get("DRADEN", "12")))

def lees(b):
    a, sr = sf.read(b, dtype="float32", always_2d=True); a = a.mean(1); g = math.gcd(sr, 16000)
    a = a if sr == 16000 else resample_poly(a, 16000 // g, sr // g).astype(np.float32)
    return np.concatenate([np.zeros(4800, np.float32), a / max(1e-6, np.abs(a).max()) * .5, np.zeros(4800, np.float32)])     # 0,3 s stilte eromheen, gelijke sterkte
class Luisteraar:
    def __init__(s, naam, soort):
        s.f = AutoFeatureExtractor.from_pretrained(naam); s.m = soort.from_pretrained(naam).eval()
        s.nr = json.load(open(hf_hub_download(naam, "vocab.json"), encoding="utf-8")); s.teken = {i: t for t, i in s.nr.items()}
        s.leeg = s.nr.get("[PAD]", s.nr.get("<pad>", s.m.config.pad_token_id)); s.weg = {"|", "[UNK]", "[PAD]", "<pad>", "<unk>", "<s>", "</s>"}
    def kans(s, a):
        with torch.no_grad(): return torch.log_softmax(s.m(**s.f(a, sampling_rate=16000, return_tensors="pt")).logits[0], -1)
    def lees(s, k, duur):
        """[[klank, begin, zekerheid], ...]; de tijd telt vanaf het begin van het bestand"""
        r, vorige, stap = [], None, duur / len(k)
        for i, (p, n) in enumerate(zip(*[x.tolist() for x in k.max(-1)])):
            if n != vorige and n in s.teken and s.teken[n] not in s.weg: r.append([s.teken[n], round(i * stap - .3, 2), round(math.exp(p), 2)])
            vorige = n
        return r
    def past(s, k, klanken):
        d = torch.tensor([s.nr[x] for x in klanken.split()])
        return -float(torch.nn.functional.ctc_loss(k[:, None], d[None], torch.tensor([len(k)]), torch.tensor([len(d)]), blank=s.leeg, reduction="sum"))
ar, ipa = Luisteraar(AR, Wav2Vec2BertForCTC), Luisteraar(IPA, Wav2Vec2ForCTC)
klaar = []
for r in rij:
    b, *mog = r.split("\t"); a = lees(b); k = ar.kans(a); d = {"bestand": b, "ar": ar.lees(k, len(a) / 16000), "ipa": ipa.lees(ipa.kans(a), len(a) / 16000)}
    if mog: v = {m: ar.past(k, m) for m in mog}; t = max(v.values()); d["past"] = {m: round(x - t, 1) for m, x in sorted(v.items(), key=lambda q: -q[1])}
    klaar.append(d); print(os.path.basename(b), "| ar:", " ".join(x[0] for x in d["ar"]), "| ipa:", " ".join(x[0] for x in d["ipa"]), "|", d.get("past", ""), flush=True)
json.dump(klaar, open(uit, "w", encoding="utf-8"), ensure_ascii=False, indent=1); print("KLAAR", len(klaar))
