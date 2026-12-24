# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/spul.png + .json: wat er in de tas zit, knopjes, en een plaatje bij de vraag om de microfoon. Alles met het midden op (0, 0), behalve de tas en het vakje:
## die staan met hun hoek linksboven op (0, 0).
##   tas/<naam>                       28 x 28: pet verf thee bananen kwast ketel ketel_vol lucifers briefje       tas/vak    een leeg vakje, 36 x 36: daar past zo'n ding in
##   tas/tas                          de schoudertas
##   briefje  papiertje#0..3          het briefje uit de toren, van dichtbij en terwijl het valt (beeld1/dakspul.gd)       theeblad    met twee glazen; het voetpunt ligt middenonder
##   knop/<naam>                      24 x 24, zie beeld1/spullen.gd
##   mic                              een groot mens en een kind kijken samen naar een telefoon, 150 x 110 (beeld1/samen.gd)
## `speldjes`: waar de vier letters op de flap van tas/tas komen, de eerste rechtsboven. Het plaatje `mic` is onderaan recht af: zet het op de rand van een vak.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Spullen := preload("res://beeld1/spullen.gd")
const Dakspul := preload("res://beeld1/dakspul.gd")
const Samen := preload("res://beeld1/samen.gd")

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in Spullen.MATEN:
		var img: Image = Spullen.maak(n)
		var hoek := n in ["tas/vak", "tas/tas"]
		platen[n] = Art.Plaat.new(img, 0 if hoek else -img.get_width() / 2, 0 if hoek else -img.get_height() / 2)
	for n: String in Dakspul.MATEN:
		var img: Image = Dakspul.maak(n)
		platen[n] = Art.Plaat.new(img, -img.get_width() / 2, -img.get_height() + 1 if n == "theeblad" else -img.get_height() / 2)
	platen["mic"] = Art.Plaat.new(Samen.maak(), -Samen.BREED / 2, -Samen.HOOG / 2)
	var at := Teken.atlas(platen, 256)
	Teken.bewaar(at[0], uit + "/spul.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spul.json", {"platen": at[1], "speldjes": Spullen.SPELDJES})
