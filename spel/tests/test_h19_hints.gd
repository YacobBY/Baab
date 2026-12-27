# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De tabel "Hints" bij hoofdstukje 4 in docs/VERHAAL-4.md: eerst waar, dan wat, en dan wijst Stip het aan, en vraagt ze het nog eens.

func test_de_tabel() -> void:
	oor = "goed"
	for q: Array in [                                        # wat er al af is, waar ze naar wijst, en wat ze zegt
			["puft", "hut", ["hint_bij_de_handdoeken", "hint_de_donkere_ingang", "wie_puft_daar"]],
			["zwem", "hokjesbord", ["hint_bij_de_hokjes", "hint_letters_naast_de_deur", "dat_vroeg_baba_ook_al"]]]:
		var h := await _begin(2)
		Staat.begin_van(19)
		Staat.gegevens["gebleven"] = H19Stand.na(q[0])
		h.speel(19)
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

## Thaa schrijft het kind uit het hoofd. Vraagt het Stip om hulp, dan zegt ze eerst waar het kan spieken, en daarna ligt je boekje open bij Thaa.
func test_een_letter_uit_het_hoofd() -> void:
	oor = "goed"
	var h := await _begin(2)
	Staat.begin_van(19)
	Staat.gegevens["gebleven"] = H19Stand.na("mand")
	h.speel(19)
	var r: Regie = h.regie
	for i in 600:
		await beelden()
		r = h.regie
		if r._wacht["soort"] == "schrijf" and r._spreekt == "" and r._tussendoor.is_empty(): break
	gelijk([r._wacht["soort"], r._wacht["wat"], r.vlak.hulp], ["schrijf", "thaa", "hoofd"], "het kind schrijft Thaa")
	for zin: String in ["hint_in_je_boekje", "hint_tik_op_de_letter"]:
		var zei := []
		r.paneel.getikt.emit("ballon")
		for i in 200:
			await beelden()
			if r._spreekt != "": zei.append(r._spreekt)
			elif not zei.is_empty(): break
		waar(zin in zei, "ze zegt %s: %s" % [zin, zei])
	waar(r.paneel.boekje_is_open(), "en nu ligt je boekje open")
	await _eind(h)
