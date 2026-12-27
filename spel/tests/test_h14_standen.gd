# SPDX-License-Identifier: GPL-3.0-or-later
extends H14zwerf
## Hoofdstukje 14 zonder toeval: wie alleen doet waar Stip naar wijst komt er, met en zonder stem. En waar het kind ook op tikt als het verhaal op hem wacht, het einde is altijd te halen.

const STAPPEN := ["ism", "man", "diek", "vogeltje", "nabil", "jij", "ik", "konijn", "jouw_bladzijde", "leeuw", "koekjes", "jullie", "meeuw", "krab", "kikker", "opgeschreven", "briefje", "klaar"]

func test_wie_de_hints_volgt() -> void:
	for q: String in ["goed", "stil", "geen"]:
		oor = q
		gelijk(await _volgt_de_hints(14), STAPPEN, q)

## De meeuw, Nabil, het bord van de leeuw, de trommel, drie keer het boek (twee keer slaat het kind zelf om), weer de trommel, de drie die binnenrollen, en het briefje.
func test_alle_standen() -> void:
	oor = "goed"
	var naar := await _alle_standen(14)
	gelijk(naar.size(), 13, "twaalf keer wachten op een tik, en een einde: %s" % [naar.keys()])
	for k: String in naar: print("STAND ", k, " -> ", naar[k])
