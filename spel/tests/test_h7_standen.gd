# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 7: wie alleen doet waar Stip naar wijst komt er zonder omweg, met en zonder stem. En waar het kind ook op tikt als het verhaal wacht: daarna gaat het gewoon verder.

func test_wie_de_hints_volgt() -> void:
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(7)
		for t: String in ["zoek", "noen", "waaw", "koppen", "dorst", "ruilen", "plons", "schud", "kriebel", "boom", "bessen", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])

func test_alle_standen() -> void:
	var naar := await _alle_standen(7)
	gelijk(naar.size(), 15, "veertien keer wachten op een tik, en een einde: %s" % [naar.keys()])
