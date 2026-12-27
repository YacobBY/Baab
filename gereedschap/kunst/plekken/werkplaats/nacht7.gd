# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de laatste nacht (verhaal 7, hoofdstukje 35) in de werkplaats bij komt. Alles staat in een eigen vel: dingen7.
##   naambord7({"licht": false})     het bord voor je eigen naam: het hangt aan twee touwtjes onder arnab. Van binnen NAAM, leeg. Het is zo breed als er plaats is: een naam is lang
##   misbaahbord7({"licht": 1})      het achtste bord (wandbord_5), dat eindelijk wakker wordt: 1 = het geeft bijna licht, 2 = het geeft licht
##   raam7({"licht": 0})             het raam zonder luiken, met de haven erachter: de lamp van de toren, veel lichtjes, en drie plankjes aan een touw. licht 0 tot 3: zoveel plankjes lichten er op
## En voor het raam van dichtbij (spel/plekken/werkplaats/havenraam.gd):
##   havenzicht7({})                 de haven bij nacht, met de toren      havenlijst7({})      het raam eromheen      plankje7({"licht": false})      een plankje, van binnen PLANKJE, leeg
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Kamer := preload("kamer.gd")
const Wand := preload("wand.gd")
const Fornuis := preload("fornuis.gd")
const Bed := preload("bed.gd")
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const NAAM := [115, 112, 177, 138]              ## het lege hout: links, boven, rechts, onder
const NAAMVOET := Vector2i(146, 176)
const PLANKJE := Vector2i(150, 42)              ## het lege hout van een plankje, van dichtbij
const ZICHT := Vector2i(230, 250)
const LEEG := Color("#2E2740")
const RUIT := [46, 50, 81, 102]                 ## het open raam van deze nacht: links, boven, rechts, onder. De luiken zijn eraf, en dan past er precies een leeuwenkop in

static func naambord7(p := {}) -> Art.Plaat:
	var l := float(NAAM[0])
	var t := float(NAAM[1])
	var r := float(NAAM[2])
	var o := float(NAAM[3])
	var v := Vel.new()
	for x: float in [l + 27, r - 8]: v.st([[x, t - 5], [x, t - 2]], 1.6, R.GOUD, 3)
	v.blok(l - 4, t - 4, r + 4, o + 4, R.HOUT, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt((x + y * 5) / 9, y, 5) < 0.2 else 0) + (1 if y > o + 1 else 0), {"rond": 2.0})
	for q: Array in [[l - 1.5, t - 1.5], [r + 1.5, t - 1.5], [l - 1.5, o + 1.5], [r + 1.5, o + 1.5]]: v.ov(q[0], q[1], 1.6, 1.6, R.GOUD, 1, {"lijn": false})
	v.omlijn(6)
	for y in range(int(t) - 1, int(o) + 1): for x in range(int(l) - 1, int(r) + 1):
		if x < l or x >= r or y < t or y >= o: v.zet(x, y, R.BORD, 6 if y < t or x >= r else 3)
		else: v.kleur(x, y, Wand.LEEG)
	var pl := v.plaat(NAAMVOET, Kamer.licht)
	return pl if not p.get("licht", false) else Fornuis.schijn(pl, Rect2(Vector2(l - 3, t - 3) - Vector2(NAAMVOET), Vector2(r - l + 6, o - t + 6)), -999, 11.0)

static func misbaahbord7(p := {}) -> Art.Plaat:
	var q: Array = Wand.BORDEN[5]
	var licht: int = p.get("licht", 0)
	var pl := Wand.bord({"nr": 5})
	return pl if licht == 0 else Fornuis.schijn(pl, Rect2(Vector2(q[0] - 4, q[1] - 4) - Vector2(Wand.voetpunt(5)), Vector2(q[2] - q[0] + 8, q[3] - q[1] + 8)), -999, 6.0 if licht == 1 else 13.0)

# ------------------------------------------------------------------ het raam in de kamer

