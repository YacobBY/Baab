# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/baba.gd"
## Wat Baba in verhaal 3 nog meer kan, in een derde vel: zo blijven zijn eerste twee zoals ze zijn. Het spel vindt het vanzelf bij `baba`.
##   dut        (A en B) hij zit, met zijn ogen dicht, en ademt. Zo praat hij ook: dut_praatA en dut_praatB
##   dut_oog    er gaat een oog open; met dut_oog_praatA en dut_oog_praatB
const HEEFT := ["dutA", "dutB", "dut_praatA", "dut_praatB", "dut_oog", "dut_oog_praatA", "dut_oog_praatB"]

func gegevens() -> Dictionary:
	var g := super()
	var zit := {"doet": "zit", "oog": 3, "oor": "vooruit"}
	var oog := zit.merged({"oog": 5, "oor": "perk"}, true)
	g["eigen"] = {"dutA": zit, "dutB": zit.merged({"adem": 1}), "dut_praatA": zit.merged({"mond": 3}), "dut_praatB": zit.merged({"mond": 1}),
		"dut_oog": oog, "dut_oog_praatA": oog.merged({"mond": 3}), "dut_oog_praatB": oog.merged({"mond": 1})}
	g["ook"] = {"baba/dut": "dutA"}
	for h: String in HEEFT: g["ook"]["baba/" + h] = h
	g["los"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _stand() -> Dictionary:
	var s := super()
	if p["naam"] == "dutB":                                     # hij ademt in
		s["borst"] += Vector3(0, 0.5, 0)
		s["kop"] += Vector3(0, 0.7, 0)
	if str(p["naam"]).begins_with("dut_oog"):                   # zijn kop een beetje scheef, naar wie hij hoort
		s["scheef"] = 0.10
		s["draai"] = 0.10 if p["achter"] else 0.34
	return s
