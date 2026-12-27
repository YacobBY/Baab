# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat in de bakkerij los staat, op naam. Hoe het getekend is staat in de bestanden ernaast.
const Art := preload("res://kern/art.gd")
const Oven := preload("res://plekken/bakkerij/oven.gd")
const Raam := preload("res://plekken/bakkerij/raam.gd")
const Spul := preload("res://plekken/bakkerij/spul.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "oven": Oven.oven, "schep": Oven.schep, "ovenbrood": Oven.ovenbrood, "raam": Raam.raam, "deur": Raam.deur, "tafel": Spul.tafel, "deeglap": Spul.deeglap, "bakplaat": Spul.bakplaat, "vlagbrood": Spul.vlagbrood,
		"rolbrood": Spul.rolbrood, "kist": Spul.kist, "kistbord": Spul.kistbord, "raambord": Spul.raambord, "meelzak": Spul.meelzak, "pet": Spul.pet}
