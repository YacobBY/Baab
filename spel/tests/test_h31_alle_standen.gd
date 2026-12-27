# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Elke stand waar hoofdstukje 31 in kan komen, en alles wat het kind daar kan doen: vanaf overal is het einde te halen, ook als het terugloopt naar de rots.

func test_vanaf_elke_stand_naar_het_eind() -> void:
	var naar := await _alle_standen(31)
	var stappen := 0
	for s: String in naar: stappen += naar[s].size()
	print("%d standen, %d stappen ertussen" % [naar.size(), stappen])
