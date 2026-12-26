# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De tekens en letters van verhaal 3 in het tekenvlak, op een bord en op de toeter: het rondje, het vogeltje op Alif, Kaaf die op zijn krul wacht, en Laam en Alif die elkaar in de armen vallen.
## Hoe het oordeel ze uit elkaar houdt staat in test_schrijver_3.gd.

const MATEN: Array[Vector2] = [Vector2(344, 352), Vector2(344, 300), Vector2(429, 383), Vector2(590, 480)]

func _vlak(maat := Vector2(344, 352)) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	v.kent = PackedStringArray(["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam", "miem", "sien"])
	_vp.add_child(v)
	return v
func _na(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)
func _haal(v: TekenVlak, l: PackedVector2Array) -> void:
	_pen_neer(v, l[0])
	for p in l: _pen_naar(v, p)
	_pen_op(v)
func _hoort(v: TekenVlak) -> Array:
	var zei := []
	v.romp_af.connect(func() -> void: zei.append("romp"))
	v.andere.connect(func(soort: String, wie: String) -> void: zei.append(soort + " " + wie))
	v.klaar.connect(func(u: Dictionary) -> void: zei.append("klaar %s %s" % [u["letter"], u["keer"]]))
	return zei

# ------------------------------------------------------------------ welk teken staat er

const VAK := Rect2(-40, -100, 200, 130)
func _teken_op(l: Array, m: Vector2, keer := 1.0) -> Array:
	var zet := Transform2D(0.0, Vector2.ONE * keer, 0.0, m - Schrijver.kader(l).get_center() * keer)
	return l.map(func(x: PackedVector2Array) -> PackedVector2Array: return zet * x)

## Gemeten, over 100: het rondje 100 %, het vogeltje 100 %; anderhalf keer zo slordig ook. En ze maken de andere niet lastiger.
func test_een_kinderhand_zet_ze() -> void:
	for slof: float in [1.0, 1.5]: for q: Array in [["rondje_boven", "rondje"], ["vogeltje_boven", "vogeltje"], ["krul_boven", "krul"], ["streepje_boven", "streepje"]]:
		var goed := 0
		for i in 100:
			var h := KinderHand.new(i * 7 + 1)
			h.slof = slof
			goed += int(Schrijver.klinker(_teken_op(h.teken(q[0]), Vector2(60, -170)), VAK, 1.0, q[1], Schrijver.KLINKERS.keys()) == q[1])
		waar(goed >= (96 if slof == 1.0 else 90), "%s, slordigheid %.1f: %d van 100" % [q[1], slof, goed])

## Is er een rondje gevraagd, dan is elke lus er een: klein, groot, van de andere kant, twee keer rond, met een staartje, of nog een stukje open. Een streep, een boog of een stip niet.
func test_wat_een_rondje_is() -> void:
	for q: Array in [["rond", "45,60 60,45 45,30 30,45 45,60", "rondje"], ["van de andere kant", "45,60 30,45 45,30 60,45 45,60", "rondje"], ["nog open", "50,60 32,55 32,35 50,30 60,42", "rondje"], ["een negen", "60,55 50,64 38,60 36,48 46,40 58,46 60,56 59,35 50,18 36,12", "rondje"],
			["een ei", "45,70 58,45 45,25 32,45 45,70", "rondje"], ["een boogje", "60,60 35,45 60,25", "anders"], ["een streepje", "30,40 60,55", "streepje"], ["een golfje", "20,40 35,48 50,40 65,48 80,40", "streepje"]]:
		for keer: float in [0.6, 1.0, 1.8]: gelijk(Schrijver.klinker(_teken_op(Schrijver.lees(q[1]), Vector2(45, -170), keer), VAK, 1.0, "rondje", ["streepje", "krul", "istreepje", "rondje"]), q[2], "%s, %.1f keer zo groot" % [q[0], keer])
	var twee := PackedVector2Array()
	for i in 60: twee.append(Vector2.from_angle(i / 30.0 * TAU) * (20.0 + i * 0.05) + Vector2(60, -170))
	gelijk(Schrijver.klinker([twee], VAK, 1.0, "rondje"), "rondje", "twee keer rond")
	gelijk(Schrijver.klinker([PackedVector2Array([Vector2(60, -170)])], VAK, 1.0, "rondje"), "leeg", "een stip is geen rondje")

