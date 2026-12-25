# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 9 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde. Wie niets zegt schrijft wat meer.

## Hoe vaak het kind elke letter schreef, en hoe er geroepen en gelezen werd.
func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	waar("jaa" in Staat.gegevens["thuis"] and not "pakje" in Staat.tas and "briefje" in Staat.tas, "Jaa is thuis, het pakje is bezorgd, en het briefje zit nog in de tas")
	var schreef := {}
	for l: String in ["jaa", "alif", "waaw", "baa", "raa", "daal", "streepje", "istreepje"]: schreef[l] = Staat.gegevens["geschreven"].get(l, {}).values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)
	var telt := {}
	for k: String in ["roep_goed", "roep_stem", "roep_hand", "roep_zelf", "lees_stem", "lees_hand"]: if Staat.gegevens["geteld"].has(k): telt[k] = int(Staat.gegevens["geteld"][k])
	return [schreef, telt]

func test_wie_niets_zegt() -> void:
	oor = "stil"
	gelijk(_hoe(await _volgt_de_hints(9)), [{"jaa": 5, "alif": 0, "waaw": 1, "baa": 2, "raa": 0, "daal": 0, "streepje": 1, "istreepje": 2}, {"roep_hand": 1, "roep_zelf": 2, "lees_hand": 4}], "van het rijtje schrijft het er een, en van elk woord de eerste letter")

func test_zonder_microfoon() -> void:
	oor = "geen"
	gelijk(_hoe(await _volgt_de_hints(9)), [{"jaa": 5, "alif": 0, "waaw": 1, "baa": 2, "raa": 0, "daal": 0, "streepje": 1, "istreepje": 2}, {"roep_hand": 1, "roep_zelf": 2, "lees_hand": 4}], "net zo veel als een kind dat niets zegt")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	gelijk(_hoe(await _volgt_de_hints(9)), [{"jaa": 3, "alif": 0, "waaw": 0, "baa": 0, "raa": 0, "daal": 0, "streepje": 1, "istreepje": 2}, {"roep_stem": 3, "lees_stem": 4}], "de tweede keer telt elke stem, en het kind schrijft niets extra")

func test_wie_het_meteen_goed_roept() -> void:
	oor = "goed"
	gelijk(_hoe(await _volgt_de_hints(9)), [{"jaa": 3, "alif": 0, "waaw": 0, "baa": 0, "raa": 0, "daal": 0, "streepje": 1, "istreepje": 2}, {"roep_goed": 3, "lees_stem": 4}], "zo staat het ook in het verhaal, bij \"geteld\"")
