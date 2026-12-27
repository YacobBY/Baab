# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat in de kamer van de wachter los staat, op naam. Hoe het getekend is staat in de bestanden ernaast.
const Art := preload("res://kern/art.gd")
const Raam := preload("res://plekken/wachterskamer/raam.gd")
const Spul := preload("res://plekken/wachterskamer/spul.gd")
const Bed := preload("res://plekken/wachterskamer/bed.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "uitzicht": Raam.uitzicht, "raam": Raam.raam, "gordijn": Raam.gordijn, "deur": Raam.deur, "zonlicht": Raam.zonlicht, "schaduw": Raam.schaduw, "bed": Bed.bed, "plank": Spul.plank, "snoepdoos": Spul.snoepdoos,
		"snoepje": Spul.snoepje, "lichtje": Spul.lichtje, "brillendoos": Spul.brillendoos, "trommel": Spul.trommel, "dienblad": Spul.dienblad, "kussen": Spul.kussen, "slak": Spul.slak, "mand": Spul.mand, "zafirbord": Spul.zafirbord}