## Mag het kind op de toeter zelf kiezen, dan is het pas een krul als de staart langer is dan de lus breed is. Kent het het rondje nog niet, dan is elke lus een krul, zoals in verhaal 2.
func test_rondje_of_krul() -> void:
	var ken := ["streepje", "krul", "istreepje", "rondje"]
	for q: Array in [["rond", "45,60 60,45 45,30 30,45 45,60", "rondje"], ["met een kort staartje", "45,60 60,45 45,30 30,45 45,60 52,64", "rondje"], ["een krul", "46,170 15,193 28,214 40,199 21,168 -7,160", "krul"], ["een negen", "60,55 50,64 38,60 36,48 46,40 58,46 60,56 59,35 50,10 36,0", "krul"]]:
		var l := _teken_op(Schrijver.lees(q[1]), Vector2(60, -170))
		gelijk([Schrijver.klinker(l, VAK, 1.0, "", ken), Schrijver.klinker(l, VAK, 1.0, "", ken.slice(0, 3)), Schrijver.klinker(l, VAK, 1.0, "krul", ken)], [q[2], "krul", "krul"], q[0])

## Van een vogeltje maakt een kind een 2, een z of een s, of het zet het haakje en het streepje los neer. Een streep, een boog of een rondje is er geen.
func test_wat_een_vogeltje_is() -> void:
	for q: Array in [["een z", "20,60 55,60 | 20,20 | 58,22", "vogeltje"], ["een 2 in spiegelbeeld", "50,58 28,62 20,46 40,34 55,30 15,14", "vogeltje"], ["los neergezet", "50,60 30,62 22,46 45,38 / 55,34 12,16", "vogeltje"], ["een streepje", "60,60 15,35", "streepje"], ["een boog", "60,60 35,45 60,25", "anders"], ["een rondje", "45,60 60,45 45,30 30,45 45,60", "rondje"]]:
		gelijk(Schrijver.klinker(_teken_op(Schrijver.lees(q[1]), Vector2(60, -170)), VAK, 1.0, "vogeltje", Schrijver.KLINKERS.keys()), q[2], q[0])

# ------------------------------------------------------------------ groot, om te schrijven

## Net als de krul: het bord komt dichterbij tot het teken groot genoeg is voor een vinger, helemaal in beeld. Is het af, dan staat het op zijn plek, bij het vogeltje met zijn streepje erop.
func test_ze_komen_dichterbij() -> void:
	await hoofd()
	for maat: Vector2 in MATEN: for q: Array in [["lajl", 1, "rondje"], ["jawm", 1, "rondje"], ["man", 1, "rondje"], ["ism", 1, "rondje"], ["anaa", 0, "vogeltje"], ["anta", 0, "vogeltje"], ["arnab", 0, "vogeltje"], ["arnab", 1, "rondje"], [Schrift.klank("laam", false, "rondje"), 0, "rondje"]]:
		var naam: String = q[0] if q[0] is String else q[0]["latijn"]
		var v := _vlak(maat)
		v.leg_bord(q[0], ["goud", "goud", "goud", "goud"], {} if q[0] is String else {"heel": true})
		v.vraag_letter(q[1], "gleuf")
		var gewoon := v.bord.schaal()
		for hulp: String in ["gleuf", "pijlen", "hoofd"]:
			v.vraag_streepje(q[1], hulp)
			var k := Schrijver.kader([v._punt])
			gelijk(v.teken, str(q[2]) + "_boven", naam)
			waar(k.size.x > 72.0 and k.size.y > 84.0, "%s op %s: groot genoeg voor een vinger (%s)" % [naam, maat, k.size])
			waar(Rect2(Vector2.ZERO, maat).grow(-12.0).encloses(k.grow(v._dik)), "%s op %s: helemaal in beeld: %s" % [naam, maat, k])
			var uit := _hoort(v)
			for l in Schrijver.romp(v.teken): _haal(v, v._op_vlak() * l)
			_na(v, 1.5)
			gelijk([uit.back(), v.bord.letter_stand(q[1])], ["klaar %s 1" % q[2], "goud"], "%s, %s: geschreven" % [naam, hulp])
			if q[2] != "vogeltje": waar(is_equal_approx(v.bord.schaal(), gewoon), "%s: het bord is weer gewoon" % naam)
			else: _zit_er_helemaal_op(v.bord, 0, "%s op %s, net geschreven" % [naam, maat])
		v.free()
	ruim_op()

