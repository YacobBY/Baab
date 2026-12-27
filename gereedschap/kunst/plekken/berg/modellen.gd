# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat boven op de berg los staat, op naam. Hoe het getekend is staat in de bestanden ernaast.
const Art := preload("res://kern/art.gd")
const Spul := preload("res://plekken/berg/spul.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "balk": Spul.balk, "bel": Spul.bel, "touw": Spul.touw, "belbord": Spul.belbord, "hoopje": Spul.hoopje, "spoor": Spul.spoor, "volk": Spul.volk, "rook": Spul.rook, "deurtjes": Spul.deurtjes, "toren": Spul.toren, "fontein": Spul.fontein}
