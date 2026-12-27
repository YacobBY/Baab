# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul17.png + .json (verhaal 6, hoofdstukje 29): wat er achter de mist zit als het kind er Ajn in schrijft. `bak.sh spul17`.
##   ruit/walvis        270 x 270: de walvis van heel dichtbij, met zijn oog dicht. De boog van zijn mond ligt precies achter de letter: r.veeg("ajn", {"beeld": "ruit/walvis"})
##   ruit/walvis_open   hetzelfde, en zijn oog is open
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Achter := preload("res://plekken/zee/achter.gd")
const Walvis := preload("res://kern/dieren/walvis.gd")
const KEER := 1.75                     ## zoveel groter dan op de plek: zo groot is Ajn ongeveer achter het glas
const WATER := 196                     ## op deze rij begint het water

static func _beeld(houding: String) -> Art.Plaat:
	var w = Walvis.new()
	w.id = "walvis"
	w.schaal *= KEER
	w.geg = w.gegevens()
	w.C = w.geg["kleuren"]
	var v: Array = w.vak(Walvis.OM)
	var voet := Vector2(135 - v[0] - v[2] * 0.5, 135 - v[1] - v[3] * 0.5).round()
	var uit := Image.create_empty(270, 270, false, Image.FORMAT_RGBA8)
	for y in 270: for x in 270: uit.set_pixel(x, y, Achter.lucht(x, y - 60) if y < WATER - 70 else Achter.zee(x, y + 10))
	var pl: Art.Plaat = w.plaat(houding, 0)
	uit.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(voet) + Vector2i(pl.dx, pl.dy))
	return Art.Plaat.new(uit, -135, -135)

static func bak(uit: String) -> void:
	var at := Teken.atlas({"ruit/walvis": _beeld("knipoog"), "ruit/walvis_open": _beeld("wijd")})
	Teken.bewaar(at[0], uit + "/spul17.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul17.json", {"platen": at[1]})
