# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 2 in docs/VERHAAL-7.md: eerst waar, dan bij wat, en dan wijst Stip het aan, en vraagt ze het nog eens.

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # waar het verhaal is, waar ze naar wijst, en wat ze zegt
			["trommel", "trommel", ["hint_wie_doet_tok", "hint_bij_het_krukje", "wie_doet_daar_tok"]],
			["matar", "raam", ["hint_waar_de_regen_is", "hint_het_bord_van_het_raam"]],
			["luikje", "luikje", ["hint_kijk_bij_baba", "hint_het_ronde_deurtje", "baba_daar_wil_ik_in"]]]:
		var h := await _begin(2)
		Staat.begin_van(32)
		Staat.gegevens["gebleven"] = H32Stand.bij(q[0])
		h.speel(32)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._hints, r._wacht["wat"]], [q[2].slice(0, 2), q[1]], "bij %s" % q[0])
		var zei: Array[String] = []
		for i in q[2].size():
			r._hint()
			for j in 400:
				if r._spreekt != "" and (zei.is_empty() or zei[-1] != r._spreekt): zei.append(r._spreekt)
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		gelijk(zei, q[2], "zo zegt ze het ook")
		await _eind(h)
