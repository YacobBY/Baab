# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Het oordeel (kern/schrijver.gd) waar meer goed is dan een ding: de vormen in een bord met hun arm, de losse vorm op een smalle plek, een van de vier letters in de lucht, en het
## a-streepje. Gemeten met de nagemaakte kinderhand; de lotingen liggen vast, dus dit wordt rood als iemand het oordeel strenger of slordiger maakt.

const LOS := ["baa_los", "noen_los", "raa_los", "alif_los"]

func _deel(goed: int, van: int) -> float: return 100.0 * goed / maxi(van, 1)
func _anderen(t: String) -> Array: return LOS.filter(func(x: String) -> bool: return x != t) + ["baa_begin", "noen_begin"]

## Een letter die zijn buur vasthoudt, met een arm die nog zoveel verder doorloopt.
func _met_arm(h: KinderHand, t: String, arm: float) -> Array:
	var l := Schrijver.romp(t)[0]
	var kant := -3.0 if t.ends_with("begin") else 3.0
	if kant > 0.0: l.reverse()
	for i in int(arm / 3.0): l.append(l[-1] + Vector2(kant, 0.0))
	if kant > 0.0: l.reverse()
	return h.hand([l], Schrijver.puntjes(t))

## De arm mag zo lang zijn als het kind wil. Gemeten, over 360: 98 %.
func test_een_lange_arm() -> void:
	var h := KinderHand.new(41)
	var goed := 0
	for t: String in ["baa_begin", "noen_begin", "alif_eind"]: for arm: float in [0.0, 30.0, 60.0, 90.0]: for i in 30:
		goed += int(Schrijver.oordeel(t, _met_arm(h, t, arm))["soort"] == "goed")
	print("      met een arm: %.1f %% van 360 goed" % _deel(goed, 360))
	waar(_deel(goed, 360) >= 95.0, "met een arm: %.1f %%" % _deel(goed, 360))
	gelijk(Schrijver.zonder_arm("baa_begin", Schrijver.romp("baa_los")).size(), 1, "een losse Baa heeft geen arm ...")
	gelijk(Schrijver.kader(Schrijver.zonder_arm("baa_begin", Schrijver.romp("baa_los"))), Schrijver.kader(Schrijver.romp("baa_los")), "... wat daar opzij steekt gaat omhoog, en hoort erbij")

## Zoals het kind hem leerde is ook goed: Alif zonder haakje aan zijn buur, en Baa en Noen die nog niet smal zijn. Zonder `ook` niet: dan is het de vraag niet.
func test_de_losse_vorm_op_een_plek_in_een_woord() -> void:
	var h := KinderHand.new(42)
	for q: Array in [["alif_eind", "alif_los", 88.0], ["baa_begin", "baa_los", 88.0], ["noen_begin", "noen_los", 88.0]]:
		var goed := 0
		var zonder := 0
		for i in 60:
			var l := h.teken(q[1])
			var u := Schrijver.oordeel(q[0], l, Transform2D(), [q[1]])
			goed += int(u["romp"] and u["letter"] == Schrijver.letter(q[0]))
			zonder += int(Schrijver.oordeel(q[0], l)["soort"] == "goed")
		waar(_deel(goed, 60) >= q[2], "%s op de plek van %s: %.1f %%" % [q[1], q[0], _deel(goed, 60)])
		waar(zonder <= 6, "%s zonder erom te vragen: %d van 60" % [q[1], zonder])

## In de lucht zijn alle vier de letters goed, welke er ook gevraagd is, en het oordeel weet welke het werd. Gemeten: 97 % de goede, 0,4 % een andere.
func test_een_van_de_vier() -> void:
	var h := KinderHand.new(43)
	var goed := 0
	var mis := ""
	var van := 0
	for vraag: String in LOS: for schreef: String in LOS: for i in 15:
		var u := Schrijver.oordeel(vraag, h.teken(schreef), Transform2D(), _anderen(vraag))
		van += 1
		if u["soort"] == "goed" and u["letter"] == Schrijver.letter(schreef): goed += 1
		elif u["soort"] == "goed": mis += " %s werd %s" % [schreef, u["teken"]]
	print("      een van de vier: %.1f %% van %d herkend; een andere:%s" % [_deel(goed, van), van, mis])
	waar(_deel(goed, van) >= 94.0, "herkend: %.1f %%" % _deel(goed, van))
	waar(mis.count(" werd ") <= 4, "voor een ander aangezien:" + mis)

## Ook vier keer kijken maakt van gekrabbel geen letter (gemeten: 1 van 1200), en een Taa blijft een letter van later.
func test_een_van_de_vier_is_niet_alles() -> void:
	var h := KinderHand.new(44)
	var toch := 0
	for i in 80: toch += int(Schrijver.oordeel(LOS[i % 4], h.krabbel(), Transform2D(), _anderen(LOS[i % 4]))["soort"] == "goed")
	waar(toch <= 1, "gekrabbel: %d van 80 goedgekeurd" % toch)
	var later := 0
	for vraag: String in LOS: for i in 12:
		var u := Schrijver.oordeel(vraag, h.teken("taa_los"), Transform2D(), _anderen(vraag))
		later += int(u["soort"] == "ander" and u["letter"] == "taa")
	waar(later >= 40, "Taa herkend: %d van 48" % later)

