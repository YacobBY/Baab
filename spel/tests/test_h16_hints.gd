# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 1 in docs/VERHAAL-4.md: eerst bij wie, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens.

const STAAN := {"baba": {"plek": "strandpoort", "staplek": "baba", "houding": "zit"}, "nabil": {"plek": "strandpoort", "staplek": "nabil"}}

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar ze naar wijst, en wat ze zegt
			[["begin"], "steelpan", ["hint_kijk_bij_baba", "hint_de_pan_op_het_vuur", "hoor_je_die_pan"]],
			[["begin", "pan", "moenier", "schep"], "emmer", ["hint_kijk_bij_baba", "hint_de_emmer_met_water", "baba_schep_jij_water"]],
			[["begin", "pan", "moenier", "schep", "druppels", "sjien", "water"], "theepot", ["hint_de_pot_weet_het", "hint_tik_op_de_theepot", "tik_op_de_pot"]],
			[["begin", "pan", "moenier", "schep", "druppels", "sjien", "water", "pot", "thee", "schenk", "zee"], "strandpoort", ["hint_kijk_bij_nabil", "hint_de_grote_gele_deur", "dan_zetten_wij_het_erop"]]]:
		var h := await _begin(2)
		Staat.begin_van(16)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 16, "tot": q[0][-1], "af": q[0], "plek": "strandpoort", "tas": Staat.BEGIN[16]["tas"], "thuis": Staat.BEGIN[17 if "sjien" in q[0] else 16]["thuis"], "dicht": {"strand": []}, "dieren": STAAN}
		h.speel(16)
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
