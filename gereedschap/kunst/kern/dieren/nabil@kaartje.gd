# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/nabil.gd"
## Nabil met een kaartje op zijn pet, vastgezet met een gouden speld: zo loopt hij de leeszaal van verhaal 3 uit. Op het kaartje staat zijn naam, maar zo klein kun je die niet lezen:
## in het beeld is het leeg. Het grote kaartje houdt de leeuw omhoog.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "juichA", "juichB", "wijs", "wuifA", "wuifB"]
const KAART := Color("#FFF6E2")
const SPELD := Color("#F2C04A")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {}
	g["ook"] = {}
	g["los"] = {}
	g.erase("alleen_voor")
	return g

func houdingen() -> Array: return HEEFT

func _hoed() -> void:
	super()
	_doos(Vector3(6.9, 3.2, 0), Vector3(0.42, 2.5, 4.3), KAART, "kaartje", 0.4, Vector3(0, 0, 0.34))      # rechtop tegen zijn pet
	_kleur(Vector3(6.9, 1.0, 0), Vector3(2, 0.5, 9), KAART.darkened(0.16), "kaartje")
	_bol(Vector3(6.9, 5.4, 0), Vector3(0.75, 0.75, 0.8), SPELD, "kaartspeld")
