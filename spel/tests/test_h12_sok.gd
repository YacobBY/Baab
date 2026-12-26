# SPDX-License-Identifier: GPL-3.0-or-later
extends H12proef
## De toeter van hoofdstukje 12, als hij van het kind is: vrij spelen, met een sok erin of eruit (VERHAAL-3.md, "Waar je op kunt tikken").

func _wacht_op(wat: String) -> bool:
	return await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": wat}, "het verhaal wacht op %s" % wat) and await _uitgepraat()

## De toeter is van het kind, en er zit een sok in: hij klinkt zacht. Trekt het kind de sok eruit, dan stoot hij de volgende keer hard, waaien de manen plat, en gooit de leeuw hem er weer in.
func test_de_toeter_en_de_sok() -> void:
	var r := await _na("leeg")
	if await _wacht_op("koektrommel"):
		_tik_op_het_koper(r)
		gelijk(await _speelt(r), "zacht", "met een sok erin is hij zacht")
		await _wacht(func() -> bool: return "leeuw_wat_klinkt_dat_mooi" in zinnen, "de leeuw vindt het mooi")
		await _uitgepraat()
		await _s(1.0)
		_tik_op("sok")
		await _wacht(func() -> bool: return not r.wereld.ding("sok")["s"].visible, "plop, de sok is eruit")
		await _s(1.0)
		_tik_op("leitje")
		gelijk(await _speelt(r), "hard", "zonder sok stoot hij hard")
		await _wacht(func() -> bool: return str(r.wereld.dier("leeuw").beeld()).contains("waait"), "de manen waaien plat")
		await _wacht(func() -> bool: return r.wereld.ding("sok")["s"].visible and _naam("sok") == "sok#in", "en de leeuw gooit de sok er weer in")
		waar(not r.is_af("trommel"), "het verhaal wacht intussen gewoon")
	await _eind()

## Rana staat er half voor: het kind tikt waar de toeter zelf te zien is.
func _tik_op_het_koper(r: Regie) -> void:
	var v: Rect2 = r.wereld.vlakken()["ding:toeter"]
	for y in 10: for x in 10:
		var p := v.position + v.size * Vector2(x + 0.5, y + 0.5) * 0.1
		if r.wereld._wat(p) == "ding:toeter": return _tik(r.wereld.get_global_transform() * p)
	fout("de toeter is nergens aan te tikken")

## Het kind zet er een letter en een teken op, en tikt op het vinkje. Hoe klonk hij? "" = er kwam geen toeter.
func _speelt(r: Regie) -> String:
	if not await _wacht(func() -> bool: return r.toeter_in_beeld() != null and r.vlak != null and r.vlak._fase == "schrijft", "de toeter komt"): return ""
	await _s(0.5)
	var hoe := "zacht" if r.toeter_in_beeld().zacht else "hard"
	_schrijf_zomaar(r.vlak, "raa_los")
	if not await _wacht(func() -> bool: return is_instance_valid(r.vlak) and r.vlak.bord != null and r.vlak._fase == "schrijft", "Raa staat erop"): return ""
	var v := r.vlak
	var a := v.size * Vector2(0.62, 0.3)
	_pen_neer(v, a)
	for i in 12: _pen_naar(v, a + Vector2(-7.0, 4.0) * i)
	_pen_op(v)
	await _wacht(func() -> bool: return "stuk_ra" in zinnen, "ra!")
	zinnen.erase("stuk_ra")
	await _s(0.4)
	_tik_midden(r.toeter_in_beeld().get_node("toeter_klaar"))
	await _wacht(func() -> bool: return r.toeter_in_beeld() == null, "het vinkje: klaar")
	return hoe
