# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat op het dak staat, op naam. Hoe het getekend is staat in de bestanden ernaast.
const Spullen := preload("res://plekken/dak/spullen.gd")
const Nest := preload("res://plekken/dak/nest.gd")
const Hut := preload("res://plekken/dak/hut.gd")
const Stad := preload("res://plekken/dak/stad.gd")
const Vloer := preload("res://plekken/dak/vloer.gd")
const Toren := preload("res://plekken/dak/toren.gd")
const Planten := preload("res://plekken/dak/planten.gd")

const Art := preload("res://kern/art.gd")
const Lucht := preload("res://plekken/dak/lucht.gd")

## Niets: voor wat er pas staat als het verhaal dat zegt.
static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"roepbord": Spullen.roepbord, "hutbord": Spullen.hutbord, "toeter": Spullen.toeter, "leitje": Spullen.leitje,
		"luik": Spullen.luik, "schoorsteen": Spullen.schoorsteen, "nest": Nest.nest, "theeblad": Spullen.theeblad, "verfpot": Spullen.verfpot, "kussens": Spullen.kussens, "gekko": Spullen.gekko,
		"hut_binnen": Hut.binnen, "laken": Hut.laken, "stad": Stad.plaat, "muurtje": Vloer.muurtje, "toren": Toren.toren, "zwerm": Toren.zwerm, "pleintje": Stad.pleintje, "rook": Stad.rook, "letterlicht": Stad.letterlicht, "tuindeur": Stad.deurglimp,
		"bloempol_dak": Planten.bloemen, "bloempol_citroen": Planten.citroen, "niets": niets, "ster": Lucht.ster, "glinster": Lucht.glinster}
