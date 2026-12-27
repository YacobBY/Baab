# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabellen "Waar je op kunt tikken", "Waar Stip op wijst" en "Als het anders loopt" bij hoofdstukje 2 in docs/VERHAAL-5.md: bij de brug, en op de berg.

var zei: Array[String] = []
var klonk: Array[String] = []
var stemmen: Array[String] = []
var bord := ""                         ## welk bord er naar je toe kwam
var _r: Regie

func _klinkt(naam: String, _db: float) -> void: klonk.append(naam)
func _op_stem(id: String) -> void: stemmen.append(id)

## Het hoofdstukje, op het moment dat het verhaal op deze taak wacht.
func _bij(taak: String) -> Hoofd:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(22)
	Staat.gegevens["gebleven"] = H22Stand.bij(taak)
	h.speel(22)
	await _tot_rust(h)
	_r = h.regie
	return h

## Een tik, en dan een poosje kijken: wat er gezegd wordt, en wat er klinkt.
func _tik(wat: String, beelden_n := 120) -> void:
	zei.clear()
	klonk.clear()
	stemmen.clear()
	Geluid.begint.connect(_klinkt)
	Geluid.stem_klaar.connect(_op_stem)
	var was := ""
	bord = ""
	_r._zei_bij.clear()
	waar(_r.wereld.vlakken().has(wat), "op %s kan het kind tikken" % wat)
	if _r.wereld.vlakken().has(wat): _r.wereld.tik(_r.wereld.vlakken()[wat].get_center())
	for i in beelden_n:
		await beelden()
		if _r._spreekt != was and _r._spreekt != "": zei.append(_r._spreekt)
		was = _r._spreekt
		if is_instance_valid(_r.bord): bord = _r.bord.woord
	Geluid.begint.disconnect(_klinkt)
	Geluid.stem_klaar.disconnect(_op_stem)

func _klinkt_er(wat: String) -> bool: return klonk.any(func(k: String) -> bool: return k.begins_with(wat))

## [waar op getikt wordt, wat er gezegd wordt, wat er klinkt, welk bord er komt]
func _alles(h: Hoofd, wacht_op: String, rij: Array) -> void:
	for q: Array in rij:
		await _tik(q[0], 200)
		gelijk([zei, bord], [q[1], q[3]], q[0])
		waar(q[2] == "" or _klinkt_er(q[2]), "%s klinkt: %s" % [q[0], klonk])
		gelijk(_r._wacht["wat"], wacht_op, "na %s wacht het verhaal nog steeds" % q[0])
	await _eind(h)

func test_voor_de_brug_ligt() -> void:
	var h := await _bij("bel")
	Geluid.laatste_klank = "naam_chaa"
	await _alles(h, "verrebel", [["ding:brug", ["die_staat_nog_omhoog"], "kettingen", ""], ["ding:brugbord", ["die_slapen_nog"], "brom", ""], ["ding:berg", ["naam_chaa", "naam_chaa"], "wind_berg", ""], ["ding:water", [], "plonsje", ""],
		["dier:rana", [], "mand_kraakt", ""], ["ding:paal", [], "tinkel", ""]])

## De mand is van Rana: ze duikt erin, en komt weer boven.
func test_rana_duikt() -> void:
	var h := await _bij("bel")
	_r.wereld.tik(_r.wereld.vlakken()["dier:rana"].get_center())
	await beelden(1)
	gelijk(_r.wereld.dier("rana").houding, "staart", "alleen haar staart")
	await beelden(40)
	gelijk(_r.wereld.dier("rana").houding, "", "en daar is ze weer")
	await _eind(h)

func test_als_de_brug_ligt() -> void:
	var h := await _bij("pad")
	await _alles(h, "hoopbord", [["ding:brug", [], "krak", ""], ["ding:brugbord", [], "", "djisr"]])

func test_met_de_hoopjes() -> void:
	var h := await _bij("boven")
	await _alles(h, "uitgang:berg", [["ding:padbord", [], "", "djabal"], ["ding:hoopje_1", [], "zand_schuift", ""], ["ding:hoopje_2", [], "zand_schuift", ""]])

func test_op_de_berg() -> void:
	var h := await _bij("mol")
	await _alles(h, "hoopje", [["ding:belbord", [], "", "djaras"], ["ding:stad", [], "hokje_open", ""], ["ding:fontein", [], "plonsje", ""], ["ding:toren", ["dat_raam_is_leeg"], "plop", ""]])

## "Waar Stip op wijst": de bel van ver en zijn hele top, de brug en zijn bord, het touw en de bel.
func test_waar_stip_op_wijst() -> void:
	for q: Array in [["bel", "ding:verrebel", "bel"], ["brug", "ding:brug", "brug"], ["brug", "ding:brugbord", "brug"]]:
		var h := await _bij(q[0])
		_r.wereld.tik(_r.wereld.vlakken()[q[1]].get_center())
		for i in 1500:
			await beelden()
			if _r.is_af(q[2]): break
			if _r._wacht["soort"] == "schrijf" and is_instance_valid(_r.vlak): _schrijf(_r.vlak)
		waar(_r.is_af(q[2]), "met een tik op %s gaat %s verder" % [q[1], q[0]])
		await _eind(h)
	for punt: String in ["touw", "bel"]:
		var h := await _bij("touw")
		var s: LuidSpel = _r.bel().spel
		var p: Vector2 = _r.wereld.op_scherm((s.touw_vlak(0) if punt == "touw" else s.bel_vlak(0)).get_center())
		waar(_r.bel().greep._has_point(p), "%s is vast te pakken" % punt)
		var e := InputEventScreenTouch.new()
		e.position = p
		for neer: bool in [true, false]:
			e.pressed = neer
			_r.bel().greep._gui_input(e)
			await beelden(2)
		for i in 1500:
			await beelden()
			if _r.is_af("touw"): break
		waar(_r.is_af("touw"), "met een trek aan %s begint het luiden, en het verhaal gaat verder" % punt)
		await _eind(h)

## Roept het kind eerst Raa, dan wordt die eerst goud, en zegt de berg hem na.
func test_eerst_raa() -> void:
	var h := await _bij("mand")
	Oor.antwoorden = [{"soort": "goed", "wie": "naam_raa"}]
	stemmen.clear()
	Geluid.stem_klaar.connect(_op_stem)
	_r.wereld.tik(_r.wereld.vlakken()["ding:broodmand"].get_center())
	var goud: Array = []
	for i in 2500:
		await beelden()
		var o: Variant = _r._opschriften.get("brug")
		if is_instance_valid(o): for k in 3: if o.is_wakker(k) and not k in goud: goud.append(k)
		if _r.is_af("letters"): break
	Geluid.stem_klaar.disconnect(_op_stem)
	gelijk(goud, [2, 1], "eerst Raa goud, dan Sien")
	gelijk([stemmen.count("ar/naam_raa"), stemmen.count("ar/naam_sien")], [3, 3], "elk een keer, en de berg twee keer: %s" % [stemmen])
	await _eind(h)
