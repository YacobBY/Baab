# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat er in de leeszaal staat en hangt, op naam. Hoe het getekend is staat in de bestanden ernaast; de kar en de toeter komen uit verhaal 1 en 2.
const Kast := preload("kast.gd")
const Raam := preload("raam.gd")
const Balie := preload("balie.gd")
const Boek := preload("boek.gd")
const Spul := preload("spul.gd")
const Zaal := preload("zaal.gd")
const Dak := preload("res://plekken/dak/spullen.gd")
const Tuinspul := preload("res://beeld1/tuinspul.gd")
const Kamer := preload("res://plekken/werkplaats/kamer.gd")
const Muis := preload("res://plekken/markt/muis.gd")
const Art := preload("res://kern/art.gd")

## Niets: voor wat er pas staat als het verhaal dat zegt.
static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "laarzen": Kast.laarzen, "laars": Kast.laars, "boeken": Kast.boeken, "moenier": func(p := {}) -> Art.Plaat: return Muis.moenier(p.merged({"hap": "kruimel"})),
		"raam": Raam.raam, "luiken": Raam.luiken, "gordijn": Raam.gordijn, "nachtbord": Raam.nachtbord,
		"balie": Balie.balie, "baliebord": Balie.bord, "koektrommel": Balie.trommel, "deksel": Balie.deksel, "dadelzak": Balie.zak,
		"tafel": Boek.tafel, "boek": Boek.boek, "lamp": Spul.lamp, "ladder": Spul.ladder, "deur": Spul.deur, "sok": Spul.sok, "beestje": Spul.beestje,
		"meeuw": Spul.meeuw, "karretje": Tuinspul.karretje, "toeter": Dak.toeter, "leitje": Dak.leitje, "glans_stof": Kamer.stofjes}
