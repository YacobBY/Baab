# SPDX-License-Identifier: GPL-3.0-or-later
extends H2Zwerver
## Tien kinderen die vooraan beginnen en alles door elkaar doen. Ze komen er allemaal uit.
func test_tien_kinderen() -> void:
	for z in 10:
		grillig = [0.75, 0.5][z / 2 % 2]                     # de helft is wat rustiger, en komt er dus ook sneller
		await _zwerf(2, z)
	print("%d volgordes, %d keer weg en terug" % [volgordes.size(), weg])
	waar(volgordes.size() >= 4, "ze doen het niet allemaal hetzelfde: %d volgordes" % volgordes.size())
	waar(weg >= 20, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)
