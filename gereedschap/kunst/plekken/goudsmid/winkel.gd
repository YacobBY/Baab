# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de winkel hangt en staat: het bord, het losse streepje, de tafel met zijn kleed, het grote kaartje, het laddertje, en alles wat er glimt. Aan elk ding hangt een kaartje. Alles is getekend waar het op
## de plek ook staat (maten.gd). Voetpunt: dat uit maten.gd.
##   stand bij een ding met een kaartje: "" · "glim" (sterretjes) · "half" (zijn kaartje draait) · "om" (je ziet de achterkant, en daar staat het ook)
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Dak := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const M := preload("res://plekken/goudsmid/maten.gd")
const R := preload("res://plekken/goudsmid/rijen.gd")

static func licht(_x: int, _y: int) -> float: return 1.0
static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 9.0), y, zaad)
	return toon + (1 if n < 0.16 else -1 if n > 0.93 else 0)

# ------------------------------------------------------------------ het bord

static func goudbord(p := {}) -> Art.Plaat:
	const RUIM := 10
	var r := M.BORD
	var t := Penseel.new(r.size.x + RUIM * 2, r.size.y + RUIM * 2)
	for x: int in [9, r.size.x - 12]: t.bk(RUIM + x, 5, RUIM + x + 2, RUIM + 2, R.RIET, {"toon": 4})
	t.bk(RUIM, RUIM, RUIM + r.size.x, RUIM + r.size.y, R.OUDGOUD, {"toon": 3, "rond": 4})
	t.bk(RUIM + 3, RUIM + 3, RUIM + r.size.x - 3, RUIM + r.size.y - 3, R.FLUWEEL, {"toon": 4, "rond": 2, "lijn": false})
	for q: Array in [[3, 3], [r.size.x - 4, 3], [3, r.size.y - 4], [r.size.x - 4, r.size.y - 4]]: t.ov(RUIM + q[0] + 0.5, RUIM + q[1] + 0.5, 2.4, 2.4, R.OUDGOUD, {"toon": 2, "bol": true})
	var h := Rect2i(M.HOUT.position - r.position + Vector2i(RUIM, RUIM), M.HOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Dak.BORD], {"lijn": false, "glad": true})
	return TuinLicht.bord(t, Vector2i(RUIM, RUIM) + Vector2i(r.size.x / 2, r.size.y), h, p.get("licht", false))

## Het streepje dat te veel is: een sliertje stof boven Baa, scheef, en grijzer dan de andere twee. wiebel: -1 of 1. los: 1 tot 3, het waait weg. Voetpunt: zijn midden.
static func losstreepje(p := {}) -> Art.Plaat:
	var img := Image.create_empty(34, 26, false, Image.FORMAT_RGBA8)
	var m := Vector2(8, 16)
	var los: int = p.get("los", 0)
	if los == 0:
		var h: float = -0.62 + p.get("wiebel", 0) * 0.3
		for i in range(-10, 11):
			var q := m + Vector2(cos(h), sin(h)) * i * 0.36
			for d: Vector2 in [Vector2.ZERO, Vector2(0, 1)]: img.set_pixelv(Vector2i((q + d).floor()), Color("#E9D9B8") if d == Vector2.ZERO else Color("#BFA98E"))
		var uit := Dak._omlijn(img)
		return Art.Plaat.new(uit, -int(m.x) - 1, -int(m.y) - 1)
	for i in [7, 6, 4][los - 1]:
		var q := m + Vector2(i * (1.2 + los * 0.9) - 2.0 + los * 3.0, -i * 0.7 - los * 2.0 + 2.0 * sin(i * 1.9 + los))
		img.set_pixelv(Vector2i(q.floor()).clamp(Vector2i.ZERO, Vector2i(33, 25)), Color("#E9D9B8", [1.0, 0.8, 0.5][los - 1]))
	return Art.Plaat.new(img, -int(m.x), -int(m.y))

