# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het nagemaakte hoofdstukje 21 (tests/nep/hoofdstuk21.gd) speelt van begin tot eind, met elk soort kind, ook als de plek, de streken en de stemmen er nog niet zijn.

const Bakkerplekken := preload("res://tests/nep/bakkerplekken.gd")
const TAKEN := ["begin", "inkt", "wakker", "slaapt", "chaa", "brood", "vlaggetje", "mand", "klaar"]

func _boek(ja: bool) -> void:
	Hoofd.boek = {21: "res://tests/nep/hoofdstuk21.gd"} if ja else {}
	if not ja: Bakkerplekken.ruim_op()

func test_wie_de_hints_volgt() -> void:
	_boek(true)
	for q: String in ["goed", "stil", "geen", "stem"]:
		oor = q
		var stappen := await _volgt_de_hints(21)
		for t: String in TAKEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	waar("chaa" in Staat.gegevens["thuis"], "Chaa is thuis")
	gelijk(Staat.woorden().slice(-2), ["choebz", "chajr"], "en het las allebei de woorden")
	gelijk(Staat.tas, Staat.BEGIN[22]["tas"], "de mand met brood zit in de tas, zoals hoofdstukje 22 begint")
	_boek(false)
