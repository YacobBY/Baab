# SPDX-License-Identifier: GPL-3.0-or-later
extends H14proef
## Het grote boek ligt open, en het verhaal wacht op iets in de tas: daar kan een vinger gewoon bij.

func test_het_briefje_bij_het_open_boek() -> void:
	for maat: Vector2i in [Vector2i(390, 844), Vector2i(768, 1024)]:
		var r := await _na("opgeschreven", maat)
		await _tikt("tas:briefje")
		await _wacht(func() -> bool: return "leeuw_bord_hangt_hoog" in zinnen, "%s: de leeuw weet waar dat bord hangt" % maat)
		await _eind()
