# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/wasbeer.gd"
## De wasbeer helemaal, voor haar toonbank langs: ze loopt, en ze duwt een kruk of de ijskar (duwt, A en B) naar de kant die ze op kijkt. (0, 0) = midden tussen haar voeten.
const HIER := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "wijs_praatA", "wijs_praatB", "schuim", "schuim_knipper", "schuim_praatA", "schuim_praatB", "wuifA", "wuifB", "klaptA", "klaptB", "loopA", "loopM", "loopB", "duwtA", "duwtB"]

func heel() -> bool: return true
func houdingen() -> Array: return HIER
func gegevens() -> Dictionary: return super().merged({"alleen_voor": []}, true)
