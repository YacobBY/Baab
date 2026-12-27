# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een nagemaakt hoofdstukje in de laatste nacht (het plein, de kade en de zee), met alles wat daar kan, speelt van begin tot eind, met elk soort kind (tests/nep/hoofdstuk30.gd).

const STAPPEN := ["fontein", "ramen", "bootjes", "lijst", "plank", "zakt", "klaar"]

func test_elk_soort_kind() -> void:
	Hoofd.boek = {30: "res://tests/nep/hoofdstuk30.gd"}
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(30)
		for t: String in STAPPEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	Hoofd.boek = {}

func test_door_elkaar() -> void:
	Hoofd.boek = {30: "res://tests/nep/hoofdstuk30.gd"}
	for z in 4: await _zwerf(30, z)
	Hoofd.boek = {}
