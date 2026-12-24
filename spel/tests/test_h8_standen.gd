# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 8 zonder toeval: wie alleen doet waar Stip naar wijst komt er zonder omweg, en vanaf elke stand waar het kind in kan komen is het einde te halen.

func test_wie_de_hints_volgt() -> void:
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(8)
		for t: String in ["wakker", "ding", "punt", "klimop", "daar", "plop", "koffer", "noeraa", "nat", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])

## Waar het kind ook op tikt als het verhaal wacht, in de tuin of bij het tuinhuis: daarna gaat het gewoon verder.
func test_alle_standen() -> void:
	var naar := await _alle_standen(8)
	waar(naar.size() >= 12, "zes keer wachten op een tik, op twee plekken, en een einde: %d standen: %s" % [naar.size(), naar.keys()])
