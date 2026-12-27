# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 1 in docs/VERHAAL-6.md: eerst bij wie, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens. (De schelpen en het lichtje helpen zelf: daar komt
## na een poosje een golf, en Zayn.)

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar ze naar wijst, en wat ze zegt
			[H26Echt.TOT_DE_HAAK, "haak", ["hint_kijk_bij_baba", "hint_bij_de_haak_van_koper", "hij_glimt_al_een_beetje"]],
			[H26Echt.TOT_DE_POT, "honingpot", ["hint_kijk_bij_nabil", "hint_bij_het_kleine_potje", "hier_zit_honing_in"]]]:
		var h := await _begin(2)
		Staat.begin_van(26)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 26, "tot": q[0][-1]}.merged(H26Echt.zo_staat_het(q[0]))
		h.speel(26)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._hints, r._wacht["wat"]], [q[2].slice(0, 2), q[1]], "met %s af" % [q[0][-1]])
		var zei: Array[String] = []
		for i in 3:
			r._hint()
			for j in 400:
				if r._spreekt != "" and (zei.is_empty() or zei[-1] != r._spreekt): zei.append(r._spreekt)
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		gelijk(zei, q[2], "zo zegt ze het ook")
		await _eind(h)
