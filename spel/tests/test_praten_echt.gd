# SPDX-License-Identifier: GPL-3.0-or-later
extends Roepproef
## Praten, groeten en fluisteren in echte tijd, en een kind dat er doorheen tikt.

## Zolang Nabil praat gaat zijn mond, op de plek en naast de ballon; daarna niet meer.
func test_zijn_mond_gaat() -> void:
	await _plek([])
	var nabil: Node2D = r.wereld.dier("nabil")
	var houdingen := {}
	var kop := {}
	await _doe(r.zeg.bind(["nabil_slagtand_twee", "hallo_nabil"]), func() -> void:
		if r._spreekt == "": return
		houdingen.get_or_add(r._spreekt, {})[nabil.houding] = true
		kop.get_or_add(r._spreekt, {})[r.paneel.hoofd.wie] = true)
	waar(houdingen["nabil_slagtand_twee"].has("praat") and not houdingen["hallo_nabil"].has("praat"), "op de plek: %s" % houdingen)
	gelijk(kop, {"nabil_slagtand_twee": {"nabil": true}, "hallo_nabil": {"stip": true}}, "naast de ballon")
	gelijk(nabil.houding, "", "en dan staat hij weer gewoon")
	await _eind()

## Zit hij op zijn kruk, dan blijft hij zitten: hij wipt een beetje, en zit daarna weer precies waar hij zat.
func test_wie_zit_blijft_zitten() -> void:
	await _plek([])
	var nabil: Node2D = r.wereld.dier("nabil")
	nabil.houding = "zit"
	await _s(0.5)
	var wip := {}
	await _doe(r.zeg.bind(["nabil_slagtand_twee", "groet:nabil:marhaban"]), func() -> void: wip[[nabil.houding, nabil.offset_lucht]] = true)
	gelijk(wip.keys().map(func(k: Array) -> String: return k[0]).filter(func(q: String) -> bool: return q != "zit"), [], "hij blijft zitten")
	waar(wip.size() > 1, "maar hij beweegt wel: %s" % [wip.keys()])
	await _s(2.0)
	gelijk([nabil.offset_lucht, nabil.lijf().position], [Vector2.ZERO, Vector2.ZERO], "en zit daarna weer stil")
	await _eind()

## Van een groet is nog geen opname: dan is het stil, en staat hij lang genoeg in de ballon om te lezen.
func test_een_groet_staat_er_even() -> void:
	await _plek([])
	r.praten.is_er = func(_id: String) -> bool: return false      # een groet zonder opname
	var begon := tijd
	await _doe(r.groet.bind("nabil", "marhaban"))
	waar(tijd - begon > 1.4 and tijd - begon < 3.0, "%.1f tel" % (tijd - begon))
	gelijk(stemmen, [], "en er klinkt niets")
	await _eind()

## Is er een opname, dan klinkt hij, en gaat een eigen stem voor.
func test_een_groet_met_een_opname() -> void:
	await _plek([])
	gelijk([r.praten.opname("marhaban", "nabil"), r.praten.opname("laa", "nabil")], ["ar/groet_marhaban_nabil", ""], "Nabil groet met zijn eigen stem; wat hij in het verhaal nooit zegt is er niet")
	r.praten.is_er = func(id: String) -> bool: return id in ["ar/groet_marhaban", "ar/groet_marhaban_baba"]
	gelijk([r.praten.opname("marhaban", "nabil"), r.praten.opname("marhaban", "baba"), r.praten.opname("laa", "rana")], ["ar/groet_marhaban", "ar/groet_marhaban_baba", ""], "die van hemzelf gaat voor")
	var mond := [false]
	var beeld := {}
	await _doe(r.groet.bind("nabil", "marhaban"), func() -> void:
		mond[0] = mond[0] or r.paneel.hoofd.praat
		if r.paneel.hoofd.praat: beeld[r.wereld.dier("nabil").beeld()] = true)
	gelijk([stemmen, mond[0]], [["ar/groet_marhaban"], true], "hij klinkt, en de mond van zijn portret gaat")
	waar(beeld.has("wuifA") and beeld.has("wuifB") and not beeld.has("praatA"), "en hij zwaait erbij: %s" % [beeld.keys()])
	await _eind()

