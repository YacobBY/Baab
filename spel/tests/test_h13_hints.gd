# SPDX-License-Identifier: GPL-3.0-or-later
extends H13proef
## De tabel "Hints" bij hoofdstukje 13 in docs/VERHAAL-3.md: eerst waar, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens. (Die van de lichtjes: test_h13_lichtjes.gd.)

func test_de_tabel() -> void:
	for q: Array in [                                        # waar het verhaal is, wat er dan wacht, wat ze zegt, en wat er klinkt als ze het aanwijst
			["laden", false, "doek", ["hint_bij_de_kramen", "hint_doek_met_vlekken"], "daar_gromt_iets"],
			["grom", false, "moenier", ["hint_bij_de_kramen", "hint_bij_de_grijze_muis"], "wie_zegt_daar_mmm"],
			["dag", false, "doek", ["hint_bij_de_kramen", "hint_doek_met_vlekken"], "haan_wat_verkopen_we"],
			["samak", true, "doek", ["hint_bij_de_kramen", "hint_doek_met_vlekken"], "haan_wat_verkopen_we"],
			["dadels", false, "pan", ["hint_bij_de_kramen", "hint_iets_dat_sist"], "hoor_je_die_pan"]]:
		var r := await _na(q[0], q[1])
		if await _wacht(func() -> bool: return r._wacht == {"soort": "tik", "wat": q[2]}, "het verhaal wacht op %s" % q[2]) and await _uitgepraat():
			gelijk(r._hints, q[3], "na %s" % q[0])
			zinnen.clear()
			for i in 3:
				r._op_dier("maatje")
				await _s(0.3)
				await _uitgepraat()
			gelijk(zinnen, q[3] + [q[4]], "zo zegt ze het ook, na %s" % q[0])
			await _wacht(func() -> bool: return r.wereld._gloeit == [q[2]], "en dan gloeit het")
		await _eind()
