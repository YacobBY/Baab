# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De laatste zes van de twintig (zie test_h3_door_elkaar.gd), en twee die bijna alleen maar zomaar iets doen.

func test_nog_zes_kinderen() -> void:
	for z in range(14, 20): await _zwerf(3, z)

func test_twee_druktemakers() -> void:
	grillig = 0.95
	for z in 2: await _zwerf(3, 100 + z)
