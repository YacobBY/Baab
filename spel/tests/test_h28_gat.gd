# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het gat van de kist (stap 2): Djiem, Chaa of de diepe Haa. Met het lichtje in zijn buik is het weer een berg, en dat mag; na twee keer komt de diepe Haa er zelf naast staan. En slaapt het bord
## nog, dan zie je het lichtje van Djiem toch: zonder is het de diepe Haa.

var zei: Array[String] = []
var _was := ""

func _hoort(r: Regie) -> void:
	if r._spreekt != _was and r._spreekt != "": zei.append(r._spreekt)
	_was = r._spreekt

func _streek(v: TekenVlak, teken: String, puntjes := true) -> void:
	var zet := v._op_vlak()
	var k := Schrijver.kader(Schrijver.romp(teken) + [Schrijver.puntjes(teken)] if not Schrijver.puntjes(teken).is_empty() else Schrijver.romp(teken))
	if not Rect2(Vector2.ZERO, v.size).grow(-6.0).encloses(zet * k):
		var ruim := (v.size - Vector2(70, 70)) / k.size.max(Vector2.ONE)
		var s := minf(ruim.x, ruim.y)
		zet = Transform2D(0.0, Vector2(s, s), 0.0, v.size * 0.5 - k.get_center() * s)
	for l: PackedVector2Array in Schrijver.romp(teken):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)
	if puntjes: for p in Schrijver.puntjes(teken): _tikje(v, zet * p)

func _tikje(v: TekenVlak, p: Vector2) -> void:
	_pen_neer(v, p)
	_pen_op(v)

func test_twee_keer_een_berg() -> void:
	oor = "goed"
	zei.clear()
	var h := await _begin(3)
	H28Stand.leg_klaar("luister")
	h.speel(28)
	var r: Regie = h.regie
	var stond: Array[String] = []
	var naast := false
	for i in 9000:
		await beelden()
		_hoort(r)
		if is_instance_valid(r.bord) and (stond.is_empty() or stond[-1] != r.bord.woord): stond.append(r.bord.woord)
		if r.is_af("haa"): break
		if r._wacht["soort"] != "schrijf" or not is_instance_valid(r.vlak) or r.vlak._fase != "schrijft" or r.vlak._pen or not r.vlak._lijnen.is_empty(): continue
		var keer := stond.count("djabal")
		naast = naast or is_instance_valid(r.bordwerk()._erbij)
		if keer < 2 and not naast: _streek(r.vlak, "djiem_begin")
		else: _streek(r.vlak, "haa_dik_begin")
	gelijk(stond.slice(-1), ["habl"], "aan het eind staat er touw: %s" % [stond])
	waar(stond.count("djabal") >= 2, "en twee keer stond er weer berg: %s" % [stond])
	gelijk(zei.count("nabil_hij_wordt_wakker"), 1, "Nabil zegt het een keer: %s" % [zei])
	waar(naast, "daarna staat de diepe Haa naast het bord")
	await _eind(h)

func test_het_lichtje_van_djiem_slaapt_niet() -> void:
	oor = "goed"
	var h := await _begin(3)
	H28Stand.leg_klaar("kist")
	h.speel(28)
	var r: Regie = h.regie
	for i in 900:
		await beelden()
		if r.op_plek() and r._opschriften.has("kist"): break
	var lichtjes: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Node2D and n.z_index == 3001 and n.get_child_count() == 3 and n.get_child(2) is ColorRect)
	gelijk(lichtjes.size(), 2, "een lichtje in de buik van Djiem, en een onder Baa")
	for i in 3000:
		await beelden()
		if r.is_af("letters"): break
	lichtjes = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Node2D and n.z_index == 3001 and n.get_child_count() == 3 and not n.is_queued_for_deletion())
	gelijk(lichtjes.size(), 0, "zijn ze wakker, dan heeft het bord ze zelf: niet dubbel")
	await _eind(h)
