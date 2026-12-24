# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat niets zegt, al is er een microfoon. Wie niet roept, schrijft; en per rijtje schrijft het er maar een.

var geteld := {}
func _eind(h: Hoofd) -> void:
	geteld = Staat.gegevens["geteld"].duplicate()
	await super(h)

func test_wie_niets_zegt_schrijft() -> void:
	oor = "stil"
	var stappen := await _volgt_de_hints(3)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	gelijk([geteld.get("schrijf_keer", 0), geteld.get("roep_hand", 0), geteld.get("roep_zelf", 0), geteld.get("lees_hand", 0)], [7.0, 2.0, 3.0, 1.0],
		"drie letters meer: een voor de wand, een voor het woord, en een voor de bootjes")
	waar(Staat.is_thuis("raa") and not Staat.heeft("lucifers"), "en er is vuur")
