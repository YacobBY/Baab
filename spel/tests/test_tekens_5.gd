# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De letters van verhaal 5 in het tekenvlak en op een bord: in elke hulp geschreven, Daal die blijft staan tot zijn lichtje er is, Haa die wacht tot ze de opgerolde Taa wordt, en het kleine Alifje van
## haadhaa. Het oordeel zelf staat in test_schrijver_5.gd.

const NIEUW := ["chaa_los", "chaa_begin", "djiem_los", "djiem_begin", "dhaal_los", "dhaal_eind", "faa_los", "faa_begin", "zaaj_eind", "marboeta_los", "marboeta_eind"]
const MATEN: Array[Vector2] = [Vector2(344, 352), Vector2(344, 300), Vector2(429, 383), Vector2(590, 480)]
const Vier := preload("res://tests/test_tekens_4.gd")

static func _woorden() -> Array: return [
	Vier._woord("\u062e\u064f\u0640\u0628\u0652\u0640\u0632", "proef_choebz", [["chaa", "begin", 3, "krul"], ["baa", "midden", 3, "rondje"], ["zaaj", "eind", 1, ""]]),
	Vier._woord("\u062c\u0650\u0640\u0633\u0652\u0640\u0631", "proef_djisr", [["djiem", "begin", 3, "istreepje"], ["sien", "midden", 3, "rondje"], ["raa", "eind", 1, ""]]),
	Vier._woord("\u0647\u0670\u0640\u0630\u064e\u0627", "proef_haadhaa", [["haa", "begin", 3, "alifje"], ["dhaal", "eind", 2, "streepje"], ["alif", "los", 1, ""]]),
	Vier._woord("\u0641\u0650\u0640\u064a\u0640\u0644", "proef_fiel", [["faa", "begin", 3, "istreepje"], ["jaa", "midden", 2, ""], ["laam", "eind", 1, ""]]),
	Vier._woord("\u0641\u0650\u0640\u0646\u0652\u0640\u062c\u064e\u0640\u0627\u0646", "proef_findjaan", [["faa", "begin", 3, "istreepje"], ["noen", "midden", 3, "rondje"], ["djiem", "midden", 3, "streepje"], ["alif", "eind", 1, ""], ["noen", "los", 1, ""]]),
	Vier._woord("\u0645\u064e\u0640\u0646\u064e\u0640\u0627\u0631\u064e\u0629", "proef_manaara", [["miem", "begin", 3, "streepje"], ["noen", "midden", 3, "streepje"], ["alif", "eind", 1, ""], ["raa", "los", 2, "streepje"], ["marboeta", "los", 1, ""]]),
	Vier._woord("\u0647\u064e\u0640\u062f\u0650\u064a\u064e\u0651\u0640\u0629", "proef_hadieja", [["haa", "begin", 3, "streepje"], ["daal", "eind", 2, "istreepje"], ["jaa", "begin", 4, "dubbel"], ["marboeta", "eind", 1, ""]])]

func _vlak(maat := Vector2(344, 352)) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa", "chaa", "djiem", "dhaal", "faa"])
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
	v.klaar.connect(func(u: Dictionary) -> void: zei.append("klaar %s %s" % [u["letter"], u["keer"]]))
	return zei

# ------------------------------------------------------------------ schrijven

## In een haal, van de pijl af, met elke hulp: dan is hij af. In de gleuf loopt er de andere kant op geen licht mee; met de pijlen mag dat gewoon.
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
		gelijk(zei, ["romp", "klaar %s 1" % Schrijver.letter(t)], "%s, %s" % [t, hulp])
		v.vraag(Schrijver.letter(t), Schrijver.vorm(t), hulp)
		zei.clear()
		var om := v._punt.duplicate()
		om.reverse()
		_haal(v, om)
		_na(v, 0.6)
		waar(v._romp or v._fase != "schrijft" if hulp != "gleuf" else v._raak.count(1) < v._raak.size() * 0.6, "%s, %s: van achteren naar voren" % [t, hulp])
		v.free()
	ruim_op()

## De kop met de buik zonder lichtje: het vlak wacht, hoe lang het ook duurt, en meldt alleen dat zijn lichtje nog moet. Zet het kind het aan de andere kant, dan komt de ander kijken.
func test_het_lichtje_zegt_wie_het_is() -> void:
	await hoofd()
	gelijk(Schrijver.vraag_om_lichtjes("chaa_los"), ["en_zijn_lichtje"], "wat Stip dan vraagt")
	for q: Array in [["chaa", "djiem"], ["djiem", "chaa"]]: for vorm: String in ["los", "begin"]: for hulp: String in ["gleuf", "pijlen", "hoofd"]:
		var wat := "%s %s, %s" % [q[0], vorm, hulp]
		var v := _vlak()
		v.vraag(q[0], vorm, hulp)
		var zei := _hoort(v)
		_haal(v, v._op_vlak() * Schrijver.romp("%s_%s" % [q[0], vorm])[0])
		_na(v, 25.0)
		gelijk([zei, v._romp], [["romp"], true], wat + ": hij wacht")
		_tik(v, v._op_vlak() * Schrijver.puntjes("%s_%s" % [q[1], vorm])[0])
		_na(v, 3.0)
		gelijk(zei, ["romp", "bekend " + q[1]], wat + ": de ander komt kijken")
		v.free()
	var v := _vlak()                                          # in hoofdstukje 21 kent het kind Djiem nog niet
	v.kent = PackedStringArray(["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa"])
	v.vraag("chaa", "los", "pijlen")
	var zei := _hoort(v)
	_haal(v, v._op_vlak() * Schrijver.romp("chaa_los")[0])
	_na(v, 0.6)
	_tik(v, v._op_vlak() * Schrijver.puntjes("djiem_los")[0])
	_na(v, 3.0)
	gelijk(zei, ["romp", "later djiem"], "Djiem is dan een letter van later")
	v.free()
	ruim_op()

