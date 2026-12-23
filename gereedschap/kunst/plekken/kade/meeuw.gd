# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## De meeuw op de meerpaal, in dezelfde gladde vormen als de andere kleine beesten. Voetpunt: tussen haar poten.
## Houdingen: rust  knipper  kijk  roept  vliegA (vleugels hoog)  vliegB (laag)  glijdt (ze zoekt houvast en vindt het niet)
const WIT := Color("#FFFDF8")
const GRIJS := Color("#A9B2C8")
const PUNT := Color("#5A566E")
const SNAVEL := Color("#F9B94C")
const POOT := Color("#F0915A")

func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}

func _paar(f: Callable) -> void:
	for s: float in [-1.0, 1.0]: f.call(s)

func vorm() -> void:
	C = {"l": WIT}
	var vliegt := doet.begins_with("vlieg")
	var glijdt := doet == "glijdt"
	var roept := doet == "roept"
	_lijf(0.18, 1.6 if vliegt else 0.0, -0.75 if glijdt else 0.0)
	# poten
	_paar(func(s: float):
		if vliegt: _staf(Vector3(-1.4, 3.6, s * 1.1), Vector3(-4.6, 2.6, s * 1.1), 0.42, 0.42, POOT, "poot")
		elif glijdt:
			_staf(Vector3(0.8, 3.4, s * 1.4), Vector3(4.2, 1.6, s * 2.2), 0.45, 0.45, POOT, "poot")
			_bol(Vector3(4.9, 1.9, s * 2.3), Vector3(1.0, 0.8, 1.0), POOT, "poot")
		else:
			_staf(Vector3(0.0, 3.0, s * 1.3), Vector3(0.2, 0.5, s * 1.3), 0.45, 0.45, POOT, "poot")
			_bol(Vector3(0.8, 0.3, s * 1.4), Vector3(1.3, 0.45, 0.9), POOT, "poot"))
	# lijf en staart
	_bol(Vector3(-0.8, 5.3, 0), Vector3(5.2, 2.9, 3.0), WIT, "kop", 1.6, Vector3(0, 0, 0.18))
	_blad(Vector3(-6.0, 4.5, 0), Vector3(-1, -0.12, 0), Vector3(0, 0, 1), Vector3(2.8, 1.5, 0.7), WIT, "kop", 1.0)
	# hals en kop: van opzij gezien, dan zie je de snavel goed
	var nek := 1.2 if roept else (0.7 if doet == "kijk" else 0.0)
	_staf(Vector3(2.0, 6.0, 0), Vector3(3.2, 9.8 + nek, 0), 2.3, 1.9, WIT, "kop", 1.4)
	_deel(Vector3(3.4, 10.8 + nek, 0), {"roept": -0.62, "glijdt": -0.1}.get(doet, 0.02), {"kijk": 0.75, "roept": -0.12, "glijdt": 0.2}.get(doet, -0.22), {"kijk": 0.12}.get(doet, 0.0))
	_bol(Vector3.ZERO, Vector3(2.9, 2.6, 2.6), WIT, "kop", 1.0)
	if roept or glijdt:
		_staf(Vector3(2.2, 0.4, 0), Vector3(6.4, 1.2, 0), 1.0, 0.5, SNAVEL, "snavel")
		_staf(Vector3(2.0, -0.9, 0), Vector3(4.9, -3.0, 0), 0.85, 0.45, SNAVEL, "snavel")
		_bol(Vector3(2.7, -0.5, 0), Vector3(1.7, 1.2, 1.0), Color("#A84A55"), "keel")
	else:
		_staf(Vector3(2.3, -0.3, 0), Vector3(6.2, -0.7, 0), 1.0, 0.7, SNAVEL, "snavel")
		_kleur(Vector3(6.5, -1.0, 0), Vector3(1.2, 1.4, 1.4), Color("#EE8A54"), "snavel")
	_kijkers(Vector3(1.5, 0.9, 1.8), "dicht" if doet == "knipper" else ("blij" if roept else "open"))
	_terug()
	# vleugels
	_paar(func(s: float):
		if vliegt or glijdt:
			var hoog := doet == "vliegA" or glijdt
			var uit := Vector3(-0.35, 0.95 if hoog else -0.32, s * (0.75 if hoog else 1.0)).normalized()
			var m := Vector3(-0.4, 6.8, s * 2.2) + uit * 4.6
			_blad(m, uit, Vector3(1, 0.1, 0), Vector3(5.4, 2.4, 0.7), GRIJS, "vleugel")
			_kleur(Vector3(-0.4, 6.8, s * 2.2) + uit * 9.6, Vector3(2.8, 2.8, 2.8), PUNT, "vleugel")
			_kleur(m + Vector3(-2.4, 0, 0), Vector3(1.1, 5.0, 5.0), WIT, "vleugel")
		else:
			var op := 0.7 if roept else 0.0
			_bol(Vector3(-1.6, 6.0 + op, s * 2.6), Vector3(4.6, 2.1, 1.0), GRIJS, "vleugel", 1.0, Vector3(0, s * 0.10, 0.12))
			_staf(Vector3(-4.6, 5.8 + op, s * 2.0), Vector3(-8.6, 5.6 + op * 1.6, s * 1.0), 1.2, 0.5, PUNT, "vleugel", 0.6))
