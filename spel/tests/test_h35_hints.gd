# SPDX-License-Identifier: GPL-3.0-or-later
extends H35proef
## De hints van hoofdstukje 35 (VERHAAL-7.md, hoofdstukje 5): het wiel, een letter uit het hoofd, de leuning en de verf. En wie liever toekijkt mist niets.

func test_bij_het_schrijven() -> void:
	var r := await _na("mooi")
	if await _tot("lucht_saad", "schrijf") and await _uitgepraat():
		zinnen.clear()
		for hint: String in ["hint_op_je_tas", "hint_tik_op_de_letter"]:
			_tik_midden(r.paneel._ballon)
			await _wacht(func() -> bool: return hint in zinnen, hint)
			await _uitgepraat()
		waar(zinnen.find("hint_op_je_tas") < zinnen.find("hint_tik_op_de_letter"), "eerst waar, dan wat: %s" % [zinnen])
		gelijk([r._stap, r._wacht["soort"]], ["lucht_saad", "schrijf"], "en het verhaal wacht gewoon")
	await _eind()

## Wat Stip achter elkaar zegt als het kind niets doet: de hints, en dan de vraag zelf nog eens.
func test_wie_stil_blijft_hoort_waar_het_is() -> void:
	for q: Array in [["deur", "lampdeur", ["hint_kijk_bij_sabir", "hint_de_grote_gele_deur", "nu_het_bord_van_de_deur"]], ["olie", "wiel", ["hint_kijk_bij_de_lamp", "hint_het_grote_wiel", "wachter_doe_jij_het_wiel"]],
			["leeuw", "verfpot_1", ["hint_drie_potten", "baba_nu_jouw_eigen_naam"]]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[1] and not r.bezig() and r._stil > 0.5, "het verhaal wacht op %s" % q[1]):
			zinnen.clear()
			await _wacht(func() -> bool: return zinnen.size() >= q[2].size(), "%s: de hints" % q[1])
			gelijk(zinnen.slice(0, q[2].size()), q[2], q[1])
		await _eind()

## «Kijk eens bij Baba.» En dan tikt het kind op Baba. (Een speler deed dat op vier plekken, en er gebeurde niets.)
func test_een_tik_op_baba_telt() -> void:
	for q: Array in [["trap", "leuning"], ["wier", "treebord"], ["anaa", "verfkast"]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[1] and not r.bezig(), "het verhaal wacht op %s" % q[1]):
			_tik_op("dier:baba")
			var begon := tijd
			await _wacht(func() -> bool: return r._wacht["wat"] != q[1], "%s: een tik op Baba telt" % q[1])
			waar(tijd - begon < 7.0, "%s: en meteen: na %.1f tellen" % [q[1], tijd - begon])
		await _eind()

## Doet het kind niets, dan gaat het na een poosje vanzelf. Alleen op het bord van de deur, het wiel en de verf wacht het verhaal zo lang als het duurt. Van de leuning gaat Baba na elf tellen al.
func test_wie_niets_doet() -> void:
	for q: Array in [["bord", "lampdeur", 60.0], ["bootjes", "dier:wachter", 60.0], ["trap", "leuning", 25.0], ["wier", "treebord", 60.0], ["grond", "boot", 60.0], ["feest", "trommel7", 60.0], ["dans", "dier:baba", 60.0], ["anaa", "verfkast", 60.0]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[1] and not r.bezig(), "het verhaal wacht op %s" % q[1]):
			var begon := tijd
			await _wacht(func() -> bool: return r._wacht["wat"] != q[1], "%s: het gaat vanzelf" % q[1])
			waar(tijd - begon > 7.0 and tijd - begon < q[2], "%s: niet te vlug, en niet te laat: na %.0f tellen" % [q[1], tijd - begon])
		await _eind()

## Schrijft het kind niets op zijn bord, dan vraagt Stip een keer of het af is, en hangt het leeg. Ook dat is goed.
func test_een_leeg_bord() -> void:
	var r := await _na("pot")
	if await _wacht(func() -> bool: return r.groot is EigenNaam, "het lege bord"):
		await _wacht(func() -> bool: return "is_hij_af_tik_op_het_vinkje" in zinnen, "is hij af?")
		await _wacht(func() -> bool: return r.is_af("naam"), "het hangt vanzelf")
		await _s(1.0)
		gelijk([zinnen.count("is_hij_af_tik_op_het_vinkje"), EigenNaam.is_er(), _beeld_van("naambord")], [1, false, "naambord7#licht"], "leeg, en het geeft gewoon licht")
	await _eind()
