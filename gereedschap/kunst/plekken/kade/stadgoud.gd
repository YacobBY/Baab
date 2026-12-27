# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De stad van boven de kade gezien, in de nacht dat ze haar naam terugkrijgt (verhaal 5, hoofdstukje 5): daken achter daken, de vuurtoren links, en helemaal achteraan de berg met de bel. Twee platen van
## 270 bij 360 die precies op elkaar passen: alles donker, en alles aan. Het spel (spel/plekken/kade/stadgoud.gd) laat het goud van het bord bij de poort over de daken lopen, tot boven op de berg.
##   plaat({"goud": false})        elk huis heeft een bord. Er staat geen letter op: die zou je hier niet kunnen lezen
##   borden() -> Array             het midden van elk bord, van vooraan naar de berg: daar klinkt een toon als het licht er is
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const POORTBORD := Rect2i(20, 306, 74, 34)     ## het grote bord van de stad, links vooraan
const TOP := Vector2i(204, 74)                 ## de top van de berg
## De rijen huizen, van achter naar voren: [voet, breed, hoog, hoeveel ze schuiven]
const RIJEN := [[168, 17, 15, 3], [190, 21, 19, 11], [218, 27, 25, 5], [254, 34, 32, 19], [298, 42, 40, 8]]
const MUUR := [Color("#4C4A86"), Color("#544E88"), Color("#46477F"), Color("#5A5190")]
const DAK := [Color("#5E3F6E"), Color("#3A3C74"), Color("#6A4468"), Color("#40437C")]

static var _borden: Array = []

static func borden() -> Array:
	if _borden.is_empty(): plaat({"goud": true})
	return _borden

static func plaat(p := {}) -> Art.Plaat:
	var goud: bool = p.get("goud", false)
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	_borden = []
	# de lucht, en sterren
	var hemel := [Color("#161C48"), Color("#1B2250"), Color("#222B5E"), Color("#2B376E"), Color("#36467F"), Color("#445990")]
	for y in 360: for x in 270:
		var t := y / 160.0 * 6.0
		var i := mini(int(t), 5)
		if t - i > 0.8 and (x + y) % 2 == 0: i = mini(i + 1, 5)
		img.set_pixel(x, y, hemel[i])
	for i in 60:
		var q := Vector2i(Ruis.heel(i, 1, 21) % 270, Ruis.heel(i, 2, 21) % 120)
		img.set_pixelv(q, Color("#E8E4E0") if i % 3 == 0 else Color("#8C93B8"))
	_zee(img)
	_berg(img, goud)
	_toren(img)
	for r: int in RIJEN.size(): _rij(img, r, goud)
	_vooraan(img, goud)
	return Art.Plaat.new(img, 0, 0)

static func _vlak(img: Image, x0: int, y0: int, b: int, h: int, k: Color) -> void: img.fill_rect(Rect2i(x0, y0, b, h).intersection(Rect2i(0, 0, 270, 360)), k)

static func _zee(img: Image) -> void:
	_vlak(img, 0, 140, 90, 60, Color("#2A4684"))
	for i in 40: _vlak(img, Ruis.heel(i, 5, 3) % 84, 142 + Ruis.heel(i, 6, 3) % 40, 3 + i % 4, 1, Color("#3E5E9E"))

