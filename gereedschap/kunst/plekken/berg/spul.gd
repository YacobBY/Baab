# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er boven op de berg los staat: de balk, de bel, het touw, het bord, het hoopje van de mol, en in de stad beneden de rook, de mensen en het spoor.
## Alles staat op het doek waar het op de plek ook staat (maten.gd).
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Groot := preload("res://plekken/brug/groot.gd")
const Brug := preload("res://plekken/brug/spul.gd")
const Stad := preload("res://plekken/berg/stad.gd")
const M := preload("res://plekken/berg/maten.gd")
const R := preload("res://plekken/berg/rijen.gd")

static func licht(_x: int, _y: int) -> float: return 0.8

## Een dikke balk over de hele breedte, op twee palen, met een katrol waar het touw overheen loopt.
static func balk(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 290)
	for x: int in M.PALEN:
		v.blok(x - 5, M.BALK + 5, x + 5, M.PAALVOET, R.HOUT, func(xx: int, y: int) -> int: return Brug._nerf(y, xx, 3, 7))
		for q: Array in [[-6, 0, 5, 4], [5, 1, 6, 4], [0, 3, 5, 3]]: v.ov(x + q[0], M.PAALVOET + q[1], q[2], q[3], R.ROTS, 2, {"bol": true})
	v.blok(-3, M.BALK, 273, M.BALK + 10, R.HOUT, func(x: int, y: int) -> int: return Brug._nerf(x, y, 2, 3), {"rond": 1.0})
	for x: int in M.PALEN: v.blok(x - 7, M.BALK - 1, x + 7, M.BALK + 11, R.KETTING, 4, {"rond": 1.0})
	for x: int in [M.HOUT.position.x + 6, M.HOUT.end.x - 6]: v.st([[x, M.BALK + 10], [x, M.HOUT.position.y - 3]], 2.0, R.KETTING, 3)
	v.blok(M.HAAK.x - 8, M.BALK + 7, M.HAAK.x + 8, M.BALK + 13, R.KETTING, 3, {"rond": 2.0})
	v.blok(M.TOUW.x - 5, M.BALK - 3, M.TOUW.x + 5, M.BALK + 5, R.KETTING, 4, {"rond": 1.0})
	v.ov(M.TOUW.x, M.TOUW.y - 1, 9, 9, R.KETTING, 3, {"bol": true})
	v.ov(M.TOUW.x, M.TOUW.y - 1, 4, 4, R.OKER, 2, {"bol": true})
	v.omlijn(7)
	return v.plaat(Vector2i(135, M.PAALVOET), licht)

## De bel, stil. scheef: zoveel graden.
static func bel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 200)
	Groot.recht(v, Vector2(M.HAAK), deg_to_rad(float(p.get("scheef", 0.0))), M.BEL)
	v.omlijn(7)
	return v.plaat(M.HAAK, licht)

## Het touw: dik, gedraaid, met een knoop en een kwast aan het eind.
static func touw(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var waai: float = p.get("waai", 0.0)
	for y in range(M.TOUW.y, M.TOUWEIND - 12):
		var zij := waai * sin((y - M.TOUW.y) / float(M.TOUWEIND - M.TOUW.y) * PI)
		for i in range(-3, 4):
			var om := posmod(y + i, 6)
			v.zet(M.TOUW.x + i + roundi(zij), y, R.RIET, (1 if om < 2 else 2 if om < 4 else 5) + (1 if i < -1 else 0))
	v.ov(M.TOUW.x, M.TOUWEIND - 13, 6.5, 6, R.KORAAL, 2, {"bol": true})
	v._vorm(Rect2(M.TOUW.x - 7, M.TOUWEIND - 9, 14, 12), func(q: Vector2) -> bool: return absf(q.x - M.TOUW.x) < 4.0 + (q.y - M.TOUWEIND + 9.0) * 0.25, R.RIET, func(x: int, _y: int) -> int: return 1 if posmod(x, 3) else 4, {})
	v.omlijn(7)
	return v.plaat(M.TOUW, licht)

static func belbord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 200)
	Brug.bord(v, M.HOUT, R.OKER)
	v.omlijn(7)
	var voet := Vector2i(M.HOUT.get_center().x, M.HOUT.end.y)
	var q := v.plaat(voet, licht)
	return Brug._gloeit(q, voet, M.HOUT) if p.get("licht", false) else q

# ------------------------------------------------------------------ het hoopje van de mol

