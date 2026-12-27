# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De letters van verhaal 7 op een bord: de streken over het lettertype, en geschreven op elk scherm. Wat het vlak verder doet staat in test_tekens_7.gd.

const MATEN: Array[Vector2] = [Vector2(344, 352), Vector2(344, 300), Vector2(429, 383), Vector2(590, 480)]
const Vier := preload("res://tests/test_tekens_4.gd")
const KENT := ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn", "ghajn"]

func _vlak(erbij: Array = ["saad", "taa_dik", "dhaa_dik", "daad"], maat := Vector2(344, 352)) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(KENT + erbij)
	_vp.add_child(v)
	return v
func _na(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)
func _haal(v: TekenVlak, l: PackedVector2Array) -> void:
	_pen_neer(v, l[0])
	for p in l: _pen_naar(v, p)
	_pen_op(v)
func _tik(v: TekenVlak, p: Vector2) -> void:
	_pen_neer(v, p)
	_pen_op(v)
func _hoort(v: TekenVlak) -> Array:
	var zei := []
	v.nog.connect(func(wat: String, n: int) -> void: zei.append("nog %s %d" % [wat, n]))
	v.romp_af.connect(func() -> void: zei.append("stok?" if v.zonder_stok() else "romp"))
	v.andere.connect(func(soort: String, wie: String) -> void: zei.append(soort + " " + wie))
	v.klaar.connect(func(u: Dictionary) -> void: zei.append("klaar %s %s" % [u["letter"], u["keer"]]))
	return zei

static func _woorden() -> Array: return [
	Vier._woord("\u0635\u064e\u0640\u064a\u0652\u0640\u0641", "proef_sajf", [["saad", "begin", 3, "streepje"], ["jaa", "midden", 3, "rondje"], ["faa", "eind", 1, ""]]),
	Vier._woord("\u0645\u064e\u0640\u0637\u064e\u0640\u0631", "proef_matar", [["miem", "begin", 3, "streepje"], ["taa_dik", "midden", 3, "streepje"], ["raa", "eind", 1, ""]]),
	Vier._woord("\u062e\u064e\u0640\u0637\u0651", "proef_chatt", [["chaa", "begin", 3, "streepje"], ["taa_dik", "eind", 2, "dubbel"]]),
	Vier._woord("\u0646\u064e\u0640\u0638\u0651\u064e\u0640\u0627\u0631\u064e\u0629", "proef_naddhaara", [["noen", "begin", 3, "streepje"], ["dhaa_dik", "midden", 4, "dubbel"], ["alif", "eind", 1, ""], ["raa", "los", 2, "streepje"], ["marboeta", "los", 1, ""]]),
	Vier._woord("\u0639\u064e\u0640\u0644\u064e\u0640\u0649", "proef_alaa", [["ajn", "begin", 3, "streepje"], ["laam", "midden", 3, "streepje"], ["jaa_kaal", "eind", 1, ""]]),
	Vier._woord("\u062d\u064e\u0640\u0644\u0652\u0640\u0648\u064e\u0649", "proef_halwaa", [["haa_dik", "begin", 3, "streepje"], ["laam", "midden", 3, "rondje"], ["waaw", "eind", 2, "streepje"], ["jaa_kaal", "los", 1, ""]]),
	Vier._woord("\u0636\u064e\u0640\u0648\u0652\u0621", "proef_daw", [["daad", "begin", 3, "streepje"], ["waaw", "eind", 2, "rondje"], ["hamza", "los", 1, ""]]),
	Vier._woord("\u0645\u0650\u0640\u0635\u0652\u0640\u0628\u064e\u0640\u0627\u062d", "proef_misbaah", [["miem", "begin", 3, "istreepje"], ["saad", "midden", 3, "rondje"], ["baa", "midden", 3, "streepje"], ["alif", "eind", 1, ""], ["haa_dik", "los", 1, ""]])]

func test_de_borden_in_streken() -> void:
	const MAAT := 218
	for w: Dictionary in _woorden():
		var s := Schrift.van(w)
		var st: Streken = Streken.van_woord(w)
		waar(st != null, w["latijn"] + ": alle streken zijn er")
		for i in s.letters.size():
			var inkt := {}
			for r in s.strepen(i, MAAT, "romp"): for x in range(r.position.x, r.end.x): inkt[Vector2i(x, r.position.y)] = true
			for streek: PackedVector2Array in Schrijver.romp("%s_%s" % [w["letters"][i]["wie"], w["letters"][i]["vorm"]]):
				var ernaast := 0
				var l: PackedVector2Array = Transform2D(0.0, s.nul(i) * Schrift.HONDERD) * streek
				for p in l: ernaast += int(not inkt.has(Vector2i((p * MAAT / Schrift.HONDERD).floor())))
				waar(ernaast <= maxi(3, l.size() / 12), "%s, letter %d: %d van %d punten ernaast" % [w["latijn"], i, ernaast, l.size()])

## De letter die het kind schrijft past in beeld, op elk scherm, en is na het schrijven thuis in het bord. Los mag ook: "Schrijft in stap 7 Saad met zijn hele lijf: dat is goed."
func test_schrijven_op_het_bord_1() -> void: await _op_het_bord([[0, 0, ["begin", "los"]], [1, 1, ["midden", "begin", "los"]]])
func test_schrijven_op_het_bord_2() -> void: await _op_het_bord([[2, 1, ["eind", "los"]], [3, 1, ["midden", "los"]]])
func test_schrijven_op_het_bord_3() -> void: await _op_het_bord([[4, 2, ["eind", "los"]], [5, 3, ["los", "eind"]], [6, 0, ["begin", "los"]]])
func _op_het_bord(rij: Array) -> void:
	await hoofd()
	for maat in MATEN: for q: Array in rij: for vorm: String in q[2]:
		var w: Dictionary = _woorden()[q[0]]
		var wie: String = w["letters"][q[1]]["wie"]
		var v := _vlak(["saad", "taa_dik", "dhaa_dik", "daad"], maat)
		v.leg_bord(w, w["letters"].map(func(_l: Dictionary) -> String: return "dof"))
		v.vraag_letter(q[1], "pijlen")
		var zei := _hoort(v)
		var t := "%s_%s" % [wie, vorm]
		var l := Schrijver.romp(t)
		waar(Rect2(Vector2.ZERO, maat).encloses(Schrijver.kader([v._punt, v._gaten])), "%s, letter %d: in beeld op %s" % [w["latijn"], q[1], maat])
		var k := Schrijver.kader(l + [Schrijver.puntjes(t)])
		var keer := minf(v._schaal * 0.9, minf((maat.x - 30.0) / k.size.x, (maat.y - 30.0) / k.size.y))
		var zet := Transform2D(0.0, Vector2.ONE * keer, 0.0, maat * 0.5 - k.get_center() * keer)
		for streek in l: _haal(v, zet * streek)
		_na(v, 0.6)
		for p in Schrijver.puntjes(t): _tik(v, zet * p)
		_na(v, 4.0)
		gelijk(zei.back() if not zei.is_empty() else "", "klaar %s 1" % wie, "%s, %s op %s: %s" % [w["latijn"], t, maat, zei])
		gelijk(v.bord.letter_stand(q[1]), "goud" if Schrift.klinker(w, q[1]) == "" else v.bord.letter_stand(q[1]), "%s staat in het bord" % t)
		v.free()
	ruim_op()
