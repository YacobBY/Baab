# SPDX-License-Identifier: GPL-3.0-or-later
extends H12proef
## De hints van hoofdstukje 12 (VERHAAL-3.md): de laars, de toeter, en wat er op de trommel hoort. En wat er gebeurt als het kind niets doet.

## Een kind dat stil blijft hoort eerst waar, dan bij wat, en dan wijst Stip het aan.
func test_de_drie_treden() -> void:
	for q: Array in [
			["kasten", "laars", ["hint_bij_de_boeken", "hint_een_lange_steun", "overal_houten_steunen"]],
			["rana", "toeter", ["hint_bij_de_deur", "hint_koperen_hoorn", "rana_ik_heb_de_toeter_mee"]],
			["leeg", "koektrommel", ["hint_het_ding_weet_het", "hint_tik_op_de_trommel", "dan_zetten_we_er_iets_op"]]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": q[1]}, "het verhaal wacht op %s" % q[1]) and await _uitgepraat():
			zinnen.clear()
			await _wacht(func() -> bool: return zinnen.size() >= q[2].size(), "de hints bij %s" % q[1])
			gelijk(zinnen.slice(0, q[2].size()), q[2], "eerst waar, dan bij wat, en dan nog eens de vraag")
			await _wacht(func() -> bool: return r.wereld._gloeit == [q[1]], "en het gloeit")
			await _wacht(func() -> bool: return r.wereld.dier("maatje").voxel.distance_to(r.wereld.staplek("stip_" + q[1])) < 1.5, "Stip staat bij %s" % q[1])
		await _eind()

## Op vijf plekken mag het kind het zelf laten gebeuren. Doet het niets, dan gaat het na een paar tellen vanzelf, zonder dat iemand er iets van zegt.
func test_wie_toekijkt_mist_niets() -> void:
	for q: Array in [["trommel", "koektrommel", "leeuw_ik_dus_ook_niet"], ["bord", "gordijn", "leeuw_nacht_eindelijk"], ["nacht", "dier:leeuw", "rana_dus_slaapt_hij"], ["briefje", "koektrommel", "nee_is_handig"]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": q[1]} and r._spreekt == "", "het verhaal wacht op %s" % q[1]):
			zinnen.clear()
			var begon := tijd
			await _wacht(func() -> bool: return q[2] in zinnen, "%s: het gaat vanzelf" % q[1])
			waar(tijd - begon > 3.5 and tijd - begon < 20.0, "%s: na %.1f tellen" % [q[1], tijd - begon])
			gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint_")), [], "zonder hint")
		await _eind()
