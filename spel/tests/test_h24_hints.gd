# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 4 in docs/VERHAAL-5.md: eerst op welke plek, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens.

const TOT_DE_KIST := ["begin", "dhaal", "lekker", "strooien", "fff"]
const STAND := {"bakker": {"plek": "bakkerij", "staplek": "bakker"}}

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar ze naar wijst, en wat ze zegt
			[TOT_DE_KIST, "kist", ["hint_bij_de_deur", "hint_de_grote_houten_kist", "wie_blaast_daar"]],
			[TOT_DE_KIST + ["kist", "pet"], "dier:nabil", ["hint_kijk_bij_de_kist", "hint_de_slurf_van_nabil", "kijk_goed_naar_zijn_slurf"]],
			[TOT_DE_KIST + ["kist", "pet", "slurf", "faa"], "kistbord", ["hint_kijk_bij_de_kist", "hint_er_hangt_een_bord_aan", "hint_er_hangt_een_bord_aan"]],
			[TOT_DE_KIST + ["kist", "pet", "slurf", "faa", "bord", "fie", "fiel", "moe", "slaapt", "vraag"], "vlagbrood", ["hint_kijk_op_de_tafel", "hint_het_brood_met_het_vlaggetje", "bakker_alleen_mijn_brood"]]]:
		var h := await _begin(2)
		Staat.begin_van(24)
		var dieren := STAND.duplicate(true)
		if "fiel" in q[0]: dieren["nabil"] = {"plek": "bakkerij", "staplek": "nabil", "plaat": "nabil"}
		elif "kist" in q[0]: dieren["nabil"] = {"plek": "bakkerij", "staplek": "nabil_kist", "plaat": "nabil@broodkist"}
		Staat.gegevens["gebleven"] = {"hoofdstuk": 24, "tot": q[0][-1], "af": q[0], "plek": "bakkerij", "tas": Staat.BEGIN[24]["tas"], "thuis": Staat.BEGIN[25 if "faa" in q[0] else 24]["thuis"], "dicht": {"bakker": []}, "dieren": dieren}
		h.speel(24)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._hints, r._wacht["wat"]], [q[2].slice(0, 2), q[1]], "met %s af" % [q[0][-1]])
		var zei: Array[String] = []
		for i in 3:
			r._hint()
			var deze := ""
			for j in 400:
				if r._spreekt != "" and deze != r._spreekt:
					deze = r._spreekt
					zei.append(deze)
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		gelijk(zei, q[2], "zo zegt ze het ook")
		await _eind(h)
