# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/tinus_portret.gd"
## Portret van de wasbeer van het winkeltje, hoort bij wasbeer.gd: het gezicht van Tinus, met een gele band met een knoop, lange wimpers, en de bandjes van haar schort.
## Ze heeft een gevoel meer dan de anderen: `schuim`, met schuim op haar oren. Zo hoort ze niets.
const Was := preload("res://kern/dieren/wasbeer.gd")

func maten() -> Dictionary: return super().merged({"oog": [12.5, 57.5, 5.2, 5.9], "trek": ["blos"]}, true)

func lijf() -> void:
	d.bol(44, 118, 32, 41, C["b"], {"e": 2.4})
	d.hoeken([[31, 88], [57, 88], [59, 97], [29, 97]], Was.GEEL, {"op": true})
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 12, 88, 44 + s * 15, 79, Was.GEEL_D, 3)
	for q: Array in [[37, 92], [44, 94], [51, 92]]: d.stip(q[0], q[1], 1.2, 1.2, Was.STIPPEL)

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]: _oortje(s)
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 16, 52], [44 + s * 28, 56], [44 + s * 35, 66], [44 + s * 30, 67], [44 + s * 33, 74], [44 + s * 25, 74], [44 + s * 24, 80], [44 + s * 8, 78]], C["l"], {"glad": 1, "val": 3, "rond": 3.0})
	d.bol(44, 57, 28, 21, C["b"], {"e": 2.2, "val": 3})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 3, 50], [44 + s * 10, 45], [44 + s * 20, 46], [44 + s * 29, 55], [44 + s * 30, 70], [44 + s * 20, 80], [44, 80], [44, 62]], C["l"], {"op": true, "glad": 1})
		d.hoeken([[44 + s * 2, 56], [44 + s * 8, 50], [44 + s * 17, 50], [44 + s * 25, 56], [44 + s * 30, 66], [44 + s * 24, 68], [44 + s * 14, 67], [44 + s * 4, 65]], C["d"], {"op": true, "glad": 1})
	d.hoeken([[41, 38], [47, 38], [48, 56], [47.5, 66], [40.5, 66], [40, 56]], C["e"], {"op": true, "glad": 1})
	_ogen(m)
	_snuit(44, 71.5, 12.5, 8.5, C["l"])
	d.hoeken([[41, 58], [47, 58], [47.5, 66], [40.5, 66]], C["e"], {"op": true, "glad": 1})
	_neus(44, 66.0, 5.2, 3.8, Color("#4A3B3F"))
	_mond(m)
	_band()
	if gevoel == "schuim": _schuim()

## De band loopt over haar kop, tussen haar oren door, met de knoop bovenop.
func _band() -> void:
	d.hoeken([[21, 44], [28, 38], [44, 35.5], [60, 38], [67, 44], [65, 48], [58, 43.5], [44, 41.5], [30, 43.5], [23, 48]], Was.GEEL, {"glad": 1, "rand": 0.35, "val": 1})
	for q: Array in [[30, 40.5], [37, 38.6], [51, 38.6], [58, 40.5]]: d.stip(q[0], q[1], 1.2, 1.2, Was.STIPPEL)
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 1, 37], [44 + s * 7, 26], [44 + s * 14, 25], [44 + s * 11, 33], [44 + s * 4, 38]], Was.GEEL, {"glad": 1, "rand": 0.4, "rond": 3.0, "val": 1})
	d.bol(44, 36.5, 4.4, 4.0, Was.GEEL_D, {"rand": 0.4})

func _schuim() -> void:
	for s: float in [-1.0, 1.0]:
		for q: Array in [[26, 40, 7], [21, 32, 7.5], [30, 31, 7], [32, 42, 5], [25, 25, 5.5]]: d.bol(44 + s * q[0], q[1], q[2], q[2], Was.SCHUIM, {"rand": 0.3, "e": 2.0})

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if dicht or gevoel in ["lacht", "schrik"]: return
	d.lijn(x + s * rx, y - ry * 0.55, x + s * (rx + 3.4), y - ry * 0.55 - 2.6, Color("#2F2327"), 2)

func voor(_m: Dictionary) -> void: pass

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[53, 90], [66, 88], [70, 97], [55, 97]], C["d"], {"rand": 0.5, "rond": 3.0})
	d.bol(57, 86, 7.5, 6.0, C["t"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(55 + i * 4, 82, 55 + i * 4, 84, (C["t"] as Color).darkened(0.28))
