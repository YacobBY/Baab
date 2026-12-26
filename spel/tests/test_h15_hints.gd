# SPDX-License-Identifier: GPL-3.0-or-later
extends H15proef
## De hints van hoofdstukje 15 (VERHAAL-3.md, hoofdstukje 5): de wijzer, de trap, een letter uit het hoofd, het bord van de leeuw, de kast, de verf en het lege bord. En wie liever toekijkt mist niets.

const WOORD := {"miem": "jamien", "sien": "jasaar"}

## Een tik op Stip zegt waar je kijkt, de tweede waar je op tikt.
func _twee_hints(eerst: String, dan: String) -> void:
	for hint: String in [eerst, dan]:
		_tik_midden(h.regie.paneel._ballon)
		await _wacht(func() -> bool: return hint in zinnen, hint)
		await _uitgepraat()
	waar(zinnen.find(eerst) >= 0 and zinnen.find(eerst) < zinnen.find(dan), "eerst waar, dan wat: %s" % [zinnen])

func test_de_wijzer() -> void:
	var r := await _na("")
	if await _tot("kies", "schrijf") and await _uitgepraat():
		zinnen.clear()
		await _twee_hints("hint_bij_de_haan", "hint_letters_op_de_leuning")
	await _eind()

## Denkt het kind nog na, dan wijst de pijl om de beurt naar een trap, en fluistert het bord wat er dan komt te staan. Meer niet: er springt niets vanzelf in het gat.
func test_wie_nadenkt() -> void:
	var r := await _na("")
	if await _tot("kies", "schrijf") and await _uitgepraat():
		stemmen.clear()
		var wees := {}
		var deed_voor := {}
		var wijzer: Node2D = r.wereld.toneel().get_node("wijzer_met_de_haan")
		await _wacht(func() -> bool:
			if wijzer._wacht > 0.0: wees[wijzer.stand] = true
			if r.vlak._vliegje() != Vector2.INF: deed_voor[[r.vlak.teken, r.vlak.bord.woord]] = true
			return stemmen.has("ar/stuk_mie") and stemmen.has("ar/stuk_saa") and wees.size() >= 2, "het bord fluistert allebei, en de pijl wijst")
		gelijk(wees.keys().all(func(s: int) -> bool: return s in [0, 4]), true, "naar de ene trap en naar de andere: %s" % [wees.keys()])
		await _wacht(func() -> bool:
			if r.vlak._vliegje() != Vector2.INF: deed_voor[[r.vlak.teken, r.vlak.bord.woord]] = true
			return deed_voor.size() >= 2, "het vuurvliegje doet ze allebei voor, om de beurt")
		for q: Array in deed_voor: waar(q in [["miem_midden", "jamien"], ["sien_midden", "jasaar"]], "met zijn eigen woord eronder: %s" % [q])
		gelijk(r.vlak.bord._letters.map(func(l: Variant) -> String: return l.stand), ["goud", "weg", "weg", "weg"], "en er staat alleen Jaa")
		gelijk([r.is_af("rechts"), r.is_af("links")], [false, false], "en het kiest nog steeds zelf")
	await _eind()

## Deed het vuurvliegje Sien voor, en schrijft het kind toch Miem? Of andersom? Dan staat er altijd zijn eigen woord, en nooit een half.
func test_de_ander_dan_het_vuurvliegje() -> void:
	for q: Array in [["miem", "sien"], ["sien", "miem"], ["sien", "sien"], ["miem", "miem"]]:
		var wat := "het vuurvliegje doet %s voor, en het kind schrijft %s" % q
		var r := await _na("")
		if await _tot("kies", "schrijf") and await _uitgepraat():
			var v: TekenVlak = r.vlak
			if q[0] == "miem": v.wijst("sien")
			v.wijst(q[0])
			_schrijf_in_het_gat(v, q[1])
			var half := []
			await _wacht(func() -> bool:
				for b: Variant in [r.bord, r.vlak.bord if is_instance_valid(r.vlak) else null]: if is_instance_valid(b):
					var s: Array = range(b.schrift().letters.size()).map(func(i: int) -> bool: return b.letter_stand(i) in ["goud", "kaal"])
					if s[1] and not s[2]: half.append(b.woord)
					if s[1] and b.woord != WOORD[q[1]]: half.append(b.woord)
				return r._stap == "wijzer_lezen", "%s: het is goed" % wat)
			gelijk([r.bord.woord, half], [WOORD[q[1]], []], wat)
		await _eind()

func test_de_trap() -> void:
	var r := await _na("wijzer")
	if await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "het verhaal wacht op de trap"):
		await _uitgepraat()
		zinnen.clear()
		await _twee_hints("hint_kijk_bij_de_trap", "hint_waar_de_lantaarns_branden")
	await _eind()

