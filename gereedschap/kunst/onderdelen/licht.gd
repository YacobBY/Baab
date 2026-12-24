# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/licht.png + .json: plaatjes van licht, 90 x 90, die boven een bord zweven als het woord gelezen is. Het midden ligt op (0, 0).
##   deur   slagtand   vlam   rana   baba      gouden lijnen met een gloed en sterretjes; de rest is doorzichtig
## Een nieuw plaatje: een functie met die naam die lijnen geeft (rijen punten op een vel van 90 x 90), en de naam in ALLE. Is er een ding aan waar je het aan herkent
## (een slagtand, een strik, een schort), maak dat dan helemaal van licht: de naam ook in VOL, en een functie <naam>_vol die veelhoeken geeft.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")

const MAAT := 90
const ALLE := {
	"deur": [[9, 24, 4], [80, 16, 5], [83, 45, 3], [7, 52, 5], [18, 8, 3], [70, 5, 2], [80, 66, 4], [11, 71, 2]],
	"slagtand": [[8, 74, 4], [10, 24, 5], [22, 8, 3], [58, 5, 2], [80, 74, 5], [52, 78, 4], [5, 38, 2], [66, 84, 2]],
	"vlam": [[14, 30, 4], [78, 24, 5], [80, 58, 3], [10, 60, 5], [26, 10, 3], [68, 6, 2], [72, 80, 4], [18, 82, 2]],
	"rana": [[9, 11, 4], [84, 38, 3], [12, 78, 4], [81, 78, 3], [49, 11, 3], [83, 14, 2]],
	"baba": [[6, 26, 3], [5, 68, 2], [45, 9, 3], [82, 12, 4], [85, 40, 3], [85, 70, 2]],
}          ## de sterretjes erbij: x, y, grootte
const VOL := ["slagtand", "rana", "baba"]
## Volle stippen: een oog, een knop. [x, y, straal]
const STIPPEN := {
	"slagtand": [[38.5, 29.5, 1.6]], "deur": [[58.0, 61.5, 1.9]],
	"rana": [[40.5, 45.5, 1.5], [64.5, 45.5, 1.5]],
}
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

## De kop van een olifant van opzij, met een slagtand die helemaal van licht is. Alleen een kromme tand zou net een maan zijn.
static func slagtand() -> Array:
	return [_krom([Vector2(56, 17), Vector2(43, 12), Vector2(31, 17), Vector2(25, 30), Vector2(21, 46), Vector2(18, 62), Vector2(21, 75), Vector2(30, 80), Vector2(37, 75)]),
		_krom([Vector2(37, 75), Vector2(30, 72), Vector2(28, 62), Vector2(32, 50)]), _krom([Vector2(40, 53), Vector2(47, 60), Vector2(58, 63)]),
		_krom([Vector2(53, 20), Vector2(66, 13), Vector2(79, 21), Vector2(83, 38), Vector2(77, 55), Vector2(66, 65), Vector2(57, 56), Vector2(52, 40), Vector2(53, 20)])]

static func slagtand_vol() -> Array:
	return [_krom([Vector2(35, 42), Vector2(27, 50), Vector2(16, 53), Vector2(5, 48)]) + _krom([Vector2(5, 48), Vector2(13, 60), Vector2(27, 63), Vector2(40, 57), Vector2(43, 49)])]

static func vlam() -> Array:
	return [_krom([Vector2(45, 6), Vector2(50, 22), Vector2(62, 36), Vector2(68, 54), Vector2(61, 72), Vector2(45, 80), Vector2(29, 72), Vector2(22, 55), Vector2(28, 40), Vector2(34, 46), Vector2(38, 30), Vector2(45, 6)]),
		_krom([Vector2(46, 42), Vector2(54, 56), Vector2(54, 68), Vector2(45, 74), Vector2(36, 68), Vector2(36, 58), Vector2(46, 42)])]

## Het gezicht van Rana, zoals op haar portret: een smal kopje, grote ogen, en een scheve strik bij haar oor. De strik is helemaal van licht.
static func rana() -> Array:
	return [_krom([Vector2(24, 38), Vector2(23, 50), Vector2(28, 64), Vector2(39, 74), Vector2(50, 76), Vector2(61, 74), Vector2(72, 64), Vector2(77, 50), Vector2(76, 38)]),
		[Vector2(28, 24), Vector2(30, 8), Vector2(40, 25)], _krom([Vector2(40, 25), Vector2(50, 24), Vector2(60, 25)]), _krom([Vector2(60, 25), Vector2(65, 15), Vector2(71, 7), Vector2(75, 22), Vector2(76, 38)]),
		_boog(38, 48, 6.5, 8.5, 0, 360), _boog(62, 48, 6.5, 8.5, 0, 360), [Vector2(48, 58), Vector2(52, 58), Vector2(50, 60), Vector2(48, 58)],
		_krom([Vector2(50, 60), Vector2(48, 65), Vector2(44, 66), Vector2(41, 63)]), _krom([Vector2(50, 60), Vector2(52, 65), Vector2(56, 66), Vector2(59, 63)]),
		[Vector2(26, 57), Vector2(14, 55)], [Vector2(27, 62), Vector2(16, 65)], [Vector2(74, 57), Vector2(84, 55)], [Vector2(73, 62), Vector2(82, 65)]]
