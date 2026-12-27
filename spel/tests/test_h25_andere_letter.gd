# SPDX-License-Identifier: GPL-3.0-or-later
extends H25proef
## Het kind schrijft iets anders dan Stip vraagt ("Als het anders loopt" in VERHAAL-5.md, hoofdstukje 5).

const VRAAG := {"chaa": "nu_chaa", "djiem": "nu_djiem", "dhaal": "nu_dhaal", "faa": "en_nu_faa"}

func _lucht(r: Regie) -> bool: return await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft", "Stip vraagt een letter") and await _uitgepraat()

## In de lucht zijn de andere drie ook goed: die komt thuis, en daarna vraagt Stip gewoon weer om de eerste.
func test_achterstevoren() -> void:
	var r := await _na("lamp")
	for l: String in ["faa", "dhaal", "djiem", "chaa"]:
		if not await _lucht(r): break
		gelijk(r._wacht["wat"], "chaa", "ze vraagt nog steeds om Chaa")
		_schrijf_zelf(r.vlak, l)
		await _wacht(func() -> bool: return r.is_af("lucht_" + l), "%s komt thuis" % l)
	await _wacht(func() -> bool: return "twintig_bootjes_binnen" in zinnen, "twintig bootjes binnen")
	gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker).size(), 4, "de vier van nu met hun letter op het zeil")
	await _eind()

## Een letter die al lang thuis is komt even kijken, en Stip vraagt de hare nog eens.
func test_een_letter_die_al_thuis_is() -> void:
	for q: Array in [["lamp", "waaw", "nu_chaa"], ["lucht_chaa", "miem", "nu_djiem"]]:
		var r := await _na(q[0])
		if await _lucht(r):
			zinnen.clear()
			var af: Array = r.reis.klaar.duplicate()
			_schrijf_zelf(r.vlak, q[1])
			await _wacht(func() -> bool: return q[2] in zinnen, "%s: Stip vraagt het nog eens" % q[1])
			waar("hoi_%s_kijken" % q[1] in zinnen, "hoi: %s" % [zinnen])
			gelijk(r.reis.klaar, af, "%s: en er is nog niets veranderd" % q[1])
		await _eind()

## De kop met de buik zonder lichtje: Stip vraagt ernaar, en niemand zegt dat het een andere letter is. Waar het kind het zet, zo heet hij: Chaa of Djiem. Allebei zijn ze goed.
func test_de_kop_met_de_buik() -> void:
	for l: String in ["chaa", "djiem"]:
		var r := await _na("lamp")
		if await _lucht(r):
			zinnen.clear()
			_schrijf_zelf(r.vlak, l, 0)
			await _wacht(func() -> bool: return zinnen.any(func(z: String) -> bool: return z.contains("lichtje")), "en zijn lichtje?")
			await _uitgepraat()
			var v := r.vlak
			var p := Schrijver.puntjes(l + "_los")[0]
			var kader := Schrijver.kader(Schrijver.romp(l + "_los") + [Schrijver.puntjes(l + "_los")])
			var maat := minf(v.binnen.size.x / kader.size.x, v.binnen.size.y / kader.size.y) * 0.7
			var hier := v.binnen.get_center() + (p - kader.get_center()) * maat
			_pen_neer(v, hier)
			_pen_op(v)
			await _wacht(func() -> bool: return r.is_af("lucht_" + l), "hij heet %s" % l)
		await _eind()

## Op het grote bord alleen het rondje: dat is Haa, die het kind kent. Hij blijft staan, en Stip vraagt om twee lichtjes.
func test_alleen_het_rondje_op_het_grote_bord() -> void:
	var r := await _na("bord")
	await _tikt("tas:goudverf")
	if await _tot("goud", "schrijf") and await _uitgepraat() and await _wacht(func() -> bool: return r.vlak._fase == "schrijft", "het vlak wacht"):
		zinnen.clear()
		var v := r.vlak
		var zet := v._op_vlak()
		for l: PackedVector2Array in Schrijver.romp("marboeta_los"):
			_pen_neer(v, zet * l[0])
			for p in l: _pen_naar(v, zet * p)
			_pen_op(v)
		await _wacht(func() -> bool: return zinnen.any(func(z: String) -> bool: return z.contains("lichtjes")), "Stip vraagt om twee lichtjes: %s" % [zinnen])
		gelijk(r.is_af("goud"), false, "en hij wacht")
	await _eind()
