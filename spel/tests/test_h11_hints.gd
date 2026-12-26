# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 1 in docs/VERHAAL-3.md: eerst waar, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens.

const BABA := {"baba": {"plek": "grotetrap", "staplek": "baba", "plaat": "baba@plank"}}
const RANA := {"rana": {"plek": "grotetrap", "staplek": "rana"}}
const TOT_DE_KAR := ["boekje", "baba_klopt", "klop", "wakker", "timmeren"]

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, wie er staat, waar ze naar wijst, en wat ze zegt
			[TOT_DE_KAR.slice(0, 2), BABA, "boekdeur", ["hint_bij_de_deur", "hint_bij_het_luikje", "klop_nog_eens"]],
			[TOT_DE_KAR, {}, "kar", ["hint_kijk_bij_de_trap", "hint_iets_dat_krult", "die_kar_krult"]],
			[TOT_DE_KAR + ["kar", "in_je_boekje"], RANA, "boekdeur", ["hint_kijk_bij_de_trap", "hint_bij_de_grote_deur", "nu_de_deur"]]]:
		var h := await _begin(2)
		Staat.begin_van(11)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 11, "tot": q[0][-1], "af": q[0], "plek": "grotetrap", "tas": ["kwast", "briefje", "boekje"], "thuis": Staat.BEGIN[11]["thuis"], "dicht": {"leeszaal": [], "markt": ["straks_eerst_het_boek"]}, "dieren": q[1]}
		h.speel(11)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._hints, r._wacht["wat"]], [q[3].slice(0, 2), q[2]], "met %s af" % [q[0][-1]])
		var zei: Array[String] = []
		for i in 3:
			r._hint()
			for j in 400:
				if r._spreekt != "" and (zei.is_empty() or zei[-1] != r._spreekt): zei.append(r._spreekt)
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		gelijk(zei, q[3], "zo zegt ze het ook")
		await _eind(h)
