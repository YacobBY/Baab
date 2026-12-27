# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 34 steeds een stem die het niet kent: een broertje, de tv, of een dikke letter die nog dun klinkt. De tweede stem telt altijd.

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(34)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	for wat: String in ["woord_chatt", "woord_ilaa", "woord_noeqta"]: waar(gevraagd.count([wat]) >= 2, "een tweede kans bij %s: %d" % [wat, gevraagd.count([wat])])
