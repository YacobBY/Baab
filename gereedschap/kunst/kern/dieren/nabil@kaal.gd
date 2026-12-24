# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil.gd"
## Nabil zonder zijn pet (hoofdstukje 2, tot hij hem terug heeft): een paar haartjes op zijn hoofd. Op de kruk zit hij pas als hij zijn pet weer op heeft.

func gegevens() -> Dictionary:
	var g := super()
	for h: String in g["eigen"].keys(): if h.begins_with("kruk"): g["eigen"].erase(h)
	g["ook"] = {}
	return g

func _hoed() -> void:
	_T = _T * _stelsel(Vector3(21.8, 28.0, 7.5))
	for q: Vector3 in [Vector3(-1.7, 2.9, 1.7), Vector3(1.8, 2.6, -1.8), Vector3(1.5, 3.2, 1.5), Vector3(-1.5, 3.2, -1.5), Vector3(0, 4.2, 0)]: _staf(Vector3(0, -0.8, 0), q, 0.7, 0.45, C["d"].darkened(0.2), "haar")
