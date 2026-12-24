# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/olifant_portret.gd"
## Portret van Nabil, hoort bij nabil.gd: de olifant met zijn blauwe pet, zonder strik.
const Nabil := preload("res://kern/dieren/nabil.gd")

func lijf() -> void:
	d.bol(44, 122, 34, 42, C["b"], {"e": 2.5})
	d.bol(44, 118, 17, 32, C["l"], {"e": 2.4, "plat": 0.3})

func _hoed() -> void:
	var kant := func(x: float, y: float) -> Array:                  # een beetje scheef
		var q := Vector2(x, y).rotated(deg_to_rad(-5.0))
		return [44.0 + q.x, 31.0 + q.y]
	var hier := func(cx: float, cy: float, rx: float, ry: float, k: Color, o := {}) -> void:
		var q: Array = kant.call(cx, cy)
		d.bol(q[0], q[1], rx, ry, k, {"hoek": -5.0}.merged(o))
	hier.call(0, -10.5, 24.5, 9.8, Nabil.PET[0], {"e": 2.4})
	hier.call(0, -1.6, 18.6, 5.2, Nabil.PET[1], {"e": 3.6, "val": 1})
	hier.call(0, 4.4, 17.0, 4.8, Nabil.PET[2], {"e": 2.4, "val": 3})
	var a: Array = kant.call(-9, 3.0)
	var b: Array = kant.call(8, 3.0)
	d.lijn(a[0], a[1], b[0], b[1], (Nabil.PET[2] as Color).lightened(0.22))
	for i in 27:                                                    # het gouden koord
		var q: Array = kant.call(-17.0 + i * 34.0 / 26.0, 0.8 + 1.8 * (1.0 - pow((i - 13) / 13.0, 2)))
		d.px(int(q[0]), int(q[1] + d.dy), Nabil.GOUDDRAAD if i % 3 else Nabil.GOUDDRAAD.darkened(0.2))
	hier.call(0, -4.4, 4.0, 4.4, Nabil.GOUDDRAAD, {"rand": 0.9, "val": 1})
	hier.call(0, -4.4, 1.5, 1.7, Color("#FFF6D8"), {"op": true})
