# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 28 steeds een stem die het niet kent. De tweede stem telt altijd.

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(28)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	waar(Staat.is_thuis("ajn"), "en Ajn is thuis")