## Alif met zijn vogeltje en het a-streepje daarboven, als het bord stilligt.
func _zit_er_helemaal_op(b: TekenBord, i: int, wat: String) -> void:
	var s := b.schrift()
	var hij := s.vlak(i).merge(s.vlak_streepje(i))
	var hier := Rect2(b._op_het_bord(hij.position * b._maat), hij.size * b._maat * PixelVak.PX * b._dicht_doel.z)
	waar(hier.position.y >= 0.0 and hier.end.y <= b.size.y + 1.0, "%s: het vogeltje staat er helemaal op: %s in %s" % [wat, hier, b.size])

## Zit er al een vogeltje op Alif, en is de letter ernaast aan de beurt (Raa in arnab)? Dan ging de kop van dat vogeltje er boven half af. Nu gaat het bord een stukje naar achteren, en blijft
## alles groot genoeg voor een vinger. Schrijft het kind Alif zelf, dan is er nog geen vogeltje, en blijft het bord zoals het was.
func test_het_vogeltje_blijft_erop() -> void:
	await hoofd()
	var minst := 1.0
	for maat: Vector2 in MATEN: for q: Array in [["arnab", ["goud", "weg", "weg", "weg"], 1], ["anaa", ["goud", "dof", "dof"], 1], ["anta", ["goud", "dof", "dof"], 1]]:
		var v := _vlak(maat)
		v.leg_bord(q[0], q[1])
		v.vraag_letter(q[2], "hoofd")
		_zit_er_helemaal_op(v.bord, 0, "%s op %s, bij de volgende letter" % [q[0], maat])
		var k := Schrijver.kader([v._punt])
		waar(Rect2(Vector2.ZERO, maat).encloses(k.grow(v._dik * 0.8)), "%s op %s: en die letter ook: %s" % [q[0], maat, k])
		waar(k.size.length() > 90.0, "%s op %s: groot genoeg voor een vinger: %s" % [q[0], maat, k.size])
		minst = minf(minst, v.bord._dicht_doel.z)
		v.free()
		v = _vlak(maat)
		v.leg_bord(q[0], ["weg", "dof", "dof", "dof"])
		v.vraag_letter(0, "hoofd")
		gelijk(v.bord._dicht_doel.z, 1.0, "%s op %s: bij Alif zelf blijft het bord zoals het was" % [q[0], maat])
		v.free()
	waar(minst < 1.0 and minst > TekenBord.VERDERAF_VOGEL, "het bord ging naar achteren, en niet verder dan het mag: %.2f" % minst)
	ruim_op()

## Het rondje mag met alleen de pijlen beide kanten op. In de gleuf gaat het zoals de pijl wijst: de andere kant op loopt er geen licht mee.
func test_het_rondje_twee_kanten_op() -> void:
	await hoofd()
	for q: Array in [["pijlen", ["klaar rondje 1"]], ["hoofd", ["klaar rondje 1"]], ["gleuf", []]]:
		var v := _vlak()
		v.leg_bord("lajl", ["goud", "goud", "goud"])
		v.vraag_streepje(1, q[0])
		var zei := _hoort(v)
		var om := v._op_vlak() * Schrijver.romp("rondje_boven")[0]
		om.reverse()
		_haal(v, om)
		_na(v, 1.0)
		gelijk(zei, q[1], q[0])
		v.free()
	ruim_op()

