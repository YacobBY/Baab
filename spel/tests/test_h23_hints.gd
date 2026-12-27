# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 3 in docs/VERHAAL-5.md: eerst waar, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens. Die van het streepje staat in test_h23_echt.gd (toekijken).

const VOOR := ["begin", "winkel", "spons", "trapje", "plons"]

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar ze naar wijst, en wat ze zegt
			[VOOR, "dana", ["hint_water", "hint_dana_met_de_gouden_bal", "dana_heeft_zij_hem"]],
			[VOOR + ["dana", "dhaal", "bord", "streepje", "op"], "kaart", ["hint_kijk_op_de_tafel", "hint_bij_de_kaartjes", "goudsmid_aan_alles_een_kaartje"]]]:
		var h := await _begin(2)
		Staat.begin_van(23)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 23, "tot": q[0][-1], "af": q[0], "plek": "goudsmid", "tas": Staat.BEGIN[23]["tas"] + ["spons"], "thuis": Staat.BEGIN[24 if "dhaal" in q[0] else 23]["thuis"], "beelden": {"goudsmid/dana": ["dana#kop"], "goudsmid/gat": ["gat#open"]},
			"dieren": {"goudsmid": {"plek": "goudsmid", "staplek": "goudsmid", "plaat": "goudsmid@zand"}} if "op" in q[0] else {}}
		h.speel(23)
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
