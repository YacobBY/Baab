# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat in hoofdstukje 29 niets zegt, al is er een microfoon, en een kind zonder microfoon. Het komt er gewoon. Faa en Qaaf zijn samen een rijtje: daar schrijft het er een van.

var geteld := {}

func _eind(h: Hoofd) -> void:
	geteld = Staat.gegevens["geteld"].duplicate()
	await super(h)

func test_wie_niets_zegt_schrijft() -> void:
	for hoort: String in ["stil", "geen"]:
		oor = hoort
		var stappen := await _volgt_de_hints(29)
		gelijk(stappen[-1], "klaar", hoort + ": het komt er gewoon")
		waar(Staat.is_thuis("ghajn") and 29 in Staat.gegevens["klaar"], hoort + ": Ghajn is thuis, en hoofdstukje 29 is af")
		gelijk(int(geteld.get("roep_hand", 0)), 1, hoort + ": van Faa en Qaaf schrijft het er maar een")
