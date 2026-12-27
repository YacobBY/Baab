# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 24 steeds een stem die het niet kent: een broertje, de tv, of een letter die nog niet lukt. De tweede stem telt altijd. De naam van wie slaapt wordt nooit gekeurd.

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(24)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	for q: Array in [[["naam_taa"], 2], [["naam_faa"], 4], [["naam_dhaal"], 2], [["woord_fie"], 2], [["woord_fiel"], 2], [["woord_chajra"], 2], [[], 1]]: gelijk(gevraagd.count(q[0]), q[1], "een tweede kans bij %s" % [q[0]])
	for q: Array in gevraagd: waar(not "naam_marboeta" in q, "niemand keurt hoe het de naam van de opgerolde Taa zegt")
