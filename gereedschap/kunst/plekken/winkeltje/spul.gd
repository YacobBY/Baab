# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er verder in het winkeltje staat: de toonbank, het bord, de potten, de toeter, de emmer met sop en een zeepbel, de krukken, het leitje, en een kers en een olijf die over de toonbank rollen.
## Alles staat op het doek waar het op de plek ook staat (maten.gd). Voetpunt: dat uit maten.gd.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const Dak := preload("res://plekken/dak/spullen.gd")
const TuinLicht := preload("res://plekken/tuin/licht.gd")
const M := preload("res://plekken/winkeltje/maten.gd")
const R := preload("res://plekken/winkeltje/rijen.gd")
const Ijs := preload("res://plekken/winkeltje/ijs.gd")

static func licht(_x: int, _y: int) -> float: return 1.0
static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 9.0), y, zaad)
	return toon + (1 if n < 0.16 else -1 if n > 0.93 else 0)

# ------------------------------------------------------------------ de toonbank

## Over de hele breedte, en hij blinkt. Voetpunt: midden onder, op M.GROND.
static func toonbank(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 280)
	for y in range(M.TOP, M.GROND + 1): for x in 270:
		if y < M.RAND:                                         # het blad: gladde witte steen, met een spiegeling van wat erop staat
			var j := y - M.TOP
			var glans := posmod(x + j * 2, 61)
			v.zet(x, y, R.WIT, 3 if j == 0 else 0 if j == 1 or glans < 5 or glans in [8, 9] else 1 + (1 if Ruis.vlek(x * 0.6 + y * 2.0, y * 1.0, 9.0, 14) > 0.66 else 0))
		elif y < M.RAND + 4: v.zet(x, y, R.WIT, [1, 2, 3, 5][y - M.RAND])
		elif y >= M.GROND - 5: v.zet(x, y, R.TEAL, 7 if y >= M.GROND - 1 else 5 if y > M.GROND - 5 else 3)
		else:                                                  # de voorkant: paneeltjes van blauwgroen hout
			var u := posmod(x, 45)
			var i := y - M.RAND - 4
			var t := 4
			if u >= 4 and u < 41 and i >= 4 and i < 28: t = 6 if u == 4 or i == 4 else 2 if u == 40 or i == 27 else 3 + (1 if posmod(u, 6) == 4 else 0)
			elif u == 0: t = 6
			elif i < 2: t = 6 - i
			v.zet(x, y, R.TEAL, t + (1 if Ruis.punt(x, floori(y / 7.0), 19) < 0.05 else 0))
	return v.plaat(Vector2i(135, M.GROND), licht)

## Een glimpje dat over het blad loopt, vier beeldjes. Voetpunt: dat van de toonbank.
static func blink(p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 12, false, Image.FORMAT_RGBA8)
	for q: Array in [[[88, 5]], [[91, 4], [226, 5]], [[229, 4]], []][p.get("beeld", 0)]:
		for i in range(-3, 4):
			img.set_pixel(q[0] + i, q[1], Color("#FFFFFF"))
			if absi(i) < 3: img.set_pixel(q[0], q[1] + i, Color("#FFFFFF"))
	return Art.Plaat.new(img, -135, M.TOP - M.GROND)

# ------------------------------------------------------------------ het bord

## Het bord van het winkeltje hangt met twee touwen aan het doek. Voetpunt: midden onder.
static func winkelbord(p := {}) -> Art.Plaat:
	const RAND := 8
	var r := M.BORD
	var t := Penseel.new(r.size.x + RAND * 2, r.size.y + RAND * 2)
	for x: int in [10, r.size.x - 13]: t.bk(RAND + x, 0, RAND + x + 2, RAND + 2, R.RIET, {"toon": 4})
	t.bk(RAND, RAND, RAND + r.size.x, RAND + r.size.y, R.TEAL, {"toon": 4, "rond": 3})
	t.bk(RAND + 2, RAND + 2, RAND + r.size.x - 2, RAND + r.size.y - 2, R.OKER, {"toon": 3, "rond": 2, "lijn": false})
	var h := Rect2i(M.HOUT.position - r.position + Vector2i(RAND, RAND), M.HOUT.size)
	t.bk(h.position.x - 1, h.position.y - 1, h.end.x, h.end.y, [R.HOUT[6]], {"lijn": false, "glad": true})
	t.bk(h.position.x, h.position.y, h.end.x, h.end.y, [Dak.BORD], {"lijn": false, "glad": true})
	return TuinLicht.bord(t, Vector2i(RAND, RAND) + Vector2i(r.size.x / 2, r.size.y), h, p.get("licht", false))

# ------------------------------------------------------------------ de potten

