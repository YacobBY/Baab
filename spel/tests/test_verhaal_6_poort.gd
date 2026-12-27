# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het nagemaakte hoofdstukje 26 (tests/nep/hoofdstuk26.gd) speelt van begin tot eind, met elk soort kind, ook als de plek, de zinnen en de stemmen er nog niet zijn.

const Zeeplekken := preload("res://tests/nep/zeeplekken.gd")
const TAKEN := ["begin", "wakker", "haak", "haa", "schelpen", "poort", "palm", "honing", "zeil", "klaar"]

func _boek(ja: bool) -> void:
	Hoofd.boek = {26: "res://tests/nep/hoofdstuk26.gd"} if ja else {}
	if not ja: Zeeplekken.ruim_op()

func test_wie_de_hints_volgt() -> void:
	_boek(true)
	for q: String in ["goed", "stil", "geen", "stem"]:
		oor = q
		var stappen := await _volgt_de_hints(26)
		for t: String in TAKEN: waar(t in stappen, "%s: %s is geweest (%s)" % [q, t, stappen])
	waar("haa_dik" in Staat.gegevens["thuis"], "de diepe Haa is thuis")
	gelijk(Staat.woorden().slice(-4), Staat.LEEST[26], "en het las alle vier de borden")
	gelijk(Staat.tas, Staat.BEGIN[27]["tas"], "de honingpot zit in de tas, zoals hoofdstukje 27 begint")
	_boek(false)
