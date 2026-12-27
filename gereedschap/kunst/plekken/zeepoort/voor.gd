# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Helemaal vooraan, in de hoeken onder in beeld: links een rol touw, rechts een rode boei. Op een tablet en een korte telefoon ligt daar de balk. Voetpunt: midden onder.
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const R := preload("res://plekken/zeepoort/rijen.gd")
static func licht(_x: int, _y: int) -> float: return 1.0

static func touw(_p := {}) -> Art.Plaat:
	var v := Vel.new(90, 60)
	for i in 4:
		var y := 48 - i * 8
		v.ov(44, y, 36 - i * 2, 11, R.RIET, func(x: int, yy: int) -> int: return 2 + (1 if posmod(x + yy * 2, 7) < 2 else 0) + (1 if yy > y + 5 else 0))
	v.ov(44, 23, 18, 5.0, R.HOUT, 7, {"kant": false})
	v.omlijn(6)
	return v.plaat(Vector2i(44, 58), licht)

static func boei(_p := {}) -> Art.Plaat:
	var v := Vel.new(80, 80)
	v.slinger([[34, 14], [36, 4], [44, 4], [46, 14]], 3.0, R.IJZER, 3)
	v.ov(40, 42, 29, 30, R.KORAAL, 3, {"bol": true})
	v._vorm(Rect2(8, 34, 64, 16), func(q: Vector2) -> bool: return ((q - Vector2(40, 42)) / Vector2(29, 30)).length() <= 1.0 and absf(q.y - 42.0 - 3.0 * cos((q.x - 40.0) / 20.0)) < 6.0, R.WIT, func(x: int, _y: int) -> int: return 1 if x > 34 else 3, {})
	v.omlijn(6)
	return v.plaat(Vector2i(40, 72), licht)
