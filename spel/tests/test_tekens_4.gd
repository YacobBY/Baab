# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## Het dubbel-teken van verhaal 4: twee kuiltjes in een streek. Wat er een is, hoe het groot onder de hand ligt, hoe het streepje erop meespringt, en hoe het er klein op een bord uitziet.

const MATEN: Array[Vector2] = [Vector2(344, 352), Vector2(344, 300), Vector2(429, 383), Vector2(590, 480)]
const VAK := Rect2(-40, -100, 200, 130)
const KENT := ["streepje", "krul", "istreepje", "rondje", "vogeltje", "dubbel"]

## Een woord dat er nog niet in woorden.json staat, voor deze proef: [wie, vorm, hoeveel tekens van de tekst, klinker].
static func _woord(teken: String, latijn: String, delen: Array) -> Dictionary:
	var ls := []
	var van := 0
	for d: Array in delen:
		ls.append({"wie": d[0], "vorm": d[1], "van": van, "tot": van + int(d[2]) - 1, "zegt": "klank_" + str(d[0]), "klinker": d[3], "tekst": ""})
		van += int(d[2])
	return {"ar": teken.replace("ـ", ""), "teken": teken, "latijn": latijn, "nl": "", "leesbaar": true, "letters": ls, "hokjes": range(ls.size()).map(func(i: int) -> Dictionary: return {"tekst": "", "letters": [i], "klank": ls[i]["zegt"], "dik": false}), "plaatje": ""}
static func woorden() -> Array: return [
	[_woord("\u062f\u064f\u0628\u0651", "proef_doebb", [["daal", "los", 2, "krul"], ["baa", "los", 2, "dubbel"]]), 1, false],
	[_woord("\u062f\u064f\u0643\u064e\u0651\u0640\u0627\u0646", "proef_doekkaan", [["daal", "los", 2, "krul"], ["kaaf", "begin", 4, "dubbel"], ["alif", "eind", 1, ""], ["noen", "los", 1, ""]]), 1, true],
	[_woord("\u0647\u0650\u0640\u0631\u0651", "proef_hirr", [["haa", "begin", 3, "istreepje"], ["raa", "eind", 2, "dubbel"]]), 1, false]]

func _vlak(maat := Vector2(344, 352)) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien", "sjien", "thaa", "zaaj", "haa"])
	_vp.add_child(v)
	return v
func _na(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)
func _haal(v: TekenVlak, l: PackedVector2Array) -> void:
	_pen_neer(v, l[0])
	for p in l: _pen_naar(v, p)
	_pen_op(v)
func _hoort(v: TekenVlak) -> Array:
	var zei := []
	v.nog.connect(func(wat: String, n: int) -> void: zei.append("nog %s %d" % [wat, n]))
	v.ander_teken.connect(func(wat: String) -> void: zei.append("ander " + wat))
	v.klaar.connect(func(u: Dictionary) -> void: zei.append("klaar %s %s" % [u["letter"], u["keer"]]))
	return zei
func _teken_op(l: Array, m: Vector2, keer := 1.0) -> Array:
	var zet := Transform2D(0.0, Vector2.ONE * keer, 0.0, m - Schrijver.kader(l).get_center() * keer)
	return l.map(func(x: PackedVector2Array) -> PackedVector2Array: return zet * x)

# ------------------------------------------------------------------ welk teken staat er

func test_de_streek() -> void:
	var l := Schrijver.romp("dubbel_boven")
	gelijk([l.size(), Schrijver.kuiltjes(l), Schrijver.puntjes("dubbel_boven").size()], [1, 2, 0], "twee kuiltjes in een streek, en geen lichtje")
	waar(l[0][0].x > l[0][-1].x + 40.0, "van rechts naar links")

