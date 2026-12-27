# SPDX-License-Identifier: GPL-3.0-or-later
extends H35proef
## Het kind doet iets anders dan Stip vraagt ("Als het anders loopt" in VERHAAL-7.md, hoofdstukje 5).

func _glas_open(r: Regie) -> bool:
	if not await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft" and str(r._stap).begins_with("lucht"), "Stip vraagt een letter"): return false
	return await _uitgepraat()

## Op het glas zijn de andere drie ook goed: die letter komt thuis, en daarna vraagt Stip gewoon weer om Saad.
func test_achterstevoren() -> void:
	var r := await _na("mooi")
	for l: String in ["daad", "dhaa_dik", "taa_dik", "saad"]:
		if not await _glas_open(r): break
		gelijk(r._wacht["wat"], "saad", "ze vraagt nog steeds om Saad")
		_schrijf_zelf(r.vlak, l)
		await _wacht(func() -> bool: return r.is_af("lucht_" + l), "%s komt thuis" % l)
	await _wacht(func() -> bool: return "achtentwintig_bootjes" in zinnen, "achtentwintig binnen")
	gelijk(["saad", "taa_dik", "dhaa_dik", "daad"].filter(func(l: String) -> bool: return Lampkamer.boot(r, l) != null and Lampkamer.boot(r, l).wakker), ["saad", "taa_dik", "dhaa_dik", "daad"], "de vier van nu liggen in de haven")
	await _eind()

## Een letter van eerder schijnt ook even: hij komt kijken, zijn bootje knippert terug, en Stip vraagt de hare nog eens.
func test_een_letter_van_eerder() -> void:
	for l: String in ["sien", "baa"]:
		var r := await _na("mooi")
		if await _glas_open(r):
			zinnen.clear()
			var af: Array = r.reis.klaar.duplicate()
			_schrijf_zelf(r.vlak, l)
			await _wacht(func() -> bool: return "eerst_saad" in zinnen, "%s: Stip vraagt het nog eens" % l)
			waar("hoi_%s_kijken" % l in zinnen, "hoi: %s" % [zinnen])
			gelijk(r.reis.klaar, af, "%s: en er is nog niets veranderd" % l)
		await _eind()

## Saad en de dikke Taa zijn al binnen, en het kind vergeet het lichtje: dan blijft de letter staan, en vraagt Stip er een.
func test_zonder_lichtje() -> void:
	for q: Array in [["lucht_taa_dik", "dhaa_dik"], ["lucht_dhaa_dik", "daad"]]:
		var r := await _na(q[0])
		if await _glas_open(r):
			gelijk(r._wacht["wat"], q[1], "Stip vraagt %s" % q[1])
			zinnen.clear()
			_schrijf_zelf(r.vlak, q[1], 0.7, false)
			await _wacht(func() -> bool: return zinnen.any(func(z: String) -> bool: return z.ends_with("_nog_een_lichtje") or z == "en_zijn_lichtje"), "%s: nu nog een lichtje" % q[1])
			await _s(3.0)
			waar(is_instance_valid(r.vlak) and r.vlak._romp, "%s: hij blijft staan" % q[1])
			_schrijf(r.vlak)
			await _wacht(func() -> bool: return r.is_af("lucht_" + q[1]), "met zijn lichtje is het %s" % q[1])
		await _eind()

## Elke pot is goed, en geeft zijn eigen kleur.
func test_elke_kleur() -> void:
	for q: Array in [["verfpot_1", "rood"], ["verfpot_2", "geel"], ["verfpot_3", "blauw"]]:
		var r := await _na("leeuw")
		if await _wacht_op(r, "verfpot_1"):
			_tik_op(q[0])
			await _wacht(func() -> bool: return r.groot is EigenNaam, "het lege bord")
			if r.groot is EigenNaam:
				gelijk(r.groot.kleur, q[1], "met %s verf" % q[1])
				_krabbel(r.groot)
				await _s(0.4)
				_tik_midden(r.groot.get_node("toeter_klaar"))
				await _wacht(func() -> bool: return r.is_af("naam"), "klaar")
				waar(EigenNaam.is_er(), "en het is bewaard")
		await _eind()

## De leeuw zegt niets over wie niets zegt.
func test_wie_zijn_naam_niet_zegt() -> void:
	_met_microfoon("stil")
	var r := await _na("naam")
	await _wacht(func() -> bool: return r.is_af("anaa"), "de leeuw knikt net zo")
	gelijk(zinnen, ["leeuw_zo_zet_ik_hem_in_het_boek", "en_nu_hard_anaa"], "en verder zegt niemand iets")
	await _eind()
