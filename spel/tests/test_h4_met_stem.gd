# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Proef
## Een kind dat alles goed zegt: het oor luistert zeven keer, en het kind schrijft alleen wat bij het verhaal hoort.
func test_met_stem() -> void:
	var u := await _speelt("goed")
	gelijk(u["gevraagd"], [["naam_baa"], ["naam_noen"], ["naam_raa"], ["woord_ranaa"], ["naam_baa"], ["naam_alif"], ["woord_baabaa"]], "waar het oor op wacht")
	gelijk([u["geteld"].get("lees_stem", 0), u["geteld"].get("schrijf_keer", 0)], [2.0, 9.0], "twee woorden gelezen; geschreven: twee keer zwaaien, twee streepjes op de toeter, en het bord met drie letters en twee streepjes")
	gelijk(u["geschreven"]["streepje"], {"gleuf": 1, "pijlen": 3, "hoofd": 0}, "het streepje: een keer in de gleuf, en dan met de pijlen")
	gelijk(u["geschreven"]["noen"], {"gleuf": 0, "pijlen": 2, "hoofd": 0}, "Noen groot in de lucht, en op het bord")
	gelijk(u["geschreven"]["baa"], {"gleuf": 0, "pijlen": 1, "hoofd": 0}, "Baa groot in de lucht: in hoofdstukje 5 moet hij als eerste uit het hoofd")
	for l: String in ["alif", "raa"]: gelijk(u["geschreven"][l], {"gleuf": 0, "pijlen": 1, "hoofd": 0}, l + " op het bord")
