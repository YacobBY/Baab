# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 35 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde. Alleen van de twee plankjes die het voor het eerst leest schrijft wie
## niets zegt de eerste letter (Taa en Ajn); op het bord van de deur schreef het net zelf.

func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	var schreef := {}
	for l: String in Staat.gegevens["geschreven"]: schreef[l] = Staat.gegevens["geschreven"][l].values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)
	var telt := {}
	for k: String in ["lees_stem", "lees_hand"]: if Staat.gegevens["geteld"].has(k): telt[k] = int(Staat.gegevens["geteld"][k])
	return [schreef, telt]

const VLOT := {"daad": 2, "saad": 1, "taa_dik": 1, "dhaa_dik": 1}      ## het bord van de deur, en het glas

func _gelijk(is_: Array, moet: Array, wat: String) -> void:
	for k: String in moet[0]: gelijk(is_[0].get(k, 0), moet[0][k], "%s: %s" % [wat, k])
	gelijk(is_[0].size(), moet[0].size(), "%s: en meer schreef het niet: %s" % [wat, is_[0]])
	gelijk(is_[1], moet[1], wat + ": hoe er gelezen werd")

func test_wie_het_meteen_goed_roept() -> void:
	oor = "goed"
	_gelijk(_hoe(await _volgt_de_hints(35)), [VLOT, {"lees_stem": 3}], "goed")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	_gelijk(_hoe(await _volgt_de_hints(35)), [VLOT, {"lees_stem": 3}], "stem")

func test_wie_niets_zegt() -> void:
	oor = "stil"
	_gelijk(_hoe(await _volgt_de_hints(35)), [VLOT.merged({"taa": 1, "ajn": 1}), {"lees_hand": 3}], "stil")

func test_zonder_microfoon() -> void:
	oor = "geen"
	_gelijk(_hoe(await _volgt_de_hints(35)), [VLOT.merged({"taa": 1, "ajn": 1}), {"lees_hand": 3}], "zonder")
