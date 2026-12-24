# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Nog tien kinderen die in hoofdstukje 6 alles door elkaar doen; zie test_h6_door_elkaar.gd.

func test_nog_tien_kinderen() -> void: for z in range(10, 20): await _zwerf(6, z)
