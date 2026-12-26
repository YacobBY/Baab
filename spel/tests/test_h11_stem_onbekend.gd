# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Het oor hoort in hoofdstukje 11 steeds een stem die het niet kent: een broertje, de tv, of een letter die nog niet lukt. De tweede stem telt altijd, en bij *wie ben jij?* is elke stem goed.

var gevraagd: Array = []
var zei := {}
func _kijk_na(r: Regie) -> void:
	super(r)
	zei[r._spreekt] = true

func _eind(h: Hoofd) -> void:
	gevraagd = Oor.gevraagd.duplicate()
	await super(h)

func test_de_tweede_stem_telt() -> void:
	oor = "stem"
	var stappen := await _volgt_de_hints(11)
	gelijk(stappen[-1], "klaar", "het komt er gewoon")
	for q: Array in [["naam_baa", 2], ["naam_alif", 2], ["naam_kaaf", 4], ["woord_kitaab", 2]]: gelijk(gevraagd.count([q[0]]), q[1], "een tweede kans bij %s" % q[0])
	gelijk(gevraagd.count([]), 1, "wie het is mag het kind een keer zeggen, en dat is goed")
	waar(zei.has("leeuw_dat_wil_ik_opschrijven") and not zei.has("leeuw_zo_stil"), "en dat wil het stemmetje opschrijven")
