# SPDX-License-Identifier: GPL-3.0-or-later
extends H8proef
## Schrijft het kind een lang bord, dan kijkt wie eromheen staat op, schrikt of juicht als er een letter landt (kern/regie/meekijkers.gd). In echte tijd, met een echte vinger.

const HOE := {"hulp": "pijlen", "kijkers": ["schrik", "op", "juich"]}
var r: Regie

## De kade met een lege regie, en deze dieren daar (kunstpixels).
func _toneel(maat: Vector2i, wie: Dictionary) -> void:
	await _begin({"kent_stip": true, "weet_van_stip": true}, maat)
	r = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 9
	await r.begin("kade", {"staplek": "speler"})
	Staat.gegevens["thuis"] = ["baa", "alif", "noen", "raa"]
	r.paneel.leg()
	for id: String in wie:
		r.zet(id, "speler")
		r.wereld.dier(id).zet_neer(Platen.van_plek(r.wereld.plek, wie[id]))
	zinnen.clear()

## Speelt tot `f` klaar is; het kind schrijft zodra het mag. `elke` ziet elk beeld. Geeft hoe lang het duurde.
func _speel_af(f: Callable, elke := Callable()) -> float:
	var klaar := [false]
	var begon := tijd
	var loop := func() -> void:
		await f.call()
		klaar[0] = true
	loop.call()
	var tot := Time.get_ticks_msec() + GENOEG
	while not klaar[0] and Time.get_ticks_msec() < tot:
		if elke.is_valid(): elke.call()
		if r.vlak != null and is_instance_valid(r.vlak) and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
		await _beeld()
	if not klaar[0]: _komt_niet("het eind")
	return tijd - begon

## Wie er nu over de rand kijkt.
func _koppen() -> Dictionary:
	var k: Meekijkers = r.bordwerk()._kijkers
	var uit := {}
	if k != null: for id: String in k.koppen: if is_instance_valid(k.koppen[id]): uit[id] = k.koppen[id]
	return uit

## Kijkt elk beeld of iedereen die over de rand kijkt goed staat, en schrijft op wie er wat doet: [wie, hoe hij kijkt].
func _let_op(deden: Array, schommelt: Array, wat: String) -> void:
	if r.gestopt or r.vlak == null or not is_instance_valid(r.vlak) or not is_instance_valid(r.bord) or r.vlak.dekking < 1.0: return
	var ks := _koppen()
	waar(ks.size() <= 2 and not ks.has("speler") and not ks.has("maatje"), "%s: hoogstens twee, en nooit jij of Stip: %s" % [wat, ks.keys()])
	if absf(r.bord.rotation) > 0.02 and (schommelt.is_empty() or schommelt[-1] != r.vlak._i): schommelt.append(r.vlak._i)
	var bord: Rect2 = r.bord.get_global_transform() * Rect2(Vector2.ZERO, r.bord.size)
	for id: String in ks:
		var s: Stipje = ks[id]
		var n: Node2D = r.wereld.dier(id)
		if deden.is_empty() or not [id, s.houding] in deden: deden.append([id, s.houding])
		var ogen: Vector2 = n.OGEN[n.soort] * r.wereld.maat()
		var oog := s.global_position + Vector2(ogen.x if s.kijkt == 0 else -ogen.x, ogen.y)
		waar(s.global_position.y > r.vlak.position.y, "%s: de poten van %s blijven achter het vlak (%.0f)" % [wat, id, s.global_position.y - r.vlak.position.y])
		waar(oog.x > 8.0 and oog.x < h.size.x - 8.0 and (oog.x < bord.position.x or oog.x > bord.end.x or oog.y > bord.end.y + 10.0), "%s: %s kijkt naast het kleine bord: %s, %s" % [wat, id, oog, bord])
		var lijf := Platen.dier(s.plaat, s._stand()[0], s.kijkt)
		var om: Vector2 = Vector2(lijf.schuif.x, lijf.schuif.x + lijf.maat().x) * r.wereld.maat() + Vector2.ONE * s.global_position.x
		var rand: Rect2 = s.get_parent().get_global_rect()
		waar(om.x > rand.position.x - 1.0 and om.y < rand.end.x + 1.0 or r.vlak.position.x < 16.0, "%s: %s is opzij niet recht afgesneden: %s in %s" % [wat, id, om, rand])
		waar(s.get_parent().clip_contents and s.get_parent().get_global_rect().end.y <= r.vlak.position.y + 8.0, "%s: onder de rand is er niets van hem te zien" % wat)

