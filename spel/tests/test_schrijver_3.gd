# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De streken en het oordeel van verhaal 3 (kern/schrijver.gd): Kaaf met zijn losse krul of zijn arm, Laam, Miem, Sien, en Laam met Alif samen. Gemeten met de nagemaakte kinderhand
## (kinderhand.gd); de lotingen liggen vast. Wat er voor de letters van verhaal 1 en 2 geldt staat in test_schrijver.gd.

const NIEUW := ["kaaf_los", "kaaf_begin", "kaaf_eind", "laam_los", "laam_begin", "laam_eind", "laamalif_los", "miem_los", "miem_begin", "miem_midden", "miem_eind", "sien_los", "sien_begin", "sien_midden", "baa_eind", "taa_eind", "noen_eind"]
const TWEE_STREKEN := ["kaaf_los", "kaaf_begin", "kaaf_eind", "laamalif_los"]
const VIER := ["kaaf_los", "laam_los", "miem_los", "sien_los"]

func _deel(goed: int, van: int) -> float: return 100.0 * goed / maxi(van, 1)

# ------------------------------------------------------------------ de streken

func test_alle_negentien_zijn_er() -> void:
	for t: String in NIEUW + ["rondje_boven", "vogeltje_boven"]:
		waar(Schrijver.bron().has(t), "geen streken voor " + t)
		gelijk(Schrijver.romp(t).size(), 2 if t in TWEE_STREKEN else 1, "streken van " + t)
	for q: Array in [["baa_eind", 1, "onder"], ["taa_eind", 2, "boven"], ["noen_eind", 1, "boven"], ["kaaf_los", 0, ""], ["laam_los", 0, ""], ["miem_los", 0, ""], ["sien_los", 0, ""], ["laamalif_los", 0, ""]]:
		var p := Schrijver.puntjes(q[0])
		gelijk(p.size(), q[1], "puntjes van " + q[0])
		for x in p: gelijk("boven" if Schrijver.is_boven(x, Schrijver.romp(q[0])) else "onder", q[2], "plek van " + q[0])

## Zoals op school: de kar van Kaaf van boven omlaag en dan naar links, zijn krul en zijn arm als laatste. En in de armen van Laam komt Alif van boven, schuin omlaag.
func test_waar_elke_streek_begint() -> void:
	for t: String in ["kaaf_los", "laam_los", "laam_begin", "sien_los", "sien_begin"]:
		var l := Schrijver.romp(t)[0]
		waar(l[0].y < l[-1].y - 25.0 and l[0].x > l[-1].x + 20.0, t + ": van rechtsboven naar links")
	for t: String in ["kaaf_eind", "laam_eind", "miem_midden", "miem_eind", "sien_midden", "baa_eind", "noen_eind"]:
		var l := Schrijver.romp(t)[0]
		waar(l[0].x > Schrijver.kader([l]).end.x - 4.0 and absf(l[0].y + 15.0) < 4.0, t + ": komt rechts van zijn buur")
	var krul := Schrijver.romp("kaaf_los")[1]
	waar(krul[0].y < krul[-1].y - 30.0 and Schrijver.kader([Schrijver.romp("kaaf_los")[0]]).encloses(Schrijver.kader([krul])), "de krul gaat van boven naar beneden, in zijn buik")
	var arm := Schrijver.romp("kaaf_begin")[1]
	waar(arm[0].x > arm[-1].x + 80.0 and arm[0].y < arm[-1].y - 30.0 and arm[-1].distance_to(Schrijver.romp("kaaf_begin")[0][0]) < 14.0, "zijn arm komt van boven, en eindigt op zijn rug")
	var alif := Schrijver.romp("alif_knuffel")[0]
	waar(alif[-1].y > alif[0].y + 120.0 and alif[-1].x > alif[0].x + 60.0, "Alif omlaag, schuin naar rechts")
	gelijk(Schrijver.romp("laamalif_los"), Schrijver.romp("laam_knuffel") + Schrijver.romp("alif_knuffel"), "samen is het de hele knuffel")

