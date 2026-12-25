# SPDX-License-Identifier: GPL-3.0-or-later
extends H9proef
## Bij de brievenbus schrijft het kind alleen het i-streepje. Staat het erop, dan juicht wie eromheen staat (kern/regie/meekijkers.gd).

func test_bij_de_brievenbus() -> void:
	var r := await _na("toeter")
	var deden := {}
	await _tot("pakje", "", func(r_: Regie) -> void:
		var k: Meekijkers = r_.bordwerk()._kijkers
		if k != null: for id: String in k.koppen: if is_instance_valid(k.koppen[id]): deden[id] = k.koppen[id].houding)
	waar(deden.size() == 2 and deden.has("nabil") and deden.values() == ["juich", "juich"], "Nabil en een van de zusjes juichen: %s" % deden)
	await _eind()