func test_een_kinderhand_zet_het() -> void:
	for slof: float in [1.0, 1.5]: for q: Array in [["dubbel_boven", "dubbel"], ["rondje_boven", "rondje"], ["vogeltje_boven", "vogeltje"], ["krul_boven", "krul"], ["streepje_boven", "streepje"]]:
		var goed := 0
		var vrij := 0
		for i in 100:
			var h := KinderHand.new(i * 7 + 1)
			h.slof = slof
			var l := _teken_op(h.teken(q[0]), Vector2(60, -170))
			goed += int(Schrijver.klinker(l, VAK, 1.0, q[1], KENT) == q[1])
			vrij += int(Schrijver.klinker(l, VAK, 1.0, "", KENT) == "dubbel")
		print("      %s, slordigheid %.1f: %d van 100; en als het kind zelf kiest %d keer voor een dubbel-teken aangezien" % [q[1], slof, goed, vrij])
		waar(goed >= (95 if slof == 1.0 else 88), "%s, slordigheid %.1f: %d van 100" % [q[1], slof, goed])
		if q[1] == "dubbel": waar(vrij >= 80, "ook als het kind zelf kiest: %d" % vrij)
		else: waar(vrij <= 3, "een %s is geen dubbel-teken: %d van 100" % [q[1], vrij])

## Twee kuiltjes is goed: rond of hoekig, klein of groot, van allebei de kanten, of als twee losse bakjes. Een is nog niet af. Een streepje, een boog erboven of een rondje is er geen.
func test_wat_een_dubbel_teken_is() -> void:
	for q: Array in [["hoekig", "60,60 | 48,20 | 36,55 | 24,20 | 10,60", "dubbel"], ["van de andere kant", "0,60 10,30 25,30 32,55 40,30 55,30 65,60", "dubbel"], ["breed en laag", "90,40 70,22 50,38 30,20 5,40", "dubbel"], ["twee bakjes", "65,60 55,32 40,32 34,58 / 30,58 24,30 8,30 0,60", "dubbel"], ["drie kuiltjes", "90,60 80,30 65,55 55,30 40,55 30,30 15,60", "dubbel"],
			["een kuiltje", "40,60 35,30 15,30 5,60", "kuiltje"], ["een streepje", "60,60 15,35", "streepje"], ["een boog", "60,30 35,60 10,30", "anders"], ["een rondje", "45,60 60,45 45,30 30,45 45,60", "kuiltje"]]:
		for keer: float in [0.6, 1.0, 1.6]: gelijk(Schrijver.klinker(_teken_op(Schrijver.lees(q[1]), Vector2(45, -170), keer), VAK, 1.0, "dubbel", KENT), q[2], "%s, %.1f keer zo groot" % [q[0], keer])
	var gekras := 0
	for i in 100: gekras += int(Schrijver.klinker(_teken_op(KinderHand.new(i).krabbel(), Vector2(45, -170), 0.7), VAK, 1.0, "dubbel", KENT) == "dubbel")
	print("      gekrabbel: %d van 100 voor een dubbel-teken aangezien" % gekras)
	waar(gekras <= 12, "gekrabbel: %d van 100" % gekras)

## Kent het kind het nog niet, dan bestaat het niet: wat er in verhaal 2 en 3 stond is hetzelfde gebleven.
func test_wie_het_niet_kent_merkt_niets() -> void:
	for t: String in ["rondje_boven", "vogeltje_boven", "krul_boven", "streepje_boven", "istreepje_onder", "dubbel_boven"]: for gevraagd: String in ["", "krul", "vogeltje", "rondje", "streepje"]: for i in 10:
		var l := _teken_op(KinderHand.new(i * 7 + 1).teken(t), Vector2(60, -170 if t != "istreepje_onder" else 60))
		waar(not Schrijver.klinker(l, VAK, 1.0, gevraagd, KENT.slice(0, 5)) in ["dubbel", "kuiltje"], "%s, gevraagd: %s" % [t, gevraagd])

# ------------------------------------------------------------------ groot, om te schrijven

