# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 25 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde, en het schrijft niets extra, want op elk bord schreef het net zelf.

const SCHREEF := {"faa": 2, "chaa": 1, "djiem": 1, "dhaal": 1, "marboeta": 2, "haa": 1, "daal": 1, "jaa": 1}      ## het blad, de naam van de stad, de lucht, en je eigen bordje

func test_elk_soort_oor() -> void:
	for q: String in ["goed", "stem", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(25)
		gelijk(stappen[-1], "klaar", "%s: het hoofdstukje is uit" % q)
		var schreef := {}
		for l: String in SCHREEF: schreef[l] = Staat.gegevens["geschreven"].get(l, {}).values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)
		gelijk(schreef, SCHREEF, "%s: hoe vaak het elke letter schreef" % q)
		gelijk([EigenBord.is_er("cadeau"), Staat.gegevens["klaar"]], [true, [25]], "%s: met een eigen bordje, en bewaard" % q)
