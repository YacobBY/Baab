# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 32 steeds een stem die het niet kent: een broertje, de tv, of een letter die nog niet lukt. De tweede stem telt altijd.
## En Taa en de dikke Taa klinken voor het oor bijna gelijk: tussen de twee zit altijd genoeg.

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(32)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	print(gevraagd)
	for q: Array in [[["naam_miem", "naam_raa"], 2], [["woord_matar"], 2], [["woord_qitt"], 2]]: gelijk(gevraagd.count(q[0]), q[1], "een tweede kans bij %s" % [q[0]])
	waar(gevraagd.any(func(q: Array) -> bool: return q == ["naam_taa", "naam_taa_dik"]), "roept het kind meteen dik, dan telt dat ook")
