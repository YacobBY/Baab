# SPDX-License-Identifier: GPL-3.0-or-later
extends H14zwerf
## Hoofdstukje 14 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde. Wie niets zegt schrijft wat meer.

## Hoe vaak het kind elke letter schreef, en hoe er geroepen en gelezen werd.
func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	waar("leeuwenbord" in Staat.tas, "het bord van de leeuw zit in de tas")
	var schreef := {}
	var letters: Array = Staat.gegevens["geschreven"].keys()
	letters.sort()
	for l: String in letters:
		var keer: int = Staat.gegevens["geschreven"][l].values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)
		if keer > 0: schreef[l] = keer
	var telt := {}
	for k: String in ["roep_goed", "roep_stem", "roep_hand", "roep_zelf", "lees_stem", "lees_hand"]: if Staat.gegevens["geteld"].has(k): telt[k] = int(Staat.gegevens["geteld"][k])
	return [schreef, telt]

const GEWOON := {"alif": 1, "miem": 1, "sien": 1, "vogeltje": 2}      ## zo staat het ook in het verhaal, bij "geteld"
const STIL := {"alif": 1, "miem": 3, "sien": 1, "vogeltje": 2}        ## van alles wat het wakker roept schrijft het er een (Miem), en van "man" de eerste letter: de andere borden schreef of las het al

func test_wie_niets_zegt() -> void:
	oor = "stil"
	gelijk(_hoe(await _volgt_de_hints(14)), [STIL, {"roep_hand": 1, "roep_zelf": 2, "lees_hand": 5}], "twee letters meer")

func test_zonder_microfoon() -> void:
	oor = "geen"
	gelijk(_hoe(await _volgt_de_hints(14)), [STIL, {"roep_hand": 1, "roep_zelf": 2, "lees_hand": 5}], "net zo veel als een kind dat niets zegt")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	gelijk(_hoe(await _volgt_de_hints(14)), [GEWOON, {"roep_stem": 3, "lees_stem": 5}], "de tweede keer telt elke stem, en het kind schrijft niets extra")

func test_wie_het_meteen_goed_roept() -> void:
	oor = "goed"
	gelijk(_hoe(await _volgt_de_hints(14)), [GEWOON, {"roep_goed": 3, "lees_stem": 5}], "drie letters, het vogeltje twee keer, en een streepje")
