# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
func test_wie_niets_zegt_schrijft() -> void:
	var u := await _met_oor(func(o: Node) -> void: o.daarna = "stil")
	gelijk(u[1].count(["woord_baab"]), 2, "na een keer helpen nog een keer geluisterd")
	gelijk(u[3].get("lees_hand", 0), 1.0, "de hand doet het")
	gelijk(u[3].get("schrijf_keer", 0), 5.0, "een letter meer geschreven")
