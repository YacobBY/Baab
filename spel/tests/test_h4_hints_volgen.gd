# SPDX-License-Identifier: GPL-3.0-or-later
extends Hoofdstuk4Proef
## Wie doet waar Stip naar wijst komt er zonder omweg.
func test_wie_de_hints_volgt() -> void:
	slaap = 2500
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		gelijk(await _volgt_de_hints(4), STUKKEN + ["klaar"], q)
