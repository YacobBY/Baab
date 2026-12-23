# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/olifant.gd"
## De olifant die op het plein staat te wachten: zonder hoed en strik, stil, met zijn slurf omhoog naar het bord.  Nabil.new().beeld() -> Plaat, van achteren gezien.
func _init() -> void: groot = 1.06
func houding(_naam: String) -> Dictionary: return super("rust").merged({"slurf": "op", "hy": 1}, true)
func _hoed() -> void: pass
func beeld() -> Art.Plaat:
	geg = gegevens()
	C = geg["kleuren"]
	return plaat("rust", 2)
