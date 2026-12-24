#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De Arabische stem: laat SILMA TTS (Apache-2.0, op je eigen computer) letters, stukjes, woorden en groeten zeggen, met een stem die op die van een dier uit het spel lijkt.
  <python met silma-tts> spreek.py <uitmap> <rondes> [klank...]          de klanken uit ../arabisch.json, met de stem van Stip: elk in vier zinnetjes, en een keer als laatste woord
  <python met silma-tts> spreek.py <uitmap> <rondes> --groet [wie-groet...]      de groeten, elk dier met zijn eigen stem
Geeft <uitmap>/<klank>/<vorm>-<ronde>.wav: ruwe pogingen. Welke goed is zeggen de oren (../oren.py en ../mond.py), en daarna naluisteraars die niet meekozen (../online/). Knip de beste uit, zet hem in bron/ en in keus.json,
en vorm.py maakt er het geluid van het spel van. Zie LEESMIJ.md. Klaarzetten: een venv met `pip install silma-tts`; het model (silma-ai/silma-tts) komt de eerste keer vanzelf binnen, 1,5 GB."""
import sys, os, io, json, contextlib; sys.dont_write_bytecode = True; HIER = os.path.dirname(os.path.abspath(__file__))
import numpy as np, soundfile as sf, torch, torchaudio
torchaudio.load = lambda p, *a, **k: (lambda w, sr: (torch.from_numpy(w.T), sr))(*sf.read(p, dtype="float32", always_2d=True))      # het inlezen van torchaudio zelf vraagt om iets dat hier niet is
AN, UN = "ً", "ٌ"
import re
staart = lambda ar: re.sub("ءْ$", "ء" + AN, re.sub("([لبدجطق])ْ$", r"\1" + UN, ar))      # baa'an, daaloen: dan hoor je hoe de letter eindigt. Het staartje gaat er later af (mond.py)
ZIN = ["اُكْتُبْ: {}. أَحْسَنْتَ!", "مَا هٰذَا؟ {}. نَعَمْ!", "أَلِفٌ، {}، تَاءٌ.", "هَيَّا نَقْرَأْ مَعًا: {}. أَحْسَنْتَ!"]
GROET = {"nabil": {"marhaban": "مَرْحَبَنْ", "aasif": "آسِفْ", "sjoekran": "شُكْرَنْ"}, "baba": {"marhaban": "مَرْحَبَنْ", "jaa_salaam": "يَا سَلَامْ"},
    "rana": {"anaa_hoenaa": "أَنَا هُنَا", "hajjaa": "هَيَّا", "jaa_baabaa": "يَا بَابَا", "laa": "لَا", "anaa_ranaa": "أَنَا رَنَا"}}      # met een n geschreven waar de ballon een n heeft: anders zegt het "marhabaa"

def main():
    A = sys.argv[1:]; uit, rondes = A[0], int(A[1]); groet = "--groet" in A; alleen = [a for a in A[2:] if a != "--groet"]
    from silma_tts.api import SilmaTTS
    M = SilmaTTS(); RT = open(HIER + "/voorbeeld/tekst.txt", encoding="utf-8").read().strip()
    def zeg(wie, tekst, zaad, vlot, pad):
        if os.path.exists(pad): return
        with contextlib.redirect_stdout(io.StringIO()): w, sr, _ = M.infer(ref_file=f"{HIER}/voorbeeld/{wie}.flac", ref_text=RT, gen_text=tekst, seed=zaad, speed=vlot)
        w = np.asarray(w, "float32")
        if np.isfinite(w).all(): os.makedirs(os.path.dirname(pad), exist_ok=True); sf.write(pad, w, sr)                      # een enkele keer komt er niets uit
    if groet: T = [(wie, f"{wie}-{g}", ar) for wie, G in GROET.items() for g, ar in G.items()]
    else: T = [("stip", k, v if isinstance(v, str) else v["zeg"]) for k, v in json.load(open(HIER + "/../arabisch.json", encoding="utf-8"))["los"].items()]
    for r in range(rondes):
        for wie, k, ar in T:
            if alleen and k not in alleen: continue
            if groet: [zeg(wie, z.format(ar), 300 + r * 5 + j, (.85, .95, .75)[r % 3], f"{uit}/{k}/{j}-{r}.wav") for j, z in enumerate(("{}!", "نَعَمْ. {}!", "{}."))]
            else: [zeg(wie, z.format(staart(ar)), 7 + r + 100 * j, (.8, .7, .9)[r % 3], f"{uit}/{k}/{j}-{r}.wav") for j, z in enumerate(ZIN)]
        print("ronde", r + 1, "van", rondes, flush=True)
if __name__ == "__main__": main()