## Een halve Baa lijkt op een Raa. Is Raa ook goed, dan staat er bij wat er aan Baa nog mist: dan kan het kind eerst nog verder. Vraagt niemand om Raa, dan is het gewoon een stuk.
func test_een_halve_letter_die_op_een_andere_lijkt() -> void:
	var l := Schrijver.romp("baa_los")[0]
	var half := [l.slice(0, l.size() / 2)]
	var u := Schrijver.oordeel("baa_los", half, Transform2D(), _anderen("baa_los"))
	gelijk([u["soort"], u["teken"], u["mist"].is_empty()], ["goed", "raa_los", false], "het kan een Raa zijn, of een halve Baa")
	gelijk(Schrijver.oordeel("baa_los", half)["soort"], "stuk", "en zonder Raa is het een stuk van Baa")
	u = Schrijver.oordeel("baa_los", Schrijver.romp("alif_los"), Transform2D(), _anderen("baa_los"))
	gelijk([u["teken"], u["mist"].is_empty()], ["alif_los", true], "een hele Alif is geen halve Baa")
	u = Schrijver.oordeel("noen_los", Schrijver.romp("noen_begin") + [PackedVector2Array([Schrijver.puntjes("noen_begin")[0]])], Transform2D(), _anderen("noen_los"))
	gelijk([u["soort"], u["letter"]], ["goed", "noen"], "smal, zoals vooraan in een woord, is ook Noen")
	u = Schrijver.oordeel("noen_los", Schrijver.romp("noen_begin"), Transform2D(), ["noen_begin"])
	waar(u["soort"] != "goed" and u["soort"] != "wacht", "maar pas met zijn lichtje: %s" % u["soort"])

## Een streepje is een streepje: schuin, plat, dun of wat krom. Als het maar erboven staat. Gemeten, over 120: 99 %.
func test_het_a_streepje() -> void:
	var vak := Rect2(0, 0, 90, 120)
	var streep := func(hoek: float, lang: float, midden: Vector2) -> Array: return [PackedVector2Array([midden - Vector2.from_angle(deg_to_rad(hoek)) * lang * 0.5, midden, midden + Vector2.from_angle(deg_to_rad(hoek)) * lang * 0.5])]
	for hoek: float in [-60.0, -35.0, -10.0, 0.0, 20.0, 50.0, 145.0, 180.0]: gelijk(Schrijver.streepje(streep.call(hoek, 55.0, Vector2(45, -30)), vak), "goed", "onder een hoek van %d" % hoek)
	for q: Array in [["kort", streep.call(-35.0, 18.0, Vector2(45, -30)), "goed"], ["een tikje", [PackedVector2Array([Vector2(45, -30)])], "leeg"], ["niets", [], "leeg"], ["eronder", streep.call(-35.0, 55.0, Vector2(45, 150)), "onder"],
			["dwars door de letter", streep.call(-35.0, 55.0, Vector2(45, 70)), "anders"], ["rechtop", streep.call(-90.0, 55.0, Vector2(45, -40)), "anders"], ["heel lang", streep.call(-10.0, 190.0, Vector2(45, -40)), "anders"],
			["een rondje", [Schrijver.lees("45,60 60,45 45,30 30,45 45,60")[0]], "anders"], ["ver weg", streep.call(-35.0, 55.0, Vector2(260, -30)), "anders"]]: gelijk(Schrijver.streepje(q[1], vak), q[2], q[0])
	gelijk(Schrijver.streepje(streep.call(-35.0, 110.0, Vector2(90, -60)), Rect2(vak.position, vak.size * 2.0), 2.0), "goed", "twee keer zo groot")
	var h := KinderHand.new(45)
	var goed := 0
	for i in 120:
		var l := h.teken("streepje_boven")
		var k := Schrijver.kader(l)
		goed += int(Schrijver.streepje(l, Rect2(k.get_center() + Vector2(-45, 40), Vector2(90, 120))) == "goed")
	waar(_deel(goed, 120) >= 95.0, "van een kinderhand: %.1f %%" % _deel(goed, 120))

## Hangt er een tekenvlak, dan telt elke tussenstap van de vinger. Er kan er nog een zijn: dat wat vast klaargezet wordt terwijl het kind schrijft. Wie er ook het eerst weggaat, pas na het
## laatste is het weer gewoon.
func test_elke_tussenstap_telt_zolang_er_een_vlak_hangt() -> void:
	var was := Input.use_accumulated_input
	Input.use_accumulated_input = true
	for eerst: int in [0, 1]:
		var v := [TekenVlak.new(), TekenVlak.new()]
		for n: TekenVlak in v: boom().root.add_child(n)
		gelijk(Input.use_accumulated_input, false, "er hangen er twee")
		v[eerst].free()
		gelijk(Input.use_accumulated_input, false, "nummer %d is weg, en er hangt er nog een" % eerst)
		v[1 - eerst].free()
		gelijk(Input.use_accumulated_input, true, "en nu geen meer")
	Input.use_accumulated_input = was
