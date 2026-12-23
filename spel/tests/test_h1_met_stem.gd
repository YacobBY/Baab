# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
func test_met_stem() -> void:
	var u := await _met_oor(func(o: Node) -> void: o.daarna = "goed")
	gelijk(u[1], [["naam_baa"], ["naam_baa"], ["naam_alif"], ["naam_alif"], ["woord_baab"]], "er wordt vijf keer geluisterd")
	gelijk(u[3].get("lees_stem", 0), 1.0, "het woord werd gelezen")
	gelijk(u[3].get("schrijf_keer", 0), 4.0, "vier letters geschreven: elke letter twee keer")
