# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Voor de proeven en de foto's van de spelletjes van verhaal 7: alle letters thuis tot en met de zoveelste dikke. 0 = alleen de vierentwintig van verhaal 1 tot en met 6, 4 = alle achtentwintig.
##   load("res://tests/nep/dikke.gd").thuis(2)

static func thuis(hoeveel := 4) -> void:
	Staat.gegevens["thuis"] = load("res://ui/lampvlak.gd").RIJ.slice(0, 24 + hoeveel)
