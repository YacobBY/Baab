# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het trapgat in de regen en de deur van de lamp spelen van begin tot eind, met elk soort kind (tests/nep/hoofdstuk34.gd). De zwerver staat in test_verhaal_7_toren_zwerf.gd: dan draaien ze naast elkaar.

const STAPPEN := ["spoor", "trommel", "raam", "luik", "beneden", "donker", "treden", "muur", "haken", "open", "klaar"]

func test_elk_soort_kind() -> void:
	Hoofd.boek = {34: "res://tests/nep/hoofdstuk34.gd"}
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(34)
		for t: String in STAPPEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	Hoofd.boek = {}
