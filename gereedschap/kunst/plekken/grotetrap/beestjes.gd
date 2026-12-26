# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klein leven dat je 's nachts halverwege de trap vindt, zonder stem: de krab met een lantaarntje, en de meeuw die op de leuning slaapt. Dezelfde krab en meeuw als op de kade.
##   Beestjes.krab({"doet": "loopA"})      rust, loopA, loopB of knipA, met zijn lantaarntje hoog in zijn schaar. Voetpunt: midden onder
##   Beestjes.meeuw({"beeld": 0})          ze slaapt, met haar kop in haar veren; beeld 1: ze ademt in. Voetpunt: waar ze op de leuning zit
##   Beestjes.veer({"beeld": 0})           een veer die dwarrelt, drie standen
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Klein := preload("res://kern/klein/beestjes.gd")
const Penseel := preload("res://tas/penseel.gd")
const Slaapster := preload("slaapster.gd")
const R := preload("res://plekken/dak/rijen.gd")

## De kleuren van iets kleins in het maanlicht, of bij een lantaarntje. In weinig tinten: alle dingen van een plek delen 256 kleuren.
static func _nacht(pl: Art.Plaat, maal: Color) -> Art.Plaat:
	for y in pl.img.get_height(): for x in pl.img.get_width():
		var c := pl.img.get_pixel(x, y)
		if c.a > 0.0: pl.img.set_pixel(x, y, Color8(roundi(c.r8 * maal.r / 14.0) * 14, roundi(c.g8 * maal.g / 14.0) * 14, roundi(c.b8 * maal.b / 14.0) * 14, c.a8))
	return pl

static var _krab = null
static var _meeuw = null

static func krab(p := {}) -> Art.Plaat:
	if _krab == null:
		_krab = Klein.new()
		_krab.naam = "krab"
		_krab.groot = 0.8
	var pl := _nacht(_krab.plaat(str(p.get("doet", "rust")), 3), Color(0.86, 0.74, 0.78))
	const RUIM := 16
	var img := Image.create_empty(pl.img.get_width() + RUIM * 2, pl.img.get_height() + RUIM * 2, false, Image.FORMAT_RGBA8)
	var o := Vector2i(RUIM - pl.dx, RUIM - pl.dy)                # het voetpunt op dit doek
	var lamp := Vector2i(o.x + 9, o.y - 19)                       # het midden van zijn lantaarntje
	for y in img.get_height(): for x in img.get_width():
		var a := snappedf(0.62 * pow(maxf(0.0, 1.0 - Vector2(x - lamp.x, y - lamp.y).length() / 15.0), 1.25) + (0.025 if (x + y) & 1 else -0.025), 0.1)
		if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(RUIM, RUIM))
	var t := Penseel.new(11, 16)
	t.ring(5.5, 3.6, 2.6, 2.6, 1.0, R.KOPER, {"toon": 4, "glad": true})
	t.bk(2.6, 6, 8.4, 13, [Palet.LICHT, Palet.LICHT_D, Palet.VUUR], {"toon": 0, "glad": true})
	t.bk(4.6, 8, 6.4, 12, [Palet.VUUR], {"toon": 0, "glad": true, "lijn": false})
	t.bk(2, 5, 9, 6.8, R.KOPER, {"toon": 2, "glad": true})
	t.bk(2, 12.4, 9, 14, R.KOPER, {"toon": 4, "glad": true})
	var l := t.klaar()
	img.blend_rect(l, Rect2i(Vector2i.ZERO, l.get_size()), lamp - l.get_size() / 2)
	return Art.Plaat.new(img, -o.x, -o.y)

static func meeuw(p := {}) -> Art.Plaat:
	if _meeuw == null: _meeuw = Slaapster.new()
	return _nacht(_meeuw.plaat("slaaptB" if int(p.get("beeld", 0)) == 1 else "slaaptA", 3), Color(0.84, 0.87, 1.0))

static func veer(p := {}) -> Art.Plaat:
	var t := Penseel.new(16, 12)
	t.schuif = Vector2(8, 6)
	var h: float = [-24.0, 8.0, 34.0][int(p.get("beeld", 0)) % 3]
	var om := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(deg_to_rad(h))
		return [q.x, q.y]
	t.vh([om.call(-5, 0), om.call(-2, -2.4), om.call(3, -2.0), om.call(6, 0.2), om.call(2, 2.0), om.call(-3, 1.6)], [Color("#FFFDF8"), Color("#E4E6F0"), Color("#C3C9DA"), Color("#A9B2C8")], {"toon": 1})
	t.st([om.call(-6.4, 0.2), om.call(4, 0)], 0.9, [Color("#A9B2C8")], {"glad": true, "lijn": false})
	return _nacht(Art.Plaat.new(t.klaar(), -8, -6), Color(0.84, 0.87, 0.98))
