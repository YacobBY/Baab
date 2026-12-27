# SPDX-License-Identifier: GPL-3.0-or-later
class_name DruppelBeeld
extends RefCounted
## Hoe het vangen van druppels eruitziet (ui/druppelvang.gd): de druppel, het glas, de trommel, de plank, de slak en de muur. Kunstpixels; elk plaatje wordt een keer gemaakt.

const WATER := {"rand": Color("1c3a78"), "diep": Color("3f78c4"), "vol": Color("6fb0ea"), "licht": Color("b4dcfa"), "glans": Color("f4fcff")}
## De trommel van dichtbij, in de kleuren van het dier `trommel` op de plek: rood, met een gouden rand en wit touw.
const KETEL := {"rand": Color("4a2420"), "diep": Color("a33a35"), "vol": Color("c9503f"), "licht": Color("e2735f"), "vel": Color("fffaf0"), "vel_diep": Color("f3e6cc"), "touw": Color("fff0d9"), "goud": Color("f1c24b"), "goud_diep": Color("c9912f")}
const HOUT := {"rand": Color("3e2718"), "diep": Color("8a5a34"), "vol": Color("b98149"), "licht": Color("e3b170")}
## Waar het speelt: in het trapgat, of op het dienblad in de kamer van de wachter.
const WAND := {"trap": {"vol": Color("3a3d63"), "licht": Color("474b75"), "voeg": Color("2c2e50"), "donker": Color("14142c"), "richel": Color("5a5e8a"), "richel_licht": Color("7a7faa")},
	"kamer": {"vol": Color("7a5a5c"), "licht": Color("8b6968"), "voeg": Color("66494f"), "donker": Color("33222f"), "richel": Color("a87f62"), "richel_licht": Color("cda27a")}}

static var _kas := {}
static func _een_keer(sleutel: String, maak: Callable) -> ImageTexture:
	if not _kas.has(sleutel): _kas[sleutel] = ImageTexture.create_from_image(maak.call())
	return _kas[sleutel]
static func _leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

## Een druppel, 62 breed en 76 hoog, met zijn punt boven. Het midden van zijn buik is (31, 45).
static func druppel() -> ImageTexture:
	return _een_keer("druppel", func() -> Image:
		var b := _leeg(62, 76)
		for y in 76: for x in 62:
			var half := 30.0 * sqrt(maxf(0.0, 1.0 - pow((y - 45) / 30.0, 2.0))) if y >= 34 else 27.9 * pow(y / 34.0, 1.35)
			var d := absf(x - 30.5)
			if d > half: continue
			var kant := d > half - 2.2 or y > 72
			var l := Vector2(x - 17, y - 36).length()
			b.set_pixel(x, y, WATER["rand"] if kant else WATER["glans"] if l < 4.0 else WATER["licht"] if l < 8.0 or y < 24 else WATER["diep"] if Vector2(x - 27, y - 41).length() > 26.0 else WATER["vol"])
		return b)

## Een theeglas, 46 bij 52. De voorkant ligt over het water heen.
static func glas(voor: bool) -> ImageTexture:
	return _een_keer("glas %s" % voor, func() -> Image:
		var b := _leeg(46, 52)
		for y in 52: for x in 46:
			var t := y / 51.0
			var half := 22.0 - 6.0 * sin(clampf((t - 0.1) / 0.62, 0.0, 1.0) * PI) - (3.0 if y > 48 else 0.0)
			var d := absf(x - 22.5)
			if d > half: continue
			var kant := d > half - 2.0 or y > 48
			if voor:
				if y < 3 or kant: b.set_pixel(x, y, Color(0.95, 1.0, 1.0, 0.96) if x < 23 or y < 3 else Color(0.62, 0.78, 0.86, 0.96))
				elif x > 22.5 - half + 4.0 and x < 22.5 - half + 7.0 and y > 9 and y < 40: b.set_pixel(x, y, Color(1, 1, 1, 0.8))
				elif y in [13, 14]: b.set_pixel(x, y, Color(1.0, 0.81, 0.36, 0.95))      # een gouden randje
			else: b.set_pixel(x, y, Color(0.55, 0.78, 0.88, 0.72) if y > 30 else Color(0.82, 0.95, 1.0, 0.34))
		return b)

