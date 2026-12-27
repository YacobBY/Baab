# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat op zee los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. De meeuw is die van de kade, en het schildpadje zit in het onderste raam van de toren.
const Art := preload("res://kern/art.gd")
const Boot := preload("res://plekken/zee/boot.gd")
const Rots := preload("res://plekken/zee/rots.gd")
const Spul := preload("res://plekken/zee/spul.gd")
const Meeuw := preload("res://plekken/kade/meeuw.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "romp": Boot.romp, "binnen": Boot.binnen, "mast": Boot.mast, "zeil": Boot.zeil, "vlag": Boot.vlag, "toren": Rots.toren, "trots": Rots.trots, "rots": Rots.rots, "rotsbord": Rots.rotsbord,
		"deurbord": Rots.deurbord, "schapen": Rots.schapen, "haven": Spul.haven, "torenvoet": Spul.torenvoet, "vlokje": Spul.vlokje, "kring": Spul.kring, "touw": Spul.touw, "oogbord": Spul.oogbord,
		"nestkaart": Spul.nestkaart, "lichtkrans": Spul.lichtkrans, "meeuw": meeuw}

static var _meeuw = null
static func meeuw(p := {}) -> Art.Plaat:
	if _meeuw == null:
		_meeuw = Meeuw.new()
		_meeuw.naam = "meeuw"
		_meeuw.groot = 0.9
	return _meeuw.plaat(str(p.get("doet", "rust")), int(p.get("kijkt", 0)))
