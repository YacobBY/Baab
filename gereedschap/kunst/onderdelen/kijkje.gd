# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/kijkje.png + .json: wat je door de open poort ziet.  `plein`: 270 x 360, met de donkere rand van de poortboog eromheen.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Plein := preload("res://beeld1/plein.gd")

static func bak(uit: String) -> void:
	var p := Plein.new()
	p.bouw()
	var img: Image = p.maak_af()
	for m in p.meldingen: print("MELDING " + m)
	var at := Teken.atlas({"plein": Art.Plaat.new(img, 0, 0)})
	Teken.bewaar(at[0], uit + "/kijkje.png")
	load("res://kern/bak.gd")._schrijf(uit + "/kijkje.json", {"platen": at[1]})
