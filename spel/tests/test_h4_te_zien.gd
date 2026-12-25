# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Echt
## Wie er op het dak staat is ook te zien: niemand met zijn kop achter een bord, een letter of een ander. En iedereen kijkt naar wat er gebeurt.

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 780), Vector2i(480, 640), Vector2i(540, 720)]
const GEZICHT := {"speler": [0.38, 0.72], "rana": [0.25, 0.7]}      ## van zijn plaat, van boven af: zonder de oren

func _gezicht(wie: String) -> Rect2:
	var v := _vak(wie)
	return Rect2(v.position + Vector2(0.0, v.size.y * GEZICHT[wie][0]), Vector2(v.size.x, v.size.y * (GEZICHT[wie][1] - GEZICHT[wie][0])))

## Waar iemand op het scherm te zien is. `deel` = alleen zijn bovenste stuk.
func _vak(wie: String, deel := 1.0) -> Rect2:
	var w: Scherm = h.regie.wereld
	var v: Rect2 = w.dier(wie).vlak()
	return Rect2(w.op_scherm(v.position), v.size * Vector2(1.0, deel) * w.maat())

## Zoveel van a ligt er onder b.
func _onder(a: Rect2, b: Rect2) -> float: return a.intersection(b).get_area() / a.get_area()

## Het kind leest een bord. Rana en het konijn staan onder de plank van Stip, helemaal in beeld.
func test_niemand_achter_het_bord_dat_het_kind_leest() -> void:
	for maat in MATEN:
		for q: Array in [["hutbord", "ranaa"], ["roepbord", "baabaa"]]:
			_met_microfoon("goed")
			await _vanaf_stuk(q[0], maat)
			var r: Regie = h.regie
			var gezien := [0]
			await _tot("geheim" if q[0] == "hutbord" else "baba", "", func(_r: Regie) -> void:
				if gezien[0] > 0 or r._wacht != {"soort": "roep", "wat": q[1]} or r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()): return
				gezien[0] += 1
				var plank: float = r.plank.position.y                                  # daarboven huppelt Stip heen en weer
				for wie: String in ["speler", "rana"]:
					waar(_gezicht(wie).position.y >= plank + 6.0, "%s, %s: het gezicht van %s is te zien, onder de plank (%.0f): %s" % [q[1], maat, wie, plank, _gezicht(wie)])
					waar(_vak(wie).end.y <= r.paneel.position.y + 6.0 and _vak(wie).position.x >= 0.0 and _vak(wie).end.x <= maat.x, "%s, %s: %s staat in beeld: %s, de balk begint bij %.0f" % [q[1], maat, wie, _vak(wie), r.paneel.position.y]))
			gelijk(gezien[0], 1, "%s, %s: er werd gelezen terwijl iedereen stilstond" % [q[1], maat])
			await _eind()

## De grote letter van de tas ligt niet over het konijn, en Stip staat er niet half achter: die doet een stap opzij.
func test_de_grote_letter_laat_iedereen_zien() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		await _vanaf_stuk("geheim", maat)                    # dan staat Stip waar ze het roepbord net aanwees
		var gezien := [0]
		await _tot("roepbord", "", func(r: Regie) -> void:
			if r._wacht["soort"] != "roep" or r.figuur == null or not r.figuur.visible or r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()): return
			gezien[0] += 1
			var f := r.figuur
			var letter := Rect2(r.wereld.op_scherm(f.position) + f.vlak().position, f.vlak().size)
			for wie: String in ["speler", "maatje"]: if _onder(_vak(wie), letter) > 0.05: fout("%s: %s ligt over %s (%.2f)" % [maat, f.letter, wie, _onder(_vak(wie), letter)])
			waar(Rect2(-8.0, 0.0, maat.x + 16.0, r.paneel.position.y).encloses(_vak("speler", 0.8)), "%s: het konijn staat in beeld: %s" % [maat, _vak("speler")]))
		waar(gezien[0] > 0, "%s: er stond een letter" % maat)
		await _eind()

## Nabils slurf komt achter hen over de rand: Stip en het konijn kijken om, en niet naar ons.
func test_ze_kijken_naar_de_slurf() -> void:
	_met_microfoon("goed")
	await _vanaf_stuk("bootje")
	if await _tot("bootje", "schrijf"):
		await _wacht(func() -> bool:
			if h.regie.vlak != null and is_instance_valid(h.regie.vlak): _schrijf(h.regie.vlak)
			return h.regie._spreekt == "nabil_knijpers", "Nabil praat")
		gelijk(["speler", "maatje"].map(func(wie: String) -> bool: return h.regie.wereld.dier(wie).kijkt in [1, 2]), [true, true], "ze kijken over de rand")
	await _eind()