## Zacht en rustig, met een adem tussen de stukjes; en een tik terwijl het fluistert begint niet nog eens.
func test_fluisteren() -> void:
	await _plek([])
	var tikken := [0]
	await _doe(r.fluister.bind("naar", "sloep"), func() -> void:
		if tikken[0] > 0 or r._spreekt == "": return
		tikken[0] += 1
		_tik_op("sloep"))
	gelijk(stemmen, ["ar/stuk_naa", "ar/klank_raa"], "naa… r")
	gelijk([zei["ar/stuk_naa"][1], zei["ar/klank_raa"][1]], [Praten.ZACHT, Praten.ZACHT], "zacht")
	waar(zei["ar/klank_raa"][0] - zei["ar/stuk_naa"][0] > 0.8, "met een adem ertussen: %.2f" % (zei["ar/klank_raa"][0] - zei["ar/stuk_naa"][0]))
	_tik_op("sloep")
	await _wacht(func() -> bool: return stemmen.size() == 4 and r._spreekt == "", "een tik, en het zegt het nog eens")
	_niet_afgekapt("fluisteren")
	await _eind()

## Tijdens het schrijven mag het ook: zo hoort het kind welk woord er op het bord moet.
func test_fluisteren_tijdens_het_schrijven() -> void:
	await _plek([])
	await _doe(r.fluister.bind("ranaa", "nabil"))
	stemmen.clear()
	schrijft = false
	_los(r.schrijf.bind("raa", "los", "pijlen"))
	await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "het tekenvlak")
	r._op_dier("nabil")
	await _wacht(func() -> bool: return stemmen.size() == 2, "zijn naam nog eens")
	gelijk(stemmen, ["ar/stuk_ra", "ar/stuk_naa"], "ra… naa")
	await _eind()

## Het kind tikt op Nabil terwijl Stip praat: hij wacht tot ze klaar is, en dan zegt hij zijn laatste zin nog eens.
func test_een_tik_terwijl_stip_praat() -> void:
	await _plek([])
	await _doe(r.zeg.bind("nabil_kan_niet_weg"))
	stemmen.clear()
	_los(r.zeg.bind(["dat_is_nabil"]))
	await _wacht(func() -> bool: return r._spreekt == "dat_is_nabil", "Stip praat")
	_tik_op("dier:nabil")
	await _wacht(func() -> bool: return stemmen.size() == 2, "Nabil")
	gelijk(stemmen, ["nl/dat_is_nabil", "nl/nabil_kan_niet_weg"], "om de beurt")
	await _eind()

## Weg terwijl er iemand groet, fluistert of praat: het houdt op, en er gaat niets stuk.
func test_weg_terwijl_er_iemand_praat() -> void:
	for f: Callable in [func() -> void: await r.groet("nabil", "laa"), func() -> void: await r.fluister("naar", "sloep"), func() -> void: await r.zeg("nabil_laarzen")]:
		await _plek([])
		_los(f)
		await _wacht(func() -> bool: return r._spreekt != "", "er praat iemand")
		await _s(0.2)
		for i in 2: h.terug()
		await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
		stemmen.clear()
		await _s(3.0)
		gelijk(stemmen, [], "bij de deur is het stil")
		await _eind()

## Het kind tikt op een ding dat een letter is. Voor die er helemaal staat gaat het verhaal verder, en is hij alweer weg: dat geeft geen motorfout.
func test_een_letter_die_al_weg_is() -> void:
	await _plek([])
	var kwam := []
	_los(func() -> void: kwam.append(await r.verschijn("baa", "sloep", true)))
	await _wacht(func() -> bool: return is_instance_valid(r.figuur), "Baa komt uit de sloep")
	r.weg_met_figuur()
	await _wacht(func() -> bool: return not kwam.is_empty(), "het wachten houdt op")
	gelijk(kwam, [null], "er is geen letter meer")
	await _eind()