## De gleuf en het bord zijn dezelfde letter: op ware grootte ligt elk punt van elke streek op de letter uit het lettertype, of er een haar naast.
func test_de_streken_liggen_over_de_letters() -> void:
	const MAAT := 218
	for id: String in ["kitaab", "laa", "lajl", "jawm", "tamr", "samak", "ism", "man", "anta", "antoem", "arnab", "jamien", "jasaar", "nabiel", "diek"]:
		var w := Woorden.woord(id)
		waar(not w.is_empty(), id + " staat in woorden.json")
		if w.is_empty(): continue
		var s := Schrift.van(w)
		var los := Streken.van_woord(w) as Streken
		waar(los != null, id + ": van elke letter zijn er streken")
		if los == null: continue
		for i in s.letters.size():
			var inkt := {}
			for wat: String in ["romp", "tekens"]: for r in s.strepen(i, MAAT, wat): for x in range(r.position.x, r.end.x): inkt[Vector2i(x, r.position.y)] = true
			for wat: Array in [["romp", los.lijnen[i], 0.03], ["teken", los.tekens[i], 0.05]]:
				var ernaast := 0
				var van := 0
				for l: PackedVector2Array in wat[1]: for p in l:
					var q := Vector2i((p * MAAT / Schrift.HONDERD).floor())
					van += 1
					ernaast += int(not inkt.has(q))
				if wat[0] == "romp" and i + 1 < s.letters.size(): ernaast = maxi(0, ernaast - 1)      # zijn hand ligt al bij zijn buur
				waar(ernaast <= maxi(2, ceili(van * float(wat[2]))), "%s, letter %d, %s: %d van %d punten naast de letter" % [id, i, wat[0], ernaast, van])

# ------------------------------------------------------------------ de nagemaakte kinderhand

## Gemeten, over 1020: 98 %. Anderhalf keer zo slordig, over 510: 88 %.
func test_een_kinderhand_wordt_goedgekeurd() -> void:
	for q: Array in [[1.0, 60, 96.0], [1.5, 30, 83.0]]:
		var goed := 0
		var mis := ""
		for t: String in NIEUW:
			var hier := 0
			for i: int in q[1]:
				var h := KinderHand.new(i * 7 + 3)
				h.slof = q[0]
				hier += int(Schrijver.oordeel(t, h.teken(t))["soort"] == "goed")
			goed += hier
			if hier * 100 < int(q[1]) * (84 if q[0] == 1.0 else 66): mis += " %s %d" % [t, hier]
		print("      een kinderhand, slordigheid %.1f: %.1f %% van %d goedgekeurd" % [q[0], _deel(goed, NIEUW.size() * int(q[1])), NIEUW.size() * int(q[1])])
		waar(_deel(goed, NIEUW.size() * int(q[1])) >= float(q[2]), "goedgekeurd: %.1f %%" % _deel(goed, NIEUW.size() * int(q[1])))
		gelijk(mis, "", "geen letter die veel lastiger is dan de andere")

## Een heel andere letter, in dezelfde vorm. Gemeten met de nieuwe naast alle andere: 4 van 2028.
func test_een_heel_andere_letter() -> void:
	var fout_ := ""
	var van := 0
	var alle: Array = Schrijver.tekens().filter(func(t: String) -> bool: return Schrijver.vorm(t) in ["los", "begin", "midden", "eind"])
	for t: String in alle: for b: String in alle:
		if not (t in NIEUW or b in NIEUW) or Schrijver.letter(t) == Schrijver.letter(b) or Schrijver.familie(t) == Schrijver.familie(b) or Schrijver.vorm(t) != Schrijver.vorm(b): continue
		for i in 4:
			van += 1
			if Schrijver.oordeel(t, KinderHand.new(i * 13 + 7).teken(b))["soort"] == "goed": fout_ += " %s als %s" % [b, t]
	print("      een heel andere letter: %d van %d goedgekeurd:%s" % [fout_.count(" als "), van, fout_])
	waar(fout_.count(" als ") * 100 <= van, "hoogstens een op de honderd: %d van %d:%s" % [fout_.count(" als "), van, fout_])
	for t: String in VIER: for i in 20: waar(Schrijver.oordeel(t, KinderHand.new(i).krabbel())["soort"] != "goed", "gekrabbel is geen " + t)

