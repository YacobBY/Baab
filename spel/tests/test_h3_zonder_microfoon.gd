# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Zonder microfoon is er steeds even tijd om het zelf te zeggen, en dan doet de hand het.

func test_zonder_microfoon() -> void:
	oor = "geen"
	var stappen := await _volgt_de_hints(3)
	for s: String in ["wand", "rana", "leuning", "raa_gieten", "raa", "fornuis", "fornuis_lezen", "ketel", "water", "lucifers", "laarzen", "thee", "dak", "klaar"]: waar(s in stappen, "stap " + s)
	gelijk(Staat.gegevens["geteld"].get("schrijf_keer", 0), 7.0, "vier letters van het verhaal, en drie in plaats van roepen en lezen")
	waar(Staat.is_thuis("raa") and 3 in Staat.gegevens["klaar"], "Raa is thuis, en hoofdstukje 3 is af")
