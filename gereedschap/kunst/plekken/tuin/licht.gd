# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het licht in de tuin: een zomerdag, met de zon hoog aan de kant van de tuindeur. Hoeveel trappen onder vol licht iets ligt, zegt hoe donker zijn kleur wordt (rijen.gd).
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Maat := preload("res://plekken/tuin/maten.gd")

## Voor alles wat ergens staat.
static func op(x: int, _y: int) -> float: return 1.0 + 0.8 * clampf(1.0 - x / 270.0, 0.0, 1.0)

## Voor de grond en de muur: overal even licht, anders lopen er brede banen stippels door het gras. Wat er donkerder is, is een schaduw.
static func grond(_x: int, y: int) -> float: return 2.0 if y >= Maat.GROND else 1.0

## Een plaatje met zijn voetpunt, zonder de lege rand eromheen.
static func plaat(img: Image, voet: Vector2i) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - voet.x, r.position.y - voet.y)

## Een bord, als plaat met dit voetpunt. `licht`: het geeft licht, zoals de borden op het dak. Maar het is hier dag: alleen de rand om het hout gloeit, met een smal randje licht eromheen.
static func bord(t: Penseel, voet: Vector2i, vak: Rect2i, licht: bool) -> Art.Plaat:
	const GLOED := 5
	if not licht: return plaat(t.klaar(), voet)
	for x in range(vak.position.x - 1, vak.end.x + 1): for y in range(vak.position.y - 1, vak.end.y + 1):
		if not vak.has_point(Vector2i(x, y)): t._stip(x, y, Palet.LICHT if y < vak.position.y or x >= vak.end.x else Palet.LICHT_D)
	var hout := t.klaar()
	var img := Image.create_empty(hout.get_width() + GLOED * 2, hout.get_height() + GLOED * 2, false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2(x - GLOED + 0.5, y - GLOED + 0.5)
			var d := Vector2(maxf(0.0, maxf(vak.position.x - 5 - q.x, q.x - vak.end.x - 5)), maxf(0.0, maxf(vak.position.y - 5 - q.y, q.y - vak.end.y - 5))).length()
			if d < GLOED: img.set_pixel(x, y, Color(Palet.LICHT, [0.5, 0.4, 0.3, 0.2, 0.1][int(d)]))
	img.blend_rect(hout, Rect2i(Vector2i.ZERO, hout.get_size()), Vector2i(GLOED, GLOED))
	return plaat(img, voet + Vector2i(GLOED, GLOED))
