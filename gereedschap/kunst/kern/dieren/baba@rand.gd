# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba@haak.gd"
## Baba, droog, zittend op een rand of een krukje, zoals hij in verhaal 6 op de fontein zit: dan kan hij praten, kijken, zwaaien en blij zijn zonder op te staan (dier.doe("wuif") zoekt zitwuifA als hij zit).
## Het is een eigen plaat, en geen vel erbij voor `baba`: anders verandert ook hoe hij in de eerdere verhalen zit te praten.
const ZITTEND := ["rust", "knipper", "kijk", "praatA", "praatB", "zit", "zitknipperA", "zitknipperB", "zitkijkA", "zitkijkB", "zitpraatA", "zitpraatB", "zitwuifA", "zitwuifB", "zitblijA", "zitblijB"]

func gegevens() -> Dictionary:
	var g := super()
	for h: String in ["zitkijkA", "zitkijkB"]: g["eigen"][h] = Gasten.pose_van("zit").merged({"oor": "perk"}, true)
	g["ook"] = {"zit_praatA": "zitpraatA", "zit_praatB": "zitpraatB", "zit_knipper": "zitknipperA"}
	return g

func houdingen() -> Array: return ZITTEND

func _stand() -> Dictionary:
	var s := super()
	if str(p["naam"]).begins_with("zitkijk"):
		s["draai"] = 0.30 if p["achter"] else 0.52
		s["scheef"] = 0.13 if str(p["naam"]).ends_with("A") else 0.09
	return s

func _met_lap() -> bool: return false
