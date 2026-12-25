# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 10: wie alleen doet waar Stip naar wijst komt er zonder omweg, en van elke stand waar het verhaal op het kind wacht is het einde te halen, waar het ook op tikt.

const STUKKEN := ["wens", "lantaarn", "vuurtje", "lucht", "gapen", "vuur_uit", "luiken", "rie", "baba", "welterusten", "verf", "bord", "meisjes", "briefje", "daar", "nacht", "klaar"]

func test_wie_de_hints_volgt() -> void:
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(10)
		for t: String in STUKKEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])

func test_alle_standen() -> void:
	var naar := await _alle_standen(10)
	gelijk(naar.size(), 8, "zeven keer wachten op een tik, en een einde: %s" % [naar.keys()])
