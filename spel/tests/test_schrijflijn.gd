# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## In de spelletjes ligt onder een letter de schrijflijn (de eigenaar, 31 december 2026: "lijken da en ra niet op elkaar?").
## Daal staat erop, Raa zakt erdoorheen: op een vis, een kaartje of een deur is dat het enige verschil tussen die twee.

const INKT := Color("4a2f63")
const LIJN := Color("a994b8")

## [de rij van de lijn, hoeveel inkt eronder, hoeveel erboven]
func _meet(p: Image, inkt: Color, lijn: Color) -> Array:
	var rij := -1
	var meest := 0
	for y in p.get_height():
		var n := 0
		for x in p.get_width(): if p.get_pixel(x, y).is_equal_approx(lijn): n += 1
		if n > meest:
			meest = n
			rij = y
	var onder := 0
	var boven := 0
	for y in p.get_height(): for x in p.get_width(): if p.get_pixel(x, y).is_equal_approx(inkt):
		if y > rij + 1: onder += 1
		elif y < rij: boven += 1
	return [rij, onder, boven, meest]

func test_daal_staat_op_de_lijn_en_raa_zakt_erdoor() -> void:
	for dik: int in [1, 2]:
		var verf := {"rand": Color("fffaf0"), "vol": INKT, "stip": Color("ff9d2e"), "stip_rand": Color("2a1a40"), "lijn": LIJN}
		var uit := {}
		for wie: String in ["daal", "dhaal", "raa", "zaaj", "baa", "waaw", "alif", "noen"]:
			var p := Image.create_empty(47, 36, false, Image.FORMAT_RGBA8)
			SpelBeeld.druk(p, wie + "_los", Rect2(0, 0, 47, 36), verf, dik)
			uit[wie] = _meet(p, INKT, LIJN)
			waar(uit[wie][0] > 0 and uit[wie][3] >= 14, "%s, dik %d: er ligt een lijn (%s)" % [wie, dik, uit[wie]])
		for wie: String in ["daal", "dhaal", "baa", "alif"]:
			waar(uit[wie][1] <= 3, "%s, dik %d: staat op de lijn (%s)" % [wie, dik, uit[wie]])
			waar(uit[wie][0] < 35, "%s, dik %d: de lijn ligt niet tegen de rand (%s)" % [wie, dik, uit[wie]])
		for wie: String in ["raa", "zaaj", "waaw", "noen"]:
			waar(uit[wie][1] >= 12, "%s, dik %d: zakt door de lijn (%s)" % [wie, dik, uit[wie]])
			waar(uit[wie][2] >= 8, "%s, dik %d: begint boven de lijn (%s)" % [wie, dik, uit[wie]])

## Zonder "lijn" in de verf verandert er niets: het broodje en de plaatjes van het kiesscherm blijven zoals ze waren.
func test_zonder_lijn_geen_lijn() -> void:
	var p := Image.create_empty(47, 36, false, Image.FORMAT_RGBA8)
	SpelBeeld.druk(p, "daal_los", Rect2(0, 0, 47, 36), {"rand": Color("fffaf0"), "vol": INKT, "stip": Color("ff9d2e"), "stip_rand": Color("2a1a40")}, 1)
	gelijk(_meet(p, INKT, LIJN)[3], 0, "geen lijn")

## Op een deur staat een klank in de letters van de borden: daar ligt de lijn waar het lettertype hem heeft.
func test_de_lijn_op_een_deur() -> void:
	for paar: Array in [["daal", false], ["raa", true], ["taa", false], ["waaw", true]]:
		var s := Schrift.van(Schrift.klank(paar[0], false, "streepje"))
		var maat := 40
		var p := s.teken(maat, ["goud"])
		var rij := int(s.lijn(maat))
		waar(rij > 4 and rij <= p.get_height(), "%s: de lijn ligt in het plaatje (%d van %d)" % [paar[0], rij, p.get_height()])
		var onder := 0
		for y in range(mini(rij + 3, p.get_height()), p.get_height()): for x in p.get_width(): if p.get_pixel(x, y).a > 0.5: onder += 1
		gelijk(onder > 30, paar[1], "%s: inkt onder de lijn (%d)" % [paar[0], onder])
