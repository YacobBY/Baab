# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De haan op zijn kratten, op de echte markt: hij staat er met zijn snavel wijd open, niets van hem hangt voor een bord, hij praat terwijl hij wijst, en met r.vliegt() is hij in een sprong uit beeld.

func _markt(maat := Vector2i(360, 640)) -> Regie:
	var h := await hoofd(maat)
	var r: Regie = load("res://kern/regie.gd").new()
	h.regie = r
	h.add_child(r)
	r.nummer = 9
	await r.begin("markt", {"staplek": "speler"})
	r.zet("haan", "markt/haan", {"houding": "open"})
	await beelden(3)
	return r

func test_op_zijn_kratten() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(390, 844)]:
		var r := await _markt(maat)
		var n: Node2D = r.wereld.dier("haan")
		waar(n != null and n.beeld() in ["openA", "openB"], "%s: hij staat er met zijn snavel open" % maat)
		var poten: Array = r.kade["haan"]["poten"]
		waar(absf(n.voet().x - poten[0]) <= 1.0 and n.voet().y <= poten[1] + 1.0 and n.voet().y >= poten[1] - 6.0, "%s: boven op zijn kratten: %s" % [maat, n.voet()])      # zijn tenen steken 6 onder zijn voetpunt uit
		for h: String in ["open", "praat", "kraait", "bord", "borst", "slaapt", "wijs", "schrik", "juich"]:
			n.houding = h
			n._leef(0.0)
			var v: Rect2 = n.vlak()
			for b: String in ["haan", "viskraam", "dadelkraam"]:
				var q: Dictionary = r.kade["borden"][b]
				var bord := Rect2(q["midden"][0] - q["breed"] * 0.5, q["midden"][1] - q["hoog"] * 0.5, q["breed"], q["hoog"])
				waar(not v.intersects(bord), "%s: bij %s hangt er niets van hem voor het bord van %s: %s en %s" % [maat, h, b, v, bord])
		await _weg()

## Hij wijst naar zijn bord, en zijn snavel gaat dan ook.
func test_praat_terwijl_hij_wijst() -> void:
	var r := await _markt()
	var n: Node2D = r.wereld.dier("haan")
	n.houding = "bord"
	r.praten._nu = "haan"
	r.praten.mond(true)
	waar(n.beeld() in ["bord_praatA", "bord_praatB"], "hij praat, en wijst nog: " + n.beeld())
	r.praten.mond(false)
	gelijk(n.beeld(), "bord", "en daarna wijst hij gewoon")
	await _weg()

func test_vliegt_weg() -> void:
	var r := await _markt()
	Hoofd.rust = false
	var n: Node2D = r.wereld.dier("haan")
	var van := n.position
	var klaar := [false]
	(func() -> void:
		await r.vliegt("haan", Vector2(120, -330), 0.3)
		klaar[0] = true).call()
	waar(r.wereld.dier("haan") == null, "de wereld rekent niet meer op hem")
	await boom().create_timer(0.2).timeout
	waar(is_instance_valid(n) and n.beeld() in ["vliegA", "vliegB"], "hij klappert")
	if is_instance_valid(n): waar(n.lijf().position.y < -40.0 and n.modulate.a > 0.95, "omhoog, en goed te zien: %s, %.2f" % [n.lijf().position, n.modulate.a])
	if is_instance_valid(n): waar(n._schaduw.modulate.a < 0.05, "en er blijft geen schaduw boven de kratten hangen")
	for i in 200: if not klaar[0]: await beelden()
	waar(klaar[0] and not is_instance_valid(n), "en dan is hij weg")
	r.zet("haan", "markt/haan")
	waar(r.wereld.dier("haan") != null and r.wereld.dier("haan").position == van, "met r.zet staat hij er weer")
	Hoofd.rust = true
	await r.vliegt("haan")
	waar(r.wereld.dier("haan") == null, "met de film uit is hij meteen weg")
	await _weg()

## Aan de kade hangen de zeilen van twee bootjes achter zijn kop. Een tik op hem is voor hem, en een tik op een zeil naast hem is voor het bootje.
func test_een_tik_op_hem_is_niet_voor_het_bootje() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _markt(maat)
		r.zet("haan", "", {"houding": ""})
		for q: Array in [["jaa", "viskist", 0], ["waaw", "mand", 1]]:
			r.zet_bootje(q[0], q[1], q[2], false)
			await r.vaart_binnen(q[0], q[2], 0.0)
		await beelden(2)
		var getikt: Array[String] = []
		r.wereld.dier_getikt.connect(func(id: String) -> void: getikt.append(id))
		var v: Rect2 = r.wereld.vlakken()["dier:haan"]
		r.wereld.tik(v.get_center())
		for i in 30: if getikt.is_empty(): await beelden()
		gelijk(getikt, ["haan"], "%s: de vinger ligt op de haan" % maat)
		for b: Bootje in r.bootjes: b.wakker = true
		var was := r._beurt
		r.wereld.tik(r.wereld.op_scherm(r.bootjes[1].zeil() + Vector2(6, 0)))
		await beelden(3)
		waar(r._beurt > was and getikt == ["haan"], "%s: en naast hem hangt het zeil van Waaw" % maat)
		await _weg()