static func _berg(img: Image, goud: bool) -> void:
	for x in range(84, 270):
		var af := absf(x - TOP.x)
		var top := TOP.y + pow(af, 0.92) * 0.82 + 5.0 * Ruis.vlek(x, 0.0, 9.0, 4)
		if af < 9: top = TOP.y
		for y in range(int(top), 180):
			var licht := x > TOP.x - 6 + (y - TOP.y) * 0.3 + 6.0 * Ruis.vlek(x, y, 11.0, 7)
			var k := Color("#4A5590") if licht else Color("#3A427C")
			if goud and y < top + 2: k = Palet.LICHT_D
			elif goud and y < top + 5 and (x + y) % 2 == 0: k = Color("#B08A78")
			img.set_pixel(x, y, k)
	# het pad naar boven
	for i in 90:
		var y := 166 - i
		var x := TOP.x - 10 + int(sin(i * 0.13) * (26.0 - i * 0.22))
		_vlak(img, x, y, 3, 1, Palet.LICHT_D if goud and i % 7 < 3 else Color("#5E6AA4"))
	# de bel aan zijn balk
	var hout := Color("#8A6A7C") if goud else Color("#51406A")
	_vlak(img, TOP.x - 12, TOP.y - 24, 2, 24, hout)
	_vlak(img, TOP.x + 10, TOP.y - 24, 2, 24, hout)
	_vlak(img, TOP.x - 15, TOP.y - 26, 30, 3, hout)
	for y in 13: for x in range(-8, 9):
		if absf(x) <= 2.4 + y * 0.42 + (1.5 if y > 10 else 0.0): img.set_pixel(TOP.x + x, TOP.y - 22 + y, (Palet.LICHT if x > 0 else Palet.LICHT_D) if goud else Color("#8A7FA0") if x > 1 else Color("#6A628C"))
	_vlak(img, TOP.x - 1, TOP.y - 9, 3, 3, hout)
	_bord(img, TOP.x + 16, TOP.y - 2, 14, 7, goud)

static func _toren(img: Image) -> void:
	for y in range(74, 168):
		var h := 7.0 + (y - 74) * 0.06
		for x in range(-14, 15): if absf(x) <= h: img.set_pixel(42 + x, y, (Color("#8E93C4") if x > 2 else Color("#7378AE")) if int((y - 74) / 19.0) % 2 == 0 else (Color("#7E4A74") if x > 2 else Color("#683E68")))
	_vlak(img, 32, 71, 21, 3, Color("#8E93C4"))
	_vlak(img, 36, 60, 13, 11, Color("#3E4684"))                 # het lampenhuis: donker, want de lamp is uit
	for x: int in [36, 40, 44, 48]: _vlak(img, x, 60, 1, 11, Color("#8E93C4"))
	for x in range(29, 57, 4): _vlak(img, x, 67, 1, 4, Color("#6A6E9E"))
	_vlak(img, 29, 67, 27, 1, Color("#6A6E9E"))
	for y in 6: _vlak(img, 42 - y - 1, 54 + y, y * 2 + 3, 1, Color("#7E4A74"))
	_vlak(img, 41, 138, 4, 5, Palet.LICHT)                       # zijn lichtje

static func _bord(img: Image, x: int, y: int, b: int, h: int, goud: bool) -> void:
	_borden.append([x + b / 2, y + h / 2])
	if goud:
		for yy in range(y - 4, y + h + 4): for xx in range(x - 4, x + b + 4):
			if Rect2i(0, 0, 270, 360).has_point(Vector2i(xx, yy)) and (xx + yy) % 2 == 0: img.set_pixel(xx, yy, img.get_pixel(xx, yy).lerp(Palet.LICHT_D, 0.4))
	_vlak(img, x, y, b, h, Palet.LICHT_D if goud else Color("#3A2E50"))
	_vlak(img, x + 1, y + 1, b - 2, h - 2, Color("#4A3448") if goud else Color("#2A2342"))
	for i in range(2, b - 3, 3):                                 # hoeveel letters erop staan zie je, niet welke
		_vlak(img, x + i, y + h / 2 - (1 if i % 2 == 0 else 0), 2, 1 + (h - 4) / 3, Palet.LICHT if goud else Color("#5B557C"))