func test_een_letter_uit_het_hoofd() -> void:
	var r := await _na("halverwege")
	if await _tot("lucht_kaaf", "schrijf") and await _uitgepraat():
		zinnen.clear()
		await _twee_hints("hint_op_je_tas", "hint_tik_op_de_letter")
		r.vlak._schim = 0.0
		r.vlak._stil = 0.0
		_tik_midden(_tas("kaaf"))
		await _wacht(func() -> bool: return r.vlak._schim > 0.5, "de letter staat even groot in de lucht")
		await _uitgepraat()
		zinnen.clear()
		_tik_midden(r.paneel._ballon)
		await _wacht(func() -> bool: return "eerst_kaaf" in zinnen, "en daarna vraagt Stip het gewoon nog eens")
	await _eind()

## Wat Stip achter elkaar zegt als het kind niets doet: twee hints, en dan de vraag zelf nog eens.
func test_wie_stil_blijft_hoort_waar_het_is() -> void:
	for q: Array in [["toren", "tas:leeuwenbord", ["hint_op_je_tas", "hint_daar_gloeit_iets", "licht_in_de_toren"]], ["rana", "verfkast", ["hint_kijk_bij_de_trap", "hint_bij_het_ronde_raampje", "hint_bij_het_ronde_raampje"]],
			["kast", "verfpot_1", ["hint_bij_het_fornuis", "hint_drie_potten", "baba_er_staat_nog_niets_op"]]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[1] and not r.bezig() and r._stil > 0.5, "het verhaal wacht op %s" % q[1]):
			zinnen.clear()
			await _wacht(func() -> bool: return zinnen.size() >= 3, "%s: drie hints" % q[1])
			gelijk(zinnen.slice(0, 3), q[2], q[1])
			if q[1] == "verfpot_1": gelijk(r.wereld._gloeit.size() > 0, true, "de potten gloeien")
		await _eind()

func test_het_lege_bord() -> void:
	var r := await _na("verf")
	if await _tot("bord", "schrijf") and await _uitgepraat():
		zinnen.clear()
		await _twee_hints("hint_het_bord_weet_het", "hint_tik_op_het_bord")
		await _s(0.2)
		gelijk(r._laatste, "hint_tik_op_het_bord", "dat zegt ze zo nodig nog eens, en niet dat het een kleur moet kiezen: die koos het al")
		zinnen.clear()
		_tik_midden(r.bord)
		await _wacht(func() -> bool: return zinnen.size() >= 4, "het bord fluistert zijn woord")
		gelijk(zinnen, ["stuk_a", "klank_raa", "stuk_na", "klank_baa"], "in stukjes")
	await _eind()

## Elke pot is goed, en geeft zijn eigen kleur.
func test_elke_kleur() -> void:
	for q: Array in [["verfpot_1", "rood"], ["verfpot_2", "geel"], ["verfpot_3", "blauw"]]:
		var r := await _na("kast")
		if await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "Baba vraagt een kleur"):
			await _s(0.4)
			gelijk(r.wereld._gloeit, ["verfpot_1", "verfpot_2", "verfpot_3"], "de drie potten gloeien allemaal")
			_tik_op(q[0])
			await _wacht(func() -> bool: return r.is_af("verf"), "gekozen")
			gelijk(["verfpot_1", "verfpot_2", "verfpot_3"].filter(func(p: String) -> bool: return r.wereld.ding(p)["s"].visible), [q[0]], "alleen die pot staat er nog")
			await _tot("bord", "schrijf")
			gelijk(r.vlak.kwast, EigenBord.KLEUR[q[1]], "en daar schildert het kind mee")
		await _eind()

## Het luik en het bed gaan vanzelf als het kind liever toekijkt, en de krab of de meeuw al na een paar tellen.
func test_wie_niets_doet() -> void:
	for q: Array in [["vraag", "luik", "luik"], ["bord", "verfkast", "slapen"]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht["wat"] == q[1] and not r.bezig(), "het verhaal wacht op %s" % q[1]):
			var begon := tijd
			await _wacht(func() -> bool: return r.is_af(q[2]), "%s: het gaat vanzelf" % q[1])
			waar(tijd - begon > 8.0, "%s: maar niet te vlug: na %.0f tellen" % [q[1], tijd - begon])
		await _eind()
	for kant: String in KANTEN:
		var r := await _na("wijzer", kant)
		await _tikt("trap_" + kant)
		if await _wacht(func() -> bool: return r._wacht["wat"] in ["krab", "meeuw"], "%s: er zit iemand" % kant):
			var begon := tijd
			await _wacht(func() -> bool: return r.reis.plek == "dak", "%s: en jullie lopen vanzelf verder" % kant)
			waar(tijd - begon > 3.0 and tijd - begon < 14.0, "%s: na %.0f tellen" % [kant, tijd - begon])
		await _eind()
