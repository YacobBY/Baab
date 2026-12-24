# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Proef
## Zonder microfoon: alle stukken komen langs, en aan het eind is alles er: de hut met zijn bord, Baba, de thee, en de nacht.
func test_zonder_microfoon() -> void:
	var u := await _speelt("geen")
	gelijk(u["stappen"], STUKKEN + ["klaar"], "alle stukken, in volgorde")
	gelijk([u["geteld"].get("lees_hand", 0), u["geteld"].get("schrijf_keer", 0)], [2.0, 13.0], "de hand doet wat de stem anders doet")
	gelijk(u["klaar"], [4], "hoofdstukje 4 is uit")
	gelijk([u["beelden"]["dak/hut"][0], u["beelden"]["dak/hutbord"][0], u["beelden"]["dak/roepbord"][0], u["beelden"]["dak/theeblad"][0], u["beelden"]["dak/luik"][0]], ["hut#vast", "hutbord#licht", "roepbord#licht", "theeblad", "luik#dicht"], "zo staat het dak erbij")
	gelijk([u["dieren"]["rana"]["staplek"], u["dieren"]["baba"]["staplek"], u["avond"]], ["rana", "baba", true], "Rana en Baba zijn er, en het is nacht")
