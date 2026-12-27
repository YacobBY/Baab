# SPDX-License-Identifier: GPL-3.0-or-later
extends H20proef
## Midden in hoofdstukje 20 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog: de borden, de letters in de stad en de bootjes in de haven, Zayn in de mast,
## Baba in het luik, de pot verf, en zijn eigen bord aan de hut van Rana.

const H20 := preload("res://verhaal/hoofdstuk20.gd")

func test_na_elk_stuk() -> void:
	## stuk, plek, letters in de stad, Zayn is er, Baba zit in het luik, je bord hangt er (en geeft licht), jullie slapen
	for q: Array in [["wand", "werkplaats"], ["winkel", "werkplaats"], ["boven", "dak", 0, false, true, "niets", false], ["lucht_thaa", "dak", 2, false, true, "niets", false], ["lucht_zaaj", "dak", 3, true, true, "niets", false],
			["lucht", "dak", 4, true, true, "niets", false], ["zoekt", "dak", 4, true, true, "niets", false], ["verf", "dak", 4, true, true, "niets", false], ["bord", "dak", 4, true, true, "niets", false],
			["hangt", "dak", 4, true, false, "hierbord", false], ["aan", "dak", 4, true, false, "hierbord#licht", false], ["zwaait", "dak", 4, true, false, "hierbord#licht", false], ["slapen", "dak", 4, true, true, "hierbord#licht", true]]:
		var r := await _na(q[0])
		await _s(0.1)
		gelijk(r.reis.plek, q[1], "na %s: daar is het kind" % q[0])
		if q.size() > 2:
			var stad: Array = r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n is Stadslichtjes)
			gelijk([stad.size(), H20.LETTERS.filter(func(l: String) -> bool: return stad[0].is_aan(l)).size(), r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.wakker).size()], [1, q[2], q[2]], "na %s: de letters in de stad, en hun bootjes" % q[0])
			gelijk(r.wereld.toneel().get_children().filter(func(n: Node) -> bool: return n.get_script() == load("res://ui/zayn.gd")).size(), 1 if q[3] else 0, "na %s: Zayn in de mast" % q[0])
			var baba: Node2D = r.wereld.dier("baba")
			gelijk([baba != null, baba != null and baba.get_parent().name == "trapgat"], [true, q[4]], "na %s: Baba in het luik, of niet" % q[0])
			gelijk(r.wereld.ding("hierbord")["naam"], q[5], "na %s: het grote bord" % q[0])
			gelijk(r.wereld.toneel().find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is EigenBord and n.get_parent() == r.wereld.toneel()).size(), 1 if q[5] != "niets" else 0, "na %s: met jouw letters erop" % q[0])
			gelijk(r.wereld.dier("speler").houding == "slaapt", q[6], "na %s: jullie slapen, of niet" % q[0])
			gelijk(r.wereld.dier("rana").houding, "slaapt", "na %s: en Rana slaapt gewoon door" % q[0])
			gelijk([r.wereld.ding("toeter")["naam"], r.wereld.ding("leitje")["s"].visible], ["ranabriefje", false], "na %s: op de plek van de toeter ligt haar briefje" % q[0])
		else:
			gelijk(r._opschriften["rivier"].is_wakker(), true, "na %s: de rivier is wakker" % q[0])
			gelijk("kaal" in r._opschriften["winkel"].standen, q[0] == "wand", "na %s: en het winkeltje" % q[0])
		await _eind()

## Het pijltje terug, het spel dicht, en later de deur weer door: bij je bord, dat nog aan moet.
func test_weg_bij_je_bord_en_terug() -> void:
	var r := await _na("hangt")
	await _wacht(func() -> bool: return r._wacht["wat"] == "hierbord", "het verhaal wacht op je bord")
	await _uitgepraat()
	for i in 2:
		_tik_midden(r.paneel._deur)
		await _s(0.4)
	await _wacht(func() -> bool: return h.naam == "titel" and not h._wisselt, "de deur")
	Staat.bewaart = true
	Staat.bewaar()
	Staat.bewaart = false
	Staat.gegevens = Staat.LEEG.duplicate(true)
	Staat.laad()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Staat.BESTAND))
	zinnen.clear()
	h.speel(Staat.waar_verder())
	await _wacht(func() -> bool: return h.naam == "wereld" and h.regie != null and h.regie.paneel != null and not h._wisselt, "weer binnen")
	r = h.regie
	await _wacht(func() -> bool: return "tik_op_je_bord_dan_gaat_het_aan" in zinnen, "Stip zegt weer wat het kind kan doen")
	await _tikt("hierbord")
	await _wacht(func() -> bool: return "hij_zwaait_naar_ons" in zinnen, "en hij zwaait")
	await _eind()
