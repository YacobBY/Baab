# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/stip.gd"
## Stip met een snoepje in allebei haar wangen (verhaal 7, hoofdstukje 3): "Nu heb ik echt een ei!" Haar wangen zijn rond, en ze praat eroverheen. Daarna is ze weer gewoon `stip`.
##   kauwt (A en B)
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "kauwtA", "kauwtB"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"kauwtA": {"oog": 1, "oor": "perk"}, "kauwtB": {"oog": 1, "oor": "perk"}}
	g["ook"] = {"kauwt": "kauwtA"}
	g["alleen_voor"] = []
	return g

func houdingen() -> Array: return HEEFT

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t
	var k: float = {"kauwtA": 0.4, "praatA": 0.2}.get(p["naam"], 0.0)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.9, -2.1, kant * (4.7 + (k if kant > 0 else -k))), Vector3(2.8, 2.7, 2.7), C["l"], "kop", 0.8)
	_wijs("blos_ver", Vector3(3.4, -1.7, -6.4))
	_wijs("blos", Vector3(3.4, -1.7, 6.4))
