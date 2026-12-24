# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 10 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde. Wie niets zegt schrijft wat meer.

## Hoe vaak het kind elke letter schreef, en hoe er geroepen en gelezen werd.
func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	waar(EigenBord.is_er("bankje") and Staat.tas == ["kwast", "briefje_waaw"], "met een eigen bord, en op het briefje is Waaw wakker: %s" % [Staat.tas])
	var schreef := {}
	for l: String in ["taa", "waaw", "daal", "jaa", "baa", "noen", "alif", "streepje"]: schreef[l] = Staat.gegevens["geschreven"].get(l, {}).values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)
	var telt := {}
	for k: String in ["roep_goed", "roep_stem", "roep_hand", "roep_zelf", "lees_stem", "lees_hand"]: if Staat.gegevens["geteld"].has(k): telt[k] = int(Staat.gegevens["geteld"][k])
	return [schreef, telt]

const VLOT := {"taa": 2, "waaw": 2, "daal": 1, "jaa": 1, "baa": 1, "noen": 1, "alif": 1, "streepje": 2}      ## het gat, de lucht, en het bord van het bankje
const EXTRA := {"taa": 2, "waaw": 3, "daal": 2, "jaa": 1, "baa": 2, "noen": 2, "alif": 1, "streepje": 2}      ## en van elk woord de eerste letter, met Waaw op het briefje

func test_wie_het_meteen_goed_roept() -> void:
	oor = "goed"
	gelijk(_hoe(await _volgt_de_hints(10)), [VLOT, {"roep_goed": 1, "lees_stem": 3}], "")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	gelijk(_hoe(await _volgt_de_hints(10)), [VLOT, {"roep_stem": 1, "lees_stem": 3}], "de tweede keer telt elke stem, en het kind schrijft niets extra")

func test_wie_niets_zegt() -> void:
	oor = "stil"
	gelijk(_hoe(await _volgt_de_hints(10)), [EXTRA, {"roep_hand": 1, "lees_hand": 3}], "van elk woord schrijft het de eerste letter, en Waaw van het briefje")

func test_zonder_microfoon() -> void:
	oor = "geen"
	gelijk(_hoe(await _volgt_de_hints(10)), [EXTRA, {"roep_hand": 1, "lees_hand": 3}], "net zo veel als een kind dat niets zegt")