## Een glazen pot met een deksel. wat: kersen olijven suiker banaan amandel; de eerste drie hebben een bordje van leeg hout, de laatste twee een plaatje. De suikerpot is leeg. Voetpunt: midden onder.
static func pot(p := {}) -> Art.Plaat:
	var wat: String = p.get("wat", "kersen")
	var breed: float = M.POTTEN[wat][1]
	var v := Vel.new(60, 50)
	var m := Vector2(30, 46)
	var half := breed / 2.0 - 1.0
	v.blok(m.x - half, m.y - 30, m.x + half, m.y, R.POTGLAS, func(x: int, _y: int) -> int: return 0 if x == int(m.x + half) - 4 else 2, {"rond": 4.0})
	var vul: Array = {"kersen": R.KERS, "olijven": R.OLIJF, "banaan": R.GEEL, "amandel": R.DADEL}.get(wat, [])
	if not vul.is_empty(): for rij in 7: for i in 8:
		var q := Vector2(m.x - half + 4.0 + i * 5.2 + (2.6 if rij % 2 else 0.0), m.y - 3.4 - rij * 3.7)
		if q.x < m.x + half - 3.0: v._vorm(Rect2(q.x - 3, q.y - 3, 6, 6), func(u: Vector2) -> bool: return (u - q).length() <= 2.9, vul, 2, {"bol": true})
	else: v.blok(m.x - half + 2, m.y - 3, m.x + half - 2, m.y - 1, R.WIT, 2, {"lijn": false, "kant": false})      # er ligt nog een randje
	var op: int = p.get("op", 0)                               # het deksel wipt op, en er kijkt er een uit
	if op > 0 and not vul.is_empty(): for k: int in [-1, 1]: v.ov(m.x + k * 5.0, m.y - 28, 4.4, 4.4, vul, 2, {"bol": true})
	v.blok(m.x - half + 2, m.y - 33 - op, m.x + half - 2, m.y - 28.5 - op, {"kersen": R.KERS, "olijven": R.OLIJF, "suiker": R.BLAUW, "banaan": R.OKER, "amandel": R.DADEL}[wat], 2, {"rond": 1.5})
	var h := bord(wat)
	h.position += Vector2i(m) - Vector2i(M.POTTEN[wat][0], M.SCHAP)
	if wat in ["banaan", "amandel"]:
		v.blok(h.position.x - 1, h.position.y - 1, h.end.x + 1, h.end.y + 1, R.WIT, 1, {"rond": 2.0})
		var c := Vector2(h.get_center())
		if wat == "banaan":
			for q: Array in [[[-9, -4], [-5, 3], [2, 5], [9, 2]], [[-8, -6], [-2, 0], [4, 1], [10, -2]]]: v.slinger(q.map(func(u: Array) -> Array: return [c.x + u[0], c.y + u[1]]), 4.6, R.GEEL, 2)
			v.blok(c.x - 11, c.y - 8, c.x - 7, c.y - 4, R.HOUT, 5, {"rond": 1.0})
		else: for q: Array in [[-6, 1.0, 0.6], [6, -1.0, -0.5]]:
			var in_ := func(u: Vector2) -> Vector2: return (u - c - Vector2(q[0], q[1])).rotated(q[2])
			v._vorm(Rect2(c.x + q[0] - 9, c.y + q[1] - 9, 18, 18), func(u: Vector2) -> bool:
				var w: Vector2 = in_.call(u)
				return absf(w.x) < 8.0 and absf(w.y) < (4.8 * sqrt(maxf(0.0, 1.0 - pow((w.x + 2.5) / 5.5, 2))) if w.x < -2.5 else 4.8 * (1.0 - pow((w.x + 2.5) / 10.5, 1.5))), R.DADEL, func(x: int, y: int) -> int:
				var w: Vector2 = in_.call(Vector2(x + 0.5, y + 0.5))
				return 2 if posmod(floori(w.y + 0.5), 3) == 0 and w.x > -5.0 and w.x < 4.0 else 1, {})
	else:
		v.blok(h.position.x - 1, h.position.y - 1, h.end.x + 1, h.end.y + 1, R.HOUT, 4, {"rond": 1.0, "kant": false})
		for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(x, y, Dak.BORD)
	v.omlijn(6)
	return v.plaat(Vector2i(m), licht)

## Het lege hout (of het plaatje) op een pot, op de plek.
static func bord(wat: String) -> Rect2i:
	var q: Array = M.POTTEN[wat]
	return Rect2i(q[0] - q[1] / 2 + 3, M.SCHAP - 28, q[1] - 6, 26)

# ------------------------------------------------------------------ wat er op de toonbank staat

## De koperen toeter van het dak, met een korte steel. Voetpunt: M.TOETER.
static func toeter(p := {}) -> Art.Plaat:
	var pl := Dak.toeter(p)
	var hoog := 48
	return Art.Plaat.new(pl.img.get_region(Rect2i(0, 0, pl.img.get_width(), hoog)), pl.dx + 6, 1 - hoog)