## Dit stuk van het dak (kunstpixels), op het scherm.
func _hier(r: Regie, px: Rect2) -> Rect2: return Rect2(r.wereld.op_scherm(px.position), px.size * r.wereld.maat())

func _alles_staat_stil(r: Regie) -> bool:
	return not r.wereld.dieren().values().any(func(n: Node2D) -> bool: return n.loopt()) and absf(r.wereld._zoom.x - r.wereld._zoom.z) < 0.01

## Er klopt iemand onder het luik. Hij wacht tot het kind opendoet, en klopt af en toe nog eens. Van dichtbij zie je het luik helemaal, met niemand ervoor, en Stip en jij staan ernaast.
func test_het_luik_waar_iemand_klopt() -> void:
	for maat in MATEN:
		_met_microfoon("goed")
		await _vanaf_stuk("klopt", maat)
		var r: Regie = h.regie
		var klopt := [0]
		var hoor := func(naam: String, _db: float) -> void: if naam.begins_with("klop"): klopt[0] += 1
		Geluid.begint.connect(hoor)
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "luik"} and r._spreekt == "" and _alles_staat_stil(r), "het luik wacht op het kind"):
			gelijk([r.wereld._zoom.z, r.reis.dicht["werkplaats"]], [2.0, []], "%s: van dichtbij, en Rana roept niet meer dat er niemand weg mag" % maat)
			var was: int = klopt[0]
			var beeld := Rect2(0, 0, maat.x, r.paneel.position.y)
			var gat: Array = r.kade["luik"]["gat"]
			var luik := _hier(r, Rect2(gat[0], gat[1], gat[2], gat[3]).grow(3.0))
			waar(_onder(luik, beeld) > 0.95, "%s: het luik is in beeld: %s" % [maat, luik])
			for q: Array in [["speler", 0.0], ["maatje", 0.18], ["rana", 0.0]]: waar(_onder(luik, _vak(q[0])) <= q[1], "%s: %s staat er niet voor, op een oor van Stip na (%.2f)" % [maat, q[0], _onder(luik, _vak(q[0]))])
			for wie: String in ["speler", "maatje"]: waar(beeld.grow(16.0).encloses(_vak(wie)), "%s: %s is in beeld, op een stukje van zijn staart na: %s" % [maat, wie, _vak(wie)])
			await _s(6.0)
			waar(klopt[0] > was and not r.is_af("baba"), "%s: hij klopt nog eens, en wacht tot het kind opendoet (%d keer geklopt, en eerst %d)" % [maat, klopt[0], was])
			_tik_op("luik")
			await _wacht(func() -> bool: return r.wereld.ding("luik")["naam"] == "luik#open", "het luik gaat open")
		Geluid.begint.disconnect(hoor)
		await _eind()

func _glazen(r: Regie) -> Node2D:
	for n: Node in r.wereld.toneel().get_children(): if n.get("straal") != null and not n.is_queued_for_deletion(): return n
	return null

## Baba schenkt echt in: de glazen zijn eerst leeg, hij staat erbij met zijn theepot en een oog open, en als Stip ze telt zijn ze vol. Intussen staat niemand voor een ander, of voor het blad.
func test_baba_schenkt_thee() -> void:
	for maat in MATEN:
		await _vanaf_stuk("thee", maat)
		_vaart(4.0)
		var was: Array = []                                  # hoe vol de glazen waren
		if await _wacht(func() -> bool:
				if _glazen(h.regie) != null: was.append(_glazen(h.regie).vol.duplicate())
				return h.regie._spreekt == "twee_glazen", "Stip telt de glazen"):
			var r: Regie = h.regie
			waar(was.size() > 5 and was[0] == [0.0, 0.0] and was[-1][0] == 1.0, "ze lopen vol: %s ... %s" % [was.slice(0, 1), was.slice(-1)])
			gelijk([_glazen(r), r.wereld.ding("theeblad")["naam"], r.wereld.dier("baba").plaat, r.wereld.dier("baba").houding], [null, "theeblad", "baba@theepot", "kijk"], "vol, en Baba ziet wat hij doet")
			await _wacht(func() -> bool: return r._spreekt == "die_komt_later", "Taa kijkt")
			var allen := ["rana", "maatje", "speler", "baba"].map(func(wie: String) -> Rect2: return r.wereld.dier(wie).vlak().grow(-5.0))
			for i in 4: for j in i: waar(not allen[i].intersects(allen[j]), "%s: %s en %s staan los van elkaar" % [maat, i, j])
			for i in 4: waar(_onder(Rect2(100, 284, 26, 22), allen[i]) == 0.0, "%s: %d staat niet voor de glazen" % [maat, i])
			for wie: String in ["rana", "baba"]: waar(_vak(wie).position.x > -0.12 * _vak(wie).size.x and _vak(wie).get_center().x < maat.x and _vak(wie).position.y > 0.0, "%s: %s is in beeld, op een puntje van zijn staart na: %s" % [maat, wie, _vak(wie)])
			_vaart(SNEL)
			await _tot("donker")
		await _eind()

