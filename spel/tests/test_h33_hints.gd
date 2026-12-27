# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 3 in docs/VERHAAL-7.md: eerst waar, dan waarbij, en dan wijst Stip het aan, en vraagt ze het nog eens. (Bij de brillendoos vroeg niemand iets: daar wijst ze alleen.)

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar ze naar wijst, en wat ze zegt
			[H33Echt.tot("raam"), "raam", ["hint_waar_de_zon_is", "hint_bij_de_vensterbank", "wat_is_dat_bij_het_raam"]],
			[H33Echt.tot("doos"), "brillendoos", ["hint_kijk_naast_het_bed", "hint_bij_het_haakje"]],
			[H33Echt.tot("bril"), "dier:wachter", ["hint_kijk_naar_de_wachter", "hint_op_zijn_kop", "waar_is_hij_dan"]]]:
		var h := await _begin(2)
		Staat.begin_van(33)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 33, "tot": q[0][-1]}.merged(H33Echt.zo_staat_het(q[0]))
		h.speel(33)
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
