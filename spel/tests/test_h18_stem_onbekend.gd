# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 18 steeds een stem die het niet kent: een broertje, de tv, of een letter die nog niet lukt. De tweede stem telt altijd.

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(18)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	for q: Array in [["naam_raa", 2], ["woord_kathier", 2], ["woord_kabier", 2], ["woord_doebb", 2], ["woord_mawz", 2]]: gelijk(gevraagd.count([q[0]]), q[1], "een tweede kans bij %s: %s" % [q[0], gevraagd])
