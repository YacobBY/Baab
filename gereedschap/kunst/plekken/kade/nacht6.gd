# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de nacht van verhaal 6 (hoofdstukje 5) op de kade bij komt: een lege plank aan twee kettingen, boven de ingang van de haven, de lijst van Nabil, en een mand met schelpen. Alles staat in een eigen
## vel, dingen6, en is al nachtkleurig: de verhalen ervoor merken er niets van. De muur in het water, het lichtje in de toren en de potten verf zijn die van verhaal 5 (nacht5.gd).
##   masten6({})                     twee masten met een balk ertussen: de ingang van de haven. Voetpunt: linksboven in beeld
##   plank6({"zak": 0, "licht": false})      de plank; zak: zoveel hangt hij lager, aan langere kettingen. Van binnen PLANK, leeg: het spel tekent er de letters op
##   plankglans6({"kleur": "geel"})  zijn licht op de lucht en over het water, in de kleur van het kind
##   lijst6({"licht": false})        de lijst van Nabil op een stok, met een lantaarntje en een pen aan een touwtje. Van binnen LIJST
##   mand6({})                       een mand vol schelpen; de parels geven licht
##   letterlicht6({"wie": "ajn"})    een letter van goud op de muur, als zijn bootje thuis is
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Nacht5 := preload("nacht5.gd")
const R := preload("res://plekken/strandpoort/rijen.gd")

const BALK := 30                                ## de rij van de balk
const MASTEN := [[151, 116], [264, 102]]        ## links op de muur in het water, rechts in zee
const PLANK := Rect2i(166, 44, 84, 32)
const LIJST := Rect2i(71, 203, 48, 28)
const LIJSTVOET := Vector2i(95, 250)
const MAND := Vector2i(78, 270)
const LEEG := Color("#2E2740")

static func masten6(_p := {}) -> Art.Plaat:
	var v := Vel.new(274, 200)
	for i in 2:
		var q: Array = MASTEN[i]
		v.st([[q[0], q[1]], [q[0], BALK - 8]], 5.0, R.HOUT, 3, {})
		v.ov(q[0], BALK - 10, 3.6, 3.4, R.OKER, 2, {})
		v.st([[q[0], BALK + 14], [q[0] + (13 if i == 0 else -13), BALK + 1]], 2.6, R.HOUT, 4, {})
	v.blok(MASTEN[0][0] - 6, BALK - 3, MASTEN[1][0] + 5, BALK + 3, R.HOUT, func(x: int, y: int) -> int: return 2 + (1 if Ruis.punt((x + y * 5) / 9, y, 5) < 0.2 else 0) + (1 if y > BALK else 0), {})
	v.omlijn(6)
	var pl := Nacht5._vel(v, Vector2i.ZERO, [], 40.0, 0.0)
	for d: int in range(-7, 8): if posmod(d, 5) < 3:              # waar de rechter mast in het water staat
		pl.img.set_pixel(clampi(MASTEN[1][0] + d - pl.dx, 0, pl.img.get_width() - 1), clampi(MASTEN[1][1] + 1 - pl.dy, 0, pl.img.get_height() - 1), Color("#A9C4E6"))
	return pl

static func plank6(p := {}) -> Art.Plaat:
	var zak: int = p.get("zak", 0)
	var licht: bool = p.get("licht", false)
	var g := Rect2i(PLANK.position + Vector2i(0, zak), PLANK.size)
	var voet := Vector2i(PLANK.get_center().x, PLANK.end.y)
	var v := Vel.new(274, 200)
	for k: int in [g.position.x + 9, g.end.x - 9]:               # de kettingen: schakel voor schakel
		for y in range(BALK + 3, g.position.y - 2):
			var s := posmod(y - BALK, 5)
			for x: int in ([-1, 1] if s in [1, 2, 3] else [0]): v.zet(k + x, y, R.IJZER, 2 if x > 0 else 4)
	v.blok(g.position.x - 5, g.position.y - 5, g.end.x + 5, g.end.y + 5, R.HOUT, func(x: int, y: int) -> int:
		return 2 + (1 if Ruis.punt((x + y * 5) / 11, y, 9) < 0.2 else 0) + (1 if y > g.end.y + 1 else 0))
	v.omlijn(6)
	var pl := Nacht5._vel(v, voet, [], 40.0, 0.0)
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x): pl.img.set_pixel(x - voet.x - pl.dx, y - voet.y - pl.dy, LEEG)
	if not licht: return pl
	for x in range(g.position.x - 1, g.end.x + 1): for y in range(g.position.y - 1, g.end.y + 1):
		if not g.has_point(Vector2i(x, y)): pl.img.set_pixel(x - voet.x - pl.dx, y - voet.y - pl.dy, Palet.LICHT if y < g.position.y or x >= g.end.x else Palet.LICHT_D)
	return Nacht5._gloed(pl, Rect2(Vector2(g.position - voet), g.size), 10)

