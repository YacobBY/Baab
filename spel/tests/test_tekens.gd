# SPDX-License-Identifier: GPL-3.0-or-later
extends Toneelproef
## De drie klinkertekens: het a-streepje, de oe-krul en het i-streepje. Welk staat er (Schrijver.klinker), hoe de krul groot genoeg wordt voor een vinger en weer op zijn plek springt
## (ui/tekenbord.gd), hoe ze er klein uitzien (ui/opschrift.gd), twee lichtjes, en de lijn in de lucht. Gemeten met de nagemaakte kinderhand (kinderhand.gd); de lotingen liggen vast.

const VERHAAL_1 := {"baab": [40, 14], "naab": [40, 17], "naar": [32, 18], "ranaa": [30, 18], "baabaa": [38, 17]}
const VERHAAL_2 := {"toet": [39, 32], "noeraa": [34, 32], "noer": [30, 32], "banaat": [37, 22], "nabaat": [37, 22], "baried": [34, 24], "jaaraa": [24, 19], "daar": [22, 18], "jad": [18, 19]}

func _deel(goed: int, van: int) -> float: return 100.0 * goed / maxi(van, 1)

# ------------------------------------------------------------------ welk teken staat er

## Een kinderhand zet elk teken bij een letter van gewone grootte. Gemeten, over 200: de krul 97 %, de streepjes 99 %; anderhalf keer zo slordig 96 en 97 %.
func test_een_kinderhand_zet_elk_teken() -> void:
	var vak := Rect2(-40, -100, 200, 130)
	for slof: float in [1.0, 1.5]:
		for q: Array in [["krul_boven", "krul", Vector2(60, -170)], ["streepje_boven", "streepje", Vector2(60, -170)], ["istreepje_onder", "istreepje", Vector2(60, 80)]]:
			var goed := 0
			for i in 100:
				var h := KinderHand.new(i * 7 + 1)
				h.slof = slof
				var l := h.teken(q[0])
				var zet := Transform2D(0.0, q[2] - Schrijver.kader(l).get_center())
				goed += int(Schrijver.klinker(l.map(func(x: PackedVector2Array) -> PackedVector2Array: return zet * x), vak) == q[1])
			waar(goed >= (94 if slof == 1.0 else 90), "%s, slordigheid %.1f: %d van 100" % [q[1], slof, goed])

## Een kind maakt van een krul een negen, een kleine Waaw, een zes of een rondje: dat is allemaal goed, groot en klein. Een boog, een golfje of gekras is geen krul.
func test_wat_een_krul_is() -> void:
	var vak := Rect2(0, 0, 90, 120)
	for q: Array in [["een negen", "60,55 50,64 38,60 36,48 46,40 58,46 60,56 59,35 50,18 36,12", "krul"], ["een kleine Waaw", "62,40 45,40 45,60 62,62 66,45 60,20 35,5", "krul"], ["een zes", "55,60 40,50 32,30 42,15 55,25 45,35 34,28", "krul"],
			["een rondje", "45,60 60,45 45,30 30,45 45,60", "krul"], ["van de andere kant", "-7,160 20,168 41,200 27,215 15,192 46,170", "krul"], ["een halve maan", "60,60 35,45 60,25", "anders"],
			["heen en weer", "20,40 80,45 20,50 80,55 20,60", "anders"], ["een golfje", "20,40 35,48 50,40 65,48 80,40", "streepje"], ["een komma", "50,50 55,40 50,25 35,15", "streepje"]]:
		var l := Schrijver.lees(q[1])
		var m := Schrijver.kader(l).get_center()
		for keer: float in [0.8, 1.6]:
			gelijk(Schrijver.klinker([Transform2D(0.0, Vector2.ONE * keer, 0.0, Vector2(45, -55) - m * keer) * l[0]], vak), q[2], "%s, %.1f keer zo groot" % [q[0], keer])
	gelijk([Schrijver.klinker([], vak), Schrijver.klinker([PackedVector2Array([Vector2(40, -30)])], vak)], ["leeg", "leeg"], "niets, en een tikje")
	waar(Schrijver.klinker([Transform2D(0.0, Vector2.ONE * 1.4, 0.0, Vector2.ZERO) * Schrijver.romp("waaw_los")[0]], vak) != "krul", "zo groot als een letter is het een Waaw")

