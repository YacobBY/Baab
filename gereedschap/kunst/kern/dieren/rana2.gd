# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rana.gd"
## Wat Rana in verhaal 2 nog meer kan, in een tweede vel: zo blijft haar eerste vel (en het eerste bezoek) zoals het is. Het spel vindt het vanzelf bij `rana`.
##   schud      (A en B) ze schudt het water uit haar vacht (rana.gd)
const HEEFT := ["schudA", "schudB"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"schudA": SCHUDT, "schudB": SCHUDT}
	g["ook"] = {"rana/schudA": "schudA", "rana/schudB": "schudB"}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT
