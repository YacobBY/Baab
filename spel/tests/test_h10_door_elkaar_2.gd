# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 10 met kinderen die alles door elkaar doen: overal op tikken, om hulp vragen, niets zeggen, en midden in het verhaal weggaan en terugkomen. Ze komen er allemaal.
## Samen twintig, in drie bestanden: dan lopen ze naast elkaar.

func test_kinderen_7_tot_14() -> void:
	var weg := 0
	for z in range(7, 14):
		await _zwerf(10, z)
		weg += weg_geweest
	waar(weg > 3, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
