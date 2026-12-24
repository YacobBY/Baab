# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://beeld1/doek.gd"
## Een doek zo groot als de kamer, met de vormen die de werkplaats nodig heeft. Alles staat op de plek waar het in de kamer hoort, dus het licht valt overal vanzelf goed.
## Een kleur is een rij van licht naar donker en een toon daarin (doek.gd); `toon` is een getal, of f(x, y) -> int, null = hier niets.
##   var v := Vel.new()
##   v.blok(136, 119, 180, 176, Rijen.TEAL, 1)              van (x0, y0) tot (x1, y1), met een lichte en een donkere kant
##   v.vh([[4, 4], [20, 6], [12, 28]], Rijen.HOUT, 2)       veelhoek       v.ov(16, 16, 9, 7, Rijen.KOPER, 1)       ovaal, bol geschaduwd met "bol"
##   v.st([[4, 28], [28, 4]], 3.0, Rijen.HOUT, 1)           streep met een dikte
##   v.omlijn()                                              een donkere lijn om alles heen, zoals om alles in het spel
##   v.plaat(Vector2i(158, 176))                             uitgesneden, als plaat met dat voetpunt
const Art := preload("res://kern/art.gd")

var _x0 := 9999                     ## tussen deze kolommen en rijen staat er iets
var _y0 := 9999
var _x1 := -1
var _y1 := -1

func _init(breed := 270, hoog := 360) -> void: super(breed, hoog)

func _merk(x: int, y: int) -> void:
	if x < _x0: _x0 = maxi(0, x)
	if y < _y0: _y0 = maxi(0, y)
	if x > _x1: _x1 = mini(b - 1, x)
	if y > _y1: _y1 = mini(h - 1, y)

func zet(x: int, y: int, rij: Array, toon: int) -> void:
	_merk(x, y)
	super(x, y, rij, toon)

func kleur(x: int, y: int, k: Color) -> void:
	_merk(x, y)
	super(x, y, k)

func vol(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < b and y < h and (_rij[y * b + x] != LEEG or _vast[y * b + x] != LEEG)

func wis(x: int, y: int) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	_rij[y * b + x] = LEEG
	_vast[y * b + x] = LEEG

## Elke pixel van `waar` waar `binnen` klopt. Opties: kant (true: de rand rechts en boven een trap lichter, links en onder een trap donkerder), lijn (true: een donker lijntje op
## wat er al stond, net buiten de vorm), op (true: alleen op wat er al staat), bol (true: banden rond een lichtpunt rechtsboven).
func _vorm(waar: Rect2, binnen: Callable, rij: Array, toon: Variant, o: Dictionary) -> void:
	var r := Rect2i(Rect2i(waar.grow(1.0)).intersection(Rect2i(0, 0, b, h)))
	var m := {}
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if o.get("op", false) and not vol(x, y): continue
			if binnen.call(Vector2(x + 0.5, y + 0.5)): m[Vector2i(x, y)] = true
	if o.get("lijn", true) and not o.get("op", false):
		var om := {}
		for q: Vector2i in m: for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: if not m.has(q + d) and vol(q.x + d.x, q.y + d.y): om[q + d] = true
		for q: Vector2i in om: tint(q.x, q.y, 3)
	for q: Vector2i in m:
		var t: Variant = toon.call(q.x, q.y) if toon is Callable else toon
		if t == null: continue
		if o.get("bol", false):
			var u := (Vector2(q) + Vector2(0.5, 0.5) - waar.get_center()) / (waar.size * 0.5)
			var af := (u - Vector2(0.34, -0.40)).length()
			t += -1 if af < 0.42 else 0 if af < 1.0 else 1 if af < 1.34 else 2
		elif o.get("kant", true):
			if not m.has(q + Vector2i.UP) or not m.has(q + Vector2i.RIGHT): t -= 1
			elif not m.has(q + Vector2i.DOWN) or not m.has(q + Vector2i.LEFT): t += 1
		zet(q.x, q.y, rij, t)

func blok(x0: float, y0: float, x1: float, y1: float, rij: Array, toon: Variant = 1, o := {}) -> void:
	var rond: float = o.get("rond", 0.0)
	var m := Vector2(x0 + x1, y0 + y1) * 0.5
	var half := Vector2(x1 - x0, y1 - y0) * 0.5
	_vorm(Rect2(x0, y0, x1 - x0, y1 - y0), func(q: Vector2) -> bool:
		var d := (q - m).abs() - half
		if d.x > 0.0 or d.y > 0.0: return false
		d += Vector2(rond, rond)
		return rond <= 0.0 or minf(d.x, d.y) < 0.0 or d.length() <= rond, rij, toon, o)

func vh(punten: Array, rij: Array, toon: Variant = 1, o := {}) -> void:
	var p := PackedVector2Array()
	for q: Array in punten: p.append(Vector2(q[0], q[1]))
	_vorm(_kader(punten), func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, p), rij, toon, o)

func ov(cx: float, cy: float, rx: float, ry: float, rij: Array, toon: Variant = 1, o := {}) -> void:
	_vorm(Rect2(cx - rx, cy - ry, 2.0 * rx, 2.0 * ry), func(q: Vector2) -> bool: return ((q - Vector2(cx, cy)) / Vector2(rx, ry)).length_squared() <= 1.0, rij, toon, o)

func st(punten: Array, dik: float, rij: Array, toon: Variant = 1, o := {}) -> void:
	_vorm(_kader(punten).grow(dik * 0.5 + 1.0), func(q: Vector2) -> bool: return tot_lijn(q, punten) <= dik * 0.5, rij, toon, o)

## Een vloeiende lijn door de punten.
func slinger(punten: Array, dik: float, rij: Array, toon: Variant = 1, o := {}) -> void: st(vloeiend(punten), dik, rij, toon, o)

static func vloeiend(punten: Array) -> Array:
	var c := Curve2D.new()
	for i in punten.size():
		var a := Vector2(punten[maxi(0, i - 1)][0], punten[maxi(0, i - 1)][1])
		var z := Vector2(punten[mini(punten.size() - 1, i + 1)][0], punten[mini(punten.size() - 1, i + 1)][1])
		c.add_point(Vector2(punten[i][0], punten[i][1]), (a - z) / 6.0, (z - a) / 6.0)
	return Array(c.tessellate(4, 5.0)).map(func(q: Vector2) -> Array: return [q.x, q.y])

static func tot_lijn(q: Vector2, punten: Array) -> float:
	var d := INF
	for i in punten.size() - 1: d = minf(d, q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q, Vector2(punten[i][0], punten[i][1]), Vector2(punten[i + 1][0], punten[i + 1][1]))))
	return sqrt(d)

static func _kader(punten: Array) -> Rect2:
	var k := Rect2(punten[0][0], punten[0][1], 0, 0)
	for q: Array in punten: k = k.expand(Vector2(q[0], q[1]))
	return k

## Een donkere lijn van een pixel om alles wat er staat; `toon` erbij.
func omlijn(toon := 5) -> void:
	var bij := []
	for y in range(maxi(0, _y0 - 1), mini(h, _y1 + 2)):
		for x in range(maxi(0, _x0 - 1), mini(b, _x1 + 2)):
			if vol(x, y): continue
			for d: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT]:
				var i := (y + d.y) * b + x + d.x
				if not vol(x + d.x, y + d.y) or _rij[i] == LEEG: continue
				bij.append([x, y, _rijen[_rij[i]], maxi(_toon[i] + 2, toon)])
				break
	for q: Array in bij: zet(q[0], q[1], q[2], q[3])

## Uitgesneden, met het licht `licht` (f(x, y) -> trappen), als plaat met dit voetpunt.
func plaat(voet: Vector2i, licht: Callable) -> Art.Plaat:
	var vak := Rect2i(_x0, _y0, _x1 - _x0 + 1, _y1 - _y0 + 1)
	var img := Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
	for y in vak.size.y:
		for x in vak.size.x:
			var i := (y + _y0) * b + x + _x0
			if _vast[i] != LEEG: img.set_pixel(x, y, Color.hex(_vast[i]))
			elif _rij[i] != LEEG:
				var rij: Array = _rijen[_rij[i]]
				img.set_pixel(x, y, rij[clampi(_toon[i] + trap(licht.call(x + _x0, y + _y0), x + _x0, y + _y0), 0, rij.size() - 1)])
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), _x0 + r.position.x - voet.x, _y0 + r.position.y - voet.y)
