# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das_portret.gd"
## Portret van de tuinman, hoort bij tuinman.gd: de das, ouder, met witte wenkbrauwen, een strohoed en een groen schort waar geen naam op staat.
const Tuinman := preload("res://kern/dieren/tuinman.gd")

func maten() -> Dictionary: return super().merged({"oog": [11.5, 59.5, 4.0, 4.4], "hoed": [42.0, 18.0], "mond": [74.0, 6.0], "lip": 70.5, "trek": ["slaperig"]}, true)

func lijf() -> void:
	d.bol(44, 117, 28, 36, Tuinman.HEMD, {"e": 2.4})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 11, 80], [44 + s * 16, 80], [44 + s * 15, 94], [44 + s * 10, 94]], Tuinman.GROEN_D, {"op": true, "rond": 1.5, "rand": 0.4})
	d.hoeken([[29, 90], [59, 90], [62, 99], [26, 99]], Tuinman.GROEN, {"op": true, "rond": 2.0, "rand": 0.5, "val": 0})
	d.hoeken([[37, 93], [51, 93], [51, 99], [37, 99]], Tuinman.HEMD, {"op": true, "rond": 1.0, "rand": 0.5})

func _oortje(s: float) -> void:
	var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
	var q: Array = {"perk": [25, 43], "hang": [28, 53], "plat": [27, 50]}.get(st, [26, 46])
	var x: float = 44 + s * q[0]
	d.bol(x, q[1], 7.6, 7.8, C["l"], {"rand": 0.5, "e": 2.15})
	d.bol(x, q[1] + 1.2, 5.8, 6.0, C["d"], {"op": true})

func _pet(y0: float, w: float) -> void:
	d.bol(44, y0 - 10, w + 0.5, 12.0, Tuinman.STRO, {"e": 2.6})
	d.bol(44, y0 - 5, w + 0.8, 4.6, Tuinman.GROEN_D, {"e": 4.0, "op": true})
	d.bol(44, y0, w + 14, 5.6, Tuinman.STRO, {"e": 2.3, "val": 3})
	for q: Array in [[-24, 1.0, 5], [-13, 2.6, 7], [2, 1.6, 6], [14, 2.8, 6], [23, 0.8, 5], [-9, -14, 5], [3, -17, 6], [6, -11.5, 6]]:      # wat stro
		d.lijn(44 + q[0], y0 + q[1], 44 + q[0] + q[2], y0 + q[1], Tuinman.STRO_D.lerp(Tuinman.STRO, 0.35))

func voor(_m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 12.0, 51.5, 5.4, 1.9, Color("#FFFFFF"), {"hoek": s * -8.0, "rand": 0.4})
	d.dy = 0.0

## Zware oogleden, zoals bij iemand die al veel plantjes zag opkomen; niet zo zwaar dat hij slaapt.
func _ooglid(x: float, y: float, rx: float, ry: float, s: float, af: float, scheef: float, kleur: Color) -> void:
	super(x, y, rx, ry, s, af - (1.5 if gevoel == "neutraal" else 0.0), scheef, kleur)

## Nadenken: een pootje tegen de kin, uit een linnen mouw.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[36, 91], [24, 88], [19, 97], [34, 97]], Tuinman.HEMD, {"rand": 0.5, "rond": 3.0})
	d.bol(32, 86, 6.8, 5.6, C["t"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(30 + i * 4, 82, 30 + i * 4, 84, (C["t"] as Color).darkened(0.28))
