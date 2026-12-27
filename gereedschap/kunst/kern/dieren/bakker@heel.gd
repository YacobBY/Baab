# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/bakker.gd"
## Dezelfde gans, helemaal, van vier kanten: voor de toonbank langs, in de bakkerij en op de kade. (0, 0) = de vloer, midden tussen haar poten.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "wijs", "wijs_praatA", "wijs_praatB", "wuifA", "wuifB", "slaaptA", "slaaptB", "gaapt", "dut", "loopA", "loopM", "loopB",
	"klaptA", "klaptB", "geeft", "geeft_praatA", "geeft_praatB", "pakje", "pakje_praatA", "pakje_praatB", "trots", "trots_praatA", "trots_praatB", "veegtA", "veegtB", "zetA", "zetB"]
func heel() -> bool: return true
func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary: return super().merged({"alleen_voor": ["gaapt", "dut", "schrikA", "schrikB", "geeft", "geeft_praatA", "geeft_praatB", "pakje", "pakje_praatA", "pakje_praatB", "veegtA", "veegtB", "zetA", "zetB", "klaptA", "klaptB", "trots", "trots_praatA", "trots_praatB"]}, true)
