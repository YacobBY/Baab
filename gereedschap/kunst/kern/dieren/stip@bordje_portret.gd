# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/stip_portret.gd"
## Het portret van Stip met haar bordje: een touwtje om haar hals, en de bovenkant van het hout. Verder is het haar gewone portret.
const Bordje := preload("res://kern/dieren/stip@bordje.gd")
static func ankers() -> Dictionary:
	var uit := {}
	for g: String in WAAR: uit["stip@bordje/" + g] = {"stip": [floori(WAAR[g][0]), floori(WAAR[g][1])]}
	return uit

func lijf() -> void:
	super()
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 15, 82, 44 + s * 8, 90, Bordje.KOORD, 2)
	d.hoeken([[27, 88], [61, 88], [61, 99], [27, 99]], Bordje.HOUTJE[1], {"rand": 0.5, "rond": 1.5})
	d.hoeken([[29, 90], [59, 90], [59, 99], [29, 99]], Bordje.HOUTJE[0], {"rond": 1.5, "plat": 0.4})
