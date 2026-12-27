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
const Dolfijn := preload("res://beeld1/dolfijn.gd")
const Beestjes := preload("res://plekken/grotetrap/beestjes.gd")
const Torenraam := preload("res://plekken/dak/torenraam.gd")
const Nacht4 := preload("res://plekken/dak/nacht4.gd")
const Torenraam4 := preload("res://plekken/dak/torenraam4.gd")

const Art := preload("res://kern/art.gd")
const Lucht := preload("res://plekken/dak/lucht.gd")

## Niets: voor wat er pas staat als het verhaal dat zegt.
static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Dana in de nacht van verhaal 3: al nachtkleurig, maar lichter dan het water.
static func dana_nacht(p := {}) -> Art.Plaat: return Beestjes._nacht(Dolfijn.springt(p), Color(0.74, 0.78, 0.98))

static func tabel() -> Dictionary:
	return {"roepbord": Spullen.roepbord, "hutbord": Spullen.hutbord, "toeter": Spullen.toeter, "leitje": Spullen.leitje,
		"luik": Spullen.luik, "schoorsteen": Spullen.schoorsteen, "nest": Nest.nest, "theeblad": Spullen.theeblad, "verfpot": Spullen.verfpot, "kussens": Spullen.kussens, "gekko": Spullen.gekko,
		"hut_binnen": Hut.binnen, "laken": Hut.laken, "stad": Stad.plaat, "muurtje": Vloer.muurtje, "toren": Toren.toren, "zwerm": Toren.zwerm, "pleintje": Stad.pleintje, "rook": Stad.rook, "letterlicht": Stad.letterlicht, "tuindeur": Stad.deurglimp, "stranddeur": Stad.stranddeur,
		"dana": dana_nacht, "krab": Beestjes.krab, "torenwand": Torenraam.wand, "torenraam": Torenraam.raam, "torenraam#binnen": Torenraam.binnen, "torenraam#gloed": Torenraam.gloed, "torenraam#schim": Torenraam.schim,
		"ranabriefje": func(_p := {}) -> Art.Plaat: return Nacht4.ranabriefje(), "bedden": Nacht4.bedden, "hierbord": Nacht4.hierbord, "hierglans": Nacht4.hierglans, "toren#half": Nacht4.toren, "bakkerdeur": Nacht4.bakkerdeur, "torenraam4": Torenraam4.raam, "torenraam4#schildpad": Torenraam4.schildpad,      # verhaal 4
		"bloempol_dak": Planten.bloemen, "bloempol_citroen": Planten.citroen, "niets": niets, "ster": Lucht.ster, "glinster": Lucht.glinster}