## De trommel, 68 bij 54: een ovale ketel met een vel, en touw eromheen. De stok staat ernaast, recht overeind.
static func trommel() -> ImageTexture:
	return _een_keer("trommel", func() -> Image:
		var b := _leeg(68, 54)
		for y in 54: for x in 68:
			var d := absf(x - 33.5)
			var ovaal := 32.5 * sqrt(maxf(0.0, 1.0 - pow((y - 10) / 10.5, 2.0)))
			if y <= 20 and d <= ovaal:
				b.set_pixel(x, y, KETEL["rand"] if d > ovaal - 2.0 or y < 2 else KETEL["goud"] if d > ovaal - 4.0 or y < 3 or y > 18 else KETEL["vel_diep"] if Vector2((x - 34) * 0.42, y - 10).length() > 7.0 else KETEL["vel"])
				continue
			if y < 10: continue
			var half := 32.5 - 3.0 * sin((y - 10) / 43.0 * PI)
			if y > 44: half -= pow((y - 44) / 9.0, 2.0) * 9.0
			if d > half: continue
			var kant := d > half - 2.0 or y > 51
			var zak := y + 9.0 * sqrt(maxf(0.0, 1.0 - pow(d / 33.0, 2.0))) * -1.0      # de banden lopen rond de ketel mee
			var zig := absf(fposmod((x - 33.5) / 8.0 + 0.5, 2.0) - 1.0)      # een zigzag van touw
			var touw := absf(zak - lerpf(17.0, 33.0, zig)) < 1.7
			var band := zak < 14.0 or zak > 36.0
			var f := (x - 33.5 + half) / (half * 2.0)
			b.set_pixel(x, y, KETEL["rand"] if kant else (KETEL["goud"] if f < 0.7 else KETEL["goud_diep"]) if band else KETEL["touw"] if touw else KETEL["licht"] if f < 0.24 else KETEL["diep"] if f > 0.72 else KETEL["vol"])
		return b)

static func stok() -> ImageTexture:
	return _een_keer("stok", func() -> Image:
		var b := _leeg(9, 50)
		for y in range(7, 50): for x in range(3, 6): b.set_pixel(x, y, HOUT["licht"] if x == 3 else HOUT["vol"] if x == 4 else HOUT["diep"])
		for y in 9: for x in 9: if Vector2(x - 4, y - 4).length() < 4.6: b.set_pixel(x, y, KETEL["rand"] if Vector2(x - 4, y - 4).length() > 3.6 else KETEL["vel"] if y < 7 else KETEL["vol"])
		return b)

## De plank, `breed` breed: hout, met een touwtje voor aan de kant van de trommel. De wieltjes tekent het vlak, want die draaien.
static func plank(breed: int) -> ImageTexture:
	return _een_keer("plank %d" % breed, func() -> Image:
		var b := _leeg(breed, 11)
		b.fill_rect(Rect2i(1, 0, breed - 2, 11), HOUT["rand"])
		b.fill_rect(Rect2i(0, 1, breed, 9), HOUT["rand"])
		b.fill_rect(Rect2i(2, 2, breed - 4, 7), HOUT["vol"])
		b.fill_rect(Rect2i(2, 2, breed - 4, 2), HOUT["licht"])
		b.fill_rect(Rect2i(2, 7, breed - 4, 2), HOUT["diep"])
		for x in range(9, breed - 12, 23): b.fill_rect(Rect2i(x, 5, 9, 1), HOUT["diep"])
		return b)

static func wiel(nr: int) -> ImageTexture:
	return _een_keer("wiel %d" % nr, func() -> Image:
		var b := _leeg(17, 17)
		for y in 17: for x in 17:
			var p := Vector2(x - 8, y - 8)
			if p.length() > 8.3: continue
			var spaak := absf(sin(p.angle() * 2.0 + nr * PI / 8.0)) < 0.34
			b.set_pixel(x, y, HOUT["rand"] if p.length() > 6.8 else KETEL["touw"] if p.length() < 2.2 else HOUT["licht"] if spaak or p.length() > 5.6 else HOUT["diep"])
		return b)

