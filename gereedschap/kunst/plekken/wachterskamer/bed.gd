# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het bed van de wachter: de ene helft van een schelp staat rechtop, de andere ligt als een bak op zijn bolle kant, en wiebelt.
##   bed({"hoek": 0.0})      hoek in graden: zover helt hij over
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Spul := preload("res://plekken/wachterskamer/spul.gd")
const M := preload("res://plekken/wachterskamer/maten.gd")
const R := preload("res://plekken/wachterskamer/rijen.gd")

static func bed(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var m := Vector2(M.BED)
	var hoek := deg_to_rad(float(p.get("hoek", 0.0)))
	var om := m + Vector2(0, -44)                                             # hij rolt om dit punt
	var terug := func(q: Vector2) -> Vector2: return (q - om).rotated(-hoek) + om - m
	var alles := Rect2(m.x - 60, m.y - 84, 120, 86)
	# de rug: een waaier met ribben en een geschulpte rand
	var rib := func(a: float) -> float: return a / PI * 9.0
	v._vorm(alles, func(w: Vector2) -> bool:
		var q: Vector2 = terug.call(w) + Vector2(0, 22)
		var a := atan2(-q.y, q.x)
		return q.y < 4 and q.length() < 44.0 + 2.6 * absf(sin(rib.call(a) * PI)), R.SCHELP, func(x: int, y: int) -> int:
			var q: Vector2 = terug.call(Vector2(x + 0.5, y + 0.5)) + Vector2(0, 22)
			var f: float = rib.call(atan2(-q.y, q.x))
			var g := f - floorf(f)
			return 5 if g < 0.13 and q.length() > 9 else 1 if g > 0.55 and g < 0.8 else 2 if q.length() < 38 else 3, {})
	# het kussen en de deken
	v._vorm(alles, func(w: Vector2) -> bool: return ((terug.call(w) - Vector2(-19, -38)) / Vector2(18, 9.5)).length() < 1.0, R.LAKEN, 1, {})
	v._vorm(alles, func(w: Vector2) -> bool: return ((terug.call(w) - Vector2(12, -31)) / Vector2(33, 11.5)).length() < 1.0, R.PETROL, func(x: int, y: int) -> int:
		var q: Vector2 = terug.call(Vector2(x + 0.5, y + 0.5))
		return 0 if posmod(floori(q.x), 11) == 4 and posmod(floori(q.y) + (4 if posmod(floori(q.x / 11.0), 2) == 0 else 0), 9) < 1 else 2 if q.y < -36 else 3, {})
	v._vorm(alles, func(w: Vector2) -> bool:
		var q: Vector2 = terug.call(w)
		return ((q - Vector2(-16, -31)) / Vector2(9, 9.5)).length() < 1.0 and q.x > -20, R.LAKEN, 2, {})      # de omslag
	# de bak
	v._vorm(alles, func(w: Vector2) -> bool:
		var q: Vector2 = terug.call(w)
		return q.y > -31 + 1.8 * absf(sin((q.x + 51) / 102.0 * 9.0 * PI)) and (q - Vector2(0, -44)).length() < 58 and q.y < 0 and absf(q.x) < 50, R.SCHELP, func(x: int, y: int) -> int:
			var q: Vector2 = terug.call(Vector2(x + 0.5, y + 0.5))
			var f := atan2(q.x, 26.0 - q.y * 0.8 + 6.0) * 5.6 + 20.0
			var g := f - floorf(f)
			return 6 if g < 0.12 else (2 if g > 0.55 and g < 0.8 else 3) + (1 if q.y > -9 else 0), {})
	v.omlijn(6)
	return v.plaat(M.BED, Spul.licht)
