# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort steeds een stem die het niet kent: een broertje, de tv, of een letter die nog niet lukt. De tweede stem telt altijd.

var gevraagd: Array = []
func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(3)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	gelijk(gevraagd.count(["naam_baa"]), 2, "bij elke letter een tweede kans")
	gelijk(gevraagd.count(["woord_naar"]), 2, "en bij het woord ook")
	gelijk([Staat.gegevens["geteld"].get("schrijf_keer", 0), Staat.gegevens["geteld"].get("lees_stem", 0)], [4.0, 1.0], "het hoeft niets extra te schrijven")
