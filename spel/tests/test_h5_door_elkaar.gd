# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 5 met kinderen die alles door elkaar doen: overal op tikken, om hulp vragen, niets zeggen, en midden in het verhaal weggaan en terugkomen. Ze komen er allemaal.

func test_twintig_kinderen() -> void:
	var weg := 0
	for z in 20:
		await _zwerf(5, z)
		weg += weg_geweest
	waar(weg > 10, "ze gingen vaak genoeg midden in het verhaal weg: %d keer" % weg)

## Wie alleen doet waar Stip naar wijst komt er zonder omweg, met en zonder stem.
func test_wie_de_hints_volgt() -> void:
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(5)
		for t: String in ["lucht", "boten", "rana_slaapt", "nabil", "verf", "bord", "dank", "briefje", "poort", "nacht", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])

## Waar het kind ook op tikt als het een kleur mag kiezen: daarna gaat het verhaal gewoon verder.
func test_alle_standen() -> void:
	var naar := await _alle_standen(5)
	waar(naar.size() >= 2, "er is een keuze, en een einde: %s" % [naar.keys()])
