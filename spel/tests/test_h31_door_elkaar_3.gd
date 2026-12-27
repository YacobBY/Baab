# SPDX-License-Identifier: GPL-3.0-or-later
extends H31Zwerver
## Kinderen die in hoofdstukje 31 alles door elkaar doen: ze tikken op wat ze zien, lopen de toren in en uit, zeggen niets of iets anders, en gaan midden in het verhaal weg en komen terug.
## Twintig kinderen, vijf per bestand (test_h31_door_elkaar.gd, en _2 tot en met _4): dan draaien ze naast elkaar.
func test_vijf_kinderen() -> void: await _kinderen(10, 15)