static func toetervoet(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 230)
	var m := Vector2(M.TOETER)
	v.blok(m.x - 1, m.y - 6, m.x + 13, m.y, R.HOUT, 3, {"rond": 2.0})
	v.omlijn(6)
	return v.plaat(M.TOETER, licht)

## Een emmertje sop, met een doek over de rand. golf: 1, het schuim danst.
static func emmer(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 230)
	var m := Vector2(M.EMMER)
	var g: int = p.get("golf", 0)
	v._vorm(Rect2(m.x - 14, m.y - 24, 28, 24), func(q: Vector2) -> bool: return absf(q.x - m.x) <= lerpf(14.0, 10.5, (q.y - m.y + 24.0) / 24.0), R.BLAUW, func(x: int, y: int) -> int: return 1 if absf(y - m.y + 12.0) < 1.6 else 4 if x < m.x - 7 else 2 if x > m.x + 5 else 3, {})
	v.ov(m.x, m.y - 24, 14.6, 3.6, R.BLAUW, 1)
	for q: Array in [[-10, 0, 4.4], [-4, -3, 5.4], [3, -2, 5.0], [10, 0, 4.2], [0, -7 - g, 4.6], [6, -6 + g, 3.6], [-8, -5 - g, 3.4]]: v.ov(m.x + q[0], m.y - 26 + q[1], q[2], q[2], R.VIS, 0, {"bol": true})
	v.vh([[m.x + 3, m.y - 25], [m.x + 14, m.y - 25], [m.x + 15, m.y - 9], [m.x + 9, m.y - 12], [m.x + 5, m.y - 8]], R.KORAAL, func(x: int, y: int) -> int: return 0 if posmod(x, 5) == 0 or posmod(y, 5) == 0 else 2)
	v.omlijn(6)
	return v.plaat(M.EMMER, licht)

## Een zeepbel met het hele strand erin. plop: hij is net geknapt. Voetpunt: zijn midden.
static func zeepbel(p := {}) -> Art.Plaat:
	const STRAAL := 13.0
	var img := Image.create_empty(36, 36, false, Image.FORMAT_RGBA8)
	for y in 36: for x in 36:
		var q := Vector2(x + 0.5, y + 0.5) - Vector2(18, 18)
		var af := q.length()
		if p.get("plop", false):
			var straal := fposmod(q.angle(), TAU / 8.0)
			if af > 11.0 and af < 16.0 and straal < 0.18: img.set_pixel(x, y, Color("#FFFFFF"))
			continue
		if af > STRAAL: continue
		var kust := 2.0 + 1.0 * sin(q.x * 0.4) + q.x * q.x * 0.03      # in een bol is alles rond
		var k := Color("#C4ECF6") if q.y < -4.0 + q.x * q.x * 0.03 else Color("#79C9DC") if q.y < kust else Color("#FCEBC0")
		if (q - Vector2(-4, 5)).length() < 2.4: k = Color("#F39C92")
		if (q - Vector2(5, 4)).length() < 2.0: k = Color("#8FBCE8")
		var a := 0.78
		if af > STRAAL - 1.4: k = [Color("#F9CFE8"), Color("#BFE9F4"), Color("#FFF1BE"), Color("#CDE8C9")][posmod(floori(q.angle() / TAU * 8.0), 4)]; a = 1.0
		if (q - Vector2(5, -7)).length() < 2.4 or (q - Vector2(8, -3)).length() < 1.2: k = Color("#FFFFFF"); a = 1.0
		img.set_pixel(x, y, Color(k, a))
	return Art.Plaat.new(img, -18, -18)

## Een kers of een olijf die over de toonbank rolt. schoon: hij blinkt. Voetpunt: midden onder.
static func rolt(p := {}) -> Art.Plaat:
	var v := Vel.new(24, 24)
	var m := Vector2(12, 15)
	var h: float = p.get("draai", 0) * PI / 2.0
	var rij: Array = R.KERS if p.get("wat", "kers") == "kers" else R.OLIJF
	if p.get("wat", "kers") == "kers":
		var s := Vector2(0, -4).rotated(h)
		v.st([[m.x + s.x, m.y + s.y], [m.x + s.x * 2.1 + 1.0, m.y + s.y * 2.1]], 1.6, R.GRAS, 4)
		v.ov(m.x, m.y, 5, 5, rij, 2, {"bol": true})
	else:
		v._vorm(Rect2(m.x - 7, m.y - 7, 14, 14), func(q: Vector2) -> bool: return ((q - m).rotated(-h) / Vector2(6.0, 4.6)).length() <= 1.0, rij, 2, {"bol": true})
		var g := m + Vector2(4.4, 0).rotated(h)
		v.zet(int(g.x), int(g.y), R.KERS, 2)
	v.zet(int(m.x) + 1, int(m.y) - 3, rij, -1)
	v.omlijn(6)
	if p.get("schoon", false): for q: Array in [[4, -6], [-6, -3], [6, 2]]: for i in range(-2, 3):
		v.kleur(int(m.x) + q[0] + i, int(m.y) + q[1], Color("#FFFFFF"))
		v.kleur(int(m.x) + q[0], int(m.y) + q[1] + i, Color("#FFFFFF"))
	return v.plaat(Vector2i(12, 20), licht)

