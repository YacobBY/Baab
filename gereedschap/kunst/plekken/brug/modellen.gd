# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat bij de brug los staat, op naam. Hoe het getekend is staat in de bestanden ernaast.
const Art := preload("res://kern/art.gd")
const Spul := preload("res://plekken/brug/spul.gd")
const Groot := preload("res://plekken/brug/groot.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "brug": Spul.brug, "brugpoort": Spul.brugpoort, "brugbord": Spul.brugbord, "hoopbord": Spul.hoopbord, "padbord": Spul.padbord, "verrebel": Spul.verrebel, "hoop": Spul.hoop, "broodmand": Spul.broodmand,
		"vis": Spul.vis, "paal": Spul.paal, "mist": Spul.mist, "echo": Spul.echo, "grootachter": Groot.achter, "grootbel": Groot.bel, "klepel": Groot.klepel}
