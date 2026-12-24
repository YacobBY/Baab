# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 9 zonder toeval: wie alleen doet waar Stip naar wijst komt er, met en zonder stem. En waar het kind ook op tikt als het verhaal op hem wacht, het einde is altijd te halen.

func test_wie_de_hints_volgt() -> void:
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(9)
		for t: String in ["nat", "nabil", "wekken", "hand", "jaa", "wijzer", "yara", "toeter", "baried", "pakje", "bus", "cadeau", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])

## De pet, Yara, haar bordje, de brievenbus: bij alle vier mag het kind ook de tuin in. Dat zijn acht standen, en het einde.
func test_alle_standen() -> void:
	oor = "goed"
	var naar := await _alle_standen(9)
	gelijk(naar.size(), 9, "vier keer wachten op een tik, op twee plekken, en een einde: %s" % [naar.keys()])
