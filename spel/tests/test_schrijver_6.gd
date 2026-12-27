# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De streken en het oordeel van verhaal 6 (kern/schrijver.gd): de diepe Haa (de kop met de buik, zonder lichtje), Qaaf, Ajn en Ghajn, en het vogeltje alleen (hamza). Gemeten met de nagemaakte
## kinderhand (kinderhand.gd); de lotingen liggen vast. De twee an-streepjes, en hoe het tekenvlak wacht, staan in test_tekens_6.gd.

const NIEUW := ["haa_dik_los", "haa_dik_begin", "haa_dik_midden", "qaaf_los", "qaaf_begin", "qaaf_midden", "ajn_los", "ajn_begin", "ajn_eind", "ghajn_los", "ghajn_begin", "hamza_los"]
const ERBIJ := ["haa_dik_eind", "qaaf_eind", "ajn_midden", "ghajn_midden", "ghajn_eind"]      ## die schrijft het kind nergens
const LOS := ["haa_dik_los", "qaaf_los", "ajn_los", "ghajn_los"]      ## wat er in hoofdstukje 30 op zee vaart

func _deel(goed: int, van: int) -> float: return 100.0 * goed / maxi(van, 1)

func test_ze_zijn_er_allemaal() -> void:
	for q: Array in [["haa_dik", 0], ["qaaf", 2], ["ajn", 0], ["ghajn", 1]]: for vorm: String in ["los", "begin", "midden", "eind"]:
		var t := "%s_%s" % [q[0], vorm]
		waar(Schrijver.bron().has(t), "geen streken voor " + t)
		gelijk([Schrijver.romp(t).size(), Schrijver.puntjes(t).size(), Schrijver.letter(t), Schrijver.vorm(t)], [1, q[1], q[0], vorm], t)
		for p in Schrijver.puntjes(t): waar(Schrijver.staat_boven(t, p, Schrijver.romp(t)), t + ": boven")
	for vorm: String in ["los", "begin", "midden", "eind"]:
		gelijk(Schrijver.familie("haa_dik_" + vorm), Schrijver.familie("djiem_" + vorm), "de diepe Haa staat op de romp van Djiem, " + vorm)
		gelijk(Schrijver.familie("ghajn_" + vorm), Schrijver.familie("ajn_" + vorm), "Ghajn staat op die van Ajn, " + vorm)
	for vorm: String in ["begin", "midden"]: gelijk(Schrijver.familie("qaaf_" + vorm), Schrijver.familie("faa_" + vorm), "Qaaf staat op die van Faa, " + vorm)
	gelijk([Schrijver.romp("hamza_los").size(), Schrijver.romp("anstreepjes_boven").size()], [1, 2], "het vogeltje alleen, en de twee streepjes")

## Qaaf begint in zijn hals en gaat rond zoals Faa en Waaw. Ajn begint boven, met het kleine boogje, en maakt dan het grote. Van de an-streepjes komt het onderste eerst.
func test_waar_elke_streek_begint() -> void:
	var l := Schrijver.romp("qaaf_los")[0]
	var k := Schrijver.kader([l])
	waar(l[0].x > k.position.x + 0.7 * k.size.x and l[l.size() / 10].x < l[0].x and l[-1].x < k.position.x + 0.3 * k.size.x, "Qaaf: van zijn hals naar links, en hij eindigt links")
	for t: String in ["ajn_los", "ajn_begin", "ghajn_los"]:
		l = Schrijver.romp(t)[0]
		k = Schrijver.kader([l])
		waar(l[0].y < k.position.y + 20.0 and l[l.size() / 6].x < l[0].x, t + ": begint boven, en gaat naar links")
	waar(Schrijver.romp("ajn_los")[0][-1].y > 70.0, "het grote boogje eindigt onder de regel")
	var s := Schrijver.romp("anstreepjes_boven")
	waar(s[0][0].y > s[1][0].y + 20.0 and s[0][0].x > s[0][-1].x, "eerst het onderste streepje, van rechts naar links")

