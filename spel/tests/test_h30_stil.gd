# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 30 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde. Alleen van de lijst van Nabil schrijft wie niets zegt de eerste
## letter: op de andere twee borden schreef het net zelf.

func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	waar(EigenBord.is_er("welkom"), "met een eigen bord boven de haven")
	var schreef := {}
	for l: String in Staat.gegevens["geschreven"]: schreef[l] = Staat.gegevens["geschreven"][l].values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)
	var telt := {}
	for k: String in ["lees_stem", "lees_hand"]: if Staat.gegevens["geteld"].has(k): telt[k] = int(Staat.gegevens["geteld"][k])
	return [schreef, telt]

const VLOT := {"ghajn": 2, "hamza": 1, "haa_dik": 2, "qaaf": 1, "ajn": 1, "miem": 1, "raa": 1, "baa": 1, "anstreepjes": 1, "alif": 1}      ## de pijp, de fontein, de lucht, en je eigen bord

func _gelijk(is_: Array, moet: Array, wat: String) -> void:
	for k: String in moet[0]: gelijk(is_[0].get(k, 0), moet[0][k], "%s: %s" % [wat, k])
	gelijk(is_[0].size(), moet[0].size(), "%s: en meer schreef het niet: %s" % [wat, is_[0]])
	gelijk(is_[1], moet[1], wat + ": hoe er gelezen werd")

func test_wie_het_meteen_goed_roept() -> void:
	oor = "goed"
	_gelijk(_hoe(await _volgt_de_hints(30)), [VLOT, {"lees_stem": 3}], "goed")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	_gelijk(_hoe(await _volgt_de_hints(30)), [VLOT, {"lees_stem": 3}], "stem")

func test_wie_niets_zegt() -> void:
	oor = "stil"
	_gelijk(_hoe(await _volgt_de_hints(30)), [VLOT.merged({"djiem": 1}), {"lees_hand": 3}], "stil")

func test_zonder_microfoon() -> void:
	oor = "geen"
	_gelijk(_hoe(await _volgt_de_hints(30)), [VLOT.merged({"djiem": 1}), {"lees_hand": 3}], "zonder")
