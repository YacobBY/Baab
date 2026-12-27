# SPDX-License-Identifier: GPL-3.0-or-later
extends H25proef
## Midden in hoofdstukje 25 gaat het spel dicht, en later weer open. Het kind komt terug waar het was, en alles staat er nog: het blad, de naam van de stad in goud, de bootjes in de haven, zijn eigen
## bordje, en jij en Stip tussen de zakken meel.

const NIEUW: Array[String] = ["chaa", "djiem", "dhaal", "faa"]

func test_na_elk_stuk() -> void:
	## stuk, wie er is, het blad, het grote bord helemaal goud, bootjes van nu, eigen bordje, het touw, de tafel
	for q: Array in [["thee", ["baba", "bakker"], "blad5#kopjes", false, 0, 0, true, "tafel5"], ["kopje", null, "blad5#licht", false, 0, 0, true, "tafel5"], ["nabil", ["nabil"], "blad5#licht", false, 0, 0, true, "tafel5"],
			["bord", ["nabil"], "blad5#licht", false, 0, 0, true, "tafel5"], ["naam", ["baba", "nabil"], "blad5#licht", true, 0, 0, true, "tafel5"], ["lucht_djiem", [], "blad5#licht", true, 2, 0, true, "tafel5"],
			["pakje", ["baba", "bakker"], "niets", true, 4, 0, false, "tafel5"], ["cadeau", null, "niets", true, 4, 1, false, "tafel5"], ["donker", ["baba"], "niets", true, 4, 1, false, "tafel5#leeg"], ["slapen", null, "niets", true, 4, 1, false, "tafel5#leeg"]]:
		var r := await _na(q[0])
		await _s(0.15)
		if q[1] != null: gelijk(_wie_er_zijn(r), q[1], "na %s: wie er is" % q[0])
		gelijk(r.wereld.ding("blad5")["naam"], q[2], "na %s: het blad" % q[0])
		gelijk(r._opschriften["stad"].standen.all(func(s: String) -> bool: return s == "goud"), q[3], "na %s: de naam van de stad" % q[0])
		gelijk(r.bootjes.filter(func(b: Bootje) -> bool: return is_instance_valid(b) and b.letter in NIEUW).size(), q[4], "na %s: de bootjes" % q[0])
		gelijk(r.wereld.toneel().find_children("*", "Node2D", true, false).filter(func(n: Node) -> bool: return n is EigenBord).size(), q[5], "na %s: je eigen bordje" % q[0])
		gelijk(r._bel != null and r._bel.hangt(), q[6], "na %s: het touw aan de lijn" % q[0])
		gelijk(r.wereld.ding("tafel5")["naam"], q[7], "na %s: de tafel" % q[0])
		gelijk(["speler", "maatje"].filter(func(id: String) -> bool: return not r.wereld.dier(id).visible).size(), 2 if q[0] == "slapen" else 0, "na %s: jij en Stip liggen tussen de zakken, of niet" % q[0])
		await _eind()

## Schreef het kind de laatste letter, en ging het weg voor het las, dan hangt het bord er weer, en leest het nu.
func test_geschreven_en_nog_niet_gelezen() -> void:
	_met_microfoon("goed")
	var r := await _na("goud")
	if await _tot("naam_lezen", "roep"): gelijk([r.bord.woord, "niemand_zei_het_ooit_hardop" in zinnen], ["manaara", true], "het grote bord hangt er")
	await _wacht(func() -> bool: return r.is_af("naam"), "en de stad gaat aan")
	await _eind()
