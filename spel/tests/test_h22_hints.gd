# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 2 in docs/VERHAAL-5.md: eerst waar, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens.

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # waar het verhaal op wacht, waar ze naar wijst, en wat ze zegt
			["bel", "verrebel", ["hint_omhoog", "hint_boven_op_de_berg", "kijk_eens_naar_de_bel"]],
			["brug", "brug", ["hint_water", "hint_het_bord_van_de_brug", "nu_weet_je_wie_hier_slaapt"]],
			["touw", "touw", ["hint_kijk_bij_de_bel", "hint_er_hangt_een_touw_aan", "trek_maar_aan_het_touw"]]]:
		var h := await _begin(2)
		Staat.begin_van(22)
		Staat.gegevens["gebleven"] = H22Stand.bij(q[0])
		h.speel(22)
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
