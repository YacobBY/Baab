# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een nagemaakt hoofdstukje (tests/nep/hoofdstuk12.gd) loopt langs alle drie de plekken van verhaal 3, met elk soort kind. Zijn ze er nog niet alle drie, dan is er niets te lopen.

const Boekplekken := preload("res://tests/nep/boekplekken.gd")
const TAKEN := ["dag", "vis", "klop", "deur", "trommel", "nacht", "wie", "klaar"]

func _er() -> bool:
	Hoofd.boek = {12: "res://tests/nep/hoofdstuk12.gd"}
	return Boekplekken.PLEKKEN.keys().all(Boekplekken.is_er)

func test_wie_de_hints_volgt() -> void:
	if _er(): for q: String in ["goed", "stil", "geen", "stem"]:
		oor = q
		var stappen := await _volgt_de_hints(12)
		for t: String in TAKEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	Hoofd.boek = {}

func test_drie_kinderen_door_elkaar() -> void:
	if _er(): for z in 3: await _zwerf(12, z)
	Hoofd.boek = {}
