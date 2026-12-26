#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De Arabische stem: laat SILMA TTS (Apache-2.0, op je eigen computer) letters, stukjes, woorden en groeten zeggen, met een stem die op die van een dier uit het spel lijkt.
  <python met silma-tts> spreek.py <uitmap> <rondes> [klank...]          de klanken uit ../arabisch.json, met de stem van Stip: elke ronde in zeven zinnetjes
  <python met silma-tts> spreek.py <uitmap> <rondes> --rustig [woord...]          woorden en lange stukjes rustig, zoals je een kind een woord voorzegt (rustig): elke ronde 4 of 8 zinnetjes. Zo zijn ze in het spel
  <python met silma-tts> spreek.py <uitmap> <rondes> --groet [wie-groet...]      de groeten, elk dier met zijn eigen stem
Geeft <uitmap>/<klank>/<vorm>-<ronde>.wav: ruwe pogingen. Zegt een zinnetje de klank drie keer, dan zijn dat drie pogingen. Welke goed is zeggen de oren (../oren.py en ../mond.py), en daarna naluisteraars die niet meekozen (../online/).
Knip de beste uit, zet hem in bron/ en in keus.json, en vorm.py maakt er het geluid van het spel van. Zie LEESMIJ.md. Klaarzetten: een venv met `pip install silma-tts`; het model (silma-ai/silma-tts) komt de eerste keer vanzelf binnen, 1,5 GB.
Zo klinkt ze levend, zonder dat er daarna iets gerekt of rechtgetrokken hoeft te worden:
  * de letter is niet het laatste woord van een rustige zin: in een rijtje met komma's, bij een vraag of een uitroep zakt haar toon minder diep
  * een woord, een lang stukje (baa) en de losse aa zijn wel het laatste wat ze zegt, na een uitroep of met een lange stilte erachter: dan laat ze het zelf uitsterven (WOORD). Er komt niets achter het woord vast te zitten, ook geen -oen, en er is een halve tel over.
    Knip het met uitklink.py. Ze zakt dan vaak te diep: laat het vaak zeggen
  * een lange aa staat er met een tot vier letters (baa, baaa, baaaa): dan houdt ze hem zelf langer aan. Alleen zij leest dat; het kind ziet het nooit. Bij een ie of oe mag dat niet: dan zegt ze "djijiem"
  * een hamza aan het eind (baa') zegt ze met een staartje, om en om als een woord (baa'an) en als twee (baaa 'an): bij twee gaat de keel duidelijker dicht en is de klinker langer. Ook na l, d, b komt er een staartje (daaloen). Het gaat er later af
  * een moeilijke letter (thaa, dhaal, de dikke zaa) lukt vaker na "haadhaa" (dit is ...): daar is het laatste zinnetje voor
  * rustig, met tempo 0,7. Langzamer, of meer rekenstappen dan 16, helpt niet. En om en om naar drie voorbeelden van Stip: dat geeft meer verschil tussen de pogingen"""
import sys, os, io, json, contextlib; sys.dont_write_bytecode = True; HIER = os.path.dirname(os.path.abspath(__file__))
import numpy as np, soundfile as sf, torch, torchaudio
torchaudio.load = lambda p, *a, **k: (lambda w, sr: (torch.from_numpy(w.T), sr))(*sf.read(p, dtype="float32", always_2d=True))      # het inlezen van torchaudio zelf vraagt om iets dat hier niet is
import re
def heel(k): return k.startswith("woord_") or k == "klank_alif" or bool(re.fullmatch("stuk_.*(aa|oeoe|ie)", k))      # dit moet zelf uitklinken
def schrijf(ar, r, los=False):
    """Hoe ze een klank te lezen krijgt, elke ronde anders: met staartje, en een lange aa met een tot vier letters. Aan het eind staat de n uitgeschreven: van het teken alleen (-un) maakt het programma daar niets.
    los: het klinkt zelf uit, dus zonder staartje, en de aa met een of twee letters."""
    if los: return re.sub("[\u0627\u0622]+(?![\u064b-\u0652])", lambda m: m[0] + "ا" * (r % 2), ar)
    twee, n = r % 2 and ar.endswith("اءْ"), r // 2 % 4; ar = re.sub("ءْ$", " أَنْ" if twee else "ءَنْ", re.sub("([لبدجطق])ْ$", r"\1ُنْ", ar)); ar = re.sub("\u064c$", "ُنْ", ar) + ("ا" * n if ar.endswith("آ") else "")
    return re.sub("َا(?![\u064b-\u0652])", "َا" + "ا" * n, ar)
ZIN = ["{}، {}، {}. نَعَمْ!", "{}، {}!", "{}؟ نَعَمْ!", "نَعَمْ! {}!", "{}!", "مَرْحَبًا! {}! أَحْسَنْتَ!", "هَذَا {}."]
KORTE = "\u064e\u064f\u0650"                                        # eindigt een woord hierop (anta), dan mag het niet het laatste zijn: het programma maakt er zelf een soekoen van, en zegt "ant"
WOORD = {"p": "{}! ... نَعَمْ!", "q": "{}. ... ... نَعَمْ.", "r": "{}! ... ... {}!", "c": "مَرْحَبًا! {}!", "g": "{}، {}!", "b": "نَعَمْ! {}!"}      # bij p, q en r telt het eerste, bij de andere het laatste
# Rustig: ze doet het tempo na van haar voorbeeld. Langzamer vragen helpt niet: dan worden alleen de pauzes langer. `rustig` en `rustig-2` zijn haar eigen langste woorden achter elkaar; daarmee duurt een lange aa vanzelf 0,3 tot 0,5 s. In `rustig-3` zit een t aan het eind en een oe: zonder dat voorbeeld wordt *toet* een *toed*
def rustig(ar):
    """Hoe ze een rustig woord te lezen krijgt, met hoeveel tellen: [(zinnetje, tellen)]. De laatste lange aa staat er met een of twee letters. Een woord zonder lange klinker (jad) krijgt minder tijd: anders wordt het *jaad*."""
    kort = not re.search("َا|آ|ُو|ِي", ar); aa = [m.end() for m in re.finditer("(َا|آ)(?![ً-ْ])", ar)]; d = 1. if kort else 1.6 + .12 * max(0, len(re.findall("[ء-ي]", ar)) - 3)
    return [(z.replace("{}", w), round((d + e) * keer, 2)) for w in [ar] + ([ar[:aa[-1]] + "ا" + ar[aa[-1]:]] if aa else []) for z, keer in (("{}.", 1), ("{}. {}.", 1.87)) for e in (0, .2 if kort else .3)]
def tellen(t, vlot): return max(1.3, .062 * len(t) / vlot) + .45  # zo lang mag ze over een zinnetje met een woord doen: zo lang als ze nodig heeft, en een halve tel om uit te sterven
GROET = {"nabil": {"marhaban": "مَرْحَبَنْ", "aasif": "آسِفْ", "sjoekran": "شُكْرَنْ", "sabaahoe_l_chajr": "صَبَاحُ الْخَيْرْ", "anaa_nabiel": "أَنَا نَبِيلْ"},
    "baba": {"marhaban": "مَرْحَبَنْ", "jaa_salaam": "يَا سَلَامْ", "man_hoewa": "مَنْ هُوَ", "toesbihoena_alaa_chajr": "تُصْبِحُونَ عَلَى خَيْرْ"},
    "rana": {"anaa_hoenaa": "أَنَا هُنَا", "hajjaa": "هَيَّا", "jaa_baabaa": "يَا بَابَا", "laa": "لَا", "anaa_ranaa": "أَنَا رَنَا", "nahnoe_hoenaa": "نَحْنُ هُنَا"},      # met een n geschreven waar de ballon een n heeft: anders zegt het "marhabaa"
    "zusjes": {"marhaban": "مَرْحَبَنْ", "hajjaa": "هَيَّا", "laa": "لَا", "sjoekran": "شُكْرَنْ", "jaa_baabaa": "يَا بَابَا", "anaa_noeraa": "أَنَا نُورَا", "anaa_jaaraa": "أَنَا يَارَا",
        "nahnoe_hoenaa": "نَحْنُ هُنَا", "man_hoewa": "مَنْ هُوَ", "hoewa_nabiel": "هُوَ نَبِيلْ", "wa_antoem_bichajr": "وَأَنْتُمْ بِخَيْرْ"},
    "tuinman": {"man_antoem": "مَنْ أَنْتُمْ", "ahlan_wasahlan": "أَهْلَنْ وَسَهْلَنْ"},
    "leeuw": {"salaam": "سَلَامْ", "man_anta": "مَنْ أَنْتَ", "man_anti": "مَنْ أَنْتِ", "sabaahoe_l_chajr": "صَبَاحُ الْخَيْرْ", "anaa_asad": "أَنَا أَسَدْ"}, "haan": {"jaa_naas": "يَا نَاسْ", "tamr": "تَمْرْ", "wasamak": "وَسَمَكْ", "anaa_diek": "أَنَا دِيكْ"}}
# De zinnetjes voor een groet, en voor een vraag. Is de groet het laatste woord en eindigt hij op een korte klinker (man hoewa), dan maakt het programma daar een soekoen van ("man hoew"): daarom staat er vaak nog iets achter
OM_GROET = ("{}!", "نَعَمْ. {}!", "{}.", "{}؟ نَعَمْ!", "{}، {}!"); OM_VRAAG = ("{}؟", "{}؟ {}؟", "نَعَمْ! {}!", "{}؟ نَعَمْ!"); VRAAG = {"man_hoewa", "man_antoem", "man_anta", "man_anti"}
# Een voorbeeld van hoogstens acht tellen: langer knipt het programma zelf af, en dan klopt de tekst niet meer. Met -8 en -11 enzovoort: het zaad waarmee het voorbeeld gemaakt is. Zonder ahsanta, het laatste woord: dat zeggen de lage stemmen als achsanta
VOORBEELD = {"zusjes": ("zusjes-8", "zusjes-13"), "tuinman": ("tuinman-18", "tuinman-11"), "leeuw": ("leeuw-22", "leeuw-29"), "haan": ("haan-8", "haan-9")}; HEEL = {"zusjes-8"}

def main():
    A = sys.argv[1:]; uit, rondes = A[0], int(A[1]); groet, traag = "--groet" in A, "--rustig" in A; alleen = [a for a in A[2:] if not a.startswith("--")]
    from silma_tts.api import SilmaTTS; from silma_tts.infer.utils_infer import preprocess_ref_audio_text
    M = SilmaTTS(enable_normalizer=groet, force_tashkeel=groet); lees = lambda n: open(f"{HIER}/voorbeeld/{n}.txt", encoding="utf-8").read().strip(); RT, KORTER = lees("tekst"), lees("tekst-korter")
    def zeg(wie, tekst, zaad, vlot, pad, duur=None):
        if os.path.exists(pad): return
        rt = lees("tekst-" + wie) if wie.startswith("rustig") else KORTER if "-" in wie and not wie.startswith("stip") and wie not in HEEL else RT
        if duur:                                                  # de duur telt het voorbeeld mee, zoals het programma het zelf bijknipt
            with contextlib.redirect_stdout(io.StringIO()): duur += sf.info(preprocess_ref_audio_text(f"{HIER}/voorbeeld/{wie}.flac", rt)[0]).duration
        with contextlib.redirect_stdout(io.StringIO()): w, sr, _ = M.infer(ref_file=f"{HIER}/voorbeeld/{wie}.flac", ref_text=rt, gen_text=tekst, seed=zaad, speed=vlot, fix_duration=duur, normalize_numbers=groet, force_tashkeel=groet)      # onze klanken hebben hun klinkertekens al: daar mag niets bij
        w = np.asarray(w, "float32")
        if np.isfinite(w).all(): os.makedirs(os.path.dirname(pad), exist_ok=True); sf.write(pad, w, sr)                      # een enkele keer komt er niets uit
    if groet: T = [(wie, f"{wie}-{g}", ar) for wie, G in GROET.items() for g, ar in G.items()]
    else: T = [("stip", k, v if isinstance(v, str) else v["zeg"]) for k, v in json.load(open(HIER + "/../arabisch.json", encoding="utf-8"))["los"].items()]
    for r in range(rondes):
        for wie, k, ar in T:
            if alleen and k not in alleen: continue
            if groet: V = VOORBEELD.get(wie, (wie,)); [zeg(V[r % len(V)], z.replace("{}", ar), 300 + r * 5 + j, (.85, .95, .75)[r % 3], f"{uit}/{k}/{j}-{r}.wav") for j, z in enumerate(OM_VRAAG if k.split("-", 1)[1] in VRAAG else OM_GROET)]
            elif traag: [zeg("rustig-3" if ar.endswith("تْ") else ("rustig", "rustig-2")[r % 2], z, 40000 + r, 1., f"{uit}/{k}/e{i}-{r}.wav", d) for i, (z, d) in enumerate(rustig(ar))]
            elif heel(k): [zeg(wie, q, 9000 + r + 100 * j, 1., f"{uit}/{k}/{f}-{r}.wav", tellen(q, (.7, .75, .65, .8)[r % 4])) for j, (f, z) in enumerate(WOORD.items()) if f in "pqr" or ar[-1] not in KORTE for q in [z.replace("{}", schrijf(ar, r, True))]]
            else: [zeg((wie, wie, "stip-9", "stip-10")[r % 4], z.replace("{}", schrijf(ar, r)), 4000 + r + 100 * j, .7, f"{uit}/{k}/{j}-{r}.wav") for j, z in enumerate(ZIN)]
        print("ronde", r + 1, "van", rondes, flush=True)
if __name__ == "__main__": main()
