#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Bijten de proeven nog?   python3 stukmaken.py [-n 4] [-p h1] [-d 2/6] [deel van een naam ...]

Maakt steeds een kopie van het spel, maakt daarin een ding stuk, en draait de proeven. Zo hoort het: bij "niets" blijft alles groen, en al het andere is
GEMERKT, met daaronder door welke proef. Staat er NIET GEMERKT, dan kan die fout terugkomen zonder dat iemand het ziet: schrijf een proef. KAN NIET = de code
is veranderd: pas de regel aan. Herstelde je een fout in het spel, zet hem er dan bij: een stukje van wat er nu staat, en hoe het was.
-n = zoveel tegelijk, -p = alleen de proeven met dit in hun naam, -d = alleen het tweede van zes delen, en een deel van een naam = alleen die regels. Aan je eigen map verandert niets.
Eerst draaien de proeven die bij dat bestand horen (EERST). Merken die niets, dan alle andere ook. Alles duurt op een computer met zestien kernen en -n 6 ruim een uur."""
import argparse, concurrent.futures, os, re, shutil, subprocess, sys, tempfile, time
from pathlib import Path

WORTEL = Path(__file__).resolve().parents[2]
REIS, WACHTEN, HAVEN = "kern/regie/reis.gd", "kern/regie/wachten.gd", "kern/regie/haven.gd"
REGIE, WERELD, PANEEL, VLAK = "kern/regie.gd", "schermen/wereld/wereld.gd", "ui/paneel.gd", "ui/tekenvlak.gd"
BORDWERK, SCHRIJVER, GELUID = "kern/regie/bordwerk.gd", "kern/schrijver.gd", "kern/geluid.gd"
DAK = "verhaal/hoofdstuk4.gd"
HOOFDSTUK, FILM, SLOT = "verhaal/hoofdstuk1.gd", "verhaal/film.gd", "schermen/kijkje/kijkje.gd"
ROEPEN, PRATEN = "kern/regie/roepen.gd", "kern/regie/praten.gd"
PLEIN = "verhaal/hoofdstuk2.gd"
NACHT = "verhaal/hoofdstuk5.gd"
VUUR = "verhaal/hoofdstuk3.gd"
BORDJE = "ui/opschrift.gd"
HOOFD = "hoofd.gd"
WEG = None                      # de hele regel waar dit in staat gaat weg
EERST = {                       # bestand -> stukjes van namen van proeven, een per regel: die merken het bijna altijd
    REGIE: "h1_\nroepen\npraten", WERELD: "reis\nh1_\nplein\nh3_e", PANEEL: "tas\nh1_\nreis", VLAK: "schrijf\nbordwerk\nh1_", SCHRIJVER: "schrijf\nschrijver", BORDWERK: "bord\nschrijf\ntoeter\nh4_\nh5_",
    REIS: "reis\nh1_ander", WACHTEN: "reis", HAVEN: "reis", "kern/regie/slot.gd": "slot", "kern/staat.gd": "staat\ntitel\nreis_bewaren\noude", "hoofd.gd": "h1_\nhoofd\nvooruit", "kern/geluid.gd": "geluid\nh1_",
    "ui/tekenbord.gd": "bord", "ui/bord.gd": "bord\nschrift\nh1_", "ui/letterfiguur.gd": "kade\nroepen\nbeeld", "ui/toeter.gd": "toeter", "kern/brug.gd": "brug", "kern/straks.gd": "straks",
    "ui/opschrift.gd": "kade\nschrift\nroepen", "plekken/dak/dak.json": "dak\nh5_",
    "ui/bootje.gd": "kade\nh1_", "ui/eigenbord.gd": "toeter\nbord\nh5_", ROEPEN: "roepen", PRATEN: "praten", HOOFDSTUK: "h1_", FILM: "h1_", SLOT: "h1_slot", PLEIN: "h2_", VUUR: "h3_", DAK: "h4_", NACHT: "h5_"}
LIJST = [                       # naam, bestand in spel/, wat er staat (precies een keer), en wat ervoor in de plaats komt
    ("niets", REGIE, "const HINT_S := 10.0", "const HINT_S := 10.0 "),
    # tikken en praten
    ("een tik ruimt de opmerkingen niet meer op", WACHTEN, "# het kind doet wat het verhaal vraagt", WEG),
    ("een opmerking over iets anders komt te laat", REGIE, "# het kind kijkt nu hiernaar", WEG),
    ("geen grens aan opmerkingen", REGIE, 'return _ertussen < 2 or _wacht["soort"] != ""', "return true"),
    ("Stip vraagt wat het kind al deed", WACHTEN, "\t\tr._rij += 1\n", ""),
    ("Stip praat door de les heen", REGIE, "if les() or Time", "if Time"),
    ("de derde hint zegt niets", REGIE, "tussendoor([_vraag if _vraag", WEG),
    ("na de laatste hint wordt Stip stil", REGIE, 'if _vraag != "" or not _hints.is_empty(): tussendoor([_vraag if _vraag != "" else _hints.back()])', 'if _vraag != "": tussendoor([_vraag])'),
    ("er flitst een pijl op als je ergens binnenkomt", WACHTEN, 'r.wereld.wijk(alles.any(func(t: Taak) -> bool: return t.plek == r.reis.plek and "vanzelf" in t.hoe and not t.is_los))', "r.wereld.wijk(false)"),
    ("de pijl hangt over je gezicht als je binnenkomt", WERELD, " or _loopt_eronder(id)", ""),
    ("de letter boven het tekenvlak springt uit beeld", ROEPEN, "f.vrij_boven = maxf(0.0, hier.y", WEG),
    ("de vraag bij het tweede bootje verdwijnt", ROEPEN, "# Stip vroeg net om dit bootje: dat blijft staan", WEG),
    ("het glas thee van Alif valt over de rand", "ui/tekenbord.gd", ".max(Vector2(-INF, RAND_THEE))", ""),
    ("de plek luistert alleen naar de eerste vinger", WERELD,
        "if e.device == InputEvent.DEVICE_ID_EMULATION: return\n\tvar vinger: int = e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else -1",
        "if e is InputEventScreenTouch or e is InputEventScreenDrag: return\n\tvar vinger := -1"),
    ("een vinger op een speldje doet niets", PANEEL, "Rect2(_rij.position + k.position, k.size).grow(1.0).has_point(e.position)", "k.get_global_rect().grow(1.0).has_point(e.global_position)"),
    ("wat naar de tas vliegt landt ernaast", PANEEL, "Staat.tas.size() + maxi(0, _onderweg - 1)", "Staat.tas.size() + 1"),
    ("het zesde ding valt buiten de balk", PANEEL, "var twee := spullen > 0 and _krap < KRAP", "var twee := false"),
    ("de plek schuift niet mee met een rij erbij", PANEEL, "andere_hoogte.emit()", WEG),
    ("een tik op het pijltje gaat meteen weg", PANEEL, "if _weg_s > 0.0 or Hoofd.rust:", "if true:"),
    ("een zeilbootje klimt de lucht in", "ui/bootje.gd", "_hop.is_running(): return", WEG),
    # twee letters door elkaar
    ("de sloep haalt Alif weg", HOOFDSTUK, "if baa == null or r.figuur != baa: return", "baa = r.figuur"),
    ("de letter met ogen vangt de tik op de paal", REGIE, 'if op_een_ding and _wacht["soort"] == "tik": return false', WEG),
    ("een ander stuitert mee", REGIE, "figuur == hij: hij.doe", "figuur != null: figuur.doe"),
    ("een letter die al weg is geeft een motorfout", REGIE, "if not is_instance_valid(hij): return null", WEG),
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
    ("een halve Baa in de lucht is meteen Raa", VLAK, "const NEEM_NA := 5.0", "const NEEM_NA := 0.0"),
    ("de losse vorm telt niet in een bord", VLAK, 'if Schrijver.vorm(teken) != "los": ook =', WEG),
    ("wie al begint moet op het bord wachten", VLAK, 'vinger: int) -> void:\n\tif _fase == "schuift": _ligt_goed()', "vinger: int) -> void:"),
    ("een lange arm is te veel", SCHRIJVER, "if not ARM.has(v) or k.size.x <= ARM[v] * k.size.y: return romp_", "return romp_"),
    ("een stip bij het a-streepje haalt het bord weg", VLAK, "\tif _streep: return\n\tif hulp", "\tif hulp"),
    ("een streepje onder de letter is ook goed", SCHRIJVER, '"onder" if k.get_center().y', '"goed" if k.get_center().y'),
    # een heel bord, de deur, de lucht, de toeter en het eigen bord
    ("het vak dat aan de beurt is licht niet op", BORDWERK, "r.bord.licht_vak(i)\n\tv.vraag_letter", "v.vraag_letter"),
    ("wie halverwege verdergaat begint vooraan", BORDWERK, "for i in range(al, standen.size()):", "for i in standen.size():"),
    ("het bord zegt naa niet", BORDWERK, "if _al_lang(i, streepje): await zeg_stuk(_hokje(i))\n\telse: ", ""),
    ("het vak zegt niet wie er hoort", BORDWERK, "if _help_nr % 2 == 1: wie_ben_ik.call()", "if _help_nr % 2 == 1: pass"),
    ("het tandje van de deur moet elke keer opnieuw", BORDWERK, 'v.vraag_letter(i, "gleuf", keer > 0)', 'v.vraag_letter(i, "gleuf")'),
    ("bij de deur zie je waar het lichtje hoort", BORDWERK, "v.gaatje = false", WEG),
    ("na twee keer Noen komt Baa niet kijken", BORDWERK, "if keer == 2: komt_kijken(wie)", WEG),
    ("na drie keer Noen gloeit er niets", BORDWERK, "v.wenk = keer >= 3", WEG),
    ("in de lucht telt alleen wat Stip vroeg", BORDWERK, "v.ook = _ook_goed(letters)", WEG),
    ("de lucht legt daarna het beeld nog", BORDWERK, "if is_instance_valid(r) and r.leg_anders == _leg_lucht: r.leg_anders = Callable()", "pass"),
    ("de lucht vraagt iets aan een verhaal dat al is opgeruimd", BORDWERK, "if is_instance_valid(r) and r.leg_anders", "if r.leg_anders"),
    ("het tekenvlak ligt over de letter op de toeter", BORDWERK, " if not r.roep.in_de_lucht() else r.roep.lucht_vak().position.y - 4.0", ""),
    ("wie niets doet met de toeter zit vast", BORDWERK, "if _niets_s > UITGESPEELD_S: _speelt = false", WEG),
    ("het verhaal ruimt op, en de toeter staat er nog zonder zijn leitje", REGIE, "# zonder zijn leitje kan de toeter niet", WEG),
    ("een bootje om op te tikken staat niet onder knoppen", REGIE, 'if op_plek() and _wacht["soort"] == "tik": for b in bootjes', WEG),
    ("in de lucht wacht er een bord op Alif", BORDWERK, "v.andere.connect(_andere)", "v.andere.connect(r._andere)"),
    ("een andere letter op een heel bord geeft een fout", BORDWERK, "\t\tawait r._andere(soort, letter) ", "\t\treturn r._andere(soort, letter) "),
    ("een speldje helpt niet bij het schrijven", BORDWERK, "if r.vlak.gaatje: r.vlak.licht_op()", "if r.vlak.gaatje: pass"),
    ("het kleine bord fluistert niet", BORDWERK, "if ja: r.bord.getikt.connect(_op_het_kleine_bord)", "if ja: pass"),
    ("er is pas plaats voor Alif, en de toeter zegt het al lang", BORDWERK, ' and b.letter_stand(1) == "goud"', ""),
    ("vrij spelen houdt het verhaal bezig", BORDWERK, 'if not wacht_er_iets: r._zet_wacht("")', WEG),
    ("het eigen bord wordt niet bewaard", BORDWERK, "if eigen != null: EigenBord.bewaar", WEG),
    ("op het eigen bord staan de letters van het lettertype", BORDWERK, "if eigen != null: _zet(r.bord, eigen, standen)", WEG),
    ("wie de rode pot kiest krijgt een andere kleur", "ui/eigenbord.gd", "clampi(nr - 1, 0,", "clampi(nr, 0,"),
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
    ("wie weggaat terwijl het bord voorleest laat het spel omvallen", REGIE, ' and not gestopt: await _schrijf_de_eerste', ": await _schrijf_de_eerste"),
    ("wie weggaat vraagt nog iets aan een plek die er niet meer is", REGIE, "while not gestopt and not klaar.call():\n", "while not klaar.call():\n"),
    ("wie uit de film weggaat laat het spel omvallen", FILM, "# het kind ging weg: dan is de zwerm er", WEG),
    # van plek naar plek
    ("een tik op een open deur rammelt alleen", WERELD, "_niet_de_deur.bind(u)", WEG),
    ("een tik raakt ook wat doorzichtig is", WERELD, "i.load_webp_from_buffer(b.slice(56)) == OK: return i", "i.load_webp_from_buffer(b.slice(56)) == OK: return Image.create(i.get_width(), i.get_height(), false, Image.FORMAT_RGB8)"),
    ("bij een dichte deur hangt een pijl", WERELD, "const DICHTE_PIJL := 0.0", "const DICHTE_PIJL := 0.5"),
    ("Stip zwijgt bij een dichte deur", REIS, "if not r.les(): r.tussendoor(zinnen)", WEG),
    ("wie in de deur staat te wachten komt er niet door", WACHTEN, "\t\t_wens = uitgang\n", "\t\tpass\n"),
    ("het kind wordt veel later toch nog meegenomen", WACHTEN, "_wens_s <= 0.0 or ", ""),
    ("het kind gaat door de deur terwijl het al ergens anders is", WACHTEN, "or not r.wereld.in_de_deur(l.voet()) ", ""),
    ("een losse taak loopt door op de volgende plek", WACHTEN, "\tbreekt = true\n", ""),
    ("een losse taak begint niet opnieuw", WACHTEN, "\t_los = null\n\tbreekt = false", "\tbreekt = false"),
    ("op de volgende plek staat nog wat er over de vorige gezegd werd", REIS, 'if van != "": _word_stil()', WEG),
    ("de hint zegt niet op welke plek", WACHTEN, "else [waar] + rest", "else rest"),
    ("Stip wijst de uitgang niet aan", WACHTEN, 'return "uitgang:" + u if u != "" else ""', 'return ""'),
    ("wie lang nadenkt bij een tekenvlak wordt weggestuurd", WACHTEN, ' or r.vlak._fase == "schrijft"', ""),
    ("een blad voor een groot mens telt als vastzitten", WACHTEN, " or Hoofd.nu.blad() != null: return true", ": return true"),
    ("een klaar stuk begint nog eens", WACHTEN, 'return t.naam != "" and r.is_af(t.naam) or ', "return "),
    ("de volgorde telt niet", WACHTEN, "if is_af(t) or not t.eerst.all(", "if is_af(t) or false and not t.eerst.all("),
    ("wie er waar staat wordt vergeten", REIS, "\tdieren[id] = d\n", ""),
    ("een open deur is straks weer dicht", REIS, "\tbeelden[\"%s/%s\" % q] = [naam, lus]\n", ""),
    ("een beeld van voor het begin telt niet", REGIE, "if not gestopt: reis.beeld(", "if op_plek(): reis.beeld("),
    ("wat weg was staat er straks weer", REIS, 'elif not ja: beelden["%s/%s" % q] = [""]', "elif not ja: pass"),
    ("een bootje vaart straks weer op zee", HAVEN, 'binnen[_sleutel(letter)] = {"nr": nr, "lading": b.lading}', "pass"),
    ("wie midden in een stuk wegging is kwijt wat hij gaf", REIS, 'for soort: String in ["tas", "thuis"]: if g.has(soort)', 'for soort: String in []: if g.has(soort)'),
    ("wat het kind zelf vond is straks weg", REIS, "# het hoorde niet bij een taak", WEG),
    ("wie terugkomt begint op de eerste plek", REIS, "was if plekken.has(was) else naar", "naar"),
    ("wie een ander hoofdstukje speelt raakt zijn plek kwijt", "kern/staat.gd", 'if was > 0: gegevens["bewaard"][str(was)] = g', WEG),
    ("nog eens spelen begint met de tas van nu", REIS, "if r.van_voren(): return Staat.begin_van(r.nummer)", "if r.van_voren(): return"),
    ("het verhaal brengt het kind niet zelf", WACHTEN, "vanzelf_heen = true", WEG),
    ("het verhaal brengt het kind, en vraagt toch een tik", WACHTEN, "hoofd.vanzelf_heen if elders else ", "not elders and "),
    ("de deur gaat altijd naar het nieuwste hoofdstukje", "kern/staat.gd", 'return g if g > 0 else int(gegevens["hoofdstuk"])', 'return int(gegevens["hoofdstuk"])'),
    ("aan het eind staan de letters voor de dieren", "kern/regie/slot.gd", "clampf(_kop - laag - 6.0,", "clampf(_onder * 0.68,"),
    ("na inzoomen staan de letters aan het eind veel te hoog", "kern/regie/slot.gd", "# nog van dichtbij: straks staat iedereen ergens anders", WEG),
    ("aan het eind staan jij en Stip op een tablet achter de knoppen", "kern/regie/slot.gd", "r.wereld.zet_vrij(_onder, _onder - clampf", WEG),
    ("wie naar een dier onderweg is als het kind weggaat geeft een fout", REGIE, "# wie nog naar een dier onderweg is", WEG),
    ("verder gaat naar de deur", "kern/regie/slot.gd", "elif Hoofd.is_er(r.nummer + 1): Hoofd.nu.speel(r.nummer + 1)", WEG),
    ("na herladen is het raampje weer dicht", "kern/staat.gd", 'gegevens["klaar"] = klaar.keys()', WEG),
    ("na een uitstapje zitten in hoofdstukje 1 alle letters al op de tas", REIS, ', "s": r._gespeeld, "tas": Staat.tas, "thuis": Staat.gegevens["thuis"]}', ', "s": r._gespeeld}'),
    ("een oud bestand weet na een uitstapje niet meer wat er in de tas zat", "kern/staat.gd", 'if not g.has(soort): g[soort] = gegevens[soort].duplicate()', "pass"),
    ("de pet ligt weer op de kruk, en zit ook in de tas", HOOFDSTUK, 'r.geen_grapje("kruk")', WEG),
    ("de pet die het kind vond is na een uitstapje weg", HOOFDSTUK, "r.reis._onthoud_tas()", WEG),
    ("een raar bestand laat het spel omvallen", "kern/staat.gd", "\t\tal.erase(k)\n", "\t\tpass\n"),
    # hoofdstukje 4: het dak
    ("dak: Rana komt niet meer achter haar laken vandaan", DAK, "\tawait _tevoorschijn()\n\t_in_de_lucht = false", "\t_in_de_lucht = false"),
    ("dak: van het spelen met de toeter naar het bordje, en de toeter blijft hangen", DAK, "t.klaar.emit()", WEG),
    ("dak: op de toeter spelen mag nooit", DAK, 'r.grapjes["toeter"] = _op_de_toeter', WEG),
    ("dak: de toeter komt midden in een gesprek", DAK, "if r.wachten.wacht_nu: r.toeter_vrij()", "if true: r.toeter_vrij()"),
    ("dak: het bootje waar het kind op tikte komt niet het eerst", DAK, "over.push_front(eerst)", "over.append(eerst)"),
    ("dak: wat het kind op het bord schreef is straks weg", DAK, 'r.af("hutbord_%d" % i),', "pass,"),
    ("dak: het bord van de hut blijft leeg", DAK, 'if r.is_af("hutbord"): r.opschrift', WEG),
    ("dak: Baba is weg als het kind terugkomt bij de thee", DAK, 'await r.loopt("baba", "baba")', 'r.weg("baba")'),
    ("dak: het wordt geen nacht", DAK, 'r.wereld.zet_licht("avond")', WEG),
    ("dak: de nacht klinkt als de middag", DAK, 'Geluid.sfeer("nacht")', WEG),
    ("dak: bij het lezen zit het konijn achter het bord", DAK, "\t_ga_staan(ONDER_HET_BORD)\n\tvar al", "\tvar al"),
    ("dak: niemand kijkt naar de slurf van Nabil", DAK, ', ["speler", "maatje", "rana"], true)      # hij komt', ', ["speler", "maatje", "rana"])      # hij komt'),
    ("dak: de glazen zijn al vol voor Baba schenkt", DAK, "var vol: Array[float] = [0.0, 0.0]", "var vol: Array[float] = [1.0, 1.0]"),
    ("dak: Baba schenkt met zijn ogen dicht", DAK, '\tr.houding("baba", "kijk")\n\n', "\n"),
    ("dak: niemand gaat om het theeblad staan", DAK, "await _ga_staan(OM_HET_BLAD)", "pass"),
    ("dak: Baba heeft het laatste woord", DAK, "r._tussendoor.clear()", WEG),
    ("dak: wie rondliep staat aan het eind ergens anders", DAK, "\t_ga_staan(AAN_DE_RAND) ", "\tpass"),
    ("dak: het bordje van de hut leest niet voor", DAK, 'await r.lees_bord("ranaa")', "pass"),
    ("dak: Rana duikt niet nog eens", DAK, '"kussens": _nog_een_duik,', ""),
    ("een leeg leitje, en niemand zegt wat het is", BORDWERK, 'r.tussendoor(["de_toeter_zegt"])', "pass"),
    ("wat er nog niet is kan al aangetikt worden", WERELD, '.get("naam", "") != "niets"', '.get("naam", "") != "?"'),
    # het slotscherm
    ("het verhaal loopt door op het slotscherm", HOOFDSTUK, "r.stop()", WEG),
    ("Die komt later wordt niet gezegd", SLOT, 'if straks != "":', "if false:"),
    ("Die komt later wordt afgekapt", SLOT, "\t\twhile _praat:", WEG),
    ("slotscherm: een speldje doet niets", SLOT, '"speldje": _zeg_wie', WEG),
    ("slotscherm: Stip doet niets", SLOT, '"ballon": if not _praat', WEG),
    ("slotscherm: een oortje dat niets doet", SLOT, "_paneel.toon_oor(false)", WEG),
    ("weg van het slotscherm: Stip praat door", SLOT, "Geluid.zwijg()", WEG),
    ("weg van het slotscherm: het wijsje speelt door", SLOT, "Geluid.stop_geluidjes()", WEG),
    # hoofdstukje 2: het plein
    ("plein: de pet komt terug op de kruk", PLEIN, 'r.geen_grapje("kruk")', WEG),
    ("plein: wie al wegliep pakt de pet alsnog", PLEIN, ' or r.reis.plek != "kade" or _pakt_pet', " or _pakt_pet"),
    ("plein: het bord van de deur leest naab als er baab staat", PLEIN, '_lees_bord("baab" if r.is_af("puntje") else "naab")', '_lees_bord("naab")'),
    ("plein: een bord leest door als het verhaal verdergaat", PLEIN, ' and r.wachten.wacht_nu and r.wachten._raak == null and r.wachten._door == ""', ""),
    ("plein: het bord boven de deur blijft slagtand", PLEIN, '\tr.opschrift("deur", "baab", "alles")\n\t_dichtbij', "\t_dichtbij"),
    ("plein: het goede lichtje is niet bewaard", PLEIN, 'r.af("puntje")', WEG),
    ("plein: Baba is uit zijn raam als het kind terugkomt", PLEIN, 'if r.is_af("raam") and not r.is_af("baba"): _zet_baba()', WEG),
    ("plein: Nabil krijgt zijn pet niet op", PLEIN, '{"plaat": "nabil", "houding": ""}', '{"houding": ""}'),
    ("plein: Nabil gaat niet naar zijn kruk", PLEIN, '{"plaat": "nabil@kruk"}', WEG),
    ("plein: de krab blijft ook in zijn oude kist", PLEIN, 'r.toon_ding("krab", false)', WEG),
    ("plein: wie de bootjes oversloeg kan ze niet meer roepen", PLEIN, 'return r.is_af("riep_" + l) or not r.is_af("nabil")', "return true"),
    ("plein: geen hint bij het puntje van Baa", PLEIN, "if nr[0] < TAS_NA.size() and wacht.call()", "if false and wacht.call()"),
    ("plein: de bananen blijven over", PLEIN, '\tawait _eet()\n\tif r.gestopt: return\n\tr.zoom("")', '\tr.zoom("")'),
    ("plein: wie terugkomt hoort niet dat de pet weg is", PLEIN, 'r.tussendoor(["nabil_waar_is_mijn_pet"])', WEG),
    ("plein: bij Noen vraagt Stip niet naar het ei", PLEIN, ', ["en_zijn_ei"])', ")"),
    ("plein: wie de pet al heeft moet toch naar de kruk", PLEIN, 'return Staat.heeft("pet") or r.is_af("pet"))', 'return r.is_af("pet"))'),
    ("plein: op een tablet schuift Noen uit beeld", PLEIN, "_toon_nest(false)", 'r.wereld.toon_ding("nest", false)'),
    ("plein: het konijn blijft weg terwijl Baba praat", PLEIN, "\t\t_blijf_in_beeld()\n", ""),
    ("plein: Baba zoekt zijn raam op de kade", PLEIN, "baba.position = _raam_plek", 'baba.position = Vector2(r.kade["raam"]["wie"][0], r.kade["raam"]["wie"][1])'),
    ("plein: het spel gaat dicht terwijl het volgende wordt klaargezet", "hoofd.gd", "\t\tawait _beeld\n\t\tif proef", "\t\tawait get_tree().process_frame\n\t\tif proef"),
    ("plein: na wat Stip vertelt komen er geen hints", WACHTEN, "\tif _los != null or hoofd == null: return",
        '\tif _los != null and hoofd != null: _hints_van = "%s|%s" % [r.reis.plek, hoofd.naam]\n\tif _los != null or hoofd == null: return'),
    ("plein: wie langs de fontein loopt verdwijnt achter haar bord", WERELD, "\t_wie_loopt_voorlangs()\n", ""),
    ("plein: de grote letter staat voor een gezicht", PLEIN, '\t_ga_staan(BIJ_DE_STEEG, "ons")\n\tr.brom()', "\tr.brom()"),
    ("plein: wie er praat is niet te zien", PLEIN, "const BIJ_ALLEMAAL := [92.0, 68.0, 104.0, 1.7]", "const BIJ_ALLEMAAL := [74.0, 40.0, 40.0, 2.0]"),
    ("plein: Nabil vraagt om de pet die hij al op heeft", PLEIN, 'r.praten.laatste.erase("nabil")', WEG),
    ("plein: een vinger kan het lichtje niet oppakken", VLAK, "_houdt = _romp and _zwever != null and _zwever.position.distance_to(p) < PAK", "_houdt = false"),
    ("plein: een tikje op het lichtje kiest al boven", VLAK, "if l[0].distance_to(l[-1]) > 2.0 * _dik and ", "if true or "),
    ("de proefspeler laat het stuk liggen dat gloeit", VLAK, "elif not _mist.is_empty() and _stap == 2:", "elif false:"),
    # hoofdstukje 5: het dak bij nacht
    ("nacht: op zee ligt Raa met Baa erachter", NACHT, '"baa": 2, "raa": 3, "alif": 1}\nconst AAN', '"baa": 3, "raa": 2, "alif": 1}\nconst AAN'),
    ("nacht: alleen de letter die Stip vraagt is goed", NACHT, "r.schrijf_een_van(over, ", "r.schrijf_een_van([over[0]], "),
    ("nacht: een tik op Stip helpt niet in de lucht", NACHT, 'if wat == "ballon": zeg.call()', "pass"),
    ("nacht: wie stil blijft krijgt geen hint", NACHT, "r.vlak.stilte() > STIL_S[nr[0]]: zeg.call()", "false: pass"),
    ("nacht: na een hint zegt Stip niet meer wat ze vroeg", NACHT, "in hints: r._laatste = vraag", "in hints: pass"),
    ("nacht: een bootje dat binnen is ligt straks weer op zee", NACHT, 'r.reis.haven.binnen["dak/" + l] =', WEG),
    ("nacht: een tik op de hut trekt het laken open", NACHT, 'if r.is_af("rana_slaapt"): _stil_bij_de_hut()', WEG),
    ("nacht: Rana zit voor haar eigen laken", NACHT, 'r.weg("rana")', WEG),
    ("nacht: Nabil is weg als het kind terugkomt", NACHT, 'if r.is_af("nabil") and not r.is_af("dank"): _zet_nabil()', WEG),
    ("nacht: Nabil duikt weg en zegt niets meer", NACHT, 'r.praten.getikt("nabil")', WEG),
    ("nacht: alleen de eerste pot gloeit", NACHT, "r.wereld.gloei(POTTEN)", "pass"),
    ("nacht: elke pot geeft blauw", NACHT, "EigenBord.pot(POTTEN.find(pot) + 1)", "EigenBord.pot(3)"),
    ("nacht: de andere potten blijven staan", NACHT, "for q in POTTEN: if q != pot: _pot_weg(q)", WEG),
    ("nacht: het bord in zijn slurf is leeg", NACHT, "zijn_bord.add_child(letters)", WEG),
    ("nacht: op de kade ligt de pet er nog", NACHT, 'r.toon_ding("pet", false)', WEG),
    ("nacht: de poort blijft open", NACHT, 'r.beeld("poort", "poort#dicht")', WEG),
    ("nacht: niemand gaat slapen", NACHT, '_wie(id).houding = "slaapt"', "pass"),
    # het hele verhaal achter elkaar: wat er te zien is
    ("nacht: Stip staat midden in het theeblad", NACHT, "r.wereld.dier(wie).zet_neer(hier)", WEG),
    ("nacht: Nabil boven de rand is een stipje", NACHT, '# zijn hoofd is klein, en het is donker', WEG),
    ("nacht: het bord in zijn slurf is een stipje", NACHT, "# achter het grote bord: straks zie je Nabil", WEG),
    ("nacht: op de kade hangt je eigen bord half buiten beeld", NACHT, "_van_dichtbij(BIJ_ZIJN_KRUK)", 'r.zoom("bord")'),
    ("aan het eind liggen de letters over de bootjes en je bord", "kern/regie/slot.gd", 'if r.punten.has("zwaai"): y =', WEG),
    ("plein: Stip hupt voor het gezicht van Baba langs", PLEIN, "\t_dichtbij(NAAST_BABA)\n", "\t_dichtbij(BIJ_HET_LEZEN)\n"),
    ("nacht: het bord is ineens weg, en vliegt niet naar Nabil", NACHT, "# nog in dit stuk: voor het volgende", WEG),
    ("nacht: Baba wijst niet naar de toren", NACHT, 'await _zegt_zo("baba", "wijs", ', "await r.zeg("),
    ("nacht: Stip telt de bootjes door elkaar", NACHT, "_bootjes_op_een_rij(), func", "LETTERS, func"),
    ("nacht: niemand kijkt naar het briefje", NACHT, "# daar hangt het nu", WEG),
    ("nacht: niemand kijkt naar Baba als hij praat", NACHT, "n.kijk_naar(b.voet())", "pass"),
    ("nacht: Noen komt midden in het verhaal uit het nest", NACHT, "or not r.wachten.wacht_nu: return r._zei_bij", "and r.wachten.wacht_nu: return r._zei_bij"),
    ("nacht: het raam van de toren is een stipje", NACHT, "van_dichtbij(4.0, 33.75, 150.0)", "van_dichtbij(2.0, 67.5, 120.0)"),
    ("nacht: er vliegt een lichtje voor het raam", NACHT, "# de lichtjes vliegen zolang achter de toren", WEG),
    ("nacht: na een pauze weet Nabil niet meer wat hij zei", NACHT, 'if not r.praten.laatste.has("nabil")', WEG),
    ("nacht: bij kiekeboe staat het konijn voor zijn neus", NACHT, "# liep het kind net naar het muurtje", WEG),
    ("nacht: een bord dat licht geeft leest zich niet voor", NACHT, "await r.lees_bord(woord)", "pass"),
    ("een bord leest zich voor, en Stip begint meteen te helpen", REGIE, "# het kind luisterde: dan is het", WEG),
    ("nacht: Nabil knikt niet", NACHT, "\t_nabil_knikt()\n", ""),
    ("achter de huizen mist Baa zijn puntje", "plekken/dak/dak.json", "[132, 213], [78", "[132, 216], [78"),
    ("het plaatje naast het kleine bord draait niet mee", REGIE, "if _bordwerk != null: _bordwerk.leg()", WEG),
    ("aan het eind springt een letter met zijn ogen uit beeld", "kern/regie/slot.gd", "f.vrij_boven = maxf", WEG),
    ("een letter onder de rand stuitert even hoog", "ui/letterfiguur.gd", "minf(h * hoog * 0.42, vrij_boven / PX)", "h * hoog * 0.42"),
    # stemmen door elkaar, en weggaan of draaien op een lastig moment
    ("traag toestel draait: de balk blijft scheef liggen", REGIE, "await get_tree().create_timer(1.0).timeout", "await pauze(0.6)"),
    ("een letter praat door het bord heen", REGIE, 'tot(func() -> bool: return _spreekt == "" and not _bord_praat)', 'tot(func() -> bool: return _spreekt == "")'),
    ("een letter kapt het woord af", REGIE, "func zeg_woord() -> void:\n\tawait tot(_vrij)", "func zeg_woord() -> void:"),
    ("een speldje meteen op het slotscherm: Stip zegt niets", SLOT, "\n\twhile _praat: if not await _wacht(0.1): return", ""),
    ("weg terwijl een letter zijn naam zegt: zijn klank komt er nog achteraan", SLOT, "is_queued_for_deletion() or ", ""),
    ("weg als de balk komt geeft fouten", REGIE, "paneel.create_tween().tween_method(schuif", "create_tween().tween_method(schuif"),
    # zelf een letter herkennen, letters wekken, bootjes
    ("de tweede stem telt niet", ROEPEN, "if stemmen > 1:", "if stemmen > 2:"),
    ("een stil kind schrijft elke letter van een rijtje", ROEPEN, "\t\t_schreef = true\n", "\t\tpass\n"),
    ("voorzeggen gaat even hard als roepen", ROEPEN, "_nu, false, Praten.ZACHT)", "_nu)"),
    ("een tik op Stip helpt niet bij het roepen", REGIE, '"roep": roep.help_nu()', WEG),
    ("de ballon noemt nog de vorige letter", ROEPEN, "# en niet meer de naam van de vorige letter", WEG),
    ("een stil kind moet volgens de ballon nog steeds schrijven", ROEPEN, "\tif _vraag.is_empty(): r.paneel.stil()\n\telse: r.paneel.zeg(_vraag[0], _vraag[1], _vraag[2])", "\tr.paneel.zeg_weer()"),
    ("na het stoppen begint er nog een rijtje", ROEPEN, "net_geschreven := false) -> void:\n\tif r.gestopt: return\n", "net_geschreven := false) -> void:\n"),
    ("wat Stip bij het schrijven zei staat er bij het volgende rijtje nog", ROEPEN, "# wat Stip bij het schrijven zei", WEG),
    ("de grote letter vangt de tik op Stip", REGIE, " and not roep.is_voor_stip(px)", ""),
    ("je ziet niet welke letter je moet roepen", ROEPEN, "if van_de_tas: await _speldje_groot(letter)", WEG),
    ("de letters zijn wakker voor hun lichtje er is", ROEPEN, "const LICHT_S := 0.95", "const LICHT_S := 0.05"),
    ("het bord dat het kind zelf schrijft wordt ook gewekt", ROEPEN, "for o: Opschrift in r.borden(): if not o.zelf:", "for o: Opschrift in r.borden(): if true:"),
    ("wie wakker was slaapt weer als het kind terugkomt", REGIE, "\troep.herinner(o)", WEG),
    ("wie opnieuw begint vindt de letters al wakker", ROEPEN, "if int(w[plek][l]) >= r.nummer: w[plek].erase(l)", "pass"),
    ("het oor hoorde Raa, en toch komt Alif", ROEPEN, 'if str(u["wie"]).trim_prefix("naam_") in keus: _nu', WEG),
    ("een tik op een ander zeil doet niets", REGIE, "roep.op_zeil(b)", WEG),
    ("een tik op een ander zeil gooit weg wat er al staat", ROEPEN, "# het schreef er al een: die wordt het", WEG),
    ("het tekenvlak ging dicht, en het verhaal wacht nog", REGIE, " or not is_instance_valid(vlak) or vlak.get_instance_id() != dit", ""),
    ("in de lucht wacht er een bord", REGIE, ' and not roep.in_de_lucht() else ["hoi', ' else ["hoi'),
    ("na het draaien ligt de grote letter scheef", REGIE, "\troep.leg()", WEG),
    ("de letter luistert ook op een andere plek", ROEPEN, "return r.op_plek() and _waar() == _plek", "return true"),
    ("weg midden in een rijtje: de grote letter komt later terug", ROEPEN, '\t_groot = ""\n\nfunc _wek_een', "\nfunc _wek_een"),
    ("op het dak kijkt een telefoon naar de lucht", REGIE, "var op := 2 if wereld.ruim() else 3", "var op := 2"),
    ("vier bootjes op het dak: de zeilen vallen over elkaar", ROEPEN, "b.reikt(schaal)", "b.reikt(0.0)"),
    ("het tekenvlak valt over het leitje van de toeter", ROEPEN, "if r.leg_anders.is_valid(): r._leg()", WEG),
    ("het tekenvlak valt over de zeilen", ROEPEN, "_schuif_beeld(maxf(0.0, _lees_tot()", WEG),
    ("na het roepen blijven de zeilen groot", ROEPEN, "if is_instance_valid(b): b.zet_groot(0.0)", "pass"),
    # dieren die praten, groeten en fluisteren
    ("na een groet door zijn eigen zin heen blijft een mond openstaan", PRATEN, "\tmond(false)                                          # ook als hij het zelf was", "\tif wie != _nu: mond(false)      # niet als hij het zelf was"),
    ("wordt een losse taak afgebroken, dan blijft een mond openstaan", PRATEN, "r.wereld.dier(_nu) if is_instance_valid(r.wereld) else null", "_dier(_nu)"),
    ("een dier praat met zijn mond dicht", PRATEN, "if ja and d.houding in PRAAT_ZO:", "if false:"),
    ("wie zit staat op om te praten", PRATEN, "if ja and d.houding in PRAAT_ZO:", "if ja:"),
    ("Stip herhaalt wat een ander zei", REGIE, 'if z["wie"] == "stip": _laatste = id', "_laatste = id"),
    ("een dier praat door het roepen heen", PRATEN, ' and not r.les() and not r._wacht["soort"] in ["roep", "zelf", "schrijf"]: r.tussendoor', ": r.tussendoor"),
    ("een ding fluistert maar een keer", REGIE, "if praten.fluister_weer(id): return", WEG),
    ("een groet zonder opname is meteen weg", PRATEN, "else STIL_S)", "else 0.1)"),
    ("Nabil zegt het leeswoord zelf", PRATEN, 'return id.begins_with("nl/") or _zelf == r._beurt', "return true"),
    ("Nabil praat mee met het bord", PRATEN, "or _zelf == r._beurt", "or _zelf > 0"),
    ("Nabil houdt op met zwaaien zodra hij iets zegt", PRATEN, "if d == null or _gebaart == r._beurt: return", "if d == null: return"),
    ("wie met zijn rug naar ons staat praat met zijn mond dicht", PRATEN, 'if ja and d.houding in PRAAT_ZO:', 'if ja and d.houding == "":'),
    ("wie afgekapt wordt praat zonder geluid door", REGIE, "\tpraten.zwijg()\n", "\n"),
    ("Rana blijft haar naam fluisteren", PRATEN, "# hij zegt nu iets anders", WEG),
    # hoofdstukje 3
    ("Stip loopt weg voor ze iets kan aanwijzen", WERELD, "not _wijst_ze(m) and _in_zicht(m.voxel)", "_in_zicht(m.voxel)"),
    ("de leuning gloeit, en op de treden tikken doet niets", VUUR, "# wie op de treden tikt bedoelt ook de leuning", WEG),
    ("Rana blijft beneden staan", VUUR, '\t_rijdt = false\n\tr.zet("rana", "werkplaats/rana_trap")\n', "\t_rijdt = false\n"),
    ("Raa glijdt niet achter Rana aan", VUUR, "_roetsj(_raa_ook)", "_roetsj()"),
    ("weg terwijl Rana glijdt: daarna glijdt ze nooit meer", VUUR, "\t_rijdt = false\n\t_raa_rijdt = false\n", ""),
    ("in de lege kast giechelt nog iemand", VUUR, 'for d: String in ["verfkast", "mand"]: r.geen_grapje(d)', WEG),
    ("wie midden in het bord wegging begint opnieuw", VUUR, 'r.af("letter_%d" % i)', "pass"),
    ("wie terugkomt hoort het fornuis niet meer fluisteren", VUUR, '\telse: for d: String in ["fornuis", "fornuisbord"]: r.praten.fluisteraars[d] = "naar"\n', ""),
    ("de bootjes liggen al op zee voor er een bord is", VUUR, 'if not r.is_af("lijstje"): return r.tussendoor(', "r.tussendoor("),
    ("de ketel gaat in de tas en blijft ook staan", VUUR, 'r.toon_ding("ketel", false)', WEG),
    ("de lucifers liggen straks weer aan boord", VUUR, 'r.reis.haven.binnen["kade/noen"]["lading"] = "leeg"', WEG),
    ("zonder laarzen geen thee", VUUR, ".hoeft_niet().tenzij(", ".tenzij("),
    ("Baba zegt niet wat er nog mist", VUUR, ": _baba()      # wie met", ": pass      # wie met"),
    ("bij het tweede bootje vraagt niemand iets", VUUR, 'await r.zeg("daar_wacht_er_nog_een")', WEG),
    ("Rana gaat naar het dak, en het luik blijft dicht", VUUR, 'r.beeld("trap", "trap#open")', WEG),
    ("er staat iemand voor Rana als ze praat", VUUR, 'const OPZIJ := {"speler": Vector2(168, 240)', 'const OPZIJ := {"speler": Vector2(150, 244)'),
    ("de grote letter valt over je gezicht", ROEPEN, "for d: Node2D in r.wereld.dieren().values(): s += hier", WEG),
    ("de vlam is weg voor Stip zegt wat het is", VUUR, 'r.bord.toon_plaatje("vlam")', WEG),
    ("Stip hangt bij het lezen voor je gezicht", VUUR, 'const NAAST_HET_BORD := {"speler": Vector2(196, 214)}', 'const NAAST_HET_BORD := {"speler": Vector2(150, 244)}'),
    ("bij Raa op de wand vraagt niemand iets", VUUR, '\tr.zeg("roep_zijn_naam")\n', ""),
    ("Baba's staart wijst naar de deur", VUUR, "\t_blijft_wijzen()\n", ""),
    ("Stip komt niet op het bankje", VUUR, "# anders loopt ze eerst met jou mee", WEG),
    ("een tik in de bocht van de leuning valt dood", VUUR, ', "verfkast": _nog_een_keer', ""),
    ("een tik op de lege mand valt dood", VUUR, ', "mand": _mand', ""),
    ("Stip staat voor wie er bij de bakker zwaait", VUUR, "\t_ga_staan(BIJ_DE_BAKKER)\n", ""),
    # het Arabisch, in alle vijf de hoofdstukjes
    ("op een klein bord ligt een letter in stukken", BORDJE, "return _stukken(l) < 2 and _toppen", "return _toppen"),
    ("de slapende Taa is weg van het bord van het boek", BORDJE, " and _toppen(l, 1) >= _toppen(s.strepen(i, GROOT), GROOT / 20)", ""),
    ("op het zeil is Noen geen nest meer", "ui/bootje.gd", '+ (2 if Woorden.letter(letter).get("waar", "") == "boven" else -2)', "- 2"),
    ("in de ballon staat noen terwijl je na hoort", "ui/bord.gd", "_zeg_erbij(_zegt_hier(i))", WEG),
    ("wie een bord moet lezen ziet de laatste letter nog", REGIE, "paneel.klank_weg()", WEG),
    ("half verlicht staat er een naar woord in de stad", "plekken/dak/dak.json",
        '"alif": [[254, 194], [241, 195], [199, 205], [167, 206], [64, 212], [135, 206]],\n  "noen": [[234, 186], [266, 194], [208, 195], [179, 206], [167, 216], [77, 208]],\n  "raa": [[219, 187], [247, 185]',
        '"alif": [[247, 185], [241, 195], [199, 205], [167, 206], [64, 212], [135, 206]],\n  "noen": [[234, 186], [266, 194], [208, 195], [179, 206], [167, 216], [77, 208]],\n  "raa": [[219, 187], [254, 194]'),
    ("op het wachtvel hangt een naar woord", "web/wachtspel.js", "'sjien noen baa'", "'zaaj baa jaa'"),
    # het tweede pakket, en wat de pagina zegt
    ("wat de pagina te vroeg zegt gaat verloren", "kern/brug.gd", "if _wacht and not stand_van.is_valid(): return", WEG),
    ("een hoofdstukje dat onderweg is bestaat niet", HOOFD, "return ligt_klaar(nr) or Straks.heeft(nr)", "return ligt_klaar(nr)"),
    ("het verhaal begint voor het pakket er is", HOOFD, "if not ligt_klaar(nr) and is_er(nr) and not await _haal(nr): return", WEG),
    ("komt het niet, dan blijft het doek dicht", HOOFD, 'if not er: ga("titel", {"zin": "die_komt_later"})', WEG),
    ("wachten houdt nooit op", "kern/straks.gd", "if weg or _mis >= KEER or _stil >= STIL_S:", "if false:"),
    ("de terugknop doet niets tijdens het wachten", HOOFD, "if _haalt: Straks.weg = true", WEG),
    ("het beginscherm wacht op de letters van straks", HOOFD, '"EERST_KLAAR", ALLES', '"", ALLES'),
    ("twee zware stukken komen vlak achter elkaar", HOOFD, "minf(get_process_delta_time(), 0.05)", "get_process_delta_time()"),
    # vlug en licht
    ("elke letter met ogen wordt opnieuw uitgerekend", "ui/letterfiguur.gd", "if not _gemaakt.has(sleutel):", "if true:"),
    ("een hokje dat groeit krijgt voor elke maat een nieuw vel letters", "ui/bord.gd", "var groot := roundi(_tekst(r.size.y) * vast)", "var groot := roundi(_tekst(r.size.y) * maat)"),
    ("de klank uit de toeter ook", "ui/toeter.gd", "_hoorn.draw_string(f, Vector2.ZERO, c, HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Bord.KLANK)", "_hoorn.draw_string(f, Vector2.ZERO, c, HORIZONTAL_ALIGNMENT_LEFT, -1, int(maat * s), Bord.KLANK)"),
    # hoe het klinkt
    ("tussen de naam van een letter en zijn klank zit geen adem", REGIE, "await pauze(0.35 if even else ADEM_S)", "if even: await pauze(0.35)"),
    ("het laatste woord van een zin wordt afgekapt", REGIE, "const STAART_S := 0.3 ", "const STAART_S := 0.0 "),
    ("een letter wordt halverwege zijn naam afgekapt", REGIE, '(LETTER_S if klinkt.begins_with("ar/") else STAART_S)', "STAART_S"),
    ("de hoorn gaat over de eerste letter heen", BORDWERK, "Geluid.KLINKER_S if stem else 0.0", "0.0"),
    ("het roepbord gaat over de eerste Baa heen", DAK, "if stem: await r.pauze(Geluid.KLINKER_S)", WEG),
    ("onder een stem zakt al het andere te traag", GELUID, "const ZAK_S := 0.1 ", "const ZAK_S := 0.25 "),
    ("Stip praat door het doek van een bootje heen", HAVEN, "await r.pauze(DOEK_S)", WEG),
    ("Baba praat door het kloppen heen", DAK, "await r.pauze(0.6)\n\t\tawait r.zeg(zin)", "await r.zeg(zin)"),
    ("een lichtje dat opzweeft klinkt als weggewaaid", VLAK, 'Geluid.speel("lichtje_op")', 'Geluid.speel("blaadjes", -10.0)'),
    ("aan het eind van de avond klinkt het dak als overdag", "hoofd.gd", "if Geluid._plek_laag != klinkt: Geluid.sfeer(klinkt)\n\t\tawait", "pass\n\t\tawait"),
    ("op de kade van hoofdstukje 2 klinkt de fontein van het plein", "hoofd.gd", "if verder.call(): break", WEG),
    ("het wijsje van het slot wordt middenin afgezet", GELUID, "if p.playing and not p in _sterft: _sterft.append(p)", "p.stop()"),
    ("het fornuis puft door zijn eigen woord heen", PRATEN, "await r.pauze(UITPUF_S)", WEG),
    ("de naam van een letter begint onder het sterretje", REGIE, "await pauze(STER_S)", WEG),
    ("het gebrom van Raa gaat over zijn eigen r heen", REGIE, "await pauze(Geluid.KLINKER_S)", WEG),
    ("het roepbord dreunt over de eerste letter van Rana heen", DAK, "await _ga_staan(BIJ_HET_LUIK)                            # dat duurt een tel", "_ga_staan(BIJ_HET_LUIK)      #"),
    ("Stip begint aan een zin terwijl het kind al naar Nabil loopt", WACHTEN, " and not _op_weg()", ""),
    ("het tekenvlak schuift door als het kind al weg is", REGIE, "var t := c.create_tween().set_parallel()", "var t := create_tween().set_parallel()"),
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
        for deel in [proef] if proef or naam == "niets" else dict.fromkeys([EERST.get(bestand, ""), ""]):
            r = subprocess.run([f"{kopie}/gereedschap/spel/test.sh", deel], capture_output=True, text=True, env={"PROEF_TIJD": "240"} | os.environ)
            if r.returncode != 0: break
    if "Parse Error" in r.stdout: return False, f"KAN NIET      {naam}: zo loopt de code niet"
    rood = r.returncode != 0
    door = sorted(set(re.findall(r"^FOUT:?\s+([\w.]+)", r.stdout, re.M)))
    wat = "GEMERKT" if rood else "GROEN" if naam == "niets" else "NIET GEMERKT"
    return rood == (naam != "niets"), f"{wat:13} {naam} ({time.time() - begon:.0f} s)" + "".join(f"\n              {d}" for d in door)


a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
a.add_argument("-n", type=int, default=2)
a.add_argument("-p", default="")
a.add_argument("-d", default="1/1")
a.add_argument("naam", nargs="*")
k = a.parse_args()
deel, van = map(int, k.d.split("/"))
uit = []
with concurrent.futures.ThreadPoolExecutor(k.n) as rij:
    for f in concurrent.futures.as_completed([rij.submit(maak_stuk, q, k.p) for i, q in enumerate(LIJST) if i % van == deel - 1 and (not k.naam or any(w in q[0] for w in k.naam))]):
        uit.append(f.result())
        print(uit[-1][1], flush=True)
mis = sum(not goed for goed, _ in uit)
print(f"----\n{len(uit)} regels, " + (f"{mis} niet zoals het hoort" if mis else "allemaal zoals het hoort"))
sys.exit(1 if mis else 0)
