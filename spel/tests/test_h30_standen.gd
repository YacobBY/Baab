# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 30: wie alleen doet waar Stip naar wijst komt er zonder omweg, en van elke stand waar het verhaal op het kind wacht is het einde te halen, waar het ook op tikt.

const STUKKEN := ["pijp", "bord", "straal", "bootjes", "lijst", "briefje", "welkom", "verf", "plank", "omhoog", "aan", "slapen", "haven", "nacht", "klaar"]

func test_wie_de_hints_volgt() -> void:
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(30)
		for t: String in STUKKEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])

func test_alle_standen() -> void:
	var naar := await _alle_standen(30)
	waar(naar.size() >= 6, "de fontein, de poort, de lijst, het briefje, de verf, de plank, en een einde: %s" % [naar.keys()])
