# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een kind dat in hoofdstukje 31 niets zegt, al is er een microfoon, en een kind zonder microfoon. Het komt er gewoon.

func test_wie_niets_zegt_schrijft() -> void:
	for hoort: String in ["stil", "geen"]:
		oor = hoort
		var stappen := await _volgt_de_hints(31)
		gelijk(stappen[-1], "klaar", hoort + ": het komt er gewoon")
		waar(Staat.is_thuis("saad") and 31 in Staat.gegevens["klaar"], hoort + ": Saad is thuis, en hoofdstukje 31 is af")
		gelijk(Staat.tas, Staat.BEGIN[32]["tas"], hoort + ": het lampje zit in de tas, zoals hoofdstukje 32 begint")
