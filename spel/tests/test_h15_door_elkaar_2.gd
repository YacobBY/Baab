# SPDX-License-Identifier: GPL-3.0-or-later
extends H15zwerver
## Hoofdstukje 15, nog zeven kinderen die alles door elkaar doen: zie test_h15_door_elkaar.gd.

func test_kinderen_7_tot_14() -> void:
	var weg := 0
	for z in range(7, 14):
		await _zwerf(15, z)
		weg += weg_geweest
	waar(weg > 3, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