## Het bord komt dichterbij tot het groot genoeg is voor een vinger, helemaal in beeld. Dan staat het op zijn plek, met zijn streepje erop als dat er hoort.
func test_het_komt_dichterbij() -> void:
	await hoofd()
	for maat: Vector2 in MATEN: for q: Array in woorden():
		var naam: String = q[0]["latijn"]
		var i: int = q[1]
		var s := Schrift.van(q[0])
		gelijk([s.letters[i]["tekens"].size(), s.nul_vogel(i) != Vector2.INF], [2 if q[2] else 1, true], naam + ": het teken, en zijn streepje")
		var st: Streken = Streken.van_woord(q[0])
		gelijk(st.tekens[i].size(), 2 if q[2] else 1, naam + ": in streken ook")
		var v := _vlak(maat)
		v.leg_bord(q[0], ["goud", "goud", "goud", "goud"])
		v.vraag_letter(i, "gleuf")
		for hulp: String in ["gleuf", "pijlen", "hoofd"]:
			v.vraag_streepje(i, hulp)
			var k := Schrijver.kader([v._punt])
			gelijk(v.teken, "dubbel_boven", naam)
			waar(k.size.x > 84.0 and k.size.y > 60.0, "%s op %s: groot genoeg voor een vinger (%s)" % [naam, maat, k.size])
			waar(Rect2(Vector2.ZERO, maat).grow(-10.0).encloses(k.grow(v._dik)), "%s op %s: helemaal in beeld: %s" % [naam, maat, k])
			var zei := _hoort(v)
			_haal(v, v._op_vlak() * Schrijver.romp("dubbel_boven")[0])
			_na(v, 1.5)
			gelijk([zei, v.bord.letter_stand(i)], [["klaar dubbel 1"], "goud"], "%s, %s: geschreven" % [naam, hulp])
			var hij := v.bord.schrift().vlak(i).merge(v.bord.schrift().vlak_streepje(i))
			var top: float = v.bord._op_het_bord(hij.position * v.bord._maat).y
			waar(top >= 0.0 and top + hij.size.y * v.bord._maat * PixelVak.PX * v.bord._dicht_doel.z <= v.bord.size.y + 1.0, "%s op %s: de letter en zijn teken staan er dan helemaal op" % [naam, maat])
		v.free()
	ruim_op()

## De streek ligt over het teken uit het lettertype, en het streepje erop ook.
func test_de_streek_ligt_over_het_teken() -> void:
	const MAAT := 218
	for q: Array in woorden():
		var s := Schrift.van(q[0])
		var st: Streken = Streken.van_woord(q[0])
		var inkt := {}
		for r in s.strepen(q[1], MAAT, "tekens"): for x in range(r.position.x, r.end.x): inkt[Vector2i(x, r.position.y)] = true
		for l: PackedVector2Array in st.tekens[q[1]]:
			var ernaast := 0
			for p in l: ernaast += int(not inkt.has(Vector2i((p * MAAT / Schrift.HONDERD).floor())))
			waar(ernaast <= 2, "%s: %d van %d punten ernaast" % [q[0]["latijn"], ernaast, l.size()])