# ------------------------------------------------------------------ de krul groot

func _bordvlak(woord: Variant, maat: Vector2, hoe := {}) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = maat
	_vp.add_child(v)
	v.leg_bord(woord, ["goud", "goud", "goud", "goud"], hoe)
	return v

## Op elk vlak, in elk woord en op de toeter wordt de krul zo groot als een letter, helemaal in beeld. Hij ligt dan precies over de plek waar hij straks klein staat. Is hij af, dan is het bord
## weer gewoon, en is de krul te zien.
func test_de_krul_komt_dichterbij() -> void:
	await hoofd()
	var klanken: Array = ["baa", "noen", "raa", "taa", "waaw", "daal", "jaa"].map(func(l: String) -> Dictionary: return Schrift.klank(l, false, "krul"))
	for maat: Vector2 in [Vector2(344, 352), Vector2(344, 300), Vector2(429, 383), Vector2(460, 440), Vector2(590, 480)]: for w: Variant in ["toet", "noeraa", "noer"] + klanken:
		var naam: String = w if w is String else w["latijn"]
		var v := _bordvlak(w, maat, {} if w is String else {"heel": true})
		v.vraag_letter(0, "gleuf")
		var gewoon := v.bord.schaal()
		v.vraag_streepje(0, "gleuf")
		var k := Schrijver.kader([v._punt])
		gelijk(v.teken, "krul_boven", naam)
		waar(k.size.y > 105.0 and k.size.y > 0.3 * maat.y, "%s op %s: groot genoeg voor een vinger (%s)" % [naam, maat, k.size])
		waar(Rect2(Vector2.ZERO, maat).grow(-14.0).encloses(k.grow(v._dik)), "%s op %s: helemaal in beeld: %s" % [naam, maat, k])
		waar(v._dik < 0.2 * k.size.x, "en de lus blijft open: de streek is %.0f dik" % (2.0 * v._dik))
		var ziet := 0.0                                      # steekt er iets van een letter uit, dan genoeg om te zien dat het een letter is, en geen snipper in de hoek
		var dik: float = v.bord.schaal() * TekenLicht.DIK
		for i in v.bord.aantal(): for l: PackedVector2Array in Schrijver.romp("%s_%s" % [v.bord.letter(i)["wie"], v.bord.letter(i)["vorm"]]): for p in v.bord.past(i) * l:
			var stip := Rect2(p, Vector2.ZERO).grow(dik).intersection(Rect2(v.bord.position, v.bord.size))
			ziet = maxf(ziet, minf(stip.size.x, stip.size.y))
		waar(ziet < 0.5 or ziet > 0.8 * dik, "%s op %s: een snipper van %.0f, en de letter is %.0f dik" % [naam, maat, ziet, 2.0 * dik])
		_schrijf(v)
		for i in 30: v._process(0.05)
		gelijk([v.stand()["fase"], v.bord.letter_stand(0)], ["af", "goud"], naam + ": geschreven")
		waar(is_equal_approx(v.bord.schaal(), gewoon), "%s: het bord is weer gewoon (%.2f, %.2f)" % [naam, v.bord.schaal(), gewoon])
		var klein: Rect2 = Transform2D(0.0, Vector2.ONE, 0.0, Vector2.ZERO) * Schrijver.kader([v.bord.past(0, true) * Schrijver.romp("krul_boven")[0]])
		waar(Rect2(v.bord.position, v.bord.size).encloses(klein.grow(4.0)), "%s op %s: en de krul staat op zijn plek in beeld: %s" % [naam, maat, klein])
		v.free()
	ruim_op()

