# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stukproef
extends Zwerfproef
## Vier nagemaakte hoofdstukjes met elk nieuw spelstuk van verhaal 5, elk op zijn eigen plek, spelen van begin tot eind, met elk soort kind (tests/nep/hoofdstuk22.gd tot en met hoofdstuk25.gd).
## In vier bestanden, want die draaien naast elkaar: test_verhaal_5_stukken_1.gd en _2.gd, test_verhaal_5_door_elkaar_1.gd en _2.gd.

const STUKKEN := {22: ["naam", "bel", "spelen", "klaar"], 23: ["streepje", "helften", "belletjes", "spelen", "klaar"], 24: ["deeg", "strooien", "groeit", "spelen", "klaar"], 25: ["touw", "goud", "strooien", "wie", "spelen", "klaar"]}

func _speelt(nr: int) -> void:
	Hoofd.boek = {nr: "res://tests/nep/hoofdstuk%d.gd" % nr}
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(nr)
		for t: String in STUKKEN[nr]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	Hoofd.boek = {}

## Een kind dat alles door elkaar doet, weggaat en terugkomt: het komt er altijd uit.
func _door_elkaar(nr: int) -> void:
	Hoofd.boek = {nr: "res://tests/nep/hoofdstuk%d.gd" % nr}
	for z in 6: await _zwerf(nr, z)
	Hoofd.boek = {}