## Hetzelfde zand als bij de brug. gat: hij is weg, en het is heel diep. Voetpunt: M.HOOP.
static func hoopje(p := {}) -> Art.Plaat:
	if not p.get("gat", false): return Brug.hoop(p)
	var v := Vel.new(80, 60)
	var m := Vector2(40, 48)
	for i in 22:                                               # een krans van zand
		var h := i / 22.0 * TAU
		v.ov(m.x + cos(h) * 18.0, m.y - 6 + sin(h) * 6.5, 5.0 + 1.5 * Ruis.punt(i, 1, 4), 3.6 + Ruis.punt(i, 2, 4), R.HOOP, 1 if h > PI else 2, {"bol": true, "lijn": false})
	v.ov(m.x, m.y - 6, 14.5, 5.6, R.AARDE, 6, {"kant": false})
	v.ov(m.x, m.y - 5, 12.0, 4.2, R.DIEP, 8, {"kant": false, "lijn": false})
	v.omlijn(6)
	return v.plaat(Vector2i(m), licht)

# ------------------------------------------------------------------ in de stad beneden

## Een punt op `weg` kunstpixels langs deze lijn; Vector2.INF als die korter is.
static func _op(l: Array, weg: float) -> Vector2:
	for i in l.size() - 1:
		var a := Vector2(l[i][0], l[i][1])
		var c := Vector2(l[i + 1][0], l[i + 1][1])
		if weg <= a.distance_to(c): return a.lerp(c, weg / a.distance_to(c))
		weg -= a.distance_to(c)
	return Vector2.INF

## Waar de hoopjes van het spoor liggen, van het winkeltje af.
static func spoorpunten() -> Array[Vector2]:
	var uit: Array[Vector2] = []
	var l := Vel.vloeiend(M.SPOOR)
	var weg := 3.0
	while _op(l, weg) != Vector2.INF:
		uit.append(_op(l, weg).round())
		weg += 10.0
	return uit

