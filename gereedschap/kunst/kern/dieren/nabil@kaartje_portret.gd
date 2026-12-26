# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil_portret.gd"
## Portret van Nabil met het kaartje op zijn pet, hoort bij nabil@kaartje.gd. Het kaartje is leeg: het spel kan er de letters op zetten (`anker` in de json: het midden, hoe breed en hoe hoog).
const Kaartje := preload("res://kern/dieren/nabil@kaartje.gd")
const MIDDEN := Vector2(43.5, 25.0)
const BREED := 27.0
const HOOG := 14.0

static func ankers() -> Dictionary: return {"nabil@kaartje/neutraal": {"kaartje": [MIDDEN.x, MIDDEN.y, BREED - 4.0, HOOG - 4.0]}}

func _hoed() -> void:
	super()
	var hoek := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(deg_to_rad(-5.0))
		return [MIDDEN.x + q.x, MIDDEN.y + q.y]
	var b := BREED * 0.5
	var h := HOOG * 0.5
	d.hoeken([hoek.call(-b, -h), hoek.call(b, -h), hoek.call(b, h), hoek.call(-b, h)], Kaartje.KAART, {"rond": 1.5, "rand": 0.5, "val": 2, "plat": 0.6})
	var s: Array = hoek.call(0.0, -h + 0.5)
	d.bol(s[0], s[1], 2.4, 2.4, Kaartje.SPELD, {"rand": 0.7})
