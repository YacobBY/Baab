# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 13 voor een kind dat niets zegt, dat geen microfoon heeft, of dat het oor niet verstaat: er gebeurt precies hetzelfde. Wie niets roept schrijft een van de twee bootjes, en bij *laa*
## de eerste letter; op de andere borden schreef het zelf al een letter, en dan hoeft dat niet nog eens.

func _hoe(stappen: Array) -> Array:
	gelijk(stappen[-1], "klaar", "het hoofdstukje is uit")
	waar(Staat.is_thuis("miem") and Staat.is_thuis("sien") and 13 in Staat.gegevens["klaar"], "Miem en Sien zijn thuis")
	return ["jaa", "waaw", "miem", "laam", "taa", "sien", "kaaf"].map(func(l: String) -> int: return Staat.gegevens["geschreven"].get(l, {}).values().reduce(func(a: int, b: int) -> int: return a + int(b), 0))

func test_wie_niets_zegt() -> void:
	oor = "stil"
	gelijk(_hoe(await _volgt_de_hints(13)), [1, 0, 2, 1, 1, 1, 1], "Jaa, Miem twee keer, Laam, de lichtjes van Taa, Sien en Kaaf")

func test_zonder_microfoon() -> void:
	oor = "geen"
	gelijk(_hoe(await _volgt_de_hints(13)), [1, 0, 2, 1, 1, 1, 1], "net zo veel als een kind dat niets zegt")

func test_een_stem_die_het_oor_niet_kent() -> void:
	oor = "stem"
	gelijk(_hoe(await _volgt_de_hints(13)), [0, 0, 2, 0, 1, 1, 1], "de tweede keer telt elke stem, en het kind schrijft niets extra")
