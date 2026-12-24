# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul2.png + .json: wat er bij verhaal 2 in de tas zit en over het beeld heen komt (beeld1/tuinspul.gd). Je vraagt het als Platen.plaat("spul", "tas/koffer").
##   tas/koffer  tas/pakje  tas/briefje_waaw      28 x 28, het midden op (0, 0)
##   briefje_waaw                                 92 x 68, het briefje van dichtbij, met de middelste letter goud
##   ruit/theeblad  ruit/kas                      270 x 270, wat er achter het natte glas van de kas staat; ruit/glas en ruit/poot liggen er los overheen
##   bes  druppel#0 #1                            klein, het midden op (0, 0)
##   kleintje#0 #1 #krul0 #krul1                  het wormpje; het voetpunt ligt midden onder
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Tuinspul := preload("res://beeld1/tuinspul.gd")

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in Tuinspul.MATEN:
		var img: Image = Tuinspul.maak(n)
		var m: Array = Tuinspul.MIDDEN.get(n, [img.get_width() / 2, img.get_height() / 2])
		platen[n] = Art.Plaat.new(img, -int(m[0]), -int(m[1]))
	for b: String in ["0", "1", "krul0", "krul1"]: platen["kleintje#" + b] = Tuinspul.kleintje({"beeld": b})
	var at := Teken.atlas(platen, 542)
	Teken.bewaar(at[0], uit + "/spul2.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul2.json", {"platen": at[1]})
