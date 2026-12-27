# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## Een kaal tandje, en het kind kiest de lichtjes (r.kies_puntjes in kern/regie/puntwerk.gd): het bed van de beer met vier uitkomsten, en de ijskar met het tandje midden in het woord.

const BED := {"baa": "boem", "jaa": "jawm", "thaa": "thoem"}

const VLUG := 5.0                      ## zoveel keer zo vlug gaat de klok: het vlak wacht bij elke keuze een paar tellen
func _dicht() -> void:
	Engine.time_scale = 1.0
	await _weg()

func _hut(maat := Vector2i(360, 640), nr := 18) -> Regie:
	var r := await _tuin(maat, nr)
	Staat.gegevens["thuis"] = Staat.BEGIN[nr]["thuis"].duplicate()
	r.paneel.leg()
	Engine.time_scale = VLUG
	return r

## Zet zoveel lichtjes boven of onder het tandje, een voor een, elk ongeveer op dezelfde plek.
func _lichtjes(v: TekenVlak, boven: int, onder: int) -> void:
	var k := Schrijver.kader([v._punt])
	for i in boven: _tikje(v, Vector2(k.get_center().x + (i - 1) * 9.0, k.position.y - 2.2 * v._dik))
	for i in onder: _tikje(v, Vector2(k.get_center().x + (i - 0.5) * 9.0, k.end.y + 2.2 * v._dik))

## Speelt een rij keuzes na: [[boven, onder], ...]. Geeft [wie het werd, wat zeg te horen kreeg].
func _keuzes(r: Regie, woord: String, i: int, hoe: Dictionary, rij: Array) -> Array:
	var zei := []
	var over := rij.duplicate()
	var zette := [null]
	var af: Variant = await _kind(r, r.kies_puntjes.bind(woord, i, hoe.merged({"zeg": func(wie: String, keer: int) -> void: zei.append([wie, keer, str(r.bord.woord)])})), func(_r: Regie, v: TekenVlak) -> bool:
		if not _mag(v) or not v._lichtjes.is_empty() or over.is_empty(): return true
		zette[0] = over.pop_front()
		_lichtjes(v, zette[0][0], zette[0][1])
		return true)
	return [af, zei]

## Elk van de vier woorden komt te staan, met zijn eigen klinkertekens; en daarna is het tandje weer kaal. Noen is wat het bed zelf fluistert.
func test_het_bed() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640)]:
		var r := await _hut(maat)
		var uit := await _keuzes(r, "nawm", 0, {"anders": BED, "zinnen": ["luister_naar_het_bed"]}, [[0, 1], [0, 2], [3, 0], [1, 0]])
		gelijk(uit, ["noen", [["baa", 1, "boem"], ["jaa", 2, "jawm"], ["thaa", 3, "thoem"]]], "%s: vier uitkomsten" % maat)
		gelijk([r.bord.woord, r.bord.stand()["standen"], r.vlak], ["nawm", ["goud", "goud", "goud"], null], "en dan hangt het bord er groot, met alles erop")
		waar(_gezegd.find("stuk_na") >= 0 and _gezegd.find("stuk_na") < _gezegd.find("luister_naar_het_bed"), "eerst fluistert het bed: %s" % [_gezegd.slice(0, 5)])
		gelijk(_gezegd.count("luister_naar_het_bed"), 1, "en Stip vraagt het een keer")
		await _dicht()

## Twee boven is Taa: dat is hier geen woord. Hij komt kijken, niemand zegt op wie het bord wacht, en het bed fluistert nog eens. Een boven en een onder bestaat niet: de lichtjes gaan weer hangen.
func test_wat_hier_geen_woord_is() -> void:
	var r := await _hut()
	var uit := await _keuzes(r, "nawm", 0, {"anders": BED}, [[2, 0], [1, 1], [1, 0]])
	gelijk(uit, ["noen", []], "geen van twee telt als keuze")
	waar("hoi_taa_kijken" in _gezegd and "lichtje_zoekt" in _gezegd, "%s" % [_gezegd])
	waar(not "bord_wacht_op_noen" in _gezegd and not "naam_noen" in _gezegd.slice(0, _gezegd.find("lichtje_zoekt")), "wie het moet zijn verklapt niemand: %s" % [_gezegd])
	waar(_gezegd.count("stuk_na") >= 3, "het bed fluistert nog eens: %s" % [_gezegd])
	await _dicht()