## De streek van Waaw en van de krul kruist zichzelf. Het licht vult de kruising al als de vinger er de eerste keer langskomt (tekenvlak_veld.gdshader); bij de letters van verhaal 1 verandert
## er niets aan de kaart.
func test_het_licht_op_de_kruising() -> void:
	await hoofd()
	for l: String in ["waaw", "alif", "baa", "noen", "raa", "taa", "daal", "jaa"]:
		var v := TekenVlak.new()
		v.size = Vector2(344, 352)
		_vp.add_child(v)
		v.vraag(l, "los", "gleuf")
		gelijk(float(v._veldvlak.material.get_shader_parameter("lus")) > 0.0, l == "waaw", l)
		v.free()
	var v := _bordvlak("toet", Vector2(344, 352))
	v.vraag_streepje(0, "gleuf")
	gelijk(v._veldvlak.material.get_shader_parameter("lus"), v._dik / PixelVak.PX, "de krul: zo breed als zijn gleuf")
	v.free()
	ruim_op()

## Pakt een buur zijn hand, dan hupt de letter met zijn krul mee, en die springt niet tegen de rand aan. Een letter zonder krul springt zoals altijd.
func test_de_krul_springt_niet_uit_beeld() -> void:
	await hoofd()
	for q: Array in [[Schrift.klank("baa", true, "krul"), Vector2(344, 300)], [Schrift.klank("taa", true, "krul"), Vector2(460, 440)], ["toet", Vector2(344, 352)], ["naar", Vector2(344, 352)]]:
		var v := _bordvlak(q[0], q[1], {} if q[0] is String else {"heel": true})
		var b := v.bord
		b.kijk_naar(0, true, true, false)
		var hoog := b._springt_zo_hoog(0)
		var kop := -minf(b.schrift().vlak(0).position.y, b.schrift().vlak_streepje(0).position.y) * b._maat
		if b.klinker(0) == "krul": waar(b._nul.y - kop * (1.0 + 0.22 * hoog) - 9.0 * hoog >= 0.0, "de krul blijft in beeld: %.2f" % hoog)
		else: gelijk(hoog, 1.0, "een gewone sprong")
		v.free()
	ruim_op()

## Onderweg loopt alles vloeiend: het bord springt niet, en wie al begint te schrijven krijgt het meteen op zijn plek.
func test_dichterbij_komen_gaat_vloeiend() -> void:
	await hoofd()
	var v := _bordvlak("toet", Vector2(344, 352))
	v.vraag_letter(0, "pijlen")
	Hoofd.rust = false
	v.vraag_streepje(0, "pijlen")
	waar(v.bord.schuift, "het bord komt eraan")
	var vorig: Vector3 = v.bord._dichtbij
	for i in 40:
		v.bord._process(0.02)
		var nu: Vector3 = v.bord._dichtbij
		waar(nu.z >= vorig.z - 0.001 and nu.z - vorig.z < 0.25, "steeds een beetje dichterbij: %.2f, %.2f" % [vorig.z, nu.z])
		waar(Vector2(nu.x - vorig.x, nu.y - vorig.y).length() < 130.0, "zonder sprong: %s" % (nu - vorig))
		vorig = nu
	waar(not v.bord.schuift and vorig == v.bord._dicht_doel, "en dan ligt het stil")
	v.vraag_letter(1, "pijlen")
	v.vraag_streepje(0, "pijlen")
	_pen_neer(v, Vector2(100, 100))
	waar(not v.bord.schuift and v.stand()["fase"] == "schrijft" and v.bord._dichtbij == v.bord._dicht_doel, "wie al begint hoeft er niet op te wachten")
	_pen_op(v)
	Hoofd.rust = true
	v.free()
	ruim_op()

## De tablet draait midden in de krul: het bord blijft dichtbij, wat er stond staat er nog, en het kind maakt hem gewoon af.
func test_draaien_midden_in_de_krul() -> void:
	await hoofd()
	for hulp: String in ["gleuf", "pijlen"]:
		var v := _bordvlak("toet", Vector2(344, 352))
		v.vraag_letter(0, "gleuf")
		v.vraag_streepje(0, hulp)
		var n := v._punt.size()
		_pen_neer(v, v._punt[0])
		for i in n / 2: _pen_naar(v, v._punt[i])
		_pen_op(v)
		v.size = Vector2(460, 440)
		var k := Schrijver.kader([v._punt])
		waar(k.size.y > 130.0 and Rect2(Vector2.ZERO, v.size).encloses(k), "%s: nog steeds groot, en in beeld: %s" % [hulp, k])
		gelijk(v._lijnen.size(), 1, hulp + ": wat er stond staat er nog")
		waar(v._lijnen[0][-1].distance_to(v._punt[n / 2]) < 14.0, hulp + ": en op zijn plek")
		_pen_neer(v, v._lijnen[0][-1])
		for i in range(n / 2, n): _pen_naar(v, v._punt[i])
		_pen_op(v)
		for i in 40: v._process(0.05)
		gelijk([v.stand()["fase"], v.bord.letter_stand(0), v.bord._dichtbij.z], ["af", "goud", 1.0], hulp + ": en hij is af")
		v.free()
	ruim_op()

