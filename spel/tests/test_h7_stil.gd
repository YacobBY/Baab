# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 7 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde. Wie niets zegt schrijft van elk woord de eerste letter.

func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	gelijk(Staat.gegevens["planten"].size(), 4, "de vier planten staan er")
	var telt := {}
	for k: String in ["roep_goed", "roep_stem", "roep_hand", "roep_zelf", "lees_stem", "lees_hand"]: if Staat.gegevens["geteld"].has(k): telt[k] = int(Staat.gegevens["geteld"][k])
	return [["noen", "baa", "taa", "waaw"].map(func(l: String) -> int: return Staat.gegevens["geschreven"][l].values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)), telt]

func test_wie_niets_zegt() -> void:
	oor = "stil"
	gelijk(_hoe(await _volgt_de_hints(7)), [[2, 2, 3, 1], {"lees_hand": 3}], "bij banaat schrijft het Baa, bij nabaat Noen, en bij toet Taa")

func test_zonder_microfoon() -> void:
	oor = "geen"
	gelijk(_hoe(await _volgt_de_hints(7)), [[2, 2, 3, 1], {"lees_hand": 3}], "net zo veel als een kind dat niets zegt")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	gelijk(_hoe(await _volgt_de_hints(7)), [[1, 1, 2, 1], {"lees_stem": 3}], "de tweede keer telt elke stem, en het kind schrijft niets extra")
