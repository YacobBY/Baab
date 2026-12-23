# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht.png + .json: plaatjes van licht, 90 x 90, die boven een bord zweven als het woord gelezen is. Het midden ligt op (0, 0).
##   deur   slagtand   vlam        gouden lijnen met een gloed en sterretjes; de rest is doorzichtig
## Een nieuw plaatje: een functie met die naam die lijnen geeft (rijen punten op een vel van 90 x 90), en de naam in ALLE.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")

const MAAT := 90
const ALLE := {
	"deur": [[9, 24, 4], [80, 16, 5], [83, 45, 3], [7, 52, 5], [18, 8, 3], [70, 5, 2], [80, 66, 4], [11, 71, 2]],
	"slagtand": [[14, 62, 5], [31, 78, 3], [62, 22, 4], [80, 74, 3], [54, 7, 2], [8, 34, 3], [82, 38, 4], [56, 81, 4]],
	"vlam": [[14, 30, 4], [78, 24, 5], [80, 58, 3], [10, 60, 5], [26, 10, 3], [68, 6, 2], [72, 80, 4], [18, 82, 2]],
}          ## de sterretjes erbij: x, y, grootte
const KERN: Array = [Color("#FFFEEE"), Color("#FFF0A8"), Color("#FFD55E"), Color("#EFA53A")]
const GLOED := Color("#FFBE4A")

static func _boog(cx: float, cy: float, rx: float, ry: float, van: float, tot: float) -> Array:
	var uit: Array = []
	for i in 33: uit.append(Vector2(cx + cos(deg_to_rad(lerpf(van, tot, i / 32.0))) * rx, cy - sin(deg_to_rad(lerpf(van, tot, i / 32.0))) * ry))
	return uit

static func _krom(punten: Array) -> Array:
	var c := Curve2D.new()
	for i in punten.size():
		var voor: Vector2 = punten[maxi(0, i - 1)]
		var na: Vector2 = punten[mini(punten.size() - 1, i + 1)]
		c.add_point(punten[i], (voor - na) / 6.0, (na - voor) / 6.0)
	return Array(c.tessellate(5, 3.0))

## Een deur met een boog: de lijst, de deur erin, een zon met stralen als bovenlicht, twee vakken boven elkaar, een ronde knop en een stoep.
static func deur() -> Array:
	var uit := [[Vector2(19, 80)] + _boog(45, 36, 26, 26, 180, 0) + [Vector2(71, 80)], [Vector2(26, 80)] + _boog(45, 36, 19, 19, 180, 0) + [Vector2(64, 80)],
		[Vector2(26, 38), Vector2(64, 38)], [Vector2(12, 81), Vector2(78, 81)], [Vector2(45, 36), Vector2(45, 19)], [Vector2(40, 34), Vector2(32, 25)], [Vector2(50, 34), Vector2(58, 25)]]
	for v: Array in [[45, 58], [65, 74]]: uit.append([Vector2(33, v[0]), Vector2(51, v[0]), Vector2(51, v[1]), Vector2(33, v[1]), Vector2(33, v[0])])
	return uit

static func slagtand() -> Array:
	return [_krom([Vector2(82, 58), Vector2(62, 65), Vector2(42, 58), Vector2(27, 41), Vector2(20, 22), Vector2(25, 11), Vector2(36, 11), Vector2(42, 27), Vector2(52, 42), Vector2(66, 52), Vector2(82, 58)]),
		_krom([Vector2(25, 33), Vector2(33, 33), Vector2(40, 28)]), _krom([Vector2(31, 45), Vector2(39, 44), Vector2(46, 38)])]

static func vlam() -> Array:
	return [_krom([Vector2(45, 6), Vector2(50, 22), Vector2(62, 36), Vector2(68, 54), Vector2(61, 72), Vector2(45, 80), Vector2(29, 72), Vector2(22, 55), Vector2(28, 40), Vector2(34, 46), Vector2(38, 30), Vector2(45, 6)]),
		_krom([Vector2(46, 42), Vector2(54, 56), Vector2(54, 68), Vector2(45, 74), Vector2(36, 68), Vector2(36, 58), Vector2(46, 42)])]

static func maak(naam: String) -> Image:
	var lijnen: Array = load("res://onderdelen/licht.gd").call(naam)
	var af := PackedFloat32Array()
	af.resize(MAAT * MAAT)
	af.fill(99.0)
	var raak := func(a: Vector2, b: Vector2, dun: float) -> void:
		var k := Rect2(a, Vector2.ZERO).expand(b).grow(10.0)
		for y in range(maxi(0, floori(k.position.y)), mini(MAAT, ceili(k.end.y))):
			for x in range(maxi(0, floori(k.position.x)), mini(MAAT, ceili(k.end.x))):
				var p := Vector2(x + 0.5, y + 0.5)
				af[y * MAAT + x] = minf(af[y * MAAT + x], p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) + dun)
	for l: Array in lijnen: for i in l.size() - 1: raak.call(l[i] + Vector2(0.5, 0.5), l[i + 1] + Vector2(0.5, 0.5), 0.0)
	if naam == "deur": raak.call(Vector2(58, 61.5), Vector2(58, 61.5), -1.9)             # de knop
	for s: Array in ALLE[naam]:
		var m := Vector2(s[0] + 0.5, s[1] + 0.5)
		for q: Vector2 in [Vector2(1, 0), Vector2(0, 1)]: raak.call(m - q * float(s[2]), m + q * float(s[2]), 1.0)
		raak.call(m, m, -0.4)
	var img := Image.create_empty(MAAT, MAAT, false, Image.FORMAT_RGBA8)
	for y in MAAT:
		for x in MAAT:
			var a := af[y * MAAT + x]
			var k := Color.TRANSPARENT
			if a < 0.75: k = KERN[0]
			elif a < 1.25: k = KERN[1]
			elif a < 1.8: k = KERN[2]
			elif a < 2.5: k = KERN[3]
			elif a < 4.0: k = Color(GLOED, 0.5)
			elif a < 5.8: k = Color(GLOED, 0.28)
			elif a < 8.0: k = Color(GLOED, 0.13)
			if k.a > 0.0: img.set_pixel(x, y, k)
	return img

static func bak(uit: String) -> void:
	var platen := {}
	for n: String in ALLE: platen[n] = Art.Plaat.new(maak(n), -MAAT / 2, -MAAT / 2)
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/licht.png")
	load("res://kern/bak.gd")._schrijf(uit + "/licht.json", {"platen": at[1]})
