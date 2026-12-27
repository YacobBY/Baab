# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat in de lamp los staat, op naam. Hoe het getekend is staat in spul.gd.
const Art := preload("res://kern/art.gd")
const Spul := preload("res://plekken/lamp/spul.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "glas": Spul.glas, "lamp": Spul.lamp, "wiel": Spul.wiel, "kan": Spul.kan, "leuning": Spul.leuning, "nest": Spul.nest}
