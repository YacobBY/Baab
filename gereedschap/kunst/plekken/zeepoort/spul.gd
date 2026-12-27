# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er bij Baba staat: zijn krukje, en zijn glas thee op een kistje. De toren met het schildpadje in het onderste raam, en zijn kleine wolkje lichtjes. En de schaduw van een ooievaar.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Dak := preload("res://plekken/dak/toren.gd")
const M := preload("res://plekken/zeepoort/maten.gd")
const R := preload("res://plekken/zeepoort/rijen.gd")

static func licht(_x: int, _y: int) -> float: return 1.0
static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 9.0), y, zaad)
	return toon + (1 if n < 0.16 else -1 if n > 0.93 else 0)

static func krukje(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var m := Vector2(M.BABA) + Vector2(0, 4)
	for q: Array in [[-9, -13], [9, 13]]: v.st([[m.x + q[0], m.y - 14], [m.x + q[1], m.y + 6]], 3.0, R.TEAL, 4)
	v.blok(m.x - 15, m.y - 18, m.x + 15, m.y - 13, R.TEAL, 2, {"rond": 1.5})
	v.omlijn(6)
	return v.plaat(M.BABA, licht)

const PAREL: Array = [Color("#F4FBFF"), Color("#C4E4FF"), Color("#8CC2FA"), Color("#5F9DE8"), Color("#4A7CCB"), Color("#3D62A4")]

## Zijn glas, op een kistje. vol: 1 of 0; damp: 0 tot 2 (het kringelt net als jouw adem); parel: er ligt een blauwe parel in.
static func theeglas(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	var m := Vector2(M.GLAS)
	v.blok(m.x - 15, m.y - 19, m.x + 15, m.y, R.HOUT, func(x: int, y: int) -> int: return 6 if posmod(y - int(m.y), 7) == 6 else _nerf(x, y, 3, 8), {})
	for x: int in [-15, 11]: v.blok(m.x + x, m.y - 19, m.x + x + 4, m.y, R.HOUT, 4, {})
	var g := m + Vector2(-1, -19)
	v.ov(g.x, g.y - 0.5, 9, 2.0, R.OKER, 2)
	v.vh([[g.x - 7, g.y - 19], [g.x + 7, g.y - 19], [g.x + 5, g.y - 9], [g.x + 6, g.y], [g.x - 6, g.y], [g.x - 5, g.y - 9]], R.BLAUW, func(x: int, _y: int) -> int: return 0 if x > g.x + 2 else 1)
	if p.get("vol", 1.0) > 0.0:
		for y in range(int(g.y) - 15, int(g.y) - 1): for x in range(int(g.x) - 4, int(g.x) + 5): if v.vol(x, y): v.zet(x, y, R.THEE, 1 if x > g.x else 2)
		v.stempel(int(g.x) - 3, int(g.y) - 17, [".gg.", "gGgg"], {"g": [R.GRAS, 3], "G": [R.GRAS, 5]})
	if p.get("parel", false): v.ov(g.x, g.y - 6, 4.2, 4.2, PAREL, 2, {"bol": true})
	for x in range(int(g.x) - 7, int(g.x) + 7): v.zet(x, int(g.y) - 19, R.OKER, 1)
	v.omlijn(6)
	var k: int = p.get("damp", 0)
	if k > 0: for q: Array in ([[-3, 9, 0], [3, 7, 1]] if k == 1 else [[-3, 7, 2], [3, 10, 0]]):
		for j in q[1]: for w in 2: v.kleur(roundi(g.x + q[0] + 1.8 * sin((j + q[2] * 2) * 0.8)) + w, int(g.y) - 22 - j, Color("#FBFCFF"))
	return v.plaat(M.GLAS, licht)

# ------------------------------------------------------------------ schelpen

const PARELMOER: Array = [Color("#FFFBF6"), Color("#FFEDEA"), Color("#FBD8DA"), Color("#EDBDC6"), Color("#D59FB1"), Color("#B4819A"), Color("#906681"), Color("#6F4F69"), Color("#533C52"), Color("#3D2D3E")]

## Vier dichte schelpen, wit en roze, half in het water. wip: ze springen even op. Voetpunt: [140, 272] op de plek.
static func schelpen(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 300)
	for i in M.SCHELPEN.size():
		var m := Vector2(M.SCHELPEN[i]) - Vector2(0, 3.0 * float(p.get("wip", 0)) if i % 2 == 0 else 0.0)
		var rij: Array = PARELMOER if i % 2 == 0 else R.DOEK
		v._vorm(Rect2(m.x - 10, m.y - 14, 20, 14), func(q: Vector2) -> bool:
			var u := q - Vector2(m.x, m.y - 1.0)
			return u.y < 0.0 and (u / Vector2(9.6, 12.4 + 0.8 * sin(u.angle() * 11.0))).length() <= 1.0, rij, func(x: int, y: int) -> int:
				var h := (Vector2(x + 0.5, y + 0.5) - Vector2(m.x, m.y + 1.0)).angle()
				return 1 + (2 if absf(fposmod(h * 3.2, 1.0) - 0.5) > 0.36 else 0) + (1 if x < m.x - 4 else 0), {})
		v.blok(m.x - 3.5, m.y - 2.5, m.x + 3.5, m.y + 0.5, rij, 3, {"rond": 1.0})
	v.omlijn(6)
	for q: Vector2i in M.SCHELPEN:                                # een randje schuim om hun voet
		for x in range(q.x - 11, q.x + 12): if posmod(x + q.y, 7) < 5: v.kleur(x, q.y + (1 if absi(x - q.x) < 8 else 0), Color("#F4FAFE"))
	return v.plaat(Vector2i(140, 272), licht)

# ------------------------------------------------------------------ de toren

const RAAM := 13                        ## het midden van zijn onderste raam, boven het voetpunt
## De toren van het dak, met het schildpadje nu in het onderste raam, vlak boven de deur. raam: schildpad, knipper, duikt, leeg, zwaait0, zwaait1 (hij steekt zijn poot op)
static func toren(p := {}) -> Art.Plaat:
	var pl := Dak.toren({"raam": "leeg"})
	var raam := str(p.get("raam", "schildpad"))
	var zet := func(x: int, y: int, k: Color) -> void: pl.img.set_pixel(x + Dak.B / 2, Dak.H - 1 - y, k)
	for y in range(RAAM - 5, RAAM + 6): for x in range(-6, 6): zet.call(x, y, Dak.WIT[0] if x > -5 else Dak.WIT[2])
	for y in range(RAAM - 4, RAAM + 5): for x in range(-5, 5): zet.call(x, y, Dak.DONKER)
	for y in range(0, 6): for x in range(-3, 4): zet.call(x, y, Dak.ROOD[3] if absi(x) < 3 and y < 5 else Dak.WIT[2])      # de bovenkant van de deur
	const BEEST := ["...sss....", "..sSsSs...", ".sSsSssggg", "sSsSsSsgog", ".sSsSssggg", ".SSSsS.gg."]
	var rijen: Array = {"leeg": [], "duikt": BEEST.slice(0, 3)}.get(raam, BEEST)
	for j in rijen.size():
		for i in 10:
			var c: String = rijen[j][i]
			if raam == "knipper" and c == "o": c = "g"
			if c != ".": zet.call(i - 5, RAAM - 5 + rijen.size() - j, {"g": Color("#9CCB74"), "o": Color("#3E3550"), "s": Color("#C69B69"), "S": Color("#94704F")}[c])
	if raam.begins_with("zwaait"):                               # zijn poot steekt boven het raam uit
		for q: Array in ([[3, 3], [4, 4], [5, 5], [6, 6], [6, 7]] if raam == "zwaait0" else [[3, 3], [3, 4], [3, 5], [3, 6], [3, 7]]): for w in 2: zet.call(q[0] + w - 1, RAAM + q[1], Color("#9CCB74") if w else Color("#7DB063"))
	return pl

## De lichtjes die er nog om de top zweven: nog maar een paar.
static func lichtjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(41, 33, false, Image.FORMAT_RGBA8)
	for i in 7:
		var a := i * TAU / 7.0 + k * TAU / 8.0 / 3.0
		var q := Vector2(20 + cos(a) * (13.0 + (i % 3) * 2.0), 16 + sin(a * 1.0 + i) * (7.0 + (i % 2) * 4.0)).round()
		var fel := (i + k) % 4 != 0
		for d: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]: img.set_pixelv(q + d, Palet.LICHT if fel else Palet.LICHT_D)
	return Art.Plaat.new(img, -20, -16)

# ------------------------------------------------------------------ de schaduw van een grote vogel

## Van een ooievaar met zijn vleugels wijd: hij glijdt over de poort en het zeil. Doorzichtig. Voetpunt: het midden.
static func schaduw(_p := {}) -> Art.Plaat:
	const B := Vector2i(118, 74)
	var img := Image.create_empty(B.x, B.y, false, Image.FORMAT_RGBA8)
	var m := Vector2(B) * 0.5
	var links := PackedVector2Array([Vector2(-6, -8), Vector2(-24, -20), Vector2(-44, -18), Vector2(-57, -6), Vector2(-50, -5), Vector2(-52, 2), Vector2(-42, 0), Vector2(-42, 7), Vector2(-32, 4), Vector2(-30, 10), Vector2(-18, 8), Vector2(-6, 8)])
	for y in B.y: for x in B.x:
		var q := Vector2(x + 0.5, y + 0.5) - m
		var in_ := Geometry2D.is_point_in_polygon(Vector2(-absf(q.x), q.y), links) or (q / Vector2(8, 13)).length() < 1.0
		if Geometry2D.is_point_in_polygon(q, PackedVector2Array([Vector2(-7, 10), Vector2(7, 10), Vector2(9, 22), Vector2(-9, 22)])): in_ = true      # de staart
		if absf(q.x) < 2.6 and q.y < 0 and q.y > -26.0: in_ = true                                                                             # de hals
		if (Vector2(q.x, q.y + 26.0) / Vector2(4.4, 4.0)).length() < 1.0 or absf(q.x) < 1.0 and q.y < -28.0 and q.y > -37.0: in_ = true          # de kop en de snavel
		if absf(absf(q.x) - 2.0) < 1.0 and q.y > 20.0 and q.y < 36.0: in_ = true                                                                # de poten
		if in_: img.set_pixel(x, y, Color(0.24, 0.24, 0.42, 0.42))
	return Art.Plaat.new(img, -B.x / 2, -B.y / 2)
