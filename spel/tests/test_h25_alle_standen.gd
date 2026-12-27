# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 25: wie alleen doet waar Stip naar wijst komt er zonder omweg, met elk soort oor; en vanaf elke stand waar het verhaal op het kind wacht is het einde te halen, waar het ook op tikt.

const STUKKEN := ["thee", "blad", "nabil", "goud", "naam_lezen", "stad_van_goud", "lamp", "lucht", "lucht_chaa", "lucht_djiem", "lucht_dhaal", "lucht_faa", "pakje", "verf", "cadeau", "cadeau_lezen", "wie", "donker", "ramen", "slapen", "nacht", "klaar"]

func test_wie_de_hints_volgt() -> void:
	for q: String in ["goed", "stem", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(25)
		for t: String in STUKKEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])

func test_vanaf_elke_stand_naar_het_eind() -> void:
	var naar := await _alle_standen(25)
	waar(naar.size() >= 8, "het blad, het grote bord, de toren, de verf, voor wie, het raam, de zakken, en een einde: %s" % [naar.keys()])
