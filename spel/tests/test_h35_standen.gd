# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 35: wie alleen doet waar Stip naar wijst komt er zonder omweg, en van elke stand waar het verhaal op het kind wacht is het einde te halen, waar het ook op tikt.

const STUKKEN := ["deur", "bord", "erdoor", "olie", "wiel", "mooi", "bootjes", "zwaai", "trap", "leuning", "zomer", "wier", "grond", "walvis", "feest", "trommel", "dans", "naar_huis", "leeuw", "pot", "naam", "anaa", "bed", "welterusten", "ookjij", "twee_borden", "nacht", "klaar"]

func test_wie_de_hints_volgt() -> void:
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(35)
		for t: String in STUKKEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])

func test_alle_standen() -> void:
	var naar := await _alle_standen(35)
	waar(naar.size() >= 11, "de deur (twee keer), het wiel, de wachter, de leuning, de grond, de walvis, de trommel, Baba, de potten, het bed, en een einde: %s" % [naar.keys()])
