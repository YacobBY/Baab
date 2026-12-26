# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana@handdoeken.gd"
## Rana met een papieren zak vol dadels in haar armen, op weg van de markt naar de leeuw (verhaal 3). Ze houdt hem vast zoals de handdoeken: op haar achterpoten, en ze kijkt er net overheen.
## De zak is die van de markt (`zak()` in plekken/markt/spul.gd): bruin papier, met een groen lint. Zet ze hem neer, dan is ze weer gewoon `rana`.
const PAPIER := Color("#EBC787")
const LINT := Color("#70AA74")
const DADEL := [Color("#985640"), Color("#784238"), Color("#BC744F")]

func _kleed() -> void:
	super()
	# de handdoeken weg, de zak ervoor in de plaats
	_vorm = _vorm.filter(func(v: Dictionary) -> bool: return not str(v["g"]).begins_with("doek") and v["g"] != "punt")
	_vlek = _vlek.filter(func(v: Array) -> bool: return not str(v[3]).begins_with("doek") and v[3] != "punt")
	_T = Transform3D(Basis(Vector3.BACK, -0.06), _stapel(S) + Vector3(0.6, -1.3, 0))
	_doos(Vector3(0, 3.7, 0), Vector3(3.5, 4.5, 4.3), PAPIER, "zak", 0.9)
	_kleur(Vector3(0, 3.0, 0), Vector3(9, 0.75, 9), LINT, "zak")
	for z: float in [-1.0, 1.0]: _bol(Vector3(3.6, 3.4, z * 1.5), Vector3(0.7, 1.0, 1.4), LINT, "strikje", 0.0, Vector3(z * 0.5, 0, 0))
	_kleur(Vector3(0, 7.9, 0), Vector3(9, 0.5, 9), PAPIER.darkened(0.16), "zak")      # de gevouwen rand
	for q: Array in [[0.6, 8.6, -2.2, 0], [1.2, 8.7, 0.4, 1], [0.4, 8.6, 2.6, 2], [-1.4, 9.0, -0.8, 2], [-1.0, 9.2, 1.8, 0], [0.4, 9.9, 0.6, 0]]:
		_bol(Vector3(q[0], q[1], q[2]), Vector3(1.1, 1.05, 1.7), DADEL[q[3]], "dadel%d" % int(q[2] * 10), 0.0, Vector3(0, q[2] * 0.4, 0.2))
	_T = Transform3D.IDENTITY