## Sabir op de richel: zijn huisje, zijn lijf en twee voelsprieten. `wieg` -1, 0, 1. Tot de echte er is (v7-dieren tekent hem); 34 bij 30, zijn voet zit onderaan.
static func slak(wieg: int) -> ImageTexture:
	return _een_keer("slak %d" % wieg, func() -> Image:
		var b := _leeg(36, 32)
		var om := func(m: Vector2, r: float, binnen: Color, rand: Color) -> void:
			for y in 32: for x in 36:
				var d := Vector2(x, y).distance_to(m)
				if d <= r: b.set_pixel(x, y, rand if d > r - 1.3 else binnen)
		for x in range(3, 33): for y in range(25, 31): if y > 25 or x > 5 and x < 30: b.set_pixel(x, y, Color("6d5266") if y == 30 or x == 3 or x == 32 else Color("d8b9c0") if y < 28 else Color("bd98a6"))
		om.call(Vector2(28, 20), 5.4, Color("d8b9c0"), Color("6d5266"))
		om.call(Vector2(14, 16), 11.6, Color("e59b5e"), Color("6b3a24"))
		for k in 60:                                         # de krul in zijn huisje
			var a := k * 0.16
			b.set_pixelv(Vector2i((Vector2(14, 16) + Vector2.from_angle(a) * (1.0 + k * 0.14)).round()), Color("a85f34"))
		for k: int in [0, 1]:
			var top := Vector2(26 + k * 6 + wieg * 2, 8 - k)
			for t in 9: b.set_pixelv(Vector2i(Vector2(26 + k * 4, 16).lerp(top, t / 8.0).round()), Color("6d5266"))
			b.fill_rect(Rect2i(Vector2i(top) - Vector2i(1, 1), Vector2i(3, 3)), Color("6d5266"))
		for p: Vector2i in [Vector2i(27, 19), Vector2i(31, 19)]: b.fill_rect(Rect2i(p, Vector2i(1, 2)), Color("2c1c2c"))
		return b)

## De ronde muur, met boven het donker van de toren.
static func wand(waar: String, m: Vector2i) -> ImageTexture:
	return _een_keer("wand %s %s" % [waar, m], func() -> Image:
		var k: Dictionary = WAND[waar]
		var b := _leeg(m.x, m.y)
		b.fill(k["vol"])
		var lot := RandomNumberGenerator.new()
		lot.seed = 9
		var rij := 0
		for y in range(0, m.y, 19):                          # stenen; bij de randen smaller, want de muur loopt rond
			var x := -float(lot.randi_range(0, 20))
			while x < m.x:
				var rond := 1.0 - 0.45 * absf(x / m.x - 0.5) * 2.0
				var br := maxf(9.0, lot.randf_range(26, 40) * rond)
				if lot.randf() < 0.3: b.fill_rect(Rect2i(int(x) + 1, y + 1, int(br) - 1, 17), k["licht"])
				b.fill_rect(Rect2i(int(x), y, 1, 19), k["voeg"])
				if lot.randf() < 0.35: b.fill_rect(Rect2i(int(x) + 4, y + 5, 5, 1), k["voeg"])
				x += br
			b.fill_rect(Rect2i(0, y, m.x, 1), k["voeg"])
			rij += 1
		var hoog := mini(m.y, 96)
		for y in hoog: for stap in 1:                        # naar boven toe steeds donkerder, in trapjes
			var a := floorf((1.0 - y / float(hoog)) * 7.0) / 7.0
			var streep := Image.create_empty(m.x, 1, false, Image.FORMAT_RGBA8)
			streep.fill(Color(k["donker"], clampf(a * 1.15, 0.0, 1.0)))
			b.blend_rect(streep, Rect2i(0, 0, m.x, 1), Vector2i(0, y))
		return b)
