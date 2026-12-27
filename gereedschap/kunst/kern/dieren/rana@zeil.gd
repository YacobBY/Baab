# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana@handdoeken.gd"
## Rana met het opgerolde zeil in haar armen (verhaal 6, hoofdstukje 1): "Hier, een zeil! Van mijn hut." Gebroken wit met een donkerblauwe baan, met een touw eromheen. Ze kijkt er net overheen.
const DOEK := Color("#FBF3E2")
const BAAN := Color("#38486F")
const TOUW := Color("#C99A5B")

func _kleed() -> void:
	super()
	_vorm = _vorm.filter(func(v: Dictionary) -> bool: return not str(v["g"]).begins_with("doek") and v["g"] != "punt")
	_vlek = _vlek.filter(func(v: Array) -> bool: return not str(v[3]).begins_with("doek") and v[3] != "punt")
	_T = Transform3D(Basis(Vector3.BACK, -0.06), _stapel(S) + Vector3(0.6, 2.4, 0))
	_staf(Vector3(0, 0, -7.6), Vector3(0, 0, 7.6), 3.7, 3.7, DOEK, "rol")
	for z: float in [-1.0, 1.0]: _kleur(Vector3(0, 0, z * 9.6), Vector3(9, 9, 1.7), BAAN, "rol")
	for z: float in [-3.6, 3.6]: _kleur(Vector3(0, 0, z), Vector3(9, 9, 0.55), TOUW, "rol")
	_kleur(Vector3(2.4, 1.4, 0), Vector3(3.4, 0.4, 30), DOEK.darkened(0.14), "rol")
	_doos(Vector3(3.0, -3.4, 5.0), Vector3(0.5, 2.6, 1.8), DOEK, "slip", 0.4)
	_T = Transform3D.IDENTITY
