# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 31 steeds een stem die het niet kent: een broertje, de tv, of een dikke letter die nog niet lukt. De tweede stem telt altijd.
## En dun en dik klinken bijna hetzelfde: het oor krijgt ze nooit samen op een kaartje, en vraagt ze nooit vlak na elkaar.

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(31)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	for q: Array in [["naam_sien", 2], ["naam_saad", 4], ["woord_boerdj", 2], ["woord_sajf", 2]]: gelijk(gevraagd.count([q[0]]), q[1], "een tweede kans bij %s" % q[0])
	waar(not gevraagd.any(func(l: Array) -> bool: return "naam_sien" in l and "naam_saad" in l), "dun en dik staan nooit samen op een kaartje: %s" % [gevraagd])
