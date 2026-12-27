# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De werkplaats in de warme nacht van verhaal 4 (docs/VERHAAL-4.md, hoofdstukje 5, stap 1). Verhaal 1 en 3 merken er niets van.
##   const Werknacht4 := preload("res://plekken/werkplaats/werknacht4.gd")
##   Werknacht4.zet(r)                  in de functie van de plek, elke keer: zoals in de nacht van verhaal 3 (je bedstee, het fornuis dat nagloeit), met het raam wijd open, jouw bord boven je bed, het bord
##                                      van de rivier op de ezel, en dat van het winkeltje aan de wand. Allebei geven ze bijna licht. Daarna: r.opschrift("rivier", "nahr", ...) en r.opschrift("winkel", "doekkaan", ...)
##   Werknacht4.wakker(r, "rivier")     dit bord geeft licht ("rivier" of "winkel"); zet de letters zelf op goud. Bij het terugkomen onthoudt de reis het
## Waarom de rivier op de ezel staat: jouw bord hangt sinds verhaal 3 op haar plek.
const Bed := preload("res://plekken/werkplaats/bed.gd")

static func _nu(r: Regie, ding: String) -> String: return str(r.reis.beelden.get("werkplaats/" + ding, [""])[0])

static func zet(r: Regie) -> void:
	Bed.nacht(r)
	r.beeld("raam", "raam#open")
	r.kade = r.kade.merged({"borden": r.kade["borden"].merged(r.kade["borden_4"])}, true)      # een kopie: verhaal 1 en 3 lopen alle borden af
	r.beeld("bedbord", "bedbord#licht")
	for b: String in ["rivierbord", "winkelbord"]: if _nu(r, b) != b + "#licht": r.beeld(b, b + "#bijna")

static func wakker(r: Regie, bord: String) -> void: r.beeld(bord + "bord", bord + "bord#licht")