static func raam7(p := {}) -> Art.Plaat:
	var licht: int = p.get("licht", 0)
	var v := Vel.new()
	var l: int = RUIT[0]
	var t: int = RUIT[1]
	var r: int = RUIT[2]
	var o: int = RUIT[3]
	v.blok(l - 3, t - 3, r + 3, o + 2, R.DEUR, 3, {"rond": 1.0})
	for y in range(t, o): for x in range(l, r):
		var u := Vector2i(x - l, y - t)
		var k: Color = [Color("#1B2250"), Color("#26306A"), Color("#334080"), Color("#435596")][mini(3, u.y * 4 / 30)]
		if u.y >= 30: k = Color("#27407E") if (u.x + u.y * 3) % 7 else Color("#3E5C9C")
		if u in [Vector2i(3, 3), Vector2i(30, 7), Vector2i(20, 2), Vector2i(31, 21), Vector2i(2, 15), Vector2i(4, 25)]: k = Color("#F4F1E2")
		if u.y in range(39, 50) and Ruis.punt(u.x, u.y, 11) < 0.13: k = Palet.LICHT_D      # de lantaarns van de haven
		v.kleur(x, y, k)
	# drie plankjes aan een touw, onder elkaar
	var m := (l + r) / 2
	for x: int in [-8, 8]: for y in range(t, t + 32): v.kleur(m + x, y, Color("#8A7090"))
	for i in 3:
		var top := t + 4 + i * 11
		for y in 9: for x in range(-12, 13):
			var rand := y in [0, 8] or absi(x) == 12
			var k := Color("#7A565A") if rand else LEEG
			if i < licht: k = Palet.LICHT if rand else Color("#FFD36A") if y in [3, 4, 5] and posmod(x + y, 5) < 3 and absi(x) < 9 else Color("#5A3F3C")
			v.kleur(m + x, top + y, k)
	v.blok(l - 4, o + 1, r + 4, o + 5, R.STEEN, func(_x: int, y: int) -> int: return 0 if y < o + 3 else 2, {})
	v.omlijn(6)
	var pl := v.plaat(Wand.RAAM, Kamer.licht)
	return pl if licht == 0 else Fornuis.schijn(pl, Rect2(Vector2(m - 12, t + 4) - Vector2(Wand.RAAM), Vector2(24, 11 * licht - 2)), -999, 7.0)

# ------------------------------------------------------------------ het raam van dichtbij

## De haven bij nacht: lucht en sterren, de toren op zijn rots, de zee, en onderaan de daken van de stad. De bootjes, het licht en de plankjes tekent het spel eroverheen. Voetpunt: linksboven.
const TOREN := Vector2i(34, 128)                ## het voetpunt van de toren ...
const LAMP := Vector2i(34, 46)                  ## ... en het midden van zijn lamp
const EINDER := 118
static func havenzicht7(_p := {}) -> Art.Plaat:
	const LUCHT := [Color("#141A44"), Color("#1B2250"), Color("#222B5E"), Color("#2B376E"), Color("#36467F"), Color("#445990")]
	const ZEE := [Color("#3E5C9C"), Color("#325090"), Color("#294683"), Color("#223C76")]
	var img := Image.create_empty(ZICHT.x, ZICHT.y, false, Image.FORMAT_RGBA8)
	for y in ZICHT.y: for x in ZICHT.x:
		var u := y * 6.0 / EINDER + (0.25 if (x + y) % 2 else -0.25)
		var k: Color = LUCHT[clampi(int(u), 0, 5)]
		if y >= EINDER:
			var d := (y - EINDER) / 26.0
			k = ZEE[clampi(int(d + (0.2 if (x + y) % 2 else -0.2)), 0, 3)]
			var lang := 5.0 + d * 3.0
			if Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 11) / lang), y, 9) > 0.90 and y % 3 == 0: k = k.lightened(0.16)
		img.set_pixel(x, y, k)
	for i in 64:
		var q := Vector2i(Ruis.heel(i, 1, 5) % ZICHT.x, Ruis.heel(i, 2, 5) % (EINDER - 8))
		img.set_pixelv(q, img.get_pixelv(q).lerp(Color("#FFF6D8"), [0.9, 0.55, 0.35][i % 3]))
	# de toren
	for y in range(-12, 3): for x in range(-24, 25):
		if absf(x) < 23.0 - absf(y + 1) * (1.0 if y < 0 else 0.0) - (x % 5 if x > 0 else 0): img.set_pixel(TOREN.x + x, TOREN.y + y, Color("#4C5080") if (x + y) % 9 > 1 and x < 8 else Color("#5E639A"))
	for y in 70:
		var half := lerpf(12.0, 8.0, y / 70.0)
		for x in range(-13, 14):
			var s := (x + 0.5) / half
			if absf(s) > 1.0: continue
			var rood := int((y + (1.0 - sqrt(1.0 - s * s)) * 2.5) / 14.0) in [1, 3]
			var k := (Color("#8C4A66") if rood else Color("#A3A8D0")).darkened(0.0 if s > 0.3 else 0.12 if s > -0.4 else 0.28)
			img.set_pixel(TOREN.x + x, TOREN.y - 8 - y, k)
	for q: Array in [[-60, 4], [-36, 4]]:                       # twee ramen waar nog licht is
		for y in 7: for x in range(-3, 4): img.set_pixel(TOREN.x + x, TOREN.y + int(q[0]) + y - 3, Color("#8A8FB8") if y in [0, 6] or absi(x) == 3 else Palet.LICHT if y < 4 else Palet.LICHT_D)
	for y in 3: for x in range(-12, 13): img.set_pixel(TOREN.x + x, TOREN.y - 79 - y, Color("#6E72A4"))
	for y in 13: for x in range(-7, 8): img.set_pixel(LAMP.x + x, LAMP.y + y - 6, Color("#5E5876") if absi(x) == 7 or x in [-3, 3] else Palet.LICHT if absi(x) < 3 else Palet.LICHT_D)
	for y in 7: for x in range(-10, 11): if absf(x) < [2, 4, 6, 8, 9, 10, 10][y]: img.set_pixel(LAMP.x + x, LAMP.y - 13 + y, Color("#8C4A66") if x < 3 else Color("#A95B70"))
	# de daken van de stad, onderaan
	for h: Array in [[-6, 30, 226], [28, 34, 232], [66, 28, 222], [98, 40, 234], [142, 30, 226], [176, 30, 231], [204, 34, 222]]:
		for x in range(int(h[0]), int(h[0]) + int(h[1])): for y in range(int(h[2]), ZICHT.y):
			if x < 0 or x >= ZICHT.x: continue
			var m := int(h[0]) + int(h[1]) / 2
			var dak := int(h[2]) + absi(x - m) / 3
			if y < dak: continue
			var k := Color("#5B3A5E") if y < dak + 9 else Color("#4A4F82")
			if y == dak: k = Color("#7A5072")
			if y > dak + 9 and x == int(h[0]): k = Color("#3A3E6C")
			if y in range(int(h[2]) + 15, int(h[2]) + 21) and absi(x - m) < 3: k = Palet.LICHT_D
			img.set_pixel(x, y, k)
	return Art.Plaat.new(img, 0, 0)

