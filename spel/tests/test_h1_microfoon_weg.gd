# SPDX-License-Identifier: GPL-3.0-or-later
extends Speelproef
func test_microfoon_valt_weg() -> void:
	var u := await _met_oor(func(o: Node) -> void:
		o.antwoorden = ["goed", "goed"]
		o.daarna = "geen")
	waar("poort" in u[0], "het verhaal gaat door tot de poort")