## Een kuiltje is nog niet af: het andere gloeit ernaast, en Stip mag het zeggen. Zet het kind het erbij, in een nieuwe haal, dan is het goed.
func test_nog_een_kuiltje() -> void:
	await hoofd()
	var heel := Schrijver.romp("dubbel_boven")[0]
	var tand := 0
	for i in range(heel.size() / 4, heel.size() * 3 / 4): if tand == 0 or heel[i].y < heel[tand].y: tand = i
	for kant: Array in [[heel.slice(0, tand + 1), heel.slice(tand), "rechts eerst"], [heel.slice(tand), heel.slice(0, tand + 1), "links eerst"]]:
		var v := _vlak()
		v.leg_bord(woorden()[0][0], ["goud", "goud"])
		v.vraag_streepje(1, "pijlen")
		var zei := _hoort(v)
		_haal(v, v._op_vlak() * (kant[0] as PackedVector2Array))
		_na(v, 1.5)
		gelijk(zei, [], kant[2] + ": nog even niets")
		_na(v, 1.0)
		gelijk([zei, v._mist.size(), v._lijnen.size()], [["nog kuiltje 1"], 1, 1], kant[2] + ": en dan gloeit het andere")
		waar(Rect2(Vector2.ZERO, v.size).encloses(Schrijver.kader(v._mist)), kant[2] + ": in beeld")
		if kant[2] == "rechts eerst": waar(Schrijver.kader(v._mist).get_center().distance_to(Schrijver.kader([v._op_vlak() * (kant[1] as PackedVector2Array)]).get_center()) < 30.0, "op zijn plek")
		_na(v, 3.0)
		_haal(v, v._op_vlak() * (kant[1] as PackedVector2Array))
		_na(v, 2.0)
		gelijk(zei, ["nog kuiltje 1", "klaar dubbel 1"], kant[2])
		v.free()
	ruim_op()

## Op de toeter, en overal waar een letter met een teken staat: "bb", met de losse klank, twee keer.
func test_de_klank() -> void:
	for q: Array in [["baa", "bb", "klank_baa"], ["sjien", "ssj", "klank_sjien"], ["thaa", "tth", "klank_thaa"]]:
		if Woorden.letter(q[0]).is_empty(): continue
		var k := Schrift.klank(q[0], true, "dubbel")
		gelijk([k["latijn"], k["hokjes"][0]["klank"], k["letters"].size()], [q[1], q[2], 1], q[0])
		waar(Streken.van_woord(k) != null, q[0] + ": in streken")

# ------------------------------------------------------------------ de letters van dit verhaal in het vlak

## In een haal, van de pijl af, met elke hulp: dan is hij af. In de gleuf loopt er de andere kant op geen licht mee; met de pijlen mag dat gewoon.
func test_elke_nieuwe_letter_in_het_vlak() -> void:
	await hoofd()
	for t: String in ["sjien_los", "sjien_begin", "thaa_los", "thaa_begin", "thaa_midden", "zaaj_los", "haa_los", "haa_begin"]:
		for hulp: String in ["gleuf", "pijlen", "hoofd"]:
			var v := _vlak()
			v.vraag(Schrijver.letter(t), Schrijver.vorm(t), hulp)
			waar(Rect2(Vector2.ZERO, v.size).encloses(v._kader().grow(v._dik)), t + " past in het vlak")
			var zei := _hoort(v)
			_haal(v, v._punt.duplicate())
			_na(v, 0.6)
			for g in v._gaten.duplicate():
				_pen_neer(v, g)
				_pen_op(v)
			_na(v, 4.0)
			gelijk(zei, ["klaar %s 1" % Schrijver.letter(t)], "%s, %s" % [t, hulp])
			v.vraag(Schrijver.letter(t), Schrijver.vorm(t), hulp)
			zei.clear()
			var om := v._punt.duplicate()
			om.reverse()
			_haal(v, om)
			_na(v, 0.6)
			waar(v._romp or v._fase != "schrijft" if hulp != "gleuf" else v._raak.count(1) < v._raak.size() / 2, "%s, %s: van achteren naar voren" % [t, hulp])
			v.free()
	ruim_op()

## Op een bord onder de hand: Haa pakt zijn buur vast, en los schrijven waar hij een hand geeft is ook goed.
func test_haa_op_een_bord() -> void:
	await hoofd()
	for maat: Vector2 in MATEN: for vorm: String in ["begin", "los"]:
		var v := _vlak(maat)
		v.leg_bord(woorden()[2][0], ["dof", "goud"])
		v.vraag_letter(0, "pijlen")
		var zei := _hoort(v)
		var l := Schrijver.romp("haa_" + vorm)[0]
		var zet := Transform2D(0.0, Vector2.ONE * v._schaal * 0.9, 0.0, Schrijver.kader([v._punt]).get_center() - Schrijver.kader([l]).get_center() * v._schaal * 0.9)
		waar(Rect2(Vector2.ZERO, maat).encloses(Schrijver.kader([v._punt])), "in beeld op %s" % maat)
		_haal(v, zet * l)
		_na(v, 4.0)
		gelijk(zei, ["klaar haa 1"], "%s op %s" % [vorm, maat])
		v.free()
	ruim_op()

