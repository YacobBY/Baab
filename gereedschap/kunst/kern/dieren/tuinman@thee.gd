# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/tuinman.gd"
## De tuinman met twee glazen thee: zo doet hij de tuindeur open, en zo loopt en praat hij. Bij `wijs` houdt hij je er een voor: het tweede glas is voor jou.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "loopA", "loopM", "loopB", "blijA", "blijB", "wijs", "schrikA", "schrikB"]

func _init() -> void:
	super()
	met = "thee"

func houdingen() -> Array: return HEEFT
