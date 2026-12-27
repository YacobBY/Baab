# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 20 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde, en niemand schrijft meer dan wie alles goed roept. Op allebei
## de borden schreef het kind net zelf.

const SCHREEF := {"sjien": 1, "thaa": 1, "zaaj": 1, "haa": 3, "noen": 1, "alif": 1, "krul": 1, "dubbel": 1}      ## Haa voor de rivier, in de lucht, en op je eigen bord

func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	waar(EigenBord.is_er("hier"), "met een eigen bord aan de hut van Rana")
	var schreef := {}
	for l: String in ["sjien", "thaa", "zaaj", "haa", "daal", "kaaf", "noen", "alif", "krul", "dubbel", "streepje"]:
		var n: int = Staat.gegevens["geschreven"].get(l, {}).values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)
		if n > 0: schreef[l] = n
	var telt := {}
	for k: String in ["roep_goed", "roep_stem", "roep_hand", "roep_zelf", "lees_stem", "lees_hand"]: if Staat.gegevens["geteld"].has(k): telt[k] = int(Staat.gegevens["geteld"][k])
	return [schreef, telt]

func test_wie_het_meteen_goed_roept() -> void:
	oor = "goed"
	gelijk(_hoe(await _volgt_de_hints(20)), [SCHREEF, {"lees_stem": 2}], "")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	gelijk(_hoe(await _volgt_de_hints(20)), [SCHREEF, {"lees_stem": 2}], "de tweede keer telt elke stem")

func test_wie_niets_zegt() -> void:
	oor = "stil"
	gelijk(_hoe(await _volgt_de_hints(20)), [SCHREEF, {"lees_hand": 2}], "en het kind schrijft niets extra")

func test_zonder_microfoon() -> void:
	oor = "geen"
	gelijk(_hoe(await _volgt_de_hints(20)), [SCHREEF, {"lees_hand": 2}], "net zo veel")
