# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 26 steeds een stem die het niet kent: een broertje, de tv, of een klank uit de keel die nog niet lukt. De tweede stem telt altijd.
## En de twee Haa's klinken bijna hetzelfde: het oor krijgt ze nooit vlak na elkaar. Het vraagt de lichte hier helemaal niet.

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(26)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	for q: Array in [["naam_baa", 2], ["naam_raa", 2], ["naam_haa_dik", 4], ["woord_bahr", 2], ["woord_nachl", 2], ["woord_nahl", 2]]: gelijk(gevraagd.count([q[0]]), q[1], "een tweede kans bij %s" % q[0])
	waar(not gevraagd.any(func(l: Array) -> bool: return "naam_haa" in l), "de lichte Haa vraagt het oor hier nooit: %s" % [gevraagd])