static func plankglans6(p := {}) -> Art.Plaat:
	var k: Color = Nacht5.KLEUR[p.get("kleur", "geel")]
	const B := Vector2i(170, 210)
	var m := Vector2(85, 60)                                      # het midden van de plank
	var img := Image.create_empty(B.x, B.y, false, Image.FORMAT_RGBA8)
	for y in B.y: for x in B.x:
		var q := Vector2(x + 0.5, y + 0.5) - m
		var d := Vector2(maxf(0.0, absf(q.x) - 44.0), maxf(0.0, absf(q.y) - 18.0)).length()
		var a := 0.42 * maxf(0.0, 1.0 - d / 34.0)
		var py := y + PLANK.get_center().y - 60
		if py > 78:                                              # op het water: een brede baan van streepjes
			var u := (py - 78) / 110.0
			if Ruis.punt(floori((x + Ruis.heel(py, 1, 3) % 9) / (4.0 + 8.0 * u)), py, 12) < 0.62: a = maxf(a, 0.5 * (1.0 - u) * clampf((40.0 + 26.0 * u - absf(q.x)) / 16.0, 0.0, 1.0))
		a = floorf(a * 10.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 10.0
		if a > 0.0: img.set_pixel(x, y, Color(k, a))
	return Art.Plaat.new(img, -85, -60)

static func lijst6(p := {}) -> Art.Plaat:
	var g := LIJST
	var v := Vel.new(270, 280)
	v.st([[LIJSTVOET.x, LIJSTVOET.y], [LIJSTVOET.x, g.position.y - 8]], 3.4, R.HOUT, 3)
	v.vh([[LIJSTVOET.x - 9, LIJSTVOET.y + 2], [LIJSTVOET.x, LIJSTVOET.y - 6], [LIJSTVOET.x + 9, LIJSTVOET.y + 2]], R.HOUT, 4)
	v.blok(g.position.x - 4, g.position.y - 4, g.end.x + 4, g.end.y + 4, R.HOUT, 2, {"rond": 2.0})
	v.blok(LIJSTVOET.x - 8, g.position.y - 8, LIJSTVOET.x + 8, g.position.y - 2, R.IJZER, 2, {"rond": 1.0})      # de klem
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x): v.kleur(x, y, LEEG)
	# de pen, aan een touwtje
	v.slinger([[g.position.x - 3, g.position.y + 2], [g.position.x - 9, g.position.y + 14], [g.position.x - 6, g.position.y + 24]], 1.0, R.RIET, 3, {"lijn": false, "kant": false})
	v.st([[g.position.x - 6, g.position.y + 22], [g.position.x - 3, g.position.y + 40]], 3.0, R.KORAAL, 2, {})
	v.st([[g.position.x - 3, g.position.y + 40], [g.position.x - 2.4, g.position.y + 43]], 1.8, R.HOUT, 6, {"lijn": false})
	# het lantaarntje, aan een haakje
	var l := Vector2(g.end.x + 9, g.position.y + 4)
	v.st([[g.end.x + 2, l.y - 7], [l.x, l.y - 7], [l.x, l.y - 3]], 1.4, R.IJZER, 3, {"lijn": false})
	v.blok(l.x - 6, l.y - 3, l.x + 6, l.y, R.IJZER, 3, {})
	v.blok(l.x - 5, l.y, l.x + 5, l.y + 11, R.OKER, 4, {})
	v.blok(l.x - 6, l.y + 11, l.x + 6, l.y + 14, R.IJZER, 4, {})
	v.omlijn(6)
	var pl := Nacht5._vel(v, LIJSTVOET, [l + Vector2(0, 5) - Vector2(LIJSTVOET)], 62.0, 1.0)
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x): pl.img.set_pixel(x - LIJSTVOET.x - pl.dx, y - LIJSTVOET.y - pl.dy, LEEG)
	for y in range(1, 10): for x in range(-4, 4): pl.img.set_pixel(int(l.x) + x - LIJSTVOET.x - pl.dx, int(l.y) + y - LIJSTVOET.y - pl.dy, Palet.LICHT if x in range(-2, 3) and y in range(3, 9) else Palet.LICHT_D)
	pl = Nacht5._gloed(pl, Rect2(l + Vector2(-5, 0) - Vector2(LIJSTVOET), Vector2(10, 11)), 12)
	if not p.get("licht", false): return pl
	for x in range(g.position.x - 1, g.end.x + 1): for y in range(g.position.y - 1, g.end.y + 1):
		if not g.has_point(Vector2i(x, y)): pl.img.set_pixel(x - LIJSTVOET.x - pl.dx, y - LIJSTVOET.y - pl.dy, Palet.LICHT if y < g.position.y or x >= g.end.x else Palet.LICHT_D)
	return Nacht5._gloed(pl, Rect2(Vector2(g.position - LIJSTVOET), g.size), 9)

