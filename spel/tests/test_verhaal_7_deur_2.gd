# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het nagemaakte hoofdstukje 31, met kinderen die alles door elkaar doen, en midden in het verhaal weggaan en terugkomen (de andere proef: test_verhaal_7_deur.gd).

func test_drie_kinderen_door_elkaar() -> void:
	Hoofd.boek = {31: "res://tests/nep/hoofdstuk31.gd"}
	grillig = 0.4
	for z in 3: await _zwerf(31, z)
	Hoofd.boek = {}
	load("res://tests/nep/rotsplekken.gd").ruim_op()
