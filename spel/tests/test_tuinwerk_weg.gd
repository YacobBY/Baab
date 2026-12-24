# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## De spelstukken van verhaal 2 achter elkaar (nep/tuinstukje.gd), met kinderen die ergens anders op tikken, zomaar spelen, en midden in een stuk weggaan en terugkomen.

func _boek() -> void: Hoofd.boek = {7: "res://tests/nep/tuinstukje.gd"}
func _weer_echt() -> void: Hoofd.boek = {}

func test_elk_soort_kind() -> void:
	_boek()
	for q: String in ["goed", "stil", "geen", "stem"]:
		oor = q
		var stappen := await _volgt_de_hints(7)
		for t: String in ["vegen", "groeien", "ruilen", "gat", "stap", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	_weer_echt()

## Een stuk duurt hier lang, en wie weggaat begint er weer aan. Zo grillig als in de andere hoofdstukjes komt een kind er dus pas aan het eind uit: dan duurt dit acht minuten.
func test_door_elkaar() -> void:
	_boek()
	var weg := 0
	for z in 6:
		grillig = [0.1, 0.25][z / 2 % 2]
		await _zwerf(7, z)
		weg += weg_geweest
	waar(weg > 5, "ze gingen vaak genoeg midden in een stuk weg: %d keer" % weg)
	_weer_echt()

## Op elk elfde beeld. Op elk derde duurt dit vijf minuten; dat was op 24 december ook goed.
func test_weg_op_elk_beeld() -> void:
	_boek()
	await _weg_op_elk_beeld(7, 11)
	_weer_echt()
