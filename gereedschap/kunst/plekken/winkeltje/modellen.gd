# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat in het winkeltje los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. De toeter is die van het dak.
const Art := preload("res://kern/art.gd")
const Spul := preload("res://plekken/winkeltje/spul.gd")
const Ijs := preload("res://plekken/winkeltje/ijs.gd")
const Baan := preload("res://plekken/winkeltje/baan.gd")
const MarktVoor := preload("res://plekken/markt/voor.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "toonbank": Spul.toonbank, "blink": Spul.blink, "winkelbord": Spul.winkelbord, "pot": Spul.pot, "ijskar": Ijs.kar, "ijskarbord": Ijs.karbord, "grootijs": Ijs.groot, "ijsje": Ijs.klein, "jouwijs": Ijs.jouw, "zaynbord": Ijs.zaynbord,
		"knikkerbaan": Baan.plank, "knikker": Baan.knikker, "knikkerpan": Baan.pan, "toeter": Spul.toeter, "toetervoet": Spul.toetervoet, "emmer": Spul.emmer, "zeepbel": Spul.zeepbel, "rolt": Spul.rolt, "leitje": Spul.leitje,
		"kruk": Spul.kruk, "krukken": Spul.krukken, "strandemmer": Spul.strandemmer, "plant": MarktVoor.pot}
