# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De fontein. De bak, de zuil en de schaal zijn van voxels; het water is er pixel voor pixel in getekend.
##   Bron.fontein({"beeld": 0})         0 tot 3: het water stroomt        Bron.fontein({"spuit": 2})      1 tot 3: een straal, zo hoog
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const STRAAL := 10.5
const WATER := 5.6                 ## zo hoog staat het water, in voxels
const SCHAAL := 15.0               ## en zo hoog ligt de rand van de schaal
const VLAK := Color(1, 0, 1)       ## hier komt water
const B := 72
const H := 112
const VOET := Vector2i(36, 90)
const WIT := Color("#FBFFFE")

static func fontein(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var spuit: int = p.get("spuit", 0)
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	_plak(img, Art.bak(_bak_steen()))
	for y in H:
		for x in B:
			var c := img.get_pixel(x, y)
			if c.a > 0.0 and c.g < 0.36 and c.r > 0.5 and c.b > 0.5: img.set_pixel(x, y, _water(x - VOET.x + 0.5, y - VOET.y + 0.5, k))
	for i in 12: if _achter(i): _boog(img, i, k)
	_plak(img, Art.bak(_zuil(), false))
	_plak(img, Art.bak(_schaal()))
	_schaalwater(img, k)
	_straal(img, k, spuit)
	for i in 12: if not _achter(i): _boog(img, i, k)
	return Art.Plaat.new(img, -VOET.x, -VOET.y)

static func _plak(img: Image, pl: Art.Plaat) -> void:
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), VOET + Vector2i(pl.dx, pl.dy))

## Een punt in voxels, op het doek.
static func _px(x: float, y: float, z: float) -> Vector2: return Vector2(VOET) + Vector2((x - z) * 2.0, x + z - 2.0 * y + 2.0)

static func _stip(img: Image, q: Vector2, k: Color) -> void:
	var i := Vector2i(q.floor())
	if i.x >= 0 and i.y >= 0 and i.x < B and i.y < H: img.set_pixelv(i, k)

## De bak: blauwe en witte tegeltjes om en om, met een stenen rand.
static func _bak_steen() -> Array:
	var v: Array = []
	for x in range(-11, 12):
		for z in range(-11, 12):
			var r := Vector2(x, z).length()
			if r > STRAAL: continue
			if r <= STRAAL - 2.2:
				v.append({"x": x, "y": 5, "z": z, "k": VLAK})
				continue
			var n := posmod(floori(Vector2(x, z).angle() / TAU * 30.0), 2)
			for y in 8: v.append({"x": x, "y": y, "z": z, "k": Palet.ROTS[0] if y == 7 else Palet.ROTS[1] if y < 2 or y == 6 else Palet.BLAUW[2] if n == (y / 2) % 2 else Palet.WITHOUT[0]})
	return v

static func _zuil() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 5, 0, 1.4, 8, Palet.ROTS[0])
	Vorm.cil(v, 0, 5, 0, 2.2, 1, Palet.ROTS[1])
	return v

static func _schaal() -> Array:
	var v: Array = []
	for y in 3: Vorm.cil(v, 0, 12 + y, 0, 2.1 + y * 1.25, 1, Palet.ROTS[1 if y < 2 else 0])
	return v

## Het water in de schaal: een ovaaltje dat rimpelt.
static func _schaalwater(img: Image, k: int) -> void:
	var m := _px(0.0, SCHAAL - 1.0, 0.0) - Vector2(0.0, 1.0)
	for y in range(-5, 6):
		for x in range(-10, 11):
			var d := Vector2((x + 0.5) / 10.0, (y + 0.5) / 4.8).length()
			if d < 1.0: _stip(img, m + Vector2(x, y), Palet.WATER[3] if d > 0.84 and y < 0 else Palet.WATER[0] if fposmod(d * 4.0 - k * 0.25, 1.0) < 0.22 else Palet.WATER[1])

## Het water in de bak: kringen die van het midden naar de rand lopen, en onder de straaltjes is het wit.
static func _water(x: float, y: float, k: int) -> Color:
	var s := y + 2.0 * WATER - 1.0
	var q := Vector2((s + x / 2.0) / 2.0, (s - x / 2.0) / 2.0)
	var r := q.length()
	var f := fposmod(r - k * 0.55, 2.2)
	if absf(r - 6.3) < 0.75 and Ruis.punt(floori(q.angle() * 5.0) + k * 3, 1, 4) < 0.62: return WIT
	if r > 7.4: return Palet.WATER[3] if y < 0.0 - 2.0 * WATER else Palet.WATER[2]
	return Palet.WATER[1] if f < 0.6 else Palet.WATER[2] if f < 1.7 or r > 5.6 else Palet.WATER[3]