## De ijskar: het tandje staat midden in het woord, tussen Kaaf en Jaa. Drie erboven is kathier, een eronder kabier.
func test_midden_in_het_woord() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _hut(maat)
		r.toon_bord("kathier", ["goud", "goud", "goud", "goud"])
		var uit := await _keuzes(r, "kabier", 1, {"anders": {"thaa": "kathier"}, "zweven": 3}, [[3, 0], [0, 1]])
		gelijk(uit, ["baa", [["thaa", 1, "kathier"]]], "nog meer ijs, en dan een grote")
		gelijk([r.bord.woord, r.bord.stand()["standen"]], ["kabier", ["goud", "goud", "goud", "goud"]], "het bord zegt het")
		gelijk(_gezegd.slice(0, 2), ["stuk_ka", "stuk_bie"], "de kar fluistert tot en met het tandje")
		await _dicht()

## Het vlaggetje van verhaal 5: onder het tandje zit er al een, en er zweeft er nog een. Eronder erbij wordt het Jaa (chajr), boven de laatste letter Zaaj (choebz). Wat er al zat blijft, en het
## brood fluistert het hele woord: anders hoort een kind niet of het op r of op z eindigt.
func test_het_vlaggetje() -> void:
	var plekken: GDScript = load("res://tests/nep/bakkerplekken.gd")
	plekken.zet_klaar()                                      # zolang Chaa en Zaaj achteraan nog geen streken hebben
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _hut(maat, 21)
		var zei := []
		var rij := ["elders", "elders", "boven", "elders", "onder"]
		var vast := []
		var af: Variant = await _kind(r, r.kies_puntjes.bind("chajr", 1, {"vast": 1, "elders": {2: {"zaaj": "choebz"}}, "helpt": "jaa", "zeg": func(wie: String, keer: int) -> void: zei.append([wie, keer, str(r.bord.woord)])}), func(_r: Regie, v: TekenVlak) -> bool:
			if not _mag(v) or rij.is_empty() or v._lichtjes.size() != 1: return true
			vast.append(v.vast.size() == 1 and v.hangen.size() == 1)
			match rij.pop_front():
				"elders": _tikje(v, Vector2(v._vak_van(2).get_center().x - 4.0, v._vak_van(2).position.y - 1.2 * v._dik))
				"boven": _lichtjes(v, 1, 0)
				"onder": _lichtjes(v, 0, 1)
			return true)
		gelijk([af, zei, rij], ["jaa", [["zaaj", 1, "choebz"], ["zaaj", 2, "choebz"], ["zaaj", 3, "choebz"]], []], "%s: brood op een brood, en dan goed" % maat)
		gelijk(vast, [true, true, true, true, true], "elke keer zit er een vast, en zweeft er een")
		gelijk([r.bord.woord, r.bord.stand()["standen"], r.vlak], ["chajr", ["goud", "goud", "goud"], null], "en dan hangt het bord er groot, klaar om te lezen")
		gelijk(_gezegd.slice(0, 3), ["stuk_cha", "klank_jaa", "klank_raa"], "het brood fluistert het hele woord: %s" % [_gezegd.slice(0, 5)])
		waar("lichtje_zoekt" in _gezegd, "een lichtje boven het tandje zoekt nog")
		await _dicht()
	plekken.ruim_op()

## Als het van het kind is kiest het een keer, en gaat het bord weer weg.
func test_vrij() -> void:
	var r := await _hut()
	var zei := []
	var af := _start(r.kies_puntjes.bind("kabier", 1, {"anders": {"thaa": "kathier"}, "zweven": 3, "vrij": true, "zeg": func(wie: String, keer: int) -> void: zei.append([wie, keer, str(r.bord.woord)])}))
	await _tot(func() -> bool: return is_instance_valid(r.vlak) and _mag(r.vlak), "het bord onder de hand")
	_lichtjes(r.vlak, 3, 0)
	await _tot(func() -> bool: return af[1], "een keer kiezen, en het is klaar")
	gelijk([af[0], zei], ["thaa", [["thaa", 1, "kathier"]]], "nog meer ijs")
	gelijk([r.bord, r.vlak], [null, null], "en het bord is weg")
	await _dicht()

