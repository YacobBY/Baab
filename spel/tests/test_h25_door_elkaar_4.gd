# SPDX-License-Identifier: GPL-3.0-or-later
extends H25Zwerver
## Kinderen die in hoofdstukje 25 alles door elkaar doen: ze tikken op wat ze zien, zeggen niets of iets anders, en gaan midden in het verhaal weg en komen terug. Ze komen er allemaal.
## Zie test_h25_door_elkaar.gd.
func test_vijf_kinderen() -> void: await _kinderen(15, 20)
