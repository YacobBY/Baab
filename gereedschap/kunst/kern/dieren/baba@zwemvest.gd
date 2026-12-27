# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba@dicht.gd"
## Baba in de boot, met zijn ogen dicht en een oranje zwemvest om, zoals dat van jou (konijn@zwemvest). In de boot: houding zit, en dan zitpraat, zitkijk (een oog open) en zitblij.
const Vest := preload("res://kern/dieren/konijn@zwemvest.gd")
func _met_vest() -> bool: return true

func _schort() -> void:
	super()
	var b: Vector3 = S["borst"]
	_T = Transform3D(Basis.IDENTITY, b)
	_bol(Vector3(0.2, -1.0, 0), Vector3(5.0, 3.9, 5.0), Vest.VEST, "vest", 0.4)
	_kleur(Vector3(0, -1.0, 0), Vector3(20, 0.6, 20), Vest.BAAN, "vest")
	for y: float in [-3.0, 1.0]: _kleur(Vector3(0, y, 0), Vector3(20, 0.4, 20), Vest.VEST_D, "vest")
	_bol(Vector3(5.0, -1.0, 0), Vector3(0.8, 1.0, 1.1), Color("#4C86C8"), "gesp")
	_T = Transform3D.IDENTITY
