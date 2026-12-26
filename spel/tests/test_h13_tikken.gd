# SPDX-License-Identifier: GPL-3.0-or-later
extends H13proef
## De tabel "Waar je op kunt tikken" van hoofdstukje 13 uit VERHAAL-3.md, en wat er vrij is terwijl het verhaal wacht.

## Tikt, en geeft wat er daarna gezegd wordt.
func _zegt_bij(wat: String) -> Array:
	zinnen.clear()
	_tik_op(wat)
	await _s(3.0)
	await _uitgepraat()
	return zinnen.duplicate()

func _wacht_op(wat: String) -> bool: return await _wacht(func() -> bool: return h.regie.wachten.wacht_nu and h.regie._wacht == {"soort": "tik", "wat": wat}, "het verhaal wacht op %s" % wat) and await _uitgepraat()

## Voor het dag is: een luik met twee ogen, een zonnescherm dat niets doet, borden die slapen, en de mand die bromt.
func test_voor_het_dag_is() -> void:
	var r := await _na("laden")
	if await _wacht_op("doek"):
		gelijk(r._opschriften["haan"].standen, ["goud", "kaal", "dof"], "Jaa en Waaw zijn wakker. Het rondje op Waaw staat er nog niet: dat schrijft het kind")
		_tik_op("luik")
		await _wacht(func() -> bool: return _naam("luik") == "luik#kier", "twee ogen op een kier")
		await _wacht(func() -> bool: return "die_wachten_op_de_haan" in zinnen, "Die wachten op de haan")
		await _wacht(func() -> bool: return _naam("luik") == "luik#dicht", "en weer dicht")
		_tik_op("scherm_dadel")
		await _s(0.4)
		gelijk(_naam("scherm_dadel"), "scherm_dadel#op", "het zonnescherm slaapt nog")
		gelijk(await _zegt_bij("mand"), [], "de mand bromt alleen")
		gelijk(await _zegt_bij("viskraambord"), ["die_slapen_nog"], "het bord van de viskraam")
		_tik_op("pan")
		await _wacht(func() -> bool: return _naam("pan").begins_with("pan#sis"), "sss")
		waar(not Staat.is_thuis("sien") and not r.is_af("masker"), "en het verhaal wacht gewoon")
	await _eind()

## Is het dag, dan rolt het zonnescherm op en weer uit. De mand zegt maa, en blijft dicht.
func test_overdag() -> void:
	var r := await _na("dag")
	if await _wacht_op("doek"):
		_tik_op("scherm_dadel")
		await _wacht(func() -> bool: return _naam("scherm_dadel") == "scherm_dadel#op", "het zonnescherm rolt op")
		await _wacht(func() -> bool: return _naam("scherm_dadel") == "scherm_dadel#uit", "en weer uit")
		for keer in 2: gelijk(await _zegt_bij("mand"), ["woord_maa"], "de mand zegt het elke keer (%d)" % keer)
		gelijk(_naam("mand"), "mand", "en blijft dicht")
		waar(r.wereld._niet_thuis("luik"), "het luik is open: daar gluurt niemand meer")
		zinnen.clear()
		_tik_op("dier:haan")
		await _wacht(func() -> bool: return "kraai" in r.wereld.dier("haan").beeld(), "de haan kraait ook zomaar")
		await _wacht(func() -> bool: return not "kraai" in r.wereld.dier("haan").beeld() and not "kraait" in r.wereld.dier("haan").beeld(), "en is er weer mee klaar")
		gelijk([zinnen, r._stap], [[], "luipaard"], "er wordt niets bij gezegd, en het verhaal wacht")
		_tik_op("haanbord")
		await _wacht(func() -> bool: return is_instance_valid(r.bord) and r.bord.woord == "jawm", "het bord van de haan komt naar je toe")
		await _wacht(func() -> bool: return "ar/woord_jawm" in stemmen, "en leest zichzelf voor")
	await _eind()

## Na stap 6: het kind kiest nog eens, zo vaak als het wil. Bij een luipaard gaan de luiken dicht, en even later hupt het tweede lichtje er vanzelf weer bij.
func test_het_bord_van_de_dadelkraam() -> void:
	var r := await _na("dadels")
	for keer in 2:
		if not await _wacht_op("pan"): break
		_tik_op("dadelkraambord")
		await _wacht(func() -> bool: return is_instance_valid(r.bord) and r.bord.woord == "tamr", "het bord komt naar je toe")
		if not await _zet_lichtjes(1): break
		await _wacht(func() -> bool: return r._spreekt == "haan_verse_luipaard", "Luipaard!")
		await _wacht(func() -> bool: return _naam("luik") == "luik#dicht" and _naam("luik_dadel") == "luik_dadel#dicht", "klap, klap")
		gelijk(r._opschriften["dadelkraam"].woord, "namir", "ook op het bord in de plek")
		await _wacht(func() -> bool: return r._opschriften["dadelkraam"].woord == "tamr" and _naam("luik") == "luik#open" and _naam("luik_dadel") == "luik_dadel#open", "en vanzelf weer dadels")
		gelijk(gevaar(r), [], "met niets geks ertussen")
	if await _wacht_op("pan"):
		_tik_op("dadelkraambord")
		await _zet_lichtjes(2)
		await _wacht(func() -> bool: return r.bord == null and r._spreekt == "" and r.vlak == null, "met twee lichtjes staat er gewoon weer dadels")
		gelijk(r._opschriften["dadelkraam"].woord, "tamr", "dadels")
		waar(not r.is_af("pan"), "en het verhaal wacht nog steeds op de pan")
	await _eind()

