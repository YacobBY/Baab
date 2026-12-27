# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 27 steeds een stem die het niet kent: een broertje, de tv, of een Qaaf die nog niet lukt. De tweede stem telt altijd.

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(27)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	waar(Staat.is_thuis("qaaf") and 27 in Staat.gegevens["klaar"], "en Qaaf is thuis")
