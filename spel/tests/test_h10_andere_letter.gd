# SPDX-License-Identifier: GPL-3.0-or-later
extends H10proef
## Het kind schrijft iets anders dan Stip vraagt ("Als het anders loopt" in VERHAAL-2.md, hoofdstukje 5).

## In de lucht zijn de andere drie ook goed: die letter komt thuis, en daarna vraagt Stip gewoon weer om Taa.
func test_achterstevoren() -> void:
	var r := await _na("vuurtje")
	for l: String in ["jaa", "daal", "waaw", "taa"]:
		if not await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "Stip vraagt een letter"): break
		await _uitgepraat()
		gelijk([r._wacht["wat"], zinnen.filter(func(z: String) -> bool: return z in ["eerst_taa", "nu_waaw", "nu_daal", "en_yaras_letter"])], ["taa", ["eerst_taa"]], "ze vraagt nog steeds om Taa")
		zinnen.clear()
		_schrijf_zelf(r.vlak, l)
		await _wacht(func() -> bool: return r.is_af("lucht_" + l), "%s komt thuis" % l)
	await _wacht(func() -> bool: return "acht_bootjes_binnen" in zinnen, "acht bootjes binnen")
	gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker).size(), 8, "met hun letter op het zeil")
	await _eind()

## Een letter van verhaal 1 is al thuis: hij komt even kijken, en Stip vraagt de hare nog eens.
func test_een_letter_van_verhaal_1() -> void:
	var r := await _na("vuurtje")
	if await _tot("lucht_taa", "schrijf") and await _uitgepraat():
		zinnen.clear()
		_schrijf_zelf(r.vlak, "noen")
		await _wacht(func() -> bool: return "eerst_taa" in zinnen, "Stip vraagt het nog eens")
		waar("hoi_noen_kijken" in zinnen and not r.is_af("lucht_noen"), "hoi Noen: %s" % [zinnen])
		gelijk(r.reis.klaar.filter(func(s: String) -> bool: return s.begins_with("lucht_")), [], "en er is nog niets veranderd")
	await _eind()

## Kiest het kind eerst vuur, dan brandt het vuurtje, zit Alif op de rand, en vraagt Stip om licht. Aan het eind is er allebei, en vraagt Yara niets meer.
func test_eerst_vuur_dan_licht() -> void:
	var r := await _na("wens")
	if await _tot("gat", "schrijf") and await _uitgepraat():
		_streek_op_zijn_plek(r.vlak, "alif_eind")
		await _wacht(func() -> bool: return r.is_af("vuur"), "vuur")
		waar("tuinman_vuur_komt_eraan" in zinnen, "de tuinman maakt het: %s" % [zinnen])
		gelijk([r.is_af("licht"), str(r.wereld.ding("kring")["naam"]).begins_with("kring#vuur"), r.wereld.ding("lantaarn")["naam"]], [false, true, "lantaarn#uit"], "het vuurtje brandt, en de lantaarn nog niet")
		if await _tot("gat_licht", "schrijf") and await _uitgepraat():
			waar("en_nu_nog_licht" in zinnen, "en nu nog licht")
			gelijk(r.tuinwerk("gat")._bij_het_gat.keys(), ["alif"], "Alif zit op de rand")
			gelijk(r.tuinwerk("gat")._plaatjes.keys(), ["waaw"], "alleen het plaatje van de lantaarn hangt er nog")
			await _wacht(func() -> bool:
				if is_instance_valid(r.vlak): _schrijf(r.vlak)
				return r.is_af("licht"), "licht")
			await _wacht(func() -> bool: return r.is_af("lantaarn"), "allebei")
			waar(not "yara_en_mijn_vuurtje" in zinnen, "Yara heeft haar vuurtje al")
	await _eind()

## Op de lantaarn passen alleen Alif en Waaw. Een andere komt kijken, en Stip zegt waar het bord op wacht.
func test_een_andere_letter_op_de_lantaarn() -> void:
	var r := await _na("wens")
	if await _tot("gat", "schrijf") and await _uitgepraat():
		zinnen.clear()
		_streek_op_zijn_plek(r.vlak, "daal_eind")
		await _wacht(func() -> bool: return "bord_wacht_op_vuur_of_licht" in zinnen, "dit bord wacht op vuur of licht")
		waar(not r.is_af("vuur") and not r.is_af("licht"), "er is niets veranderd")
	await _eind()

func _streek_op_zijn_plek(v: TekenVlak, teken: String) -> void:
	var zet := v._op_vlak()
	for l: PackedVector2Array in Schrijver.romp(teken):
		_pen_neer(v, zet * l[0])
		for p in l: _pen_naar(v, zet * p)
		_pen_op(v)