static func _hoek(i: int) -> float: return TAU * (i + 0.5) / 12.0
static func _achter(i: int) -> bool: return cos(_hoek(i)) + sin(_hoek(i)) < 0.0

## Een straaltje van de rand van de schaal in de bak. Er lopen lichte stukjes door naar beneden.
static func _boog(img: Image, i: int, k: int) -> void:
	var c := Vector2(cos(_hoek(i)), sin(_hoek(i)))
	const N := 34
	for j in N:
		var t := float(j) / (N - 1)
		var r := lerpf(4.2, 6.5, sqrt(t))
		var q := _px(c.x * r, SCHAAL + 0.4 - (SCHAAL - WATER) * t * t, c.y * r)
		var stuk := posmod(floori(t * 11.0) - k + i * 2, 4)
		_stip(img, q, WIT if stuk == 0 else Palet.WATER[0] if stuk < 3 else Palet.WATER[1])
		if t > 0.45 and stuk < 2: _stip(img, q + Vector2(1.0, 0.0), Palet.WATER[1])
	var voet := _px(c.x * 6.5, WATER, c.y * 6.5)
	for d: Vector2 in [Vector2(-2, 0), Vector2(2, -1), Vector2(-1, 1)] if (k + i) % 2 else [Vector2(-1, -1), Vector2(3, 0), Vector2(0, 1)]: _stip(img, voet + d, WIT)

## Het straaltje in het midden. `spuit`: het schiet omhoog, met een pluim die naar alle kanten omvalt.
static func _straal(img: Image, k: int, spuit: int) -> void:
	var m := _px(0.0, SCHAAL, 0.0)
	var hoog: float = 11.0 + [0, 1, 2, 1][k] + [0, 16, 40, 30][spuit]
	for i in int(hoog):
		var helder := posmod(i + k * 2 + spuit * 3, 5)
		var half := 0 if spuit == 0 else 1 if i > hoog * 0.7 else 2       # onderaan is hij het dikst
		for x in range(-half - 1, half + 1): _stip(img, m + Vector2(x, -i), WIT if x == 0 and helder < 3 or x == -1 and spuit > 0 and helder != 1 else Palet.WATER[0] if absi(x) <= half - 1 or spuit == 0 and x == 0 else Palet.WATER[1])
	var top := m - Vector2(0.0, hoog)
	if spuit == 0:
		for i in 6: _val(img, top, TAU * (i + 0.25) / 6.0, 4.5, 5.0, i + k, false)
	else:
		for i in 13: _val(img, top + Vector2(0.0, 1.0), TAU * (i + 0.25) / 13.0, [0.0, 7.0, 12.0, 14.0][spuit], [0.0, 9.0, 22.0, 32.0][spuit], i * 2 + k + spuit, true)
		for i in 9:                                                      # en een kroontje van druppels erboven
			var a := PI + PI * (i + 0.5) / 9.0
			_stip(img, top + Vector2.from_angle(a) * (3.0 + 2.6 * Ruis.punt(i, spuit, 5)) * Vector2(1.3, 1.0), WIT if i % 2 else Palet.WATER[0])
	for d: Vector2 in [Vector2(-1, 0), Vector2(0, 0), Vector2(0, -1), Vector2(-1, -1), Vector2(1, 0), Vector2(-2, 0)]: _stip(img, top + d, WIT)

## Een straaltje dat vanaf `top` omvalt, `ver` opzij en `zak` omlaag. los: het valt in druppels uit elkaar.
static func _val(img: Image, top: Vector2, a: float, ver: float, zak: float, nr: int, los: bool) -> void:
	for j in 16:
		var t := j / 15.0
		if los and j > 6 and posmod(j + nr, 3) == 0: continue
		var q := top + Vector2(cos(a) * ver * t, sin(a) * ver * 0.42 * t - sin(t * PI) * 3.0 + zak * t * t)
		_stip(img, q, WIT if posmod(j + nr, 3) == 1 else Palet.WATER[0] if t < 0.7 else Palet.WATER[1])
		if los and posmod(j + nr, 3) == 1: _stip(img, q + Vector2(0, 1), Palet.WATER[1])
