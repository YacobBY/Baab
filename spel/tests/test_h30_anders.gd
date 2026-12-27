# SPDX-License-Identifier: GPL-3.0-or-later
extends H30proef
## Het kind doet iets anders dan Stip vraagt ("Als het anders loopt" in VERHAAL-6.md, hoofdstukje 5).

func _lucht_open(r: Regie) -> bool:
	if not await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft" and str(r._stap).begins_with("lucht"), "Stip vraagt een letter"): return false
	return await _uitgepraat()

## In de lucht zijn de andere drie ook goed: die letter komt thuis, en daarna vraagt Stip gewoon weer om de diepe Haa. Ook Ajn waar straks Ghajn komt.
func test_achterstevoren() -> void:
	var r := await _na("straal")
	r.wachten._breng = true
	for l: String in ["ajn", "ghajn", "qaaf", "haa_dik"]:
		if r.reis.plek != "kade": await _wacht(func() -> bool:
			r.wachten._breng = true
			return r.reis.plek == "kade", "naar de kade")
		if not await _lucht_open(r): break
		gelijk(r._wacht["wat"], "haa_dik", "ze vraagt nog steeds om de diepe Haa")
		_schrijf_zelf(r.vlak, l)
		await _wacht(func() -> bool: return r.is_af("lucht_" + l), "%s komt thuis" % l)
	await _wacht(func() -> bool: return "vierentwintig_bootjes_binnen" in zinnen, "vierentwintig bootjes binnen")
	gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker).size(), 4, "de vier van nu met hun letter op het zeil")
	await _eind()

## De lichte Haa, Chaa en Djiem zijn al thuis: ze komen even kijken, en Stip vraagt de hare nog eens.
func test_een_letter_die_al_thuis_is() -> void:
	for l: String in ["haa", "chaa", "djiem"]:
		var r := await _na("lucht_ajn" if _bewaard.has("lucht_ajn") else "straal")
		if r.reis.plek != "kade": await _wacht(func() -> bool:
			r.wachten._breng = true
			return r.reis.plek == "kade", "naar de kade")
		if await _lucht_open(r):
			var vraagt: String = {"haa_dik": "nu_haa_dik", "qaaf": "nu_qaaf", "ajn": "nu_ajn", "ghajn": "en_nu_ghajn"}[r._wacht["wat"]]
			zinnen.clear()
			var af: Array = r.reis.klaar.duplicate()
			_schrijf_zelf(r.vlak, l)
			await _wacht(func() -> bool: return vraagt in zinnen, "%s: Stip vraagt het nog eens" % l)
			waar("hoi_%s_kijken" % l in zinnen, "hoi: %s" % [zinnen])
			gelijk(r.reis.klaar, af, "%s: en er is nog niets veranderd" % l)
		await _eind()

## Ajn is al binnen, en Stip vraagt om Ghajn: schrijft het kind Ajn, dan blijft hij staan, en vraagt ze om zijn lichtje. Dat is dan genoeg.
func test_ajn_waar_ghajn_gevraagd_is() -> void:
	var r := await _na("lucht_ajn")
	if await _lucht_open(r):
		gelijk(r._wacht["wat"], "ghajn", "alleen Ghajn is nog buiten")
		zinnen.clear()
		_schrijf_zelf(r.vlak, "ghajn", 0.7, false)
		await _wacht(func() -> bool: return "hoi_ajn_nog_een_lichtje" in zinnen or "en_zijn_lichtje" in zinnen, "nu nog een lichtje")
		await _s(3.0)
		waar(is_instance_valid(r.vlak) and r.vlak._romp, "hij blijft staan")
		_schrijf(r.vlak)
		await _wacht(func() -> bool: return r.is_af("lucht_ghajn"), "met zijn lichtje is het Ghajn")
	await _eind()

func test_te_klein() -> void:
	var r := await _na("lucht_haa_dik")
	if await _lucht_open(r):
		zinnen.clear()
		_schrijf_zelf(r.vlak, "qaaf", 0.09)
		await _wacht(func() -> bool: return "groter_zo_groot_als_de_lucht" in zinnen, "groter")
		gelijk(r.is_af("lucht_qaaf"), false, "en het kind mag gewoon nog eens")
	await _eind()

## Een van de twee an-streepjes: Stip vraagt om het tweede. Komt dat niet, dan zegt het bord "ba", en springt het er zelf bij.
func test_een_streepje_op_je_eigen_bord() -> void:
	_met_microfoon("goed")
	var r := await _na("verf")
	var an: String = Schrijver.KLINKERS["anstreepjes"]
	await _wacht(func() -> bool:
		if is_instance_valid(r.vlak) and r.vlak.teken != an: _schrijf(r.vlak)
		return is_instance_valid(r.vlak) and r.vlak.teken == an and r.vlak._fase == "schrijft", "de twee streepjes")
	await _uitgepraat()
	zinnen.clear()
	var v := r.vlak
	var l: PackedVector2Array = v._op_vlak() * Schrijver.romp(an)[0]
	_pen_neer(v, l[0])
	for p in l: _pen_naar(v, p)
	_pen_op(v)
	await _wacht(func() -> bool: return "nog_een_streepje_erbij" in zinnen, "nog een streepje erbij")
	await _wacht(func() -> bool: return "stuk_ba" in zinnen, "het bord zegt wat er staat: %s" % [zinnen])
	await _wacht(func() -> bool:
		if is_instance_valid(r.vlak) and r.vlak.teken != an: _schrijf(r.vlak)
		return r.is_af("plank"), "en het bord komt af")
	gelijk(zinnen.count("nog_een_streepje_erbij"), 1, "ze vroeg het een keer")
	await _eind()

## Elke pot is goed, en geeft zijn eigen kleur: aan de kwast, en straks aan het licht.
func test_elke_kleur() -> void:
	for kleur: String in ["rood", "geel", "blauw"]:
		var r := await _na("welkom")
		if await _wacht(func() -> bool: return r._wacht["soort"] == "tik", "drie potten"):
			await _s(0.6)
			_tik_op("verfpot6_" + kleur)
			await _wacht(func() -> bool: return r.is_af("verf"), "gekozen")
			gelijk(["rood", "geel", "blauw"].filter(func(p: String) -> bool: return _beeld_van("verfpot6_" + p) == "verfpot6_" + p), [kleur], "alleen die pot staat er nog")
			if await _tot("plank", "schrijf"): gelijk(r.vlak.kwast, EigenBord.KLEUR[kleur], "en daar schildert het kind mee")
		await _eind()
