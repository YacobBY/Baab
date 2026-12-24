# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## Zomaar spelen op het dak, in echte tijd: met de toeter, en met Rana achter haar laken. Het verhaal wacht intussen gewoon.

## Een letter, met zijn puntjes, midden op het leitje; en een streepje boven wat er staat.
func _teken(v: TekenVlak, teken: String) -> void:
	var maat := v.size.y * 0.0042
	var zet := Transform2D(0.0, Vector2.ONE * maat, 0.0, v.size * 0.5 - Schrijver.kader(Schrijver.romp(teken)).get_center() * maat)
	for l: PackedVector2Array in Schrijver.romp(teken) + Array(Schrijver.puntjes(teken)).map(func(p: Vector2) -> PackedVector2Array: return PackedVector2Array([p])):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)

func _streepje(v: TekenVlak) -> void:
	var k := v._letter_onder()
	_pen_neer(v, Vector2(k.get_center().x + 24, k.position.y - 30))
	_pen_naar(v, Vector2(k.get_center().x - 24, k.position.y - 16))
	_pen_op(v)

func _wil(teken: String) -> bool:
	return await _wacht(func() -> bool:
		var v: TekenVlak = h.regie.vlak
		return v != null and is_instance_valid(v) and v._fase == "schrijft" and v._lijnen.is_empty() and v.teken == teken, "het leitje wacht op " + teken)

func test_op_de_toeter_spelen() -> void:
	await _vanaf_stuk("hutbord")
	if await _tot("hutbord", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "het is stil"):
		var r: Regie = h.regie
		_tik_op("toeter")
		if await _wil("baa_los"):
			stemmen.clear()
			_teken(r.vlak, "raa_los")
			if await _wil("streepje_boven"):
				_streepje(r.vlak)
				if await _wacht(func() -> bool: return "ar/stuk_ra" in stemmen, "ra!"):
					_tik_midden(r.bordwerk()._toeter.get_node("toeter_klaar"))
					await _wacht(func() -> bool: return r.bordwerk()._toeter == null, "een tik op het vinkje, en hij is weg")
		gelijk(r._wacht, {"soort": "tik", "wat": "dier:rana"}, "het verhaal wacht nog op Rana")
		await _tot("geheim")
	await _eind()

## Het kind tikt per ongeluk op de toeter, en weet niet wat het ermee moet. Na een tijdje gaat hij vanzelf weg, en dan zegt Stip waar het verhaal op wacht.
func test_de_toeter_gaat_vanzelf_weer_weg() -> void:
	await _vanaf_stuk("hutbord")
	if await _tot("hutbord", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "het is stil"):
		var r: Regie = h.regie
		_tik_op("toeter")
		if await _wil("baa_los"):
			zinnen.clear()
			var begon := tijd
			if await _wacht(func() -> bool: return r.toeter_in_beeld() == null, "hij gaat vanzelf weg"):
				waar(tijd - begon > 15.0, "maar niet te vlug: %.0f tellen" % (tijd - begon))
				await _wacht(func() -> bool: return "hint_rana_weet_het" in zinnen, "en dan helpt Stip")
		await _tot("geheim")
	await _eind()

## Stip vertelt over het roepbord, en het kind tikt op de toeter. Dan komt hij er niet voor staan. Wacht het verhaal weer, dan mag het meteen.
func test_tikken_op_de_toeter_terwijl_stip_praat() -> void:
	await _vanaf_stuk("geheim")
	if await _wacht(func() -> bool: return h.regie._spreekt == "dit_is_het_roepbord", "Stip praat"):
		var r: Regie = h.regie
		var getikt := []
		r.wereld.getikt.connect(func(id: String) -> void: getikt.append(id))
		_vaart(1.0)
		_tik_op("toeter")
		await _s(0.4)
		gelijk(getikt, ["toeter"], "de tik kwam aan")
		gelijk([r.bordwerk()._toeter, r.les()], [null, false], "de toeter blijft waar hij is")
		_vaart(SNEL)
		if await _tot("wekken", "tik") and await _wacht(func() -> bool: return not r.bezig(), "het is stil"):
			_tik_op("toeter")
			if await _wil("baa_los"): _tik_midden(r.bordwerk()._toeter.get_node("toeter_klaar"))
			await _wacht(func() -> bool: return r.bordwerk()._toeter == null, "en weer weg")
		await _tot("roepbord")
	await _eind()

## Op een tablet steekt het bordje van de hut naast de toeter uit. Tikt het kind daarop terwijl het speelt, dan gaat de toeter weg en het verhaal verder.
func test_van_de_toeter_naar_het_bordje() -> void:
	_met_microfoon("goed")
	await _vanaf_stuk("hutbord", Vector2i(540, 720))
	if await _tot("hutbord", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "het is stil"):
		var r: Regie = h.regie
		_tik_op("toeter")
		if await _wil("baa_los"):
			_teken(r.vlak, "baa_los")
			await _s(0.4)
			var bordje: Rect2 = r.wereld.vlakken()["ding:hutbord"]
			var punt := Vector2(bordje.position.x + 8.0, bordje.get_center().y)
			waar(not r.bordwerk()._toeter.get_global_rect().has_point(punt), "daar ligt de toeter niet overheen")
			_tik(punt)
			var begon := tijd
			await _wacht(func() -> bool: return r.bordwerk()._toeter == null, "de toeter gaat weg")
			waar(tijd - begon < 3.5, "zodra het konijn bij het bordje is, en niet pas na een tijd: %.1f tellen" % (tijd - begon))
			await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "en het bord van de hut ligt onder de hand")
		await _tot("geheim")
	await _eind()

