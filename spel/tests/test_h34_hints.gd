# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 4 in docs/VERHAAL-7.md: eerst waar, dan bij wie, en dan wijst Stip het aan, en vraagt ze het nog eens.

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [["muur", "tas:briefje", ["hint_op_je_tas", "hint_daar_gloeit_iets", "hint_daar_gloeit_iets"]], ["noeqta", "lampdeur", ["hint_kijk_bij_sabir", "hint_de_grote_gele_deur", "dicht_er_mist_een_letter"]]]:
		var h := await _begin(2)
		Staat.begin_van(34)
		Staat.gegevens["gebleven"] = H34Zwerver.gebleven(q[0])
		h.speel(34)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._hints, r._wacht["wat"]], [q[2].slice(0, 2), q[1]], "met %s af" % q[0])
		var zei: Array[String] = []
		for i in 3:
			zei.append("")
			r._hint()
			for j in 400:
				if r._spreekt != "": zei[-1] = r._spreekt
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		gelijk(zei, q[2], "zo zegt ze het ook")
		await _eind(h)
