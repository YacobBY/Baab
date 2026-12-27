# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat op het strand los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. De toren is die van het tuinhuis (en de strandpoort), met het schildpadje een raam lager; hier brandt er al een lichtje.
const Art := preload("res://kern/art.gd")
const Dolfijn := preload("res://beeld1/dolfijn.gd")
const Toren := preload("res://plekken/tuinhuis/toren.gd")
const Achter := preload("res://plekken/strand/achter.gd")
const Hokjes := preload("res://plekken/strand/hokjes.gd")
const Hut := preload("res://plekken/strand/hut.gd")
const Waslijn := preload("res://plekken/strand/waslijn.gd")
const Spul := preload("res://plekken/strand/spul.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "toren": toren, "glinster": Achter.glinster, "branding": Achter.branding, "hokje": Hokjes.hokje, "hokjesbord": Hokjes.draaibord, "hut": Hut.hut, "hutbord": Spul.hutbord,
		"waslijn": Waslijn.waslijn, "wasbord": Waslijn.wasbord, "was": Waslijn.was, "krab": Spul.krab, "dana": Dolfijn.springt, "emmertje": Spul.emmertje, "gras": Spul.gras}

## De toren, met in het onderste raam een heel flauw lichtje. fel: 1, het brandt (als de zon laag staat).
static func toren(p := {}) -> Art.Plaat:
	var pl := Toren.toren({"raam": p.get("raam", "schildpad")})
	var o := Vector2i(-pl.dx, -pl.dy)
	var licht: Color = Color("#FFD98C") if p.get("fel", 0) else Color("#B98E74")
	for y in range(-Toren.RAAM.y - 4, -Toren.RAAM.y + 4): for x in range(-5, 5):
		var q := o + Vector2i(x, y)
		if pl.img.get_pixelv(q).is_equal_approx(Toren.Dak.DONKER): pl.img.set_pixelv(q, licht if (x + y) % 2 == 0 or p.get("fel", 0) else licht.darkened(0.12))
	if p.get("fel", 0):
		for y in range(-Toren.RAAM.y - 9, -Toren.RAAM.y + 10): for x in range(-10, 10):
			var q := o + Vector2i(x, y)
			var af := Vector2(x + 0.5, y + 0.5 + Toren.RAAM.y).length()
			if Rect2i(Vector2i.ZERO, pl.img.get_size()).has_point(q) and af > 5.6 and af < 9.5 and pl.img.get_pixelv(q).a == 1.0: pl.img.set_pixelv(q, pl.img.get_pixelv(q).lerp(Color("#FFE3A0"), 0.45 if af < 7.5 else 0.22))
	return pl