static func _rij(img: Image, r: int, goud: bool) -> void:
	var voet: int = RIJEN[r][0]
	var breed: int = RIJEN[r][1]
	var hoog: int = RIJEN[r][2]
	var x: int = (74 if r < 2 else 40 if r == 2 else 0) - int(RIJEN[r][3])
	var i := 0
	while x < 270:
		var b := breed + Ruis.heel(i, r, 3) % (breed / 3)
		var h := hoog + Ruis.heel(i, r, 5) % (hoog / 2)
		var top := voet - h - (0 if r > 1 else int(maxf(0.0, 12.0 - absf(x - 190) * 0.12)))
		var muur: Color = MUUR[Ruis.heel(i, r, 7) % 4]
		var dak: Color = DAK[Ruis.heel(i, r, 9) % 4]
		var soort := Ruis.heel(i, r, 11) % 3
		_vlak(img, x, top, b, 360 - top, muur)
		_vlak(img, x + b - 3, top, 3, 360 - top, muur.lightened(0.10))
		_vlak(img, x, top, 1, 360 - top, muur.darkened(0.35))
		var rand := Palet.LICHT_D if goud else dak.lightened(0.18)
		if soort == 0:                                           # een schuin pannendak
			for y in b / 4:
				var inn := (b / 4 - y) * 2 - 2
				_vlak(img, x + inn - 1, top - b / 4 + y, b - inn * 2 + 2, 1, rand if y == 0 else dak if y % 3 else dak.darkened(0.15))
				if goud: for q: int in [x + inn - 1, x + b - inn]: if q >= 0 and q < 270: img.set_pixel(q, top - b / 4 + y, Palet.LICHT_D)
			_vlak(img, x - 1, top, b + 2, 1, rand)
		elif soort == 1:                                         # een koepeltje
			for y in b / 3:
				var half := int(sqrt(maxf(0.0, 1.0 - pow(1.0 - (y + 1.0) / (b / 3.0), 2.0))) * b * 0.36)
				_vlak(img, x + b / 2 - half, top - b / 3 + y, half * 2, 1, rand if y < 1 else dak)
				if goud: for q: int in [x + b / 2 - half, x + b / 2 + half - 1]: if q >= 0 and q < 270: img.set_pixel(q, top - b / 3 + y, Palet.LICHT_D)
			_vlak(img, x, top, b, 2, rand)
		else:                                                    # plat, met een muurtje
			_vlak(img, x - 1, top - 3, b + 2, 3, muur.darkened(0.12))
			_vlak(img, x - 1, top - 4, b + 2, 1, rand)
		var m := maxi(2, breed / 9)                              # ramen: in het donker brandt er een enkele, in het goud overal
		for w in 2:
			var wx: int = x + 3 + w * (b - 6 - m)
			var aan := goud or Ruis.heel(i, r * 3 + w, 13) % 6 == 0
			_vlak(img, wx, top + 3 + breed / 9, m, m + 1, (Palet.LICHT if goud else Color("#C79A6C")) if aan else Color("#2C2E62"))
		var bb := maxi(9, breed * 5 / 10)
		_bord(img, x + (b - bb) / 2, top + 5 + breed / 9 + m * 2, bb, maxi(5, breed / 4), goud)
		x += b
		i += 1

## Vooraan het dak van de poort, en het bord met de naam van de stad. De letters tekent het spel.
static func _vooraan(img: Image, goud: bool) -> void:
	_vlak(img, 0, 292, 270, 68, Color("#565C9A"))
	for y in range(292, 360, 12): for x in range(-20, 270, 26): _vlak(img, x + (13 if (y / 12) % 2 else 0), y, 1, 12, Color("#474D88"))
	for y in range(303, 360, 12): _vlak(img, 0, y, 270, 1, Color("#474D88"))
	_vlak(img, 0, 288, 270, 5, Color("#7E82BC"))
	_vlak(img, 0, 287, 270, 1, Palet.LICHT_D if goud else Color("#9CA0D2"))
	var b := POORTBORD
	for d in range(12, 0, -1):                                   # het geeft altijd al licht: hier begint het
		for y in range(b.position.y - d, b.end.y + d): for x in range(b.position.x - d, b.end.x + d):
			if (x + y) % 2 == 0 and not b.grow(d - 1).has_point(Vector2i(x, y)): img.set_pixel(x, y, img.get_pixel(x, y).lerp(Palet.LICHT_D, 0.55 * (1.0 - d / 13.0)))
	_vlak(img, b.position.x - 5, b.position.y - 5, b.size.x + 10, b.size.y + 10, Color("#A9764E"))
	_vlak(img, b.position.x - 4, b.position.y - 4, b.size.x + 8, 1, Color("#D09A62"))
	_vlak(img, b.position.x - 1, b.position.y - 1, b.size.x + 2, b.size.y + 2, Palet.LICHT_D)
	_vlak(img, b.position.x, b.position.y, b.size.x, b.size.y, Color("#33274A"))
