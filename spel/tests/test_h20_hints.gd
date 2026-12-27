# SPDX-License-Identifier: GPL-3.0-or-later
extends H20proef
## De hints van hoofdstukje 20 (VERHAAL-4.md, hoofdstukje 5), en wie liever toekijkt mist niets.

## Een tik op Stip zegt waar je kijkt, de tweede waar je op tikt.
func _twee_hints(eerst: String, dan: String) -> void:
	for hint: String in [eerst, dan]:
		_tik_midden(h.regie.paneel._ballon)
		await _wacht(func() -> bool: return hint in zinnen, hint)
		await _uitgepraat()
	waar(zinnen.find(eerst) >= 0 and zinnen.find(eerst) < zinnen.find(dan), "eerst waar, dan wat: %s" % [zinnen])

func test_het_winkeltje_en_de_trap() -> void:
	for q: Array in [["wand", "winkelbord", "hint_kijk_naar_de_wand", "daar_slaapt_een_tekentje"], ["winkel", "trap", "hint_kijk_bij_de_trap", "hint_baba_is_al_boven"], ["zoekt", "verfpot_1", "hint_kijk_bij_het_luik", "hint_drie_potten"]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and r._wacht["wat"] == q[1], "het verhaal wacht op %s" % q[1]):
			await _uitgepraat()
			zinnen.clear()
			await _twee_hints(q[2], q[3])
		await _eind()

func test_een_letter_uit_het_hoofd() -> void:
	var r := await _na("boven")
	if await _tot("lucht_sjien", "schrijf") and await _uitgepraat():
		zinnen.clear()
		await _twee_hints("hint_op_je_tas", "hint_tik_op_de_letter")
		r.vlak._schim = 0.0
		r.vlak._stil = 0.0
		_tik_midden(_tas("sjien"))
		await _wacht(func() -> bool: return r.vlak._schim > 0.5, "de letter staat even groot in de lucht")
	await _eind()

func test_het_lege_bord() -> void:
	var r := await _na("verf")
	if await _tot("bord", "schrijf") and await _uitgepraat():
		zinnen.clear()
		await _twee_hints("hint_het_bord_weet_het", "hint_tik_op_het_bord")
		zinnen.clear()
		_tik_midden(r.bord)
		await _wacht(func() -> bool: return zinnen.size() >= 2, "het bord fluistert zijn woord")
		gelijk(zinnen, ["stuk_hoe", "stuk_naa"], "in stukjes")
	await _eind()

## Elke pot is goed, en geeft zijn eigen kleur: daar schildert het kind mee, en zo geeft het bord straks licht.
func test_elke_kleur() -> void:
	for q: Array in [["verfpot_1", "rood"], ["verfpot_2", "geel"], ["verfpot_3", "blauw"]]:
		var r := await _na("zoekt")
		if await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur"):
			await _s(0.4)
			gelijk(r.wereld._gloeit, ["verfpot_1", "verfpot_2", "verfpot_3"], "de drie potten gloeien allemaal")
			_tik_op(q[0])
			await _wacht(func() -> bool: return r.is_af("verf"), "gekozen")
			await _tot("bord", "schrijf")
			gelijk(r.vlak.kwast, EigenBord.KLEUR[q[1]], "%s: en daar schildert het kind mee" % q[1])
			await _tot("hangt")
			await _tikt("hierbord")
			await _s(0.3)
			gelijk(r.wereld.ding("hierglans")["naam"], "hierglans#" + q[1], "%s: en zo geeft het bord licht" % q[1])
		await _eind()

## Zwaait het kind niet terug, dan zwaait jouw konijn na een paar tellen vanzelf. En ook op de kussens komen jullie zo wel.
func test_wie_niets_doet() -> void:
	var r := await _na("hangt")
	await _tikt("hierbord")
	for q: String in ["dier:speler", "bedden"]:
		if await _wacht(func() -> bool: return r._wacht["wat"] == q and not r.bezig(), "het verhaal wacht op %s" % q):
			var begon := tijd
			await _wacht(func() -> bool: return r._wacht["wat"] != q, "%s: het gaat vanzelf" % q)
			waar(tijd - begon > 2.0 and tijd - begon < 9.0, "%s: na %.1f tellen" % [q, tijd - begon])
	await _wacht(func() -> bool: return r.is_af("slapen"), "welterusten")
	await _eind()
