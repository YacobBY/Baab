# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 39 (de tweede deur, docs/VERHAAL-8.md): een kind dat de hints volgt komt eruit, met een oor dat alles hoort, met een kind dat niets zegt, en zonder microfoon.

func test_het_komt_eruit() -> void:
	for hoort: String in ["goed", "stil", "geen"]:
		oor = hoort
		var stappen := await _volgt_de_hints(39)
		gelijk(stappen[-1] if not stappen.is_empty() else "", "klaar", hoort + ": het komt er gewoon")
		waar(39 in Staat.gegevens["klaar"], hoort + ": hoofdstukje 39 is af")

