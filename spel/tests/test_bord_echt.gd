# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Een heel bord, de lucht en de toeter in echte tijd, met de stemmen, het schuiven en een echte vinger op het glas: hier valt op wat er tussen twee letters misgaat.

var r: Regie

## De kade, met een lege regie: de proef zegt zelf wat er gebeurt.
func _toneel(maat := Vector2i(360, 640), gegevens := {}) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	r = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 9
	await r.begin("kade", {"staplek": "speler"}.merged(gegevens, true))
	Staat.gegevens["thuis"] = ["baa", "alif", "noen", "raa"]
	r.paneel.leg()
	zinnen.clear()

## Speelt tot `f` klaar is; het kind schrijft zodra het mag. `elke` ziet elk beeld.
func _speel_af(f: Callable, elke := Callable(), schrijft := true) -> Variant:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	var tot := Time.get_ticks_msec() + GENOEG
	while not uit[1] and Time.get_ticks_msec() < tot:
		if elke.is_valid(): elke.call()
		if schrijft and r.vlak != null and is_instance_valid(r.vlak) and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
		await _beeld()
	if not uit[1]: _komt_niet("het eind")
	return uit[0]

const FORNUIS := {"hulp": ["gleuf", "gleuf", "pijlen"], "zinnen": [["noen_smal"], ["noen_geeft_een_hand"], ["alif_geen_hand"]]}

func test_een_heel_bord() -> void:
	await _toneel()
	var klein := []                                          # welke letter het kleine bord laat oplichten, op elk moment dat het kind schrijft
	var begon := tijd
	await _speel_af(r.schrijf_bord.bind("naar", FORNUIS), func() -> void:
		if r.vlak == null or not is_instance_valid(r.vlak) or r.vlak.bord == null or r.vlak.stand()["fase"] != "schrijft": return
		waar(r.bord.get_global_rect().end.y <= r.vlak.get_global_rect().position.y + 1.0 or r.vlak.dekking < 1.0, "het kleine bord hangt boven het tekenvlak")
		var nu := [r.vlak.teken, r.bord._vak, r.bord.letter_stand(r.bord._vak)]
		if klein.is_empty() or klein[-1] != nu: klein.append(nu))
	gelijk(klein, [["noen_begin", 0, "gat"], ["alif_eind", 1, "gat"], ["raa_los", 2, "gat"]], "het vak dat aan de beurt is licht op")
	gelijk([r.bord.scale, r.bord.stand()["standen"], r.vlak], [Vector2.ONE, ["goud", "goud", "goud"], null], "en dan staat er een heel woord")
	print("      een heel bord: %.1f tellen" % (tijd - begon))
	waar(tijd - begon < 40.0, "een kind dat vlot schrijft is zo klaar: %.1f tellen" % (tijd - begon))      # het zijn er rond de 21, en op een heel drukke computer een paar meer
	for z: String in ["noen_smal", "klank_noen", "stuk_na", "noen_geeft_een_hand", "stuk_naa", "alif_geen_hand", "klank_raa"]: waar(z in zinnen, z + " klinkt: %s" % [zinnen])
	waar(zinnen.find("klank_noen") < zinnen.find("stuk_na") and zinnen.find("stuk_na") < zinnen.find("noen_geeft_een_hand") and zinnen.find("stuk_naa") < zinnen.find("alif_geen_hand"), "eerst n, met zijn streepje na, en dan komt de volgende")
	await _eind()

## Schreef het kind een letter, dan zegt het bord wat er staat, en klinkt het wijsje van die letter. Dat begint een tiende tel later: de eerste klank is zacht, en was er anders niet te horen.
func test_de_eerste_klank_is_te_horen() -> void:
	await _toneel()
	var toen := {}
	var stem := [0.0]
	var hoor := func(naam: String, _db: float) -> void:
		if naam.begins_with("stem/"): stem[0] = tijd
		elif not toen.has(naam): toen[naam] = tijd - stem[0]
	Geluid.begint.connect(hoor)
	await _speel_af(r.schrijf_bord.bind("naar", {"hulp": FORNUIS["hulp"]}))      # zonder zinnen: anders wacht de klank tot Stip is uitgepraat
	Geluid.begint.disconnect(hoor)
	for wie: String in ["alif", "raa"]:
		var na: float = toen.get("letter_" + wie, INF)
		waar(na > 0.05 and na < 0.45, "%s: zijn wijsje begint %.2f s na wat het bord dan zegt" % [wie, na])
	await _eind()

