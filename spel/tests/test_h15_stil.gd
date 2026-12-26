# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 15 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde. Wie niets zegt schrijft er haast niets meer om: de wijzer en
## zijn eigen bord schreef het net zelf.

## Hoe vaak het kind elke letter en elk teken schreef, en hoe er gelezen werd.
func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	waar(EigenBord.is_er("deur"), "met een eigen bord boven je bed")
	var schreef := {}
	for l: String in ["kaaf", "laam", "miem", "sien", "alif", "raa", "noen", "baa", "vogeltje", "rondje", "streepje"]:
		var n: int = Staat.gegevens["geschreven"].get(l, {}).values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)
		if n > 0: schreef[l] = n
	var telt := {}
	for k: String in ["roep_goed", "roep_stem", "roep_hand", "roep_zelf", "lees_stem", "lees_hand"]: if Staat.gegevens["geteld"].has(k): telt[k] = int(Staat.gegevens["geteld"][k])
	return [schreef, telt]

const VLOT := {"kaaf": 1, "laam": 1, "miem": 2, "sien": 1, "alif": 1, "raa": 1, "noen": 1, "baa": 1, "vogeltje": 1, "rondje": 1}      ## de wijzer, de lucht, en je eigen bord
const EXTRA := {"kaaf": 1, "laam": 1, "miem": 3, "sien": 1, "alif": 1, "raa": 1, "noen": 1, "baa": 1, "vogeltje": 1, "rondje": 1}      ## en van de vraag op het bord van de leeuw de eerste letter

func test_wie_het_meteen_goed_roept() -> void:
	oor = "goed"
	gelijk(_hoe(await _volgt_de_hints(15)), [VLOT, {"lees_stem": 3}], "")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	gelijk(_hoe(await _volgt_de_hints(15)), [VLOT, {"lees_stem": 3}], "de tweede keer telt elke stem, en het kind schrijft niets extra")

func test_wie_niets_zegt() -> void:
	oor = "stil"
	gelijk(_hoe(await _volgt_de_hints(15)), [EXTRA, {"lees_hand": 3}], "alleen Miem van de vraag erbij")

func test_zonder_microfoon() -> void:
	oor = "geen"
	gelijk(_hoe(await _volgt_de_hints(15)), [EXTRA, {"lees_hand": 3}], "net zo veel als een kind dat niets zegt")
