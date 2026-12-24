# SPDX-License-Identifier: GPL-3.0-or-later
extends Echtproef
## Het kind leest het grote bord van de deur. Daaronder hupt Stip over haar plank, en die hupt niet voor het gezicht van Baba langs, die uit zijn raam hangt.

func test_niet_voor_baba_langs() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		await _in(2, H2Kind.stand("deur", ["pet"]), maat)
		var r: Regie = h.regie
		if await _wacht(func() -> bool:
				if r.vlak != null and r._wacht["soort"] == "schrijf": _schrijf(r.vlak)
				return r._spreekt == "nabil_baab_een_deur", "het bord is gelezen"):
			var wie: Array = r.kade["raam"]["wie"]
			var van: Vector2 = r.wereld.op_scherm(Vector2(wie[0] - 20, wie[1] - 44))
			var tot: Vector2 = r.wereld.op_scherm(Vector2(wie[0] + 20, wie[1]))
			waar(not Rect2(0, 0, r.wereld.size.x, r.paneel.position.y).intersects(Rect2(van, tot - van)), "%s: Baba is er zolang niet bij, en ook niet half: %s tot %s" % [maat, van, tot])
		if await _wacht(func() -> bool: return r._spreekt == "nabil_niet_mij", "Nabil snapt het"):
			await _s(1.0)
			waar(r.wereld.op_scherm(Vector2(r.kade["raam"]["wie"][0], r.kade["raam"]["wie"][1])).x > 40.0, "%s: en daarna is hij er weer" % maat)
		await _eind()
