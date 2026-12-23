#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Bijten de proeven nog?   python3 stukmaken.py [-n 4] [-p h1] [deel van een naam ...]

Maakt steeds een kopie van het spel, maakt daarin een ding stuk, en draait de proeven. Zo hoort het: bij "niets" blijft alles groen, en al het andere is
GEMERKT, met daaronder door welke proef. Staat er NIET GEMERKT, dan kan die fout terugkomen zonder dat iemand het ziet: schrijf een proef. KAN NIET = de code
is veranderd: pas de regel aan. Herstelde je een fout in het spel, zet hem er dan bij: een stukje van wat er nu staat, en hoe het was.
-n = zoveel tegelijk, -p = alleen de proeven met dit in hun naam, en een deel van een naam = alleen die regels. Aan je eigen map verandert niets.
Alles duurt met -n 2 ongeveer een half uur, en op een computer met veel kernen met -n 6 een minuut of acht."""
import argparse, concurrent.futures, os, re, shutil, subprocess, sys, tempfile, time
from pathlib import Path

WORTEL = Path(__file__).resolve().parents[2]
REGIE, WERELD, PANEEL, VLAK = "kern/regie.gd", "schermen/wereld/wereld.gd", "ui/paneel.gd", "ui/tekenvlak.gd"
HOOFDSTUK, FILM, SLOT = "verhaal/hoofdstuk1.gd", "verhaal/film.gd", "schermen/kijkje/kijkje.gd"
WEG = None                      # de hele regel waar dit in staat gaat weg
LIJST = [                       # naam, bestand in spel/, wat er staat (precies een keer), en wat ervoor in de plaats komt
    ("niets", REGIE, "const HINT_S := 10.0", "const HINT_S := 10.0 "),
    # tikken en praten
    ("een tik ruimt de opmerkingen niet meer op", REGIE, "# het kind doet wat het verhaal vraagt", WEG),
    ("een opmerking over iets anders komt te laat", REGIE, "# het kind kijkt nu hiernaar", WEG),
    ("geen grens aan opmerkingen", REGIE, 'return _ertussen < 2 or _wacht["soort"] != ""', "return true"),
    ("Stip vraagt wat het kind al deed", REGIE, "_rij += 1\n\t_tussendoor.clear()", "_tussendoor.clear()"),
    ("Stip praat door de les heen", REGIE, "if les() or Time", "if Time"),
    ("de derde hint zegt niets", REGIE, "tussendoor([_vraag])", WEG),
    ("de plek luistert alleen naar de eerste vinger", WERELD,
        "if e.device == InputEvent.DEVICE_ID_EMULATION: return\n\tvar vinger: int = e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else -1",
        "if e is InputEventScreenTouch or e is InputEventScreenDrag: return\n\tvar vinger := -1"),
    ("een vinger op een speldje doet niets", PANEEL, "Rect2(_rij.position + k.position, k.size).grow(1.0).has_point(e.position)", "k.get_global_rect().grow(1.0).has_point(e.global_position)"),
    ("wat naar de tas vliegt landt ernaast", PANEEL, '_rij.get_theme_constant("separation")', "4.0"),
    ("een tik op het pijltje gaat meteen weg", PANEEL, "if _weg_s > 0.0 or Hoofd.rust:", "if true:"),
    ("een zeilbootje klimt de lucht in", "ui/bootje.gd", "_hop.is_running(): return", WEG),
    # twee letters door elkaar
    ("de sloep haalt Alif weg", HOOFDSTUK, "if baa == null or r.figuur != baa: return", "baa = r.figuur"),
    ("de letter met ogen vangt de tik op de paal", REGIE, 'if op_een_ding and _wacht["soort"] == "tik": return false', WEG),
    ("een ander stuitert mee", REGIE, "figuur == hij: figuur.doe", "figuur != null: figuur.doe"),
    ("Alif praat met de stem van een ander", REGIE, ' and id.get_slice("_", 1) == figuur.letter', ""),
    # zonder en met microfoon
    ("geen tijd om zelf te roepen", REGIE, "await pauze(ZELF_S)", WEG),
    ("geen tijd om zelf te lezen", REGIE, "await bord.wijs_rij(1.0)", WEG),
    ("een letter praat door het roepen heen", REGIE, ' and not _wacht["soort"] in ["roep", "zelf"]: naam_en_klank', ": naam_en_klank"),
    ("een stem blijft dicht als het oor luistert", "kern/geluid.gd", "if _gedempt: demp(false)", WEG),
    # de film
    ("de film legt daarna het beeld nog", FILM, "r.leg_anders = Callable()", WEG),
    ("na de film blijft de plek omlaag hangen", FILM, 't.tween_property(w, "position:y"', WEG),
    ("een tik kort de film in", FILM, "r.pauze(NACHT_S)", "r.tot(func() -> bool: return _tikken > 0, NACHT_S)"),
    ("de film komt niet terug", HOOFDSTUK, 'Staat.vlag("zag_film", false)', WEG),
    ("wie halverwege verdergaat ziet de film", HOOFDSTUK, 'if al == "" and not Staat', "if not Staat"),
    ("de meeuw blijft voorop liggen", HOOFDSTUK, 'r.voorop("meeuw", false)', WEG),
    # het bord en de poort
    ("het bord wordt niet klein bij het schrijven", REGIE, "_klein = ja", "_klein = false"),
    ("het bord blijft klein na het schrijven", REGIE, "# eerst weer groot", WEG),
    ("de eerste letter stapt niet uit het bord", REGIE, "bord.stap_uit(0)", WEG),
    ("open poort: Stip zegt Dicht", HOOFDSTUK, "r.grapjes.erase(d)", WEG),
    ("het bord is weg: Stip zegt nog even Dicht", HOOFDSTUK, "r.grapjes.erase(d)", "(func() -> void: await r.pauze(0.5); r.grapjes.erase(d)).call()"),
    ("op een tablet gaat de poort achter de balk open", HOOFDSTUK, "if r.wereld.ruim(): r.zoom", WEG),
    ("Hij hoorde je, ook als het oor alleen een stem hoorde", HOOFDSTUK, 'if hoe == "goed": await', 'if hoe != "hand": await'),
    # schrijven
    ("een leeg tekenvlak blijft stil", REGIE, 'if _wacht["soort"] == "schrijf": _schrijf_klok()', WEG),
    ("tegen de streek in loopt het licht toch mee", VLAK, "if gleuf and heen.dot", WEG),
    # draaien
    ("halve letter weg bij draaien", VLAK, "resized.connect(_herleg)", 'resized.connect(func() -> void: if _fase == "schrijft": _leg())'),
    ("na het draaien is het licht uit de gleuf", VLAK, "_peil[i] = float(_raak[i])", WEG),
    ("na het draaien is Stip haar plank kwijt", REGIE, "minf(_bord_plek(false).y + bord", "minf(bord.position.y + bord"),
    ("wat schoof toen de tablet draaide ligt daarna scheef", REGIE, "if op_plek(): _leg())", "pass)"),
    # weggaan en bewaren
    ("de terugknop van het toestel gaat meteen weg", "hoofd.gd", "regie.paneel.vraag_weg(regie.naar_de_deur)", WEG),
    ("geluidjes gaan door na het stoppen", REGIE, "Geluid.stop_geluidjes()", WEG),
    ("wie wegging hoort de rest van het verhaal nog", REGIE, "if not gestopt: Geluid.speel(naam, db)", "Geluid.speel(naam, db)"),
    ("weg terwijl Baa uit de tas springt geeft een fout", REGIE, "s.create_tween()", "create_tween()"),
    ("Baa wordt pas bewaard als zijn bootje er is", HOOFDSTUK, 'r.af("baa")', 'r.get_tree().create_timer(12.0).timeout.connect(r.af.bind("baa"))'),
    ("Alif wordt niet bewaard", HOOFDSTUK, 'r.af("alif")', WEG),
    ("weg terwijl het bootje vaart: geen verf in de tas", HOOFDSTUK, "Staat.pak(b.lading)", WEG),
    ("na herladen is het raampje weer dicht", "kern/staat.gd", 'gegevens["klaar"] = klaar.keys()', WEG),
    # het slotscherm
    ("het verhaal loopt door op het slotscherm", HOOFDSTUK, "r.stop()", WEG),
    ("Die komt later wordt niet gezegd", SLOT, 'if straks != "":', "if false:"),
    ("Die komt later wordt afgekapt", SLOT, "\t\twhile _praat:", WEG),
    ("slotscherm: een speldje doet niets", SLOT, '"speldje": _zeg_wie', WEG),
    ("slotscherm: Stip doet niets", SLOT, '"ballon": if not _praat', WEG),
    ("slotscherm: een oortje dat niets doet", SLOT, "_paneel.toon_oor(false)", WEG),
    ("weg van het slotscherm: Stip praat door", SLOT, "Geluid.zwijg()", WEG),
    ("weg van het slotscherm: het wijsje speelt door", SLOT, "Geluid.stop_geluidjes()", WEG),
    # stemmen door elkaar, en weggaan of draaien op een lastig moment
    ("traag toestel draait: de balk blijft scheef liggen", REGIE, "await get_tree().create_timer(1.0).timeout", "await pauze(0.6)"),
    ("een letter praat door het bord heen", REGIE, 'tot(func() -> bool: return _spreekt == "" and not _bord_praat)', 'tot(func() -> bool: return _spreekt == "")'),
    ("een letter kapt het woord af", REGIE, "func zeg_woord() -> void:\n\tawait tot(_vrij)", "func zeg_woord() -> void:"),
    ("een speldje meteen op het slotscherm: Stip zegt niets", SLOT, "\n\twhile _praat: if not await _wacht(0.1): return", ""),
    ("weg terwijl een letter zijn naam zegt: zijn klank komt er nog achteraan", SLOT, "is_queued_for_deletion() or ", ""),
    ("weg als de balk komt geeft fouten", REGIE, "paneel.create_tween().tween_method(schuif", "create_tween().tween_method(schuif"),
]


def maak_stuk(regel: tuple, proef: str) -> tuple[bool, str]:
    """Een regel uit de lijst: (is het zoals het hoort, wat er te melden is)."""
    naam, bestand, van, naar = regel
    begon = time.time()
    code = (WORTEL / "spel" / bestand).read_text()
    if code.count(van) != 1: return False, f"KAN NIET      {naam}: staat {code.count(van)} keer in {bestand}"
    code = code.replace(van, naar) if naar is not WEG else "".join(r for r in code.splitlines(True) if van not in r)
    (WORTEL / "tmp").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="stuk-", dir=WORTEL / "tmp") as kopie:
        for m in ["spel", "gereedschap", "docs"]: shutil.copytree(WORTEL / m, Path(kopie) / m)
        (Path(kopie) / "spel" / bestand).write_text(code)
        r = subprocess.run([f"{kopie}/gereedschap/spel/test.sh", proef], capture_output=True, text=True, env={"PROEF_TIJD": "240"} | os.environ)
    if "Parse Error" in r.stdout: return False, f"KAN NIET      {naam}: zo loopt de code niet"
    rood = r.returncode != 0
    door = sorted(set(re.findall(r"^FOUT:?\s+([\w.]+)", r.stdout, re.M)))
    wat = "GEMERKT" if rood else "GROEN" if naam == "niets" else "NIET GEMERKT"
    return rood == (naam != "niets"), f"{wat:13} {naam} ({time.time() - begon:.0f} s)" + "".join(f"\n              {d}" for d in door)


a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
a.add_argument("-n", type=int, default=2)
a.add_argument("-p", default="")
a.add_argument("naam", nargs="*")
k = a.parse_args()
uit = []
with concurrent.futures.ThreadPoolExecutor(k.n) as rij:
    for f in concurrent.futures.as_completed([rij.submit(maak_stuk, q, k.p) for q in LIJST if not k.naam or any(w in q[0] for w in k.naam)]):
        uit.append(f.result())
        print(uit[-1][1], flush=True)
mis = sum(not goed for goed, _ in uit)
print(f"----\n{len(uit)} regels, " + (f"{mis} niet zoals het hoort" if mis else "allemaal zoals het hoort"))
sys.exit(1 if mis else 0)