## In onze streken loopt de lus van de krul niet dicht, op geen enkele maat van het bord onder de hand.
func test_de_lus_blijft_open() -> void:
	await hoofd()
	var s: Streken = Streken.van_woord(Woorden.woord("toet"))
	for maat: int in [160, 220, 250, 330]:
		var gat := Vector2i((s.van_letter(0, true) * Vector2(27, -199) * maat / Schrift.HONDERD).floor())      # midden in de lus
		waar(not s.strepen(0, maat, "tekens").any(func(r: Rect2i) -> bool: return r.has_point(gat)), "op maat %d is er een gat" % maat)
		waar(s.strepen(0, maat, "tekens").any(func(r: Rect2i) -> bool: return r.position.y == gat.y and r.end.x <= gat.x) and s.strepen(0, maat, "tekens").any(func(r: Rect2i) -> bool: return r.position.y == gat.y and r.position.x > gat.x), "met aan twee kanten een streek")
	ruim_op()

# ------------------------------------------------------------------ klein, op een bord in de plek

## Op elk bord van verhaal 2 is de krul een krul, met een gat in zijn lus, en geen veegje. Hij en de streepjes raken geen letter en geen lichtje.
func test_klein_is_de_krul_ook_een_krul() -> void:
	for w: String in VERHAAL_2:
		var h := Opschrift._past(w, VERHAAL_2[w][0], VERHAAL_2[w][1])
		waar(h["met"] and not h["klein"], w + " heeft zijn klinkertekens")
		waar(h["maat"] >= (22 if "oe" in w else 17), "%s: lettermaat %d" % [w, h["maat"]])
		var s := Schrift.woord(w)
		var gewoon := Opschrift._uit_het_lettertype(s, h["maat"], ["kaal", "kaal", "kaal", "kaal"], true, Opschrift._klinkers(w))
		var met := Opschrift._uit_het_lettertype(s, h["maat"], ["goud", "goud", "goud", "goud"], true, Opschrift._klinkers(w))
		gelijk(met.get_size(), gewoon.get_size(), w)
		waar(met.get_width() <= int(VERHAAL_2[w][0]) + 6 and met.get_height() <= int(VERHAAL_2[w][1]) + 6, "%s past op zijn bord: %s" % [w, met.get_size()])
		for i in s.letters.size():
			var klinker := Schrift.klinker(Woorden.woord(w), i)
			if klinker == "": continue
			var vorm := Opschrift._tekentje(s, i, h["maat"], klinker)
			var om := vorm[0]
			for r in vorm: om = om.merge(r)
			for k in s.letters.size():
				for r in Opschrift._heel(s, k, h["maat"]): waar(not vorm.any(func(q: Rect2i) -> bool: return q.intersects(r)), "%s: het teken van letter %d raakt letter %d niet" % [w, i, k])
				for p in s.lichtjes(k, h["maat"]): waar(not vorm.any(func(q: Rect2i) -> bool: return Rect2(q).grow(1.0).has_point(p)), "%s: en geen lichtje" % w)
			if klinker != "krul": continue
			var gaten := 0
			for y in range(om.position.y, om.end.y): for x in range(om.position.x, om.end.x):
				var leeg := func(d: Vector2i) -> bool: return vorm.any(func(q: Rect2i) -> bool: return q.has_point(Vector2i(x, y) + d) or q.has_point(Vector2i(x, y) + d * 2))
				if not vorm.any(func(q: Rect2i) -> bool: return q.has_point(Vector2i(x, y))) and [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].all(leeg): gaten += 1
			waar(gaten >= 4, "%s: de lus is open (%d kunstpixels)" % [w, gaten])

