# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana_portret.gd"
## Portret van Rana tussen de dadels, hoort bij rana@vol.gd: haar wangen bol, en het masker van de luipaard schuin op haar kop geschoven.
const Vol := preload("res://kern/dieren/rana@vol.gd")

## Haar mond is vol: hij gaat maar een klein stukje open.
func _bouw(stukken: Array, zak: float) -> void:
	open_ *= 0.6
	super(stukken, zak)

func _snorharen(m: Dictionary) -> void:                     # vlak voor haar snorharen: haar wangen, over de rand van haar kop heen
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 20.5, 70.5, 10.0, 9.0, C["b"], {"e": 2.1, "rand": 0.25})
		d.stip(44 + s * 22.0, 69.0, 4.2, 2.4, BLOS.lerp(C["b"], 0.12))
	super(m)

func voor(m: Dictionary) -> void:
	_masker()
	super(m)

## Het masker: schuin, met twee ronde oren, gevlekt, en met gaten waar je doorheen kijkt. Ze heeft er zelf niets meer aan.
func _masker() -> void:
	var kant := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(deg_to_rad(9.0))
		return [52.0 + q.x, 31.0 + q.y]
	var hier := func(x: float, y: float, rx: float, ry: float, k: Color, o := {}) -> void:
		var q: Array = kant.call(x, y)
		d.bol(q[0], q[1], rx, ry, k, {"hoek": 9.0}.merged(o))
	for s: float in [-1.0, 1.0]:
		hier.call(s * 13.0, -10.5, 5.4, 5.4, Vol.GEEL, {"rand": 0.4})
		hier.call(s * 13.0, -10.0, 2.8, 2.8, Vol.VLEK, {"op": true, "plat": 0.4})
	hier.call(0.0, 0.0, 18.5, 12.6, Vol.GEEL, {"e": 2.4, "rand": 0.4, "val": 3})
	hier.call(0.0, 6.0, 8.6, 6.0, C["l"], {"op": true, "e": 2.2})
	hier.call(0.0, 2.6, 2.6, 1.7, Vol.VLEK, {"op": true, "plat": 0.4})
	for s: float in [-1.0, 1.0]:
		hier.call(s * 8.0, -1.4, 3.6, 3.2, Vol.GAT, {"op": true, "toon": 3})
		for q: Array in [[4.0, -8.6, 1.7, 1.3], [10.0, -7.4, 1.5, 1.2], [14.4, -1.6, 1.2, 1.7], [13.4, 4.6, 1.6, 1.2]]: hier.call(s * q[0], q[1], q[2], q[3], Vol.VLEK, {"op": true, "plat": 0.4})
	var a: Array = kant.call(0.0, 4.2)
	var b: Array = kant.call(0.0, 6.8)
	d.lijn(a[0], a[1], b[0], b[1], Vol.VLEK)
