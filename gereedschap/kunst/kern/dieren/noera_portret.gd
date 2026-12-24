# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana_portret.gd"
## Portret van Noera, hoort bij noera.gd: zilvergrijs, met rustige ogen, een witte bles en een gele strik.

func _init() -> void: strik = Color("#F7C443")

func maten() -> Dictionary: return super().merged({"trek": ["blos", "wimper"]}, true)

## Dezelfde strepen als haar zusje, met een witte bles ertussen.
func _tekening() -> void:
	super()
	d.hoeken([[42.4, 48], [45.6, 48], [47.5, 64], [40.5, 64]], C["l"], {"op": true, "glad": 1, "plat": 0.3})
