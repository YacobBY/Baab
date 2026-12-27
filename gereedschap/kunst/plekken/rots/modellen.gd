# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat op de rots los staat, op naam. Hoe het getekend is staat in de bestanden ernaast. De boot is die van op zee en van de steiger (plekken/zee/boot.gd), met haar boeg naar links en haar zeil opgerold.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Boot := preload("res://plekken/zee/boot.gd")
const Deur := preload("res://plekken/rots/deur.gd")
const Spul := preload("res://plekken/rots/spul.gd")
const R := preload("res://plekken/rots/rijen.gd")
const M := preload("res://plekken/rots/maten.gd")

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func tabel() -> Dictionary:
	return {"niets": niets, "torendeur": Deur.deur, "torenbord": Deur.bord, "mand": Spul.mand, "touw": Spul.touw, "lampje": Spul.lampje, "walvis": Spul.walvis, "plas": Spul.plas, "zeewier": Spul.zeewier,
		"wierhoop": Spul.wierhoop, "treebord": Spul.treebord, "romp": romp, "binnen": binnen, "mast": mast, "raam": raam}

static func _recht(pl: Art.Plaat) -> Art.Plaat:                      # wat rechts buiten beeld valt hoeft er niet te zijn
	var b := mini(pl.img.get_width(), 270 - M.BOOT.x - pl.dx)
	return Art.Plaat.new(pl.img.get_region(Rect2i(0, 0, b, pl.img.get_height())), pl.dx, pl.dy)
static func romp(_p := {}) -> Art.Plaat: return _recht(Boot.romp({"lang": M.LANG, "kant": -1}))
static func binnen(_p := {}) -> Art.Plaat: return _recht(Boot.binnen({"lang": M.LANG, "kant": -1}))

## De mast met het zeil eromheen gerold: vandaag vaart ze niet meer.
static func mast(_p := {}) -> Art.Plaat:
	var v := Vel.new(60, 220)
	var o := Vector2i(30, 210)
	v.vh([[o.x - 2.6, o.y - 20], [o.x + 2.8, o.y - 20], [o.x + 2.0, o.y - Boot.MAST], [o.x - 1.6, o.y - Boot.MAST]], R.HOUT, 2)
	v.vh([[o.x - 6, o.y - 52], [o.x + 6, o.y - 54], [o.x + 7, o.y - 100], [o.x + 4, o.y - 158], [o.x - 4, o.y - 158], [o.x - 7, o.y - 104]], R.DOEK, func(x: int, y: int) -> int: return 2 + (1 if posmod(x + y / 9, 5) == 0 else 0) + (1 if x < o.x - 3 else 0))
	for i in 5: v.st([[o.x - 7, o.y - 64 - i * 21], [o.x + 7, o.y - 67 - i * 21]], 2.4, R.RIET, 4)
	v.ov(o.x + 0.4, o.y - Boot.MAST, 3.2, 3.0, R.HOUT, 2)
	v.omlijn(7)
	return v.plaat(o, func(_x: int, _y: int) -> float: return 1.0)

## Een glimp op het glas: daar beweegt iets, achter een raam waar het donker is. beeld 0 = niets te zien.
static func raam(p := {}) -> Art.Plaat:
	var img := Image.create_empty(36, 44, false, Image.FORMAT_RGBA8)
	var k: int = p.get("beeld", 0)
	for y in 44: for x in 36:
		img.set_pixel(x, y, Color(0, 0, 0, 0))
		if k > 0 and x in range(8, 28) and y in range(6, 36) and not x in [17, 18] and not y in [20, 21] and posmod(x + y - k * 9, 34) < 4: img.set_pixel(x, y, R.DIEP[1])
	img.set_pixel(0, 0, Color(1, 1, 1, 0.01))
	return Art.Plaat.new(img, -18, -39)
