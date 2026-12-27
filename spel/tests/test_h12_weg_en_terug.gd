# SPDX-License-Identifier: GPL-3.0-or-later
extends H12proef
## Midden in hoofdstukje 12 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog: het licht, het boek, de laars, de toeter, de trommel, de leeuw.

const LICHT := preload("res://plekken/leeszaal/zaallicht.gd")

## Het licht, en hoe alles erbij staat als het verhaal weer op het kind wacht. "" = er is er geen.
func _zie(r: Regie) -> Array:
	var er := func(ding: String) -> String: return _naam(ding).get_slice("#", 1) if r.wereld.ding(ding)["s"].visible and _naam(ding) != "niets" else ""
	return [LICHT._hier(r.wereld).stand, er.call("boek"), er.call("laars"), er.call("boeken"), er.call("toeter"), er.call("sok"), er.call("koektrommel"), er.call("gordijn"), er.call("nachtbord"), r.wereld.dier("leeuw").houding, r.wereld.dier("rana") != null]

func test_alles_staat_er_nog() -> void:
	for q: Array in [
			["kasten", "laars", ["aan", "goud", "0", "0", "", "", "0", "open", "nacht", "", false]],
			["rana", "toeter", ["aan", "goud", "", "om", "0", "", "0", "open", "nacht", "", true]],
			["leeg", "koektrommel", ["aan", "goud", "", "om", "0", "in", "0", "open", "nacht", "", true]],
			["bord", "gordijn", ["aan", "goud", "", "om", "0", "in", "licht", "open", "nachtlicht", "", true]],
			["nacht", "dier:leeuw", ["donker", "goud", "", "om", "0", "in", "licht", "dicht", "nachtlicht", "slaapt", true]],
			["briefje", "koektrommel", ["donker", "goud", "", "om", "0", "in", "licht", "dicht", "nachtlicht", "slaapt", true]]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": q[1]}, "het verhaal wacht op %s" % q[1]):
			gelijk(_zie(r), q[2], "na %s" % q[0])
			gelijk([r.wereld.ding("karretje")["s"].visible and _naam("karretje") != "niets", r.is_af("rana")], [r.is_af("rana"), r.is_af("rana")], "en de kar")
		await _eind()

## Het pijltje terug, het spel dicht, en later verder waar het was.
func _weg_en_terug() -> Regie:
	for i in 6:                                              # een keer om het te vragen, en een keer om te gaan. Gaat net het boekje open, dan vraagt de balk het nog eens
		if h.naam == "titel" or h._wisselt: break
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
	h.speel(NR)
	await _wacht(func() -> bool: return h.naam == "wereld" and h.regie != null and h.regie.paneel != null and not h._wisselt, "weer binnen")
	return h.regie

## Het verhaal wacht op een tik, en het kind gaat weg. Terug doet het dat nog, en klinkt eerst nog eens waar het verhaal was.
func test_weg_bij_een_tik() -> void:
	for q: Array in [["kasten", "laars", "overal_houten_steunen", "laars"], ["rana", "toeter", "rana_ik_heb_de_toeter_mee", "toeter"], ["leeg", "koektrommel", "dan_zetten_we_er_iets_op", "trommel"],
			["bord", "gordijn", "lajl_dat_is_nacht", "nacht"], ["nacht", "dier:leeuw", "en_ons_briefje_dan", "briefje"], ["briefje", "koektrommel", "rana_de_haan_op_de_markt", "deksel"]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": q[1]} and h.regie._spreekt == "", "het verhaal wacht op %s" % q[1]):
			r = await _weg_en_terug()
			await _wacht(func() -> bool: return q[2] in zinnen, "er klinkt nog eens waar het verhaal was")
			await _tikt(q[1])
			gelijk(r._stap, q[3], "en het gaat verder")
		await _eind()

## Midden in een stuk: terwijl het boek groot openligt, met de toeter in beeld, en als het net donker wordt.
func test_weg_midden_in_een_stuk() -> void:
	for q: Array in [["boek", "roep_je_letters_wakker", "licht"], ["toeter", "een_rondje_ga_eroverheen", "rondje"], ["bord", "leeuw_nacht_eindelijk", "nacht"]]:
		var r := await _na(q[0])
		if await _wacht(func() -> bool: return r._spreekt == q[1], q[1]):
			r = await _weg_en_terug()
			await _wacht(func() -> bool: return r._stap == q[2], "het gaat verder bij %s" % q[2])
			waar(not "een_leeuw_fluistert" in zinnen, "en niet weer vooraan")
			await _wacht(func() -> bool: return q[1] in zinnen or r.is_af(q[2]), "en het komt er weer")
		await _eind()

## Loopt het kind precies weg als jij in de zaal op je plek gezet wordt, dan is er geen zaal meer om iets aan te vragen: dan gebeurt er niets, en het beeld staat niet stil.
func test_net_weg_als_je_op_je_plek_gaat() -> void:
	var r := Regie.new()                                     # nergens: de zaal is al weg
	var v: RefCounted = load("res://verhaal/hoofdstuk12.gd").new()
	v.r = r
	waar(not r.op_plek(), "er is geen plek")
	v._blijf_staan(Vector2(100, 300))
	v._op_je_plek(Vector2(100, 300))
	r.free()
