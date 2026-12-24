# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Proef
## Elke stand waar dit hoofdstukje op een tik wacht, en alles waar het kind daar op kan tikken: vanaf elke stand is het einde te halen.
func test_vanaf_elke_stand_naar_het_eind() -> void:
	slaap = 2500
	var naar := await _alle_standen(4)
	gelijk(naar.size(), 5, "vier keer wachten op een tik, en het eind: %s" % [naar.keys()])
