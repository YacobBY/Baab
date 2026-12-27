# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 3 in docs/VERHAAL-6.md, waar het verhaal op een tik wacht: eerst bij wie of waar, dan bij wat, en dan wijst Stip het aan, en zegt ze het nog eens.

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar ze naar wijst, en wat ze zegt
			["bult", "dier:walvis", ["hint_kijk_naast_de_boot", "hint_de_grote_blauwe_bult", "een_oog_er_kijkt_iemand"]],
			["slap", "touw", ["hint_kijk_naar_het_touw", "hint_het_bordje_eraan", "dan_zetten_wij_met_erop"]]]:
		var h := await _begin(2)
		H28Stand.leg_klaar(q[0])
		h.speel(28)
		await _tot_rust(h)
		var r: Regie = h.regie
		gelijk([r._hints, r._wacht["wat"]], [q[2].slice(0, 2), q[1]], "met %s af" % q[0])
		var zei: Array[String] = []
		for i in 3:
			r._hint()
			for j in 400:
				if r._spreekt != "" and (zei.is_empty() or zei[-1] != r._spreekt): zei.append(r._spreekt)
				if r._spreekt == "" and r._tussendoor.is_empty(): break
				await beelden()
		gelijk(zei, q[2], "zo zegt ze het ook")
		await _eind(h)
