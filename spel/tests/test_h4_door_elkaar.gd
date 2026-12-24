# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Proef
## Twintig kinderen die alles door elkaar doen: ze tikken op wat ze zien, vragen om hulp, zeggen steeds iets anders, spelen met de toeter, en gaan midden in het verhaal weg en komen
## terug. Ze komen er allemaal uit.
func test_door_elkaar() -> void:
	var weg := 0
	for z in 20:
		await _zwerf(4, z)
		weg += weg_geweest
	waar(weg > 10, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
