# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De letters van verhaal 6 in het tekenvlak en op een bord: in elke hulp geschreven, de diepe Haa die nog even wacht of er een lichtje bij komt, Ajn die blijft staan waar Ghajn gevraagd is, het vogeltje
## alleen, en de twee an-streepjes. Het oordeel zelf staat in test_schrijver_6.gd.

const NIEUW := ["haa_dik_los", "haa_dik_begin", "haa_dik_midden", "qaaf_los", "qaaf_begin", "qaaf_midden", "ajn_los", "ajn_begin", "ajn_eind", "ghajn_los", "ghajn_begin", "hamza_los"]
const MATEN: Array[Vector2] = [Vector2(344, 352), Vector2(344, 300), Vector2(429, 383), Vector2(590, 480)]
const VAK := Rect2(-40, -100, 200, 130)
const Vier := preload("res://tests/test_tekens_4.gd")

static func _woorden() -> Array: return [
	Vier._woord("\u0628\u064e\u0640\u062d\u0652\u0640\u0631", "proef_bahr", [["baa", "begin", 3, "streepje"], ["haa_dik", "midden", 3, "rondje"], ["raa", "eind", 1, ""]]),
	Vier._woord("\u0644\u064e\u0640\u0642\u0652\u0640\u0644\u064e\u0640\u0642", "proef_laqlaq", [["laam", "begin", 3, "streepje"], ["qaaf", "midden", 3, "rondje"], ["laam", "midden", 3, "streepje"], ["qaaf", "eind", 1, ""]]),
	Vier._woord("\u0639\u064e\u0640\u064a\u0652\u0640\u0646", "proef_ajn", [["ajn", "begin", 3, "streepje"], ["jaa", "midden", 3, "rondje"], ["noen", "eind", 1, ""]]),
	Vier._woord("\u0645\u064e\u0640\u0639\u064e", "proef_maa", [["miem", "begin", 3, "streepje"], ["ajn", "eind", 2, "streepje"]]),
	Vier._woord("\u063a\u064e\u0640\u0646\u064e\u0640\u0645", "proef_ghanam", [["ghajn", "begin", 3, "streepje"], ["noen", "midden", 3, "streepje"], ["miem", "eind", 1, ""]]),
	Vier._woord("\u0645\u064e\u0640\u0627\u0621", "proef_maa_hamza", [["miem", "begin", 3, "streepje"], ["alif", "eind", 1, ""], ["hamza", "los", 1, ""]]),
	Vier._woord("\u0634\u064f\u0640\u0643\u0652\u0640\u0631\u064b\u0627", "proef_sjoekran", [["sjien", "begin", 3, "krul"], ["kaaf", "midden", 3, "rondje"], ["raa", "eind", 2, "anstreepjes"], ["alif", "los", 1, ""]])]

func _vlak(maat := Vector2(344, 352)) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa", "haa_dik", "qaaf", "ajn", "ghajn"])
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
	v.romp_af.connect(func() -> void: zei.append("romp"))
	v.andere.connect(func(soort: String, wie: String) -> void: zei.append(soort + " " + wie))
	v.ander_teken.connect(func(wat: String) -> void: zei.append("ander " + wat))
	v.klaar.connect(func(u: Dictionary) -> void: zei.append("klaar %s %s" % [u["letter"], u["keer"]]))
	return zei

func test_elke_nieuwe_letter_in_het_vlak() -> void:
	await hoofd()
	for t: String in NIEUW: for hulp: String in ["gleuf", "pijlen", "hoofd"]:
		var v := _vlak()
		v.vraag(Schrijver.letter(t), Schrijver.vorm(t), hulp)
		waar(Rect2(Vector2.ZERO, v.size).encloses(v._kader().grow(v._dik)), t + " past in het vlak")
		var zei := _hoort(v)
		_haal(v, v._punt.duplicate())
		_na(v, 0.6)
		for g in v._gaten.duplicate(): _tik(v, g)
		_na(v, 4.0)
		gelijk(zei.back() if not zei.is_empty() else "", "klaar %s 1" % Schrijver.letter(t), "%s, %s: %s" % [t, hulp, zei])
		v.free()
	ruim_op()

