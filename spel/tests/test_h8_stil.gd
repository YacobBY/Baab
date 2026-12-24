# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 8 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde. Wie niets zegt schrijft wat meer.

## Hoe vaak het kind elke letter schreef, en hoe er geroepen en gelezen werd.
func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	waar(Staat.is_thuis("daal") and not "koffer" in Staat.tas, "Daal is thuis, en de koffer is bij de zusjes")
	var schreef := {}
	for l: String in ["noen", "waaw", "daal", "alif", "raa", "streepje", "krul"]: schreef[l] = Staat.gegevens["geschreven"][l].values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)
	var telt := {}
	for k: String in ["roep_goed", "roep_stem", "roep_hand", "roep_zelf", "lees_stem", "lees_hand"]: if Staat.gegevens["geteld"].has(k): telt[k] = int(Staat.gegevens["geteld"][k])
	return [schreef, telt]

const MEER := {"noen": 3, "waaw": 1, "daal": 3, "alif": 1, "raa": 1, "streepje": 1, "krul": 1}

func test_wie_niets_zegt() -> void:
	oor = "stil"
	gelijk(_hoe(await _volgt_de_hints(8)), [MEER, {"roep_hand": 1, "roep_zelf": 3, "lees_hand": 2}], "van de planten schrijft het er een, en van elk woord de eerste letter")

func test_zonder_microfoon() -> void:
	oor = "geen"
	gelijk(_hoe(await _volgt_de_hints(8)), [MEER, {"roep_hand": 1, "roep_zelf": 3, "lees_hand": 2}], "net zo veel als een kind dat niets zegt")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	gelijk(_hoe(await _volgt_de_hints(8)), [MEER.merged({"noen": 1, "daal": 2}, true), {"roep_stem": 4, "lees_stem": 2}], "de tweede keer telt elke stem, en het kind schrijft niets extra")

func test_wie_het_meteen_goed_roept() -> void:
	oor = "goed"
	gelijk(_hoe(await _volgt_de_hints(8)), [MEER.merged({"noen": 1, "daal": 2}, true), {"roep_goed": 4, "lees_stem": 2}], "")
