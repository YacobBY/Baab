#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De Arabische stem: laat SILMA TTS (Apache-2.0, op je eigen computer) letters, stukjes, woorden en groeten zeggen, met een stem die op die van een dier uit het spel lijkt.
  <python met silma-tts> spreek.py <uitmap> <rondes> [klank...]          de klanken uit ../arabisch.json, met de stem van Stip: elke ronde in zeven zinnetjes
  <python met silma-tts> spreek.py <uitmap> <rondes> --groet [wie-groet...]      de groeten, elk dier met zijn eigen stem
Geeft <uitmap>/<klank>/<vorm>-<ronde>.wav: ruwe pogingen. Zegt een zinnetje de klank drie keer, dan zijn dat drie pogingen. Welke goed is zeggen de oren (../oren.py en ../mond.py), en daarna naluisteraars die niet meekozen (../online/).
Knip de beste uit, zet hem in bron/ en in keus.json, en vorm.py maakt er het geluid van het spel van. Zie LEESMIJ.md. Klaarzetten: een venv met `pip install silma-tts`; het model (silma-ai/silma-tts) komt de eerste keer vanzelf binnen, 1,5 GB.
Zo klinkt ze levend, zonder dat er daarna iets gerekt of rechtgetrokken hoeft te worden:
  * de letter is niet het laatste woord van een rustige zin: in een rijtje met komma's, bij een vraag of een uitroep zakt haar toon minder diep
  * een lange aa staat er met een tot vier letters (baa, baaa, baaaa): dan houdt ze hem zelf langer aan. Alleen zij leest dat; het kind ziet het nooit. Bij een ie of oe mag dat niet: dan zegt ze "djijiem"
  * een hamza aan het eind (baa') zegt ze met een staartje, om en om als een woord (baa'an) en als twee (baaa 'an): bij twee gaat de keel duidelijker dicht en is de klinker langer. Ook na l, d, b komt er een staartje (daaloen). Het gaat er later af
  * een moeilijke letter (thaa, dhaal, de dikke zaa) lukt vaker na "haadhaa" (dit is ...): daar is het laatste zinnetje voor
  * rustig, met tempo 0,7. Langzamer, of meer rekenstappen dan 16, helpt niet. En om en om naar drie voorbeelden van Stip: dat geeft meer verschil tussen de pogingen"""
import sys, os, io, json, contextlib; sys.dont_write_bytecode = True; HIER = os.path.dirname(os.path.abspath(__file__))
import numpy as np, soundfile as sf, torch, torchaudio
torchaudio.load = lambda p, *a, **k: (lambda w, sr: (torch.from_numpy(w.T), sr))(*sf.read(p, dtype="float32", always_2d=True))      # het inlezen van torchaudio zelf vraagt om iets dat hier niet is
import re
def schrijf(ar, r):
    """Hoe ze een klank te lezen krijgt, elke ronde anders: met staartje, en een lange aa met een tot vier letters. Aan het eind staat de n uitgeschreven: van het teken alleen (-un) maakt het programma daar niets."""
    twee, n = r % 2 and ar.endswith("اءْ"), r // 2 % 4; ar = re.sub("ءْ$", " أَنْ" if twee else "ءَنْ", re.sub("([لبدجطق])ْ$", r"\1ُنْ", ar)); ar = re.sub("\u064c$", "ُنْ", ar) + ("ا" * n if ar.endswith("آ") else "")
    return re.sub("َا(?![\u064b-\u0652])", "َا" + "ا" * n, ar)
ZIN = ["{}، {}، {}. نَعَمْ!", "{}، {}!", "{}؟ نَعَمْ!", "نَعَمْ! {}!", "{}!", "مَرْحَبًا! {}! أَحْسَنْتَ!", "هَذَا {}."]
GROET = {"nabil": {"marhaban": "مَرْحَبَنْ", "aasif": "آسِفْ", "sjoekran": "شُكْرَنْ"}, "baba": {"marhaban": "مَرْحَبَنْ", "jaa_salaam": "يَا سَلَامْ"},
    "rana": {"anaa_hoenaa": "أَنَا هُنَا", "hajjaa": "هَيَّا", "jaa_baabaa": "يَا بَابَا", "laa": "لَا", "anaa_ranaa": "أَنَا رَنَا"}}      # met een n geschreven waar de ballon een n heeft: anders zegt het "marhabaa"

def main():
    A = sys.argv[1:]; uit, rondes = A[0], int(A[1]); groet = "--groet" in A; alleen = [a for a in A[2:] if a != "--groet"]
    from silma_tts.api import SilmaTTS
    M = SilmaTTS(enable_normalizer=groet, force_tashkeel=groet); RT = open(HIER + "/voorbeeld/tekst.txt", encoding="utf-8").read().strip()
    def zeg(wie, tekst, zaad, vlot, pad):
        if os.path.exists(pad): return
        with contextlib.redirect_stdout(io.StringIO()): w, sr, _ = M.infer(ref_file=f"{HIER}/voorbeeld/{wie}.flac", ref_text=RT, gen_text=tekst, seed=zaad, speed=vlot, normalize_numbers=groet, force_tashkeel=groet)      # onze klanken hebben hun klinkertekens al: daar mag niets bij
        w = np.asarray(w, "float32")
        if np.isfinite(w).all(): os.makedirs(os.path.dirname(pad), exist_ok=True); sf.write(pad, w, sr)                      # een enkele keer komt er niets uit
    if groet: T = [(wie, f"{wie}-{g}", ar) for wie, G in GROET.items() for g, ar in G.items()]
    else: T = [("stip", k, v if isinstance(v, str) else v["zeg"]) for k, v in json.load(open(HIER + "/../arabisch.json", encoding="utf-8"))["los"].items()]
    for r in range(rondes):
        for wie, k, ar in T:
            if alleen and k not in alleen: continue
            if groet: [zeg(wie, z.format(ar), 300 + r * 5 + j, (.85, .95, .75)[r % 3], f"{uit}/{k}/{j}-{r}.wav") for j, z in enumerate(("{}!", "نَعَمْ. {}!", "{}."))]
            else: [zeg((wie, wie, "stip-9", "stip-10")[r % 4], z.replace("{}", schrijf(ar, r)), 4000 + r + 100 * j, .7, f"{uit}/{k}/{j}-{r}.wav") for j, z in enumerate(ZIN)]
        print("ronde", r + 1, "van", rondes, flush=True)
if __name__ == "__main__": main()