## De diepe Haa is af zonder lichtje, maar wacht nog twee tellen. Zet het kind er een in zijn buik, dan is dat Djiem, die komt kijken. Bij elke andere letter zonder lichtje wacht het vlak niet.
func test_de_diepe_haa_wacht_nog_even() -> void:
	await hoofd()
	for hulp: String in ["pijlen", "hoofd"]:
		var v := _vlak()
		v.vraag("haa_dik", "los", hulp)
		var zei := _hoort(v)
		_haal(v, v._op_vlak() * Schrijver.romp("haa_dik_los")[0])
		_na(v, 1.5)
		gelijk([zei, v._romp], [[], true], hulp + ": nog even")
		_na(v, 2.0)
		gelijk(zei, ["klaar haa_dik 1"], hulp + ": en dan is hij af")
		v.vraag("haa_dik", "los", hulp)
		zei.clear()
		_haal(v, v._op_vlak() * Schrijver.romp("haa_dik_los")[0])
		_na(v, 0.8)
		_tik(v, v._op_vlak() * Schrijver.puntjes("djiem_los")[0])
		_na(v, 3.0)
		gelijk(zei, ["bekend djiem"], hulp + ": toch een lichtje")
		v.vraag("miem", "los", hulp)
		zei.clear()
		_haal(v, v._op_vlak() * Schrijver.romp("miem_los")[0])
		_na(v, 0.6)
		gelijk(zei, ["klaar miem 1"], hulp + ": Miem wacht nergens op")
		v.free()
	var v := _vlak()                                          # in de lucht, waar Ajn en Ghajn allebei mogen
	v.vraag("ajn", "los", "hoofd")
	v.ook = ["ghajn_los", "qaaf_los", "haa_dik_los"]
	var zei := _hoort(v)
	_haal(v, v._op_vlak() * Schrijver.romp("ghajn_los")[0])
	_na(v, 1.0)
	_tik(v, v._op_vlak() * Schrijver.puntjes("ghajn_los")[0])
	_na(v, 3.0)
	gelijk(zei, ["klaar ghajn 1"], "Ajn gevraagd, Ghajn mag ook")
	v.free()
	ruim_op()

func test_ajn_blijft_staan_waar_ghajn_gevraagd_is() -> void:
	await hoofd()
	for hulp: String in ["gleuf", "pijlen", "hoofd"]: for vorm: String in ["los", "begin"]:
		var v := _vlak()
		v.vraag("ghajn", vorm, hulp)
		var zei := _hoort(v)
		_haal(v, v._op_vlak() * Schrijver.romp("ajn_" + vorm)[0])
		_na(v, 30.0)
		gelijk([zei, v._romp], [["romp", "nog ajn 1"], true], "%s, %s: hij blijft staan" % [vorm, hulp])
		_tik(v, v._gaten[0])
		_na(v, 3.0)
		gelijk(zei.back(), "klaar ghajn 1", "%s, %s" % [vorm, hulp])
		v.free()
	gelijk(Schrijver.wat_nog("ajn", 1), ["hoi_ajn_nog_een_lichtje"], "wat Stip dan zegt")
	ruim_op()

# ------------------------------------------------------------------ de twee an-streepjes

