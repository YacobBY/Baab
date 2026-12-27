# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/kade/meeuw.gd"
## De meeuw van de kade, slapend: ze staat op de paal, met haar kop in een broodje (verhaal 5, hoofdstukje 5). Voetpunt: tussen haar poten.
##   slaaptA slaaptB   ze ademt;  wakker  haar kop komt eruit, met een kruimel op haar snavel, en ze kijkt slaperig
const KORST := Color("#DE9A4E")
const KORST_L := Color("#F2C27C")
const KRUIM := Color("#FBE9C6")

func vorm() -> void:
	C = {"l": WIT}
	var ad := 0.35 if doet == "slaaptB" else 0.0
	_lijf(0.18)
	_paar(func(s: float):
		_staf(Vector3(0.0, 3.0, s * 1.3), Vector3(0.2, 0.5, s * 1.3), 0.45, 0.45, POOT, "poot")
		_bol(Vector3(0.8, 0.3, s * 1.4), Vector3(1.3, 0.45, 0.9), POOT, "poot"))
	_bol(Vector3(-0.8, 5.3 + ad * 0.5, 0), Vector3(5.2, 3.1 + ad, 3.3 + ad), WIT, "kop", 1.6, Vector3(0, 0, 0.12))
	_blad(Vector3(-6.0, 4.5, 0), Vector3(-1, -0.12, 0), Vector3(0, 0, 1), Vector3(2.8, 1.5, 0.7), WIT, "kop", 1.0)
	_paar(func(s: float):
		_bol(Vector3(-1.6, 6.0 + ad, s * 2.8), Vector3(4.6, 2.1, 1.0), GRIJS, "vleugel", 1.0, Vector3(0, s * 0.10, 0.12))
		_staf(Vector3(-4.6, 5.8 + ad, s * 2.0), Vector3(-8.6, 5.6 + ad, s * 1.0), 1.2, 0.5, PUNT, "vleugel", 0.6))
	if doet == "wakker":
		_staf(Vector3(2.0, 6.0, 0), Vector3(3.2, 9.0, 0), 2.3, 1.9, WIT, "kop", 1.4)
		_deel(Vector3(3.4, 10.0, 0), 0.02, 0.10)
		_bol(Vector3.ZERO, Vector3(2.9, 2.6, 2.6), WIT, "kop", 1.0)
		_staf(Vector3(2.3, -0.3, 0), Vector3(6.2, -0.7, 0), 1.0, 0.7, SNAVEL, "snavel")
		_bol(Vector3(5.6, 0.7, 0.2), Vector3.ONE * 0.9, KRUIM, "kruimel")
		_kijkers(Vector3(1.5, 0.9, 1.8), "dicht")
		_terug()
		_broodje(Vector3(4.6, 2.2, -2.6))
		return
	_staf(Vector3(2.0, 6.0 + ad * 0.5, 0), Vector3(4.4, 11.0 + ad * 0.3, 0), 2.3, 1.9, WIT, "kop", 1.6)
	_broodje(Vector3(6.2, 12.2 + ad * 0.3, 0))

## Een rond broodje, met een hap eruit waar haar kop in zit.
func _broodje(m: Vector3) -> void:
	_bol(m, Vector3(2.5, 2.4, 2.9), KORST, "brood")
	_bol(m + Vector3(-1.4, 0.0, 0), Vector3(1.4, 2.1, 2.6), KRUIM, "brood")
	for s: float in [-1.0, 1.0]: _kleur(m + Vector3(0.6, 1.6, s * 1.0), Vector3(1.5, 1.2, 0.45), KORST_L, "brood")