## De borden van verhaal 1 staan online: daar is op het beeldpunt niets aan veranderd. Klein in de plek, groot van dichtbij, en onder de hand.
const ZO_WAS_HET := {
	"baab groot 105 dof": 1291238982, "baab groot 105 goud": 2270704388, "baab groot 70 dof": 616380933, "baab groot 70 goud": 753599405, "baab hand 0 dof": 1997866878,
	"baab hand 0 goud": 871725820, "baab hand 1 dof": 75263745, "baab hand 1 goud": 598079549, "baab hand 2 dof": 1456640458, "baab hand 2 goud": 3845074158,
	"baab klein dof": 3883390880, "baab klein goud": 2001128367, "baabaa groot 105 dof": 2335593701, "baabaa groot 105 goud": 948341872, "baabaa groot 70 dof": 3904682868,
	"baabaa groot 70 goud": 3544063396, "baabaa hand 0 dof": 3698229240, "baabaa hand 0 goud": 1645548078, "baabaa hand 1 dof": 2351999876, "baabaa hand 1 goud": 4219191328,
	"baabaa hand 2 dof": 560895112, "baabaa hand 2 goud": 1707719685, "baabaa hand 3 dof": 2428820766, "baabaa hand 3 goud": 1327526180, "baabaa klein dof": 3929446495,
	"baabaa klein goud": 2195526525, "naab groot 105 dof": 3226333832, "naab groot 105 goud": 3047557789, "naab groot 70 dof": 868494583, "naab groot 70 goud": 1020060158,
	"naab hand 0 dof": 1997866878, "naab hand 0 goud": 2538786244, "naab hand 1 dof": 75263745, "naab hand 1 goud": 598079549, "naab hand 2 dof": 1456640458,
	"naab hand 2 goud": 3845074158, "naab klein dof": 3883390880, "naab klein goud": 681142791, "naar groot 105 dof": 1692516231, "naar groot 105 goud": 1961430400,
	"naar groot 70 dof": 916236153, "naar groot 70 goud": 914689570, "naar hand 0 dof": 3698229240, "naar hand 0 goud": 1040920762, "naar hand 1 dof": 2351999876,
	"naar hand 1 goud": 4219191328, "naar hand 2 dof": 1217057391, "naar hand 2 goud": 611955849, "naar klein dof": 18709632, "naar klein goud": 1375656273,
	"ranaa groot 105 dof": 1606997882, "ranaa groot 105 goud": 3922360587, "ranaa groot 70 dof": 497736357, "ranaa groot 70 goud": 3389292631, "ranaa hand 0 dof": 3333213572,
	"ranaa hand 0 goud": 2843354272, "ranaa hand 1 dof": 2210177389, "ranaa hand 1 goud": 868635941, "ranaa hand 2 dof": 1477809638, "ranaa hand 2 goud": 40538757,
	"ranaa klein dof": 2665060466, "ranaa klein goud": 3971489728}
func test_de_borden_van_verhaal_1_zijn_gelijk_gebleven() -> void:
	var nu := {}
	for w: String in VERHAAL_1:
		var n: int = Woorden.woord(w)["letters"].size()
		for stand: String in ["dof", "goud"]:
			var standen := range(n).map(func(_i: int) -> String: return stand)
			var h := Opschrift._past(w, VERHAAL_1[w][0], VERHAAL_1[w][1])
			var klein := Opschrift._met_de_hand(w, standen) if h["klein"] else Opschrift._uit_het_lettertype(Schrift.woord(w), h["maat"], standen, h["met"], Opschrift._klinkers(w))
			nu["%s klein %s" % [w, stand]] = hash(klein.get_data())
			for maat: int in [70, 105]: nu["%s groot %d %s" % [w, maat, stand]] = hash(Schrift.woord(w).teken(maat, standen).get_data())
			for i in n:
				var s := Streken.van_woord(Woorden.woord(w))
				nu["%s hand %d %s" % [w, i, stand]] = hash(s._beelden(i, 300, stand + "+12", s._om_heen(i, 300, stand))[0].get_data()) ^ hash(s._beelden(i, 300, stand + "+12", s._om_heen(i, 300, stand))[1].get_data())
	gelijk(nu.keys().size(), ZO_WAS_HET.size(), "aantal")
	for k: String in ZO_WAS_HET: gelijk(nu.get(k), int(ZO_WAS_HET[k]), k)