## Twee streepjes boven elkaar, door een kinderhand. Een is nog niet af; en is er om iets anders gevraagd, dan verandert er niets.
func test_wat_twee_streepjes_zijn() -> void:
	var goed := 0
	var een := 0
	var zelf := 0
	for i in 60:
		var h := KinderHand.new(i * 7 + 1)
		h.soort = "scheef"
		var l := h.hand(Schrijver.romp("anstreepjes_boven"))
		l = l.filter(func(x: PackedVector2Array) -> bool: return x.size() > 1)
		goed += int(Schrijver.klinker(l, VAK, 1.0, "anstreepjes", []) == "anstreepjes")
		zelf += int(Schrijver.klinker(l, VAK, 1.0, "", ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel", "anstreepjes"]) == "anstreepjes")
		een += int(Schrijver.klinker(l.slice(0, 1), VAK, 1.0, "anstreepjes", []) == "een_streepje")
	print("      de twee an-streepjes: %d van 60; kiest het kind zelf %d; een streepje is er een: %d" % [goed, zelf, een])
	waar(goed >= 54 and zelf >= 54 and een >= 54, "%d, %d en %d van 60" % [goed, zelf, een])
	for t: String in ["streepje_boven", "krul_boven", "rondje_boven", "vogeltje_boven", "dubbel_boven"]: for i in 20:
		waar(Schrijver.klinker(KinderHand.new(i * 7 + 1).teken(t), VAK, 1.0, "", ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel"]) != "anstreepjes", t + ": wie ze niet kent merkt niets")

## Onder de hand, in elke hulp. Zet het kind er maar een, dan gloeit het andere, en mag Stip het zeggen.
func test_ze_staan_op_het_bord() -> void:
	await hoofd()
	var w: Dictionary = _woorden()[6]
	for maat in MATEN: for hulp: String in ["gleuf", "pijlen", "hoofd"]:
		var v := _vlak(maat)
		v.leg_bord(w, ["goud", "goud", "kaal", "goud"])
		v.vraag_streepje(2, hulp)
		var zei := _hoort(v)
		var l := v._op_vlak() * Schrijver.romp("anstreepjes_boven")[0]
		var m := v._op_vlak() * Schrijver.romp("anstreepjes_boven")[1]
		waar(Rect2(Vector2.ZERO, maat).encloses(Schrijver.kader([l, m])), "in beeld op %s" % maat)
		_haal(v, l)
		_na(v, 0.6)
		_haal(v, m)
		_na(v, 1.5)
		gelijk([zei, v.bord.letter_stand(2)], [["klaar anstreepjes 1"], "goud"], "%s op %s" % [hulp, maat])
		v.free()
	var v := _vlak()
	v.leg_bord(w, ["goud", "goud", "kaal", "goud"])
	v.vraag_streepje(2, "pijlen")
	var zei := _hoort(v)
	_haal(v, v._op_vlak() * Schrijver.romp("anstreepjes_boven")[0])
	_na(v, 2.5)
	gelijk([zei, v._mist.size()], [["nog streepje 1"], 1], "een is nog niet af: het andere gloeit")
	waar(Rect2(Vector2.ZERO, v.size).encloses(Schrijver.kader(v._mist)) and Schrijver.kader(v._mist).get_center().y < Schrijver.kader(v._lijnen).get_center().y, "erboven, en in beeld")
	_haal(v, v._mist[0])
	_na(v, 1.5)
	gelijk(zei, ["nog streepje 1", "klaar anstreepjes 1"], "en dan is het af")
	gelijk(Schrijver.wat_nog("streepje", 1), ["nog_een_streepje_erbij"], "wat Stip dan zegt")
	v.free()
	ruim_op()

func test_op_de_toeter() -> void:
	if Woorden.letter("raa").is_empty(): return
	var k := Schrift.klank("raa", false, "anstreepjes")
	gelijk([k["latijn"], k["hokjes"][0]["klank"], k["letters"].size()], ["ran", "stuk_ran", 1], "ran")
	gelijk((Streken.van_woord(k) as Streken).tekens[0].size(), 2, "twee streepjes, ook in streken")

# ------------------------------------------------------------------ de borden

func test_de_borden_in_streken() -> void:
	const MAAT := 218
	for w: Dictionary in _woorden():
		var s := Schrift.van(w)
		var st: Streken = Streken.van_woord(w)
		waar(st != null, w["latijn"] + ": alle streken zijn er")
		for i in s.letters.size():
			var inkt := {}
			for r in s.strepen(i, MAAT, "romp"): for x in range(r.position.x, r.end.x): inkt[Vector2i(x, r.position.y)] = true
			var ernaast := 0
			var l: PackedVector2Array = Transform2D(0.0, s.nul(i) * Schrift.HONDERD) * Schrijver.romp("%s_%s" % [w["letters"][i]["wie"], w["letters"][i]["vorm"]])[0]
			for p in l: ernaast += int(not inkt.has(Vector2i((p * MAAT / Schrift.HONDERD).floor())))
			waar(ernaast <= maxi(3, l.size() / 12), "%s, letter %d: %d van %d punten ernaast" % [w["latijn"], i, ernaast, l.size()])
			if s.letters[i]["tekens"].is_empty() or Schrift.klinker(w, i) != "anstreepjes": continue
			waar(s.vlak_streepje(i).get_center().distance_to(st.vlak_streepje(i).get_center()) < 0.03, "de an-streepjes liggen over het teken")

## De letter die het kind schrijft past in beeld, op elk scherm, en is na het schrijven thuis in het bord. Los mag ook.
func test_schrijven_op_het_bord() -> void:
	await hoofd()
	for maat in MATEN: for q: Array in [[0, 1, ["midden", "begin", "los"]], [1, 1, ["midden", "begin", "los"]], [2, 0, ["begin", "los"]], [3, 1, ["eind", "los"]], [4, 0, ["begin", "los"]], [5, 2, ["los"]]]: for vorm: String in q[2]:
		var w: Dictionary = _woorden()[q[0]]
		var wie: String = w["letters"][q[1]]["wie"]
		var v := _vlak(maat)
		v.leg_bord(w, w["letters"].map(func(_l: Dictionary) -> String: return "dof"))
		v.vraag_letter(q[1], "pijlen")
		var zei := _hoort(v)
		var t := "%s_%s" % [wie, vorm]
		var l := Schrijver.romp(t)
		waar(Rect2(Vector2.ZERO, maat).encloses(Schrijver.kader([v._punt, v._gaten])), "%s, letter %d: in beeld op %s" % [w["latijn"], q[1], maat])
		var k := Schrijver.kader(l + [Schrijver.puntjes(t)])
		var keer := minf(v._schaal * 0.9, minf((maat.x - 30.0) / k.size.x, (maat.y - 30.0) / k.size.y))
		var zet := Transform2D(0.0, Vector2.ONE * keer, 0.0, maat * 0.5 - k.get_center() * keer)
		_haal(v, zet * l[0])
		_na(v, 0.6)
		for p in Schrijver.puntjes(t): _tik(v, zet * p)
		_na(v, 4.0)
		gelijk(zei.back() if not zei.is_empty() else "", "klaar %s 1" % wie, "%s, %s op %s: %s" % [w["latijn"], t, maat, zei])
		v.free()
	ruim_op()

# ------------------------------------------------------------------ met de regie

## Een heel bord, zoals de regie het vraagt: elke letter en elk teken van dit verhaal, met elke hulp.
func test_hele_borden_met_de_regie() -> void:
	for q: Array in [["bahr", {"wie": ["er", "kind", "er"], "hulp": "gleuf", "streepje": ["", "", ""]}], ["sjoekran", {"wie": ["er", "er", "teken", "er"], "streepje": ["", "", "gleuf", ""]}], ["ma_a", {"wie": ["er", "kind"], "hulp": "gleuf", "streepje": ["", ""]}],
			["samaa", {"wie": ["er", "er", "er", "kind"], "hulp": "pijlen", "streepje": ["", "", "", ""]}], ["maa_hamza", {"wie": ["er", "er", "kind"], "hulp": "hoofd", "streepje": ["", "", ""]}], ["oessj", {"wie": ["kind", "er"], "hulp": "pijlen", "streepje": ["", ""]}],
			["marhaban", {"wie": ["kind", "kind", "kind", "kind", "kind"], "hulp": "pijlen", "streepje": ["", "", "", "pijlen", ""]}]]:
		var r := await _toneel()
		Staat.nu = 30
		Staat.gegevens["thuis"] = Staat.BEGIN[30]["thuis"].duplicate()
		_gezegd.clear()
		waar(await _kind(r, r.schrijf_bord.bind(q[0], q[1])), q[0] + " is af")
		waar(r.bord.woord == q[0] and r.bord.stand()["standen"].all(func(s: String) -> bool: return s == "goud"), "%s: %s" % [q[0], r.bord.stand()["standen"]])
		if q[0] in ["samaa", "maa_hamza"]: waar(Staat.gegevens["geschreven"].has("hamza") and not "hamza" in Staat.gegevens["thuis"], q[0] + ": het vogeltje telt als geschreven, en is geen van de 28")
		if q[0] in ["sjoekran", "marhaban"]: waar(Staat.gegevens["geschreven"].has("anstreepjes"), q[0] + ": de twee streepjes ook")
		await _weg()

## De twee streepjes springen er vanzelf op, en het kind kent ze nog niet: "r", "an", "ran". Een keer, want de Alif erachter maakt niets lang.
func test_ran_klinkt_een_keer() -> void:
	var r := await _toneel()
	Staat.nu = 27
	r.toon_bord("sjoekran", ["goud", "goud", "kaal", "goud"])
	_gezegd.clear()
	await _kind(r, r.teken_landt.bind(2))
	gelijk(_gezegd.filter(func(q: String) -> bool: return q.contains("_")), ["klank_raa", "stuk_an", "stuk_ran"], "wat er klinkt")
	await _weg()
	r = await _toneel()                                      # en wie op het vogeltje tikt hoort het hikje: een naam heeft het niet
	_gezegd.clear()
	await _kind(r, r.klank.bind("naam_hamza"))
	gelijk(_gezegd, ["klank_hamza"], "het vogeltje hikt")
	await _weg()
