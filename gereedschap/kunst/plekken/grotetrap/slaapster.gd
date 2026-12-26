# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/kade/meeuw.gd"
## De meeuw van de kade, in slaap op een leuning: een ronde bol veren, met haar kop naar achteren in haar vleugel. Houdingen: slaaptA, slaaptB (ze ademt in). Voetpunt: tussen haar poten.

func vorm() -> void:
	C = {"l": WIT}
	var vol := 0.35 if doet == "slaaptB" else 0.0
	_lijf(0.12, 0.0, 0.0)
	_paar(func(s: float):
		_staf(Vector3(0.0, 1.6, s * 1.2), Vector3(0.2, 0.3, s * 1.2), 0.45, 0.45, POOT, "poot")
		_bol(Vector3(0.7, 0.2, s * 1.3), Vector3(1.2, 0.45, 0.9), POOT, "poot"))
	_bol(Vector3(-0.4, 4.2 + vol * 0.4, 0), Vector3(5.4, 3.3 + vol, 3.6 + vol), WIT, "kop", 1.8, Vector3(0, 0, 0.12))
	_blad(Vector3(-5.8, 3.8, 0), Vector3(-1, -0.12, 0), Vector3(0, 0, 1), Vector3(2.8, 1.5, 0.7), WIT, "kop", 1.0)
	_deel(Vector3(1.4, 7.4 + vol, 0), 0.0, -0.4, 0.1)             # haar kop rust op haar rug, met haar snavel in haar veren
	_bol(Vector3.ZERO, Vector3(2.9, 2.5, 2.6), WIT, "kop", 1.0)
	_staf(Vector3(2.2, -0.9, 0), Vector3(4.6, -2.4, 0), 0.9, 0.6, SNAVEL, "snavel")
	_kijkers(Vector3(1.5, 0.5, 1.8), "dicht")
	_terug()
	_paar(func(s: float):
		_bol(Vector3(-1.4, 4.9 + vol, s * 2.9), Vector3(4.6, 2.2, 1.1), GRIJS, "vleugel", 1.0, Vector3(0, s * 0.10, 0.12))
		_staf(Vector3(-4.4, 4.7 + vol, s * 2.2), Vector3(-8.0, 4.4, s * 1.0), 1.2, 0.5, PUNT, "vleugel", 0.6))
