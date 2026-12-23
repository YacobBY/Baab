# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/titel.png + .json: het beginscherm.
##   dicht, open        het hele plaatje, 270 x 600; rij 300 hoort in het midden van het scherm. Op een staande tablet zie je rij 120 tot 480
##   kier#0 kier#1 kier#2     de deur gaat open, tussen `dicht` en `open` in. Alleen wat van `dicht` verschilt: teken hem over `dicht` heen
##   gloed              hetzelfde voor meer licht achter de dichte deur: laat hem langzaam komen en gaan, dan ademt de deur
##   raam#dicht  raam#nu  raam#open        een raampje per hoofdstukje (beeld1/raampje.gd)
## `vlak`, in kunstpixels van het plaatje: deur, bord, stoep (hier staan de voeten), knop (de deurknop), raampjes (het eerste hoofdstukje eerst: van rechts naar links,
## met de letters mee), wacht (het stuk dat als wacht.png op de pagina staat).
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Voordeur := preload("res://beeld1/voordeur.gd")
const Raampje := preload("res://beeld1/raampje.gd")

const RAAMPJES := [[224, 146], [178, 130], [123, 126], [68, 130], [22, 146]]

static func vlakken() -> Dictionary:
	return {"deur": [66, 221, 138, 232], "bord": [62, 160, 146, 68], "stoep": [30, 456, 210, 14], "knop": [168, 363, 17, 17],
		"raampjes": RAAMPJES.map(func(q: Array) -> Array: return [q[0], q[1], 24, 28]), "wacht": Voordeur.WACHT}

## Alleen de pixels die anders zijn dan in `was`, zo klein mogelijk.
static func _verschil(img: Image, was: Image) -> Art.Plaat:
	var uit := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var k := img.get_pixel(x, y)
			if k != was.get_pixel(x, y): uit.set_pixel(x, y, k)
	var r := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(r), r.position.x, r.position.y)

static func bak(uit: String) -> void:
	var dicht := Voordeur.bouw()
	var platen := {"dicht": Art.Plaat.new(dicht, 0, 0), "open": Art.Plaat.new(Voordeur.bouw(1.0), 0, 0), "gloed": _verschil(Voordeur.bouw(0.0, 1.0), dicht)}
	for k in 3: platen["kier#%d" % k] = _verschil(Voordeur.bouw([0.2, 0.46, 0.74][k]), dicht)
	for n: String in ["dicht", "nu", "open"]:
		var img := Raampje.bouw(n)
		var r := img.get_used_rect()
		platen["raam#" + n] = Art.Plaat.new(img.get_region(r), r.position.x - Raampje.RUIM, r.position.y - Raampje.RUIM)
	var at := Teken.atlas(platen, 1000)
	Teken.bewaar(at[0], uit + "/titel.png")
	load("res://kern/bak.gd")._schrijf(uit + "/titel.json", {"platen": at[1], "vlak": vlakken()})