## Het open raam eromheen, van binnen gezien. Het gat is precies ZICHT. Voetpunt: linksboven van het gat.
static func havenlijst7(_p := {}) -> Art.Plaat:
	var v := Vel.new(ZICHT.x + 60, ZICHT.y + 50)
	const O := Vector2i(30, 16)
	var g := Rect2i(O, ZICHT)
	v.blok(g.position.x - 9, g.position.y - 9, g.end.x + 9, g.end.y + 2, R.DEUR, 3, {"rond": 3.0})
	v.blok(g.position.x - 18, g.end.y, g.end.x + 18, g.end.y + 13, R.STEEN, func(_x: int, y: int) -> int: return 0 if y < g.end.y + 5 else 2, {"rond": 2.0})
	v.omlijn(6)
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x): v.wis(x, y)
	var img := v.plaat(Vector2i(O), func(_x: int, _y: int) -> float: return 1.0)
	for y in img.img.get_height(): for x in img.img.get_width():
		var c := img.img.get_pixel(x, y)
		if c.a > 0.0: img.img.set_pixel(x, y, Color(c.r * 0.52, c.g * 0.55, c.b * 0.80, c.a))
	return img

static func plankje7(p := {}) -> Art.Plaat:
	var b := PLANKJE.x
	var h := PLANKJE.y
	var licht: bool = p.get("licht", false)
	var v := Vel.new(b + 40, h + 40)
	var g := Rect2i(20, 20, b, h)
	v.blok(g.position.x - 5, g.position.y - 5, g.end.x + 5, g.end.y + 5, R.HOUT, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt((x + y * 5) / 13, y, 9) < 0.2 else 0) + (1 if y > g.end.y + 1 else 0), {"rond": 2.0})
	for x: int in [g.position.x + 14, g.end.x - 15]: v.ov(x, g.position.y - 2.5, 1.8, 1.8, R.IJZER, 3)
	v.omlijn(6)
	var pl := v.plaat(g.get_center(), func(_x: int, _y: int) -> float: return 1.0)
	for y in pl.img.get_height(): for x in pl.img.get_width():
		var c := pl.img.get_pixel(x, y)
		var binnen := g.has_point(Vector2i(x + pl.dx, y + pl.dy) + g.get_center())
		var rand := g.grow(1).has_point(Vector2i(x + pl.dx, y + pl.dy) + g.get_center())
		if binnen: pl.img.set_pixel(x, y, LEEG)
		elif rand and licht: pl.img.set_pixel(x, y, Palet.LICHT)
		elif c.a > 0.0: pl.img.set_pixel(x, y, Color(c.r * (0.95 if licht else 0.5), c.g * (0.85 if licht else 0.52), c.b * (0.7 if licht else 0.78)))
	return pl if not licht else preload("res://plekken/kade/nacht5.gd")._gloed(pl, Rect2(-b * 0.5, -h * 0.5, b, h), 14)
