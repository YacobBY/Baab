# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat bij de deur van de lamp los staat, op naam. Hoe het getekend is staat in de bestanden ernaast.
const Art := preload("res://kern/art.gd")
const Achter := preload("res://plekken/lampdeur/achter.gd")
const Deur := preload("res://plekken/lampdeur/deur.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "laatstetrap": Achter.laatste_trap, "lampdeur": Deur.lampdeur, "lampbord": Deur.lampbord, "rondraam": Deur.rondraam, "krijtmuur": Deur.krijtmuur, "slak": Deur.slak, "haak": Deur.haak,
		"lijn": Deur.lijn, "lijnbord": Deur.lijnbord, "pijl": Deur.pijl, "treden": Deur.treden}
