# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De streken en het oordeel van verhaal 4 (kern/schrijver.gd): Sjien, Thaa en Zaaj, die een oude letter zijn met nieuwe lichtjes, en Haa. Gemeten met de nagemaakte kinderhand (kinderhand.gd);
## de lotingen liggen vast. Sjien in het midden en achteraan staan op geen enkel bord: die zijn er alleen omdat het kind ze ergens anders kan schrijven. Hoe het tekenvlak op de lichtjes wacht staat in test_bijna_af.gd, en het dubbel-teken in test_tekens_4.gd.

const NIEUW := ["sjien_los", "sjien_begin", "thaa_los", "thaa_begin", "thaa_midden", "zaaj_los", "haa_los", "haa_begin"]
const OUD := {"sjien_los": "sien_los", "sjien_begin": "sien_begin", "thaa_los": "taa_los", "thaa_begin": "taa_begin", "thaa_midden": "taa_midden", "zaaj_los": "raa_los"}

func _deel(goed: int, van: int) -> float: return 100.0 * goed / maxi(van, 1)
static func _midden(t: String) -> Vector2:
	var m := Vector2.ZERO
	for p in Schrijver.puntjes(t): m += p / Schrijver.puntjes(t).size()
	return m

# ------------------------------------------------------------------ de streken

func test_ze_zijn_er_allemaal() -> void:
	for q: Array in [["sjien_los", 3], ["sjien_begin", 3], ["sjien_midden", 3], ["sjien_eind", 3], ["thaa_los", 3], ["thaa_begin", 3], ["thaa_midden", 3], ["zaaj_los", 1], ["haa_los", 0], ["haa_begin", 0], ["haa_midden", 0]]:
		waar(Schrijver.bron().has(q[0]), "geen streken voor " + q[0])
		gelijk([Schrijver.romp(q[0]).size(), Schrijver.puntjes(q[0]).size()], [1, q[1]], q[0])
		for p in Schrijver.puntjes(q[0]): waar(Schrijver.is_boven(p, Schrijver.romp(q[0])), q[0] + ": boven")
	for t: String in OUD: gelijk([Schrijver.familie(t), Schrijver.romp(t)], [Schrijver.familie(OUD[t]), Schrijver.romp(OUD[t])], "%s staat op de romp van %s" % [t, OUD[t]])

## Eerst de twee onderste lichtjes, van rechts naar links, en dan het bovenste. Haa los is een rondje dat bovenaan begint en daar weer uitkomt, tegen de klok in; met een hand gaat eerst de
## grote lus, en dan de kleine erin. Welke bronnen dat zeggen staat in gereedschap/streken/LEESMIJ.md.
func test_waar_elke_streek_begint() -> void:
	for t: String in ["sjien_los", "sjien_begin", "thaa_los", "thaa_begin"]:
		var p := Schrijver.puntjes(t)
		waar(p[0].x > p[1].x + 15.0 and absf(p[0].y - p[1].y) < 1.0 and p[2].y < p[0].y - 15.0 and p[2].x > p[1].x and p[2].x < p[0].x, t + ": twee, en een erboven")
	var l := Schrijver.romp("haa_los")[0]
	var k := Schrijver.kader([l])
	waar(l[0].distance_to(l[-1]) < 5.0 and l[0].y < k.position.y + 6.0, "Haa los begint en eindigt bovenaan")
	waar(l[l.size() / 4].x < l[l.size() * 3 / 4].x, "en gaat eerst naar links")
	l = Schrijver.romp("haa_begin")[0]
	k = Schrijver.kader([l])
	waar(l[0].y < k.position.y + 12.0 and l[-1].x < k.position.x + 1.0 and l[-1].y > k.end.y - 4.0, "Haa met een hand begint boven, en eindigt bij zijn buur")
	waar(l[l.size() / 3].x > k.end.x - 20.0, "eerst de grote lus")

## De gleuf en het bord zijn dezelfde letter: elk punt van elke streek ligt op de letter uit het lettertype, of er een haar naast.
func test_de_streken_liggen_over_het_lettertype() -> void:
	const MAAT := 218
	for q: Array in [["هههه", ["begin", "midden", "midden", "eind"]], ["ه", ["los"]]]:
		var ar: String = q[0]
		var s := Schrift.new(ar, range(ar.length()).map(func(i: int) -> Dictionary: return {"van": i, "tot": i}))
		for i in ar.length():
			if q[1][i] == "eind": continue
			var inkt := {}
			for r in s.strepen(i, MAAT, "romp"): for x in range(r.position.x, r.end.x): inkt[Vector2i(x, r.position.y)] = true
			var ernaast := 0
			var l: PackedVector2Array = Transform2D(0.0, s.nul(i) * Schrift.HONDERD) * Schrijver.romp("haa_" + q[1][i])[0]
			for p in l: ernaast += int(not inkt.has(Vector2i((p * MAAT / Schrift.HONDERD).floor())))
			waar(ernaast <= 3, "Haa %s: %d van %d punten naast de letter" % [q[1][i], ernaast, l.size()])

