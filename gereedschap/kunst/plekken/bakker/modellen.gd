# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat voor de bakker los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. De toren is die van het tuinhuis: met het schildpadje een raam lager.
const Art := preload("res://kern/art.gd")
const Toren := preload("res://plekken/tuinhuis/toren.gd")
const MarktVoor := preload("res://plekken/markt/voor.gd")
const Luik := preload("res://plekken/bakker/luik.gd")
const Brood := preload("res://plekken/bakker/brood.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "toren": Toren.toren, "zwerm": Toren.Dak.zwerm, "luik": Luik.luik, "streep": Luik.streep, "toonbank": Luik.toonbank, "likstreep": Luik.likstreep, "bakkerbord": Luik.bakkerbord, "haak": Luik.haak, "deur": Luik.deur, "warmte": Luik.warmte,
		"schoorsteen": Luik.schoorsteen, "rook": Luik.rook, "zwartbrood": Brood.zwartbrood, "brood": Brood.brood, "binnenplank": Brood.binnenplank, "toonbankbrood": Brood.toonbankbrood, "bolletje": Brood.bolletje, "meelzak": Brood.meelzak, "mand": Brood.mand,
		"pot": MarktVoor.pot}
