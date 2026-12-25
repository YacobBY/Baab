#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Luistert een losse Arabische klank na met programma's die bij het kiezen (../oren.py) niet meedoen. Zo merk je een verkeerde letter die de kiezers goed vonden.
  naluisteren.py spel/stem/ar                       elke klank: hoe vaak horen ze precies de goede medeklinkers, en wat schrijven ze op
  naluisteren.py --kies naam_baa <map met pogingen>  verschillende pogingen van een klank op volgorde: de duidelijkste eerst
Elk geluid klinkt vijf keer, net iets anders (ruis, stilte, tempo), en dat op haar eigen toon en nog eens lager. Lager zijn ze gewend, maar een b die op een d lijkt hoor je alleen op haar eigen toon.
Een klank die niet in de lijst DOEL staat kan hij niet beoordelen: die noemt hij, en dan eindigt hij met een fout. Zet hem er dan eerst bij.
Een luisteraar is geen mens. Een th schrijven ze ook bij een lerares vaak op als s of f, en een losse n of een heel korte klank zegt ze weinig. Haalt iets hier weinig, leg er dan een opname van een mens naast.
Nodig: torch, transformers, soundfile, scipy en ffmpeg; de eerste keer haalt het 3,5 GB aan modellen op (HF_HOME = waar ze komen). Met een grafische kaart kost een klank twee tellen, zonder tien."""
import glob, json, math, os, re, subprocess, sys, unicodedata, warnings; warnings.filterwarnings("ignore")
from collections import Counter
import numpy as np
# naam: (model op Hugging Face, vaste versie). Alle drie Apache-2.0
WIE = {"ipa": ("facebook/wav2vec2-lv-60-espeak-cv-ft", "ae45363bf3413b374fecd9dc8bc1df0e24c3b7f4"), "klank": ("MostafaMaroof/wav2vec2-arabic-phoneme-asr", "8570af2d170af98abacb7fca98ffedef2bf07edb"), "letter": ("elgeish/wav2vec2-large-xlsr-53-arabic", "b5e6df14064b879671fd242c0366cbe2a68effc9")}
DOEL = {"naam_alif": "l f", "naam_baa": "b", "naam_taa": "t", "naam_thaa": "th", "naam_djiem": "dj m", "naam_chaa": "kh", "naam_daal": "d l", "naam_dhaal": "dh l", "naam_raa": "r", "naam_zaaj": "z y", "naam_sien": "s n", "naam_sjien": "sh n", "naam_ghajn": "gh y n",
        "naam_qaaf": "q f", "naam_kaaf": "k f", "naam_laam": "l m", "naam_miem": "m m", "naam_noen": "n n", "naam_waaw": "w w", "naam_jaa": "y", "klank_alif": "", "klank_baa": "b", "klank_noen": "n", "klank_raa": "r", "stuk_ba": "b", "stuk_baa": "b", "stuk_na": "n", "stuk_naa": "n",
        "stuk_ra": "r", "stuk_raa": "r", "woord_baab": "b b", "woord_naar": "n r", "woord_naab": "n b", "woord_ranaa": "r n", "woord_baabaa": "b b"}      # alleen de medeklinkers: daar gaat het mis. Een w of j telt alleen bij de letters die zo klinken
DOEL |= {"woord_toet": "t t", "woord_banaat": "b n t", "woord_nabaat": "n b t", "woord_daar": "d r", "woord_noeraa": "n r", "woord_jad": "y d", "woord_jaaraa": "y r", "woord_baried": "b r d", "woord_noer": "n r", "woord_wajaaraa": "w y r", "klank_taa": "t", "klank_waaw": "w", "klank_daal": "d", "klank_jaa": "y"}      # verhaal 2
DOEL |= {f"stuk_{s}": m for m, S in {"": "oeoe ie", "t": "toe ta ti toeoe taa tie", "b": "boe bi boeoe bie", "n": "noe ni noeoe nie", "d": "da di doe daa die doeoe", "y": "ja ji joe jaa jie joeoe", "r": "ri roe rie roeoe", "w": "wa wi woe waa wie woeoe"}.items() for s in S.split()}      # de stukjes van verhaal 2: alleen de medeklinker telt hier, of het een oe of een ie is niet
HIKJE = {f"naam_{x}" for x in "baa taa thaa chaa raa jaa".split()}      # deze eindigen op een hamza; bij al het andere hoort het geluid open te eindigen
BUCKWALTER = {"^": "th", "v": "th", "j": "dj", "x": "kh", "*": "dh", "$": "sh", "&": "D", "E": "3", "g": "gh", **{k: k for k in "bptHdrzsSDTZfqklmnhwy"}}
# wat er van een teken overblijft na het ontleden: van ç een c
IPA = [("d͡ʒ", "dj"), ("dʒ", "dj"), ("ɟ", "dj"), ("t͡ʃ", "tsj"), ("tʃ", "tsj"), ("ʒ", "zj"), ("θ", "th"), ("ð", "dh"), ("χ", "kh"), ("x", "kh"), ("c", "kh"), ("ɣ", "gh"), ("ʁ", "gh"), ("ʃ", "sh"), ("ʂ", "sh"), ("ɕ", "sh"), ("ħ", "H"), ("ɖ", "d"), ("ʈ", "t"), ("ɡ", "g"), ("ŋ", "n"), ("ɳ", "n"), ("ɾ", "r"), ("ɹ", "r"), ("ɻ", "r"), ("j", "y"), *((k, k) for k in "bpdtkqgfvszlmnrhw")]
VERSIES = ((.25, -55, 1.), (.4, -50, 1.), (.6, -60, 1.), (.3, -50, .95), (.5, -55, 1.05))      # stilte eromheen (s), ruis (dB), tempo
LAAG = .72

def medeklinkers(wie, tekst):
    if wie == "klank": return [BUCKWALTER[k[0]] for k in tekst.split() if k[0] in BUCKWALTER]
    if wie == "letter": return [BUCKWALTER[k] for k in tekst.split() if k in BUCKWALTER]
    t = re.sub("[\u0300-\u0360\u0362-\u036f]", "", unicodedata.normalize("NFD", tekst.replace(" ", ""))); uit = []; i = 0
    while i < len(t): a, b = next(((a, b) for a, b in IPA if t.startswith(a, i)), (t[i], None)); uit += [b] if b else []; i += len(a)
    return uit
def goed(klank, wie, tekst):
    """Precies de goede medeklinkers? Een w of j halverwege telt niet: die schrijven ze vaak bij een lange oe of ie. Aan het eind van zaaj en waaw wel, of een ie of oe die er zo klinkt."""
    wens, r = DOEL[klank].split(), medeklinkers(wie, tekst); los = lambda l: [k for k in l if k not in ("w", "y")]; eind = len(wens) < 2 or wens[-1] not in ("w", "y") or r[1:] and r[-1] == wens[-1] or tekst.replace(" ", "").endswith({"y": ("i", "iː", "ɪ", "ii"), "w": ("u", "uː", "ʊ", "uu")}[wens[-1]])
    return los(r) == los(wens) and (not wens or r[:1] == wens[:1]) and eind
def hamza(wie, tekst): return tekst.rstrip().endswith({"ipa": "ʔ", "klank": "<", "letter": "'"}[wie])
def lees(pad, laag):
    hz = int(subprocess.run(["ffprobe", "-v", "error", "-select_streams", "a", "-show_entries", "stream=sample_rate", "-of", "csv=p=0", pad], capture_output=True, text=True, check=True).stdout)
    a = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", pad, "-af", (f"asetrate={int(hz * LAAG)}," if laag else "") + "aresample=16000", "-ac", "1", "-f", "f32le", "-"], capture_output=True, check=True).stdout, "<f4").astype(np.float64)
    a = a / max(1e-6, np.abs(a).max()) * .5; v = np.flatnonzero(np.abs(a) > .0025); return a[max(0, v[0] - 200):v[-1] + 500] if len(v) else a
def versie(x, k):
    rand, ruis, tempo = VERSIES[k]; x = x if tempo == 1 else np.interp(np.arange(0, len(x) - 1, tempo), np.arange(len(x)), x); x = np.pad(x, int(rand * 16000)); return (x + np.random.default_rng(7 + k).standard_normal(len(x)) * .1 * 10 ** (ruis / 20)).astype(np.float32)
class Luisteraar:
    def __init__(s, naam):
        import torch; from huggingface_hub import snapshot_download; from transformers import Wav2Vec2FeatureExtractor, Wav2Vec2ForCTC
        p = snapshot_download(WIE[naam][0], revision=WIE[naam][1], ignore_patterns=["*.msgpack", "*.h5", "*.ot", "optimizer*", "training_args*", "checkpoint*", "runs/*"]); s.torch = torch; s.op = "cuda" if torch.cuda.is_available() else "cpu"
        s.teken = {i: t for t, i in json.load(open(p + "/vocab.json", encoding="utf-8")).items()}; s.maat = Wav2Vec2FeatureExtractor(feature_size=1, sampling_rate=16000, padding_value=0., do_normalize=True, return_attention_mask=True); s.m = Wav2Vec2ForCTC.from_pretrained(p).eval().to(s.op); s.leeg = s.m.config.pad_token_id
        if s.teken.get(s.leeg) not in ("[PAD]", "<pad>"): s.leeg = next((i for i, t in s.teken.items() if t in ("[PAD]", "<pad>")), s.leeg)
    def hoor(s, x):
        with s.torch.no_grad(): k = s.m(s.maat(x, sampling_rate=16000, return_tensors="pt").input_values.to(s.op)).logits[0].argmax(-1).tolist()
        r = [s.teken.get(i, "?") for j, i in enumerate(k) if i != s.leeg and (j == 0 or i != k[j - 1])]; return " ".join(t for t in r if t not in ("<s>", "</s>", "<unk>", "[UNK]", "sil", "|"))

if __name__ == "__main__":
    A = sys.argv[1:]; kies = A.pop(1) if A[:1] == ["--kies"] else None; A = A[1:] if kies else A
    B = [p for a in A for p in (sorted(q for x in ("ogg", "wav", "flac") for q in glob.glob(f"{a}/*.{x}")) if os.path.isdir(a) else [a])]; id_ = lambda p: kies or os.path.splitext(os.path.basename(p))[0]; weg = [p for p in B if id_(p) not in DOEL]; B = [p for p in B if id_(p) in DOEL]
    if not B and not weg: sys.exit(__doc__)
    G = {(p, laag): lees(p, laag) for p in B for laag in (0, 1)}; R = {p: dict(goed=[0, 0], hamza=0, zegt=[]) for p in B}; n = len(WIE) * len(VERSIES)
    for w in WIE:
        o = Luisteraar(w)
        for (p, laag), x in G.items():
            t = [o.hoor(versie(x, k)) for k in range(len(VERSIES))]; R[p]["goed"][laag] += sum(goed(id_(p), w, y) for y in t); R[p]["hamza"] += sum(hamza(w, y) for y in t); R[p]["zegt"].append(f"{w}{' laag' * laag} {Counter(t).most_common(1)[0][0]}")
        del o
    print(f"{'':28} goed van de {n}: op haar toon, en lager;  een hamza aan het eind, van {2 * n}")
    for p, r in sorted(R.items(), key=lambda q: -(sum(q[1]["goed"]) + (.3 if kies in HIKJE else -.3) * q[1]["hamza"]) if kies else (sum(q[1]["goed"]), q[0])): print(f"{os.path.splitext(os.path.basename(p))[0]:28} {r['goed'][0]:2} {r['goed'][1]:2}   {r['hamza']:2}   " + " | ".join(r["zegt"]))
    if weg: sys.exit("NIET BELUISTERD, want deze staan niet in DOEL (bovenin dit script): " + " ".join(sorted(os.path.basename(p) for p in weg)))