# ------------------------------------------------------------------ de krul van Kaaf

func _in_zijn_buik(t: String, streken: String) -> Array:
	var l := Schrijver.lees(streken)
	var m := Schrijver.kader([Schrijver.romp(t)[1]]).get_center()
	var zet := Transform2D(0.0, Vector2.ONE * 1.4, 0.0, m - Schrijver.kader(l).get_center() * 1.4)
	return [Schrijver.romp(t)[0]] + l.map(func(x: PackedVector2Array) -> PackedVector2Array: return zet * x)

## Zonder krul is hij nog niet af, met een stip ook niet. En dan weet het oordeel dat alleen zijn krul nog mist, en waar die hoort. Een krul hoeft niet mooi te zijn: een c, een z of een s is er een.
func test_zijn_krul() -> void:
	for t: String in ["kaaf_los", "kaaf_eind", "kaaf_begin"]:
		var hoort := Schrijver.kader([Schrijver.romp(t)[1]])
		for q: Array in [["niets", "", 0, 2], ["een stip", "0,0", 0, 2], ["een c", "20,40 5,30 5,10 20,0", 18, 20], ["een z", "0,40 30,40 0,0 30,0", 18, 20], ["een s", "30,40 5,35 25,18 5,0", 18, 20]]:
			var goed := 0
			var mist := 0
			for i in 20:
				var u := Schrijver.oordeel(t, KinderHand.new(i * 11 + 5).hand(_in_zijn_buik(t, q[1]) if q[1] != "" else [Schrijver.romp(t)[0]]))
				goed += int(u["soort"] == "goed")
				mist += int(u["soort"] == "stuk" and u.get("krul", false) and u["mist"].size() == 1)
			waar(goed >= q[2] and goed <= q[3], "%s met %s: %d van 20 goed" % [t, q[0], goed])
			if q[3] < 20: waar(mist >= 17, "%s met %s: %d van 20 keer mist alleen zijn krul" % [t, q[0], mist])
		var kaal := Schrijver.oordeel(t, [Schrijver.romp(t)[0]])
		gelijk([kaal["soort"], kaal["letter"], kaal["romp"]], ["stuk", "", false], t + " zonder krul")
		waar(Schrijver.kader(kaal["mist"]).get_center().distance_to(hoort.get_center()) < 12.0, t + ": daar hoort hij")
	gelijk(Schrijver.vraag_om_lichtjes("kaaf_los"), ["en_zijn_krul"], "En zijn krul?")
	gelijk([Schrijver.vraag_om_lichtjes("kaaf_eind"), Schrijver.vraag_om_lichtjes("kaaf_begin")], [["en_zijn_krul"], []], "achteraan ook, maar vooraan niet: daar bleef zijn krul thuis, en zwaait hij")
	gelijk(Schrijver.vraag_om_lichtjes("baa_los"), ["en_zijn_lichtje"], "En zijn lichtje?")
	var recht := Schrijver.oordeel("kaaf_los", _in_zijn_buik("kaaf_los", "0,0 40,40"))
	gelijk([recht["soort"], recht.get("krul", false)], ["stuk", true], "een rechte streep in zijn buik is geen krul")

## Eerst de krul en dan de kar, of alles in een andere volgorde: dat maakt niet uit.
func test_de_volgorde_maakt_niet_uit() -> void:
	for t: String in TWEE_STREKEN:
		var l := Schrijver.romp(t)
		var om := [l[1].duplicate(), l[0].duplicate()]
		om[0].reverse()
		gelijk(Schrijver.oordeel(t, om)["soort"], "goed", t)

