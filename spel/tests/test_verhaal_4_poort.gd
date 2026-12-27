# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het nagemaakte hoofdstukje 16 (tests/nep/hoofdstuk16.gd) speelt van begin tot eind, met elk soort kind, ook als de plek, de streken en de stemmen er nog niet zijn.

const Strandplekken := preload("res://tests/nep/strandplekken.gd")
const TAKEN := ["begin", "pan", "moenier", "druppels", "sjien", "thee", "poort", "klaar"]

func _boek(ja: bool) -> void:
	Hoofd.boek = {16: "res://tests/nep/hoofdstuk16.gd"} if ja else {}
	if not ja: Strandplekken.ruim_op()

func test_wie_de_hints_volgt() -> void:
	_boek(true)
	for q: String in ["goed", "stil", "geen", "stem"]:
		oor = q
		var stappen := await _volgt_de_hints(16)
		for t: String in TAKEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	waar("sjien" in Staat.gegevens["thuis"], "Sjien is thuis")
	gelijk(Staat.woorden().slice(-2), ["sjaaj", "sjams"], "en het las allebei de woorden")
	_boek(false)
