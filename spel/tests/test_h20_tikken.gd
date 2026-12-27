# SPDX-License-Identifier: GPL-3.0-or-later
extends H20proef
## Rondkijken in de warme nacht ("Waar je op kunt tikken" in VERHAAL-4.md, hoofdstukje 5): je bed, de rivier, de borden, de kussens, Baba in het luik, de rand van het dak, en het briefje van Rana.
## Elk ding twee keer: een kind doet het nog eens, en dan hoort het er weer te zijn.

var hoort: Array[String] = []
func _hoor(naam: String, _db: float) -> void: hoort.append(naam.get_file())

func _wacht_op(r: Regie, wat: String) -> bool: return await _wacht(func() -> bool: return r._wacht["wat"] == wat, "het verhaal wacht op %s" % wat) and await _uitgepraat()

func _leest(r: Regie, woord: String, wat: String) -> void:
	await _wacht(func() -> bool: return r.bord != null, "%s komt naar je toe" % wat)
	gelijk(r.bord.woord if r.bord != null else "", woord, wat)
	await _wacht(func() -> bool: return r.bord == null, "%s gaat weer weg" % wat)

func test_in_de_werkplaats() -> void:
	Geluid.begint.connect(_hoor)
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _na("wand", maat)
		if await _wacht_op(r, "winkelbord"):
			await _s(1.0)
			for i in 2:
				zinnen.clear()
				_tik_op("verfkast")
				await _wacht(func() -> bool: return "poe_veel_te_warm" in zinnen, "%s: poe, veel te warm" % maat)
				await _uitgepraat()
				zinnen.clear()
				_tik_op("rivierbord")
				await _leest(r, "nahr", "%s: het bord van de rivier" % maat)
				await _wacht(func() -> bool: return "een_rondje_boven_en_een_onder" in zinnen, "%s: een rondje boven en een onder" % maat)
				await _uitgepraat()
			waar("splasj" in hoort, "er kabbelt water")
			for q: Array in [["wand_1", "kitaab"], ["wand_6", "sarier"], ["bed", "arnab"]]:
				_tik_px(_bordvak(r, q[0]).get_center())
				await _leest(r, q[1], "%s: het bord %s" % [maat, q[0]])
				await _s(0.6)
			zinnen.clear()
			_tik_px(_bordvak(r, "wand_5").get_center())
			await _wacht(func() -> bool: return "die_slapen_nog" in zinnen, "%s: die slapen nog" % maat)
			await _uitgepraat()
			gelijk([r._wacht["wat"], r.reis.plek], ["winkelbord", "werkplaats"], "%s: het verhaal wacht gewoon" % maat)
		await _eind()
	Geluid.begint.disconnect(_hoor)

func test_op_het_dak() -> void:
	Geluid.begint.connect(_hoor)
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640)]:
		var r := await _na("zoekt", maat)
		if await _wacht_op(r, "verfpot_1"):
			await _s(0.8)
			hoort.clear()
			_tik_op("bedden")
			await _wacht(func() -> bool: return str(r.wereld.ding("bedden")["naam"]).begins_with("bedden#veer"), "%s: er schudt een veer los" % maat)
			await _s(1.0)
			_tik_op("rand")
			await _wacht(func() -> bool: return "best_hoog" in zinnen, "%s: best hoog" % maat)
			await _uitgepraat()
			hoort.clear()
			_tik_op("toeter")
			await _wacht(func() -> bool: return hoort.any(func(n: String) -> bool: return n.begins_with("papier")), "%s: het briefje van Rana ritselt" % maat)
			gelijk([r.wereld.ding("toeter")["naam"], hoort.filter(func(n: String) -> bool: return n.begins_with("toeter"))], ["ranabriefje", []], "%s: en er toetert niets" % maat)
			_tik_op("hutbord")
			await _leest(r, "ranaa", "%s: het bord van de hut" % maat)
			zinnen.clear()
			r.wereld.uitgang.emit("werkplaats")
			await _wacht(func() -> bool: return "nog_niet_klaar" in zinnen, "%s: we zijn hier nog niet klaar" % maat)
			gelijk([r.reis.plek, r._wacht["wat"]], ["dak", "verfpot_1"], "%s: je blijft op het dak" % maat)
		await _eind()
	Geluid.begint.disconnect(_hoor)

## Baba slaapt in het luik: een oog open, en weer dicht, zo vaak als je wilt.
func test_baba_in_het_luik() -> void:
	var r := await _na("zoekt")
	if await _wacht_op(r, "verfpot_1"):
		await _wacht(func() -> bool: return r.wereld.dier("baba").houding == "dut", "terwijl jij kiest vallen zijn ogen weer dicht")
		for i in 2:
			await _s(0.4)
			_tik_px(Vector2(236, 264))
			await _wacht(func() -> bool: return r.wereld.dier("baba").houding == "dut_oog", "een oog open")
			await _wacht(func() -> bool: return r.wereld.dier("baba").houding == "dut", "en weer dicht")
	await _eind()
