# SPDX-License-Identifier: GPL-3.0-or-later
extends H26Zwerver
## Kinderen die in hoofdstukje 26 alles door elkaar doen: ze tikken op wat ze zien, zeggen niets of iets anders, en gaan midden in het verhaal weg en komen terug. Ze komen er allemaal.
## Twintig kinderen, vijf per bestand (test_h26_door_elkaar.gd, en _2 tot en met _4): dan draaien ze naast elkaar.
func test_vijf_kinderen() -> void: await _kinderen(10, 15)
