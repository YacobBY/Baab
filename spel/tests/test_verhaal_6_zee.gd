# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een nagemaakt hoofdstukje op zee, met alles wat die plek kan, speelt van begin tot eind, met elk soort kind (tests/nep/hoofdstuk29.gd).

const STAPPEN := ["varen", "grijs", "ghajn", "wolk", "schaap", "lucht", "nest", "spelen", "klaar"]

func test_elk_soort_kind() -> void:
	Hoofd.boek = {29: "res://tests/nep/hoofdstuk29.gd"}
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(29)
		for t: String in STAPPEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	Hoofd.boek = {}

func test_door_elkaar() -> void:
	Hoofd.boek = {29: "res://tests/nep/hoofdstuk29.gd"}
	for z in 4: await _zwerf(29, z)
	Hoofd.boek = {}
