# SPDX-License-Identifier: GPL-3.0-or-later
extends H2Kind
## De tabel "Hints" bij hoofdstukje 2 in docs/VERHAAL.md: eerst op welke plek, dan bij wie of wat, en dan wijst Stip het aan.
func test_de_tabel() -> void:
	for q: Array in [                                        # stuk, in de tas, waar het kind is, wat ze zegt, en waar ze naar wijst
			["nabil", [], "plein", ["hint_bij_de_deur", "hint_grijze_rug"], "dier:nabil"],
			["nabil", [], "kade", ["hint_op_het_plein", "hint_bij_de_deur", "hint_grijze_rug"], "uitgang:plein"],
			["raam", [], "plein", ["hint_bij_de_deur"], "raam"],
			["nest", [], "plein", ["hint_omhoog", "hint_schoorsteen"], "nest"],
			["pet", [], "plein", ["hint_op_de_kade", "hint_lege_kruk"], "uitgang:kade"],
			["pet", [], "kade", ["hint_lege_kruk"], "kruk"],
			["pet", ["pet"], "plein", ["hint_bij_de_deur", "hint_bij_nabil"], "dier:nabil"],
			["pet", ["pet"], "kade", ["hint_op_het_plein", "hint_bij_de_deur", "hint_bij_nabil"], "uitgang:plein"],
			["baba", [], "plein", ["hint_bij_de_deur"], "deur"],
			["baba", [], "kade", ["hint_op_het_plein", "hint_bij_de_deur"], "uitgang:plein"],
			["kwast", [], "plein", ["hint_bij_de_deur", "hint_bij_baba"], "dier:baba"]]:
		var r := await _bij(q[0], q[1])
		var rustig := func() -> bool: return r.wachten.wacht_nu and r.wachten._los == null and r._wacht["soort"] == "tik" and r._spreekt == "" and r._tussendoor.is_empty()
		await _speel_door(rustig, func(_r: Regie) -> bool: return true)
		if q[2] != r.reis.plek:
			await r.reis.ga(q[2])
			await _speel_door(rustig, func(_r: Regie) -> bool: return true)
		gelijk([r._hints, r._wacht["wat"]], [q[3], q[4]], "%s met %s, op %s" % q.slice(0, 3))
		zei.clear()
		for i in q[3].size() + 1:
			r._hint()
			await _speel_door(rustig, func(_r: Regie) -> bool: return true)
		gelijk(zei.slice(0, q[3].size()), q[3], "zo zegt ze het ook")
		waar(zei.size() > q[3].size(), "en dan vraagt ze het nog eens: %s" % [zei])
		await _klaar()

## Vertelde Stip net nog iets, dan gaan haar hints daarna over wat er nu te doen is, en niet meer over wat er eerst was. Ook haar vraag is de nieuwe.
func test_na_wat_stip_vertelt() -> void:
	for q: Array in [["nabil", "dag_nabil", ["hint_bij_de_deur", "hint_grijze_rug"], "nabil_de_bootjes"], ["nest", "fluister", ["hint_omhoog", "hint_schoorsteen"], "wie_heeft_er_een_boven"]]:
		var r := await _bij(q[0], [], "goed", [q[1]])
		var rustig := func() -> bool: return r.is_af(q[1]) and r.wachten.wacht_nu and r.wachten._los == null and r._wacht["soort"] == "tik" and r._spreekt == "" and r._tussendoor.is_empty()
		await _speel_door(rustig, func(_r: Regie) -> bool: return true)
		zei.clear()
		for i in 3:
			r._op_dier("maatje")
			await _speel_door(rustig, func(_r: Regie) -> bool: return true)
		gelijk(zei, q[2] + [q[3]], "drie keer een tik op Stip, na %s" % q[1])
		await _klaar()

## Weet het kind niet waar het lichtje van Baa hoort, dan wijst Stip op de tas, dan op Baa, en dan springt hij eruit. Bij een tik op Stip, en ook als het stil blijft.
func test_het_puntje_van_baa() -> void:
	for hoe: String in ["een tik op Stip", "vanzelf"]:
		var r := await _bij("deur")
		var wacht := func() -> bool: return r.vlak != null and is_instance_valid(r.vlak) and r.vlak.stand()["romp"] and r.vlak.stand()["fase"] == "schrijft" and r._spreekt == ""
		await _speel_door(wacht, func(_r: Regie) -> bool: return r.vlak != null and is_instance_valid(r.vlak) and r.vlak._romp)      # het tandje staat er; nu denkt het na
		zei.clear()
		var baa := [false]
		for s: float in [6.5, 12.5, 20.5, 27.5, 34.5, 41.5] if hoe == "vanzelf" else [1.0, 2.0, 3.0]:
			if hoe == "vanzelf": r.vlak._stil = s                 # zo lang doet het al niets
			else: r.paneel.getikt.emit("ballon")
			await beelden(3)
			await _speel_door(wacht, func(_r: Regie) -> bool: return true)
			baa[0] = r.bordwerk()._erbij is LetterFiguur
			waar(not baa[0] or s in [3.0, 41.5], "%s, %s: Baa blijft nog in de tas" % [hoe, s])
		var hints := []
		for z in zei: if z.begins_with("hint_") and not z in hints: hints.append(z)
		gelijk([hints, baa[0]], [["hint_op_je_tas", "hint_tik_op_baa"], true], hoe)
		await _speel_door(func() -> bool: return r.is_af("deur"))
		gelijk(r.paneel.getikt.get_connections().size(), 1, "daarna luistert er niemand meer mee")
		await _klaar()
