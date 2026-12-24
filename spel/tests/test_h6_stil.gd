# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat in hoofdstukje 6 niets zegt, al is er een microfoon, en een kind zonder microfoon. Wie niet roept, schrijft; en per rijtje schrijft het er maar een.

var geteld := {}
func _eind(h: Hoofd) -> void:
	geteld = Staat.gegevens["geteld"].duplicate()
	await super(h)

func test_wie_niets_zegt_schrijft() -> void:
	for hoort: String in ["stil", "geen"]:
		oor = hoort
		var stappen := await _volgt_de_hints(6)
		gelijk(stappen[-1], "klaar", hoort + ": het komt er gewoon")
		print(hoort, geteld)
		waar(Staat.is_thuis("taa") and Staat.is_thuis("waaw") and 6 in Staat.gegevens["klaar"], hoort + ": Taa en Waaw zijn thuis, en hoofdstukje 6 is af")
