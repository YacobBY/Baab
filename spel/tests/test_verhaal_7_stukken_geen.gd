# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een nagemaakt hoofdstukje met elk spelletje van verhaal 7 speelt van begin tot eind (tests/nep/hoofdstuk33.gd). Per soort kind een eigen bestand: dan draaien ze naast elkaar.

func test_van_begin_tot_eind() -> void:
	Hoofd.boek = {33: "res://tests/nep/hoofdstuk33.gd"}
	oor = "geen"
	var stappen := await _volgt_de_hints(33)
	for t: String in ["lampje", "terug", "snuiten", "druppels", "mand", "donker", "lamp", "glas", "leuning", "naam", "spelen", "klaar"]: waar(t in stappen, "%s: %s is geweest (%s)" % [oor, t, stappen])
	Hoofd.boek = {}