# ------------------------------------------------------------------ twee lichtjes

func _los(letter: String, hulp: String) -> TekenVlak:
	var v := TekenVlak.new()
	v.size = Vector2(344, 352)
	v.kent = PackedStringArray(["alif", "baa", "noen", "raa"])
	_vp.add_child(v)
	v.vraag(letter, "los", hulp)
	return v
func _na(v: TekenVlak, s: float) -> void: for i in int(s * 20.0): v._process(0.05)

## Taa en Jaa hebben er twee. Na het eerste wacht het vlak vijf tellen op het tweede, en intussen gloeit waar dat hoort. Dan pas telt het.
func test_het_vlak_wacht_op_het_tweede() -> void:
	await hoofd()
	for hulp: String in ["gleuf", "pijlen", "hoofd"]: for q: Array in [["taa", "zoekt "], ["jaa", "zoekt "]]:
		var v := _los(q[0], hulp)
		var zei := []
		v.andere.connect(func(soort: String, wie: String) -> void: zei.append(soort + " " + wie))
		v.klaar.connect(func(u: Dictionary) -> void: zei.append("klaar " + str(u["letter"])))
		_schrijf(v)
		_na(v, 0.6)
		_pen_neer(v, v._gaten[0])
		_pen_op(v)
		_na(v, 4.5)
		gelijk([zei, v.stand()["lichtjes"]], [[], 1], "%s, %s: niemand zegt iets" % [q[0], hulp])
		_pen_neer(v, v._gaten[1])
		_pen_op(v)
		_na(v, 1.4)
		gelijk(zei, ["klaar " + str(q[0])], "%s, %s: en met het tweede is hij af" % [q[0], hulp])
		v.free()
	var v := _los("taa", "pijlen")
	var zei := []
	v.andere.connect(func(soort: String, wie: String) -> void: zei.append(soort + " " + wie))
	_schrijf(v)
	_na(v, 0.6)
	_pen_neer(v, v._gaten[0])
	_pen_op(v)
	_na(v, 5.6)
	gelijk([zei, v.stand()["lichtjes"]], [[], 1], "blijft het bij een, dan blijft dat liggen: het ligt goed, en Stip vraagt om het tweede (test_bijna_af.gd)")
	v.free()
	ruim_op()

## Twee puntjes in een veeg, zoals grote mensen ze schrijven, telt in de gleuf ook voor twee. Een dikke stip niet.
func test_twee_in_een_veeg() -> void:
	await hoofd()
	for q: Array in [["taa", "gleuf", 1.0, 2], ["taa", "gleuf", 1.5, 2], ["jaa", "gleuf", 1.0, 2], ["taa", "pijlen", 1.0, 2], ["taa", "gleuf", 0.1, 1]]:
		var v := _los(q[0], q[1])
		_schrijf(v)
		_na(v, 0.6)
		var a: Vector2 = v._gaten[0]
		var b: Vector2 = v._gaten[1]
		var half: Vector2 = (a - b) * 0.5 * float(q[2])
		var m: Vector2 = (a + b) * 0.5 if float(q[2]) >= 1.0 else a
		_pen_neer(v, m + half)
		for i in 12: _pen_naar(v, m + half - half * 2.0 * (i + 1) / 12.0)
		_pen_op(v)
		gelijk(v.stand()["lichtjes"], q[3], "%s in de %s, een veeg van %.1f" % [q[0], q[1], q[2]])
		v.free()
	ruim_op()

# ------------------------------------------------------------------ een lijn in de lucht