func test_de_streken_liggen_over_het_lettertype() -> void:
	for q: Array in [["haa_dik", "\u062d"], ["qaaf", "\u0642"], ["ajn", "\u0639"], ["ghajn", "\u063a"]]: for rij: Array in [["los"], ["begin", "midden", "eind"]]:
		_ligt_erop(q[1].repeat(rij.size()), rij.map(func(v: String) -> String: return "%s_%s" % [q[0], v]))
	_ligt_erop("\u0621", ["hamza_los"])
func _ligt_erop(ar: String, sleutels: Array, maat := 218) -> void:
	var s := Schrift.new(ar, range(ar.length()).map(func(i: int) -> Dictionary: return {"van": i, "tot": i}))
	for i in ar.length():
		var inkt := {}
		for r in s.strepen(i, maat, "romp"): for x in range(r.position.x, r.end.x): inkt[Vector2i(x, r.position.y)] = true
		var ernaast := 0
		var l: PackedVector2Array = Transform2D(0.0, s.nul(i) * Schrift.HONDERD) * Schrijver.romp(sleutels[i])[0]
		for p in l: ernaast += int(not inkt.has(Vector2i((p * maat / Schrift.HONDERD).floor())))
		waar(ernaast <= 3, "%s: %d van %d punten naast de letter" % [sleutels[i], ernaast, l.size()])

# ------------------------------------------------------------------ de nagemaakte kinderhand

func test_een_kinderhand_wordt_goedgekeurd() -> void: _kinderhand(1.0, 60, 95.0, 84)
func test_een_slordige_kinderhand() -> void: _kinderhand(1.5, 30, 80.0, 60)
func _kinderhand(slof: float, keer: int, samen: float, elk: int) -> void:
	var goed := 0
	var mis := ""
	for t: String in NIEUW + ERBIJ:
		var hier := 0
		for i in keer:
			var h := KinderHand.new(i * 7 + 3)
			h.slof = slof
			hier += int(Schrijver.oordeel(t, h.teken(t))["soort"] == "goed")
		if t in NIEUW: goed += hier
		print("        %s %d van %d" % [t, hier, keer])
		if t in NIEUW and hier * 100 < keer * elk: mis += " %s %d" % [t, hier]
	print("      een kinderhand, slordigheid %.1f: %.1f %% van %d goedgekeurd" % [slof, _deel(goed, NIEUW.size() * keer), NIEUW.size() * keer])
	waar(_deel(goed, NIEUW.size() * keer) >= samen, "goedgekeurd: %.1f %%" % _deel(goed, NIEUW.size() * keer))
	gelijk(mis, "", "geen letter die veel lastiger is dan de andere")

## In het midden heeft de kop met de buik twee armen, en een platte kop: het hoogste punt ligt bij elk kind ergens anders. Toch is hij net zo goed te herkennen als vooraan (*bahr*, *nahnoe*).
func test_de_platte_kop_in_het_midden() -> void:
	for t: String in ["haa_dik_midden", "djiem_midden", "chaa_midden"]:
		var goed := 0
		for i in 60: goed += int(Schrijver.oordeel(t, KinderHand.new(i * 7 + 3).teken(t))["soort"] == "goed")
		waar(goed >= 55, "%s: %d van 60" % [t, goed])

## Een heel andere letter, in dezelfde vorm: hoogstens een op de honderd.
func test_een_heel_andere_letter() -> void:
	var fout_ := ""
	var van := 0
	var alle: Array = Schrijver.tekens().filter(func(t: String) -> bool: return Schrijver.vorm(t) in ["los", "begin", "midden", "eind"])
	for t: String in alle: for b: String in alle:
		if not (t in NIEUW or b in NIEUW) or Schrijver.letter(t) == Schrijver.letter(b) or Schrijver.familie(t) == Schrijver.familie(b) or Schrijver.vorm(t) != Schrijver.vorm(b): continue
		for i in 2:
			van += 1
			if Schrijver.oordeel(t, KinderHand.new(i * 13 + 7).teken(b))["soort"] == "goed": fout_ += " %s als %s" % [b, t]
	print("      een heel andere letter: %d van %d goedgekeurd:%s" % [fout_.count(" als "), van, fout_])
	waar(fout_.count(" als ") * 100 <= van, "hoogstens een op de honderd: %d van %d:%s" % [fout_.count(" als "), van, fout_])
	for t: String in ["haa_dik_los", "qaaf_los", "ajn_los", "ajn_begin", "hamza_los"]: for i in 20: waar(Schrijver.oordeel(t, KinderHand.new(i).krabbel())["soort"] != "goed", "gekrabbel is geen " + t)

