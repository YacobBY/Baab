# SPDX-License-Identifier: GPL-3.0-or-later
extends H27Zwerver
## De tabel "Hints" bij hoofdstukje 2 in docs/VERHAAL-6.md: eerst bij wie, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens.

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar ze naar wijst, en wat ze zegt
			["vogel", "ooievaar", ["hint_kijk_bij_de_boot", "hint_de_grote_witte_vogel", "kijk_eens_naar_haar_nek"]],
			["qaaf", "honingpot", ["hint_op_je_tas", "hint_bij_het_kleine_potje", "honing_helpt"]],
			["plons", "mand", ["hint_kijk_bij_de_mand", "hint_letters_naast_het_bordje"]]]:
		var h := await _begin(2)
		Staat.begin_van(27)
		Staat.gegevens["gebleven"] = gebleven(q[0])
		h.speel(27)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._hints, str(r._wacht["wat"]).get_slice(":", str(r._wacht["wat"]).count(":"))], [q[2].slice(0, 2), q[1]], "met %s af" % [q[0]])
		var zei: Array[String] = []
		for i in q[2].size():
			r._hint()
			for j in 400:
				if r._spreekt != "" and (zei.is_empty() or zei[-1] != r._spreekt): zei.append(r._spreekt)
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		gelijk(zei, q[2], "zo zegt ze het ook")
		await _eind(h)
