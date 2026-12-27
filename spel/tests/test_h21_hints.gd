# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 1 in docs/VERHAAL-5.md: eerst bij wie, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens.

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar ze naar wijst, en wat ze zegt
			["begin", "luik", ["hint_kijk_bij_het_luik", "hint_kijk_bij_het_luik"], 1],
			["slaap", "dier:bakker", ["hint_kijk_bij_het_luik", "hint_de_bakker_die_slaapt", "er_ligt_iets_op_haar_kop"], 2],
			["chaa", "bakkerbord", ["hint_het_bord_weet_het", "hint_tik_op_het_bord", "nu_het_bord_het_fluistert"], 2],
			["deur", "brood", ["bakker_er_hoort_een_vlaggetje_in"], 0]]:
		var h := await _begin(2)
		Staat.begin_van(21)
		Staat.gegevens["gebleven"] = H21Stand.na(q[0])
		h.speel(21)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._hints, r._wacht["wat"]], [q[2].slice(0, q[3]), q[1]], "met %s af" % q[0])
		var zei: Array[String] = []
		for i in q[2].size():
			r._hint()
			var een := ""
			for j in 400:
				if r._spreekt != "": een = r._spreekt
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
			zei.append(een)
		gelijk(zei, q[2], "zo zegt ze het ook")
		await _eind(h)
