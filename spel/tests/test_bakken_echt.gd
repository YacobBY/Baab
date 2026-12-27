# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Letterbroden bakken in echte tijd, met een echte vinger op het glas: de tijden van de oven, tikken midden in een letter, te vroeg en te laat, en een kind dat niets doet.

const ZES := [["beer", "baa"], ["noera", "daal"], ["goudsmid", "noen"], ["baba", "raa"], ["yara", "sien"], ["wasbeer", "choebz", true]]
var r: Regie

func _in_de_winkel(vlaggen := {}, snel := 4.0) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}.merged(vlaggen))
	r = load("res://kern/regie.gd").new()
	r.nummer = 24
	h.regie = r
	h.add_child(r)
	Staat.begin_van(24)
	await r.begin("bakkerij", {"staplek": "speler"})
	zinnen.clear()
	_vaart(snel)

func _start(f: Callable) -> Array:
	var uit := [null, false]
	var loop := func() -> void:
		uit[0] = await f.call()
		uit[1] = true
	loop.call()
	return uit

func _spel() -> Bakken: return r._zee_("bakken")
func _winkel() -> BakVlak: return _spel().vlak
func _tik_oven(i := 0) -> void: _tik(_winkel().global_position + _winkel().deur_vlak(i).get_center() * PixelVak.PX)

## Schrijft de letter die er nu ligt helemaal.
func _maak_af(wat: String) -> void:
	await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r._wacht["soort"] == "schrijf" and r.vlak.teken.begins_with(wat) and r.vlak._fase == "schrijft", "het deeg voor " + wat)
	var v := r.vlak
	await _wacht(func() -> bool:
		if not is_instance_valid(v) or r.vlak != v or v._fase in ["goud", "af"]: return true
		_schrijf(v)
		return false, wat + " staat in het deeg")

## Een tik op de oven midden in een letter: het brood gaat naar zijn klant, en wat er al in het deeg staat blijft staan.
func test_de_oven_wist_de_letter_niet() -> void:
	await _in_de_winkel()
	var geleverd: Array = []
	_start(r.bakken.bind({"bestellingen": ZES.slice(0, 2), "opening": false}))
	_winkel().bezorgd.connect(func(b: Dictionary) -> void: geleverd.append(b["klant"]["wie"]))
	await _maak_af("baa")
	await _wacht(func() -> bool: return _winkel().ovens[0]["stand"] == "bakt", "Baa gaat vanzelf de oven in")
	var begon := tijd
	await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r._wacht["wat"] == "daal" and r.vlak._fase == "schrijft", "er ligt alweer nieuw deeg")
	var v := r.vlak
	_pen_neer(v, v._punt[0])
	for i in v._punt.size() / 2: _pen_naar(v, v._punt[i])
	_pen_op(v)
	var stond := v._lijnen.duplicate(true)
	waar(stond.size() > 0, "de halve Daal staat er")
	await _wacht(func() -> bool: return _winkel().klaar_vak() == 0, "ting")
	waar(absf(tijd - begon - BakVlak.BAKTIJD) < 1.0, "vijftien tellen: %.1f" % (tijd - begon))
	_tik_oven()
	await _wacht(func() -> bool: return not geleverd.is_empty(), "de beer heeft zijn brood")
	gelijk(geleverd, ["beer"], "op tijd")
	waar(is_instance_valid(v) and r.vlak == v, "het deeg ligt er nog")
	waar("hoor_je_de_bel" in zinnen, "Stip zei wat de bel is")
	await _eind()

## Staat de letter er op een klein restje na, dan is een tik op dat restje genoeg (ui/tekenvlak.gd). Een tik op de oven is geen tik op het restje: de letter blijft precies zoals hij stond.
func test_een_tik_op_de_oven_maakt_het_restje_niet_af() -> void:
	await _in_de_winkel()
	_start(r.bakken.bind({"bestellingen": ZES.slice(0, 2), "opening": false}))
	await _maak_af("baa")
	await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r._wacht["wat"] == "daal" and r.vlak._fase == "schrijft", "er ligt alweer nieuw deeg")
	var v := r.vlak
	_pen_neer(v, v._punt[0])
	for p: Vector2 in v._punt:
		if v._raak.count(1) >= 0.8 * v._raak.size(): break
		_pen_naar(v, p)
	_pen_op(v)
	var vol := v._raak.count(1)
	waar(v._een_restje() and not v._romp, "er mist nog een restje: %d van %d" % [vol, v._raak.size()])
	for keer in 3:
		_tik_oven()
		await _beeld()
		gelijk([v._raak.count(1), v._romp, v._fase, r.vlak == v], [vol, false, "schrijft", true], "tik %d op de oven: de letter staat er nog net zo" % (keer + 1))
	_tik(v.global_position + v._punt[v.beurt().x])
	await _wacht(func() -> bool: return not is_instance_valid(v) or v._romp or v._fase != "schrijft", "en een tik op het restje zelf maakt hem af")
	await _eind()

