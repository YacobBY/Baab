# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 1 in docs/VERHAAL-2.md: eerst waar, dan bij wat, en dan wijst Stip het aan. Ook voor wie terugliep naar de kade.

const TOT_DE_HEUVEL := ["boot_1", "noen", "raa", "koffer", "boot_2", "hut"]
const DIEREN := {"nabil": {"plek": "kade", "staplek": "nabil_kruk", "plaat": "nabil@kruk"}, "noera": {"plek": "heuvel", "staplek": "noera_muur"}, "yara": {"plek": "heuvel", "staplek": "yara_muur"}}

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar het kind is, wat ze zegt, en waar ze naar wijst
			[[], "kade", ["hint_bij_de_poort", "hint_achter_de_zusjes"], "uitgang:heuvel"],
			[["rana"], "heuvel", ["hint_bij_de_tuinmuur", "hint_witte_raam"], "kasraam"],
			[["rana"], "kade", ["hint_bij_de_poort", "hint_achter_de_zusjes"], "uitgang:heuvel"],
			[["rana", "raam"], "heuvel", ["hint_omhoog", "hint_tak_met_bessen"], "tak"],
			[["rana", "raam"], "kade", ["hint_bij_de_poort", "hint_achter_de_zusjes"], "uitgang:heuvel"],
			[["rana", "tak"], "heuvel", ["hint_bij_de_tuinmuur", "hint_witte_raam"], "kasraam"],
			[["rana", "raam", "tak", "toeter"], "heuvel", ["hint_bij_de_tuinmuur", "hint_groene_deur"], "tuindeur"]]:
		var h := await _begin(2)
		Staat.begin_van(6)
		Staat.gegevens["gebleven"] = {"hoofdstuk": 6, "tot": "hut", "af": TOT_DE_HEUVEL + q[0], "plek": q[1], "tas": ["kwast", "briefje", "koffer"], "thuis": Staat.BEGIN[6]["thuis"], "dicht": {"tuin": ["dicht_eerst_het_bord"]},
			"dieren": DIEREN.merged({"rana": {"plek": "heuvel", "staplek": "rana_karretje" if q[0].is_empty() else "rana_muur"}}), "boten": {"kade/noen": {"nr": 3, "lading": "leeg"}, "kade/raa": {"nr": 2, "lading": "leeg"}}}
		h.speel(6)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r.reis.plek, r._hints, r._wacht["wat"]], [q[1], q[2], q[3]], "met %s, op de %s" % [q[0], q[1]])
		var zei: Array[String] = []
		for i in q[2].size() + 1:
			r._hint()
			for j in 400:
				if r._spreekt != "" and (zei.is_empty() or zei[-1] != r._spreekt): zei.append(r._spreekt)
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		gelijk(zei.slice(0, q[2].size()), q[2], "zo zegt ze het ook")
		await _eind(h)
