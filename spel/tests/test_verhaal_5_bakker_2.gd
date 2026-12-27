# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het nagemaakte hoofdstukje 21, met kinderen die alles door elkaar doen, en midden in het verhaal weggaan en terugkomen (de andere proef: test_verhaal_5_bakker.gd). Het bord en het vlaggetje zijn hier
## elk een lang stuk zonder bewaren: daarom gaat het kind er minder vaak weg dan in de proeven van een echt hoofdstukje.

func test_drie_kinderen_door_elkaar() -> void:
	Hoofd.boek = {21: "res://tests/nep/hoofdstuk21.gd"}
	grillig = 0.4
	for z in 3: await _zwerf(21, z)
	Hoofd.boek = {}
	load("res://tests/nep/bakkerplekken.gd").ruim_op()
