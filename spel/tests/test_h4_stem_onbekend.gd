# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Proef
## Er klinkt wel een stem, maar het oor herkent hem niet. De tweede keer telt altijd, en het kind schrijft niets extra.
func test_een_stem_die_niet_herkend_wordt_telt_de_tweede_keer() -> void:
	var u := await _speelt("stem")
	for wat: String in ["naam_raa", "woord_ranaa", "woord_baabaa"]: gelijk(u["gevraagd"].count([wat]), 2, "%s: twee keer geluisterd" % wat)
	gelijk(u["gevraagd"].count(["naam_baa"]), 4, "Baa: twee keer bij zijn bootje, en twee keer bij het roepbord")
	gelijk([u["geteld"].get("lees_stem", 0), u["geteld"].get("schrijf_keer", 0)], [2.0, 9.0], "beide woorden gelezen, en niets extra geschreven")
