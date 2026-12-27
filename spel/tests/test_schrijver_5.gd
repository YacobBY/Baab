# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De streken en het oordeel van verhaal 5 (kern/schrijver.gd): Chaa en Djiem, die alleen aan hun lichtje uit elkaar te houden zijn, Dhaal, Faa, Zaaj achteraan, en de opgerolde Taa, die Haa is met
## twee lichtjes. Gemeten met de nagemaakte kinderhand (kinderhand.gd); de lotingen liggen vast. Hoe het tekenvlak op de lichtjes wacht staat in test_tekens_5.gd.
## De vormen die op geen enkel bord geschreven worden (Djiem in het midden, Chaa achteraan...) zijn er om te laten zien, en voor de knikkerbaan.

const NIEUW := ["chaa_los", "chaa_begin", "djiem_los", "djiem_begin", "dhaal_los", "dhaal_eind", "faa_los", "faa_begin", "zaaj_eind", "marboeta_los", "marboeta_eind"]
const ERBIJ := ["chaa_midden", "chaa_eind", "djiem_midden", "djiem_eind", "faa_midden", "faa_eind"]      ## die schrijft het kind nergens
const OUD := {"dhaal_los": "daal_los", "dhaal_eind": "daal_eind", "zaaj_eind": "raa_eind", "marboeta_los": "haa_los", "marboeta_eind": "haa_eind"}
const LOS := ["chaa_los", "djiem_los", "dhaal_los", "faa_los"]      ## wat er in hoofdstukje 25 op zee vaart

func _deel(goed: int, van: int) -> float: return 100.0 * goed / maxi(van, 1)
func _anderen(t: String) -> Array: return LOS.filter(func(q: String) -> bool: return q != t)

# ------------------------------------------------------------------ de streken

func test_ze_zijn_er_allemaal() -> void:
	for q: Array in [["chaa", ["los", "begin", "midden", "eind"], 1, true], ["djiem", ["los", "begin", "midden", "eind"], 1, false], ["faa", ["los", "begin", "midden", "eind"], 1, true], ["dhaal", ["los", "eind"], 1, true], ["zaaj", ["eind"], 1, true], ["marboeta", ["los", "eind"], 2, true], ["haa", ["eind"], 0, false]]:
		for vorm: String in q[1]:
			var t := "%s_%s" % [q[0], vorm]
			waar(Schrijver.bron().has(t), "geen streken voor " + t)
			gelijk([Schrijver.romp(t).size(), Schrijver.puntjes(t).size()], [1, q[2]], t)
			for p in Schrijver.puntjes(t): gelijk(Schrijver.staat_boven(t, p, Schrijver.romp(t)), q[3], t + ": aan welke kant")
	for t: String in OUD: gelijk([Schrijver.familie(t), Schrijver.romp(t)], [Schrijver.familie(OUD[t]), Schrijver.romp(OUD[t])], "%s staat op de romp van %s" % [t, OUD[t]])
	for vorm: String in ["los", "begin", "midden", "eind"]: gelijk(Schrijver.familie("djiem_" + vorm), Schrijver.familie("chaa_" + vorm), "Djiem en Chaa, " + vorm)

## Chaa begint links met een haakje, gaat naar rechts, en komt terug. Faa begint in zijn hals, en gaat met de klok mee rond, zoals de kop van Waaw. Welke bronnen dat zeggen staat in
## gereedschap/streken/LEESMIJ.md.
func test_waar_elke_streek_begint() -> void:
	for t: String in ["chaa_los", "djiem_los", "chaa_begin", "djiem_begin"]:
		var l := Schrijver.romp(t)[0]
		var k := Schrijver.kader([l])
		var ver := 0
		for i in l.size() / 2: if l[i].x > l[ver].x: ver = i
		waar(l[0].x < k.position.x + 26.0 and l[0].y < k.position.y + 20.0, t + ": begint links boven")
		waar(l[ver].x > k.end.x - 26.0 and l[ver].y < k.position.y + 24.0, t + ": gaat eerst naar rechts")
		waar(l[-1].x > k.end.x - 1.0 and l[-1].y > 60.0 if t.ends_with("los") else l[-1].x < k.position.x + 1.0 and absf(l[-1].y + 14.0) < 4.0, t + ": waar hij uitkomt")
	for t: String in ["faa_los", "faa_begin", "waaw_los"]:
		var l := Schrijver.romp(t)[0]
		var links := 0
		var hoog := 0
		for i in l.size() / 2:
			if l[i].y < l[hoog].y: hoog = i
		for i in hoog: if l[i].x < l[links].x: links = i
		waar(0 < links and links < hoog and l[0].x > l[links].x + 10.0, t + ": van zijn hals naar links, en over de top")
	var a := Schrijver.romp("alifje_boven")[0]
	waar(a[0].y < a[-1].y - 50.0 and absf(a[0].x - a[-1].x) < 8.0, "het kleine Alifje staat rechtop, en gaat van boven naar beneden")