# ------------------------------------------------------------------ het lichtje zegt wie het is

## De tabel van "Zo gaat een andere letter, nu er vierentwintig zijn": zoveel boven, en een in de buik.
func test_de_tabel() -> void:
	for q: Array in [["haa_dik_los", ["haa_dik", "chaa", "", ""], "djiem"], ["haa_dik_midden", ["haa_dik", "chaa", "", ""], "djiem"], ["qaaf_begin", ["", "faa", "qaaf", ""], ""], ["qaaf_midden", ["", "faa", "qaaf", ""], ""], ["qaaf_los", ["", "", "qaaf", ""], ""], ["qaaf_eind", ["", "", "qaaf", ""], ""],
			["ajn_los", ["ajn", "ghajn", "", ""], ""], ["ajn_begin", ["ajn", "ghajn", "", ""], ""], ["ghajn_eind", ["ajn", "ghajn", "", ""], ""]]:
		for n in 4: gelijk(Schrijver.letter_van(q[0], n, 0), q[1][n], "%s met %d boven" % [q[0], n])
		gelijk(Schrijver.letter_van(q[0], 0, 1), q[2], "%s met een in zijn buik" % q[0])

## Met een lichtje is het Djiem of Chaa, en andersom. Door een kinderhand, in elke vorm die het kind schrijft.
func test_de_drie_van_de_kop() -> void:
	for vorm: String in ["los", "begin", "midden"]: for a: String in ["haa_dik", "djiem", "chaa"]: for b: String in ["haa_dik", "djiem", "chaa"]:
		var hij := 0
		for i in 20: hij += int(Schrijver.oordeel("%s_%s" % [a, vorm], KinderHand.new(i * 11 + 5).teken("%s_%s" % [b, vorm]))["letter"] == b)
		waar(hij >= (17 if vorm != "midden" else 14), "%s, gevraagd %s, geschreven %s: %d van 20" % [vorm, a, b, hij])

func test_ajn_en_ghajn_en_faa_en_qaaf() -> void:
	for q: Array in [["ajn_los", "ghajn_los"], ["ajn_begin", "ghajn_begin"], ["qaaf_begin", "faa_begin"], ["qaaf_midden", "faa_midden"], ["faa_los", "qaaf_los"]]: for om: Array in [[q[0], q[1]], [q[1], q[0]]]:
		var hij := 0
		for i in 20: hij += int(Schrijver.oordeel(om[0], KinderHand.new(i * 11 + 5).teken(om[1]))["letter"] == Schrijver.letter(om[1]))
		print("        gevraagd %s, geschreven %s: %d van 20" % [om[0], om[1], hij])
		if om != ["qaaf_los", "faa_los"]: waar(hij >= 15, "gevraagd %s, geschreven %s: %d van 20" % [om[0], om[1], hij])
	var nog := 0
	for i in 20:
		var u := Schrijver.oordeel("ghajn_begin", KinderHand.new(i * 11 + 5).teken("ajn_begin"))
		nog += int(u["romp"] and u["letter"] == "ajn")
	waar(nog >= 17, "Ajn waar Ghajn gevraagd is: %d van 20 keer staat de romp er" % nog)

## De lichte Haa en de diepe hebben een heel andere vorm: het kind krijgt nooit de ene voor de andere.
func test_de_twee_haas() -> void:
	for vorm: String in ["los", "begin", "midden"]: for i in 20:
		waar(Schrijver.oordeel("haa_dik_" + vorm, KinderHand.new(i * 11 + 5).teken("haa_" + vorm))["soort"] != "goed", "de lichte is niet de diepe, " + vorm)
		waar(Schrijver.oordeel("haa_" + vorm, KinderHand.new(i * 11 + 5).teken("haa_dik_" + vorm))["soort"] != "goed", "de diepe is niet de lichte, " + vorm)

## Chaa, Djiem en de diepe Haa naast Ajn en Ghajn: allemaal een kop met een grote buik. Aan het boogje zie je wie het is.
func test_de_kop_en_het_boogje() -> void:
	for q: Array in [["chaa_los", "ghajn_los", "ghajn"], ["ghajn_los", "chaa_los", "chaa"], ["haa_dik_los", "ajn_los", "ajn"], ["ajn_los", "haa_dik_los", "haa_dik"], ["haa_dik_begin", "ajn_begin", "ajn"], ["ajn_begin", "haa_dik_begin", "haa_dik"]]:
		var hij := 0
		var fout_ := 0
		for i in 40:
			var u := Schrijver.oordeel(q[0], KinderHand.new(i * 11 + 5).teken(q[1]))
			hij += int(u["letter"] == q[2])
			fout_ += int(u["soort"] == "goed")
		print("      gevraagd %s, geschreven %s: %d van 40 herkend, %d goedgekeurd" % [q[0], q[1], hij, fout_])
		waar(hij >= 30 and fout_ <= 1, "gevraagd %s, geschreven %s: %d van 40 herkend, %d goedgekeurd" % [q[0], q[1], hij, fout_])

## Wat er in hoofdstukje 30 op zee vaart, met de drie andere erbij: wie het kind schrijft, die is het. (Hangt het lichtje van Ghajn heel hoog, dan zag het vlak het niet, en is het Ajn.)
func test_op_zee() -> void:
	for t: String in LOS: for b: String in LOS:
		var goed := 0
		var mis := 0
		for i in 20:
			var u := Schrijver.oordeel(t, KinderHand.new(i * 13 + 2).teken(b), Transform2D(), LOS.filter(func(q: String) -> bool: return q != t))
			goed += int(u["soort"] == "goed" and u["teken"] == b)
			mis += int(u["soort"] == "goed" and u["teken"] != b)
		waar(goed >= 16 and mis <= (2 if b == "ghajn_los" else 1), "gevraagd %s, geschreven %s: %d van 20, en %d keer een ander" % [t, b, goed, mis])

## Een Ajn zonder puntje aan zijn boogje, met een ronde kop, of met de twee boogjes los. Een vogeltje dat meer een z of een kleine Ajn is. Een Qaaf met een ondiepe kom.
func test_het_mag_op_veel_manieren() -> void:
	for q: Array in [["ajn_los", "85,95 60,100 35,85 28,65 40,48 70,46 | 45,28 20,-10 15,-50 40,-85 90,-98 155,-82", "zonder puntje"], ["ajn_los", "90,90 60,102 30,80 40,50 85,50 / 85,50 40,25 14,-20 20,-70 70,-96 155,-82", "twee losse boogjes"], ["ajn_begin", "88,88 60,96 28,72 35,48 80,47 | 40,22 -9,14", "vooraan, zonder puntje"], ["ajn_begin", "88,88 60,96 28,72 35,48 70,44 | 40,22 -9,14", "vooraan, met een erg kort boogje"],
			["ajn_eind", "122,15 85,25 60,45 40,60 45,80 75,80 80,60 60,42 25,5 14,-40 40,-85 90,-98 155,-82", "achteraan, een groot lusje"], ["qaaf_los", "128,56 100,54 92,75 115,97 136,80 138,45 115,5 75,-5 35,5 18,30 30,70", "een ondiepe kom"], ["qaaf_los", "134,70 128,90 112,97 97,84 97,62 115,52 134,60 140,35 120,-2 70,-15 28,2 18,35 32,71", "tegen de klok in"],
			["hamza_los", "60,55 30,55 14,30 40,10 80,18 | 45,0 9,-20", "rond"], ["hamza_los", "62,55 20,45 14,20 70,15 / 80,15 9,-20", "met een los streepje"]]:
		var goed := 0
		for i in 20: goed += int(Schrijver.oordeel(q[0], KinderHand.new(i * 11 + 5).hand(Schrijver.lees(q[1]), Schrijver.puntjes(q[0])))["soort"] == "goed")
		print("        %s, %s: %d van 20" % [q[0], q[2], goed])
		waar(goed >= (11 if "erg kort" in q[2] else 14), "%s, %s: %d van 20" % [q[0], q[2], goed])
