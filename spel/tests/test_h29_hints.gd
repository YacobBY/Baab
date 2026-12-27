# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 4 in docs/VERHAAL-6.md: eerst waar, dan bij wie, en dan wijst Stip het aan, en vraagt ze het nog eens. En bij de lichtjes van de schapen.

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [["oog", "dier:walvis", ["hint_kijk_naar_het_touw", "hint_bij_wie_er_gorgelt", "hij_gorgelt"]], ["vegen", "meeuw", ["hint_omhoog", "hint_meeuw", "daar_mist_nog_iets_de_meeuw"]]]:
		var h := await _begin(2)
		Staat.begin_van(29)
		Staat.gegevens["gebleven"] = H29Zwerver.gebleven(q[0])
		h.speel(29)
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
