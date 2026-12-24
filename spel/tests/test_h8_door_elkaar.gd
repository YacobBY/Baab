# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 8 met kinderen die alles door elkaar doen: overal op tikken, heen en weer tussen de tuin en het tuinhuis, om hulp vragen, niets zeggen, en midden in het verhaal weggaan en
## terugkomen. Ze komen er allemaal. Hier de eerste tien; de andere tien staan in test_h8_door_elkaar_2.gd, dan duurt het niet zo lang.

func test_tien_kinderen() -> void:
	var weg := 0
	var heen_en_weer := 0
	for z in 10:
		await _zwerf(8, z)
		weg += weg_geweest
		heen_en_weer += int(bezocht.get("tuin", 0)) - 1
	waar(weg > 5, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
	waar(heen_en_weer > 5, "en ze liepen vaak genoeg terug naar de tuin: %d keer" % heen_en_weer)