## Het spoor, tot en met deel `tot` (0 tot 5).
static func spoor(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	var alle := spoorpunten()
	var n := ceili(alle.size() * (float(p.get("tot", 5)) + 1.0) / 6.0)
	for i in n:
		var q := alle[i]
		var g := 1.0 + 0.25 * Ruis.punt(i, 4, 9)
		v._vorm(Rect2(q.x - 5, q.y - 6, 10, 8), func(u: Vector2) -> bool: return absf(u.x - q.x) < 4.4 * g and u.y > q.y + 1.0 - 5.6 * g * sqrt(maxf(0.0, 1.0 - pow((u.x - q.x) / (4.4 * g), 2.0))) and u.y < q.y + 1.6, R.HOOP, func(x: int, _y: int) -> int: return 2 if x >= q.x else 4, {"lijn": false})
	v.omlijn(8)
	return v.plaat(Vector2i(0, 0), licht)

## Mensen, heel klein, die van alle kanten naar de bakker lopen. stand 0 tot 5: samen een ronde zonder naad.
static func volk(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	var kleuren: Array = [R.KORAAL, R.TEAL, R.LILA, R.BLAUW, R.GEEL]
	for k in M.LOPEN.size():
		var i := 0
		while true:
			var weg: float = i * 18.0 + int(p.get("stand", 0)) * 3.0 + k * 5.0
			var q := _op(M.LOPEN[k], weg)
			if q == Vector2.INF: break
			var x := int(q.x)
			var y := int(q.y) - (1 if (i * 3 + int(p.get("stand", 0))) % 2 else 0)
			for j in 3: for ii in 3: v.zet(x - 1 + ii, y - j, kleuren[(k * 2 + 7 - i % 5) % 5], 3 if ii == 0 else 2)
			for j in 2: for ii in 2: v.zet(x - 1 + ii + 1, y - 4 - j, R.ROS, 2)
			i += 1
	v.omlijn(7)
	return v.plaat(Vector2i(0, 0), licht)

## Witte rook uit de schoorsteen van de bakker, met de wind mee.
static func rook(p := {}) -> Art.Plaat:
	var img := Image.create_empty(60, 60, false, Image.FORMAT_RGBA8)
	var s: float = p.get("stand", 0) / 4.0
	for i in 5:
		var t := (i + s) / 5.0
		var m := Vector2(8.0 + 30.0 * t * t + 2.0 * sin(t * 7.0), 54.0 - 40.0 * t)
		var straal := 2.6 + 5.4 * t
		for y in 60: for x in 60:
			var q := Vector2(x + 0.5, y + 0.5) - m
			if q.length() < straal: img.set_pixel(x, y, Color(Color("#FFFFFF") if q.y < straal * 0.3 else Color("#E4EAF0"), 0.95 if t < 0.6 else 0.7))
	return Art.Plaat.new(img, -8, -56)

## Overal piepkleine deurtjes. stand 2: dicht. 0: open, er brandt licht. 1: er komt iemand kijken, met een broodje.
static func deurtjes(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 270)
	var stand: int = p.get("stand", 0)                     # 2: ze zijn dicht
	var i := 0
	for q: Array in Stad.deurtjes():
		i += 1
		if q[1] > 250 or q[0] < 8 or q[0] > 262 or i % 5 == 4: continue
		var x: int = q[0]
		var y: int = q[1]
		v.blok(x - 2, y - 6, x + 2, y, R.HOUT if stand == 2 else R.GLAS, 5 if stand == 2 else 1, {"kant": false, "lijn": false})
		if stand == 1:
			v.blok(x - 2, y - 4, x + 1, y, [R.KORAAL, R.TEAL, R.LILA, R.BLAUW][i % 4], 3, {"kant": false, "lijn": false})
			v.blok(x - 2, y - 6, x + 1, y - 4, R.ROS, 3, {"kant": false, "lijn": false})
			v.blok(x + 1, y - 3, x + 3, y - 1, R.OKER, 3, {"kant": false, "lijn": false})
	if stand != 2: v.omlijn(8)
	return v.plaat(Vector2i(0, 0), licht)

## De vuurtoren op zijn rots, heel klein. In het onderste raam zit het schildpadje, een raam lager dan in verhaal 4. raam: schildpad, duikt of leeg.
static func toren(p := {}) -> Art.Plaat:
	var d := Vel.new(270, 170)
	var x := M.TOREN.x
	var y := M.TOREN.y
	for q: Array in [[-9, 0, 7, 4], [8, 1, 8, 4], [0, 1, 11, 5]]: d.ov(x + q[0], y + q[1], q[2], q[3], R.ROTS, 3, {"bol": true})
	d.vh([[x - 6, y - 27], [x + 6, y - 27], [x + 8, y], [x - 8, y]], R.WIT, func(xx: int, _y: int) -> int: return 1 if xx > x - 2 else 4)
	d.blok(x - 8, y - 29, x + 8, y - 26, R.KORAAL, 3)
	d.blok(x - 4, y - 35, x + 4, y - 29, R.GLAS, 2)
	d.vh([[x - 7, y - 35], [x + 7, y - 35], [x, y - 41]], R.KORAAL, 3)
	for h: int in [22, 12]: d.blok(x - 3, y - h, x + 3, y - h + 6, R.IJZER, 6, {"kant": false, "lijn": false})
	var raam: String = p.get("raam", "schildpad")
	if raam != "leeg":
		d.blok(x - 2, y - 8, x + 1, y - 6, R.HOOP, 4, {"kant": false, "lijn": false})
		if raam == "schildpad": d.blok(x, y - 9, x + 2, y - 7, R.GRAS, 2, {"kant": false, "lijn": false})
	d.omlijn(7)
	return d.plaat(M.TOREN, licht)

## Het water van de fontein, heel in de diepte. stand: 0 en 1 om de beurt; 2: hij spuit hoog.
static func fontein(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 230)
	var s: int = p.get("stand", 0)
	var m := Vector2i(M.FONTEIN)
	var hoog := 1.6 if s == 2 else 1.0
	for k: int in [-1, 1]: for i in 9:
		var t := i / 8.0
		if (i + s) % 3 == 2 and s < 2: continue
		var q := Vector2(k * 8.0 * t, -13.0 - hoog * 14.0 * t * (1.0 - t) - (hoog - 1.0) * 10.0 * (1.0 - t) + 11.0 * t * t)
		v.blok(m.x + q.x - 1, m.y + q.y - 1, m.x + q.x + 1, m.y + q.y + 1, R.DRUP, 1, {"kant": false, "lijn": false})
	v.blok(m.x - 1, m.y - 14 - 9 * int(s == 2), m.x + 1, m.y - 11, R.DRUP, 0, {"kant": false, "lijn": false})
	return v.plaat(m, licht)
