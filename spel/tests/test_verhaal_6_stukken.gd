# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een nagemaakt hoofdstukje met elk spelletje van verhaal 6 speelt van begin tot eind, met elk soort kind (tests/nep/hoofdstuk28.gd).

func test_elk_soort_kind() -> void:
	Hoofd.boek = {28: "res://tests/nep/hoofdstuk28.gd"}
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(28)
		for t: String in ["lichtje", "keel", "schelpen", "sleep", "mist", "straal", "spelen", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	Hoofd.boek = {}

## En een kind dat alles door elkaar doet, ook weglopen midden in een spelletje.
func test_door_elkaar() -> void:
	Hoofd.boek = {28: "res://tests/nep/hoofdstuk28.gd"}
	for z in 6: await _zwerf(28, z)
	Hoofd.boek = {}
