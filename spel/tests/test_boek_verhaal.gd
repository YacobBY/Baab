# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het boek en je boekje in een verhaal (nep/hoofdstuk11.gd): elk soort kind komt er, ook wie door elkaar tikt, bladert, en midden in een stuk weggaat.

const STAPPEN := ["boekje", "licht", "naam", "erin", "papier", "bord", "klaar"]

## Tot verhaal 3 zijn deur op het beginscherm heeft speelt het nagemaakte hoofdstukje als het laatste van verhaal 2.
static func nummer() -> int: return 11 if Staat.BEGIN.has(11) and load("res://schermen/titel/titel.gd").WOORD.has(3) else 10
func _nep() -> void: Hoofd.boek = {nummer(): "res://tests/nep/hoofdstuk11.gd"}
func _weer_echt() -> void: Hoofd.boek = {}

func test_elk_soort_kind() -> void:
	_nep()
	for q: String in ["goed", "stil", "geen", "stem"]:
		oor = q
		var stappen := await _volgt_de_hints(nummer())
		for t: String in STAPPEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	_weer_echt()

func test_door_elkaar() -> void:
	_nep()
	var weg := 0
	for z in 10:
		grillig = [0.15, 0.35][z / 2 % 2]
		await _zwerf(nummer(), z)
		weg += weg_geweest
	waar(weg > 5, "ze gingen vaak genoeg midden in een stuk weg: %d keer" % weg)
	_weer_echt()

func test_weg_op_elk_beeld() -> void:
	_nep()
	await _weg_op_elk_beeld(nummer(), 9)
	_weer_echt()
