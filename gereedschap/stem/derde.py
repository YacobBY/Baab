#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Luistert de Nederlandse opnames na met programma's die bij het kiezen (maak.py) niet meededen: wie kiest, moet niet ook keuren.
  derde.py                      elke zin uit het spel
  derde.py hij_heet_baa stip    alleen deze
  derde.py --keus stip ...      de vier bewaarde pogingen van een zin naast elkaar (WERK/uit/keus/). Is er een beter: maak.py kies stip 3 "waarom"
Verstaan   Qwen3-ASR en Parakeet v3 schrijven op wat ze horen, zonder de zin te kennen: eerst het Nederlands alleen, en bij een zin met een plek voor de Arabische stem ook de hele zin zoals het spel hem laat klinken.
Stem       WavLM legt elke opname naast de ankers van alle dieren. Het eigen anker moet het dichtst bij liggen. Stip en Rana praten even hoog: aan een los woordje hoort hij het verschil niet, dus een klein verschil telt niet.
Randen     het begin en het eind zijn stil, zonder klik, en in de stilte voor en na een stukje zit niets meer van de naam die eruit geknipt is.
Een opmerking is een reden om zelf te luisteren, geen bewijs. Bij een los woordje ("Hoi", "En") raden ze maar wat. Kijk dan naar de hele zin.
Nodig: transformers, torch, soundfile, ffmpeg, en deze modellen (samen 7 GB, in HF_HOME): Qwen/Qwen3-ASR-1.7B-hf (Apache-2.0), nvidia/parakeet-tdt-0.6b-v3 (CC BY 4.0), microsoft/wavlm-base-plus-sv. De uitkomst komt ook in WERK/derde.json. PROCESSOR=1 rekent zonder grafische kaart (vijf tellen per zin), DRADEN=8 met zoveel draden."""
import sys, os, json, glob, subprocess, warnings; warnings.filterwarnings("ignore")
import numpy as np
from tekst import *; from stukken import Zin; import mond
SPEL = os.environ.get("STEM_SPEL", WORTEL + "/spel"); SR = 48000; Z = json.load(open(SPEL + "/verhaal/zinnen.json"))["zinnen"]
def lees(p, sr=SR): return np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-f", "f32le", "-ar", str(sr), "-ac", "1", "-"], capture_output=True, check=True).stdout, "<f4").astype(np.float64)
def model(naam):
    """Waar het model staat: wat er al is, en anders ophalen."""
    from huggingface_hub import constants, snapshot_download
    p = [p for p in glob.glob(f"{constants.HF_HUB_CACHE}/models--{naam.replace('/', '--')}/snapshots/*") if glob.glob(p + "/*.safetensors") + glob.glob(p + "/pytorch_model.bin")]; return p[0] if p else snapshot_download(naam, allow_patterns=["*.json", "*.jinja", "*.safetensors", "pytorch_model.bin"])
def namen(id_):
    """De opnames van een zin, in de volgorde waarin het spel ze speelt: ["nl/hij_heet_baa-1", "ar/naam_baa"]"""
    z = Zin(Z[id_]["tekst"]); nr = 0; uit = []
    for d in z.delen: nr += d[0] == "nl"; uit.append("ar/" + d[2] if d[0] == "ar" else f"nl/{id_}" + ("" if z.heel else f"-{nr}"))
    return uit
def rust(a, voor=.3, na=.4): return np.concatenate([np.zeros(int(voor * 16000)), a / max(1e-6, np.abs(a).max()) * .6, np.zeros(int(na * 16000))]).astype(np.float32)
class Qwen:
    def __init__(s, op):
        import torch; from transformers import AutoProcessor, AutoModelForMultimodalLM
        p = model("Qwen/Qwen3-ASR-1.7B-hf"); s.t, s.op = torch, op; s.p = AutoProcessor.from_pretrained(p); s.soort = torch.bfloat16 if op == "cuda" else torch.float32; s.m = AutoModelForMultimodalLM.from_pretrained(p, dtype=s.soort).to(op).eval()
    def hoor(s, a):
        x = s.p.apply_transcription_request(audio=rust(a), language="Dutch").to(s.op, s.soort)
        with s.t.no_grad(): o = s.m.generate(**x, max_new_tokens=96, do_sample=False)
        return s.p.decode(o[:, x["input_ids"].shape[1]:], return_format="transcription_only")[0]
class Parakeet:
    def __init__(s, op):
        import torch; from transformers import AutoProcessor, AutoModelForTDT
        p = model("nvidia/parakeet-tdt-0.6b-v3"); s.t, s.op = torch, op; s.p = AutoProcessor.from_pretrained(p); s.m = AutoModelForTDT.from_pretrained(p, dtype=torch.float32).to(op).eval()
    def hoor(s, a):
        x = s.p(rust(a), sampling_rate=16000, return_tensors="pt").to(s.op)
        with s.t.no_grad(): o = s.m.generate(**x)
        r = s.p.decode(o.sequences if hasattr(o, "sequences") else o, skip_special_tokens=True); return r[0] if isinstance(r, (list, tuple)) else r
class Stemmen:
    """Van wie is deze stem? -> {"stip": 0.93, "baba": 0.41, ...}"""
    def __init__(s, op):
        import torch; from transformers import AutoFeatureExtractor, WavLMForXVector
        p = model("microsoft/wavlm-base-plus-sv"); s.t, s.op = torch, op; s.f = AutoFeatureExtractor.from_pretrained(p); s.m = WavLMForXVector.from_pretrained(p).to(op).eval(); s.ank = {w: s.afdruk(lees(f"{HIER}/ankers/{d['gekozen']}.flac", 16000)) for w, d in WIE.items() if d["gekozen"]}
    def afdruk(s, a):
        with s.t.no_grad(): e = s.m(**s.f(np.asarray(a, np.float32), sampling_rate=16000, return_tensors="pt").to(s.op)).embeddings[0].cpu().numpy()
        return e / np.linalg.norm(e)
    def van(s, a): e = s.afdruk(a); return {w: round(float(e @ x), 2) for w, x in s.ank.items()}
def randen(w, id_, nr):
    """Wat er mis is aan het begin en het eind. nr = het hoeveelste stukje van zijn zin"""
    z = Zin(Z[id_]["tekst"]); voor, na = z.rust[nr]; top = np.abs(w).max(); d = np.array([np.sqrt(np.mean(x ** 2)) for x in np.array_split(w, max(1, len(w) // 240))]); d = 20 * np.log10(d / np.sort(d)[-max(1, len(d) // 10):].mean() + 1e-9); a, b = max(1, int((voor - .035) / .005)), max(1, int((na - .035) / .005))
    return [n for n, k in (("begint met een klik", np.abs(w[:48]).max() > .03 * top), ("houdt met een klik op", np.abs(w[-48:]).max() > .03 * top), ("er zit iets in de stilte ervoor", d[:a].max() > -40), ("er zit iets in de stilte erna", d[-b:].max() > -38)) if k]
if __name__ == "__main__":
    A = sys.argv[1:]; keus = "--keus" in A; A = [a for a in A if a != "--keus"]; import torch; op = "cuda" if torch.cuda.is_available() and not os.environ.get("PROCESSOR") else "cpu"; torch.set_num_threads(int(os.environ.get("DRADEN", "12"))); K = {}
    pad = lambda n, k="": f"{WERK}/uit/keus/{n[3:].replace(i, i + '.' + k, 1)}.flac" if k and n.startswith("nl/") else f"{SPEL}/stem/{n}.ogg"
    for i, k in [(i, k) for i in A or [i for i, z in Z.items() if z.get("stem", True)] for k in ("1234" if keus else [""])]:
        N = namen(i); nl = [n for n in N if n.startswith("nl/")]
        if not all(os.path.exists(pad(n, k)) for n in nl): print("MIST", i, k, flush=True); continue
        D = [lees(pad(n, k)) for n in nl]; K[i + (" " + k if k else "")] = dict(zeg=" ".join(Zin(Z[i]["tekst"]).nl), wie=wiens(Z[i]["wie"]), mis=[m for j, w in enumerate(D) for m in randen(w, i, j)] if not k else [], nl=np.concatenate([lees(pad(n, k), 16000) for n in nl]), samen=None if len(N) == len(nl) else np.concatenate([lees(pad(n, k), 16000) for n in N if os.path.exists(pad(n, k))]))
    for naam, Wie in (("qwen", Qwen), ("parakeet", Parakeet)):
        o = Wie(op)
        for q in K.values(): q[naam] = o.hoor(q["nl"]); q[naam + "_samen"] = "" if q["samen"] is None else o.hoor(q["samen"])
        del o; torch.cuda.empty_cache() if op == "cuda" else None
    s = Stemmen(op); tel = {"qwen": 0, "parakeet": 0}; n = 0
    for i, q in K.items():
        q["stem"] = s.van(q.pop("nl")); q.pop("samen"); q["fout"] = {o: min(mond.nl_fouten(q["zeg"], q[o]), 9) for o in tel}; n += len(norm(q["zeg"]).split())
        for o in tel: tel[o] += q["fout"][o]
        lijkt = max(q["stem"], key=q["stem"].get); q["mis"] += ["de stem lijkt meer op " + lijkt] if q["stem"][lijkt] - q["stem"][q["wie"]] > .1 else []
        q["mis"] += ["woorden"] if all(q["fout"].values()) else []; print(f"{'KIJK ' if q['mis'] else 'half ' if any(q['fout'].values()) else 'goed '}{i:26} {q['zeg']:44} | Q: {q['qwen']} | P: {q['parakeet']}" + (f" | samen Q: {q['qwen_samen']} | P: {q['parakeet_samen']}" if q["qwen_samen"] else "") + f" | {q['stem']} {q['mis'] or ''}", flush=True)
    if keus: sys.exit()
    json.dump(K, open(WERK + "/derde.json", "w"), ensure_ascii=False, indent=1); k = sum(not any(q["fout"].values()) for q in K.values())
    print(f"{len(K)} zinnen, {n} woorden. Anders verstaan: Qwen {tel['qwen']}, Parakeet {tel['parakeet']}; {k} zinnen door allebei helemaal goed, {sum(all(q['fout'].values()) for q in K.values())} door allebei anders; {sum(bool(q['mis']) for q in K.values())} met een opmerking")
