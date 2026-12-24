# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Proef
## Een kind dat niets zegt. Dan doet de hand het: het schrijft wie er op de toeter staat, een letter van het rijtje, en de eerste letter van elk woord.
func test_wie_niets_zegt_schrijft() -> void:
	var u := await _speelt("stil")
	gelijk([u["geteld"].get("lees_hand", 0), u["geteld"].get("schrijf_keer", 0)], [2.0, 13.0], "vier letters meer geschreven")
	gelijk(u["gevraagd"].count(["woord_ranaa"]), 1, "wie al twee keer stil bleef krijgt nog een korte beurt")
	gelijk(u["gevraagd"].count(["naam_baa"]), 2, "ook bij het roepbord; en een keer bij zijn bootje")
	gelijk(u["gevraagd"].slice(-1), [["woord_baabaa"]], "en bij het laatste woord")

## Pas bij het laatste woord wordt het kind stil: dan heeft het nog alle tijd, en komt er eerst hulp.
func test_alleen_stil_bij_baabaa() -> void:
	var u := await _speelt("stil", ["goed", "goed", "goed", "goed", "goed", "goed"])
	gelijk(u["gevraagd"].count(["woord_baabaa"]), 3, "na de namen, en na de stukjes, wordt er weer geluisterd")
	gelijk([u["geteld"].get("lees_stem", 0), u["geteld"].get("lees_hand", 0)], [1.0, 1.0], "een woord gelezen, en een met de hand")
