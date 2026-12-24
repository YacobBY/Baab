# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat op de heuvel los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. De toeter en het leitje zijn die van het dak, het karretje en het kleintje staan in
## beeld1/tuinspul.gd, en de toren met het schildpadje een raam lager is die van het tuinhuis: die dingen kom je op meer plekken tegen.
const Art := preload("res://kern/art.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")
const Spul := preload("res://beeld1/tuinspul.gd")
const Toren := preload("res://plekken/tuinhuis/toren.gd")
const Deur := preload("res://plekken/heuvel/deur.gd")
const Tak := preload("res://plekken/heuvel/tak.gd")
const Voor := preload("res://plekken/heuvel/voor.gd")
const Lucht := preload("res://plekken/heuvel/lucht.gd")
const Teken := preload("res://kern/teken.gd")

## Niets: voor wat er pas staat als het verhaal dat zegt.
static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "toren": Toren.toren, "zwerm": Toren.Dak.zwerm, "toeter": Spullen.toeter, "leitje": Spullen.leitje, "karretje": Spul.karretje, "kleintje": Spul.kleintje,
		"tuindeur": Deur.tuindeur, "tuindeurbord": Deur.tuindeurbord, "kasraam": Deur.kasraam, "tak": Tak.tak, "bes": Tak.bes, "pol": Voor.pol, "glinster": Lucht.glinster, "vlinder": vlinder}

## Een roze vlindertje bij de jasmijn. beeld 0 = zijn vleugels open, 1 = dicht.
static func vlinder(p := {}) -> Art.Plaat:
	var beeld: Array = ["rr...rr", "rRrkrRr", ".rRkRr.", ".rr.rr."] if p.get("beeld", 0) == 0 else ["..rrr..", ".rRRr..", ".rRrk..", "..rrk.."]
	return Teken.vel(beeld, {"r": Color("#F7A8C4"), "R": Color("#DD6E9B"), "k": Color("#7A5470")}, -3, -2)
