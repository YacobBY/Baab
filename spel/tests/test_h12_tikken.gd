# SPDX-License-Identifier: GPL-3.0-or-later
extends H12proef
## "Waar je op kunt tikken" bij hoofdstukje 12 in VERHAAL-3.md.

## Tikt, en geeft wat er daarna gezegd wordt.
func _zegt_bij(wat: String, s := 3.0) -> Array:
	zinnen.clear()
	_tik_op(wat)
	await _s(s)
	await _uitgepraat()
	return zinnen.duplicate()

func _wacht_op(wat: String) -> bool:
	return await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": wat}, "het verhaal wacht op %s" % wat) and await _uitgepraat()

## Voor er iets op de trommel staat: het deksel wipt op, en er is alleen een kruimel. De slapende letters brommen, en Stip glijdt van de ladder.
func test_bij_het_licht() -> void:
	var r := await _na("kasten")
	if await _wacht_op("laars"):
		gelijk(await _zegt_bij("koektrommel"), ["koekjes_een_kruimel"], "de trommel")
		gelijk(await _zegt_bij("baliebord"), ["die_slapen_nog"], "het bord op de balie")
		gelijk(await _zegt_bij("laars_10"), ["leeuw_sst"], "een laars in de kast")
		var hoog := [0.0]
		var begon: float = r.wereld.dier("maatje").position.y
		_tik_op("ladder")
		var t := tijd
		await _wacht(func() -> bool:
			hoog[0] = maxf(hoog[0], begon - r.wereld.dier("maatje").position.y)
			return tijd - t > 6.0, "Stip op de ladder")
		waar(hoog[0] > 100.0, "Stip klimt erop, en glijdt er weer af: %.0f hoog" % hoog[0])
		waar(not r.is_af("laars"), "en het verhaal wacht gewoon op de laars")
	await _eind()

## Het grote boek: bladeren door wat je al las, zo lang als je wilt.
func test_het_boek() -> void:
	var r := await _na("kasten")
	if await _wacht_op("laars"):
		_tik_op("boek")
		if await _wacht(func() -> bool: return r.boek().is_open() and r.boek()._speelt and r.bord != null, "het boek gaat open"):
			waar(r.bord.woord in r.boek().bladzijden(), "bij een woord dat het kind al las: %s" % r.bord.woord)
			gelijk(r.boek().ui.wappert, false, "er ligt nog niemand op")
			await _s(0.6)
			r.boek().ui.getikt.emit("klaar")
			await _wacht(func() -> bool: return not r.boek().is_open(), "en weer dicht")
		await _tikt("laars")
		await _wacht(func() -> bool: return "leeuw_sst" in zinnen, "daarna gaat het verhaal gewoon verder")
	await _eind()
