# SPDX-License-Identifier: GPL-3.0-or-later
extends H30proef
## De hints van hoofdstukje 30 (VERHAAL-6.md, hoofdstukje 5): de fontein, het vogeltje, een letter uit het hoofd, de verf en de plank. En wie liever toekijkt mist niets.

## Een tik op Stip zegt waar je kijkt, de tweede waar je op tikt.
func _twee_hints(eerst: String, dan: String) -> void:
	for hint: String in [eerst, dan]:
		_tik_midden(h.regie.paneel._ballon)
		await _wacht(func() -> bool: return hint in zinnen, hint)
		await _uitgepraat()
	waar(zinnen.find(eerst) >= 0 and zinnen.find(eerst) < zinnen.find(dan), "eerst waar, dan wat: %s" % [zinnen])

func test_bij_het_schrijven() -> void:
	for q: Array in [["pijp", "bord", "hint_omhoog", "hint_denk_aan_de_meeuw"], ["straal", "lucht_haa_dik", "hint_op_je_tas", "hint_tik_op_de_letter"], ["verf", "plank", "hint_de_plank_weet_het", "hint_tik_op_de_plank"]]:
		var r := await _na(q[0])
		if await _tot(q[1], "schrijf") and await _uitgepraat():
			zinnen.clear()
			await _twee_hints(q[2], q[3])
			gelijk([r._stap, r._wacht["soort"]], [q[1], "schrijf"], "%s: en het verhaal wacht gewoon" % q[1])
		await _eind()

## Wat Stip achter elkaar zegt als het kind niets doet: de hints, en dan de vraag zelf nog eens.
func test_wie_stil_blijft_hoort_waar_het_is() -> void:
	for q: Array in [["pijp", "fontein", ["hint_het_bord_van_de_fontein", "wat_mist_er_nog_tik_maar"]], ["bootjes", "lijst6", ["hint_kijk_bij_nabil", "nabil_klopt_dit"]],
			["lijst", "tas:briefje", ["hint_op_je_tas"]], ["welkom", "verfpot6_rood", ["hint_kijk_bij_baba", "hint_drie_potten", "er_moet_iets_aardigs_hangen"]]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[1] and not r.bezig() and r._stil > 0.5, "het verhaal wacht op %s" % q[1]):
			zinnen.clear()
			await _wacht(func() -> bool: return zinnen.size() >= q[2].size(), "%s: de hints" % q[1])
			gelijk(zinnen.slice(0, q[2].size()), q[2], q[1])
		await _eind()

## Doet het kind niets, dan gaat het na een poosje vanzelf: naar de kade, de lijst, het briefje, en het bord gaat aan. En alleen op de fontein en op de verf wacht het verhaal zo lang als het duurt.
func test_wie_niets_doet() -> void:
	for q: Array in [["straal", "uitgang:kade", func(r: Regie) -> bool: return r.reis.plek == "kade"], ["bootjes", "lijst6", func(r: Regie) -> bool: return r._stap == "lijst_lezen"],
			["lijst", "tas:briefje", func(r: Regie) -> bool: return r.is_af("briefje")], ["omhoog", "plank6", func(r: Regie) -> bool: return r.is_af("aan")]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[1] and not r.bezig(), "het verhaal wacht op %s" % q[1]):
			var begon := tijd
			await _wacht(q[2].bind(r), "%s: het gaat vanzelf" % q[1])
			waar(tijd - begon > 8.0 and tijd - begon < 60.0, "%s: niet te vlug, en niet te laat: na %.0f tellen" % [q[1], tijd - begon])
		await _eind()
