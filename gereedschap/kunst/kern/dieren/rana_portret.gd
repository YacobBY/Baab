# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Rana, hoort bij rana.gd: de poes van portret.gd, kleiner in beeld en met grotere ogen, en een rode strik bij haar oor.
const Rana := preload("res://kern/dieren/rana.gd")
const LAGER := 6.0                                ## zoveel lager zit haar hoofd dan dat van een grote poes

var strik := Rana.STRIK

func maten() -> Dictionary:
	return {"oog": [12.0, 58.0, 5.6, 6.6], "mond": [70.0, 5.0], "hoed": [42.0, 19.0], "hals": [80.0, 14.0], "wang": [18.5, 66.5], "trek": ["blos"]}

func lijf() -> void:
	kind = "poes"                                 # dan krijgt ze de neus en de mond van een poes
	d.bol(44, 113, 23, 34, C["b"], {"e": 2.3})
	d.bol(44, 112, 12.5, 30, C["l"], {"e": 2.3, "plat": 0.3})

func kop(m: Dictionary) -> void:
	d.dy += LAGER
	_puntoren(15.5, 42, 10.5, 19, C["b"], C["e"], C["b"])
	d.bol(44, 58, 25, 19.5, C["b"], {"e": 2.4, "val": 3})
	_tekening()
	_ogen(m)
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 5.0, 69, 6.8, 5.6, C["l"], {"plat": 0.05})
	d.bol(44, 72, 7, 4.2, C["l"], {"plat": 0.55})
	_neus(44, 65.0, 3.1, 2.0, Color("#E48A90"))
	_mond(m)
	_snorharen(m)

## Streepjes op haar voorhoofd en bij haar wangen. (Yara heeft vlekken.)
func _tekening() -> void:
	d.hoeken([[42.2, 38], [45.8, 38], [45, 47], [43, 47]], C["d"], {"op": true})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 5.5, 38], [44 + s * 9, 39], [44 + s * 6.4, 45.5]], C["d"], {"op": true})
		d.hoeken([[44 + s * 26, 60], [44 + s * 26, 63], [44 + s * 20.5, 61.6]], C["d"], {"op": true})

## De strik gaat over haar oor heen: twee lussen en een knoop, een beetje scheef.
func voor(_m: Dictionary) -> void:
	var scheef := func(px: float, py: float) -> Array:
		var q := Vector2(px, py).rotated(deg_to_rad(-20.0))
		return [27.0 + q.x, 40.0 + q.y]
	for s: float in [-1.0, 1.0]:
		d.hoeken([scheef.call(s * 1.5, -2.4), scheef.call(s * 12.0, -7.8), scheef.call(s * 14.4, -1.0), scheef.call(s * 12.6, 7.0), scheef.call(s * 1.5, 2.6)], strik, {"rand": 0.6, "glad": 1, "rond": 3.0, "val": 2})
		var a: Array = scheef.call(s * 4.0, 0.0)
		var b: Array = scheef.call(s * 9.5, -0.6)
		d.lijn(a[0], a[1], b[0], b[1], strik.darkened(0.28))
	d.bol(27, 40, 3.8, 4.2, strik.darkened(0.08), {"rand": 0.7, "val": 1})
	d.dy -= LAGER