## Het natte leitje, dat aan de voorkant van de toonbank hangt. Voetpunt: midden onder.
static func leitje(p := {}) -> Art.Plaat:
	var r := M.LEITJE
	var v := Vel.new(270, 280)
	v.blok(r.position.x, r.position.y, r.end.x, r.end.y, R.HOUT, func(x: int, y: int) -> int: return _nerf(x, y, 2, 9), {"rond": 2.0})
	for y in range(r.position.y + 3, r.end.y - 3): for x in range(r.position.x + 3, r.end.x - 3): v.kleur(x, y, Dak.LEI)
	v.omlijn(6)
	if p.get("nat", true): for q: Array in [[4, 2], [18, 4], [33, 1]]: for i in q[1]: v.kleur(r.position.x + q[0], r.end.y + 1 + i, Color("#BFE8F6"))      # het druipt nog
	return v.plaat(Vector2i(r.get_center().x, r.end.y), licht)

# ------------------------------------------------------------------ de krukken

## Een lage kruk van geel hout. bord: met een bordje eronder. Voetpunt: midden onder.
static func _kruk(v: Vel, m: Vector2, hoog: float, rij: Array) -> void:
	for k: int in [-1, 1]: v.st([[m.x + k * 16, m.y - hoog + 4], [m.x + k * 19, m.y - 1]], 3.4, R.HOUT, 4)
	v.blok(m.x - 19, m.y - hoog, m.x + 19, m.y - hoog + 5, rij, func(x: int, y: int) -> int: return _nerf(x, y, 2, 4), {"rond": 2.0})

static func kruk(p := {}) -> Art.Plaat:
	var m := Vector2(M.KRUK)
	var v := Vel.new(270, 330)
	v.ov(m.x - 3, m.y - 1, 21, 2.4, R.PLANK, 5, {"kant": false, "lijn": false})
	_kruk(v, m, M.ZIT, R.OKER if p.get("bord", true) else R.KORAAL)
	if p.get("bord", true):
		var h := M.KRUKBORD
		v.blok(h.position.x - 1, h.position.y - 1, h.end.x + 1, h.end.y + 1, R.HOUT, func(x: int, y: int) -> int: return _nerf(x, y, 2, 11), {"rond": 1.0})
		for y in range(h.position.y, h.end.y): for x in range(h.position.x, h.end.x): v.kleur(x, y, Dak.BORD)
	else: v.st([[m.x - 17, m.y - 11], [m.x + 17, m.y - 11]], 2.4, R.HOUT, 5)
	v.omlijn(6)
	return v.plaat(M.KRUK, licht)

## De krukken die tegen de toonbank staan. over: 2 of 1. Voetpunt: M.STAPEL.
static func krukken(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var m := Vector2(M.STAPEL)
	if p.get("over", 2) > 1: _los(v, m + Vector2(14, -3), R.KORAAL)
	_los(v, m, R.TEAL)
	v.omlijn(6)
	return v.plaat(M.STAPEL, licht)
static func _los(v: Vel, m: Vector2, rij: Array) -> void:
	for k: int in [-1, 1]: v.st([[m.x + k * 10, m.y - 22], [m.x + k * 13, m.y - 1]], 3.0, R.HOUT, 4)
	v.st([[m.x - 11, m.y - 9], [m.x + 11, m.y - 9]], 2.0, R.HOUT, 5)
	v.blok(m.x - 14, m.y - 27, m.x + 14, m.y - 22, rij, 2, {"rond": 2.0})

## Helemaal vooraan, in de hoek: een emmertje en een schep. Op een korte telefoon en een tablet ligt daar de balk.
static func strandemmer(_p := {}) -> Art.Plaat:
	var v := Vel.new(80, 70)
	v.st([[54, 62], [62, 20]], 3.4, R.OKER, 3)
	v.blok(56, 8, 72, 24, R.OKER, 2, {"rond": 5.0})
	v.vh([[10, 26], [48, 26], [43, 64], [15, 64]], R.KORAAL, func(x: int, y: int) -> int: return 0 if absi(y - 44) < 3 else 3 if x < 20 else 2)
	v.ov(29, 26, 19, 5, R.ZAND, 1)
	v.omlijn(6)
	return v.plaat(Vector2i(30, 64), licht)