## Schrijft het kind Daal waar Dhaal gevraagd is, of Haa waar de opgerolde Taa hoort, dan blijft die staan tot de lichtjes er zijn. Na vijf tellen groet Stip hem, en zegt ze hoeveel er nog missen.
func test_daal_en_haa_blijven_staan() -> void:
	await hoofd()
	for hulp: String in ["gleuf", "pijlen", "hoofd"]: for q: Array in [["dhaal", "los", 0, "nog daal 1"], ["dhaal", "eind", 0, "nog daal 1"], ["zaaj", "eind", 0, "nog raa 1"], ["marboeta", "los", 0, "nog haa 2"], ["marboeta", "eind", 0, "nog haa 2"], ["marboeta", "los", 1, "nog lichtje 1"]]:
		var wat := "%s %s, %s, %d lichtjes" % [q[0], q[1], hulp, q[2]]
		var v := _vlak()
		v.vraag(q[0], q[1], hulp)
		var zei := _hoort(v)
		_haal(v, v._op_vlak() * Schrijver.romp("%s_%s" % [q[0], q[1]])[0])
		_na(v, 0.6)
		for i in int(q[2]): _tik(v, v._gaten[i])
		_na(v, 4.0)
		gelijk(zei, ["romp"], wat + ": nog niets")
		_na(v, 2.5)
		gelijk(zei, ["romp", q[3]], wat)
		_na(v, 25.0)
		gelijk([zei, v._romp, v._lichtjes.size(), v._keer], [["romp", q[3]], true, q[2], 1], wat + ": hij blijft staan")
		for i in range(int(q[2]), v._gaten.size()): _tik(v, v._gaten[i])
		_na(v, 4.0)
		gelijk(zei.back(), "klaar %s 1" % q[0], wat + ": en dan is hij er")
		v.free()
	for q: Array in [["daal", 1, ["hoi_daal_nog_een_lichtje"]], ["haa", 2, ["nog_twee_lichtjes_erboven"]]]: gelijk(Schrijver.wat_nog(q[0], q[1]), q[2], "wat Stip dan zegt")
	ruim_op()

## Een kinderhand schrijft Daal, en zet het lichtje pas daarna.
func test_een_kinderhand_maakt_van_daal_dhaal() -> void:
	await hoofd()
	var goed := 0
	for i in 20:
		var v := _vlak()
		v.vraag("dhaal", "los", "hoofd")
		var zei := _hoort(v)
		var h := KinderHand.new(i * 11 + 5)
		h.soort = "wiebel"
		for l in h.hand([v._op_vlak() * Schrijver.romp("daal_los")[0]]): _haal(v, l)
		_na(v, 6.8)
		if v._romp and "nog daal 1" in zei: _tik(v, v._horen[0])
		_na(v, 4.0)
		goed += int(zei.back() == "klaar dhaal 1")
		v.free()
	print("      eerst Daal, dan zijn lichtje: %d van 20" % goed)
	waar(goed >= 15, "eerst Daal, dan zijn lichtje: %d van 20" % goed)
	ruim_op()

## Wie de opgerolde Taa nog niet kent hoort er niets van: twee lichtjes op Haa zoeken dan een plekje. (In verhaal 4 dus ook.)
func test_twee_lichtjes_op_haa() -> void:
	await hoofd()
	var was := Staat.nu
	Staat.nu = 19
	var v := _vlak()
	v.vraag("haa", "los", "pijlen")
	var zei := _hoort(v)
	for l: PackedVector2Array in [v._op_vlak() * Schrijver.romp("haa_los")[0]]: _haal(v, l)
	for p in Schrijver.puntjes("marboeta_los"): _tik(v, v._op_vlak() * p)
	_na(v, 3.0)
	waar(not zei.any(func(s: String) -> bool: return "marboeta" in s), "%s" % [zei])
	Staat.nu = 25                                           # en wie hem wel kent krijgt hem op bezoek
	v.vraag("haa", "los", "pijlen")
	zei.clear()
	_haal(v, v._op_vlak() * Schrijver.romp("haa_los")[0])
	for p in Schrijver.puntjes("marboeta_los"): _tik(v, v._op_vlak() * p)
	_na(v, 3.0)
	waar("bekend marboeta" in zei, "in hoofdstukje 25: %s" % [zei])
	v.free()
	Staat.nu = was
	ruim_op()

