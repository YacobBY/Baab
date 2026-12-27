# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 33 steeds een stem die het niet kent: een broertje, de tv, of een klank uit de keel die nog niet lukt. De tweede stem telt altijd.
## En Dhaal en Zaa klinken bijna hetzelfde: vraagt het verhaal Dhaal, dan telt Zaa ook, en bij Zaa alleen Zaa zelf (zijn dunne broer ligt in het oor bij "lijkt erop").

var gevraagd: Array = []

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(33)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	for q: Array in [["naam_taa_dik", 2], ["naam_dhaa_dik", 4], ["naam_ajn", 2], ["woord_naddhaara", 2], ["woord_alaa", 2], ["woord_halwaa", 2]]: gelijk(gevraagd.count([q[0]]), q[1], "een tweede kans bij %s" % q[0])
	gelijk(gevraagd.filter(func(l: Array) -> bool: return "naam_dhaal" in l).size(), 2, "en Dhaal, waar Zaa ook goed is: %s" % [gevraagd])
