# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een doek (beeld1/doek.gd) dat rekent in pixels van de plek: alles aan de grote trap is recht van voren getekend, met de zon van rechts.
##   var v := Vel.new(92, 134, 90, 170)            het stuk van de plek waar je op tekent: links, boven, breed, hoog
##   v.vul(Rect2i(97, 186, 76, 108), LEER, func(x: int, y: int) -> Variant: return 3.2)      een toon per pixel (een breuk mag); null = hier niets
##   v.vlak([[0, 0], [9, 4], [3, 8]], T.STEEN, 2.0)           een veelhoek, met een toon of een functie
##   v.lijn([[0, 0], [9, 4]], 1.5, T.IJZER, 3.0)              een streep met een dikte
##   return v.klaar()                              een plaat, met de donkere rand die om alles in het spel zit; zijn voetpunt is de hoek linksboven van de plek
const Art := preload("res://kern/art.gd")
const Doek := preload("res://beeld1/doek.gd")
const Spullen := preload("res://plekken/dak/spullen.gd")

const LEER: Array = [Color("#F6D3A8"), Color("#E5B684"), Color("#CF9767"), Color("#B57A50"), Color("#996141"), Color("#7C4C38"), Color("#623B31"), Color("#4B2D2B"), Color("#382124"), Color("#291820")]      ## het leer van de deur
const LINT: Array = [Color("#FBB9A4"), Color("#F2917C"), Color("#E06B60"), Color("#C24F53"), Color("#9E3E4B"), Color("#7B3043"), Color("#5D2639"), Color("#451E2F"), Color("#331827"), Color("#24121D")]
const PAPIER: Array = [Color("#FFFDF0"), Color("#FBF2DA"), Color("#F0E2C4"), Color("#DFCBAC"), Color("#C5AD97"), Color("#A68D87"), Color("#867079"), Color("#6A586A"), Color("#52455A"), Color("#3D344A")]

var d: Doek
var x0: int
var y0: int

func _init(x: int, y: int, breed: int, hoog: int) -> void:
	x0 = x
	y0 = y
	d = Doek.new(breed, hoog)

func zet(x: int, y: int, rij: Array, toon: float) -> void: d.zet(x - x0, y - y0, rij, clampi(Doek.trap(toon, x, y), 0, rij.size() - 1))

func kleur(x: int, y: int, k: Color) -> void: d.kleur(x - x0, y - y0, k)

## Staat hier al iets?
func vol(x: int, y: int) -> bool:
	if x < x0 or y < y0 or x >= x0 + d.b or y >= y0 + d.h: return false
	var i := (y - y0) * d.b + x - x0
	return d._rij[i] != Doek.LEEG or d._vast[i] != Doek.LEEG

func wis(x: int, y: int) -> void:
	if not vol(x, y): return
	var i := (y - y0) * d.b + x - x0
	d._rij[i] = Doek.LEEG
	d._vast[i] = Doek.LEEG

## Maakt wat er al staat donkerder (of lichter, onder nul).
func tint(x: int, y: int, erbij: int) -> void:
	if vol(x, y): d.tint(x - x0, y - y0, erbij)

func vul(r: Rect2i, rij: Array, f: Callable) -> void:
	for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x):
		var t: Variant = f.call(x, y)
		if t != null: zet(x, y, rij, t)

func vlak(punten: Array, rij: Array, toon: Variant) -> void:
	var p := PackedVector2Array(punten.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	var k := Rect2(p[0], Vector2.ZERO)
	for q in p: k = k.expand(q)
	for y in range(floori(k.position.y), ceili(k.end.y) + 1): for x in range(floori(k.position.x), ceili(k.end.x) + 1):
		if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), p): continue
		var t: Variant = toon.call(x, y) if toon is Callable else toon
		if t != null: zet(x, y, rij, t)

func lijn(punten: Array, dik: float, rij: Array, toon: Variant) -> void:
	var p := PackedVector2Array(punten.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	var k := Rect2(p[0], Vector2.ZERO)
	for q in p: k = k.expand(q)
	k = k.grow(dik)
	for y in range(floori(k.position.y), ceili(k.end.y) + 1): for x in range(floori(k.position.x), ceili(k.end.x) + 1):
		var af := 1e9
		var bij := Vector2.ZERO
		for i in p.size() - 1:
			var c := Geometry2D.get_closest_point_to_segment(Vector2(x + 0.5, y + 0.5), p[i], p[i + 1])
			if c.distance_to(Vector2(x + 0.5, y + 0.5)) < af:
				af = c.distance_to(Vector2(x + 0.5, y + 0.5))
				bij = Vector2(x + 0.5, y + 0.5) - c
		if af > dik / 2.0: continue
		zet(x, y, rij, toon.call(x, y) if toon is Callable else toon - bij.dot(Vector2(0.55, -0.84)) * 1.1)      # rond, met de zon van rechtsboven

## Een bol of een ovaal, rond geschaduwd.
func bol(mx: float, my: float, rx: float, ry: float, rij: Array, toon: float, kracht := 1.5) -> void:
	for y in range(floori(my - ry), ceili(my + ry) + 1): for x in range(floori(mx - rx), ceili(mx + rx) + 1):
		var q := Vector2((x + 0.5 - mx) / rx, (y + 0.5 - my) / ry)
		if q.length() <= 1.0: zet(x, y, rij, toon - q.dot(Vector2(0.5, -0.8)) * kracht)

func beeld() -> Image: return d.klaar(func(_x: int, _y: int) -> float: return 0.0)

func klaar(omlijn := true) -> Art.Plaat:
	return Art.Plaat.new(Spullen._omlijn(beeld()), x0 - 1, y0 - 1) if omlijn else Art.Plaat.new(beeld(), x0, y0)

## Hoeveel zon er valt: rechts het meest. 0 tot 1.
static func zon(x: float) -> float: return clampf(x / 270.0, 0.0, 1.0)
