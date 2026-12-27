# SPDX-License-Identifier: GPL-3.0-or-later
extends Tuinproef
## De plank van de knikkerbaan (ui/knikkervlak.gd): de goot is de streek van het kind, en de knikker rolt van waar het begon naar waar het ophield.

var v: KnikkerVlak
func _plank(maat := Vector2(344, 352)) -> KnikkerVlak:
	Hoofd.rust = true
	v = KnikkerVlak.new()
	v.size = maat
	v.kent = PackedStringArray(Staat.BEGIN[19]["thuis"])
	boom().root.add_child(v)
	return v
func _klaar() -> void:
	v.free()
	Hoofd.rust = false
func _even(n := 1.0) -> void:
	for i in int(n / 0.05):
		if v._fase != "schrijft": return
		v._process(0.05)
		await beelden()

## Een kinderhand schrijft, in lijnen op het vlak.
func _hand(lijnen: Array, gaten := PackedVector2Array()) -> void:
	for l: PackedVector2Array in lijnen:
		_pen_neer(v, l[0])
		for p in l: _pen_naar(v, p)
		_pen_op(v)
	await _even(0.6)
	for g in gaten:
		_tikje(v, g)
		await _even(0.2)
	await _even(3.0)

## Vijfentwintig kinderhanden per letter: wat goed is wordt een goot op de plank, en langs elke streek rolt een knikker, van begin tot eind.
func test_kinderhanden() -> void:
	_plank()
	var goed := 0
	var totaal := 0
	for l: String in ["zaaj", "raa", "baa", "sjien", "thaa", "kaaf", "waaw", "alif"]:
		for zaad in 12:
			v.maak_leeg()
			v.vraag(l, "los", "pijlen")
			var h := KinderHand.new(zaad + 1)
			var zet := v._op_vlak()
			var lijnen := h.hand(Schrijver.romp(l + "_los")).map(func(q: PackedVector2Array) -> PackedVector2Array: return zet * q)
			await _hand(lijnen, zet * Schrijver.puntjes(l + "_los"))
			totaal += 1
			if v._fase != "af": continue
			goed += 1
			var wie := "%s, hand %d" % [l, zaad + 1]
			gelijk([v.delen[0]["letter"], v.delen[0]["gaten"].size()], [l, Schrijver.puntjes(l + "_los").size()], wie)
			waar(Rect2(Vector2.ZERO, v.size).grow(1.0).encloses(v.letter_op_de_plank()), "%s ligt op het hout: %s" % [wie, v.letter_op_de_plank()])
			var weg := v.weg_van(v.banen[0])
			waar(weg[0].size() == weg[1].size() and weg[0].size() > 10, "%s: een weg" % wie)
			var eerste: Vector2 = lijnen.filter(func(q: PackedVector2Array) -> bool: return Schrijver.lengte(q) > 20.0)[0][0]      # eerst even tikken telt niet mee
			if v._scheef == Transform2D(): waar((weg[0][0] as Vector2).distance_to(eerste) < 14.0, "%s: de knikker begint waar het kind begon: %s en %s" % [wie, weg[0][0], eerste])
	waar(goed > totaal * 0.85, "bijna alles is goed: %d van %d" % [goed, totaal])
	_klaar()

## Schrijft het kind hem de andere kant op, dan rolt de knikker ook zo. In de gleuf kan dat niet.
func test_achterstevoren() -> void:
	_plank()
	v.vraag("raa", "los", "pijlen")
	var l := v._op_vlak() * Schrijver.romp("raa_los")[0]
	var om := l.duplicate()
	om.reverse()
	await _hand([om])
	var weg: PackedVector2Array = v.weg_van(v.banen[0])[0]
	waar(weg[0].distance_to(l[-1]) < 12.0 and weg[-1].distance_to(l[0]) < 12.0, "van onder naar boven: %s -> %s" % [weg[0], weg[-1]])
	v.maak_leeg()
	v.vraag("raa", "los", "gleuf")
	await _hand([om])
	waar(v.delen.is_empty(), "in de gleuf loopt er geen licht mee")
	_klaar()