## De gleuf en het bord zijn dezelfde letter: elk punt van elke streek ligt op de letter uit het lettertype, of er een haar naast.
func test_de_streken_liggen_over_het_lettertype() -> void:
	const MAAT := 218
	for q: Array in [["chaa", "\u062e"], ["djiem", "\u062c"], ["faa", "\u0641"]]: for rij: Array in [["los"], ["begin", "midden", "eind"]]:
		_ligt_erop(q[1].repeat(rij.size()), rij.map(func(v: String) -> String: return "%s_%s" % [q[0], v]), MAAT)
	_ligt_erop("\u0647\u0629", ["haa_begin", "marboeta_eind"], MAAT)
	_ligt_erop("\u0647\u0630", ["haa_begin", "dhaal_eind"], MAAT)
	_ligt_erop("\u0647\u0632", ["haa_begin", "zaaj_eind"], MAAT)
	_ligt_erop("\u0629", ["marboeta_los"], MAAT)
	_ligt_erop("\u0630", ["dhaal_los"], MAAT)
func _ligt_erop(ar: String, sleutels: Array, maat: int) -> void:
	var s := Schrift.new(ar, range(ar.length()).map(func(i: int) -> Dictionary: return {"van": i, "tot": i}))
	for i in ar.length():
		var inkt := {}
		for r in s.strepen(i, maat, "romp"): for x in range(r.position.x, r.end.x): inkt[Vector2i(x, r.position.y)] = true
		var ernaast := 0
		var l: PackedVector2Array = Transform2D(0.0, s.nul(i) * Schrift.HONDERD) * Schrijver.romp(sleutels[i])[0]
		for p in l: ernaast += int(not inkt.has(Vector2i((p * maat / Schrift.HONDERD).floor())))
		waar(ernaast <= 3, "%s: %d van %d punten naast de letter" % [sleutels[i], ernaast, l.size()])
		for p in Schrijver.puntjes(sleutels[i]):
			var hier := (p + s.nul(i) * Schrift.HONDERD) / Schrift.HONDERD
			waar(s.letters[i]["lichtjes"].size() > 0 and Array(s.letters[i]["lichtjes"]).any(func(g: Vector2) -> bool: return g.distance_to(hier) < 0.06), sleutels[i] + ": zijn lichtje ligt waar het op het bord ligt")

# ------------------------------------------------------------------ de nagemaakte kinderhand

func test_een_kinderhand_wordt_goedgekeurd() -> void:
	for q: Array in [[1.0, 60, 95.0], [1.5, 30, 82.0]]:
		var goed := 0
		var mis := ""
		for t: String in NIEUW + ERBIJ:
			var hier := 0
			for i: int in q[1]:
				var h := KinderHand.new(i * 7 + 3)
				h.slof = q[0]
				hier += int(Schrijver.oordeel(t, h.teken(t))["soort"] == "goed")
			if t in NIEUW: goed += hier
			print("        %s %d van %d" % [t, hier, q[1]])
			if t in NIEUW and hier * 100 < int(q[1]) * (84 if q[0] == 1.0 else 66): mis += " %s %d" % [t, hier]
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
		for i in 3:
			van += 1
			if Schrijver.oordeel(t, KinderHand.new(i * 13 + 7).teken(b))["soort"] == "goed": fout_ += " %s als %s" % [b, t]
	print("      een heel andere letter: %d van %d goedgekeurd:%s" % [fout_.count(" als "), van, fout_])
	waar(fout_.count(" als ") * 100 <= van, "hoogstens een op de honderd: %d van %d:%s" % [fout_.count(" als "), van, fout_])
	for t: String in ["chaa_los", "djiem_begin", "faa_los", "faa_begin", "marboeta_los"]: for i in 20: waar(Schrijver.oordeel(t, KinderHand.new(i).krabbel())["soort"] != "goed", "gekrabbel is geen " + t)