## Gaat het verhaal verder, dan staat er meteen weer dadels, en is alles open.
func test_het_verhaal_gaat_voor() -> void:
	_met_microfoon("goed")
	var r := await _na("dadels")
	if await _wacht_op("pan"):
		_tik_op("dadelkraambord")
		await _zet_lichtjes(1)
		await _wacht(func() -> bool: return _naam("huisluiken") == "huisluiken#dicht", "alles is dicht")
		_tik_op("pan")
		await _wacht(func() -> bool: return r._stap == "pan" and not r.wachten.wacht_nu, "Sien is aan de beurt")
		await _wacht(func() -> bool: return r._opschriften["dadelkraam"].woord == "tamr" and _naam("luik") == "luik#open", "en er staat weer dadels")
	await _eind()

## Tikt het kind op het bord en doet het verder niets, dan gaat het na een poosje vanzelf weg.
func test_doet_het_kind_niets() -> void:
	var r := await _na("dadels")
	if await _wacht_op("pan"):
		_tik_op("dadelkraambord")
		await _wacht(func() -> bool: return is_instance_valid(r.vlak), "de lichtjes zweven")
		await _wacht(func() -> bool: return r.vlak == null and r.bord == null, "en gaan weer weg")
		gelijk([r._opschriften["dadelkraam"].woord, _naam("luik")], ["tamr", "luik#open"], "met dadels op het bord")
	await _eind()

## Na stap 8 zwiept er een staart uit de kist.
func test_de_vissen() -> void:
	var r := await _na("samak", true)
	if await _wacht_op("doek"):
		_tik_op("viskist")
		await _wacht(func() -> bool: return _naam("viskist") in ["viskist#1", "viskist#2"], "flap")
		waar(r.wereld.ding("viskist")["s"].visible, "en ze liggen er nog")
	await _eind()

## Moenier zegt "mmm", en het verhaal wacht op een tik op hem of op zijn plankje. Doet het kind niets, dan kijkt hij vanzelf op. Daarna zegt Stip bij een tik zijn naam, en bij nog een tik hangt zijn bordje er.
func test_wie_er_mmm_zegt() -> void:
	for wat: String in ["kraamplankje", ""]:
		_met_microfoon("goed")
		var r := await _na("laden")
		gelijk(_naam("moenier"), "niets", "eerst is hij er niet")
		if await _wacht_op("doek"): _tik_op("doek")
		await _wacht(func() -> bool: return r._stap == "masker" and r.wachten.wacht_nu and _naam("moenier") != "niets" and "wie_zegt_daar_mmm" in zinnen, "wie zegt daar mmm?")
		waar(_naam("moenier").begins_with("moenier#kauwt"), "hij zit te eten: %s" % _naam("moenier"))
		if wat != "":
			gelijk(r._hints, ["hint_bij_de_kramen", "hint_bij_de_grijze_muis"], "de hints")
			_tik_op(wat)
		await _wacht(func() -> bool: return "dat_is_moenier" in zinnen, "Dat is Moenier (%s)" % wat)
		await _wacht(func() -> bool: return is_instance_valid(r.figuur) and r.figuur.letter == "miem", "en daar is Miem")
		await _eind()
	var r := await _na("dadels")
	if await _wacht_op("pan"):
		gelijk(_naam("moenier").get_slice("#", 0), "moenier", "hij zit er nog")
		gelijk(await _zegt_bij("moenier"), ["moenier_naam"], "Moenier!")
		_tik_op("moenier")
		await _wacht(func() -> bool: return r.naambord.hangt() and r.naambord.bordje.woord == "moenier", "zijn bordje")
		await _wacht(func() -> bool: return not r.naambord.hangt(), "en dat gaat vanzelf weer weg")
		zinnen.clear()
		_tik(r.wereld.get_global_transform() * r.wereld.op_scherm(Vector2(115, 80)))
		await _wacht(func() -> bool: return "dana_naam" in zinnen, "en ver weg op het water springt Dana")
	await _eind()