## Zoveel gaatjes, zoveel knikkers, en die blijven liggen. Zonder gaatje: een, in de pan. Een letter van twee streken heeft een hupje.
func test_een_knikker_per_gaatje() -> void:
	_plank()
	Hoofd.rust = false
	for q: Array in [["zaaj", 1], ["taa", 2], ["thaa", 3], ["sjien", 3], ["alif", 0], ["kaaf", 0]]:
		v.leg_klaar(q[0])
		var hoorde := []
		var f := func(l: String) -> void: hoorde.append(l)
		v.komt_op.connect(f)
		var af := _start(v.rol)
		for i in 200:
			if af[1]: break
			v._process(0.05)
			await beelden()
		gelijk([af, hoorde], [[true, true], [q[0]]], "%s rolde, en klonk een keer" % q[0])
		gelijk(v._ballen.map(func(b: Dictionary) -> String: return b["in"]), ["pan"] if q[1] == 0 else range(q[1]).map(func(_i: int) -> String: return "gat"), "%s: waar ze liggen" % q[0])
		var gaten: PackedVector2Array = v._zet_plank * (v.delen[0]["gaten"] as PackedVector2Array)
		for g in gaten: waar(v._ballen.any(func(b: Dictionary) -> bool: return (b["p"] as Vector2).distance_to(g) < 0.5), "in elk gaatje een")
		v.komt_op.disconnect(f)
	v.leg_klaar("kaaf")
	waar(Array(v.weg_van(v.banen[0])[1]).max() > 0.9, "bij Kaaf hupt hij naar de tweede streek")
	_klaar()

## Elk paar dat mag past op de plank, op een telefoon en op een tablet. Vast: een baan, zonder een sprong tussen de twee. Los: twee banen, die elkaar niet raken. En geen enkel paar dat niet mag.
func test_elk_paar() -> void:
	for maat: Vector2 in [Vector2(344, 352), Vector2(464, 430)]:
		_plank(maat)
		var ken: Array = Staat.BEGIN[19]["thuis"]
		var n := 0
		for a: String in ken: for b: String in ken:
			v.leg_klaar(a)
			v.delen[0]["zelf"] = v.delen[0]
			v._opzij = true
			v._komt_erbij({"letter": b, "lijnen": Schrijver.romp(b + "_los") as Array, "gaten": Schrijver.puntjes(b + "_los")})
			var wie := "%s %s" % [a, b]
			if not Woorden.mag_naast(a, b):
				gelijk(v.delen.map(func(d: Dictionary) -> String: return d["letter"]), [b], "%s: alleen de tweede" % wie)
				continue
			n += 1
			gelijk([v.delen.size(), v.banen.size()], [2, 1 if KnikkerVlak.geeft_hand(a) else 2], wie)
			waar(Rect2(Vector2.ZERO, maat).encloses(v.letter_op_de_plank()), "%s past: %s" % [wie, v.letter_op_de_plank()])
			gelijk(v.delen[0]["gaten"].size() + v.delen[1]["gaten"].size(), Schrijver.puntjes(a + "_los").size() + Schrijver.puntjes(b + "_los").size(), "%s: elk lichtje een gaatje" % wie)
			if KnikkerVlak.geeft_hand(a):
				var op: Array = v.weg_van(v.banen[0])[2]
				gelijk(op.map(func(q: Array) -> String: return q[1]), [a, b], "%s: eerst de een, dan de ander" % wie)
				var h: PackedFloat32Array = v.weg_van(v.banen[0])[1]
				if [a, b] != ["laam", "alif"]: gelijk(Array(h.slice(0, int(op[1][0]) + 2)).max(), 0.0, "%s: hij rolt in een keer door" % wie)      # Alif begint boven, in de armen van Laam: daar hupt hij heen
			else:
				var ka := Schrijver.kader(v.delen[0]["lijnen"])
				var kb := Schrijver.kader(v.delen[1]["lijnen"])
				waar(ka.position.x - kb.end.x > TekenLicht.DIK * 2.0, "%s: er zit lucht tussen" % wie)
		waar(n > 120, "zoveel paren mogen er: %d" % n)
		_klaar()

## Het toestel draait: wat er lag ligt er nog, en past.
func test_het_toestel_draait() -> void:
	_plank()
	v.leg_klaar("sjien")
	await v.rol()
	v.size = Vector2(460, 300)
	await beelden(2)
	waar(Rect2(Vector2.ZERO, v.size).encloses(v.letter_op_de_plank()), "past nog")
	gelijk(await v.rol(), true, "en rolt nog")
	_klaar()
