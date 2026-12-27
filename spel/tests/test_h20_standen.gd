# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 20: van elke stand waar het verhaal op het kind wacht is het einde te halen, waar het ook op tikt.

func test_alle_standen() -> void:
	var naar := await _alle_standen(20)
	waar(naar.size() >= 4, "het bord van het winkeltje, de trap, je eigen bord, en een einde: %s" % [naar.keys()])
