# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 6 steeds een stem die het niet kent: een broertje, de tv, of een letter die nog niet lukt. De tweede stem telt altijd.

var gevraagd: Array = []
func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(6)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	print(gevraagd, Staat.gegevens["geteld"])
	gelijk(gevraagd.count(["naam_taa"]), 2, "bij Taa een tweede kans")
	gelijk(gevraagd.count(["woord_toet"]), 2, "en bij het woord ook")
