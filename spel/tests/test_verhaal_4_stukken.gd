# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een nagemaakt hoofdstukje met elk nieuw spelstuk van verhaal 4 speelt van begin tot eind, met elk soort kind (tests/nep/hoofdstuk18.gd).

func test_elk_soort_kind() -> void:
	Hoofd.boek = {18: "res://tests/nep/hoofdstuk18.gd"}
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(18)
		for t: String in ["mond", "bed", "baan", "kar", "smaak", "spelen", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
		waar("zaaj" in Staat.gegevens["thuis"], "en Zaaj is thuis")
	Hoofd.boek = {}