# ------------------------------------------------------------------ de nagemaakte kinderhand

func test_een_kinderhand_wordt_goedgekeurd() -> void:
	for q: Array in [[1.0, 60, 95.0], [1.5, 30, 82.0]]:
		var goed := 0
		var mis := ""
		for t: String in NIEUW:
			var hier := 0
			for i: int in q[1]:
				var h := KinderHand.new(i * 7 + 3)
				h.slof = q[0]
				hier += int(Schrijver.oordeel(t, h.teken(t))["soort"] == "goed")
			goed += hier
			print("        %s %d van %d" % [t, hier, q[1]])
			if hier * 100 < int(q[1]) * (84 if q[0] == 1.0 else 66): mis += " %s %d" % [t, hier]
		print("      een kinderhand, slordigheid %.1f: %.1f %% van %d goedgekeurd" % [q[0], _deel(goed, NIEUW.size() * int(q[1])), NIEUW.size() * int(q[1])])
		waar(_deel(goed, NIEUW.size() * int(q[1])) >= float(q[2]), "goedgekeurd: %.1f %%" % _deel(goed, NIEUW.size() * int(q[1])))
		gelijk(mis, "", "geen letter die veel lastiger is dan de andere")

## Een heel andere letter, in dezelfde vorm: hoogstens een op de honderd.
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
	for t: String in ["sjien_los", "haa_los", "haa_begin"]: for i in 20: waar(Schrijver.oordeel(t, KinderHand.new(i).krabbel())["soort"] != "goed", "gekrabbel is geen " + t)

# ------------------------------------------------------------------ een oude letter met nieuwe lichtjes

## De tabel van "Zo gaat een andere letter, nu er zestien zijn". Zoveel lichtjes boven, met de hand gezet: wie staat er?
func test_de_tabel() -> void:
	for q: Array in [["sien_los", ["sien", "", "", "sjien", ""]], ["sien_begin", ["sien", "", "", "sjien", ""]], ["baa_begin", ["", "noen", "taa", "thaa", ""]], ["baa_midden", ["", "noen", "taa", "thaa", ""]], ["baa_los", ["", "", "taa", "thaa", ""]], ["raa_los", ["raa", "zaaj", "", "", ""]], ["haa_los", ["haa", "", "marboeta", "", ""]]]:
		for n in 5: gelijk(Schrijver.letter_van(q[0], n, 0), q[1][n], "%s met %d boven" % [q[0], n])

## Wie de oude schrijft waar de nieuwe gevraagd is, heeft de romp al: het oordeel wacht op de lichtjes. En andersom herkent het de nieuwe, waar de oude gevraagd is.
func test_oud_en_nieuw() -> void:
	for t: String in OUD:
		var wacht := 0
		var nieuw := 0
		for i in 20:
			var u := Schrijver.oordeel(t, KinderHand.new(i * 11 + 5).hand(Schrijver.romp(t)))
			wacht += int(u["romp"] and u["soort"] == "wacht" or u["romp"] and u["soort"] == "ander" and u["letter"] == Schrijver.letter(OUD[t]))
			u = Schrijver.oordeel(OUD[t], KinderHand.new(i * 11 + 5).teken(t))
			nieuw += int(u["soort"] == "ander" and u["letter"] == Schrijver.letter(t))
		waar(wacht >= 17, "%s zonder lichtjes: %d van 20 keer staat de romp er" % [t, wacht])
		waar(nieuw >= 16, "%s waar %s gevraagd is: %d van 20" % [t, OUD[t], nieuw])
	var anders := 0
	for i in 20:
		var u := Schrijver.oordeel("baa_los", KinderHand.new(i * 11 + 5).teken("sjien_los"))
		anders += int(u["letter"] == "sjien")
	waar(anders >= 16, "Sjien waar Baa gevraagd is: %d van 20" % anders)

## Hoe ze liggen telt niet, als het er maar drie zijn: op een rij, met de punt omlaag, wijd, of als een streepje met een stip.
func test_drie_lichtjes_hoe_dan_ook() -> void:
	for t: String in ["sjien_los", "sjien_begin", "thaa_los", "thaa_begin"]:
		var m := _midden(t)
		for q: Array in [["op een rij", "-26,0 / 0,0 / 26,0"], ["omgekeerd", "-15,12 / 15,12 / 0,-12"], ["wijd", "-34,-4 / 30,0 / 4,26"], ["een streepje en een stip", "-17,-6 17,-6 / 0,16"]]:
			var los := Schrijver.lees(q[1]).map(func(l: PackedVector2Array) -> PackedVector2Array: return Transform2D(0.0, m - Vector2(0, 8)) * l)
			gelijk(Schrijver.oordeel(t, Schrijver.romp(t) + los)["soort"], "goed", "%s, %s" % [t, q[0]])

