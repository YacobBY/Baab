# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat er bij de grote trap staat, op naam. Hoe het getekend is staat in de bestanden ernaast.
const Lucht := preload("res://plekken/grotetrap/lucht.gd")
const Stad := preload("res://plekken/grotetrap/stad.gd")
const Toren := preload("res://plekken/grotetrap/toren.gd")
const Trappen := preload("res://plekken/grotetrap/trappen.gd")
const Deur := preload("res://plekken/grotetrap/deur.gd")
const Wijzer := preload("res://plekken/grotetrap/wijzer.gd")
const Kar := preload("res://plekken/grotetrap/kar.gd")
const Beestjes := preload("res://plekken/grotetrap/beestjes.gd")
const Daktoren := preload("res://plekken/dak/toren.gd")
const Eend := preload("res://beeld1/eend.gd")
const Art := preload("res://kern/art.gd")

## Niets: voor wat er pas staat als het verhaal dat zegt.
static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Yasmin, die op het water slaapt: al nachtkleurig, net als de krab en de meeuw.
static func yasmin_nacht(p := {}) -> Art.Plaat: return Beestjes._nacht(Eend.yasmin(p), Color(0.62, 0.62, 0.86))

static func tabel() -> Dictionary:
	return {"niets": niets, "ster": Lucht.ster, "glinster": Lucht.glinster, "toren": Toren.toren, "zwerm": Daktoren.zwerm, "bootje": Stad.bootje,
		"leuning": Trappen.leuning, "lantaarn": Trappen.lantaarn,
		"boekdeur": Deur.boekdeur, "luikje": Deur.luikje, "leeslint": Deur.leeslint, "bord": Deur.bord, "bloemen": Deur.bloemen,
		"paal": Wijzer.paal, "pijl": Wijzer.pijl, "rondbord": Wijzer.rondbord, "ketting": Wijzer.ketting,
		"yasmin": Eend.yasmin, "yasmin_nacht": yasmin_nacht, "kar": Kar.kar, "krab": Beestjes.krab, "meeuw": Beestjes.meeuw, "veer": Beestjes.veer}
