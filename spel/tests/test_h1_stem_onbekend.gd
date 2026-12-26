# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
func test_een_stem_die_niet_herkend_wordt_telt_de_tweede_keer() -> void:
	var u := await _met_oor(func(o: Node) -> void: o.daarna = "stem")
	gelijk(u[1].count(["naam_baa"]), 5, "bij elke naam een tweede kans; ba nazeggen op het bord van de poort is meteen goed")
	gelijk(u[1].count(["woord_baab"]), 2, "twee keer geluisterd bij het woord")
	gelijk(u[3].get("lees_stem", 0), 1.0, "en dan is het goed")