## Een klein dakje telt voor drie: rond of spits, van allebei de kanten, ook door een kinderhand. Alleen waar er drie horen; een plat streepje blijft twee, en een vlekje een.
func test_het_dakje() -> void:
	for t: String in ["sjien_los", "sjien_begin", "thaa_los", "thaa_begin"]:
		var m := _midden(t) - Vector2(0, 6)
		for q: Array in [["spits", "-16,-9 | 0,11 | 16,-9"], ["van de andere kant", "16,-9 | 0,11 | -16,-9"], ["rond", "-15,-8 0,8 15,-8"], ["klein", "-10,-6 | 0,7 | 10,-6"], ["scheef", "-18,-12 | 4,10 | 14,-4"]]:
			var goed := 0
			for i in 20:
				var h := KinderHand.new(i * 11 + 5)
				goed += int(Schrijver.oordeel(t, h.hand(Schrijver.romp(t) + [Transform2D(0.0, m) * Schrijver.lees(q[1])[0]]))["soort"] == "goed")
			waar(goed >= (12 if q[0] in ["klein", "scheef"] else 14), "%s, een dakje, %s: %d van 20" % [t, q[0], goed])
	var tel := func(t: String, streek: String) -> int: return Schrijver.oordeel(t, Schrijver.romp(t) + [Transform2D(0.0, _midden(t)) * Schrijver.lees(streek)[0]])["puntjes"].size()
	gelijk([tel.call("sjien_los", "-16,0 16,0"), tel.call("sjien_los", "-3,-3 | 0,3 | 3,-3"), tel.call("sjien_los", "0,0 5,5 0,8 -4,3 2,1")], [2, 1, 1], "een streepje, een vlekje, gekriebel")
	gelijk(tel.call("taa_los", "-16,-9 | 0,11 | 16,-9") < 3, true, "waar er twee horen is het geen drie")

# ------------------------------------------------------------------ Haa

## Beide kanten op, waar je ook begint, een beetje open, of met de kleine lus eerst: het is Haa. Los mag ook waar hij een hand geeft.
func test_haa_mag_op_veel_manieren() -> void:
	for q: Array in [["haa_los", "39,72 62,46 52,17 20,20 18,54 39,72", "van de andere kant"], ["haa_los", "20,20 18,54 39,74 62,46 52,17 22,18", "onderaan begonnen"], ["haa_los", "44,70 18,54 20,20 52,17 60,40 52,58", "nog een stukje open"], ["haa_los", "40,60 22,45 25,20 50,18 62,40 42,62", "rond, zonder spitsje"],
			["haa_begin", "51,32 26,57 46,77 63,63 58,28 90,25 77,62 58,87 32,85 29,36 23,18 -9,14", "het kleine rondje eerst"], ["haa_begin", "52,33 26,55 45,77 64,60 51,32 / 32,84 54,90 79,59 90,27 59,27 22,16 -9,14", "het kleine rondje los erin"], ["haa_begin", "32,84 54,90 79,59 90,27 59,27 28,40 34,68 60,58 51,32 22,16 -9,14", "met een lagere lus"]]:
		var goed := 0
		for i in 20: goed += int(Schrijver.oordeel(q[0], KinderHand.new(i * 11 + 5).hand(Schrijver.lees(q[1])))["soort"] == "goed")
		waar(goed >= (10 if q[2] == "het kleine rondje eerst" else 15), "%s, %s: %d van 20" % [q[0], q[2], goed])      # dat kost langs de linkerkant een heel stuk extra lijn
	var los := 0
	for i in 20: los += int(Schrijver.oordeel("haa_begin", KinderHand.new(i * 11 + 5).teken("haa_los"), Transform2D(), ["haa_los"])["soort"] == "goed")
	waar(los >= 18, "los waar hij een hand geeft: %d van 20" % los)

## Haa heeft geen lichtje. En kent het kind hem nog niet, dan bestaat hij niet: een Waaw met een korte staart blijft in verhaal 3 een Waaw.
func test_haa_los_en_de_anderen() -> void:
	gelijk(Schrijver.oordeel("haa_los", Schrijver.romp("haa_los") + [PackedVector2Array([Vector2(39, -110)])])["soort"], "zoekt", "een lichtje erboven")
	for t: String in ["waaw_los", "miem_los", "daal_los"]:
		for b: String in [t, "haa_los"]:
			var goed := 0
			for i in 20: goed += int(Schrijver.oordeel(t, KinderHand.new(i * 11 + 5).teken(b), Transform2D(), ["waaw_los", "miem_los", "daal_los", "haa_los"].filter(func(q: String) -> bool: return q != t))["teken"] == b)
			waar(goed >= 17, "gevraagd %s, geschreven %s: %d van 20" % [t, b, goed])
	waar(Schrijver.oordeel("waaw_los", Schrijver.romp("haa_los"), Transform2D(), [], ["haa"])["letter"] != "haa", "die kent het nog niet")