## Het laddertje dat Djiem meebracht. Voetpunt: midden onder.
static func trapje(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.LADDER)
	var top := Vector2(M.BORD.end.x + 1, M.HOUT.end.y - 1)
	for i in 9:
		var q := m.lerp(top, (i + 0.8) / 9.4)
		v.st([[q.x - 5, q.y], [q.x + 5, q.y]], 2.4, R.HOUT, 2, {"lijn": false})
	for k: int in [-1, 1]: v.st([[m.x + k * 6, m.y], [top.x + k * 5, top.y]], 2.8, R.HOUT, 1 if k > 0 else 3)
	v.omlijn(6)
	return v.plaat(M.LADDER, licht)

# ------------------------------------------------------------------ de tafel en het grote kaartje

## Een tafel met een kleed van fluweel tot op de grond. Voetpunt: midden onder.
static func tafel(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	for y in range(M.TOP, M.TAFELVOET + 1): for x in range(M.KANT + 7, 270):
		if y < M.RAND:
			var j := y - M.TOP
			v.zet(x, y, R.HOUT, 3 if j == 0 else 0 if j == 1 else _nerf(x, y, 1, 14))
		elif y < M.RAND + 2: v.zet(x, y, R.HOUT, 4 + y - M.RAND)
		else:
			var plooi := sin(x * 0.42 + 0.8 * sin(x * 0.11)) + 0.25 * sin(x * 0.9)
			var t := 3 + (1 if plooi < -0.35 else 0) - (1 if plooi > 0.75 else 0) + (1 if y < M.RAND + 4 else 0)
			if y >= M.TAFELVOET - 5 and y < M.TAFELVOET - 2: v.zet(x, y, R.OUDGOUD, 2 + (1 if posmod(x, 4) == 0 else 0))      # een boord van gouddraad
			elif y >= M.TAFELVOET - 1: v.zet(x, y, R.FLUWEEL, 7)
			else: v.zet(x, y, R.FLUWEEL, t)
	return v.plaat(Vector2i(180, M.TAFELVOET), licht)

## Het kaartje aan de bal: zo groot dat er twee woorden op passen. stand: "dof" (half uitgeveegd) · "" (leeg) · "half" (het draait) · "licht"
static func kaart(p := {}) -> Art.Plaat:
	const RUIM := 8
	var r := M.KAART
	var stand: String = p.get("stand", "")
	if stand == "half":
		var v := Vel.new()
		v.vh([[141, r.position.y + 3], [153, r.position.y - 1], [153, r.end.y + 1], [141, r.end.y - 3]], R.PAPIER, 3)
		v.omlijn(6)
		return v.plaat(Vector2i(r.get_center().x, r.end.y), licht)
	var t := Penseel.new(r.size.x + RUIM * 2, r.size.y + RUIM * 2)
	t.st([[RUIM + 49, RUIM + 2], [RUIM + 51, 0]], 1.4, R.RIET, {"toon": 4, "lijn": false})
	t.bk(RUIM, RUIM, RUIM + r.size.x, RUIM + r.size.y, R.PAPIER, {"toon": 1, "rond": 4})
	var h := Rect2i(M.KAARTHOUT.position - r.position + Vector2i(RUIM, RUIM), M.KAARTHOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.PAPIER[4]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Dak.BORD], {"lijn": false, "glad": true})
	if stand == "dof":                                         # een veeg van krijt: er stond iets, en zijn poot ging erover
		for y in range(h.position.y + 5, h.end.y - 5): for x in range(h.position.x + 30, h.end.x - 5):
			var golf := 3.5 * sin(x * 0.12)
			if absf(y - h.get_center().y - golf) < 7.0 and Ruis.vlek(x * 0.5, (y - golf) * 2.6, 7.0, 4) > 0.56: t._stip(x, y, Color("#7C6B70"))
	return TuinLicht.bord(t, Vector2i(RUIM, RUIM) + Vector2i(r.size.x / 2, r.size.y), h, stand == "licht")

