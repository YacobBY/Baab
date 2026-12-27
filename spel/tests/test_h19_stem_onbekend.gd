# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 19 steeds een stem die het niet kent: een broertje, de tv, of een letter die nog niet lukt. De tweede stem telt altijd.

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(19)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	for q: Array in [["woord_thiejaab"], ["woord_hoewa"], ["woord_hieja"]]: gelijk(gevraagd.count(q), 2, "een tweede kans bij %s" % [q])
	for q: Array in [["woord_anaa_hoenaa", "woord_anaa"], ["woord_man_hoewa", "woord_man"], ["woord_hoewa_hirr", "woord_hoewa"]]: gelijk(gevraagd.count(q), 2, "ook bij twee woorden: %s" % [q])
