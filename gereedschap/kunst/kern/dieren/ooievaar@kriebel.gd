# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ooievaar.gd"
## De ooievaar met een kriebel in haar keel (verhaal 6, hoofdstukje 2), tot de honing helpt: haar schouders hoog, haar hals ingetrokken, en als ze iets wil zeggen komt er alleen "q!" uit.
## Daarna is ze weer gewoon `ooievaar`, en zegt ze hoe ze heet.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "kriebelA", "kriebelB", "blijA", "blijB", "sip", "schrikA", "schrikB", "honing", "slikA", "slikB", "loopA", "loopM", "loopB"]
const KROP := {"kop": [2.2, 11.6, 0.0], "bocht": 1.7, "til": 0.9, "knik": 0.16}

func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var q := super({"praatA": "kriebelB", "praatB": "kriebelA"}.get(naam, naam))
	q["naam"] = {"praatA": "kriebelB", "praatB": "kriebelA"}.get(naam, naam)
	return q

func _stand_van(naam: String) -> Dictionary:
	return stand(naam).merged(KROP if naam in ["rust", "knipper", "loopA", "loopM", "loopB"] else {"til": 0.9} if naam == "kijk" else {}, true)
