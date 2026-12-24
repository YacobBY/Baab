# SPDX-License-Identifier: GPL-3.0-or-later
class_name Hup
extends RefCounted
## Een sprong van wie hupt in plaats van loopt (Stip): vier beeldjes en een boog. `g` loopt van 0 tot 1: van de ene landing tot de volgende.
##   if Hup.kan("stip"): naam = Hup.beeld(g); op = Hup.boog(g) * 9.0
## De beeldjes komen uit gereedschap/kunst/kern/dieren/stip.gd: ze landt (hupD), zet af (hupA), zweeft (hupB), en haar poten komen naar voren (hupC).
## Af en toe wipt ze op de plaats: door haar knieen (wipA), op haar tenen (wipB), en weer terug.

const BEELD := [[0.09, "hupD"], [0.24, "hupA"], [0.55, "hupB"], [0.87, "hupC"], [2.0, "hupD"]]      ## [tot waar, beeldje]
const LOS := [0.15, 0.89]              ## daartussen is ze van de vloer: afzetten en landen doet ze erop
const WIP := [["wipA", 110, 0.0], ["wipB", 230, 5.0], ["wipA", 100, 0.0]]      ## [beeldje, ms, zo hoog]

static func kan(plaat: String) -> bool: return Platen.heeft("dieren", plaat + "/hupA/0")

static func beeld(g: float) -> String:
	for q: Array in BEELD: if g < q[0]: return q[1]
	return "hupD"

## 0 op de vloer, 1 op zijn hoogst.
static func boog(g: float) -> float: return sin(clampf((g - LOS[0]) / (LOS[1] - LOS[0]), 0.0, 1.0) * PI)

## Hetzelfde voor een wipje van zoveel ms: [beeldje, hoe hoog].
static func wip(ms: float) -> Array:
	for q: Array in WIP:
		if ms < q[1]: return [q[0], sin(ms / q[1] * PI) * q[2]]
		ms -= q[1]
	return ["rust", 0.0]
