# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/goudsmid.gd"
## De goudsmid met zijn brilletje vol zand: zo komt hij in zijn winkel, tot het kind het schoonveegt. Hij ziet niets, en voelt voor zich uit.
const ZONDER := ["watA", "watB", "gooitA", "gooitB", "knijpt", "knijpt_praatA", "knijpt_praatB", "geeft", "geeft_praatA", "geeft_praatB", "zit", "hap1", "hap2"]
func _init() -> void:
	super()
	zand = true
func gegevens() -> Dictionary:
	var g := super()
	for h: String in ZONDER: g["eigen"].erase(h)
	g["ook"] = {}
	return g
func houdingen() -> Array: return super().filter(func(h: String) -> bool: return not h in ZONDER)
