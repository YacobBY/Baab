# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat bij de goudsmid los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. De toren is die van het tuinhuis, met het schildpadje; Dana is die van overal (beeld1/dolfijn.gd).
const Art := preload("res://kern/art.gd")
const Dolfijn := preload("res://beeld1/dolfijn.gd")
const Toren := preload("res://plekken/tuinhuis/toren.gd")
const MarktVoor := preload("res://plekken/markt/voor.gd")
const Achter := preload("res://plekken/goudsmid/achter.gd")
const Winkel := preload("res://plekken/goudsmid/winkel.gd")
const Spul := preload("res://plekken/goudsmid/spul.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "toren": Toren.toren, "glinster": Achter.glinster, "goudbord": Winkel.goudbord, "losstreepje": Winkel.losstreepje, "trapje": Winkel.trapje, "tafel": Winkel.tafel, "kaart": Winkel.kaart,
		"lepels": Winkel.lepels, "knopen": Winkel.knopen, "kroontje": Winkel.kroontje, "lamp": Winkel.lamp, "bal": Winkel.bal, "toeter": Winkel.toeter, "rekje": Winkel.rekje, "belletjes": Winkel.belletjes, "klok": Winkel.klok,
		"gat": Spul.gat, "hoopje": Spul.hoopje, "potje": Spul.potje, "lepel": Spul.lepel, "rolbal": Spul.rolbal, "watbord": Spul.watbord, "krab": Spul.krab,
		"dana_springt": Dolfijn.springt, "dana_hangt": Dolfijn.hangt, "dana_vangt": Spul.dana_vangt, "danabal": Spul.danabal, "pet": Spul.pet, "kist": Spul.kist, "plant": MarktVoor.pot}
