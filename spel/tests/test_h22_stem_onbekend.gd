# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 22 steeds een stem die het niet kent: een broertje, de tv, of een letter die nog niet lukt. De tweede stem telt altijd.

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(22)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	for q: Array in [[["naam_sien", "naam_raa"], 2], [["naam_raa"], 2], [["naam_chaa"], 2], [["naam_djiem"], 4], [["woord_djisr"], 2], [["woord_djabal"], 2], [["woord_djaras"], 2]]: gelijk(gevraagd.count(q[0]), q[1], "een tweede kans bij %s" % [q[0]])
