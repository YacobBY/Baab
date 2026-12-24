# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Een kind dat alles door elkaar doet, nu in echte tijd en met een echte vinger: het tikt terwijl er iets vliegt, loopt weg terwijl Stip praat, en gaat weg terwijl er een
## plek komt. Drie minuten in het spel per kind, en daarna doet het wat het verhaal vraagt: dan komt het er altijd uit.

const Nep := preload("res://tests/nep/nepplekken.gd")
var lot := RandomNumberGenerator.new()

func _zwerf(zaad: int, oor: String, maat: Vector2i) -> void:
	lot.seed = zaad
	Hoofd.boek = {2: "res://tests/nep/hoofdstuk2.gd"}
	if oor != "geen": _met_microfoon(oor)
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	h.speel(2)
	var straks := 0.0
	var deed: Array[String] = []
	var laatst := Time.get_ticks_msec() + GENOEG
	while Time.get_ticks_msec() < laatst:
		await _beeld()
		var r: Regie = h.regie
		if r == null or not is_instance_valid(r) or r.paneel == null or h._wisselt or h.scherm != r.wereld: continue
		if r._stap == "klaar": break
		if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
		if tijd < straks: continue
		straks = tijd + lot.randf_range(0.1, 2.5)
		var zomaar := tijd < 180.0 and lot.randf() < 0.75
		if zomaar and lot.randf() < 0.04:
			deed.append("weg en terug")
			for i in 2: h.terug()
			await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
			h.speel(2)
			continue
		var v: Dictionary = r.wereld.vlakken()
		var wat := str(r._wacht["wat"])
		var k: String = v.keys()[lot.randi() % v.size()] if zomaar else (wat if ":" in wat else "ding:" + wat) if r._wacht["soort"] == "tik" else ""
		if zomaar and lot.randf() < 0.2: k = "kop"
		deed.append(k)
		if k == "kop": _tik_midden(r.paneel.hoofd)
		elif v.has(k): _tik(r.wereld.get_global_transform() * v[k].get_center())
	if h.regie._stap != "klaar": fout("zaad %d (%s, %s) komt er niet uit: %s op %s; het laatst: %s" % [zaad, oor, maat, h.regie.stand(), h.regie.reis.plek, deed.slice(-10)])
	else: await _wacht(func() -> bool: return h.regie._boven.get_node_or_null("slot/verder") != null, "de knoppen aan het eind")
	await _eind()
	Hoofd.boek = {}
	Nep.ruim_op()

func test_met_een_stem() -> void: await _zwerf(1, "goed", Vector2i(360, 640))
func test_stil() -> void: await _zwerf(2, "stil", Vector2i(360, 640))
func test_zonder_microfoon_op_een_tablet() -> void: await _zwerf(3, "geen", Vector2i(540, 720))
