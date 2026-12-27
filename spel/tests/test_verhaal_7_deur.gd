# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het nagemaakte hoofdstukje 31 (tests/nep/hoofdstuk31.gd) speelt van begin tot eind, met elk soort kind, ook als de plekken, de zinnen en de stemmen er nog niet zijn.

const Rotsplekken := preload("res://tests/nep/rotsplekken.gd")
const TAKEN := ["begin", "deur", "hij", "mand", "lampje", "dun", "slak", "saad", "zomer", "klaar"]

func _boek(ja: bool) -> void:
	Hoofd.boek = {31: "res://tests/nep/hoofdstuk31.gd"} if ja else {}
	if not ja: Rotsplekken.ruim_op()

func test_wie_de_hints_volgt() -> void:
	_boek(true)
	for q: String in ["goed", "stil", "geen", "stem"]:
		oor = q
		var stappen := await _volgt_de_hints(31)
		for t: String in TAKEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	waar("saad" in Staat.gegevens["thuis"], "Saad is thuis")
	gelijk(Staat.woorden().slice(-2), Staat.LEEST[31], "en het las allebei de borden")
	gelijk(Staat.tas, Staat.BEGIN[32]["tas"], "het lampje zit in de tas, zoals hoofdstukje 32 begint")
	_boek(false)