## Wil de plek een lijn (`lucht_lijn`), dan staan alle letters daarop, even groot, en past er niets buiten het vak. Zonder lijn blijft het zoals op het dak: elke letter zo groot als kan.
func test_de_lijn_in_de_lucht() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(480, 640), Vector2i(540, 720)]:
		var r := await _toneel(maat, {"avond": true})
		var gezien := {}
		for lijn: bool in [true, false]:
			r.kade["lucht_lijn"] = lijn
			for l: String in ["taa", "waaw", "daal", "jaa"]:
				await _kind(r, r.schrijf_een_van.bind([l], "hoofd", "lucht"), func(_r: Regie, v: TekenVlak) -> bool:
					if v._fase != "schrijft" or gezien.has([l, lijn]): return false
					gezien[[l, lijn]] = [v._nul.y, v._schaal]
					waar(v.binnen.grow(2.0).encloses(Schrijver.kader([v._punt, v._gaten] if not v._gaten.is_empty() else [v._punt]).grow(v._dik)), "%s past op %s (lijn: %s)" % [l, maat, lijn])
					waar(v._schaal > 0.75, "en is groot genoeg: %.2f" % v._schaal)
					return false)
			r.sluit_vlak()
			await beelden(2)
		for l: String in ["waaw", "daal", "jaa"]: gelijk(gezien[[l, true]], gezien[["taa", true]], "%s staat op dezelfde lijn als Taa, en is even groot, op %s" % [l, maat])
		waar(gezien[["daal", false]][1] > gezien[["daal", true]][1] * 1.2, "zonder lijn is Daal groter")
		await _weg()

## Is een rondje groot in beeld, dan steekt er aan de zijkant geen los randje van een letter uit: de kop van Laam werd naast zijn rondje een gouden blokje in de hoek.
## Een flink stuk mag (dan zie je dat het een letter is), en wat er aan twee kanten uitsteekt ook: dan hangt het teken er midden tussen. (De oe-krul van verhaal 2 blijft zoals hij was. Op een heel breed vlak, 590 x 480, lukt het bij jawm en bij Baa niet.)
func test_geen_randje_aan_de_zijkant() -> void:
	await hoofd()
	var klanken: Array = ["laam", "miem", "sien", "noen", "raa", "daal", "taa", "jaa", "baa"].map(func(l: String) -> Dictionary: return Schrift.klank(l, false, "rondje"))
	for maat: Vector2 in [Vector2(344, 352), Vector2(344, 300), Vector2(429, 383), Vector2(460, 440)]: for w: Variant in ["lajl", "jawm", "tamr", "ism", "man"] + klanken:
		var naam: String = w if w is String else w["latijn"]
		var v := _bordvlak(w, maat, {} if w is String else {"heel": true})
		for i in v.bord.aantal():
			if v.bord.klinker(i) != "rondje": continue
			v.vraag_letter(i, "gleuf")
			v.vraag_streepje(i, "gleuf")
			var bord := Rect2(v.bord.position, v.bord.size)
			var teken := Schrijver.kader([v._punt]).grow(v._dik)
			waar(bord.encloses(teken), "%s op %s: het teken staat er helemaal op: %s" % [naam, maat, teken])
			var kanten := {}
			for k in v.bord.aantal():
				var van := INF
				var tot := -INF
				for l: PackedVector2Array in Schrijver.romp("%s_%s" % [v.bord.letter(k)["wie"], v.bord.letter(k)["vorm"]]): for p in v.bord.past(k) * l:
					var stip := Rect2(p, Vector2.ZERO).grow(v.bord.schaal() * TekenLicht.DIK * 0.9)
					if not stip.intersects(bord): continue
					van = minf(van, stip.position.x)
					tot = maxf(tot, stip.end.x)
				if van > teken.get_center().x and van < bord.end.x: kanten["rechts"] = maxf(kanten.get("rechts", 0.0), bord.end.x - van)
				if tot < teken.get_center().x and tot > bord.position.x: kanten["links"] = maxf(kanten.get("links", 0.0), tot - bord.position.x)
			if kanten.size() == 1: waar(kanten.values()[0] >= 0.15 * bord.size.x or kanten.values()[0] < 2.0, "%s op %s: %s steekt er nog %.0f van een letter uit" % [naam, maat, kanten.keys()[0], kanten.values()[0]])
		v.free()
	ruim_op()
