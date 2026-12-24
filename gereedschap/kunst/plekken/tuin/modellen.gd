# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat in de tuin staat, op naam. Hoe het getekend is staat in de bestanden ernaast.
const Art := preload("res://kern/art.gd")
const Boom := preload("res://plekken/tuin/boom.gd")
const Klimop := preload("res://plekken/tuin/klimop.gd")
const Hek := preload("res://plekken/tuin/hek.gd")
const Spul := preload("res://plekken/tuin/spul.gd")
const Bed := preload("res://plekken/tuin/bed.gd")

## Niets: voor wat er pas staat als het verhaal dat zegt.
static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "toren": Spul.toren, "zwerm": Spul.zwerm, "regenton": Spul.ton, "kruiwagen": Spul.kruiwagen, "vlinder": Spul.vlinder, "valblad": Spul.valblad, "hekje": Hek.hekje, "stok": Hek.stok, "glas": Hek.glas, "kleintje": kleintje,
		"klimop": Klimop.klimop, "moerbeiboom": Boom.boom, "boombord": Boom.bord, "bloembedbord": Bed.bord, "bloembed": Bed.bed, "bedrand": Bed.rand, "strik": Bed.strik, "bedspul": Bed.spul}

## Het kleintje van Waaw staat op meer plekken: het is er een voor allemaal (beeld1/tuinspul.gd).
static func kleintje(p := {}) -> Art.Plaat:
	return load("res://beeld1/tuinspul.gd").kleintje(p)