# ------------------------------------------------------------------ alles wat glimt, met zijn kaartje

## Een klein kaartje aan een touwtje, van (x0, y0) naar (x, y): zijn midden boven.
static func _kaartje(v: Vel, x0: float, y0: float, x: float, y: float, stand: String) -> void:
	v.st([[x0, y0], [x, y + 1]], 1.0, R.RIET, 4, {"lijn": false, "kant": false})
	if stand == "half":
		v.blok(x - 1.5, y, x + 1.5, y + 10, R.PAPIER, 3)
		return
	v.blok(x - 7, y, x + 7, y + 10, R.PAPIER, 1 if stand != "om" else 2, {"rond": 2.0})
	v.zet(int(x), int(y) + 1, R.PAPIER, 6)
	var veeg := [[-4, 4], [-3, 5], [-2, 4], [-1, 5], [1, 5], [2, 4], [3, 5], [4, 5], [-2, 7], [0, 7], [1, 7], [3, 7]]      # wat er stond is uitgeveegd: geen letter, een veeg
	for q: Array in veeg: v.zet(int(x) + (q[0] if stand != "om" else -q[0]) - 1, int(y) + q[1], R.PAPIER, 5)

static func _glim(v: Vel, stand: String, punten: Array) -> void:
	if stand != "glim": return
	for q: Array in punten: for i in range(-q[2], q[2] + 1):
		v.kleur(q[0] + i, q[1], Color("#FFFFFF"))
		v.kleur(q[0], q[1] + i, Color("#FFFFFF"))

static func lepels(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.LEPELS)
	for q: Array in [[-5, -8, -30, 3.8], [3, 9, -27, 3.6], [0, 1, -32, 4.0]]:      # drie gouden lepels in een beker
		v.st([[m.x + q[0] * 0.6, m.y - 12], [m.x + q[1], m.y + q[2] + 5]], 2.0, R.OUDGOUD, 2)
		v.ov(m.x + q[1], m.y + q[2] + 3, q[3], 4.6, R.OUDGOUD, 2, {"bol": true})
	v.vh([[m.x - 9, m.y - 16], [m.x + 9, m.y - 16], [m.x + 7, m.y], [m.x - 7, m.y]], R.TEAL, func(x: int, y: int) -> int: return 1 if y in [int(m.y) - 12, int(m.y) - 11] else 3 if x < m.x - 3 else 2)
	v.omlijn(6)
	var s: String = p.get("stand", "")
	_kaartje(v, m.x + 6, m.y - 14, m.x + 9, m.y - 11, s)
	v.omlijn(6)
	_glim(v, s, [[int(m.x) - 8, int(m.y) - 29, 3], [int(m.x) + 9, int(m.y) - 25, 2]])
	return v.plaat(M.LEPELS, licht)

## Een schaal met knopen: rood, blauw, wit en goud, elk met zijn gaatjes. (Ronde gele knopen zonder gaatjes zouden lichtjes zijn.)
static func knopen(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.KNOPEN)
	for q: Array in [[-9, -14, 4.6, R.KORAAL], [9, -14, 4.6, R.TEAL], [0, -15, 5.2, R.OUDGOUD], [-5, -20, 4.8, R.BLAUW], [5, -20, 4.8, R.WIT], [0, -24.4, 4.4, R.KORAAL]]:
		var c := m + Vector2(q[0], q[1])
		v.ov(c.x, c.y, q[2], q[2] * 0.92, q[3], 2)
		for d: Vector2i in [Vector2i(-2, -1), Vector2i(1, -1), Vector2i(-2, 1), Vector2i(1, 1)]: v.zet(int(c.x) + d.x, int(c.y) + d.y, q[3], 6)
	v.vh([[m.x - 15, m.y - 12], [m.x + 15, m.y - 12], [m.x + 9, m.y - 2], [m.x - 9, m.y - 2]], R.OUDGOUD, func(x: int, y: int) -> int: return 1 if y < m.y - 10 else 3 if x < m.x - 6 else 2)
	v.blok(m.x - 7, m.y - 3, m.x + 7, m.y, R.OUDGOUD, 4)
	var s: String = p.get("stand", "")
	_kaartje(v, m.x + 5, m.y - 11, m.x + 7, m.y - 9, s)
	v.omlijn(6)
	_glim(v, s, [[int(m.x) - 11, int(m.y) - 9, 2], [int(m.x) + 5, int(m.y) - 25, 3]])
	return v.plaat(M.KNOPEN, licht)

