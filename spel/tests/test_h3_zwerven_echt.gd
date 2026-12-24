# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Een kind dat in hoofdstukje 3 alles door elkaar doet, in echte tijd en met een echte vinger: het tikt terwijl Rana glijdt, loopt weg terwijl Baba praat, en gaat uit het
## spel terwijl er een bootje vaart. Drie minuten in het spel per kind, en daarna doet het wat het verhaal vraagt: dan komt het er altijd uit.

var lot := RandomNumberGenerator.new()

func _zwerf(zaad: int, oor: String, maat: Vector2i) -> void:
	lot.seed = zaad
	if oor != "geen": _met_microfoon(oor)
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	h.speel(3)
	var straks := 0.0
	var deed: Array[String] = []
	var laatst := Time.get_ticks_msec() + GENOEG * 2
	while Time.get_ticks_msec() < laatst:
		await _beeld()
		var r: Regie = h.regie
		if r == null or not is_instance_valid(r) or r.paneel == null or h._wisselt or h.scherm != r.wereld: continue
		if r._stap == "klaar": break
		if r.wereld.dieren().size() > 4: fout("meer dan twee dieren naast jou en Stip op %s: %s" % [r.reis.plek, r.wereld.dieren().keys()])
		if r._wacht["soort"] == "schrijf" and r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
		if tijd < straks: continue
		straks = tijd + lot.randf_range(0.1, 2.5)
		var zomaar := tijd < 180.0 and lot.randf() < 0.75
		if zomaar and lot.randf() < 0.03:
			deed.append("weg en terug")
			for i in 2: h.terug()
			await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
			h.speel(3)
			continue
		var v: Dictionary = r.wereld.vlakken()
		var wat := str(r._wacht["wat"])
		var k: String = v.keys()[lot.randi() % v.size()] if zomaar else (wat if ":" in wat else "ding:" + wat) if r._wacht["soort"] == "tik" else ""
		if zomaar and lot.randf() < 0.15: k = "kop"
		deed.append(k)
		if k == "kop": _tik_midden(r.paneel.hoofd)
		elif k == "ding:leuning" and zomaar: _tik(r.wereld.get_global_transform() * r.wereld.op_scherm(Vector2(187, 142)))      # op het hout zelf
		elif v.has(k): _tik(r.wereld.get_global_transform() * v[k].get_center())
	if h.regie._stap != "klaar": fout("zaad %d (%s, %s) komt er niet uit: %s op %s; het laatst: %s" % [zaad, oor, maat, h.regie.stand(), h.regie.reis.plek, deed.slice(-10)])
	else: await _wacht(func() -> bool: return h.regie._boven.get_node_or_null("slot/verder") != null, "de knoppen aan het eind")
	await _eind()

func test_met_een_stem() -> void: await _zwerf(1, "goed", Vector2i(360, 640))
func test_zonder_microfoon_op_een_tablet() -> void: await _zwerf(3, "geen", Vector2i(540, 720))
