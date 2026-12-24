# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/tuinman.gd"
## De tuinman met zijn gieter: zo loopt en praat hij.
##   giet (A en B)    er komt water uit
##   giet_leeg        er komt niets uit
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "gietA", "gietB", "giet_leeg", "buigt"]

func _init() -> void:
	super()
	met = "gieter"

func houdingen() -> Array: return HEEFT