static func kroontje(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.KROON)
	v.blok(m.x - 16, m.y - 9, m.x + 16, m.y, R.BLAUW, func(x: int, _y: int) -> int: return 3 if x < m.x - 9 else 2, {"rond": 4.0})      # op een kussen
	for k: int in [-1, 1]: v.ov(m.x + k * 16, m.y - 1.5, 2.0, 2.0, R.OUDGOUD, 3)
	var y := m.y - 9
	v.vh([[m.x - 12, y - 16], [m.x - 6, y - 8], [m.x, y - 19], [m.x + 6, y - 8], [m.x + 12, y - 16], [m.x + 10, y], [m.x - 10, y]], R.OUDGOUD, func(x: int, yy: int) -> int: return 1 if yy > y - 4 else 3 if x < m.x - 5 else 2)
	for q: Array in [[-12, -16.5], [0, -19.5], [12, -16.5]]: v.ov(m.x + q[0], y + q[1], 2.2, 2.2, R.KORAAL, 2, {"bol": true})
	for x: int in [-6, 0, 6]: v.blok(m.x + x - 1, y - 5, m.x + x + 2, y - 2, R.TEAL if x == 0 else R.KORAAL, 2, {"lijn": false})
	var s: String = p.get("stand", "")
	_kaartje(v, m.x - 8, m.y - 11, m.x - 9, m.y - 9, s)
	v.omlijn(6)
	_glim(v, s, [[int(m.x) - 9, int(y) - 11, 3], [int(m.x) + 3, int(y) - 15, 2]])
	return v.plaat(M.KROON, licht)

## De lamp met een glas erop. vlam: 0 tot 2; flakkert: ze waait bijna uit. Haar vlam is een puntig vlammetje, geen rond lichtje.
static func lamp(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.LAMP)
	var k: int = p.get("vlam", 0)
	v.vh([[m.x - 9, m.y], [m.x + 9, m.y], [m.x + 6, m.y - 4], [m.x - 6, m.y - 4]], R.KOPER, 3)
	v.ov(m.x, m.y - 9, 9.5, 6.0, R.KOPER, 2, {"bol": true})
	v.blok(m.x - 5, m.y - 17, m.x + 5, m.y - 14, R.KOPER, 3)
	v.vh([[m.x - 5, m.y - 17], [m.x - 8, m.y - 24], [m.x - 4, m.y - 33], [m.x - 3, m.y - 38], [m.x + 3, m.y - 38], [m.x + 4, m.y - 33], [m.x + 8, m.y - 24], [m.x + 5, m.y - 17]], R.POTGLAS, 1)
	v.omlijn(6)
	var laag: bool = p.get("flakkert", false)
	var top: float = [12.0, 13.0, 11.0][k] if not laag else 6.0
	var scheef: float = [0.0, 1.0, -1.0][k] if not laag else 3.0
	for q: Array in [[4.0, top, "#F08A3C"], [2.6, top * 0.72, "#FFC45E"], [1.3, top * 0.42, "#FFF3C4"]]:
		var vorm := PackedVector2Array([Vector2(m.x - q[0], m.y - 20), Vector2(m.x - q[0] * 0.7, m.y - 20 - q[1] * 0.4), Vector2(m.x + scheef, m.y - 19 - q[1]), Vector2(m.x + q[0] * 0.7, m.y - 20 - q[1] * 0.4), Vector2(m.x + q[0], m.y - 20), Vector2(m.x, m.y - 17.6)])
		for y in range(int(m.y) - 36, int(m.y) - 16): for x in range(int(m.x) - 7, int(m.x) + 8): if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), vorm): v.kleur(x, y, Color(q[2]))
	return v.plaat(M.LAMP, licht)

