# SPDX-License-Identifier: GPL-3.0-or-later
extends Roepproef
## Hoe het na elkaar klinkt, in echte tijd: er zit een adem tussen de naam van een letter en zijn klank, en wat bijna uit is wordt niet afgekapt.

## Hoe lang het stil is tussen het eind van de ene opname en het begin van de volgende, in tellen van het spel.
func _rust_na(id: String, daarna: String) -> float: return float(zei[daarna][0]) - float(zei[id][0]) - (load("res://stem/%s.ogg" % id) as AudioStream).get_length()

## "Noen. n." Zonder adem hoor je "noen-n", en dan is de naam hetzelfde als wat hij zegt.
func test_de_naam_en_dan_zijn_klank() -> void:
	for l: String in ["baa", "alif", "noen", "raa"]:
		await _plek([])
		await _doe(r.naam_en_klank.bind(l))
		gelijk(stemmen, ["ar/naam_" + l, "ar/klank_" + l], l)
		waar(_rust_na("ar/naam_" + l, "ar/klank_" + l) > 0.13, "%s: %.2f s adem" % [l, _rust_na("ar/naam_" + l, "ar/klank_" + l)])
		await _eind()

## Een letter zegt wat hij hier zegt, en dan begint Stip.
func test_een_klank_en_dan_een_zin() -> void:
	await _plek([])
	await _doe(func() -> void:
		await r.klank("klank_noen")
		await r.zeg("hallo_nabil"))
	waar(_rust_na("ar/klank_noen", "nl/hallo_nabil") > 0.13, "%.2f s adem" % _rust_na("ar/klank_noen", "nl/hallo_nabil"))
	await _eind()

## Het kind zet het lichtje vlug, en het landt als Stip er nog om vraagt. Is ze bijna uit, dan maakt ze haar zin eerst af; anders gaat het nieuwe meteen voor.
func test_het_laatste_woord_mag_nog_uit() -> void:
	var lang := (load("res://stem/nl/en_zijn_lichtje.ogg") as AudioStream).get_length()
	for nog: float in [0.15, 0.7]:
		await _plek([])
		_vaart(1.0)
		_los(r.zeg.bind("en_zijn_lichtje"))
		await _wacht(func() -> bool: return Geluid._id != "" and Geluid.stem_duur() < nog, "ze is al een eind op weg")
		await _doe(r.zeg_nu.bind("stip"))
		var rust := _rust_na("nl/en_zijn_lichtje", "nl/stip")
		waar(rust > -0.05 if nog < Regie.STAART_S else rust < -0.4, "%.2f s voor het eind van de %.2f: %.2f s ertussen" % [nog, lang, rust])
		await _eind()

## Een letter die zijn naam zegt wordt nooit half afgekapt, ook niet als hij net begon.
func test_een_letter_mag_altijd_uit() -> void:
	await _plek([])
	_vaart(1.0)
	_los(r.klank.bind("naam_baa"))
	await _wacht(func() -> bool: return Geluid._id == "ar/naam_baa" and Geluid.stem_duur() < 0.6, "hij is begonnen")
	await _doe(r.zeg_nu.bind("en_zijn_lichtje"))
	gelijk(stemmen, ["ar/naam_baa", "nl/en_zijn_lichtje"], "om de beurt")
	waar(_rust_na("ar/naam_baa", "nl/en_zijn_lichtje") > -0.05, "eerst zijn hele naam: %.2f" % _rust_na("ar/naam_baa", "nl/en_zijn_lichtje"))
	await _eind()

## Wil het verhaal intussen nog iets anders zeggen, dan telt alleen het laatste.
func test_twee_keer_iets_nieuws() -> void:
	await _plek([])
	_vaart(1.0)
	_los(r.klank.bind("naam_baa"))
	await _wacht(func() -> bool: return Geluid._id == "ar/naam_baa" and Geluid.stem_duur() < 0.6, "hij is begonnen")
	_los(r.zeg_nu.bind("en_zijn_lichtje"))
	await _doe(r.zeg_nu.bind("stip"))
	gelijk(stemmen, ["ar/naam_baa", "nl/stip"], "alleen het laatste")
	await _eind()

## Een tik op een ding dat fluistert: het maakt eerst zijn eigen grapje af, en dat klinkt nog even na. Dan pas hoor je zijn woord. Tot dan staat in de balk nog wie er het laatst praatte,
## met wat die zei: anders lijkt het of het fornuis zegt "Niet van de leuning!"
func test_eerst_het_grapje_dan_fluisteren() -> void:
	await _plek([])
	r.praten.fluisteraars["sloep"] = "naar"
	r.paneel.zeg("nabil", "blij", "Ik kan niet weg.")
	var naast := {}                                          # wat er in de ballon staat zolang de sloep ernaast staat
	var klonk := {}
	var hoor := func(naam: String, _db: float) -> void: klonk[naam] = tijd
	Geluid.begint.connect(hoor)
	_vaart(1.0)
	_tik_op("sloep")
	var bezig := [0.0]                                       # tot dan was het nog met zijn grapje bezig
	await _wacht(func() -> bool:
		if r.wereld.ding("sloep")["bezig"]: bezig[0] = tijd
		if r.paneel.hoofd._ding != null: naast[r.paneel.tekst()] = true
		return klonk.has("stem/ar/stuk_naa"), "het fluistert")
	Geluid.begint.disconnect(hoor)
	gelijk(naast.keys(), ["naa…"], "dit staat er naast de sloep")
	waar(bezig[0] > 0.0 and klonk.get("stem/ar/stuk_naa", 0.0) - bezig[0] > 0.25, "%.2f s na het grapje: %s" % [klonk.get("stem/ar/stuk_naa", 0.0) - bezig[0], klonk])
	await _eind()
