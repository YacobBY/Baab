# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 3 in docs/VERHAAL-4.md: eerst bij wie, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens.

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # waar het verhaal is, waar ze naar wijst, en wat ze zegt
			["raa", "knikkerbaan", ["hint_op_de_toonbank", "hint_de_plank_met_de_knikker", "wasbeer_knikkerbaan_is_stuk"]],
			["kruk", "kruk", ["hint_kijk_bij_de_beer", "hint_het_bordje_op_zijn_kruk", "wasbeer_op_elke_kruk"]],
			["smaak", "voor_banaan", ["hint_kijk_naar_de_potten", "hint_letters_op_de_potten", "banaan_of_amandel"]]]:
		var h := await _begin(2)
		Staat.begin_van(18)
		Staat.gegevens["gebleven"] = H18Stand.bij(q[0])
		h.speel(18)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._hints, r._wacht["wat"]], [q[2].slice(0, 2), q[1]], "bij %s" % q[0])
		var zei: Array[String] = []
		for i in 3:
			r._hint()
			for j in 400:
				if r._spreekt != "" and (zei.is_empty() or zei[-1] != r._spreekt): zei.append(r._spreekt)
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		gelijk(zei, q[2], "zo zegt ze het ook")
		await _eind(h)
