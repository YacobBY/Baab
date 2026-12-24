# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Een kind en zijn broertje, door het hele spel, in echte tijd en met echte vingers: ze tikken op alles wat er te zien is, twee keer vlak na elkaar en soms met twee vingers tegelijk, springen
## van raampje naar raampje, gaan weg en komen terug, draaien het toestel, en de microfoon valt weg of komt erbij. Daarna doet er een wat het verhaal vraagt, en dan komt het hoofdstukje af.
## (test_heel_spel.gd doet het zonder wachten, en laadt de bladzijde ook opnieuw.)

const MATEN: Array[Vector2i] = [Vector2i(360, 640), Vector2i(360, 780), Vector2i(480, 640), Vector2i(540, 720), Vector2i(320, 640)]
const HANGT_S := 240.0                 ## zo lang mag er niets veranderen

var lot := RandomNumberGenerator.new()
var deed: Array[String] = []

func _op_knop(knoppen: Dictionary, naam: String, vinger := 1) -> void:
	var v: Array = knoppen[naam]
	var p := Vector2(v[0] + v[2] * lot.randf_range(0.2, 0.8), v[1] + v[3] * lot.randf_range(0.2, 0.8))
	deed.append(naam)
	if vinger == 1: return _tik(p)
	_vinger(vinger, p, true)
	_vinger(vinger, p, false)

## Het verhaal dat nu loopt, als het er al staat.
func _verhaal() -> Regie: return h.regie if h.regie != null and is_instance_valid(h.regie) and not h.regie.gestopt and h.regie.paneel != null else null

func _schrijft(r: Regie) -> void: if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)

## Wat het verhaal nu van het kind wil, als knop; "" = niets om op te tikken.
func _wil(r: Regie, knoppen: Dictionary) -> String:
	if knoppen.has("toeter_klaar"): return "toeter_klaar"      # het speelde met de toeter
	var wat := str(r._wacht["wat"]) if r != null and r._wacht["soort"] == "tik" else ""
	if wat != "" and not ":" in wat: wat = "ding:" + wat
	return wat if knoppen.has(wat) else ""

func _speelt(zaad: int, duur: float) -> void:
	lot.seed = zaad
	seed(zaad)
	_oor = Oor.get_script()
	Oor.set_script(load("res://tests/kind_oor.gd"))
	await _begin({"kent_stip": true}, MATEN[lot.randi() % MATEN.size()])
	Staat.gegevens.merge({"klaar": [1, 2, 3, 4], "hoofdstuk": 5}, true)
	h.ga("titel")
	await _wacht(func() -> bool: return not h._wisselt, "de deur")
	tijd = 0.0
	var straks := 0.0
	var draait := lot.randf_range(10.0, 40.0)
	var was := ""
	var sinds := 0.0
	while tijd < duur:
		await _beeld()
		Oor.daarna = ["goed", "goed", "stem", "stil"][lot.randi() % 4]
		if tijd > draait:
			draait = tijd + lot.randf_range(4.0, 60.0)
			_vp.size = MATEN[lot.randi() % MATEN.size()]
			deed.append("draait")
		var r := _verhaal()
		if r != null and lot.randf() < 0.7: _schrijft(r)
		if tijd < straks: continue
		straks = tijd + lot.randf_range(0.05, 2.5)
		var s := h.stand()
		var nu := str([s["scherm"], s["blad"], s.get("verhaal", {})])
		if nu != was: sinds = tijd
		was = nu
		if tijd - sinds > HANGT_S:
			fout("zaad %d: er verandert niets meer: %s; het laatst: %s" % [zaad, nu, deed.slice(-12)])
			break
		var knoppen: Dictionary = s["knoppen"]
		var kans := lot.randf()
		if kans < 0.03:
			deed.append("terug")
			for i in 1 + lot.randi() % 2:
				h.terug()
				await _s(0.3)
		elif kans < 0.05:
			Oor.mag = not Oor.mag
			Oor.stop()
			Oor.toestand.emit("klaar" if Oor.mag else "geen")
			deed.append("microfoon " + ("erbij" if Oor.mag else "weg"))
		elif kans < 0.1: _tik(Vector2(lot.randf(), lot.randf()) * Vector2(_vp.size))      # zomaar op het glas
		else:
			var namen := knoppen.keys().filter(func(q: String) -> bool: return not q.begins_with("pen_"))
			if namen.is_empty(): continue
			var wil := _wil(r, knoppen)
			var k: String = wil if wil != "" and lot.randf() < 0.5 else namen[lot.randi() % namen.size()]
			if k == "opnieuw": continue                      # dat doet een groot mens
			_op_knop(knoppen, k)
			if kans > 0.8: _op_knop(knoppen, k)
			elif kans > 0.72: _op_knop(knoppen, namen[lot.randi() % namen.size()], 3)
	while h.blad() != null:                                  # en nu een kind dat doet wat het verhaal vraagt
		h.terug()
		await _s(0.5)
	Oor.mag = true
	Oor.daarna = "goed"
	Oor.toestand.emit("klaar")
	if h.regie == null: h.speel(4)
	await _wacht(func() -> bool: return _verhaal() != null or h.naam == "kijkje", "het verhaal")
	var laatst := Time.get_ticks_msec() + GENOEG
	var af := func() -> bool: return h.naam == "kijkje" or _verhaal() == null or _verhaal()._stap == "klaar"
	while not af.call() and Time.get_ticks_msec() < laatst:
		await _beeld()
		if af.call(): break
		_schrijft(_verhaal())
		if tijd < straks or h._wisselt: continue
		straks = tijd + 3.0
		var knoppen: Dictionary = h.stand()["knoppen"]
		if _wil(_verhaal(), knoppen) != "": _op_knop(knoppen, _wil(_verhaal(), knoppen))
	waar(af.call(), "zaad %d: daarna komt het hoofdstukje af: %s; het laatst: %s" % [zaad, h.regie.stand() if _verhaal() != null else h.naam, deed.slice(-12)])
	await _eind()

func test_een_kind() -> void: await _speelt(11, 260.0)
func test_een_ander_kind() -> void: await _speelt(24, 260.0)