# ------------------------------------------------------------------ Kaaf

## In de gleuf eerst de kar, en dan wijst de pijl naar zijn krul: dan vraagt Stip erom, een keer. Met alleen de pijlen en uit het hoofd net zo, en dan wacht het vlak, hoe lang het ook duurt.
func test_kaaf_wacht_op_zijn_krul() -> void:
	await hoofd()
	for vorm: String in ["los", "begin", "eind"]: for hulp: String in ["gleuf", "pijlen", "hoofd"]:
		var v := _vlak()
		v.vraag("kaaf", vorm, hulp)
		var zei := _hoort(v)
		var l := Schrijver.romp("kaaf_" + vorm)
		_haal(v, v._op_vlak() * l[0])
		_na(v, 0.6)
		gelijk(zei, ["romp"], "%s, %s: en zijn krul?" % [vorm, hulp])
		_na(v, 25.0)
		gelijk([zei, v.stand()["lijnen"], v.stand()["keer"]], [["romp"], 1, 1], "%s, %s: zijn kar blijft staan" % [vorm, hulp])
		_haal(v, v._op_vlak() * l[1])
		_na(v, 0.6)
		gelijk(zei, ["romp", "klaar kaaf 1"], "%s, %s: en dan is hij af" % [vorm, hulp])
		v.free()
	ruim_op()

## Schrijft het kind hem in een adem af, dan zegt niemand iets. En zet het er een lichtje in, dan wacht het vlak nog steeds op zijn krul.
func test_kaaf_in_een_adem_en_met_een_stip() -> void:
	await hoofd()
	for hulp: String in ["gleuf", "pijlen"]:
		var v := _vlak()
		v.vraag("kaaf", "los", hulp)
		var zei := _hoort(v)
		for l in Schrijver.romp("kaaf_los"): _haal(v, v._op_vlak() * l)
		_na(v, 0.6)
		waar("klaar kaaf 1" in zei, "%s: %s" % [hulp, zei])
		v.free()
	var v := _vlak()
	v.vraag("kaaf", "los", "pijlen")
	var zei := _hoort(v)
	_haal(v, v._op_vlak() * Schrijver.romp("kaaf_los")[0])
	var m := v._op_vlak() * Schrijver.kader([Schrijver.romp("kaaf_los")[1]]).get_center()
	_pen_neer(v, m)
	_pen_op(v)
	_na(v, 4.0)
	gelijk(zei, ["romp"], "een stip is geen krul")
	v.free()
	ruim_op()

## Vooraan in een woord houdt hij zijn buur vast met zijn voet, en niet met de arm waarmee hij zwaait.
func test_kaaf_zwaait_en_houdt_vast() -> void:
	await hoofd()
	var v := _vlak()
	v.leg_bord("kitaab", ["dof", "dof", "goud", "goud"])
	v.vraag_letter(0, "gleuf")
	var voet := v._streek.rfind(0)
	var taa := v.bord.past(1) * Schrijver.romp("taa_midden")[0][0]
	waar(v._punt[voet].distance_to(taa) < 3.0, "zijn voet komt tot aan Taa")
	waar(v._punt[-1].distance_to(v._punt[0]) < 20.0, "zijn arm eindigt op zijn rug")
	var s: Streken = Streken.van_woord(Woorden.woord("kitaab"))
	waar(s.lijnen[0][0][-1].distance_to(s.lijnen[1][0][0]) < 1.0 and s.lijnen[0][1][-1].distance_to(s.lijnen[0][0][0]) < 9.0, "op het bord ook")
	v.free()
	ruim_op()

# ------------------------------------------------------------------ Laam en Alif

