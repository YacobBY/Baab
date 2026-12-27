# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat op de steiger los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. De toren is die van het tuinhuis, met het schildpadje.
const Art := preload("res://kern/art.gd")
const Toren := preload("res://plekken/tuinhuis/toren.gd")
const Achter := preload("res://plekken/steiger/achter.gd")
const Kist := preload("res://plekken/steiger/kist.gd")
const Spul := preload("res://plekken/steiger/spul.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "toren": Toren.toren, "zwerm": Toren.Dak.zwerm, "nevel": Achter.nevel, "glinster": Achter.glinster, "boot": Spul.boot, "blok": Spul.blok, "plons": Spul.plons, "paal": Spul.paal, "paalbord": Spul.paalbord, "nestkaart": Spul.nestkaart,
		"tafeltje": Spul.tafeltje, "lijst": Spul.lijst, "ton": Spul.ton, "toeter": Spul.toeter, "honingpot": Spul.honingpot, "mand": Spul.mand, "schelpenmand": Spul.schelpenmand, "haak": Spul.haak, "sleutel": Spul.sleutel, "petkaart": Spul.petkaart, "dana": Spul.dana, "meerpaal": Spul.meerpaal,
		"kist": Kist.kist, "kistdoek": Kist.onder_doek, "krijtlijn": Kist.lijn, "touw": Kist.touw}
