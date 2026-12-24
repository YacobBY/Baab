# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Hetzelfde kind in echte tijd en met een echte vinger: het loopt weg terwijl het mag roepen, terwijl er lichtjes vliegen, en terwijl het tekenvlak in de lucht ligt. Een tablet
## draait ook nog. (Zie test_samen_roepen.gd.)

var lot := RandomNumberGenerator.new()

func _zwerf(zaad: int, oor: String, maat: Vector2i) -> void:
	zaad += int(OS.get_environment("ZAAD"))
	lot.seed = zaad
	seed(zaad)
	Hoofd.boek = {2: "res://tests/roepboek.gd"}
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
		if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak) and lot.randf() < 0.6: _schrijf(r.vlak)
		if tijd < straks: continue
		straks = tijd + lot.randf_range(0.1, 2.5)
		var zomaar := tijd < 180.0 and lot.randf() < 0.75
		if zomaar and lot.randf() < 0.04:
			deed.append("weg en terug")
			for i in 2: h.terug()
			await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
			h.speel(2)
			continue
		if zomaar and lot.randf() < 0.05 and maat.x > 400:
			deed.append("draait")
			boom().root.content_scale_size = Vector2i(boom().root.content_scale_size.y, boom().root.content_scale_size.x)
			continue
		var v: Dictionary = r.wereld.vlakken()
		var wat := str(r._wacht["wat"])
		var k: String = v.keys()[lot.randi() % v.size()] if zomaar else (wat if ":" in wat else "ding:" + wat) if r._wacht["soort"] == "tik" else ""
		if zomaar and lot.randf() < 0.2: k = "kop"
		deed.append(k)
		if k == "kop": _tik_midden(r.paneel.hoofd)
		elif v.has(k): _tik(r.wereld.get_global_transform() * v[k].get_center())
	if h.regie._stap != "klaar": fout("zaad %d (%s, %s) komt er niet uit: %s op %s; het laatst: %s" % [zaad, oor, maat, h.regie.stand(), h.regie.reis.plek, deed.slice(-10)])
	await _eind()
	Hoofd.boek = {}

func test_met_een_stem() -> void: await _zwerf(11, "goed", Vector2i(360, 640))
func test_een_andere_stem() -> void: await _zwerf(12, "stem", Vector2i(360, 640))
func test_stil() -> void: await _zwerf(13, "stil", Vector2i(360, 640))
func test_zonder_microfoon_op_een_tablet() -> void: await _zwerf(14, "geen", Vector2i(540, 720))
