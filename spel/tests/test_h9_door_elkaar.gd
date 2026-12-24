# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 9 met kinderen die alles door elkaar doen: overal op tikken, de tuin in en weer terug, om hulp vragen, niets zeggen, en midden in het verhaal weggaan en terugkomen. Ze
## komen er allemaal. (De andere tien staan in test_h9_door_elkaar_2.gd.)

func test_tien_kinderen() -> void: await _tien(0)

func _tien(vanaf: int) -> void:
	OS.low_processor_usage_mode_sleep_usec = 1500        # zonder scherm slaapt de motor er anders 6900 per beeld
	var weg := 0
	var in_de_tuin := 0
	for z in range(vanaf, vanaf + 10):
		await _zwerf(9, z)
		weg += weg_geweest
		in_de_tuin += int(bezocht.get("tuin", 0))
	OS.low_processor_usage_mode_sleep_usec = 6900
	waar(weg > 5, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
	waar(in_de_tuin > 5, "en ze liepen vaak genoeg de tuin in: %d keer" % in_de_tuin)