## Wie de bel al kent: te vroeg is een wolkje en «Nog even!», en na vijf tellen wordt het brood donker. De klant blijft staan, en zijn letter staat nu al in het deeg.
func test_te_vroeg_en_te_laat() -> void:
	await _in_de_winkel({"bakken_bel": true})
	Staat.schreef("baa", "hoofd")                           # Baa kent het uit het hoofd: dan ligt er een leeg stuk deeg
	_start(r.bakken.bind({"bestellingen": ZES.slice(0, 1), "opening": false}))
	var donker: Array = []
	_winkel().donker.connect(func(b: Dictionary) -> void: donker.append(tijd))
	await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak.hulp == "hoofd", "eerst uit het hoofd")
	await _maak_af("baa")
	await _wacht(func() -> bool: return _winkel().ovens[0]["stand"] == "bakt", "Baa gaat de oven in")
	var bolletjes := _winkel().bolletjes
	await _s(1.0)
	_tik_oven()
	await _wacht(func() -> bool: return "nog_even" in zinnen, "nog even")
	gelijk(_winkel().ovens[0]["stand"], "bakt", "en het bakt gewoon door")
	await _wacht(func() -> bool: return _winkel().klaar_vak() == 0, "ting")
	var klaar := tijd
	await _wacht(func() -> bool: return not donker.is_empty(), "het wordt donker")
	waar(absf(donker[0] - klaar - BakVlak.KLAARTIJD) < 0.6, "na vijf tellen: %.1f" % (donker[0] - klaar))
	gelijk(_winkel().klanten.map(func(k: Dictionary) -> String: return k["stand"]), ["wacht"], "de beer blijft gewoon staan")
	await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r._wacht["wat"] == "baa", "dezelfde letter nog eens")
	gelijk([r.vlak.hulp, _winkel().bolletjes], ["gleuf", bolletjes], "hij staat er al, en het kost geen bolletje")
	await _wacht(func() -> bool: return "die_is_voor_nabil" in zinnen, "die is voor Nabil")
	await _eind()

## Het allereerste brood wacht op het kind. Zonder haast wacht elk brood, ook als het kind de bel al kent.
func test_wat_niet_donker_wordt() -> void:
	for zonder: bool in [false, true]:
		await _in_de_winkel({"bakken_bel": zonder})
		if zonder: Staat.stel_in("haast", false)
		_start(r.bakken.bind({"bestellingen": ZES.slice(0, 2), "opening": false}))
		var donker := [0]
		_winkel().donker.connect(func(_b: Dictionary) -> void: donker[0] += 1)
		await _maak_af("baa")
		await _wacht(func() -> bool: return _winkel().klaar_vak() == 0, "ting")
		for k in 3:                                          # het kind is er nog, maar doet niets met de oven
			await _s(BakVlak.KLAARTIJD * 0.8)
			_tik(_winkel().global_position + Vector2(_winkel().size.x * 0.6, _winkel().tafel_y() * PixelVak.PX - 6.0))
		gelijk([donker[0], _winkel().klaar_vak()], [0, 0], "%s: het ligt er nog, goudbruin" % ("zonder haast" if zonder else "het eerste brood"))
		_tik_oven()
		await _wacht(func() -> bool: return _winkel().klaar_vak() < 0, "en nu gaat het naar de klant")
		await _eind()

## Tikt het kind op een bordje, dan zegt de letter zijn naam; en midden in een woord leest het hele bordje zich voor, en komt het deeg terug zoals het was.
func test_het_bordje() -> void:
	await _in_de_winkel({"bakken_bel": true})
	_start(r.bakken.bind({"bestellingen": [["yara", "choebz", true]], "opening": false}))
	await _wacht(func() -> bool: return _winkel().wenk == "bordje", "tik maar op het bordje")
	await _wacht(func() -> bool: return "een_heel_woord" in zinnen, "Stip zegt het")
	var bordje: Rect2 = _winkel().vlakken()["ding:bordje"]
	_tik(bordje.get_center())
	await _wacht(func() -> bool: return _spel()._leest, "het leest zichzelf voor")
	await _wacht(func() -> bool: return not _spel()._leest, "en is uit")
	for id: String in ["naam_chaa", "naam_baa", "naam_zaaj", "woord_choebz"]: waar("ar/" + id in stemmen, id + " klonk")
	await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r._wacht["wat"] == "chaa" and r.vlak._fase == "schrijft", "het deeg")
	var v := r.vlak
	_tik(_winkel().vlakken()["bak:klant0"].get_center())
	await _wacht(func() -> bool: return _spel()._leest, "nog een tik, en het leest weer")
	waar(not v.visible, "het deeg is even weg")
	await _wacht(func() -> bool: return not _spel()._leest, "en weer uit")
	waar(is_instance_valid(v) and r.vlak == v and v.visible, "en het ligt er weer")
	await _eind()

## In de echte bakkerij: is hoofdstukje 24 een keer uit, dan begint het met een tik op de oven. Het verhaal wacht intussen gewoon, en met het vinkje ben je er weer uit.
func test_in_de_bakkerij() -> void:
	for uit: bool in [false, true]:
		await _begin({"kent_stip": true, "weet_van_stip": true})
		Staat.gegevens["klaar"] = [24] if uit else []
		Staat.gegevens["gebleven"] = {"hoofdstuk": 24, "tot": "fff", "tas": Staat.BEGIN[24]["tas"], "thuis": Staat.BEGIN[24]["thuis"], "af": ["begin", "dhaal", "lekker", "strooien", "fff"], "plek": "bakkerij"}
		h.speel(24)
		await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "hoofdstukje 24")
		r = h.regie
		await _tot("kist", "tik")
		await _wacht(func() -> bool: return r._spreekt == "" and r.wachten.wacht_nu, "het verhaal wacht op de kist")
		_tik_op("oven")
		await _s(1.5)
		gelijk(is_instance_valid(r.groot) and r.groot is BakVlak, uit, "de winkel gaat %s open" % ("" if uit else "nog niet"))
		if uit:
			(_winkel().get_node("bakken_klaar") as Button).pressed.emit()
			await _wacht(func() -> bool: return r.groot == null, "en weer dicht")
			gelijk([r._wacht["soort"], r.wachten.wacht_nu], ["tik", true], "het verhaal wacht nog steeds op de kist")
		await _eind()
