# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bel op de berg van dichtbij: een eigen plaat, zo groot als de plek. De wind duwt hem opzij, en dan is hij de letter Djiem: de balk is de streep bovenaan, zijn rug de ronde buik, en de klepel hangt binnenin,
## precies waar het lichtje komt. De vorm komt uit spel/kern/letters.json.
##   achter({})                      lucht en een bergtop: 270 bij 330, rij 0 is rij 0 van de plek
##   bel({"stand": 0})               0 recht, 1 en 2 onderweg, 3 schuin: de letter. Zonder klepel
##   klepel({})                      de klepel los: voetpunt is zijn midden
##   Groot.klepelpunt() -> Vector2   waar hij hangt als de bel schuin hangt: het lichtje van Djiem
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("res://beeld1/doek.gd")
const Letters := preload("res://plekken/markt/letters.gd")
const Achter := preload("res://plekken/brug/achter.gd")
const Spul := preload("res://plekken/brug/spul.gd")
const R := preload("res://plekken/brug/rijen.gd")
const S := 0.8                         ## kunstpixels per letterhonderdste
const NUL := Vector2(72, 176)          ## waar (0, 0) van de letter ligt
const HAAK := Vector2(104, 132)        ## hier draait de bel
const HOOG := 330
const HOEK: Array = [0.0, -26.0, -48.0]

static func licht(_x: int, _y: int) -> float: return 0.6
static func lijn() -> PackedVector2Array: return Letters.lijn("djiem_los", S, NUL)
static func vak() -> Rect2: return Letters.vak("djiem_los", S, NUL)
static func klepelpunt() -> Vector2:
	var pad := ProjectSettings.globalize_path("res://").path_join("../../spel/kern/letters.json")
	var q: PackedFloat64Array = JSON.parse_string(FileAccess.get_file_as_string(pad))["letters"]["djiem_los"].get_slice("/", 1).strip_edges().split_floats(",")
	return NUL + Vector2(q[0], -q[1]) * S

static func achter(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, HOOG, false, Image.FORMAT_RGBA8)
	for y in HOOG: for x in 270: img.set_pixel(x, y, Achter.HEMEL[clampi(Doek.trap(0.5 + y / 46.0, x, y), 0, 7)])
	var v := Vel.new(270, HOOG)
	for x in 270:                                              # heuvels in de verte, en de top van de berg
		var ver := 262.0 - 9.0 * sin(x * 0.03 + 0.6) - 3.0 * sin(x * 0.09)
		for y in range(int(ver), HOOG): v.kleur(x, y, Color("#D5DEDF") if y < ver + 3 else Color("#C6D5DA"))
		var top := 282.0 + 26.0 * pow(absf(x - 135.0) / 135.0, 2.0) + 1.5 * sin(x * 0.4)
		for y in range(int(top), HOOG): v.zet(x, y, R.WEI, clampi(2 + int((y - top) / 16.0) + (1 if Ruis.vlek(x * 1.0, y * 2.0, 9.0, 4) > 0.6 else 0) - (2 if y < top + 2 else 0), 0, 5))
	for q: Array in [[24, 300], [70, 291], [196, 292], [240, 304], [130, 306]]: for i in 5: v.st([[q[0] + i * 2 - 4, q[1]], [q[0] + i * 3 - 6, q[1] - 7 + absi(i - 2)]], 1.3, R.WEI, 1 + i % 2, {"lijn": false})
	img.blend_rect(v.klaar(func(_x: int, _y: int) -> float: return 0.0), Rect2i(0, 0, 270, HOOG), Vector2i.ZERO)
	return Art.Plaat.new(img, 0, 0)

## De balk: precies zo lang als de streep van de letter, op twee dunne palen die er licht achter staan.
static func _balk(v: Vel, nu: PackedVector2Array) -> void:
	for x: int in [62, 208]:
		v.blok(x - 4, 124, x + 4, 296, R.HOUT, func(xx: int, y: int) -> int: return Spul._nerf(y, xx, 1, 7))
	v.blok(56, 123, 214, 129, R.HOUT, 1, {"rond": 2.0})
	v.omlijn(4)
	var l: Array = []
	for q in nu:
		l.append([q.x, q.y])
		if q.x > NUL.x + 122.0 * S: break
	v.st(l, 15.0, R.HOUT, func(x: int, y: int) -> int: return Spul._nerf(x, y, 4, 7))

static func bel(p := {}) -> Art.Plaat:
	var s: int = p.get("stand", 0)
	var v := Vel.new(270, HOOG)
	var l := lijn()
	_balk(v, l)
	if s < 3: recht(v, HAAK, deg_to_rad(HOEK[s]))
	else: _schuin(v, l)
	v.omlijn(7)
	return v.plaat(Vector2i.ZERO, licht)

