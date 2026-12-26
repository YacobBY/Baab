# SPDX-License-Identifier: GPL-3.0-or-later
extends H13proef
## Midden in hoofdstukje 13 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog: de bootjes, de luiken, de borden, en wie er was.

## Het pijltje terug, het spel dicht, en later verder waar het was.
func _weg_en_terug() -> Regie:
	for i in 2:
		_tik_midden(h.regie.paneel._deur)
		await _s(0.4)
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	zinnen.clear()
	h.speel(13)
	await _wacht(func() -> bool: return h.naam == "wereld" and h.regie != null and h.regie.paneel != null and not h._wisselt, "weer binnen")
	return h.regie

## Het verhaal wacht op een tik, en het kind gaat weg. Terug doet het dat nog, en klinkt eerst nog eens waar het verhaal was.
func test_weg_bij_een_tik() -> void:
	for q: Array in [["begin", false, "dier:haan", "waar_is_de_haan", "haan"], ["laden", false, "doek", "daar_gromt_iets", "grom"], ["grom", false, "moenier", "wie_zegt_daar_mmm", "masker"], ["dag", false, "doek", "haan_wat_verkopen_we", "luipaard"], ["dadels", false, "pan", "hoor_je_die_pan", "pan"]]:
		var r := await _na(q[0], q[1])
		if await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": q[2]} and h.regie._spreekt == "", "het verhaal wacht op %s" % q[2]):
			r = await _weg_en_terug()
			await _wacht(func() -> bool: return q[3] in zinnen, "het klinkt nog eens: %s" % q[3])
			await _tikt(q[2])
			await _wacht(func() -> bool: return r._stap == q[4] and not r.wachten.wacht_nu, "en het gaat verder met %s" % q[4])
		await _eind()

## Midden in een stuk: tussen twee bootjes, met een luipaard op het bord, en terwijl het bord van de dadelkraam vrij is en er even luipaard staat.
func test_weg_midden_in_een_stuk() -> void:
	_met_microfoon("goed")
	var r := await _na("haan")
	if await _wacht(func() -> bool: return r.is_af("jaa"), "Jaa vaart"):
		r = await _weg_en_terug()
		await _wacht(func() -> bool: return r._wacht["soort"] == "roep", "Stip vraagt om de andere")
		gelijk([r._wacht["wat"], _zie(r)[8]], ["waaw", 1], "Jaa ligt aan de kade, en Waaw wacht nog")
	await _eind()
	r = await _na("nee")
	if await _zet_lichtjes(1):
		await _wacht(func() -> bool: return r._spreekt == "haan_verse_luipaard", "Luipaard!")
		r = await _weg_en_terug()
		await _zet_lichtjes(2)
		await _wacht(func() -> bool: return r.vlak == null, "en dan staan er dadels")
	await _eind()
	# elke letter op een bord is bewaard, en ook de lichtjes die het kind koos
	for q: Array in [["rondje", false, "schrijf", "miem"], ["jawm_miem", false, "roep", "jawm"], ["twee", false, "roep", "tamr"], ["kaaf", true, "roep", "samak"]]:
		_met_microfoon("stil")
		r = await _na(q[0], q[1])
		await _wacht(func() -> bool: return r._wacht["soort"] in ["schrijf", "roep"], "het verhaal gaat verder na %s" % q[0])
		gelijk([r._wacht["soort"], r._wacht["wat"]], [q[2], q[3]], "na %s" % q[0])
		await _eind()
	r = await _na("dadels")
	if await _wacht(func() -> bool: return r._wacht["wat"] == "pan" and r._spreekt == "", "het verhaal wacht op de pan"):
		_tik_op("dadelkraambord")
		await _zet_lichtjes(1)
		await _wacht(func() -> bool: return r._opschriften["dadelkraam"].woord == "namir" and _naam("luik") == "luik#dicht", "even een luipaard")
		r = await _weg_en_terug()
		gelijk(_zie(r).slice(0, 1) + _zie(r).slice(6, 7), ["open", "تمر"], "terug staan er dadels, en is alles open")
	await _eind()