## Voor wie langzaam is: na het eerste lichtje is er tijd voor het volgende, en drie lichtjes schikken zich zoals bij Thaa. Een dakje telt voor drie.
func test_lichtjes_schikken_zich() -> void:
	var r := await _hut()
	var af := _start(r.kies_puntjes.bind("nawm", 0, {"anders": BED}))
	await _tot(func() -> bool: return is_instance_valid(r.vlak) and _mag(r.vlak), "het bord onder de hand")
	Hoofd.rust = false
	var v := r.vlak as Puntwerk.Puntjesvlak
	var past := v._op_vlak() * Schrijver.puntjes("thaa_begin")
	var k := Schrijver.kader([v._punt])
	for i in 3:
		waar(v._fase == "schrijft", "lichtje %d mag nog" % (i + 1))
		_tikje(v, Vector2(k.get_center().x + (i - 1) * 6.0, k.position.y - 2.0 * v._dik))
		var t := 0.0
		while t < 1.4:                                         # even wachten, zoals een kind
			v._process(0.05)
			for l in v._lichtjes: l._process(0.05)
			t += 0.05
	gelijk(v._lichtjes.size(), 3, "drie lichtjes")
	for g in past: waar(v._lichtjes.any(func(l: TekenLicht.Lichtje) -> bool: return l.position.distance_to(g) < 2.0), "er ligt er een op %s: %s" % [g, v._lichtjes.map(func(l: TekenLicht.Lichtje) -> Vector2: return l.position)])
	Hoofd.rust = true
	await _tot(func() -> bool: return "thoem" == str(r.bord.woord if is_instance_valid(r.bord) else ""), "en het wordt thoem")
	await _tot(func() -> bool: return is_instance_valid(r.vlak) and _mag(r.vlak), "en nog eens")
	v = r.vlak
	k = Schrijver.kader([v._punt])
	var m := Vector2(k.get_center().x, k.position.y - 2.6 * v._dik)
	_pen_neer(v, m + Vector2(1.2, 0.7) * v._dik)
	for p: Vector2 in [Vector2(0.6, 0.0), Vector2(0.0, -0.8), Vector2(-0.6, 0.0), Vector2(-1.2, 0.7)]: _pen_naar(v, m + p * v._dik)
	_pen_op(v)
	gelijk(v._lichtjes.size(), 3, "een dakje is er drie")
	Engine.time_scale = 1.0
	Hoofd.nu.stop_verhaal()
	await beelden(3)
	waar(af[1], "weglopen mag altijd")
	ruim_op()

## Een speler tikte op het tandje en op zijn boekje, en merkte pas na twee minuten dat hij de lichtjes kon pakken. Een tik op het tandje laat zien waar een lichtje heen kan, en Stip zegt het erbij.
## Doet het kind niets, dan gloeit het om de zoveel tellen. Boven en onder: wat het moet worden verklapt dat niet.
func test_waar_kan_een_lichtje_heen() -> void:
	var r := await _hut()
	var zag := [false, false, 0]
	var uit: Variant = await _kind(r, r.kies_puntjes.bind("nawm", 0, {"anders": BED, "zweven": 3}), func(_r: Regie, v: TekenVlak) -> bool:
		if not _mag(v) or not v._lichtjes.is_empty() or r._spreekt != "": return true
		if not zag[0]:
			zag[0] = true
			_tikje(v, v._punt[v._punt.size() / 2])
			waar(v._kan_hier > 0.0 and v._zwever != null and v._lichtjes.is_empty(), "een tik op het tandje: er gloeit waar een lichtje heen kan, en er ligt er nog geen")
			return true
		if v._kan_hier > 0.0 and v._stil >= v.WENKT_NA: zag[1] = true
		if not zag[1] or "lichtje_zoekt" not in _gezegd: return true
		_lichtjes(v, 1, 0)
		return true)
	gelijk([uit, zag[1]], ["noen", true], "ook uit zichzelf gloeit het even, en dan kiest het kind")
	waar("lichtje_zoekt" in _gezegd, "Stip zegt het: %s" % [_gezegd])
	await _dicht()

## Fluistert het bord net als het kind op het tandje tikt, dan zegt Stip het erna.
func test_stip_wacht_op_het_bord() -> void:
	var r := await _hut()
	var tikte := [""]
	await _kind(r, r.kies_puntjes.bind("nawm", 0, {"anders": BED, "zweven": 3}), func(_r: Regie, v: TekenVlak) -> bool:
		if not _mag(v) or not v._lichtjes.is_empty(): return true
		if tikte[0] == "" and r._spreekt.begins_with("stuk_"):
			tikte[0] = r._spreekt
			_tikje(v, v._punt[v._punt.size() / 2])
		elif "lichtje_zoekt" in _gezegd and r._spreekt == "": _lichtjes(v, 1, 0)
		return true)
	waar(tikte[0] != "" and _gezegd.count("lichtje_zoekt") == 1, "het tikte onder %s: %s" % [tikte[0], _gezegd])
	await _dicht()
