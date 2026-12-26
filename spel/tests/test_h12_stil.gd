# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 12 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde. Wie stil blijft schrijft een letter van het boek, een
## letter van elk bord dat het nog niet las, en niets extra bij een bord waar het net zelf een letter op zette.

const STIL := [[1, 1, 0, 0, 3, 1, 2, 0], {"roep_hand": 1, "roep_zelf": 2, "lees_hand": 3}]      ## hoe vaak het Kaaf, Noen, Waaw, Raa, Laam, Alif, het rondje en Jaa schreef

func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	waar("deksel" in Staat.tas and "laam" in Staat.gegevens["thuis"], "Laam is thuis, en het deksel is mee")
	var telt := {}
	for k: String in ["roep_goed", "roep_stem", "roep_hand", "roep_zelf", "lees_stem", "lees_hand"]: if Staat.gegevens["geteld"].has(k): telt[k] = int(Staat.gegevens["geteld"][k])
	return [["kaaf", "noen", "waaw", "raa", "laam", "alif", "rondje", "jaa"].map(func(l: String) -> int: return Staat.gegevens["geschreven"].get(l, {}).values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)), telt]

func test_wie_niets_zegt() -> void:
	oor = "stil"
	gelijk(_hoe(await _volgt_de_hints(12)), STIL, "van kitaab schrijft het Kaaf, voor het boek Noen; en bij laa en lajl niets extra, want daar schreef het net zelf op")

func test_zonder_microfoon() -> void:
	oor = "geen"
	gelijk(_hoe(await _volgt_de_hints(12)), STIL, "net zo veel als een kind dat niets zegt")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	gelijk(_hoe(await _volgt_de_hints(12)), [[0, 0, 0, 0, 3, 1, 2, 0], {"roep_stem": 3, "lees_stem": 3}], "de tweede keer telt elke stem, en het kind schrijft niets extra")
