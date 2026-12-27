# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Een nagemaakt hoofdstukje op de steiger, met alles wat daar kan, speelt van begin tot eind, met elk soort kind (tests/nep/hoofdstuk27.gd).

const STAPPEN := ["bonk", "honing", "paal", "boot", "mand", "kist", "touw", "weg", "klaar"]

func test_elk_soort_kind() -> void:
	Hoofd.boek = {27: "res://tests/nep/hoofdstuk27.gd"}
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		var stappen := await _volgt_de_hints(27)
		for t: String in STAPPEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	Hoofd.boek = {}

func test_door_elkaar() -> void:
	Hoofd.boek = {27: "res://tests/nep/hoofdstuk27.gd"}
	for z in 4: await _zwerf(27, z)
	Hoofd.boek = {}