## Lichtjes horen er niet bij: dan zoekt dat lichtje nog een plekje.
func test_geen_lichtje() -> void:
	for t: String in VIER:
		var k := Schrijver.kader(Schrijver.romp(t))
		gelijk(Schrijver.oordeel(t, Schrijver.romp(t) + [PackedVector2Array([Vector2(k.get_center().x, k.position.y - 26.0)])])["soort"], "zoekt", t + " met een lichtje erboven")

## Schrijft het kind een Kaaf waar iets anders gevraagd werd, dan is dat een Kaaf, ook met een kleine krul. Kent het hem nog niet, dan bestaat hij niet.
func test_kaaf_waar_iets_anders_gevraagd_is() -> void:
	var kaaf := 0
	var van := 0
	for t: String in ["laam_los", "baa_los", "noen_los", "miem_los", "sien_los", "laam_begin", "laam_eind"]: for i in 10:
		var u := Schrijver.oordeel(t, KinderHand.new(i * 11 + 5).teken("kaaf_" + Schrijver.vorm(t)))
		van += 1
		kaaf += int(u["soort"] == "ander" and u["letter"] == "kaaf")
	waar(kaaf >= van - 2, "herkend: %d van %d" % [kaaf, van])
	waar(Schrijver.oordeel("laam_los", Schrijver.romp("kaaf_los"), Transform2D(), [], ["kaaf"])["letter"] != "kaaf", "die kent het nog niet")

## In de lucht mag elke letter van de vier. Een Kaaf zonder krul wordt daar niet stil een Laam: het vlak wacht op zijn krul. En een Laam blijft een Laam.
func test_kaaf_naast_laam() -> void:
	var laam := 0
	var wacht := 0
	for i in 40:
		var h := KinderHand.new(i * 11 + 5)
		var u := Schrijver.oordeel("kaaf_los", h.teken("laam_los"), Transform2D(), ["laam_los", "miem_los", "sien_los"])
		laam += int(u["teken"] == "laam_los" and u["soort"] == "goed" or u.get("straks", {}).get("teken", "") == "laam_los")
		u = Schrijver.oordeel("kaaf_los", KinderHand.new(i * 11 + 5).hand([Schrijver.romp("kaaf_los")[0]]), Transform2D(), ["laam_los", "miem_los", "sien_los"])
		wacht += int(u.get("krul", false) and not u.has("straks"))
	waar(laam >= 38, "een Laam: %d van 40" % laam)
	waar(wacht >= 34, "een Kaaf die op zijn krul wacht: %d van 40" % wacht)
	for t: String in VIER: for b: String in VIER:
		var goed := 0
		for i in 10: goed += int(Schrijver.oordeel(t, KinderHand.new(i * 11 + 5).teken(b), Transform2D(), VIER.filter(func(q: String) -> bool: return q != t))["teken"] == b)
		waar(goed >= 8, "gevraagd %s, geschreven %s: %d van 10" % [t, b, goed])

## In de armen van Laam gaat Alif van boven schuin omlaag. Dat mag een rechte streep zijn, met of zonder hoekje, en gewoon rechtop mag ook. Laam zelf mag er ook uitzien zoals vooraan, of los.
func test_de_knuffel() -> void:
	for q: Array in [["alif_knuffel", ["alif_los"], "13,160 108,22"], ["alif_knuffel", ["alif_los"], "13,160 80,20"], ["alif_knuffel", ["alif_los"], "13,160 104,35 90,12"], ["alif_knuffel", ["alif_los"], "20,150 22,5"],
			["laam_knuffel", ["laam_los", "laam_begin"], "36,152 36,125 42,82 36,31 -9,15"], ["laam_knuffel", ["laam_los", "laam_begin"], "98,161 102,60 95,0 50,-22 20,0 30,45"]]:
		var goed := 0
		for i in 20:
			var u := Schrijver.oordeel(q[0], KinderHand.new(i * 11 + 5).hand([Schrijver.verdeel(Schrijver.lees(q[2])[0], 50)]), Transform2D(), q[1])
			goed += int(u["soort"] == "goed" and u["letter"] == Schrijver.letter(q[0]))
		waar(goed >= 17, "%s, geschreven als %s: %d van 20" % [q[0], q[2], goed])
	for verkeerd: String in ["108,160 13,22", "13,20 108,24"]: waar(Schrijver.oordeel("alif_knuffel", Schrijver.lees(verkeerd), Transform2D(), ["alif_los"])["soort"] != "goed", "de verkeerde kant op, of plat: " + verkeerd)