# ------------------------------------------------------------------ Chaa en Djiem

## De tabel van "Zo gaat een andere letter, nu er twintig zijn": zoveel lichtjes boven en eronder, wie staat er?
func test_de_tabel() -> void:
	for q: Array in [["chaa_los", ["haa_dik", "chaa", "", "", ""], ["djiem", ""]], ["chaa_begin", ["haa_dik", "chaa", "", "", ""], ["djiem", ""]], ["djiem_midden", ["haa_dik", "chaa", "", "", ""], ["djiem", ""]], ["daal_los", ["daal", "dhaal", "", "", ""], ["", ""]], ["dhaal_eind", ["daal", "dhaal", "", "", ""], ["", ""]],
			["faa_los", ["", "faa", "qaaf", "", ""], ["", ""]], ["faa_begin", ["", "faa", "qaaf", "", ""], ["", ""]], ["haa_los", ["haa", "", "marboeta", "", ""], ["", ""]], ["haa_eind", ["haa", "", "marboeta", "", ""], ["", ""]], ["raa_eind", ["raa", "zaaj", "", "", ""], ["", ""]]]:
		for n in 5: gelijk(Schrijver.letter_van(q[0], n, 0), q[1][n], "%s met %d boven" % [q[0], n])
		for n in 2: gelijk(Schrijver.letter_van(q[0], 0, n + 1), q[2][n], "%s met %d eronder" % [q[0], n + 1])
	gelijk(Schrijver.letter_van("haa_los", 2, 0, ["marboeta"]), "", "wie de opgerolde Taa nog niet kent hoort er niets van")
	gelijk(Schrijver.letter_van("chaa_los", 0, 0, ["haa_dik"]), "", "en de kop met de buik zonder lichtje is in verhaal 5 nog niemand")

## Het lichtje zegt wie het is: door een kinderhand, los en vooraan, gevraagd en in de lucht, waar ze allebei mogen.
func test_chaa_en_djiem_uit_elkaar() -> void:
	for slof: float in [1.0, 1.5]: for vorm: String in ["los", "begin"]: for wie: Array in [["chaa", "djiem"], ["djiem", "chaa"]]:
		var a := "%s_%s" % [wie[0], vorm]
		var b := "%s_%s" % [wie[1], vorm]
		var ander := 0
		var lucht := 0
		var mis := 0
		for i in 60:
			var h := KinderHand.new(i * 11 + 5)
			h.slof = slof
			var u := Schrijver.oordeel(a, h.teken(b))
			ander += int(u["soort"] == "ander" and u["letter"] == wie[1])
			h = KinderHand.new(i * 11 + 5)
			h.slof = slof
			u = Schrijver.oordeel(a, h.teken(b), Transform2D(), [b])
			lucht += int(u["soort"] == "goed" and u["teken"] == b)
			mis += int(u["soort"] == "goed" and u["teken"] == a)
		print("      slordigheid %.1f: %s gevraagd en %s geschreven: %d van 60 herkend; mogen ze allebei: %d, en %d keer voor de ander aangezien" % [slof, a, b, ander, lucht, mis])
		waar(ander >= (54 if slof == 1.0 else 45) and lucht >= (54 if slof == 1.0 else 45), "%s waar %s gevraagd is: %d en %d van 60" % [b, a, ander, lucht])
		waar(mis <= 1, "%d keer voor de ander aangezien" % mis)

## Een lichtje dat net boven de streep ligt, en een dat net eronder ligt. Weet het vlak wat er gevraagd is, dan is het ruim. Mogen ze allebei (in de lucht), dan telt wat er staat.
func test_net_boven_en_net_eronder() -> void:
	for vorm: String in ["los", "begin"]:
		var romp := Schrijver.romp("chaa_" + vorm)
		var x := 40.0                                     # daar is de streep dun: verder naar rechts loopt de terugweg er vlak onder
		var streep := INF
		for p in romp[0]: if absf(p.x - x) < 8.0: streep = minf(streep, p.y)
		var wie := func(vraag: String, ver: float, ook: Array) -> String: return Schrijver.oordeel("%s_%s" % [vraag, vorm], romp + [PackedVector2Array([Vector2(x, streep + ver)])], Transform2D(), ook)["letter"]
		for q: Array in [["chaa", -20.0, "chaa"], ["chaa", 20.0, "chaa"], ["djiem", 20.0, "djiem"], ["djiem", -20.0, "djiem"], ["djiem", -45.0, "chaa"], ["chaa", -45.0, "chaa"]]:
			gelijk(wie.call(q[0], q[1], []), q[2], "%s gevraagd, %s, het lichtje %d eronder" % [q[0], vorm, q[1]])
		for q: Array in [["chaa", -20.0, "chaa"], ["chaa", 20.0, "djiem"], ["djiem", 20.0, "djiem"], ["djiem", -20.0, "chaa"]]:
			gelijk(wie.call(q[0], q[1], ["%s_%s" % ["djiem" if q[0] == "chaa" else "chaa", vorm]]), q[2], "%s gevraagd en de ander mag ook, %s, het lichtje %d eronder" % [q[0], vorm, q[1]])

