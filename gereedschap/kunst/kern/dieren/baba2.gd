# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Wat Baba in verhaal 2 nog meer kan, in een tweede vel: zo blijft zijn eerste vel (en het eerste bezoek) zoals het is. Het spel vindt het vanzelf bij `baba`.
##   springt      van het bankje af: zijn armen wijd, zijn staart achter hem omhoog
const HEEFT := ["springt"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"springt": {"oog": 4, "oor": "perk", "mond": 3, "hop": 3}}
	g["ook"] = {"baba/springt": "springt"}
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var s := super()
	var k := -1.0 if p["achter"] else 1.0
	s["voet"] = [Vector3(4.6, 1.6, -3.4), Vector3(-2.4, 0.2, 3.4)]
	s["arm"] = [[Vector3(1.6, 16.8, -7.4), Vector3(3.8, 21.4, -10.6)], [Vector3(1.4, 16.4, 7.4), Vector3(3.0, 20.8, 10.6)]]
	s["borst"] += Vector3(0.7, 0.2, 0)
	s["kop"] += Vector3(1.2, 0.2, 0)
	s["knik"] = -0.08
	s["staart"] = [Vector3(-4.2, 6.2, 0), Vector3(-8.0, 9.4, k * 1.4), Vector3(-10.4, 14.4, k * 3.2), Vector3(-12.6, 19.0, k * 4.6), Vector3(-15.8, 21.6, k * 5.4)]
	return s