## De bel zoals hij hangt, `h` gedraaid om `haak`; `s` is hoe groot (1 = van de haak tot de rand 100 kunstpixels). De bel op de plek `berg` is dezelfde, wat kleiner.
static func recht(v: Vel, haak: Vector2, h: float, s := 1.0, met_klepel := true) -> void:
	var om := func(q: Array) -> Array:
		var u := Vector2(q[0], q[1]).rotated(h) * s + haak
		return [u.x, u.y]
	v.st([om.call([0, -2]), om.call([0, 12])], 9.0 * s, R.KETTING, 3)
	var k: Vector2 = haak + Vector2(0, 104).rotated(h * 0.55) * s
	if met_klepel: v.ov(k.x, k.y, 9.5 * s, 9.5 * s, R.BRONS, 7, {"bol": true})
	var rand: Array = Vel.vloeiend([[-49, 100], [-40, 82], [-35, 58], [-32, 32], [-20, 12], [0, 6], [20, 12], [32, 32], [35, 58], [40, 82], [49, 100]].map(om))
	v.vh(rand, R.BRONS, func(x: int, y: int) -> int:
		var q := (Vector2(x + 0.5, y + 0.5) - haak).rotated(-h) / s
		var half := 34.0 + 15.0 * pow(clampf((q.y - 60.0) / 40.0, 0.0, 1.0), 1.5)
		var u := q.x / half
		var t := 3 + (2 if u < -0.62 else 1 if u < -0.25 else 0) - (2 if u > 0.32 and u < 0.56 else 1 if u > 0.1 and u < 0.78 else 0)
		if absf(q.y - 80.0) < 1.6 or absf(q.y - 74.0) < 1.0: t += 2
		return t)
	var z := absf(sin(h)) * 17.0
	if z > 1.0:                                                # hij kantelt: je kijkt een stukje naar binnen
		var ruim := Rect2(haak.x - 130, haak.y - 10, 260, 170)
		v._vorm(ruim, func(q: Vector2) -> bool: return (((q - haak).rotated(-h) / s - Vector2(0, 100)) / Vector2(49, z)).length() <= 1.0, R.BRONS, 1, {"kant": false})
		v._vorm(ruim, func(q: Vector2) -> bool: return (((q - haak).rotated(-h) / s - Vector2(0, 100)) / Vector2(44, z - 3.0)).length() <= 1.0, R.DIEP, 3, {"kant": false, "lijn": false})

## Schuin: zijn rug is de buik van de letter.
static func _schuin(v: Vel, l: PackedVector2Array) -> void:
	var rug: Array = []
	var om := 0
	for i in l.size(): if l[i].x > l[om].x and i < l.size() / 2: om = i      # daar keert de streep om
	for i in range(om, l.size()): rug.append([l[i].x, l[i].y])
	var a := Vector2(rug[0][0], rug[0][1])
	var z := Vector2(rug[-1][0], rug[-1][1])
	var bol := Vel.vloeiend([[z.x, z.y], [z.x + 9.0, lerpf(z.y, a.y, 0.35)], [z.x + 4.0, lerpf(z.y, a.y, 0.7)], [a.x + 2.0, a.y + 6.0]])
	v.vh(rug + bol, R.DIEP, func(x: int, y: int) -> int: return 2 + int(clampf(Vector2(x - NUL.x - 104.0, (y - NUL.y - 20.0) * 0.9).length() / 18.0 - 2.4, 0.0, 3.0)), {"kant": false})      # hierin is het donker
	v.ov(NUL.x + 38.0, NUL.y - 27.0, 7.0, 7.0, R.KETTING, 3, {"bol": true})      # het oog waar hij aan hangt
	v.st(bol, 4.0, R.BRONS, 2, {"lijn": false})
	var hart := NUL + Vector2(82, 28) * S
	v.st(rug.slice(3), 2.0 * Letters.DIK * S, R.BRONS, func(x: int, y: int) -> int:      # het brons, met een streep licht erover
		var q := Vector2(x + 0.5, y + 0.5)
		var af := Vel.tot_lijn(q, rug)
		var buiten := (q - hart).length() > 0.0 and not Geometry2D.is_point_in_polygon(q, PackedVector2Array(rug.map(func(u: Array) -> Vector2: return Vector2(u[0], u[1]))))
		if buiten and af > 3.0 and af < 5.4: return 0
		return (2 if buiten else 4) + (1 if q.y > NUL.y + 40.0 else 0), {})

static func klepel(_p := {}) -> Art.Plaat:
	var v := Vel.new(30, 30)
	v.ov(15, 15, 8.4, 8.4, R.BRONS, 5, {"bol": true})
	v.omlijn(8)
	return v.plaat(Vector2i(15, 15), licht)