## Ook als het lichtje van Djiem hoog in zijn buik, onder zijn buik, of ver naar voren ligt.
func test_overal_in_de_buik() -> void:
	for p: Vector2 in [Vector2(60, -5), Vector2(90, -10), Vector2(80, 60), Vector2(120, 40), Vector2(60, 40), Vector2(140, 20), Vector2(85, 135)]:
		gelijk(Schrijver.oordeel("djiem_los", Schrijver.romp("djiem_los") + [PackedVector2Array([p])])["soort"], "goed", "Djiem, het lichtje op %s" % p)
	for p: Vector2 in [Vector2(20, -100), Vector2(90, -125), Vector2(135, -95)]: gelijk(Schrijver.oordeel("chaa_los", Schrijver.romp("chaa_los") + [PackedVector2Array([p])])["soort"], "goed", "Chaa, het lichtje op %s" % p)

## Bij Faa en bij Zaaj achteraan hangt het lichtje zelf al hoog. Dan mag het nog een stuk hoger, en is het geen hand op het glas.
func test_een_hoog_lichtje() -> void:
	for q: Array in [["faa_los", 32.0], ["zaaj_eind", 38.0]]:
		var hoog := Schrijver.puntjes(q[0])[0] - Vector2(0.0, q[1])
		gelijk(Schrijver.oordeel(q[0], Schrijver.romp(q[0]) + [PackedVector2Array([hoog])])["soort"], "goed", "%s, het lichtje %d hoger" % q)
		gelijk(Schrijver.oordeel(q[0], Schrijver.romp(q[0]) + [PackedVector2Array([hoog - Vector2(0.0, 60.0)])])["puntjes"].size(), 0, q[0] + ": maar een hand op het glas telt niet")

## Zonder lichtje wacht het: niemand zegt dat dat ook een letter is. Met twee zoekt er een.
func test_zonder_lichtje() -> void:
	for t: String in ["chaa_los", "chaa_begin", "djiem_los", "djiem_begin", "faa_los", "faa_begin"]:
		var wacht := 0
		for i in 20:
			var u := Schrijver.oordeel(t, KinderHand.new(i * 11 + 5).hand(Schrijver.romp(t)), Transform2D(), [], ["haa_dik"])
			wacht += int(u["romp"] and u["soort"] == "wacht")
		waar(wacht >= 17, "%s zonder lichtje: %d van 20 keer wacht het" % [t, wacht])
	for t: String in ["chaa_los", "djiem_los"]: gelijk(Schrijver.oordeel(t, Schrijver.romp(t) + [Vector2(60, -115), Vector2(110, -115)].map(func(p: Vector2) -> PackedVector2Array: return PackedVector2Array([p])))["soort"], "zoekt", t + " met twee erboven")

