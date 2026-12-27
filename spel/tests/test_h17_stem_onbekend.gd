# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 17 steeds een stem die het niet kent: een broertje, de tv, of een letter die nog niet lukt. De tweede stem telt altijd.

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(17)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	for q: Array in [[["naam_waaw"], 2], [["naam_miem"], 2], [["naam_sjien"], 2], [["naam_thaa"], 4], [["woord_boem"], 2], [["woord_thoem"], 2], [["woord_nawm"], 2]]: gelijk(gevraagd.count(q[0]), q[1], "een tweede kans bij %s" % [q[0]])
