# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 2 in docs/VERHAAL-4.md: eerst waar, dan waarbij, en dan wijst Stip het aan, en vraagt ze het nog eens. En bij het bed helpt Noen.

const TOT_HET_IJSJE := ["begin", "wek", "boem", "uilen", "sjien", "lik"]

func test_het_ijsje() -> void:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(17)
	Staat.gegevens["gebleven"] = {"hoofdstuk": 17, "tot": "lik", "af": TOT_HET_IJSJE, "plek": "beerhut", "tas": Staat.BEGIN[17]["tas"], "thuis": Staat.BEGIN[17]["thuis"], "dieren": {"beer": {"plek": "beerhut", "staplek": "beer", "plaat": "beer@vloer", "houding": "th"}}}
	h.speel(17)
	await _tot_rust(h)
	var r: Regie = h.regie
	gelijk([r._hints, r._wacht["wat"]], [["hint_naast_de_beer", "hint_het_bakje_met_ijs"], "ijsje"], "de hints")
	var zei: Array[String] = []
	for i in 3:
		r._hint()
		for j in 400:
			if r._spreekt != "" and (zei.is_empty() or zei[-1] != r._spreekt): zei.append(r._spreekt)
			if r._spreekt == "" and r._tussendoor.is_empty(): break
			await beelden()
	gelijk(zei, ["hint_naast_de_beer", "hint_het_bakje_met_ijs", "wat_doet_zijn_tong"], "zo zegt ze het ook")
	await _eind(h)