## Een kind zet het haakje anders, of laat het weg, begint rechts, of schrijft de kop en de buik los.
func test_de_kop_mag_op_veel_manieren() -> void:
	for q: Array in [["djiem_los", "12,45 14,62 40,64 90,58 134,60 | 84,44 34,2 13,-38 24,-76 66,-96 110,-94 152,-84", "met een echt haakje"], ["djiem_los", "15,60 134,60 | 84,46 34,2 13,-38 24,-76 66,-96 110,-94 152,-84", "een rechte streep"], ["djiem_los", "15,60 134,60 / 110,56 50,20 13,-38 24,-76 66,-96 110,-94 152,-84", "de kop los van de buik"],
			["djiem_los", "15,58 100,60 | 60,40 25,5 13,-38 24,-76 66,-96 110,-94 152,-84", "een korte kop"], ["djiem_los", "15,58 134,60 | 60,40 15,-10 25,-70 80,-100 130,-80 145,-55", "een ronde buik"], ["djiem_begin", "12,60 60,66 142,55 | 75,38 20,16 -9,14", "vooraan, een rechte streep"], ["djiem_begin", "8,50 28,78 80,62 120,54 | 60,24 0,14 -60,14", "vooraan, met een lange arm"], ["djiem_begin", "15,68 140,60 | 60,10 -9,10", "vooraan, spits"]]:
		var goed := 0
		for i in 20: goed += int(Schrijver.oordeel(q[0], KinderHand.new(i * 11 + 5).hand(Schrijver.lees(q[1]), Schrijver.puntjes(q[0])))["soort"] == "goed")
		print("        %s, %s: %d van 20" % [q[0], q[2], goed])
		waar(goed >= 15, "%s, %s: %d van 20" % [q[0], q[2], goed])

# ------------------------------------------------------------------ Faa

## Een lange arm hoort erbij: naar zijn buur toe (vooraan), of van zijn buur af (achteraan). Net zo ruim als bij Raa en Daal achteraan, en bij Sien en Miem vooraan.
func test_met_een_lange_arm() -> void:
	for t: String in ["chaa_begin", "djiem_begin", "faa_begin", "marboeta_eind", "dhaal_eind", "zaaj_eind"]: for arm: float in [40.0, 60.0]:
		var goed := 0
		for i in 30:
			var l := Schrijver.romp(t)[0]
			if t.ends_with("begin"): l.append_array(Schrijver.verdeel(PackedVector2Array([l[-1], l[-1] - Vector2(arm, 0)]), 20).slice(1))
			else: l = Schrijver.verdeel(PackedVector2Array([l[0] + Vector2(arm, 0), l[0]]), 20) + l.slice(1)
			goed += int(Schrijver.oordeel(t, KinderHand.new(i * 11 + 5).hand([l], Schrijver.puntjes(t)))["soort"] == "goed")
		print("        %s, met een arm van %d: %d van 30" % [t, arm, goed])
		waar(goed >= (22 if arm < 50.0 else 19), "%s, met een arm van %d: %d van 30" % [t, arm, goed])

## De andere kant op, een groot of een klein rondje, een platte of een ronde staart: het is Faa.
func test_faa_mag_op_veel_manieren() -> void:
	for q: Array in [["faa_los", "190,88 187,111 174,121 161,114 154,99 157,84 172,77 188,80 194,62 168,34 120,18 70,14 32,24 24,50 31,78", "tegen de klok in"], ["faa_los", "185,70 150,70 140,100 165,125 195,105 196,60 165,30 110,14 50,14 24,34 24,70", "een groot rondje"], ["faa_los", "188,88 170,82 162,96 174,112 190,104 194,70 185,30 150,14 90,12 40,14 22,30 20,55", "een plat bakje"],
			["faa_begin", "53,70 44,88 31,93 18,82 14,67 23,54 40,50 55,54 57,40 40,24 -9,14", "vooraan, tegen de klok in"], ["faa_begin", "55,40 20,42 8,70 30,98 58,80 58,40 38,18 -9,14 -60,14", "vooraan, groot, met een lange arm"]]:
		var goed := 0
		for i in 20: goed += int(Schrijver.oordeel(q[0], KinderHand.new(i * 11 + 5).hand(Schrijver.lees(q[1]), Schrijver.puntjes(q[0])))["soort"] == "goed")
		print("        %s, %s: %d van 20" % [q[0], q[2], goed])
		waar(goed >= 15, "%s, %s: %d van 20" % [q[0], q[2], goed])