## In de nacht mag het kind vier letters schrijven, ook zoals ze vooraan staan. Laam lijkt daar op een Raa. Schrijft het een Waaw, een Raa of een Daal, dan is het toch gewoon die, en wordt het
## geen Laam. En wie Laam zelf schrijft merkt er niets van.
func test_in_de_lucht_wordt_een_oude_letter_geen_laam() -> void:
	for vraag: Array in [["kaaf", "laam", "miem", "sien"], ["laam", "miem", "sien"]]:
		var ook := Bordwerk._ook_goed(vraag)
		for l: String in ["waaw", "raa", "daal", "laam"]:
			var laam := 0
			for k in 40:
				var h := KinderHand.new(k * 17 + 9)
				h.slof = [1.0, 1.6][k % 2]
				var u := Schrijver.oordeel(vraag[0] + "_los", h.teken(l + "_los"), Transform2D(), ook, [])
				laam += int(u["romp"] and u["letter"] == "laam")
			if l == "laam": waar(laam >= 28, "%s gevraagd: Laam is Laam: %d van 40" % [vraag[0], laam])
			else: waar(laam <= 8, "%s gevraagd: %s werd %d van 40 keer Laam" % [vraag[0], l, laam])

## Kent het kind de letters van verhaal 3 nog niet, dan is er voor de andere niets veranderd: dezelfde tekeningen krijgen precies hetzelfde oordeel als voor ze erbij kwamen.
func test_voor_verhaal_1_en_2_is_alles_gelijk() -> void:
	gelijk(uitkomsten(), ZO_WAS_HET, "de uitkomst van 1160 tekeningen")
## Op 25 december 2026 kwam Daal plat op zijn voet te liggen: 31 van de uitkomsten veranderden, allemaal met Daal of Raa (of Dhaal of Zaaj) in de tekening of in het oordeel.
const ZO_WAS_HET := 4067179094
static func uitkomsten() -> int:
	seed(7)                                                  # de kinderhand schudt de volgorde van zijn streken met de gewone dobbelsteen
	var uit := []
	var oud := ["alif_los", "alif_eind", "baa_los", "baa_begin", "noen_los", "raa_los", "baa_midden", "raa_eind", "waaw_los", "waaw_eind", "daal_los", "daal_eind", "jaa_los", "jaa_eind", "taa_los", "thaa_los", "zaaj_los", "taa_begin", "noen_begin", "jaa_begin", "noen_midden", "dhaal_los"]
	for i in oud.size(): for k in 20:
		var h := KinderHand.new(k * 17 + 9)
		h.slof = [1.0, 1.6][k % 2]
		for b: String in [oud[i], oud[(i + 1 + k) % oud.size()]]:
			var u := Schrijver.oordeel(oud[i], h.teken(b) if k < 17 else h.krabbel(), Transform2D(), [], ["kaaf", "laam", "laamalif", "miem", "sien", "haa", "chaa", "faa", "marboeta", "haa_dik", "qaaf", "ajn", "hamza", "saad", "taa_dik", "jaa_kaal"])
			uit.append([u["soort"], u["letter"], u["puntjes"].size(), u["mist"].size()])
	return hash(str(uit))