## De gouden bal op een houten standaardje. weg: alleen het standaardje, met het touwtje van het grote kaartje eraan.
static func bal(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.BAL)
	v.vh([[m.x - 9, m.y], [m.x + 9, m.y], [m.x + 6, m.y - 5], [m.x - 6, m.y - 5]], R.HOUT, 3)
	if not p.get("weg", false): _bol(v, m - Vector2(0, 14), 10.4)
	v.omlijn(6)
	_glim(v, p.get("stand", ""), [[int(m.x) + 7, int(m.y) - 21, 3], [int(m.x) - 7, int(m.y) - 9, 2]])
	return v.plaat(M.BAL, licht)

## Een gouden bal: glad, met een ring eromheen, zodat hij nooit een lichtje lijkt. draai: 0 tot 3.
static func _bol(v: Vel, m: Vector2, straal: float, draai := 0) -> void:
	v.ov(m.x, m.y, straal, straal, R.OUDGOUD, 2, {"bol": true})
	var h := draai * PI / 4.0 + 0.5
	for y in range(int(m.y - straal), int(m.y + straal) + 1): for x in range(int(m.x - straal), int(m.x + straal) + 1):
		var q := Vector2(x + 0.5, y + 0.5) - m
		if q.length() > straal - 1.0: continue
		var u := q.rotated(-h)
		var band := u.y - 0.28 * straal * (1.0 - pow(u.x / straal, 2.0))
		if absf(band) < maxf(0.8, straal * 0.13): v.zet(x, y, R.OUDGOUD, 4)
		elif absf(band - straal * 0.24) < 0.6: v.zet(x, y, R.OUDGOUD, 1)
	for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)]: if straal > 6.0: v.kleur(int(m.x + straal * 0.34) + q.x, int(m.y - straal * 0.5) + q.y, Color("#FFF8E6"))

## De toeter van het dak, gepoetst: hij glimt zo dat je jezelf erin ziet. zie: er kijkt een konijn uit de beker.
static func toeter(p := {}) -> Art.Plaat:
	var pl := Dak.toeter(p)
	const HOOG := 48
	var v := Vel.new()
	v.blok(M.TOETER.x - 1, M.TOETER.y - 6, M.TOETER.x + 13, M.TOETER.y, R.HOUT, 3, {"rond": 2.0})
	_kaartje(v, M.TOETER.x + 8, M.TOETER.y - 14, M.TOETER.x + 12, M.TOETER.y - 9, p.get("kaart", ""))
	v.omlijn(6)
	var voet := v.plaat(M.TOETER, licht)
	var img := Image.create_empty(90, 70, false, Image.FORMAT_RGBA8)
	var o := Vector2i(45, 62)
	var t := pl.img.get_region(Rect2i(0, 0, pl.img.get_width(), HOOG))
	img.blend_rect(t, Rect2i(Vector2i.ZERO, t.get_size()), o + Vector2i(pl.dx + 6, 1 - HOOG))
	img.blend_rect(voet.img, Rect2i(Vector2i.ZERO, voet.img.get_size()), o + Vector2i(voet.dx, voet.dy))
	if p.get("zie", false):                                    # twee oren en een snoetje, klein en krom
		for j in 9: for i in 7:
			var c: String = [".w...w.", ".w...w.", ".wr.rw.", ".ww.ww.", ".wwwww.", "wkwwwkw", "wwwrwww", ".wwwww.", "..www.."][j][i]
			if c != ".": img.set_pixel(o.x - 21 + i, o.y - 42 + j, {"w": Color("#FFF6EE"), "r": Color("#F2A0A0"), "k": Color("#3E3550")}[c])
	if p.get("glim", false): for q: Array in [[-13, -43, 3], [4, -34, 2]]: for i in range(-q[2], q[2] + 1):
		img.set_pixel(o.x + q[0] + i, o.y + q[1], Color.WHITE)
		img.set_pixel(o.x + q[0], o.y + q[1] + i, Color.WHITE)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - o.y)

