# SPDX-License-Identifier: GPL-3.0-or-later
extends H20proef
## Het kind schrijft iets anders dan Stip vraagt ("Als het anders loopt" in VERHAAL-4.md, hoofdstukje 5).

func _de_lucht_wacht(r: Regie) -> bool:
	return await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak) and r.vlak.stijl == "lucht" and r.vlak._fase == "schrijft", "Stip vraagt een letter") and await _uitgepraat()

## De andere drie zijn ook goed: die letter komt thuis, en daarna vraagt Stip gewoon weer om Sjien.
func test_achterstevoren() -> void:
	var r := await _na("boven")
	for l: String in ["haa", "zaaj", "thaa", "sjien"]:
		if not await _de_lucht_wacht(r): break
		gelijk([r._wacht["wat"], zinnen.filter(func(z: String) -> bool: return z in ["nu_sjien", "nu_thaa", "nu_zaaj", "en_nu_haa"])], ["sjien", ["nu_sjien"]], "ze vraagt nog steeds om Sjien")
		zinnen.clear()
		_schrijf_zelf(r.vlak, l)
		await _wacht(func() -> bool: return r.is_af("lucht_" + l), "%s komt thuis" % l)
	await _wacht(func() -> bool: return "zestien_bootjes_binnen" in zinnen, "zestien bootjes binnen")
	gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker).size(), 4, "de vier van nu met hun letter op het zeil")
	await _eind()

## Een letter van eerder is al thuis: hij komt even kijken, en Stip vraagt de hare nog eens.
func test_een_letter_die_al_thuis_is() -> void:
	for q: Array in [["boven", "waaw", "nu_sjien"], ["lucht_sjien", "noen", "nu_thaa"], ["lucht_thaa", "daal", "nu_zaaj"]]:
		var r := await _na(q[0])
		if await _de_lucht_wacht(r):
			zinnen.clear()
			var af: Array = r.reis.klaar.duplicate()
			_schrijf_zelf(r.vlak, q[1])
			await _wacht(func() -> bool: return q[2] in zinnen, "%s: Stip vraagt het nog eens" % q[1])
			waar("hoi_%s_kijken" % q[1] in zinnen, "hoi: %s" % [zinnen])
			gelijk(r.reis.klaar, af, "%s: en er is nog niets veranderd" % q[1])
		await _eind()

## Sien, Taa of Raa, en dan ophouden: de letter blijft staan, Stip zegt hoeveel lichtjes er nog missen, en met die lichtjes erbij is hij er.
func test_een_oude_letter_zonder_zijn_nieuwe_lichtjes() -> void:
	for q: Array in [["boven", "sien", "sjien", "hoi_sien_nog_drie_lichtjes"], ["lucht_sjien", "taa", "thaa", "hoi_taa_nog_een_lichtje"], ["lucht_thaa", "raa", "zaaj", "hoi_raa_nog_een_lichtje"]]:
		var r := await _na(q[0])
		if await _de_lucht_wacht(r):
			zinnen.clear()
			var v: TekenVlak = r.vlak
			_schrijf_zelf(v, q[1], 0.4)
			await _wacht(func() -> bool: return q[3] in zinnen, "%s: %s" % [q[1], q[3]])
			waar(not r.is_af("lucht_" + q[2]) and is_same(r.vlak, v) and v._romp, "%s blijft staan, en komt nog niet binnen" % q[1])
			waar(not "hoi_%s_kijken" % q[1] in zinnen, "%s komt niet kijken: hij wacht" % q[1])
			var k := Schrijver.kader(v._lijnen.slice(0, 1))
			for i in range(3 - v.hoeveel_lichtjes() + v._lichtjes.size(), 3):                   # boven wat er staat, een stukje uit elkaar
				_pen_neer(v, Vector2(k.get_center().x + [-24.0, 24.0, 0.0][i], k.position.y - [22.0, 22.0, 56.0][i]))
				_pen_op(v)
				await _s(0.3)
			await _wacht(func() -> bool: return r.is_af("lucht_" + q[2]), "en met zijn lichtjes is het %s" % q[2])
		await _eind()

## Te klein om van ver te zien: er komt een lichtje kijken, en Stip zegt hoe groot het moet.
func test_te_klein() -> void:
	var r := await _na("boven")
	if await _de_lucht_wacht(r):
		zinnen.clear()
		var v: TekenVlak = r.vlak
		var zet := Transform2D(0.0, Vector2(0.4, 0.4), 0.0, v.binnen.get_center() - Vector2(20, 20))
		for l: PackedVector2Array in Schrijver.romp("haa_los"):
			_pen_neer(v, zet * l[0])
			for p in l: _pen_naar(v, zet * p)
			_pen_op(v)
		await _wacht(func() -> bool: return "groter_zo_groot_als_de_lucht" in zinnen, "Groter! Zo groot als de lucht")
	await _eind()

## Haa vooraan met een rondje in plaats van twee, op je eigen bord: dat blijft zo staan.
func test_haa_met_een_rondje_op_je_bord() -> void:
	var r := await _na("verf")
	if await _tot("bord", "schrijf") and await _uitgepraat():
		await _wacht(func() -> bool: return r.vlak._fase == "schrijft", "het bord wacht")
		var zet: Transform2D = r.vlak._op_vlak()
		for l: PackedVector2Array in Schrijver.romp("haa_los"):
			_pen_neer(r.vlak, zet * l[0])
			for p in l: _pen_naar(r.vlak, zet * p)
			_pen_op(r.vlak)
		await _wacht(func() -> bool: return r.bord.letter_stand(0) in ["goud", "kaal"], "ook een rondje is Haa")
	await _eind()
