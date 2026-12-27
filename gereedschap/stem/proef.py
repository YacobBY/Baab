#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Proef voor het gereedschap, zonder modellen en zonder grafische kaart:  python3 proef.py
Draait maak.py in een zandbak (een kopie van spel/stem en van deze map) met piepjes als pogingen, en kijkt of er niets sneuvelt: wat met de hand gekozen is blijft staan, alleen wat gevraagd is komt in het
spel, een zin in stukjes vervangt de hele zin, een slechte poging komt er niet in, en van het Arabisch blijft het af. Ook: tellen de luisteraars woorden goed, en valt elke zin met een gat goed uit elkaar?"""
import os, sys, json, glob, shutil, hashlib, subprocess, tempfile
HIER = os.path.dirname(os.path.abspath(__file__)); WORTEL = os.path.abspath(HIER + "/../.."); fout = []
def gelijk(is_, wens, wat): print(("goed  " if is_ == wens else "FOUT  ") + wat + ("" if is_ == wens else f"\n      is   {is_}\n      wens {wens}")); fout.append(wat) if is_ != wens else None
D = tempfile.mkdtemp(prefix="stemproef-"); os.makedirs(D + "/gereedschap"); os.makedirs(D + "/spel/verhaal"); shutil.copytree(HIER, D + "/gereedschap/stem", ignore=shutil.ignore_patterns("__pycache__")); shutil.copytree(WORTEL + "/spel/stem", D + "/spel/stem"); shutil.copy(WORTEL + "/spel/verhaal/zinnen.json", D + "/spel/verhaal/")
os.environ.update(STEM_WERK=D + "/werk", STEM_SPEL=D + "/spel"); sys.dont_write_bytecode = True; sys.path.insert(0, D + "/gereedschap/stem")
import maak, mond; from tekst import *; from stukken import *
R = {r["id"]: r for r in maak.regels()}; stil = open(os.devnull, "w")
def nep(id_, toon=300, **k):
    """Legt een poging klaar alsof de stem hem net maakte: een piepje, en alles wat er gemeten hoort te zijn."""
    r = R[id_]; Z = Zin(r["zeg"]); p = f"{maak.UIT}/{id_}"; os.makedirs(os.path.dirname(p), exist_ok=True)
    for j in [""] if Z.heel else [f"-{j + 1}" for j in range(len(Z.nl))]: subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", f"sine=f={toon}:d=0.8:r=48000", p + j + ".flac"], check=True)
    t = " ".join(Z.nl); json.dump(r | dict(p=3, ronde=0, fout=0, tiny=0, mis=[], ritmemis=[], ritme=0, gehoord=t, tiny_gehoord=t) | k, open(p + ".json", "w"))
def som(): return {p[len(D) + 11:]: hashlib.md5(open(p, "rb").read()).hexdigest() for p in glob.glob(D + "/spel/stem/*/*.ogg")}
def pak(*T):
    """Welke bestanden veranderen er als je dit inpakt?"""
    json.dump(list(T), open(maak.WERK + "/te_doen.json", "w")); a = som(); uit, sys.stdout = sys.stdout, stil
    try: maak.pak()
    finally: sys.stdout = uit
    b = som(); return sorted(k for k in a | b if a.get(k) != b.get(k))
def gemaakt(id_): return maak.lees_json(maak.GEMAAKT)[id_]
try:
    os.makedirs(maak.UIT)
    vraag = subprocess.run([sys.executable, D + "/gereedschap/stem/maak.py", "ar/naam_baa"], capture_output=True, text=True); gelijk([i for i in [*R, *maak.lees_json(maak.GEMAAKT)] if "/" in i] + [vraag.returncode, "arabisch/LEESMIJ.md" in vraag.stderr], [1, True], "van het Arabisch blijft maak.py af, en het zegt wie dat wel maakt")
    nep("nu_jij"); nep("stip")
    gelijk(pak(), [], "wat klaarligt maar niet gevraagd is komt niet in het spel")
    G = maak.lees_json(maak.GEMAAKT); G["nu_jij"]["met_de_hand"] = "proef"; maak.schrijf_gemaakt(G)
    gelijk(pak(R["nu_jij"]), [], "wat met de hand gekozen is blijft staan")
    gelijk(gemaakt("nu_jij")["met_de_hand"], "proef", "en dat het met de hand gekozen is ook")
    nep("nu_jij", ronde=1); gelijk(pak(R["nu_jij"] | dict(genoemd=True, ronde=1)), ["nl/nu_jij.ogg"], "noem je hem zelf, dan wel")
    nep("stip", ronde=2); subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", "sine=f=300:d=0.8:r=48000,volume=8", f"{maak.UIT}/stip.flac"], check=True); pak(R["stip"] | dict(genoemd=True, ronde=2)); gelijk(.5 < maak.piek(maak.NL + "/stip.ogg") <= maak.PIEK, True, "een te hoge piek zakt, en vervormt niet"); nep("stip")
    os.makedirs(maak.UIT + "/keus", exist_ok=True); nep("nu_jij", 500, ronde=1); [shutil.copy(f"{maak.UIT}/nu_jij.{x}", f"{maak.UIT}/keus/nu_jij.2.{x}") for x in ("flac", "json")]; nep("nu_jij", ronde=1); uit, sys.stdout = sys.stdout, stil; maak.kies("nu_jij", 2, "proef"); sys.stdout = uit
    gelijk(pak(R["nu_jij"] | dict(genoemd=True, ronde=1)), [], "kies je daarna een andere poging, dan gaat dezelfde lijst daar niet meer overheen")
    os.rename(maak.NL + "/dan_komt_alif-1.ogg", maak.NL + "/dan_komt_alif.ogg") if os.path.exists(maak.NL + "/dan_komt_alif-1.ogg") else None; os.path.exists(maak.NL + "/dan_komt_alif-2.ogg") and os.remove(maak.NL + "/dan_komt_alif-2.ogg")
    nep("dan_komt_alif"); gelijk(pak(R["dan_komt_alif"]), ["nl/dan_komt_alif-1.ogg", "nl/dan_komt_alif-2.ogg", "nl/dan_komt_alif.ogg"], "twee stukjes vervangen de hele zin")
    nep("hij_heet_baa", mis=["afgekapt"]); nep("stip", gehoord="Stap.", tiny_gehoord="Stap."); gelijk(pak(R["hij_heet_baa"], R["stip"]), [], "wat afgekapt is, of door allebei anders verstaan, komt er niet in")
    gelijk([r["ronde"] > 0 for r in maak.nodig(["nu_jij", "stip"])], [True, True], "nog een keer is met andere zaden")
    shutil.copy(maak.NL + "/stip.ogg", maak.NL + "/bestaat_niet.ogg"); shutil.copy(maak.NL + "/stip.ogg", maak.NL + "/bestaat_niet-1.ogg"); gelijk(pak(), ["nl/bestaat_niet-1.ogg", "nl/bestaat_niet.ogg"], "opnames van een zin die er niet meer is gaan weg")
    Z = json.load(open(D + "/spel/verhaal/zinnen.json"))["zinnen"]; gelijk([i for i, z in Z.items() if len(Zin(z["tekst"]).rust) != len(Zin(z["tekst"]).nl) or not Zin(z["tekst"]).nl], [], "elke zin heeft Nederlandse stukjes, met de rust die erbij hoort")
    keer = []; maak.WACHT = 0
    def vol(wat):
        keer.append(wat)
        if len(keer) < 3: raise RuntimeError("CUDA failed with error out of memory")
        return "klaar"
    uit, sys.stdout = sys.stdout, stil; klaar = maak.geduld(vol, "x"); sys.stdout = uit; gelijk([klaar, keer], ["klaar", ["x"] * 3], "zit de kaart vol, dan wacht hij, en doet hij dezelfde poging nog eens")
    gebouwd = lambda z: os.path.exists(f"{WORTEL}/spel/verhaal/hoofdstuk{z.get('vanaf', 1)}.gd")      # een nieuw dier mag nog op zijn stem wachten, zolang zijn hoofdstukje er niet is
    gelijk([w for w in sorted({z["wie"] for z in Z.values() if gebouwd(z)}) if not os.path.exists(f"{HIER}/ankers/{WIE[wiens(w)]['gekozen']}.flac")], [], "ieder die praat heeft een gekozen stem, met een voorbeeld in ankers/")
    gelijk([R["yara_onze_koffer"]["stem"], R["yara_onze_koffer"]["wie"]], [R["noera_bij_oma"]["stem"], "yara"], "Noera en Yara praten met dezelfde stem")
    gelijk([Zin("Dan komt {Alif}. Schrijf jij hem?").nl, Zin("{Baa} is thuis.").draag(0)], [["Dan komt", "Schrijf jij hem?"], "Baa... is thuis."], "een zin met een gat")
    gelijk([Zin("{Man anta|woord_man_anta}? Wie ben jij?").nl, [n for _, n in Zin("{Man anta|woord_man_anta}? Wie ben jij?").woorden()]], [["Wie ben jij?"], [-1, -1, 0, 0, 0]], "twee Arabische woorden in een gat zijn een geheel: daar hoeft het tussen niet stil te zijn")
    gelijk([mond.nl_fouten(a, b) for a, b in (("Bij Nabil.", "Bij Nabiel."), ("Bij Nabil.", "Bij kabel."), ("Je bent er, Baba.", "Je bent er, papa."), ("Hij heet Baa.", "Hij heet Raa."), ("Honderd borden. Eén staart.", "100 borden, 1 staart"), ("geeft de volgende", "Geef de volgende"), ("Het dak. Hm.", "Het dak"), ("Hij zegt alleen maar pfff.", "Hij zegt alleen maar"), ("Bij Yara's hand.", "Bij Jara's hand"), ("Mijn jojo's!", "Mijn yoyos"), ("Ik ben Noera.", "Ik ben Rana"), ("Sst. Kom maar binnen.", "Kom maar binnen"), ("Hé! Dat is míjn woord!", "Hé, dat is mijn woord"), ("Kukelekuuu! Het is dag!", "Kukeleku, het is dag"), ("Welteru…", "Welterusten"))], [0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1], "wat telt als verkeerd verstaan")
    gelijk([mond.plekken("Kijk, Daal en Baa."), len(mond.namen("Daal is een dorp."))], [[1, 3], 0], "Daal is alleen na een ander woord een naam")
finally: shutil.rmtree(D)
print(f"{len(fout)} fout"); sys.exit(bool(fout))