## Op een telefoon en een kleine tablet liggen ze achter het vlak. Eerst schrikken ze, dan kijken ze op, en dan juichen ze; het bord schommelt alleen de eerste keer. Daarna is iedereen weg,
## en hangt het bord recht.
func test_ze_kijken_over_de_rand() -> void:
	for q: Array in [[Vector2i(360, 640), ["noera", "nabil"]], [Vector2i(390, 844), ["nabil", "tuinman"]], [Vector2i(480, 640), ["noera", "tuinman"]], [Vector2i(540, 720), ["yara", "noera"]]]:
		var maat: Vector2i = q[0]
		await _toneel(maat, {q[1][0]: Vector2(96, 290), q[1][1]: Vector2(176, 290)})
		_vaart(4.0)
		var deden := []
		var schommelt := []
		await _speel_af(r.schrijf_bord.bind("naar", HOE), _let_op.bind(deden, schommelt, str(maat)))
		for id: String in q[1]:
			var zo: Array = deden.filter(func(q: Array) -> bool: return q[0] == id).map(func(q: Array) -> String: return q[1])
			waar(zo.slice(0, 1) == ["schrik"] and "kijk" in zo and zo.slice(-1) == ["juich"], "%s: %s schrikt, kijkt en juicht: %s" % [maat, id, zo])
		gelijk(schommelt, [0], "%s: alleen de letter die hard landt laat het bord schommelen" % maat)
		await _s(0.3)
		gelijk([r.bord.rotation, _over_de_rand()], [0.0, 0], "%s: het bord hangt recht, en er kijkt niemand meer" % maat)
		await _eind()

## Nabil is op een kleine tablet te groot voor het stukje naast het kleine bord: dan blijft hij waar hij is, en kijken de zusjes. Staat er al iemand op de rand, dan is er alleen links plaats.
func test_wie_past_kijkt() -> void:
	await _toneel(Vector2i(480, 640), {"nabil": Vector2(60, 290), "noera": Vector2(120, 290), "yara": Vector2(180, 290)})
	_vaart(4.0)
	var wie := {}
	await _speel_af(r.schrijf_bord.bind("naar", HOE), func() -> void: wie.merge(_koppen()))
	gelijk(wie.keys().size() == 2 and wie.has("noera") and wie.has("yara"), true, "Nabil past niet: %s" % [wie.keys()])
	await _eind()
	await _toneel(Vector2i(360, 640), {"noera": Vector2(120, 290), "yara": Vector2(180, 290)})
	_vaart(4.0)
	wie.clear()
	await _speel_af(r.schrijf_bord.bind("naar", HOE.merged({"erbij": "baa"})), func() -> void: wie.merge(_koppen()))
	gelijk(wie.keys(), ["noera"], "naast Baa, die op de rand zit, kijkt er niemand")
	await _eind()

func _over_de_rand() -> int: return r._boven.find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is Stipje and n != r.stip and not n.is_queued_for_deletion()).size()

## Op een grote tablet zie je ze naast het vlak staan: dan doen ze het daar, en is er niet nog een kop van ze.
func test_op_een_tablet_doen_ze_het_waar_ze_staan() -> void:
	await _toneel(Vector2i(768, 1024), {"noera": Vector2(24, 290), "nabil": Vector2(240, 290)})
	_vaart(4.0)
	var deden := {"noera": [], "nabil": []}
	await _speel_af(r.schrijf_bord.bind("naar", HOE), func() -> void:
		gelijk(_koppen(), {}, "er is niet nog een kop")
		for id: String in deden:
			var b: String = r.wereld.dier(id).beeld().trim_suffix("A").trim_suffix("B")
			if not b in deden[id]: deden[id].append(b))
	for id: String in deden: for zo: String in ["schrik", "kijk", "juich"]: waar(zo in deden[id], "%s doet dit niet: %s (%s)" % [id, zo, deden[id]])
	await _eind()