## Op een bord zijn het twee letters, elk met zijn eigen helft: Laam eerst, en dan Alif van boven, schuin omlaag. Laam mag ook gewoon recht zijn, zoals hij vooraan staat.
func test_laam_en_alif_knuffelen() -> void:
	await hoofd()
	var w := Woorden.woord("laa")
	gelijk(w["letters"].map(func(l: Dictionary) -> String: return "%s_%s" % [l["wie"], l["vorm"]]), ["laam_knuffel", "alif_knuffel"], "hun vorm")
	var s := Schrift.van(w)
	waar(s.letters[0]["romp"] != s.letters[1]["romp"] and s.nul(0) == s.nul(1), "elk een eigen helft, op dezelfde plek")
	for maat: Vector2 in MATEN: for eerst: String in ["laam_knuffel", "laam_begin", "laam_los"]:
		var v := _vlak(maat)
		var zei := _hoort(v)
		v.leg_bord("laa", ["dof", "dof"])
		v.vraag_letter(0, "pijlen")
		var l := Schrijver.romp(eerst)
		var k := Schrijver.kader(l)
		var zet := Transform2D(0.0, Vector2.ONE * v._schaal * 0.8, 0.0, Schrijver.kader([v._punt]).get_center() - k.get_center() * v._schaal * 0.8)
		_haal(v, zet * l[0])
		_na(v, 4.0)
		gelijk(zei, ["klaar laam 1"], "%s op %s" % [eerst, maat])
		v.vraag_letter(0, "gleuf")
		var hier := Schrijver.kader([v._punt])
		waar(Rect2(Vector2.ZERO, maat).grow(-6.0).encloses(hier) and hier.get_center().distance_to(v.bord.position + v.bord.vlak_van(0).get_center()) < 6.0, "Laam ligt op zijn plek, en in beeld, op %s: %s" % [maat, hier])
		zei.clear()
		zei.append("klaar laam 1")
		v.vraag_letter(1, "gleuf")
		waar(v._punt[0].y < v._punt[-1].y - 60.0 and v._punt[0].x < v._punt[-1].x, "Alif gaat omlaag, naar Laam toe")
		waar(Rect2(Vector2.ZERO, maat).grow(-6.0).encloses(Schrijver.kader([v._punt])), "en is helemaal in beeld op %s" % maat)
		_haal(v, v._punt.duplicate())
		_na(v, 1.5)
		gelijk(zei, ["klaar laam 1", "klaar alif 1"], "en ze zijn af")
		v.free()
	var toet := Schrift.klank("laam", true)
	gelijk([toet["ar"], toet["letters"].map(func(l: Dictionary) -> String: return l["vorm"])], ["لَا", ["knuffel", "knuffel"]], "op de toeter ook")
	ruim_op()

## De nummers in Schrift (MET_VOGEL en KNUFFEL) horen bij precies dit lettertype: samen zijn de delen weer het hele teken.
func test_de_nummers_kloppen_met_het_lettertype() -> void:
	for tabel: Dictionary in [Schrift.MET_VOGEL, Schrift.KNUFFEL]: for nr: int in tabel:
		var heel := Schrift._om([[nr, Vector2.ZERO]])
		var delen := Schrift._om(tabel[nr].map(func(q: Array) -> Array: return q.duplicate()))
		waar(heel.position.distance_to(delen.position) < 0.012 and heel.end.distance_to(delen.end) < 0.012, "teken %d: %s en %s" % [nr, heel, delen])

# ------------------------------------------------------------------ klein, op een bord in de plek