static func rana_vol() -> Array:
	var strik := func(l: Array) -> Array: return _krom(l.map(func(q: Vector2) -> Vector2: return Vector2(25, 31) + q.rotated(-0.42)))
	return [strik.call([Vector2(0, -3), Vector2(-8, -7), Vector2(-17, -8), Vector2(-18, 0), Vector2(-17, 8), Vector2(-8, 6), Vector2(0, 3), Vector2(0, -3)]),
		strik.call([Vector2(0, -3), Vector2(8, -7), Vector2(17, -8), Vector2(18, 0), Vector2(17, 8), Vector2(8, 6), Vector2(0, 3), Vector2(0, -3)]),
		strik.call([Vector2(0, -5), Vector2(4, -4), Vector2(5, 0), Vector2(4, 4), Vector2(0, 5), Vector2(-4, 4), Vector2(-5, 0), Vector2(-4, -4), Vector2(0, -5)])]

## Het gezicht van Baba, zoals op zijn portret: brede wangen, strepen op zijn voorhoofd, wenkbrauwen, en zijn schort. Het schort is helemaal van licht.
static func baba() -> Array:
	return [_krom([Vector2(19, 34), Vector2(18, 43), Vector2(14, 50), Vector2(16, 59), Vector2(25, 65), Vector2(35, 68), Vector2(45, 69), Vector2(55, 68), Vector2(65, 65), Vector2(74, 59), Vector2(76, 50), Vector2(72, 43), Vector2(71, 34)]),
		_krom([Vector2(19, 34), Vector2(20, 20), Vector2(23, 6), Vector2(29, 13), Vector2(34, 21)]), _krom([Vector2(34, 21), Vector2(45, 20), Vector2(56, 21)]), _krom([Vector2(56, 21), Vector2(61, 13), Vector2(67, 6), Vector2(70, 20), Vector2(71, 34)]),
		[Vector2(45, 21), Vector2(45, 31)], [Vector2(38, 21), Vector2(38, 27)], [Vector2(52, 21), Vector2(52, 27)],
		_krom([Vector2(26, 45), Vector2(32, 38), Vector2(38, 45)]), _krom([Vector2(52, 45), Vector2(58, 38), Vector2(64, 45)]),
		_krom([Vector2(45, 54), Vector2(42, 59), Vector2(37, 60), Vector2(33, 57)]), _krom([Vector2(45, 54), Vector2(48, 59), Vector2(53, 60), Vector2(57, 57)]), [Vector2(42, 51), Vector2(48, 51), Vector2(45, 54), Vector2(42, 51)],
		_krom([Vector2(22, 69), Vector2(14, 76), Vector2(10, 88)]), _krom([Vector2(68, 69), Vector2(76, 76), Vector2(80, 88)])]
static func baba_vol() -> Array:
	return [[Vector2(25, 69), Vector2(31, 70), Vector2(33, 78), Vector2(57, 78), Vector2(59, 70), Vector2(65, 69), Vector2(69, 89), Vector2(21, 89)]]

## `waar`: het script waar dit plaatje in staat, met zijn eigen ALLE, VOL en STIPPEN (licht2.gd heeft die van verhaal 2).
static func maak(naam: String, waar := "res://onderdelen/licht.gd") -> Image:
	var hier = load(waar)
	var lijnen: Array = hier.call(naam)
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
	var vol: Array = hier.call(naam + "_vol") if naam in hier.VOL else []
	for s: Array in hier.STIPPEN.get(naam, []): raak.call(Vector2(s[0], s[1]), Vector2(s[0], s[1]), -float(s[2]))
	for s: Array in hier.ALLE[naam]:
		var m := Vector2(s[0] + 0.5, s[1] + 0.5)
		for q: Vector2 in [Vector2(1, 0), Vector2(0, 1)]: raak.call(m - q * float(s[2]), m + q * float(s[2]), 1.0)
		raak.call(m, m, -0.4)
	var img := Image.create_empty(MAAT, MAAT, false, Image.FORMAT_RGBA8)
	for y in MAAT:
		for x in MAAT:
			var a := af[y * MAAT + x]
			for v: Array in vol:
				var p := Vector2(x + 0.5, y + 0.5)
				var rand := 99.0
				for i in v.size(): rand = minf(rand, p.distance_to(Geometry2D.get_closest_point_to_segment(p, v[i], v[(i + 1) % v.size()])))
				if Geometry2D.is_point_in_polygon(p, PackedVector2Array(v)): a = 0.0 if rand > 1.0 else 1.5
				elif rand < 1.3: a = 2.0
				elif rand < 5.0: a = minf(a, 2.5 + rand * 0.5)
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
