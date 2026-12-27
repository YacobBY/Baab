# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat in het trapgat los staat, op naam. Hoe het getekend is staat in de bestanden ernaast.
const Art := preload("res://kern/art.gd")
const Raam := preload("res://plekken/trapgat/raam.gd")
const Zomer := preload("res://plekken/trapgat/zomer.gd")
const Spul := preload("res://plekken/trapgat/spul.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "raam": Raam.raam, "raamlijst": Raam.raamlijst, "raambord": Raam.raambord, "regent": Raam.regent, "plas": Raam.plas, "zonstreep": Raam.zonstreep,
		"zomerdeur": Zomer.zomerdeur, "zomerbord": Zomer.zomerbord, "luikje": Zomer.luikje, "luikbord": Zomer.luikbord,
		"slak": Spul.slak, "trommel": Spul.trommel, "trommelbord": Spul.trommelbord, "sabirbord": Spul.sabirbord, "glas": Spul.glas, "plank": Spul.plank, "trapgat": Spul.gat, "trapop": Spul.trapop, "trapaf": Spul.trapaf}
