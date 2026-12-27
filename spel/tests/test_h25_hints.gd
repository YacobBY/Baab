# SPDX-License-Identifier: GPL-3.0-or-later
extends H25proef
## De hints van hoofdstukje 25 (VERHAAL-5.md, hoofdstukje 5): het grote bord, een letter uit het hoofd, de verf, het lege bordje, voor wie het pakje is, en het lichtje in de toren. En wie liever toekijkt mist niets.

## Een tik op Stip zegt waar je kijkt, de tweede waar je op tikt.
func _twee_hints(eerst: String, dan: String) -> void:
	zinnen.clear()
	for hint: String in [eerst, dan]:
		_tik_midden(h.regie.paneel._ballon)
		await _wacht(func() -> bool: return hint in zinnen, hint)
		await _uitgepraat()
	waar(zinnen.find(eerst) >= 0 and zinnen.find(eerst) < zinnen.find(dan), "eerst waar, dan wat: %s" % [zinnen])

func _bij(stuk: String, wat: String) -> Regie:
	var r := await _na(stuk)
	if await _wacht(func() -> bool: return r._wacht["soort"] == "tik" and r._wacht["wat"] == wat, "na %s wacht het verhaal op %s" % [stuk, wat]): await _uitgepraat()
	return r

func test_waar_je_op_tikt() -> void:
	for q: Array in [["nabil", "stadsbord", "hint_bij_de_poort", "hint_het_grootste_bord"], ["pakje", "verfpot5_rood", "hint_kijk_op_de_tafel", "hint_drie_potten"], ["cadeau", "toren5", "hint_kijk_naar_de_lantaarns", "hint_er_branden_er_drie"],
			["donker", "toren5", "hint_kijk_naar_de_toren", "hint_het_raam_met_licht"]]:
		await _bij(q[0], q[1])
		await _twee_hints(q[2], q[3])
		await _eind()

func test_een_letter_uit_het_hoofd() -> void:
	var r := await _na("lamp")
	if await _tot("lucht_chaa", "schrijf") and await _uitgepraat():
		await _twee_hints("hint_op_je_tas", "hint_tik_op_de_letter")
		r.vlak._schim = 0.0
		r.vlak._stil = 0.0
		_tik_midden(r.paneel.vakje("speld/chaa"))
		await _wacht(func() -> bool: return r.vlak._schim > 0.5, "de letter staat even groot in de lucht")
	await _eind()

func test_het_lege_bordje() -> void:
	var r := await _na("verf")
	if await _tot("cadeau", "schrijf") and await _uitgepraat():
		await _twee_hints("hint_het_bord_weet_het", "hint_tik_op_het_bord")
		zinnen.clear()
		_tik_midden(r.bord)
		await _wacht(func() -> bool: return zinnen.size() >= 3, "het bord fluistert zijn woord")
		gelijk(zinnen.slice(0, 3), ["stuk_ha", "stuk_di", "stuk_ja"], "in stukjes")
	await _eind()

## Elke pot is goed, en geeft zijn eigen kleur.
func test_elke_kleur() -> void:
	for kleur: String in ["rood", "geel", "blauw"]:
		var r := await _bij("pakje", "verfpot5_rood")
		await _s(0.4)
		_tik_op("verfpot5_" + kleur)
		await _wacht(func() -> bool: return r.is_af("verf"), "gekozen")
		gelijk(["rood", "geel", "blauw"].filter(func(k: String) -> bool: return r.wereld.ding("verfpot5_" + k)["naam"] == "verfpot5_" + k), [kleur], "alleen die pot staat er nog")
		await _tot("cadeau", "schrijf")
		gelijk(r.vlak.kwast, EigenBord.KLEUR[kleur], "en daar schildert het kind mee")
		await _eind()

## Voor wie het pakje is kiest het kind, en dat blijft bewaard: precies een van de drie. Een tik op Rana of op Nabil zelf telt ook. Speelt het dit nog eens, dan mag het iemand anders kiezen.
func test_voor_wie() -> void:
	for q: Array in [["wielamp5_rana", "rana", "rana_dan_deel_ik_het"], ["dier:rana", "rana", "rana_dan_deel_ik_het"], ["wielamp5_nabil", "nabil", "nabil_er_staat_cadeau"], ["dier:nabil", "nabil", "nabil_er_staat_cadeau"], ["toren5", "toren", "hij_heeft_het_echt"]]:
		var r := await _bij("cadeau", "toren5")
		await _s(1.0)
		_tik_op(q[0])
		await _wacht(func() -> bool: return r.is_af("wie"), "%s: gekozen" % q[0])
		waar(q[2] in zinnen, "%s: %s" % [q[0], q[2]])
		gelijk(["toren", "rana", "nabil"].filter(func(w: String) -> bool: return Staat.heeft("belletje_" + w)), [q[1]], "%s: en dat blijft bewaard" % q[0])
		gelijk([r.wereld.ding("pakje5")["naam"], str(r.wereld.ding("pakjebord5")["naam"]).get_slice("@", 0)], ["niets", "pakjebord5"], "%s: het bordje blijft hier" % q[0])
		await _eind()

## Een tik op iets anders zolang de drie lantaarns branden: dat wijst naar een van de drie, en kiest niets.
func test_iemand_anders_is_het_niet() -> void:
	var r := await _bij("cadeau", "toren5")
	await _s(1.0)
	for d: String in ["tafel5", "karretje5"]:
		_tik_op(d)
		await _s(0.8)
	gelijk([r.is_af("wie"), r._wacht["wat"]], [false, "toren5"], "het kind kiest nog")
	await _eind()

func test_wie_niets_doet() -> void:
	for q: Array in [["thee", "blad5", "blad"], ["bord", "tas:goudverf", "goud"], ["naam", "toren5", "lamp"], ["donker", "toren5", "ramen"], ["ramen", "zakken5", "slapen"]]:
		var r := await _bij(q[0], q[1])
		var begon := tijd
		if q[2] in ["blad", "goud"]: await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "%s: het gaat vanzelf" % q[1])
		else: await _wacht(func() -> bool: return r.is_af(q[2]), "%s: het gaat vanzelf" % q[1])
		waar(tijd - begon > 6.0, "%s: maar niet te vlug: na %.0f tellen" % [q[1], tijd - begon])
		await _eind()
