# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 81 (de vijfde deur, docs/VERHAAL-17.md): een kind dat de hints volgt komt eruit, met een oor dat alles hoort, met een kind dat niets zegt, en zonder microfoon.

func test_het_komt_eruit() -> void:
	for hoort: String in ["goed", "stil", "geen"]:
		oor = hoort
		var stappen := await _volgt_de_hints(81)
		gelijk(stappen[-1] if not stappen.is_empty() else "", "klaar", hoort + ": het komt er gewoon")
		waar(81 in Staat.gegevens["klaar"], hoort + ": hoofdstukje 81 is af")