## Naast Miem, Waaw en Haa. Vooraan is Faa een rondje met een arm, en dat is Miem ook: het lichtje zegt wie het is. En met twee is het een letter van later.
func test_faa_naast_miem_waaw_en_haa() -> void:
	for q: Array in [["faa_begin", "miem_begin", "miem"], ["miem_begin", "faa_begin", "faa"], ["faa_los", "waaw_los", "waaw"], ["waaw_los", "faa_los", "faa"], ["faa_los", "haa_los", "haa"], ["faa_begin", "haa_begin", "haa"], ["faa_begin", "qaaf_begin", "qaaf"]]:
		var hij := 0
		var fout_ := 0
		for i in 30:
			var u := Schrijver.oordeel(q[0], KinderHand.new(i * 11 + 5).teken(q[1]))
			hij += int(u["letter"] == q[2])
			fout_ += int(u["soort"] == "goed")
		print("      %s waar %s gevraagd is: %d van 30 herkend, %d goedgekeurd" % [q[1], q[0], hij, fout_])
		gelijk(fout_, 0, "%s is geen %s" % [q[1], q[0]])
		if q[0] != "faa_begin" or q[1] == "qaaf_begin": waar(hij >= 20, "%s waar %s gevraagd is: %d van 30" % [q[1], q[0], hij])
	var twee := Schrijver.romp("faa_los") + [Vector2(150, -165), Vector2(185, -165)].map(func(p: Vector2) -> PackedVector2Array: return PackedVector2Array([p]))
	gelijk([Schrijver.oordeel("faa_los", twee)["soort"], Schrijver.oordeel("faa_los", twee)["letter"]], ["ander", "qaaf"], "Faa los met twee lichtjes")

# ------------------------------------------------------------------ een oude letter met nieuwe lichtjes

## Wie Daal schrijft waar Dhaal gevraagd is, of Haa waar de opgerolde Taa hoort, heeft de romp al. En andersom herkent het oordeel de nieuwe.
func test_oud_en_nieuw() -> void:
	for t: String in OUD:
		var wacht := 0
		var nieuw := 0
		for i in 20:
			var u := Schrijver.oordeel(t, KinderHand.new(i * 11 + 5).hand(Schrijver.romp(t)))
			wacht += int(u["romp"] and u["soort"] == "ander" and u["letter"] == Schrijver.letter(OUD[t]))
			u = Schrijver.oordeel(OUD[t], KinderHand.new(i * 11 + 5).teken(t))
			nieuw += int(u["soort"] == "ander" and u["letter"] == Schrijver.letter(t))
		print("        %s: %d van 20 keer staat de romp er; en waar %s gevraagd is %d van 20 herkend" % [t, wacht, OUD[t], nieuw])
		waar(wacht >= 17, "%s zonder lichtjes: %d van 20 keer staat de romp er" % [t, wacht])
		waar(nieuw >= 16, "%s waar %s gevraagd is: %d van 20" % [t, OUD[t], nieuw])
	gelijk(Schrijver.oordeel("marboeta_los", Schrijver.romp("haa_los") + [PackedVector2Array([Vector2(41, -115)])])["soort"], "zoekt", "een lichtje op de opgerolde Taa: het tweede komt nog")

## Wat er in hoofdstukje 25 op zee vaart, met de drie andere erbij: wie het kind schrijft, die is het.
func test_op_zee() -> void:
	for t: String in LOS: for b: String in LOS:
		var goed := 0
		var mis := 0
		for i in 30:
			var u := Schrijver.oordeel(t, KinderHand.new(i * 13 + 2).teken(b), Transform2D(), _anderen(t))
			goed += int(u["soort"] == "goed" and u["teken"] == b)
			mis += int(u["soort"] == "goed" and u["teken"] != b)
		waar(goed >= 25 and mis <= 1, "gevraagd %s, geschreven %s: %d van 30, en %d keer een ander" % [t, b, goed, mis])

# ------------------------------------------------------------------ wie ze nog niet kent merkt niets

## In verhaal 1 tot en met 4 staan deze letters er niet: het oordeel zegt daar precies wat het zei.
func test_wie_ze_niet_kent_merkt_niets() -> void:
	var nog_niet := ["chaa", "faa", "marboeta", "haa_dik", "qaaf", "ajn", "hamza", "saad", "taa_dik", "jaa_kaal"]
	for t: String in ["miem_begin", "waaw_los", "haa_los", "daal_los", "raa_los", "sien_los", "jaa_los", "laam_begin", "haa_begin"]: for b: String in ["miem_begin", "waaw_los", "haa_los", "daal_los", "jaa_los", "kaaf_los", "noen_begin", "baa_begin", "marboeta_los", "faa_begin", "chaa_los", "faa_los"]: for i in 3:
		var u := Schrijver.oordeel(t, KinderHand.new(i * 13 + 7).teken(b), Transform2D(), [], nog_niet)
		waar(not u["letter"] in ["chaa", "djiem", "faa", "marboeta", "qaaf"], "%s waar %s gevraagd is: %s" % [b, t, u["letter"]])
