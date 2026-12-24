# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Elke stand waar hoofdstukje 6 in kan komen, en alles wat het kind daar kan doen: vanaf overal is het einde te halen.

func test_vanaf_elke_stand_naar_het_eind() -> void:
	var naar := await _alle_standen(6)
	var stappen := 0
	for s: String in naar: stappen += naar[s].size()
	print("%d standen, %d stappen ertussen" % [naar.size(), stappen])
	var af := naar.keys().map(func(s: String) -> String: return s.get_slice("|", 0))
	for q: Array in [["het raam voor de tak", ["raam"], ["tak"]], ["de tak voor het raam", ["tak"], ["raam"]]]:
		waar(af.any(func(s: String) -> bool: return q[1].all(func(w: String) -> bool: return w in s.split(" ")) and not q[2].any(func(w: String) -> bool: return w in s.split(" "))), q[0])
