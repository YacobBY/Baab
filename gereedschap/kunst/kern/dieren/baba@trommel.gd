# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba draagt de trommel (verhaal 7, hoofdstukje 3), voor zijn buik: rood, met een wit vel, en de stok steekt eruit. Is hij neergezet, dan is het weer gewoon `baba`, en de trommel een ding (dieren/trommel).
const T := preload("res://kern/dieren/trommel.gd")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "loopA", "loopM", "loopB"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {}
	g["ook"] = {}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var s := super()
	var b: Vector3 = s["borst"]
	s["arm"] = [[b + Vector3(2.0, -3.4, -6.2), b + Vector3(6.0, -5.0, -6.0)], [b + Vector3(2.0, -3.6, 6.2), b + Vector3(6.4, -5.4, 6.0)]]
	s["knik"] -= 0.06
	return s

func _vast() -> void:
	_T = Transform3D(Basis(Vector3.BACK, 0.10), (_hand(2) + _hand(3)) * 0.5 + Vector3(1.0, 0.4, 0))
	_bus(Vector3.ZERO, 3.6, 4.8, 5.2, T.ROOD, "ton", 0.4)
	for i in 8:
		var a := TAU * i / 8.0
		var m := a + TAU / 16.0
		_staf(Vector3(cos(a) * 5.4, 2.8, sin(a) * 5.4), Vector3(cos(m) * 5.0, -2.8, sin(m) * 5.0), 0.34, 0.34, T.VEL, "koord")
		_staf(Vector3(cos(m) * 5.0, -2.8, sin(m) * 5.0), Vector3(cos(a + TAU / 8.0) * 5.4, 2.8, sin(a + TAU / 8.0) * 5.4), 0.34, 0.34, T.VEL, "koord")
	_bus(Vector3(0, 3.4, 0), 0.7, 5.7, 5.7, T.GEEL, "band", 0.4)
	_bus(Vector3(0, -3.4, 0), 0.7, 5.2, 5.2, T.GEEL, "bandonder", 0.4)
	_bus(Vector3(0, 4.0, 0), 0.4, 5.0, 5.0, T.VEL, "vel", 0.3)
	_staf(Vector3(-1.0, 3.0, -4.6), Vector3(-1.4, 13.0, -6.8), 0.7, 0.7, T.HOUT_L, "stok")
	_bol(Vector3(-1.4, 13.8, -7.0), Vector3(1.7, 1.7, 1.7), T.VEL, "knop")
	_T = Transform3D.IDENTITY
