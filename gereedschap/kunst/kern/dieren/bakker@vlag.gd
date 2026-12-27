# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/bakker.gd"
## Chaira met het vlaggetje uit het eerste brood in haar muts: zo weet iedereen hoe ze heet (vanaf hoofdstukje 4, stap 6). Verder is ze bakker.gd.
const ZONDER := ["gooitA", "gooitB", "vangt", "zwartbrood", "zwartbrood_praatA", "zwartbrood_praatB"]      ## daar is het dan te laat voor
func houdingen() -> Array: return super().filter(func(h: String) -> bool: return not h in ZONDER)
func _init() -> void:
	super()
	vlaggetje = true
