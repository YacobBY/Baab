# SPDX-License-Identifier: GPL-3.0-or-later
extends H10proef
## De hints van hoofdstukje 10 (VERHAAL-2.md, hoofdstukje 5): vuur of licht, een letter uit het hoofd, de verf, het lege bord en het briefje. En wie liever toekijkt mist niets.

## Een tik op Stip zegt waar je kijkt, de tweede waar je op tikt.
func _twee_hints(eerst: String, dan: String) -> void:
	for hint: String in [eerst, dan]:
		_tik_midden(h.regie.paneel._ballon)
		await _wacht(func() -> bool: return hint in zinnen, hint)
		await _uitgepraat()
	waar(zinnen.find(eerst) >= 0 and zinnen.find(eerst) < zinnen.find(dan), "eerst waar, dan wat: %s" % [zinnen])

func test_vuur_of_licht() -> void:
	var r := await _na("wens")
	if await _tot("gat", "schrijf") and await _uitgepraat():
		zinnen.clear()
		await _twee_hints("hint_bij_de_lantaarn", "hint_tik_op_een_plaatje")
		gelijk(r._opschriften["lantaarn"].standen, ["kaal", "weg", "goud"] as Array[String], "op de lantaarn staat Noen, een gat en Raa: niets verklapt wat erin past")
	await _eind()

func test_een_letter_uit_het_hoofd() -> void:
	var r := await _na("vuurtje")
	if await _tot("lucht_taa", "schrijf") and await _uitgepraat():
		zinnen.clear()
		await _twee_hints("hint_op_je_tas", "hint_tik_op_de_letter")
		r.vlak._schim = 0.0
		r.vlak._stil = 0.0
		_tik_midden(_tas("taa"))
		await _wacht(func() -> bool: return r.vlak._schim > 0.5, "de letter staat even groot in de lucht")
		await _uitgepraat()
		zinnen.clear()
		_tik_midden(r.paneel._ballon)
		await _wacht(func() -> bool: return "eerst_taa" in zinnen, "en daarna vraagt Stip het gewoon nog eens")
	await _eind()

func test_het_lege_bord() -> void:
	var r := await _na("verf")
	if await _tot("bord", "schrijf") and await _uitgepraat():
		zinnen.clear()
		await _twee_hints("hint_het_bord_weet_het", "hint_tik_op_het_bord")
		zinnen.clear()
		_tik_midden(r.bord)
		await _wacht(func() -> bool: return zinnen.size() >= 3, "het bord fluistert zijn woord")
		gelijk(zinnen, ["stuk_ba", "stuk_naa", "klank_taa"], "in stukjes")
	await _eind()

func test_de_verf() -> void:
	var r := await _na("welterusten")
	if await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur"):
		await _uitgepraat()
		gelijk(r.wereld._gloeit, ["verfpot_1", "verfpot_2", "verfpot_3"], "de drie potten gloeien allemaal")
		waar("het_is_van_de_meisjes" in zinnen, "en Stip fluisterde van wie het bankje is")
		zinnen.clear()
		await _wacht(func() -> bool: return zinnen.size() >= 3, "drie hints")
		gelijk(zinnen.slice(0, 3), ["hint_bij_het_bankje", "hint_drie_potten", "baba_bankje_heeft_geen_bord"], "bij het bankje, bij de potten, en dan vraagt Baba het nog eens")
	await _eind()

## Kiest het kind meteen, midden in de vraag van Baba, dan fluistert Stip daarna pas van wie het bankje is. Elke pot is goed, en geeft zijn eigen kleur.
func test_elke_kleur() -> void:
	for q: Array in [["verfpot_1", "rood"], ["verfpot_2", "geel"], ["verfpot_3", "blauw"]]:
		var r := await _na("welterusten")
		if await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and r._spreekt == "baba_bankje_heeft_geen_bord", "Baba vraagt een kleur"):
			_tik_op(q[0])
			await _wacht(func() -> bool: return r.is_af("verf"), "gekozen")
			gelijk(["verfpot_1", "verfpot_2", "verfpot_3"].filter(func(p: String) -> bool: return r.wereld.ding(p)["s"].visible), [q[0]], "alleen die pot staat er nog")
			await _tot("bord", "schrijf")
			gelijk(zinnen.count("het_is_van_de_meisjes"), 1, "en Stip fluistert het een keer")
			gelijk(r.vlak.kwast, EigenBord.KLEUR[q[1]], "en daar schildert het kind mee")
		await _eind()

func test_het_briefje() -> void:
	var r := await _na("meisjes")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "tas:briefje" and not r.bezig() and not zinnen.is_empty(), "het verhaal wacht op het briefje"):
		zinnen.clear()
		await _wacht(func() -> bool: return zinnen.size() >= 3, "drie hints")
		gelijk(zinnen.slice(0, 3), ["hint_op_je_tas", "hint_daar_gloeit_iets", "er_gloeit_iets"], "op je tas, daar gloeit iets, en dan zegt Stip het nog eens")
	await _eind()

## Bij het vuurtje (twee keer), de luiken (ook twee keer) en de toeter tikt het kind zelf. Doet het niets, dan wijst Stip het aan, en even later gebeurt het toch.
func test_wie_niets_doet() -> void:
	for q: Array in [["lantaarn", "kring", "vuurtje"], ["gapen", "kring", "vuur_uit"], ["vuur_uit", "luiken", "luiken"], ["rie", "toeter", "baba"], ["baba", "luiken", "welterusten"]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[1] and not r.bezig(), "het verhaal wacht op %s" % q[1]):
			await _uitgepraat()
			var begon := tijd
			await _wacht(func() -> bool: return r.is_af(q[2]), "%s: het gaat vanzelf" % q[1])
			waar(tijd - begon > 12.0, "%s: maar niet te vlug: na %.0f tellen" % [q[1], tijd - begon])
		await _eind()