# ------------------------------------------------------------------ op een bord

## Elk woord heeft al zijn streken, en ze liggen over de letters uit het lettertype.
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

## Het kleine Alifje hangt boven Haa, los van haar en van de lichtjes van Dhaal, en het is hetzelfde teken als in het lettertype.
func test_het_kleine_alifje() -> void:
	var w: Dictionary = _woorden()[2]
	var s := Schrift.van(w)
	var st: Streken = Streken.van_woord(w)
	gelijk([s.letters[0]["tekens"].size(), st.tekens[0].size(), Schrift.klinker(w, 0)], [1, 1, "alifje"], "het teken is er")
	var a := s.vlak_streepje(0)
	var b := st.vlak_streepje(0)
	waar(a.get_center().distance_to(b.get_center()) < 0.03, "de streek ligt over het teken")
	waar(a.end.y < s.vlak(0).position.y and a.size.y > 2.0 * a.size.x, "rechtop, boven Haa")
	for i in s.letters.size(): if i > 0: waar(not s.vlak(i).intersects(b), "los van letter %d" % i)

## Klein op een bordje blijft het los van de letters en van het lichtje van Dhaal, en het staat rechtop.
func test_het_kleine_alifje_op_een_bordje() -> void:
	for w: Dictionary in [_woorden()[2]] + ([Woorden.woord("haadhaa_dhahab")] if not Woorden.woord("haadhaa_dhahab").is_empty() else []): for maat: int in [20, 22, 24, 26, 30]:
		var s := Schrift.van(w)
		var vorm := Opschrift._tekentje(s, 0, maat, "alifje")
		waar(not vorm.is_empty(), "%s op %d: het is er" % [w["latijn"], maat])
		var om := vorm[0]
		for r in vorm: om = om.merge(r)
		waar(om.size.y >= 2 * om.size.x, "%s op %d: rechtop (%s)" % [w["latijn"], maat, om.size])
		waar(om.size == Vector2i(2, 6) and vorm.size() == 12, "%s op %d: overal even dik, en geen krasje" % [w["latijn"], maat])
		for i in s.letters.size(): for r in Opschrift._heel(s, i, maat): waar(not vorm.any(func(t: Rect2i) -> bool: return t.intersects(r)), "%s op %d: raakt letter %d niet" % [w["latijn"], maat, i])

## Onder de hand: de letter die het kind schrijft past in beeld, op elk scherm, en is na het schrijven thuis in het bord. Zoals het kind hem leerde (los) is ook goed.
func test_schrijven_op_het_bord() -> void:
	await hoofd()
	for maat in MATEN: for q: Array in [[0, 0, ["begin", "los"]], [0, 2, ["eind", "los"]], [1, 0, ["begin", "los"]], [2, 1, ["eind", "los"]], [3, 0, ["begin", "los"]], [5, 4, ["los"]], [6, 3, ["eind", "los"]]]: for vorm: String in q[2]:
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

## Hele borden, zoals in het spel: het kind schrijft de letters van dit verhaal, met elke hulp, en het bord is af. Het kleine Alifje schrijft het nooit: dat springt mee met Haa.
func test_hele_borden_met_de_regie() -> void:
	for q: Array in [["choebz", {"wie": ["kind", "er", "kind"], "hulp": "gleuf", "streepje": ["", "", ""]}], ["djaras", {"wie": ["kind", "er", "kind"], "hulp": "pijlen", "streepje": ["", "", ""]}], ["haadhaa", {"wie": ["tas", "kind", "er"], "hulp": "pijlen", "streepje": ["", "", ""]}],
			["fiel", {"wie": ["kind", "er", "er"], "hulp": "hoofd", "streepje": ["", "", ""]}], ["manaara", {"wie": ["er", "er", "er", "er", "kind"], "hulp": "pijlen", "streepje": ["", "", "", "", ""]}], ["hadieja", {"wie": ["er", "er", "er", "kind"], "hulp": "gleuf", "streepje": ["", "", "", ""]}]]:
		if Woorden.woord(q[0]).is_empty(): continue
		var r := await _toneel()
		Staat.nu = Staat.BEGIN.size()
		Staat.gegevens["thuis"] = Staat.BEGIN[Staat.BEGIN.size()]["thuis"].duplicate()
		_gezegd.clear()
		waar(await _kind(r, r.schrijf_bord.bind(q[0], q[1])), q[0] + " is af")
		waar(r.bord.stand()["standen"].all(func(s: String) -> bool: return s == "goud"), "%s: %s" % [q[0], r.bord.stand()["standen"]])
		waar(not Staat.gegevens["geschreven"].has("alifje"), q[0] + ": het Alifje telt niet als geschreven")
		await _weg()
