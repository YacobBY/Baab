# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil@pakje.gd"
## Nabil met het bankje van de zusjes op zijn rug, vastgebonden met een touw, en het pakje aan zijn slurf. Het is hetzelfde bankje als op de kade: hout, met een blauwe plank in de rug
## en een gele erboven. Zet hij het neer, dan is hij nabil@pakje.
const LAT := [Color("#E2C094"), PAPIER, Color("#9A7450")]          ## evenveel tinten als er op een vel passen: de middelste lat is zo bruin als het pakje
const PLANK := {"geel": Color("#F2C04F"), "blauw": Color("#5C8FCB")}

func _benen(lijf: Transform3D, til: float) -> void:
	_bankje(lijf)
	super(lijf, til)

func _bankje(lijf: Transform3D) -> void:
	_T = lijf * _stelsel(Vector3(4.6, 26.2, 7.5), 0.03, 0.0, {"loopA": 0.03, "loopB": -0.03}.get(p["naam"], 0.0))
	for x: float in [-10.4, 10.4]:                                          # twee zijkanten: poten langs zijn flanken, en een stijl voor de rug
		for z: float in [-5.4, 5.4]: _staf(Vector3(x, -5.4, z), Vector3(x, 0.2, z), 1.0, 1.0, LAT[2], "poten%d%d" % [int(x), int(z)])
		_staf(Vector3(x, 0.2, -5.4), Vector3(x, 10.0, -6.2), 1.0, 1.0, LAT[2], "poten%d-5" % int(x))
	for i in 3: _staf(Vector3(-13.0, 1.0, -3.6 + i * 3.6), Vector3(13.0, 1.0, -3.6 + i * 3.6), 1.55, 1.55, LAT[1 if i % 2 else 0], "zitting", 0.2)
	for q: Array in [[4.6, "blauw"], [9.0, "geel"]]:
		for y: float in [-0.7, 0.7]: _staf(Vector3(-13.0, q[0] + y, -5.0), Vector3(13.0, q[0] + y, -5.0), 1.15, 1.15, PLANK[q[1]], "rug_" + str(q[1]), 0.4)
	_T = lijf
	_kleur(Vector3(8.0, 17.0, 7.5), Vector3(0.7, 12, 12), TOUW, "lijf")      # het touw om zijn buik
	_T = Transform3D.IDENTITY
