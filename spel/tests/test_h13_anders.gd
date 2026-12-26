# SPDX-License-Identifier: GPL-3.0-or-later
extends H13proef
## De tabel "Als het anders loopt" bij hoofdstukje 13 in docs/VERHAAL-3.md.

## Een oor dat steeds de laatste hoort van wat er mag: bij de bootjes dus Waaw.
class Eigenwijs extends "res://tests/nep_oor.gd":
	func beurt(verwacht: PackedStringArray, s: float) -> Dictionary:
		var uit := await super(verwacht, s)
		return uit.merged({"wie": verwacht[-1]}, true)

func _voor(wat: String, wie: String) -> bool: return zinnen.has(wat) and zinnen.has(wie) and zinnen.find(wat) < zinnen.find(wie)

## Roept het kind eerst Waaw, dan komt die eerst, en vraagt Stip daarna gewoon om Jaa. Op het bord van de haan komen ze toch van voren naar achteren.
func test_waaw_eerst() -> void:
	_met_microfoon("goed")
	var r := await _na("haan")
	Oor.set_script(Eigenwijs)
	if await _wacht(func() -> bool: return r.is_af("waaw"), "Waaw komt"):
		waar(not r.is_af("jaa"), "en Jaa wacht nog op zee")
		await _wacht(func() -> bool: return r._wacht["soort"] == "roep" and r._wacht["wat"] == "jaa", "nu Jaa nog")
		gelijk(r.paneel.tekst(), Zinnen.tekst("twee_letters_van_zijn_bord"), "de vraag staat er nog")
		var fouten := {}
		await _wacht(func() -> bool:
			for g: String in gevaar(r): fouten[g] = true
			return r.is_af("laden"), "en dan wordt er uitgeladen")
		gelijk(fouten.keys(), [], "eerst Jaa, dan Waaw")
		gelijk([_naam("mand"), r.wereld.dier("nabil") != null], ["mand", true], "de mand en Nabil staan aan wal")
	await _eind()

## Een tik op de dadelkraam of op de pan voor het zover is: "grrr", of "sss". Straks.
func test_te_vroeg() -> void:
	var r := await _na("begin")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "dier:haan", "het verhaal wacht op de haan"):
		_tik_op("doek")
		await _wacht(func() -> bool: return _naam("doek").begins_with("doek#beweegt"), "grrr")
		_tik_op("pan")
		await _wacht(func() -> bool: return _naam("pan").begins_with("pan#sis"), "sss")
		waar(not r.is_af("masker") and not r.is_af("pan"), "er begint nog niets")
	await _eind()

## Begint het bij de pan, dan gaan bij de luipaard ook de luiken van de viskraam weer dicht, tot er dadels staat. De vis ligt er dan nog.
func test_de_pan_eerst() -> void:
	_met_microfoon("goed")
	var r := await _na("samak", true)
	await _uitgepraat()
	gelijk([zinnen[-1], _naam("luik"), _naam("viskist"), r.wereld.dier("nabil")], ["haan_wat_verkopen_we", "luik#open", "viskist#0", null], "na de vis vraagt de haan het nog eens")
	await _tikt("doek")
	await _wacht(func() -> bool: return "haan_verse_luipaard" in zinnen and _naam("luik") == "luik#dicht", "een luipaard: klap, dicht")
	await _wacht(func() -> bool:
		if is_instance_valid(r.vlak) and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
		return r.is_af("dadels"), "dadels")
	gelijk([_naam("luik"), _naam("luik_dadel"), _naam("viskist")], ["luik#open", "luik_dadel#open", "viskist#0"], "alles is weer open")
	await _wacht(func() -> bool: return r.wereld.dier("haan") != null and r.wereld.dier("haan").houding == "borst", "en de haan zet zijn borst op")
	await _eind()

## Roept het bij het deksel *nee*, dan is dat een stem: het deksel zegt zacht laa, en wacht nog een keer.
func test_nee_in_plaats_van_laa() -> void:
	_met_microfoon("stem")
	var r := await _na("dag")
	await _tikt("doek")
	if await _wacht(func() -> bool: return is_instance_valid(r.bord) and r.bord.woord == "laa" and r._wacht["soort"] == "roep", "het deksel wacht op laa"):
		await _wacht(func() -> bool: return "ar/stuk_laa" in stemmen, "het deksel zegt laa…")
		await _wacht(func() -> bool: return "haan_verse_nee" in zinnen, "en de tweede keer telt het")
		waar(Oor.gevraagd.filter(func(q: Array) -> bool: return q == ["woord_laa"]).size() == 2, "twee keer gevraagd: %s" % [Oor.gevraagd])
	await _eind()

## Wie bij een tik die er vanzelf komt niets doet, mist niets: de haan, het luik, en op het eind weer de haan en de mand.
func test_wie_niets_doet() -> void:
	var r := await _na("begin")
	await _wacht(func() -> bool: return "haan_is_het_al_dag" in zinnen, "de haan begint zelf")
	await _eind()
	r = await _na("jawm")
	await _wacht(func() -> bool: return _naam("luik") == "luik#open", "het luik gaat vanzelf open")
	await _eind()
	r = await _na("samak")
	await _wacht(func() -> bool: return "groet:haan:tamr" in zinnen, "de haan roept vanzelf")
	await _wacht(func() -> bool: return "maa_dat_is_wat" in zinnen and r._stap in ["mand", "klaar"], "en de mand gaat vanzelf open")
	await _eind()
