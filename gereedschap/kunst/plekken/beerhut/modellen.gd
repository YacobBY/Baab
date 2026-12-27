# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat in het hutje van de beer los staat, op naam. Hoe het getekend is staat in de bestanden ernaast.
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/beerhut/maten.gd")
const Bed := preload("res://plekken/beerhut/bed.gd")
const Raam := preload("res://plekken/beerhut/raam.gd")
const Uil := preload("res://plekken/beerhut/uil.gd")
const Spul := preload("res://plekken/beerhut/spul.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "stofjes": stofjes, "bed": Bed.bed, "bedbord": Bed.bord, "deken": Bed.deken, "kussen": Bed.kussen, "raampje": Raam.raampje, "zonlicht": Raam.zonlicht, "deur": Raam.deur, "uil": Uil.uil,
		"tafeltje": Spul.tafeltje, "ijsje": Spul.ijsje, "knoflook": Spul.knoflook, "knoflook_bed": Spul.knoflook_bed, "boei": Spul.boei, "sloffen": Spul.sloffen}

## Stofjes die in de strepen zon zweven, zes beeldjes. Voetpunt: linksboven, op rij 90.
static func stofjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(230, 190, false, Image.FORMAT_RGBA8)
	for i in 16:
		var fase := (Ruis.heel(i, 5, 3) + k) % 6
		var x: int = Ruis.heel(i, 1, 7) % 210 + 6 + [0, 1, 1, 2, 2, 1][fase]
		var y: int = Ruis.heel(i, 2, 7) % 160 + 10 - fase * 2
		var op := Vector2i(x + 20, y + 90)                       # niet over het bord en het ijsje: een stip is daar een lichtje
		if M.BORD.grow(3).has_point(op) or Rect2i(0, 200, 74, 76).has_point(op): continue
		if fase != 5: img.set_pixel(x, y, Color(Color("#FFF6CF"), 0.45 if fase in [0, 4] else 0.85))
	return Art.Plaat.new(img, 0, 0)
