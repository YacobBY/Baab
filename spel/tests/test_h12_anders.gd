# SPDX-License-Identifier: GPL-3.0-or-later
extends H12proef
## "Als het anders loopt" bij hoofdstukje 12 in VERHAAL-3.md.

## Een andere letter op het leitje: de toeter zegt die, de leeuw duikt weg, en het leitje is weer leeg. Na twee keer komt zo'n letter alleen nog dag zeggen, en wacht het leitje op Laam.
func test_een_andere_letter_op_het_leitje() -> void:
	var r := await _na("rana")
	await _tikt("toeter")
	for q: Array in [["raa", "stuk_ra"], ["daal", "stuk_da"]]:
		if not await _wacht(func() -> bool: return r.toeter_in_beeld() != null and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft" and r.vlak.bord == null, "een leeg leitje"): break
		await _s(0.4)
		_schrijf_zomaar(r.vlak, q[0] + "_los")
		await _wacht(func() -> bool: return q[1] in zinnen, "de toeter zegt %s" % q[1])
		await _wacht(func() -> bool: return str(r.wereld.dier("leeuw").beeld()).contains("duikt"), "en de leeuw duikt achter zijn balie")
	if await _wacht(func() -> bool: return r.toeter_in_beeld() != null and is_instance_valid(r.vlak) and r.vlak._fase == "schrijft" and r.vlak.bord == null, "weer een leeg leitje"):
		await _s(0.4)
		_schrijf_zomaar(r.vlak, "raa_los")
		await _wacht(func() -> bool: return "hoi_raa_kijken" in zinnen, "nu zegt Raa alleen dag")
		waar(not r.is_af("toeter"), "het leitje wacht op Laam")
		await _wacht(func() -> bool:
			if r._wacht["soort"] == "schrijf" and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r.is_af("toeter"), "en dan staat Laam erop")
	await _eind()

## Wie halverwege het bord van de trommel weggaat hoeft Laam niet nog eens te schrijven.
func test_halverwege_de_trommel() -> void:
	var r := await _na("leeg")
	await _tikt("koektrommel")
	if await _wacht(func() -> bool:
			if r._wacht == {"soort": "schrijf", "wat": "laam"} and is_instance_valid(r.vlak): _schrijf(r.vlak)
			return r._wacht == {"soort": "schrijf", "wat": "alif"}, "nu Alif"):
		h.stop_verhaal()
		h.speel(12)
		await _wacht(func() -> bool: return h.regie.paneel != null and not h._wisselt, "weer binnen")
		r = h.regie
		await _tikt("koektrommel")
		await _wacht(func() -> bool: return r._wacht["soort"] == "schrijf", "het bord")
		gelijk(r._wacht["wat"], "alif", "Laam staat er nog")
	await _eind()