## Doet het kind niets, dan zegt het vak na zes tellen zijn letter, en later zegt Stip haar zin nog eens. De regie zelf bemoeit zich er niet mee.
func test_een_stil_kind() -> void:
	await _toneel()
	var klaar := [false]
	var doe := func() -> void:
		await r.schrijf_bord("naar", FORNUIS)
		klaar[0] = true
	doe.call()
	if await _wacht(func() -> bool: return r.vlak != null and r.vlak.stand()["fase"] == "schrijft" and r._spreekt == "" and "noen_smal" in zinnen, "het vak is open"):
		var begon := tijd - r.vlak.stilte()
		zinnen.clear()
		await _wacht(func() -> bool: return "naam_noen" in zinnen, "de naam")
		waar(tijd - begon > 5.0 and tijd - begon < 8.5, "na zes tellen: %.1f" % (tijd - begon))
		await _s(15.5)
		gelijk(zinnen, ["naam_noen", "noen_smal"], "eerst de letter zelf, later Stip")
		await _wacht(func() -> bool: return r._spreekt == "", "Stip is uitgesproken")
		_tik_midden(r.paneel.hoofd)
		await _s(3.0)
		gelijk(zinnen.count("noen_smal"), 2, "een tik op Stip: ze zegt het nog eens")
		waar(not klaar[0], "en het kind mag zo lang doen als het wil")
	await _eind()

## Wie al aan de volgende letter begint terwijl het bord nog schuift, schrijft gewoon.
func test_vlugger_dan_het_bord() -> void:
	await _toneel()
	var geschoven := [0]
	await _speel_af(r.schrijf_bord.bind("naar", {"hulp": "gleuf"}), func() -> void:
		var v := r.vlak
		if v == null or not is_instance_valid(v) or v._pen or v.stand()["fase"] != "schuift": return
		geschoven[0] += 1
		_pen_neer(v, v._punt[0])
		for p in v._punt: _pen_naar(v, p)
		_pen_op(v))
	waar(geschoven[0] >= 1, "het bord schoof nog")
	gelijk(r.bord.stand()["standen"], ["goud", "goud", "goud"], "en toch staat alles er")
	await _eind()

## Weg terwijl het bord schuift, terwijl een lichtje vliegt, en terwijl het streepje valt: geen fouten, en het is stil.
func test_weg_op_elk_moment() -> void:
	for wat: String in ["schuift", "vliegt", "valt", "goud"]:
		await _toneel()
		var weg := [false]
		var doe := func() -> void: await r.schrijf_bord("naar", {"hulp": "gleuf"})
		doe.call()
		await _wacht(func() -> bool:
			var v := r.vlak
			if v == null or not is_instance_valid(v) or v.bord == null: return false
			if r._wacht["soort"] == "schrijf": _schrijf(v)
			weg[0] = {"schuift": v.stand()["fase"] == "schuift", "vliegt": not v._lichtjes.is_empty() and not v._lichtjes[0].ligt(), "valt": v.bord._letters[0].streep > 0.0, "goud": v.stand()["fase"] == "goud"}[wat]
			return weg[0], wat)
		h.stop_verhaal()
		await h.ga("titel")
		await _s(3.0)
		gelijk([weg[0], h.naam, Geluid.praat()], [true, "titel", false], "weg terwijl het " + wat)
		await _eind()

## De deur van Baba in echte tijd: het lichtje dat verkeerd zat hangt boven het bord, en vliegt naar waar het kind het zet.
func test_de_deur() -> void:
	await _toneel()
	r.toon_bord("naab", ["goud", "goud", "goud"])
	await _s(0.5)
	var zweefde := [false, false]
	var keer := [0]
	await _speel_af(r.kies_puntje.bind("baab", 0, {"anders": {"noen": "naab"}, "zinnen": ["hier_hoort_baa"], "zeg": func(_wie: String, nr: int) -> void:
		keer[0] = nr
		await r.zeg("nabil_ja_slagtand")}), func() -> void:
		var z: Variant = r.bordwerk()._zwever
		if z != null and is_instance_valid(z) and z.visible: zweefde[0] = true
		var v := r.vlak
		if v == null or not is_instance_valid(v) or v.stand()["fase"] != "schrijft" or v._pen or r._wacht["soort"] != "schrijf": return
		if v._zwever != null: zweefde[1] = true
		if v._romp and v._lichtjes.is_empty() and keer[0] == 0:
			_pen_neer(v, v._op_vlak() * Vector2(30.0, -120.0))
			_pen_op(v))
	gelijk([zweefde, keer[0], r.bord.woord, r.bord.stand()["standen"]], [[true, true], 1, "baab", ["goud", "goud", "goud"]], "een keer slagtand, dan een deur")
	waar(zinnen.find("nabil_ja_slagtand") > 0, "Nabil zegt het: %s" % [zinnen])
	await _eind()

## Vier letters na elkaar in de nacht: elke keer in dezelfde lucht, en de vorige is dan weg.
func test_de_vier_in_de_nacht() -> void:
	await _toneel(Vector2i(360, 640), {"avond": true})
	var nog := ["baa", "noen", "raa", "alif"]
	while not nog.is_empty():
		var wie: Variant = await _speel_af(r.schrijf_een_van.bind(nog.duplicate(), "hoofd", "lucht"))
		gelijk(wie, nog[0], "zoals gevraagd")
		if not wie in nog: break
		nog.erase(wie)
	gelijk(["letter_baa", "letter_raa"].filter(func(g: String) -> bool: return not Geluid.bestaat(g)), [], "elke letter heeft zijn toon")
	r.sluit_vlak()
	await _s(0.5)
	waar(not r.leg_anders.is_valid(), "de lucht is weer gewoon lucht")
	await _eind()
