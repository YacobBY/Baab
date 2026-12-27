# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Baba met twee kussens in zijn armen (verhaal 4, hoofdstukje 5): hij neemt ze mee naar het dak. Zijn ogen zijn gewoon open. Zo praat, kijkt en loopt hij. De kussens hebben de kleuren van de matrasjes op het dak.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "sip"]
const SLOOP := [Color("#FBF3E2"), Color("#F3A9BA")]
const BIES := [Color("#8FB8E4"), Color("#FFF6E8")]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {}
	for n: String in HEEFT: g["eigen"][n] = Gasten.pose_van(n).merged({"doet": "theepot"}, true)
	g["ook"] = {}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _vast() -> void:
	var m := (_hand(2) + _hand(3)) * 0.5 + Vector3(1.2, 0.4, 0)
	_T = Transform3D(Basis.IDENTITY, m)
	for i in 2:
		var q := Vector3(0.2 - i * 0.5, 1.2 + i * 3.4, 0.5 - i * 0.9)
		var g := "kussen%d" % i
		_bol(q, Vector3(4.2 - i * 0.7, 2.2, 6.8 - i * 1.5), SLOOP[i], g, 0.4)
		for z: float in [-1.0, 1.0]: _bol(q + Vector3(1.6, 0, z * (6.0 - i * 1.4)), Vector3(1.4, 1.1, 1.4), SLOOP[i], g, 0.8)      # de punten
		_kleur(q, Vector3(9, 0.4, 9), BIES[i], g)
	_T = Transform3D.IDENTITY
