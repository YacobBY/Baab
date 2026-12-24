# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana_portret.gd"
## Portret van Yara, hoort bij yara.gd: crème, een rossig oor met een vlek over haar oog, een grijs oor onder haar blauwe strik, een kuifje, sproetjes en een voortandje.
const Yara := preload("res://kern/dieren/yara.gd")

func _init() -> void: strik = Color("#4F93DC")

func maten() -> Dictionary: return super().merged({"trek": ["blos", "sproet", "tand"], "mond": [70.0, 6.0]}, true)

func _tekening() -> void:
	_vlek([[50, 36], [74, 36], [74, 62], [64, 69], [55, 68], [49, 60], [48, 50]], Yara.ORANJE)
	_vlek([[14, 36], [36, 36], [34, 46], [26, 52], [14, 54]], Yara.GRIJS)
	_kuif(45, 39, C["b"])

## Een vlek op haar vacht: wat al een andere kleur heeft (het roze van haar oor) blijft zo.
func _vlek(hoeken: Array, kleur: Color) -> void:
	var was := d.kl.duplicate()
	d.hoeken(hoeken, kleur, {"op": true, "glad": 2, "plat": 0.0})
	for i in d.kl.size(): if d.kl[i] != was[i] and was[i] != Art.rgb(C["b"]): d.kl[i] = was[i]

func _puntoren(x: float, y: float, half_: float, hoog: float, _k: Color, hart: Color, _t: Color) -> void:
	super(x, y, half_, hoog, C["b"], hart, C["b"])
	for s: float in [-1.0, 1.0]:                       # het ene oor rossig, het andere grijs; het roze hart blijft roze
		var kl: Color = Yara.ORANJE if s > 0.0 else Yara.GRIJS
		for iy in Doek.H: for ix in range(44, Doek.B) if s > 0.0 else range(0, 44): if d.kl[iy * Doek.B + ix] == Art.rgb(C["b"]) and iy < 62: d.kl[iy * Doek.B + ix] = Art.rgb(kl)
