# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul22.png + .json (verhaal 7, hoofdstukje 32): wat er achter het natte raam van de toren zit als het kind er het spoor van Sabir op terugschrijft. `bak.sh spul22`.
##   ruit/toren         270 x 270: de grijze zee in de regen, met de mand van de wachter aan zijn touw: r.veeg("saad", {"beeld": "ruit/toren"})
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Achter := preload("res://plekken/zee/achter.gd")
const Mand := preload("res://kern/dieren/wachter@mand.gd")
const KEER := 1.5                      ## zoveel groter dan op de plek: van dichtbij
const WATER := 150                     ## op deze rij begint het water
const MIST := Color("b9c8d6")
const REGEN := Color("e9f3fa")

static func toren() -> Art.Plaat:
	var uit := Image.create_empty(270, 270, false, Image.FORMAT_RGBA8)
	for y in 270: for x in 270:
		var c := Achter.lucht(x, y - 60) if y < WATER else Achter.zee(x, y + 40)
		uit.set_pixel(x, y, c.lerp(MIST, 0.78 - 0.45 * clampf((y - WATER) / 120.0, 0.0, 1.0)))
	var w = Mand.new()
	w.id = "wachter@mand"
	w.groot *= KEER
	w.geg = w.gegevens()
	w.C = w.geg["kleuren"]
	var pl: Art.Plaat = w.plaat("nat", 0)
	uit.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(135, 205) + Vector2i(pl.dx, pl.dy))
	var touw := 205 + pl.dy + pl.img.get_used_rect().position.y
	for y in range(0, touw + 2): for x in range(133, 137): uit.set_pixel(x, y, Color("5b3d26") if x in [133, 136] else Color("a5764a"))
	for i in 90:                                             # de regen valt schuin, steeds dezelfde
		var x := (i * 97) % 290
		var y := (i * 53 + i * i * 7) % 270
		for k in 7 + i % 6:
			var p := Vector2i(x - k / 3, y + k)
			if Rect2i(0, 0, 270, 270).has_point(p): uit.set_pixelv(p, uit.get_pixelv(p).lerp(REGEN, 0.6))
	return Art.Plaat.new(uit, -135, -135)

static func bak(uit: String) -> void:
	var at := Teken.atlas({"ruit/toren": toren()})
	Teken.bewaar(at[0], uit + "/spul22.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul22.json", {"platen": at[1]})
