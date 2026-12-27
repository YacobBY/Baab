# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/stip_portret.gd"
## Het portret van Stip met een snoepje in allebei haar wangen, hoort bij stip@snoep.gd.
static func ankers() -> Dictionary:
	var uit := {}
	for g: String in WAAR: uit["stip@snoep/" + g] = {"stip": [floori(WAAR[g][0]), floori(WAAR[g][1])]}
	return uit

func _bouw(stukken: Array, zak: float) -> void:
	open_ *= 0.55
	super(stukken, zak)

func _snorharen(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 20.0, 71.0, 10.4, 9.4, C["l"], {"e": 2.1, "rand": 0.25})
		d.stip(44 + s * 22.0, 69.0, 4.4, 2.6, C["blos"])
	super(m)
