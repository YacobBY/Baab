# SPDX-License-Identifier: GPL-3.0-or-later
extends H7proef
## De hints van hoofdstukje 7 (VERHAAL-2.md): waar water is, wat er op het bord hoort, waar de lichtjes heen moeten, en de boom. En wat er gebeurt als het kind niets doet.

## Een kind dat stil blijft hoort eerst op welke plek het moet zijn, dan bij wat, en dan wijst Stip het aan.
func test_de_drie_treden() -> void:
	for q: Array in [
			["zoek", "regenton", ["hint_kijk_grote_boom", "hint_regenton"]],
			["dorst", "bloembed", ["hint_bloemen_weten_het", "hint_tik_op_de_bloemen", "de_bloemen_weten_het"]],
			["kriebel", "moerbeiboom", ["hint_groene_muur", "hint_grote_boom", "en_deze_boom"]]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool:
				if r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak): _schrijf(r.vlak)
				return r._wacht == {"soort": "tik", "wat": q[1]}, "het verhaal wacht op %s" % q[1]) and await _uitgepraat():
			zinnen.clear()
			await _wacht(func() -> bool: return zinnen.size() >= q[2].size(), "de hints bij %s" % q[1])
			gelijk(zinnen.slice(0, q[2].size()), q[2], "eerst waar, dan bij wat, en dan nog eens de vraag")
			await _wacht(func() -> bool: return r.wereld.dier("maatje").voxel.distance_to(r.wereld.staplek("stip_" + q[1])) < 1.0, "Stip staat bij %s" % q[1])
			gelijk(r.wereld._gloeit, [q[1]], "en het gloeit")
		await _eind()

## Waar de zusjes zijn weet Stip zelf ook niet: vraagt het kind het haar, of blijft het tien tellen stil, dan giechelt het bloembed vanzelf. Er komt nooit een hint.
func test_stip_weet_niet_waar_de_zusjes_zijn() -> void:
	for hoe: String in ["stip", "ballon", "stil"]:
		var r := await _na("")
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": "strik_rood"}, "waar zijn ze?") and await _uitgepraat():
			await _s(0.3)                                    # niemand tikt in hetzelfde beeld
			var begon := tijd
			zinnen.clear()
			if hoe == "stip": _tik_op("dier:maatje")
			elif hoe == "ballon": _tik_midden(r.paneel._ballon)
			await _wacht(func() -> bool: return "waar_ik_zie_niks" in zinnen, "%s: het gaat verder" % hoe)
			gelijk(zinnen.slice(0, 1), ["waar_ik_zie_niks"], "%s: zonder hint" % hoe)
			gelijk(r.wereld._gloeit, [], "%s: en Stip wijst niets aan" % hoe)
			waar(tijd - begon < 3.0 if hoe != "stil" else tijd - begon > 7.0, "%s: na %.1f tellen" % [hoe, tijd - begon])
			await _wacht(func() -> bool: return r.is_af("zoek"), "en het verhaal gaat door")
			waar(not r.grapjes.has("maatje"), "daarna helpt Stip weer gewoon")
		await _eind()

## Op een paar plekken mag het kind het zelf laten gebeuren: het bord van de bloemen, de koppen, de tuinman die geen water geeft, de plons, de natte zusjes, het blad op de neus van Stip, de bessen, en wat er achter de klimop zit. Doet het niets, dan gaat het na een paar tellen vanzelf, en intussen
## gebeurt er steeds iets waar je op wilt tikken.
func test_wie_toekijkt_mist_niets() -> void:
	for q: Array in [["bloemen", "bloembedbord", "die_geeft_twee_handen"], ["banaat", "strik_rood", "groet:rana:anaa_hoenaa"], ["koppen", "dier:tuinman", "tuinman_meisjes_geen_water"],
			["ruilen", "dier:tuinman", "tuinman_daar_waren_ze"], ["plons", "dier:yara", "yara_allemaal_even_nat"], ["blad", "dier:maatje", "en_deze_boom"], ["boom", "moerbeiboom", "niemand_thuis_hap"], ["bessen", "klimop", "wat_is_dat_daar"]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": q[1]} and r._spreekt == "", "het verhaal wacht op %s" % q[1]):
			zinnen.clear()
			var begon := tijd
			await _wacht(func() -> bool: return q[2] in zinnen, "%s: het gaat vanzelf" % q[1])
			waar(tijd - begon > 4.0 and tijd - begon < 14.0, "%s: na %.1f tellen" % [q[1], tijd - begon])
			gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint_")), [], "zonder hint")
		await _eind()

## De twee lichtjes: een tik op Stip zegt waar het kind kan kijken, en de tweede keer bij wie. Blijft het lang stil, dan zegt ze het vanzelf. Wie het is hoort het kind zelf.
func test_de_twee_lichtjes() -> void:
	for hoe: String in ["ballon", "stil"]:
		var r := await _na("dorst")
		await _tikt("bloembed")
		if await _wacht(func() -> bool: return "wie_hoor_je_hier" in zinnen, "wie hoor je hier?") and await _uitgepraat():
			zinnen.clear()
			for hint: String in ["hint_op_je_tas", "hint_letters_een_lichtje"]:
				if hoe == "ballon": _tik_midden(r.paneel._ballon)
				await _wacht(func() -> bool: return hint in zinnen, "%s: %s" % [hoe, hint])
				await _uitgepraat()
			gelijk(zinnen.filter(func(z: String) -> bool: return z.begins_with("hint_")), ["hint_op_je_tas", "hint_letters_een_lichtje"], "%s: eerst waar, dan bij wie" % hoe)
			gelijk(r._wacht["soort"], "schrijf", "en het kind mag gewoon kiezen")
		await _eind()

## Kiest het kind steeds meisjes, dan gaan de zusjes er elke keer beter voor zitten: een kussen, een deken, en de thee. Na de tweede keer staat Noen naast het bord.
func test_steeds_weer_meisjes() -> void:
	_met_microfoon("goed")
	var r := await _na("dorst")
	await _tikt("bloembed")
	var zag: Array = []
	for keer in 4:
		if not await _kies_kant(keer == 3, "(keer %d)" % keer): break
		if keer < 3:
			await _wacht(func() -> bool: return r._spreekt == "yara_ja_hoor", "keer %d: dat zijn wij" % keer)
			zag.append([str(r.wereld.ding("bedspul")["naam"]).get_slice("#", 1), str(r.wereld.ding("kruiwagen")["naam"]).get_slice("#", 1)])
	gelijk(zag, [["kussen", "vol"], ["deken", "leeg"], ["thee", "leeg"]], "het bed wordt steeds zachter, en de kruiwagen leger")
	gelijk([zinnen.count("yara_ja_hoor"), zinnen.count("kijk_eens_naar_noen")], [3, 1], "en na de tweede keer wijst Stip op Noen")
	await _wacht(func() -> bool: return "nabaat_dat_zijn_planten" in zinnen, "en dan staat er planten")
	await _tot("plons")
	await _wacht(func() -> bool: return r.is_af("plons"), "met de plons")
	gelijk([r.wereld.ding("bedspul")["s"].visible, r.wereld.ding("kruiwagen")["naam"], r.wereld.ding("bloembed")["naam"]], [false, "kruiwagen#vol", "bloembed#fris"], "het kussen en de deken liggen weer in de kruiwagen, en het bed is fris")
	await _eind()
