# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Er klinkt er een tegelijk: tikt het kind net voor iemand iets gaat zeggen, dan wachten ze op elkaar. En weg is weg.

func _slot() -> bool:
	await _begin({"kent_stip": true})
	_leg_duim(DUIM)
	Staat.gegevens["thuis"] = ["baa", "alif"]
	_vaart(1.0)
	h.ga("kijkje", {"zin": "wie_staat_daar", "straks": ""})
	return await _wacht(func() -> bool: return h.naam == "kijkje" and not h._wisselt, "het slotscherm")

func _heel(wat: String) -> void: gelijk(stemmen.filter(func(s: String) -> bool: return s.ends_with("afgekapt")), [], "%s: niemand wordt afgekapt in %s" % [wat, stemmen])

## Een speldje, meteen als het slotscherm opengaat: "Hé. Wie staat daar?" klinkt daarna gewoon.
func test_een_speldje_meteen_op_het_slotscherm() -> void:
	if await _slot():
		await _s(0.2)
		_tik_midden(h.scherm._paneel.vakje("speld/baa"))
		await _wacht(func() -> bool: return h.scherm._letters.size() == 2, "de letters")
		_heel("het slotscherm gaat open")
	await _eind()

## Weg terwijl een letter zijn naam zegt: zijn klank komt er dan niet meer achteraan.
func test_weg_terwijl_een_letter_zijn_naam_zegt() -> void:
	if await _slot() and await _wacht(func() -> bool: return "nl/wie_staat_daar" in stemmen, "Stip is uitgesproken"):
		_tik_midden(h.scherm._paneel.vakje("speld/baa"))
		_tik_midden(h.scherm._paneel._deur)
		await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
		await _s(1.0)
		gelijk(stemmen, ["nl/wie_staat_daar", "ar/naam_baa"], "bij de deur is het stil")
	await _eind()

## Het kind schreef de letter net, en hij springt in het bord. Dan tikt het op het bord, of op een speldje.
func test_een_tik_terwijl_de_letter_in_het_bord_springt() -> void:
	for q: Array in [["bord_alif", "bord", "nl/bord_wil_nog_een_baa-1"], ["bord_lezen", "speldje", "nl/baab_dat_is_een_deur-1"]]:
		await _vanaf("alif")
		if await _tot(q[0], "schrijf"):
			var r: Regie = h.regie
			await _wacht(func() -> bool:
				if r.vlak != null and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
				return r._wacht["soort"] == "" and r._spreekt == "", "de letter staat er")
			_vaart(1.0)
			if q[1] == "bord": await _s(0.3)
			else: await _wacht(func() -> bool: return r.vlak == null, "hij is terug in het bord")      # nu zegt het bord zo het hele woord
			stemmen.clear()
			if q[1] == "bord": _tik(r.bord.vak(0).get_center())
			else: _tik_midden(r.paneel.vakje("speld/alif"))
			if q[1] == "bord": await _wacht(func() -> bool: return "nl/alif_maakt_van_ba-1" in stemmen, "eerst wat Alif doet")      # dat hele moment duurt, met de hand erbij, een kwart minuut: wacht in twee stappen
			await _wacht(func() -> bool: return q[2] in stemmen, q[2])
			_heel(q[0])
		await _eind()

## Een traag toestel (vijf beelden per tel) draait terwijl de balk nog in beeld schuift.
func test_een_traag_toestel_draait() -> void:
	await _begin({"kent_stip": true}, Vector2i(540, 720))
	h.speel(1)
	if await _tot("film_ochtend") and await _wacht(func() -> bool: return not h.regie.leg_anders.is_valid(), "de film is uit"):
		var r: Regie = h.regie
		_vaart(1.0)
		_vp.size = Vector2i(480, 640)
		var tot := tijd + 2.5
		while tijd < tot:
			OS.delay_msec(200)
			await _beeld()
		var ligt := r.paneel.position
		r._leg()
		gelijk(ligt, r.paneel.position, "de balk ligt goed")
	await _eind()

## Weg precies als de film uit is en de balk in beeld schuift: dat geeft geen fout.
func test_weg_als_de_balk_komt() -> void:
	await _begin({"kent_stip": true})
	h.speel(1)
	if await _tot("film_ochtend"):
		var r: Regie = h.regie
		await _wacht(func() -> bool: return not r.leg_anders.is_valid(), "de film is uit")
		_vaart(1.0)
		for i in 2: h.terug()
		await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
		await _s(1.0)
	await _eind()
