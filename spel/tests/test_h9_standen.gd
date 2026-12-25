# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 9 zonder toeval: wie alleen doet waar Stip naar wijst komt er, met en zonder stem. En waar het kind ook op tikt als het verhaal op hem wacht, het einde is altijd te halen.

func test_wie_de_hints_volgt() -> void:
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(9)
		for t: String in ["nat", "post", "nabil", "wekken", "hand", "jaa", "wijzer", "yara", "toeter", "baried", "pakje", "bus", "kaartje", "cadeau", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])

## De pet, waar Yara woont, haar jojo's, haar bordje, Nabil die terug wil toeteren, de brievenbus, het pakje: bij alle zeven mag het kind ook de tuin in. Dat zijn veertien standen, en het einde.
func test_alle_standen() -> void:
	oor = "goed"
	var naar := await _alle_standen(9)
	gelijk(naar.size(), 15, "zeven keer wachten op een tik, op twee plekken, en een einde: %s" % [naar.keys()])