## Het verhaal wacht er niet op: met of zonder kijkers is een bord even vlug klaar. En vraagt niemand erom, dan gebeurt er niets (zo blijft verhaal 1 zoals het was).
func test_het_duurt_niet_langer() -> void:
	var duur := []
	for hoe: Dictionary in [{"hulp": "pijlen"}, HOE]:
		await _toneel(Vector2i(360, 640), {"noera": Vector2(96, 290), "nabil": Vector2(176, 290)})
		var gezien := [0]
		duur.append(await _speel_af(r.schrijf_bord.bind("naar", hoe), func() -> void: gezien[0] = maxi(gezien[0], _koppen().size() + int(is_instance_valid(r.bord) and r.bord.rotation != 0.0))))
		gelijk(gezien[0] > 0, hoe.has("kijkers"), "alleen als het verhaal erom vraagt")
		await _eind()
	waar(duur[1] < duur[0] + 2.5, "zonder kijkers %.1f tellen, en met %.1f" % duur)

## Landt er een letter hard, dan hoor je een plof. Maar niet als het bord meteen zegt wat er staat: dan is de eerste klank niet te horen.
func test_de_plof_ligt_niet_over_een_klank() -> void:
	for q: Array in [["ranaa", {"hulp": "pijlen", "streepje": "pijlen", "kijkers": ["schrik", "", "", ""]}, 1], ["naar", {"hulp": "pijlen", "kijkers": ["", "schrik", ""]}, 0]]:
		await _toneel(Vector2i(360, 640), {"noera": Vector2(96, 290)})
		var ploft := [0]
		var hoor := func(naam: String, _db: float) -> void: ploft[0] += int(naam == "plof")
		Geluid.begint.connect(hoor)
		await _speel_af(r.schrijf_bord.bind(q[0], q[1]))
		Geluid.begint.disconnect(hoor)
		gelijk(ploft[0], q[2], "%s" % [q])
		await _eind()

## Gaat het kind net weg als er iemand over de rand kijkt, dan houdt alles op, zonder een fout.
func test_weg_terwijl_ze_kijken() -> void:
	for na: float in [0.05, 0.4, 0.9, 1.6]:
		await _toneel(Vector2i(360, 640), {"noera": Vector2(96, 290), "nabil": Vector2(176, 290)})
		_vaart(3.0)
		var zag := [-1.0]
		var uit := []
		var doe := func() -> void: uit.append(await r.schrijf_bord("naar", HOE))
		doe.call()
		await _wacht(func() -> bool:
			if r.vlak != null and is_instance_valid(r.vlak) and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
			if zag[0] < 0.0 and not _koppen().is_empty(): zag[0] = tijd
			return zag[0] >= 0.0 and tijd > zag[0] + na, "er kijkt iemand")
		await _eind()
		gelijk(uit, [false], "weg na %.2f tel" % na)

## In het verhaal zelf: bij het bord van het huis en bij dat van Noera. Op een telefoon kijken er steeds twee over de rand.
func test_in_het_tuinhuis() -> void:
	for q: Array in [["fluistert", "billen", ["schrik", "kijk", "juich"], [0]], ["naam", "yara", ["kijk", "schrik", "juich"], [1]]]:
		r = await _na(q[0])
		var deden := []
		var schommelt := []
		await _tot(q[1], "", func(r_: Regie) -> void:
			r = r_
			_let_op(deden, schommelt, "na " + str(q[0])))
		var wie := {}
		for d: Array in deden: wie[d[0]] = true
		waar(wie.size() in [1, 2] and wie.has("tuinman"), "na %s: wie er kijkt: %s" % [q[0], deden])
		for zo: String in q[2]: waar(deden.any(func(d: Array) -> bool: return d[1] == zo), "na %s: niemand doet %s: %s" % [q[0], zo, deden])
		gelijk(schommelt, q[3], "na %s: welke letter er hard landt" % q[0])
		await _eind()
