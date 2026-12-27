# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De nieuwe letters van verhaal 7 door een nagemaakte kinderhand (kinderhand.gd; de lotingen liggen vast). Wat elke letter is staat in test_schrijver_7.gd.

const NIEUW := ["saad_los", "saad_begin", "taa_dik_los", "taa_dik_midden", "taa_dik_eind", "dhaa_dik_los", "dhaa_dik_midden", "daad_los", "daad_begin", "jaa_kaal_eind", "jaa_kaal_los"]
const ERBIJ := ["saad_midden", "saad_eind", "taa_dik_begin", "dhaa_dik_begin", "dhaa_dik_eind", "daad_midden", "daad_eind"]      ## die schrijft het kind nergens
const LOS := ["saad_los", "taa_dik_los", "dhaa_dik_los", "daad_los"]      ## wat er in hoofdstukje 35 op zee vaart

func _hoe_vaak(t: String, b: String, keer: int, wat: Callable, stap := 11) -> int:
	var n := 0
	for i in keer: n += int(wat.call(Schrijver.oordeel(t, KinderHand.new(i * stap + 5).teken(b))))
	return n

func test_een_kinderhand_wordt_goedgekeurd() -> void: _kinderhand(1.0, 40, 95.0, 87)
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
		if hier * 100 < keer * elk: mis += " %s %d" % [t, hier]
	var deel := 100.0 * goed / (NIEUW.size() * keer)
	print("      een kinderhand, slordigheid %.1f: %.1f %% goedgekeurd" % [slof, deel])
	waar(deel >= samen, "goedgekeurd: %.1f %%" % deel)
	gelijk(mis, "", "geen letter die veel lastiger is dan de andere")

## Saad en Daad delen een romp, en de dikke Taa en Zaa ook. Alleen het lichtje zegt wie het is.
func test_met_en_zonder_lichtje() -> void:
	for q: Array in [["saad", "daad"], ["taa_dik", "dhaa_dik"]]: for vorm: String in ["los", "begin", "midden", "eind"]: for om: Array in [q, [q[1], q[0]]]:
		var hij := _hoe_vaak("%s_%s" % [om[0], vorm], "%s_%s" % [om[1], vorm], 15, func(u: Dictionary) -> bool: return u["romp"] and u["letter"] == om[1])
		waar(hij >= 12, "%s: gevraagd %s, geschreven %s: %d van 15" % [vorm, om[0], om[1], hij])
	var slapen := _hoe_vaak("jaa_kaal_eind", "jaa_eind", 20, func(u: Dictionary) -> bool: return u["romp"] and u["letter"] == "jaa")
	waar(slapen >= 17, "Jaa met zijn lichtjes, waar ze slapen: %d van 20" % slapen)

## De dikke broer en zijn dunne lijken niet op elkaar: hoogstens een van de twintig keer krijgt het kind de ene voor de andere. Schrijft het Sien waar Saad hoort, dan is dat Sien, en die komt kijken.
func test_de_dunne_broer() -> void:
	for q: Array in [["saad", "sien"], ["taa_dik", "taa"], ["dhaa_dik", "dhaal"], ["daad", "daal"]]: for om: Array in [q, [q[1], q[0]]]:
		var fout_ := _hoe_vaak(om[0] + "_los", om[1] + "_los", 20, func(u: Dictionary) -> bool: return u["soort"] == "goed")
		var hij := _hoe_vaak(om[0] + "_los", om[1] + "_los", 20, func(u: Dictionary) -> bool: return u["letter"] == om[1])
		print("      gevraagd %s, geschreven %s: %d van 20 herkend, %d goedgekeurd" % [om[0], om[1], hij, fout_])
		waar(fout_ <= 1 and hij >= 15, "gevraagd %s, geschreven %s: %d van 20 herkend, %d goedgekeurd" % [om[0], om[1], hij, fout_])

## Wat er in hoofdstukje 35 op zee vaart, met de drie andere erbij: wie het kind schrijft, die is het.
func test_op_zee() -> void:
	for t: String in LOS: for b: String in LOS:
		var goed := 0
		var mis := 0
		for i in 20:
			var u := Schrijver.oordeel(t, KinderHand.new(i * 13 + 2).teken(b), Transform2D(), LOS.filter(func(q: String) -> bool: return q != t))
			goed += int(u["soort"] == "goed" and u["teken"] == b)
			mis += int(u["soort"] == "goed" and u["teken"] != b)
		waar(goed >= 17 and mis <= 2, "gevraagd %s, geschreven %s: %d van 20, en %d keer een ander" % [t, b, goed, mis])

## Een Saad zonder tandje aan zijn huisje, met een groot of een klein huisje, of met een ondiep lijf. Een trommel met de stok ernaast, of in een streek.
func test_het_mag_op_veel_manieren() -> void:
	for q: Array in [["saad_los", "143,15 165,60 200,82 232,66 215,30 170,14 125,14 | 122,-15 105,-50 60,-62 20,-40 14,-8 27,13", "zonder tandje"], ["saad_los", "143,15 160,42 190,56 215,46 205,24 170,14 128,14 115,34 119,0 105,-44 60,-60 20,-45 12,-12 27,13", "een plat huisje"],
			["saad_los", "143,15 150,70 190,105 235,85 225,35 170,12 128,14 115,40 119,0 105,-44 60,-60 20,-45 12,-12 27,13", "een groot huisje"], ["saad_los", "143,15 165,60 200,82 232,66 215,30 170,14 128,14 115,36 116,5 95,-24 60,-32 25,-22 12,0 22,18", "een ondiep lijf"],
			["saad_los", "115,16 145,14 175,17 215,33 234,55 225,72 200,72 172,53 150,25 128,14 115,36 119,0 105,-44 60,-60 20,-45 12,-12 27,13", "het huisje de andere kant op"],
			["taa_dik_los", "76,24 100,60 141,74 157,52 120,22 60,14 12,27 / 90,150 88,20", "de stok midden op de trommel"], ["taa_dik_los", "73,144 76,24 | 100,60 141,74 157,52 120,22 60,14 12,27", "alles in een streek"], ["taa_dik_los", "76,24 100,60 141,74 157,52 120,22 60,14 12,27 / 75,24 73,144", "de stok van onder naar boven"],
			["taa_dik_los", "76,20 95,85 140,95 160,55 120,18 60,14 12,20 / 73,150 76,20", "een ronde trommel"], ["taa_dik_eind", "197,14 80,16 100,60 141,74 157,52 120,22 60,14 12,27 / 73,144 76,16", "achteraan"], ["taa_dik_midden", "155,14 41,16 60,60 104,74 120,52 85,22 -9,14 / 40,144 40,16", "in het midden"]]:
		var goed := 0
		for i in 15: goed += int(Schrijver.oordeel(q[0], KinderHand.new(i * 11 + 5).hand(Schrijver.lees(q[1])))["soort"] == "goed")
		print("        %s, %s: %d van 15" % [q[0], q[2], goed])
		waar(goed >= 11, "%s, %s: %d van 15" % [q[0], q[2], goed])