# ------------------------------------------------------------------ klein, op een bord in de plek

## Klein zijn de twee kuiltjes nog open, en raakt het teken geen letter en geen lichtje.
func test_klein_zijn_de_kuiltjes_open() -> void:
	for q: Array in woorden(): for maat: int in [20, 22, 26, 30]:
		var s := Schrift.van(q[0])
		var vorm := Opschrift._tekentje(s, q[1], maat, "dubbel")
		var inkt := {}
		for r in vorm: for x in range(r.position.x, r.end.x): for y in range(r.position.y, r.end.y): inkt[Vector2i(x, y)] = true
		for k in s.letters.size(): for r in Opschrift._heel(s, k, maat): waar(not vorm.any(func(t: Rect2i) -> bool: return t.intersects(r)), "%s op %d: raakt letter %d niet" % [q[0]["latijn"], maat, k])
		var laag := -999
		for p: Vector2i in inkt: laag = maxi(laag, p.y)
		var open := 0                                        # leeg, met inkt aan allebei de kanten en eronder
		for x in range(-99, 9): if not inkt.has(Vector2i(x, laag - 2)) and inkt.has(Vector2i(x, laag)) or not inkt.has(Vector2i(x, laag - 2)) and inkt.has(Vector2i(x, laag - 1)): open += 1
		waar(open >= 4, "%s op %d: de kuiltjes zijn open (%d)" % [q[0]["latijn"], maat, open])

# ------------------------------------------------------------------ met de regie

## Een heel bord, zoals in het spel: het kind schrijft de letters en hun tekens, met elke hulp, en het bord is af. Sjien zegt bij het derde lichtje "Stip! Stip! Stip!".
func test_een_heel_bord_met_de_regie() -> void:
	for q: Array in [["doebb", {"wie": ["kind", "kind"], "hulp": ["gleuf", "pijlen"], "streepje": ["", "gleuf"]}], ["doekkaan", {"wie": ["er", "kind", "er", "er"], "hulp": "pijlen", "streepje": ["", "pijlen", "", ""]}],
			["sjaaj", {"wie": ["kind", "er", "er"], "hulp": "gleuf", "streepje": ["", "", ""]}], ["hoenaa", {"wie": ["kind", "er", "er"], "hulp": "hoofd", "streepje": ["", "", ""]}], ["thoem", {"wie": ["kind", "er", "er"], "hulp": "pijlen", "streepje": ["", "", ""]}]]:
		if Woorden.woord(q[0]).is_empty(): continue
		var r := await _toneel()
		Staat.nu = Staat.BEGIN.size()
		Staat.gegevens["thuis"] = Staat.BEGIN[Staat.BEGIN.size()]["thuis"].duplicate()
		_gezegd.clear()
		waar(await _kind(r, r.schrijf_bord.bind(q[0], q[1])), q[0] + " is af")
		waar(r.bord.stand()["standen"].all(func(s: String) -> bool: return s == "goud"), "%s: %s" % [q[0], r.bord.stand()["standen"]])
		if q[0] == "sjaaj": waar("stip_stip_stip" in _gezegd, "drie lichtjes: %s" % [_gezegd])
		if q[1]["wie"].any(func(w: String) -> bool: return w == "kind") and "dubbel" in Woorden.woord(q[0])["letters"].map(func(l: Dictionary) -> String: return l["klinker"]): waar(Staat.gegevens["geschreven"].has("dubbel"), q[0] + ": het dubbel-teken telt")
		await _weg()
