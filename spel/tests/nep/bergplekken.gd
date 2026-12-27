# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Voor de proeven van de losse spelstukken (broodproef.gd): het dak krijgt een bel, het winkeltje drie belletjes en een plank met brood. Op hun eigen plekken spelen ze in hoofdstuk22.gd tot en met hoofdstuk25.gd.
## Zo ziet "luiden" en "broden" in <plek>.json eruit (docs/BOUW.md, "De spelstukken van verhaal 5").

const LUIDEN := {"bellen": [{"top": [104, 88], "hoog": 62, "touw": [172, 74, 214], "letter": "djiem"}], "duiven": [10, 20, 250, 90], "berg": [232, 70],
	"luiken": [[20, 170], [34, 176], [48, 168], [62, 178], [76, 172], [90, 180], [118, 176], [132, 170], [146, 182], [196, 172], [210, 180], [224, 170], [238, 178], [252, 172]],
	"straten": [[0, 1, 2], [3, 4, 5], [6, 7, 8], [9, 10, 11], [12, 13]]}
const BELLETJES := {"bellen": [{"top": [96, 176], "hoog": 16, "touw": [96, 194, 214], "letter": "chaa"}, {"top": [142, 172], "hoog": 22, "touw": [142, 196, 214], "letter": "djiem"}, {"top": [192, 166], "hoog": 28, "touw": [192, 196, 214], "letter": "dhaal"}],
	"duiven": [170, 70, 100, 50], "berg": [240, 90]}
const BRODEN := [[236, 236, 26], [196, 236, 26], [156, 236, 26], [116, 236, 26]]

static func zet_klaar() -> void:
	Platen.punten("dak")["luiden"] = LUIDEN
	Platen.punten("winkeltje")["luiden"] = BELLETJES
	Platen.punten("winkeltje")["broden"] = BRODEN
	Platen.punten("winkeltje")["broden_laag"] = 3000
