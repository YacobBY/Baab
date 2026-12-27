# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat in hoofdstukje 26 niets zegt, al is er een microfoon, en een kind zonder microfoon. Het komt er gewoon.

func test_wie_niets_zegt_schrijft() -> void:
	for hoort: String in ["stil", "geen"]:
		oor = hoort
		var stappen := await _volgt_de_hints(26)
		gelijk(stappen[-1], "klaar", hoort + ": het komt er gewoon")
		waar(Staat.is_thuis("haa_dik") and 26 in Staat.gegevens["klaar"], hoort + ": de diepe Haa is thuis, en hoofdstukje 26 is af")