## Een rekje, en drie gouden belletjes aan een touwtje: klein, middelgroot en groot. Voetpunt: dat van het rekje.
static func rekje(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	for x: int in [205, 266]:
		v.blok(x - 2, 184, x + 2, M.BLAD - 1, R.HOUT, 3)
		v.blok(x - 4, M.BLAD - 4, x + 4, M.BLAD, R.HOUT, 4)
	v.blok(202, 182, 269, 187, R.HOUT, func(x: int, y: int) -> int: return _nerf(x, y, 2, 5), {"rond": 1.0})
	v.omlijn(6)
	return v.plaat(M.REK, licht)
static func belletjes(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var k: float = p.get("zwaai", 0)
	for q: Array in M.BELLEN:
		var hoog: float = q[2]
		var top := Vector2(q[0], q[1])
		var om := func(l: Array) -> Array: return l.map(func(u: Array) -> Array:
			var w := top + (Vector2(u[0], u[1]) * hoog).rotated(k * 0.16)
			return [w.x, w.y])
		v.st(om.call([[0, -0.05], [0, 0.2]]), 1.4, R.RIET, 4, {"lijn": false})
		var kl: Vector2 = top + (Vector2(-k * 0.1, 0.96) * hoog).rotated(k * 0.16)
		v.ov(kl.x, kl.y, maxf(1.6, hoog * 0.09), maxf(1.6, hoog * 0.09), R.OUDGOUD, 5)
		v.vh(om.call([[-0.10, 0.14], [0.10, 0.14], [0.22, 0.28], [0.27, 0.62], [0.42, 0.86], [-0.42, 0.86], [-0.27, 0.62], [-0.22, 0.28]]), R.OUDGOUD, func(x: int, _y: int) -> int: return 1 if x > q[0] + hoog * 0.08 else 3 if x < q[0] - hoog * 0.16 else 2)
		v.st(om.call([[-0.42, 0.84], [0.42, 0.84]]), 2.0, R.OUDGOUD, 3, {"lijn": false})
	_kaartje(v, 242, 187, 242, 209, p.get("stand", ""))
	v.omlijn(6)
	return v.plaat(M.REK, licht)

## Een klok aan de muur, die tikt. Geen cijfers, en zijn slinger zwaait. beeld: 0 tot 2. Voetpunt: zijn midden.
static func klok(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.KLOK)
	var h: float = [-0.42, 0.0, 0.42][p.get("beeld", 1)]
	v.st([[m.x, m.y + 6], [m.x + sin(h) * 18, m.y + cos(h) * 18]], 1.6, R.OUDGOUD, 4)
	v.ov(m.x + sin(h) * 19, m.y + cos(h) * 19, 3.0, 3.0, R.OUDGOUD, 3, {"bol": true})
	v.ov(m.x, m.y, 12.5, 12.5, R.HOUT, 3, {"bol": true})
	v.ov(m.x, m.y, 9.4, 9.4, R.PAPIER, 1, {"lijn": false, "kant": false})
	for i in 12:
		var q := m + Vector2(0, -7.6).rotated(i * TAU / 12.0)
		v.zet(int(q.x), int(q.y), R.PAPIER, 5)
	v.st([[m.x, m.y], [m.x, m.y - 6]], 1.2, R.IJZER, 5, {"lijn": false, "kant": false})
	v.st([[m.x, m.y], [m.x + 3.5, m.y + 2]], 1.2, R.IJZER, 5, {"lijn": false, "kant": false})
	v.omlijn(6)
	return v.plaat(M.KLOK, licht)
