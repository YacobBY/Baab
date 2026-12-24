# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil_portret.gd"
## Portret van Nabil zonder zijn pet, hoort bij nabil@kaal.gd.

func _hoed() -> void:
	for q: Array in [[-3.0, 27.4, -28.0, 5.0], [0.4, 25.6, 4.0, 6.4], [3.8, 27.8, 32.0, 4.6]]: d.bol(44 + q[0], q[1], 1.3, q[3], (C["d"] as Color).darkened(0.16), {"hoek": q[2]})