## Er klopt iemand onder het luik, en het kind speelt eerst nog op de toeter. Dat mag: zolang klopt Baba er niet doorheen. Een tik op het vinkje, en dan klopt hij weer.
func test_de_toeter_terwijl_baba_wacht() -> void:
	await _vanaf_stuk("baba")
	if await _tot("baba", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "het is stil"):
		var r: Regie = h.regie
		_tik_op("toeter")
		if await _wil("baa_los"):
			var klopt := [0]
			var hoor := func(naam: String, _db: float) -> void: if naam.begins_with("klop"): klopt[0] += 1
			Geluid.begint.connect(hoor)
			await _s(9.0)
			gelijk(klopt[0], 0, "zolang het kind speelt klopt er niemand")
			_tik_midden(r.bordwerk()._toeter.get_node("toeter_klaar"))
			await _wacht(func() -> bool: return klopt[0] > 0, "en dan klopt Baba weer")
			Geluid.begint.disconnect(hoor)
		await _tot("thee")
	await _eind()

func test_rana_achter_haar_laken() -> void:
	await _vanaf_stuk("bootje")
	if await _tot("bootje", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "het is stil"):
		var r: Regie = h.regie
		_vaart(2.0)
		_tik_op("hut")
		if await _wacht(func() -> bool: return not r.wereld.dier("rana").visible, "Rana duikt weg"):
			waar(_hangt(r, func(k: Node) -> bool: return k is Kijkgat.Stuk and k.naam == "rana/oren"), "alleen haar oren steken erboven uit")
			await _wacht(func() -> bool: return r.wereld.dier("rana").visible, "en daar is ze weer")
			await _s(0.5)
			waar(not _hangt(r, func(_k: Node) -> bool: return true), "zonder losse oren")
		_vaart(SNEL)
		await _tot("nog_een_bootje")
	await _eind()

## Het kind leest het grote bord van het roepbord. Het konijn en Rana staan eronder, met hun hoofd in beeld: van dichtbij zat het konijn met zijn kop achter het bord.
func test_niemand_achter_het_bord_van_baba() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		await _vanaf_stuk("roepbord", maat)
		var r: Regie = h.regie
		if await _wacht(func() -> bool: return r._spreekt == "die_ken_je_allemaal", "Stip zegt dat je het kent"):
			await _s(0.3)
			await _wacht(func() -> bool: return not r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()), "iedereen staat stil")
			for wie: String in ["speler", "rana"]:
				var kop: float = r.wereld.op_scherm(r.wereld.dier(wie).vlak().position).y
				waar(kop > r.bord.get_global_rect().end.y - 6.0, "%s: de kop van %s is te zien: %.0f, en het bord houdt op bij %.0f" % [maat, wie, kop, r.bord.get_global_rect().end.y])
		await _eind()

## Geeft het bordje van de hut licht, dan leest het zichzelf voor bij een tik: de letters, de stukjes, en Rana's naam. Zo vaak als het kind wil, en het verhaal wacht.
func test_het_bordje_leest_zichzelf_voor() -> void:
	await _vanaf_stuk("wekken")
	if await _tot("wekken", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "het is stil"):
		var r: Regie = h.regie
		for keer in 2:
			stemmen.clear()
			_tik_op("hutbord")
			if not await _wacht(func() -> bool: return r.bord != null, "het bord komt"): break
			await _wacht(func() -> bool: return r.bord == null, "en gaat weer weg")
			gelijk(stemmen, ["ar/naam_raa", "ar/naam_noen", "ar/naam_alif", "ar/stuk_ra", "ar/stuk_naa", "ar/woord_ranaa"], "wat het kind hoort")
			gelijk(r._wacht, {"soort": "tik", "wat": "roepbord"}, "het verhaal wacht nog op het roepbord")
		await _tot("roepbord")
	await _eind()

## Een tik op de kussens, en Rana duikt nog eens. Daarna staat ze er weer.
func test_nog_een_duik() -> void:
	await _vanaf_stuk("wekken")
	if await _tot("wekken", "tik") and await _wacht(func() -> bool: return not h.regie.bezig(), "het is stil"):
		var r: Regie = h.regie
		_vaart(3.0)
		_tik(r.wereld.op_scherm(Vector2(33, 284)))
		if await _wacht(func() -> bool: return r.wereld.dier("rana") == null, "Rana duikt"):
			await _wacht(func() -> bool: return r.wereld.toneel().get_children().any(func(n: Node) -> bool: return n is Kijkgat.Stuk and n.naam == "rana/kussens"), "haar kop komt eruit")
			await _wacht(func() -> bool: return r.wereld.dier("rana") != null and r.wereld.dier("rana")._zat.is_empty(), "en daar staat ze weer")
			gelijk(r.wereld.dier("rana").voet(), Vector2(64, 300), "op haar eigen plek")
		_vaart(SNEL)
		await _tot("roepbord")
	await _eind()