## Op elk bord van verhaal 3 is het rondje een rondje, met een open gat, en raakt het geen letter en geen lichtje. Dan ziet niemand het voor een lichtje aan.
const BORDEN := {"lajl": [31, 30], "jawm": [29, 28], "tamr": [36, 29], "ism": [36, 27], "man_anta": [72, 34], "antoem": [37, 37], "anaa_arnab": [75, 33], "aw": [17, 33], "arnab": [46, 33]}
func test_klein_is_het_rondje_ook_een_rondje() -> void:
	for w: String in BORDEN:
		var h := Opschrift._past(w, BORDEN[w][0], BORDEN[w][1])
		var s := Schrift.van(Woorden.woord(w))
		var gezien := 0
		for i in s.letters.size():
			var klinker := Schrift.klinker(Woorden.woord(w), i)
			if not klinker in ["rondje", "vogeltje"]: continue
			gezien += 1
			var vorm := Opschrift._tekentje(s, i, h["maat"], klinker)
			var inkt := {}
			for r in vorm: for x in range(r.position.x, r.end.x): inkt[Vector2i(x, r.position.y)] = true
			for k in s.letters.size(): for r in Opschrift._heel(s, k, h["maat"]): waar(not vorm.any(func(q: Rect2i) -> bool: return q.intersects(r)), "%s: het %s van letter %d raakt letter %d niet" % [w, klinker, i, k])
			if klinker != "rondje": continue
			var om := vorm[0]
			for r in vorm: om = om.merge(r)
			var gat := 0
			for y in range(om.position.y, om.end.y): for x in range(om.position.x, om.end.x): gat += int(not inkt.has(Vector2i(x, y)) and [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].all(func(d: Vector2i) -> bool: return range(1, 5).any(func(n: int) -> bool: return inkt.has(Vector2i(x, y) + d * n))))
			waar(gat >= 6, "%s: het gat is open (%d)" % [w, gat])
		waar(gezien > 0, w)

# ------------------------------------------------------------------ de toeter

## Met een rondje stoot hij niet: er komt een pufje, en Laam zegt alleen zichzelf. Een streepje maakt er "la!" van, en daarna mag het rondje weer.
func test_de_toeter_met_een_rondje() -> void:
	var r := await _toneel()
	Staat.nu = 12
	Staat.gegevens["thuis"] = ["baa", "alif", "noen", "raa", "taa", "waaw", "daal", "jaa", "kaaf", "laam"]
	r.toeter("laam", false, "rondje")
	var t: Toeter = r.bordwerk()._toeter
	gelijk([t.vlak.bord.woord, t.vlak.bord.klinker(0)], ["l", "rondje"], "Laam, nog zonder rondje")
	gelijk(await _kind(r, r.toeter_streepje.bind("gleuf")), true, "het rondje")
	gelijk([t._zegt, t._puft, t._stoot], ["l", true, 0.0], "een pufje, en geen stoot")
	gelijk(_gezegd.filter(func(z: String) -> bool: return z.begins_with("klank_") or z.begins_with("stuk_")), ["klank_laam"], "hij zegt: l")
	gelijk(Staat.gegevens["geschreven"]["rondje"]["gleuf"], 1, "het telt")
	r.toeter_weg()
	await _weg()

## Alif vooraan heeft zijn vogeltje op zijn hoofd, met een i-streepje onder zijn voet, en met een rondje komt er alleen lucht uit.
func test_alif_vooraan() -> void:
	for q: Array in [["streepje", "أَ", "a", "stuk_a"], ["krul", "أُ", "oe", "stuk_oe"], ["istreepje", "إِ", "i", "stuk_i"], ["rondje", "أْ", "", "klank_alif"]]:
		for lang: bool in [false, true]:
			var k := Schrift.klank("alif", lang, q[0])
			gelijk([k["ar"], k["latijn"], k["hokjes"][0]["klank"], k["letters"].size()], [q[1], q[2], q[3], 1], "Alif met %s, lang %s" % [q[0], lang])
		var s := Schrift.van(Schrift.klank("alif", false, q[0]))
		waar(s.nul_vogel(0) != Vector2.INF, "%s: het vogeltje is er" % q[0])
		waar(Streken.van_woord(Schrift.klank("alif", false, q[0])) != null, "%s: en in streken" % q[0])
	var boven := Schrift.van(Schrift.klank("alif")).vlak(0)
	waar(Streken._maat_van((Streken.van_woord(Schrift.klank("alif", false, "istreepje")) as Streken).tekens[0]).end.y > boven.end.y + 0.05, "bij de i zit het onder zijn voet")
