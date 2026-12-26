# SPDX-License-Identifier: GPL-3.0-or-later
extends H12proef
## Nog meer uit "Waar je op kunt tikken" bij hoofdstukje 12: de trommel die nee zegt, de leeuw die slaapt, en de deur. Zie test_h12_tikken.gd.

func _wacht_op(wat: String) -> bool:
	return await _wacht(func() -> bool: return h.regie._wacht == {"soort": "tik", "wat": wat}, "het verhaal wacht op %s" % wat) and await _uitgepraat()

## Laa! Zo vaak als het kind wil. En een bord dat licht geeft leest zichzelf voor.
func test_laa_en_lajl() -> void:
	var r := await _na("bord")
	if await _wacht_op("gordijn"):
		for keer in 3:
			zinnen.clear()
			_tik_op("koektrommel")
			await _wacht(func() -> bool: return "woord_laa" in zinnen, "laa! (%d)" % keer)
			await _uitgepraat()
			await _s(0.8)
	await _eind()

## Slaapt de leeuw, dan gaat er een oog open en weer dicht, valt er een streep zon op zijn neus, en mag het boek onder hem uit bekeken worden: de bladzijden wapperen mee.
func test_als_de_leeuw_slaapt() -> void:
	var r := await _na("briefje")
	if await _wacht_op("koektrommel"):
		_tik_op("dier:leeuw")
		await _wacht(func() -> bool: return r.wereld.dier("leeuw").houding == "slaapt_oog", "er gaat een oog open")
		await _wacht(func() -> bool: return r.wereld.dier("leeuw").houding == "slaapt", "en weer dicht")
		_tik(r.wereld.op_scherm(Vector2(140, 152)))         # boven de leeuw, waar het gordijn te zien is
		await _wacht(func() -> bool: return _naam("gordijn") == "gordijn#kier", "een streep zon")
		await _wacht(func() -> bool: return _naam("gordijn") == "gordijn#dicht" and "rana_dus_het_blijft_dicht" in zinnen, "zoef, en Rana zegt waarom")
		await _uitgepraat()
		if not r.is_af("deksel") and r._wacht["wat"] == "koektrommel":
			_tik_op("boek")
			if await _wacht(func() -> bool: return r.boek().is_open() and r.boek()._speelt, "het boek onder de leeuw"):
				await _wacht(func() -> bool: return r.boek().ui.wappert, "de bladzijden wapperen mee")
				await _s(0.6)
				r.boek().ui.getikt.emit("klaar")
				await _wacht(func() -> bool: return not r.boek().is_open(), "dicht")
	await _eind()

## Wil het kind weg, dan zegt Stip dat jullie hier nog niet klaar zijn.
func test_wie_weg_wil() -> void:
	var r := await _na("kasten")
	if await _wacht_op("laars"):
		_tik(r.wereld.op_scherm(Vector2(248, 170)))
		await _wacht(func() -> bool: return "nog_niet_klaar" in zinnen, "door de deur kan het niet")
	await _eind()
