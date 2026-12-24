# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Midden in hoofdstukje 1 kiest het kind een ander raampje, en later weer dit. Dan zitten er alleen de letters en de spullen van hoofdstukje 1 op zijn tas, en niet wat er bij dat andere hoort.

func _tot(h: Hoofd, klaar: Callable) -> void:
	for i in 4000:
		await beelden()
		var r: Regie = h.regie
		if r == null or r.paneel == null or h._wisselt: continue
		if klaar.call(r): return
		match str(r._wacht["soort"]):
			"schrijf": if r.vlak != null and is_instance_valid(r.vlak): _schrijf(r.vlak)
			"tik": r.wereld.getikt.emit(r._wacht["wat"])
	fout("dit komt niet: %s" % [h.regie.stand()])

func test_naar_een_ander_en_terug() -> void:
	for pet: bool in [true, false]:
		for tot: String in ["baa", "alif"]:
			oor = "geen"
			var h := await _begin(2)
			h.speel(1)
			await _tot(h, func(r: Regie) -> bool: return r._stap == "paal" and r._wacht["soort"] == "tik")
			if pet:                                          # hij vindt de pet als Baa al bewaard is
				h.regie.wereld.getikt.emit("kruk")
				for i in 40: if not "pet" in Staat.tas: await beelden()
				waar("pet" in Staat.tas, "de pet zit in de tas")
			if tot == "alif": await _tot(h, func(r: Regie) -> bool: return r._stap == "bord")
			var had := [Staat.gegevens["thuis"].duplicate(), Staat.tas.duplicate()]
			for q: Array in had: q.sort()
			h.regie.naar_de_deur()
			for nr: int in [4, 2]:
				h.speel(nr)
				await _tot(h, func(r: Regie) -> bool: return r.nummer == nr and not r.reis.klaar.is_empty())
				h.regie.naar_de_deur()
				await beelden(3)
			h.speel(1)
			await _tot(h, func(r: Regie) -> bool: return r.nummer == 1 and not r.stappen.is_empty())
			var heeft := [Staat.gegevens["thuis"].duplicate(), Staat.tas.duplicate()]
			for q: Array in heeft: q.sort()
			gelijk([h.regie.stappen[0], heeft], ["paal" if tot == "baa" else "bord", had], "%s, %s: verder waar het was, met wat het had" % [tot, "met pet" if pet else "zonder pet"])
			await _eind(h)
