# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat in hoofdstukje 33 niets zegt, al is er een microfoon, en een kind zonder microfoon. Het komt er gewoon.

func test_wie_niets_zegt_schrijft() -> void:
	for hoort: String in ["stil", "geen"]:
		oor = hoort
		var stappen := await _volgt_de_hints(33)
		gelijk(stappen[-1], "klaar", hoort + ": het komt er gewoon")
		waar(Staat.is_thuis("dhaa_dik") and 33 in Staat.gegevens["klaar"], hoort + ": Zaa is thuis, en hoofdstukje 33 is af")