## Jij en Rana drinken samen, elk aan een kant van het blad: je ziet wie er drinkt, en hoe de glazen leger worden. Baba en Stip staan niet in de weg.
func test_samen_drinken() -> void:
	for maat in MATEN:
		await _vanaf_stuk("slok", maat)
		var r: Regie = h.regie
		var slokjes := [0]
		var hoor := func(naam: String, _db: float) -> void: if naam.begins_with("slok"): slokjes[0] += 1
		Geluid.begint.connect(hoor)
		if await _tot("slok", "tik") and await _wacht(func() -> bool: return _alles_staat_stil(r), "het blad staat klaar"):
			_tik_op("theeblad")
			_vaart(4.0)
			var vol: Array = []
			await _wacht(func() -> bool:
				if _glazen(r) != null: vol.append(_glazen(r).vol[0])
				return not vol.is_empty() and vol[-1] < 0.75, "de glazen worden leger")
			gelijk(vol[0], 1.0, "%s: ze waren vol" % maat)
			var speler: Node2D = r.wereld.dier("speler")
			var rana: Node2D = r.wereld.dier("rana")
			gelijk([speler.kijkt, rana.kijkt, speler.voet().x > 119.0, rana.voet().x < 107.0], [3, 0, true, true], "%s: jij aan de ene kant en Rana aan de andere, met jullie neus naar elkaar" % maat)
			for wie: String in ["maatje", "baba"]:
				var vak: Rect2 = r.wereld.dier(wie).vlak().grow(-4.0)
				waar(_onder(Rect2(100, 284, 26, 22), vak) == 0.0, "%s: %s staat niet voor de glazen: %s" % [maat, wie, vak])
				for drinkt: String in ["speler", "rana"]: waar(_onder(r.wereld.dier(drinkt).vlak().grow(-6.0), vak) < 0.12, "%s: en niet voor %s" % [maat, drinkt])
			for wie: String in ["speler", "rana"]: waar(Rect2(0, 0, maat.x, r.paneel.position.y).encloses(_vak(wie, 0.8)), "%s: %s is in beeld: %s" % [maat, wie, _vak(wie)])
			_vaart(SNEL)
			await _wacht(func() -> bool: return r.is_af("slok"), "en dan is de thee op")
			gelijk(slokjes[0], 2, "%s: twee slokjes" % maat)
		Geluid.begint.disconnect(hoor)
		await _eind()

## Het donker is gevallen, en Stip zegt haar laatste zin. Tikt het kind intussen op Baba, dan zegt hij niet nog eens dat de stad donker blijft: dat ging over het slot heen. En liep het
## konijn nog wat rond, dan staat het aan het eind weer op zijn plaats.
func test_het_laatste_woord_is_van_stip() -> void:
	await _vanaf_stuk("donker")
	if await _wacht(func() -> bool: return h.regie._spreekt == "dan_maken_wij_licht", "het laatste woord"):
		_vaart(2.0)
		_tik(h.regie.wereld.op_scherm(Vector2(120, 340)))
		_tik_op("dier:baba")
		await _tot("klaar")
		await _wacht(func() -> bool: return h.regie._boven.get_node_or_null("slot/verder") != null, "de knoppen aan het eind")
		gelijk(zinnen[-1], "dan_maken_wij_licht", "daarna zegt niemand meer iets")
		waar(h.regie.wereld.dier("speler").voet().distance_to(Vector2(188, 299)) < 4.0, "het konijn staat bij de anderen: %s" % h.regie.wereld.dier("speler").voet())
	await _eind()
