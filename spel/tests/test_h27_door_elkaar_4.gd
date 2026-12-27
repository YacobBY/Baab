# SPDX-License-Identifier: GPL-3.0-or-later
extends H27Zwerver
## Kinderen die in hoofdstukje 27 alles door elkaar doen: ze tikken op wat ze zien, zeggen niets of iets anders, en gaan midden in het verhaal weg en komen terug. Ze komen er allemaal.
## Twintig kinderen, vijf per bestand (test_h27_door_elkaar.gd, en _2 tot en met _4): dan draaien ze naast elkaar.
func test_vijf_kinderen() -> void: await _kinderen(15, 20)
