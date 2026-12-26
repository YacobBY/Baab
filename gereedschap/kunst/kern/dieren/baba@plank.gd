# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba met een lange plank onder zijn arm (verhaal 3, bij de grote trap): hij heeft nog iets te timmeren, en dat is een geheim. De plank wijst naar voren; met zijn andere poot wijst en zwaait hij gewoon.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "wijs", "wuifA", "wuifB", "sip", "schrikA", "schrikB"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {}
	g["ook"] = {}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var s := super()
	if s["soort"] != "op": return s
	var b: Vector3 = s["borst"]
	s["arm"][1] = [b + Vector3(-0.6, -2.6, 6.2), b + Vector3(3.4, -5.4, 6.6)]      # deze poot houdt de plank tegen zijn zij
	return s

func _vast() -> void:
	if S["soort"] != "op": return
	var m := _hand(3) + Vector3(-1.2, 1.0, -0.6)
	var kantel := {"loopA": 0.05, "loopB": -0.05, "schrikA": 0.16}.get(p["naam"], 0.0) as float
	_T = Transform3D(Basis(Vector3.BACK, 0.10 + kantel), m)
	for y: float in [-1.5, 0.0, 1.5]: _staf(Vector3(-13.0, y, 0), Vector3(15.0, y, 0), 0.95, 0.95, HOUT[0], "plank", 0.5)
	for q: Array in [[-9.0, 0.7, 3.0], [2.5, -0.9, 4.0], [10.0, 0.6, 2.4]]: _kleur(Vector3(q[0], q[1], 0.6), Vector3(q[2], 0.32, 1.6), HOUT[1], "plank")      # nerven
	for x: float in [-13.4, 15.4]: _kleur(Vector3(x, 0, 0), Vector3(0.7, 3.0, 2.0), Color("#F1CF9C"), "plank")      # de zaagkant is lichter
	_T = Transform3D.IDENTITY
	_bol(_hand(3) + Vector3(0.2, -0.6, 0.9), Vector3(1.9, 1.5, 1.6), C["l"], "poot3", 0.4)      # zijn poot eromheen
