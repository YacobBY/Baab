# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Nog zeven kinderen die alles door elkaar doen (zie test_h3_door_elkaar.gd).

func test_nog_zeven_kinderen() -> void:
	for z in range(7, 14): await _zwerf(3, z)