static func mand6(p := {}) -> Art.Plaat:
	const ROZE: Array = [Color("#FFFBF6"), Color("#FFEDEA"), Color("#FBD8DA"), Color("#EDBDC6"), Color("#D59FB1"), Color("#B4819A"), Color("#906681"), Color("#6F4F69"), Color("#533C52"), Color("#3D2D3E")]
	var v := Vel.new(80, 60)
	var m := Vector2(40, 50)
	var wip: float = p.get("wip", 0)
	for q: Array in [[-10, -22, 0], [9, -23, 1], [0, -26, 0], [-4, -19, 1], [12, -18, 0]]:
		var s := m + Vector2(q[0], q[1] - (2.0 * wip if q[2] else 0.0))
		v._vorm(Rect2(s.x - 8, s.y - 8, 16, 12), func(u: Vector2) -> bool: return u.y < s.y + 3.0 and ((u - s - Vector2(0, 2)) / Vector2(7.6, 9.0)).length() <= 1.0, ROZE if q[2] else R.WIT, func(x: int, _y: int) -> int: return 1 + (2 if posmod(x - int(s.x), 4) == 0 else 0), {})
	v.vh([[m.x - 18, m.y - 17], [m.x + 18, m.y - 17], [m.x + 14, m.y], [m.x - 14, m.y]], R.RIET, func(x: int, y: int) -> int: return (2 if posmod(floori(x / 4.0) + floori(y / 3.0), 2) else 3) + (1 if x < m.x - 9 else 0))
	v.blok(m.x - 20, m.y - 19, m.x + 20, m.y - 15, R.RIET, 1, {"rond": 1.0})
	v.omlijn(6)
	var pl := Nacht5._vel(v, Vector2i(m), [Vector2(6, -24)], 34.0, 0.9)
	for q: Array in [[4, -21], [-13, -18]]:                       # twee parels, die zacht blauw licht geven
		for y in range(-3, 4): for x in range(-3, 4): if Vector2(x + 0.5, y + 0.5).length() < 3.3: pl.img.set_pixel(q[0] + x - pl.dx, q[1] + y - pl.dy, Color("#EAF6FF") if x > 0 and y < 0 else Color("#9CCBFF"))
	return Nacht5._gloed(pl, Rect2(-14, -23, 20, 6), 9, Color("#9CCBFF"))

# ------------------------------------------------------------------ de letters op de muur

const MINI := {
	"haa_dik": ["gg....", ".ggggg", "..gg..", ".g....", "g.....", ".gggg."],
	"qaaf": ["....L.L", ".......", ".....gg", "....g.g", "g....gg", "g.....g", ".ggggg."],
	"ajn": [".ggg.", "g....", ".ggg.", "g....", "g....", ".gggg"],
	"ghajn": ["..L..", ".....", ".ggg.", "g....", ".ggg.", "g....", "g....", ".gggg"],
}
static func letterlicht6(p := {}) -> Art.Plaat:
	var rijen: Array = MINI[p.get("wie", "ajn")]
	var k: int = p.get("beeld", 0)
	const M := Vector2i(10, 10)
	var img := Image.create_empty(21, 21, false, Image.FORMAT_RGBA8)
	for y in 21: for x in 21:
		var a := snappedf(0.62 * pow(maxf(0.0, 1.0 - Vector2(x - M.x, (y - M.y) * 1.12).length() / [8.8, 9.8, 8.0][k]), 1.15) + (0.03 if (x + y) & 1 else -0.03), 0.1)
		if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	var hoek := M - Vector2i(rijen[0].length() / 2, rijen.size() / 2)
	for j in rijen.size(): for i in rijen[j].length():
		if rijen[j][i] != ".": img.set_pixelv(hoek + Vector2i(i, j), Palet.LICHT if rijen[j][i] == "L" else Color("#FFE27A") if j < 3 or k == 1 else Color("#FFCB52"))
	return Art.Plaat.new(img, -M.x, -M.y)
