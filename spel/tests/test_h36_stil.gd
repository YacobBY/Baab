# SPDX-License-Identifier: GPL-3.0-or-later
extends Zwerfproef
## Hoofdstukje 36 (de tweede deur, docs/VERHAAL-8.md): een kind dat de hints volgt komt eruit, met een oor dat alles hoort, met een kind dat niets zegt, en zonder microfoon.

func test_het_komt_eruit() -> void:
	for hoort: String in ["goed", "stil", "geen"]:
		oor = hoort
		var stappen := await _volgt_de_hints(36)
		gelijk(stappen[-1] if not stappen.is_empty() else "", "klaar", hoort + ": het komt er gewoon")
		waar(36 in Staat.gegevens["klaar"], hoort + ": hoofdstukje 36 is af")
		waar("baaboen" in Staat.woorden() and "kitaaboen" in Staat.woorden() and "bajtoen" in Staat.woorden(), hoort + ": de drie woorden zijn gelezen (%s)" % [Staat.woorden().slice(-6)])
