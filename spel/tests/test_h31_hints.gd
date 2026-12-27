# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 1 in docs/VERHAAL-7.md: eerst waar, dan waarbij, en dan wijst Stip het aan. (Het lampje draait na een poosje zelf.)

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar ze naar wijst, en wat ze zegt
			[H31Echt.TOT_DE_DEUR, "torendeur", ["hint_bij_de_deur", "hint_tik_op_het_bord", "dicht_eerst_het_bord"]],
			[H31Echt.TOT_DE_SLAK, "slak", ["hint_langs_de_muur", "hint_het_kleine_huisje", "kijk_een_slak"]],
			[H31Echt.TOT_DE_ZOMER, "zomerdeur", ["hint_kijk_op_de_trap", "hint_bij_het_zand"]]]:
		var h := await _begin(2)
		Staat.begin_van(31)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 31, "tot": q[0][-1]}.merged(H31Echt.zo_staat_het(q[0]))
		h.speel(31)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._hints, r._wacht["wat"]], [q[2].slice(0, 2), q[1]], "met %s af" % [q[0][-1]])
		var zei: Array[String] = []
		for i in q[2].size():
			r._hint()
			for j in 400:
				if r._spreekt != "" and (zei.is_empty() or zei[-1] != r._spreekt): zei.append(r._spreekt)
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		gelijk(zei, q[2], "zo zegt ze het ook")
		await _eind(h)
