# SPDX-License-Identifier: GPL-3.0-or-later
extends H2Kind
## Het oor hoort steeds een stem die het niet kent: een kind dat iets anders zegt, of een ander in de kamer. De tweede stem telt altijd.
func test_de_tweede_stem_telt() -> void:
	var u := await _speel_2("stem")
	gelijk([u["telt"]["schrijf_keer"], u["telt"].get("lees_stem", 0.0)], [3.0, 1.0], "het hoeft niets extra te schrijven")
	gelijk(u["vroeg"].count(["naam_alif"]), 4, "bij elke letter een tweede kans")
	gelijk(u["vroeg"].count(["woord_baab"]), 2, "en bij het woord ook")
	gelijk([u["tas"], u["klaar"]], [["thee", "kwast"], [2]], "en alles gebeurt")
