# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er bij de brug los staat: de brug aan zijn kettingen, de poort, de borden, de bel op de berg, de hoopjes zand, de broodmand, de vis, de lantaarn en de nevel.
## Alles staat op het doek waar het op de plek ook staat (maten.gd). Voetpunt: dat uit maten.gd.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Vel := preload("res://plekken/werkplaats/vel.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/brug/maten.gd")
const R := preload("res://plekken/brug/rijen.gd")
const BORD := Color("#4A3439")         ## leeg hout: hierop komen de letters

static func licht(_x: int, _y: int) -> float: return 1.0
static func _nerf(x: int, y: int, toon: int, zaad: int) -> int:
	var n := Ruis.punt(floori((x + y * 5) / 9.0), y, zaad)
	return toon + (1 if n < 0.16 else -1 if n > 0.93 else 0)

# ------------------------------------------------------------------ de brug

## Een ketting: om en om een lichte en een donkere schakel.
static func _ketting(v: Vel, punten: Array) -> void:
	var weg := 0.0
	for i in punten.size() - 1:
		var a := Vector2(punten[i][0], punten[i][1])
		var c := Vector2(punten[i + 1][0], punten[i + 1][1])
		var n := maxi(1, ceili(a.distance_to(c)))
		for k in n:
			var q := a.lerp(c, float(k) / n)
			weg += a.distance_to(c) / n
			var dicht := fposmod(weg, 6.0) < 3.0
			v.zet(roundi(q.x), roundi(q.y), R.KETTING, 1 if dicht else 4)
			v.zet(roundi(q.x) + 1, roundi(q.y), R.KETTING, 3 if dicht else 6)
			if dicht: v.zet(roundi(q.x) - 1, roundi(q.y), R.KETTING, 4)

static func _boog(a: Vector2, c: Vector2, zak: float, opzij := 0.0) -> Array:
	var uit: Array = []
	for i in 17:
		var t := i / 16.0
		var q := a.lerp(c, t) + Vector2(opzij, zak) * 4.0 * t * (1.0 - t)
		uit.append([q.x, q.y])
	return uit

## hoek: 0 = rechtop, 90 = hij ligt. schud: de kettingen slingeren zoveel opzij. veer: hij zakt in het midden zoveel door.
static func brug(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 330)
	var h := deg_to_rad(float(p.get("hoek", 0.0)))
	var eind := M.SCHARNIER - M.LANG * cos(h) + M.PLAT * sin(h)
	var half := M.HALF + 8.0 * sin(h)
	var onder := eind < M.SCHARNIER                        # dan kijk je tegen de onderkant
	var veer: float = p.get("veer", 0.0)
	var y0 := int(minf(eind, M.SCHARNIER))
	var y1 := int(maxf(eind, M.SCHARNIER))
	for y in range(y0, y1 + 1):
		var t := absf(y + 0.5 - M.SCHARNIER) / maxf(1.0, absf(eind - M.SCHARNIER))
		var hier := lerpf(M.HALF, half, t)
		var plank := floori(t * 11.0)
		var in_ := t * 11.0 - plank
		for x in range(int(M.HART - hier), int(M.HART + hier) + 1):
			var u := (x + 0.5 - M.HART) / hier
			var toon := _nerf(x, plank * 7, 3 + Ruis.heel(plank, 2, 5) % 2, 4)
			if onder: toon += 1
			var dik := absf(eind - M.SCHARNIER) / 11.0         # zoveel rijen is een plank hier
			if dik < 2.5: toon = 4 + 2 * ((y - y0) % 2)
			elif in_ < 1.2 / dik: toon = 7
			elif in_ > 0.82: toon -= 1
			if absf(u) > 0.955: toon = 2 if u > 0.0 else 5
			if onder and absf(absf(u) - 0.62) < 0.075: toon = 1 if u * signf(u) - 0.62 > 0.02 else 2      # twee balken onder de planken
			elif not onder and absf(u) < 0.95 and absf(absf(u) - 0.9) < 0.03: toon = 7
			v.zet(x, y + (roundi(veer * sin(clampf(t, 0.0, 1.0) * PI)) if not onder else 0), R.PLANK, toon)
	if onder:                                                  # en twee dwarsbalken
		for t: float in [0.1, 0.9]:
			var y := lerpf(M.SCHARNIER, eind, t)
			v.blok(M.HART - half + 3, y - 3, M.HART + half - 3, y + 3, R.PLANK, func(x: int, yy: int) -> int: return _nerf(x, yy, 2, 9), {"rond": 1.0})
	else: v.blok(M.HART - half - 1, eind, M.HART + half + 1, eind + 5, R.PLANK, 5)      # de voorkant: zo dik is hij
	v.omlijn(7)
	for k in 2:
		var s := -1.0 if k == 0 else 1.0
		var a := Vector2(M.POORT[k], M.BALK + 10)
		var c := Vector2(M.HART + s * (half - 2.0), eind + (2.0 if onder else 0.0))
		_ketting(v, _boog(a, c, maxf(0.0, 46.0 - h * 34.0) if onder else 3.0, s * -3.0 + float(p.get("schud", 0.0)) * (1.0 if k == 0 else -1.0)))
		v.ov(c.x, c.y, 2.6, 2.6, R.KETTING, 3)
	return v.plaat(Vector2i(M.HART, M.SCHARNIER), licht)

## Twee dikke palen met een balk erover: hier zit de brug aan vast.
static func brugpoort(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 260)
	for x: int in M.POORT:
		v.blok(x - 5, M.BALK + 4, x + 5, M.OEVER + 1, R.HOUT, func(xx: int, y: int) -> int: return _nerf(y, xx, 3, 7))
		v.blok(x - 8, M.OEVER - 8, x + 8, M.OEVER + 3, R.BLOK, func(xx: int, _y: int) -> int: return 4 if xx == x else 2, {"rond": 2.0})
		v.blok(x - 7, M.BALK + 22, x + 7, M.BALK + 25, R.KETTING, 4)
	v.blok(M.POORT[0] - 13, M.BALK, M.POORT[1] + 13, M.BALK + 8, R.HOUT, func(x: int, y: int) -> int: return _nerf(x, y, 2, 3), {"rond": 2.0})
	for x: int in M.POORT: v.ov(x, M.BALK + 11, 5, 5, R.KETTING, 3, {"bol": true})
	for x: int in [M.HOUT.position.x + 8, M.HOUT.end.x - 8]: v.st([[x, M.BALK + 8], [x, M.HOUT.position.y - 3]], 2.0, R.KETTING, 3)
	v.omlijn(7)
	return v.plaat(Vector2i(M.HART, M.OEVER), licht)

# ------------------------------------------------------------------ de borden

## Een bord met een lijst: `hout` is het lege hout. scheef = zoveel zakt hij per kunstpixel naar rechts. licht: het geeft licht.
static func bord(v: Vel, hout: Rect2i, rij: Array, scheef := 0.0) -> void:
	var m := hout.get_center().x
	var zak := func(x: float) -> float: return (x - m) * scheef
	for q: Array in [[4, rij, 4], [3, rij, 2], [1, R.PLANK, 7]]:
		var a := float(hout.position.x - q[0])
		var z := float(hout.end.x + q[0])
		v.vh([[a, hout.position.y - q[0] + zak.call(a)], [z, hout.position.y - q[0] + zak.call(z)], [z, hout.end.y + q[0] + zak.call(z)], [a, hout.end.y + q[0] + zak.call(a)]], q[1], q[2], {"lijn": false})
	for x in range(hout.position.x, hout.end.x): for y in range(hout.position.y, hout.end.y): v.kleur(x, y + roundi(zak.call(x + 0.5)), BORD)

## Hetzelfde bord, maar het licht: een gouden randje om het hout, en een gloed erbuiten.
static func _gloeit(q: Art.Plaat, voet: Vector2i, hout: Rect2i) -> Art.Plaat:
	const G := 5
	var img := Image.create_empty(q.img.get_width() + G * 2, q.img.get_height() + G * 2, false, Image.FORMAT_RGBA8)
	var bij := Vector2(voet) + Vector2(q.dx - G, q.dy - G)
	for y in img.get_height(): for x in img.get_width():
		var p := bij + Vector2(x + 0.5, y + 0.5)
		var af := Vector2(maxf(0.0, maxf(hout.position.x - 5 - p.x, p.x - hout.end.x - 5)), maxf(0.0, maxf(hout.position.y - 5 - p.y, p.y - hout.end.y - 5))).length()
		if af < G: img.set_pixel(x, y, Color(Palet.LICHT, [0.5, 0.4, 0.3, 0.2, 0.1][int(af)]))
	img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(G, G))
	for x in range(hout.position.x - 1, hout.end.x + 1): for y in range(hout.position.y - 1, hout.end.y + 1):
		if not hout.has_point(Vector2i(x, y)): img.set_pixel(x - int(bij.x), y - int(bij.y), Palet.LICHT if y < hout.position.y or x >= hout.end.x else Palet.LICHT_D)
	return Art.Plaat.new(img, q.dx - G, q.dy - G)

static func brugbord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 200)
	bord(v, M.HOUT, R.TEAL)
	for q: Vector2i in [M.HOUT.position + Vector2i(-3, -3), Vector2i(M.HOUT.end.x + 2, M.HOUT.position.y - 3), Vector2i(M.HOUT.position.x - 3, M.HOUT.end.y + 2), M.HOUT.end + Vector2i(2, 2)]: v.zet(q.x, q.y, R.GOUD, 1)
	v.omlijn(7)
	var voet := Vector2i(M.HART, M.HOUT.end.y)
	var q := v.plaat(voet, licht)
	return _gloeit(q, voet, M.HOUT) if p.get("licht", false) else q

## Het bordje dat scheef in het hoopje van Rana staat, op een stokje.
static func hoopbord(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 260)
	var b := M.HOOPBORD
	var m := b.get_center()
	v.st([[m.x - 2, b.end.y], [m.x - 14, M.HOOP.y + 1]], 4.0, R.HOUT, 3)
	bord(v, b, R.KORAAL, M.HOOPBORD_SCHEEF)
	v.omlijn(7)
	return v.plaat(Vector2i(m.x, M.HOOP.y + 2), licht)

static func padbord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 260)
	var b := M.PADBORD
	var m := b.get_center()
	v.st([[m.x, b.end.y], [m.x, M.HOOP.y]], 4.0, R.HOUT, 3)
	for i in 9: v.zet(m.x - 5 + i + i / 5, M.HOOP.y - i % 3, R.WEI, 2 + i % 2)
	bord(v, b, R.KORAAL)
	v.omlijn(7)
	var voet := Vector2i(m.x, M.HOOP.y)
	var q := v.plaat(voet, licht)
	return _gloeit(q, voet, b) if p.get("licht", false) else q

# ------------------------------------------------------------------ boven op de berg

## Een balk op twee paaltjes, met de bel eraan. scheef: zoveel graden hangt hij opzij.
static func verrebel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 140)
	var m := M.HAAK
	for s: int in [-1, 1]: v.blok(m.x + s * 17 - 1.5, m.y - 3, m.x + s * 17 + 1.5, M.TOP.y + 2, R.HOUT, 4)
	v.blok(m.x - 22, m.y - 5, m.x + 22, m.y - 1, R.HOUT, 2, {"rond": 1.0})
	var h := deg_to_rad(float(p.get("scheef", 0.0)))
	var om := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(h) + m
		return [q.x, q.y]
	var k: Array = om.call(-0.6 * signf(h) * 2.0, 21.0)
	v.ov(k[0], k[1], 2.4, 2.4, R.BRONS, 6)
	v.vh([om.call(-2.5, 0), om.call(2.5, 0), om.call(6.6, 3), om.call(8, 12), om.call(11.4, 19), om.call(-11.4, 19), om.call(-8, 12), om.call(-6.6, 3)], R.BRONS, func(x: int, y: int) -> int:
		var q := (Vector2(x + 0.5, y + 0.5) - m).rotated(-h)
		return 5 if q.y > 16.6 else 0 if q.x > 2.0 and q.x < 4.6 else 4 if q.x < -4.0 else 2)
	v.omlijn(7)
	return v.plaat(M.TOP, licht)

# ------------------------------------------------------------------ zand

## Een hoopje zand dat een mol omhoog gooit. breed, hoog; schud: de bovenkant verschuift; komt: 1, hij komt net op. Voetpunt: midden onder.
static func hoop(p := {}) -> Art.Plaat:
	var breed: float = p.get("breed", 44)
	var hoog: float = p.get("hoog", 19)
	var schud: float = p.get("schud", 0.0)
	var v := Vel.new(80, 60)
	var m := Vector2(40, 48)
	v._vorm(Rect2(m.x - breed / 2, m.y - hoog - 4, breed, hoog + 8), func(q: Vector2) -> bool:
		var u := (q.x - m.x - schud * (m.y - q.y) / hoog) / (breed / 2.0)
		if absf(u) > 1.0: return false
		var kam := hoog * pow(cos(u * PI / 2.0), 0.8) + 1.2 * sin(q.x * 0.9)
		return q.y > m.y - kam and q.y < m.y + 3.0 * sqrt(1.0 - u * u), R.HOOP, func(x: int, y: int) -> int:
		var u := (x - m.x) / (breed / 2.0)
		return clampi(roundi(1.5 - 1.5 * u + 1.2 * (y - m.y + hoog) / hoog) + (1 if Ruis.punt(x, y, 14) < 0.12 else -1 if Ruis.punt(x, y, 15) < 0.08 else 0), 0, 6), {"kant": false})
	for i in 7: if p.get("kluit", true):
		var x := m.x + (Ruis.punt(i, 3, 8) - 0.5) * (breed + 12)
		v.ov(x, m.y + 1 + Ruis.punt(i, 4, 8) * 3.0, 1.6, 1.3, R.HOOP, 3, {"lijn": false})
	v.omlijn(6)
	return v.plaat(Vector2i(m), licht)

# ------------------------------------------------------------------ wat er verder is

## De broodmand: laag en rond, met een geruite doek over de rand, even groot als die waar Rana in zit (kern/dieren/rana@broodmand.gd). deksel: 0 dicht, 1 op een kier, 2 open; staart: er steekt een staart uit.
## Voetpunt: M.MAND.
static func broodmand(p := {}) -> Art.Plaat:
	var v := Vel.new(90, 80)
	var m := Vector2(45, 66)
	var op: int = p.get("deksel", 0)
	var riet := func(x: int, y: int) -> int: return 2 + (2 if posmod(y + (2 if posmod(x, 8) < 4 else 0), 4) == 0 else 0) + (1 if x < m.x - 9 else -1 if x > m.x + 7 else 0)
	if op == 2: v._vorm(Rect2(m.x - 14, m.y - 28, 28, 12), func(q: Vector2) -> bool: return ((q - Vector2(m.x, m.y - 16)) / Vector2(13.5, 11)).length() <= 1.0 and q.y < m.y - 15, R.VLECHT, 1, {})      # het deksel leunt erachter
	v._vorm(Rect2(m.x - 16, m.y - 16, 32, 20), func(q: Vector2) -> bool:
		var h := (q.y - m.y + 14.0) / 14.0
		return q.y > m.y - 14.0 and absf(q.x - m.x) < lerpf(15.5, 12.5, clampf(h, 0.0, 1.0)) and q.y < m.y + 3.0 * sqrt(maxf(0.0, 1.0 - pow((q.x - m.x) / 13.0, 2.0))), R.VLECHT, riet, {})
	if op == 2:
		v.ov(m.x, m.y - 14, 15.6, 5.0, R.VLECHT, 1)
		v.ov(m.x, m.y - 13.6, 13.0, 3.6, R.VLECHT, 6, {"lijn": false, "kant": false})
		if p.get("brood", true): for q: Array in [[-4, -16, 6], [5, -15, 5]]: v.ov(m.x + q[0], m.y + q[1], q[2], q[2] * 0.7, R.ROS, 1, {"bol": true})
	else:
		var til := 3.0 * op
		if op == 1: v.ov(m.x, m.y - 14, 14.6, 4.6, R.VLECHT, 7, {"kant": false})
		if p.get("staart", false):
			v.slinger([[m.x + 9, m.y - 17], [m.x + 14, m.y - 22], [m.x + 13, m.y - 27], [m.x + 19, m.y - 30]], 4.6, R.ROS, 2)
			v.ov(m.x + 19, m.y - 30, 3.4, 2.8, R.WIT, 1)
		v.ov(m.x, m.y - 14 - til, 16.0, 5.4, R.VLECHT, 3)
		v.ov(m.x, m.y - 16 - til, 15.6, 5.2, R.VLECHT, 1)
		v.ov(m.x, m.y - 18.4 - til, 2.8, 2.2, R.VLECHT, 3, {"bol": true})
	v.vh([[m.x - 5, m.y - 11 + int(op < 2) * 2], [m.x + 5, m.y - 11 + int(op < 2) * 2], [m.x + 5, m.y - 2], [m.x - 5, m.y - 2]], R.WIT, func(x: int, y: int) -> int: return 0 if posmod(x, 4) != 1 and posmod(y, 4) != 1 else 1, {"kant": false})
	for y in range(int(m.y) - 9, int(m.y) - 2): for x in range(int(m.x) - 5, int(m.x) + 5): if posmod(x, 4) == 1 or posmod(y, 4) == 1: v.zet(x, y, R.BLAUW, 3)
	v.omlijn(5)
	return v.plaat(Vector2i(m), licht)

## Een vis die uit het water springt, en even blijft hangen om te kijken. stand: 0 hij komt, 1 hij kijkt, 2 hij knippert, 3 hij duikt, 4 alleen kringen. Voetpunt: waar hij uit het water komt.
static func vis(p := {}) -> Art.Plaat:
	var v := Vel.new(60, 60)
	var m := Vector2(30, 50)
	var s: int = p.get("stand", 1)                             # 5: er is niets te zien, maar het water is wel aan te tikken
	if s == 5: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	v.ov(m.x, m.y, 11.0 if s == 4 else 8.0, 2.6, R.KLOOF, 1, {"lijn": false})
	v.ov(m.x, m.y, 8.0 if s == 4 else 5.6, 1.6, R.KLOOF, 5, {"lijn": false, "kant": false})
	if s < 4:
		var h := deg_to_rad([-70.0, -24.0, -24.0, 62.0][s])
		var c := m + Vector2([-3.0, 0.0, 0.0, 5.0][s], [-10.0, -24.0, -24.0, -9.0][s])
		var om := func(x: float, y: float) -> Array:
			var q := Vector2(x, y).rotated(h) + c
			return [q.x, q.y]
		v.vh([om.call(-8, 0), om.call(-15, -6), om.call(-13, 0), om.call(-15, 6)], R.KORAAL, 3)
		v._vorm(Rect2(c.x - 13, c.y - 13, 26, 26), func(q: Vector2) -> bool: return ((q - c).rotated(-h) / Vector2(11.0, 6.4)).length() <= 1.0, R.KORAAL, func(x: int, y: int) -> int:
			var q := (Vector2(x + 0.5, y + 0.5) - c).rotated(-h)
			return 0 if q.y > 2.4 else 1 if posmod(floori(q.x), 5) == 0 and q.x < 3.0 else 2, {})
		v.vh([om.call(-2, -5), om.call(-6, -10), om.call(3, -6)], R.KORAAL, 4)
		var o: Array = om.call(6, -1.4)
		if s == 2: v.st([[o[0] - 1.6, o[1]], [o[0] + 1.6, o[1]]], 1.2, R.KORAAL, 7, {"lijn": false})
		else:
			v.ov(o[0], o[1], 2.6, 2.6, R.WIT, 0, {"lijn": false, "kant": false})
			v.zet(int(o[0] + 0.6), int(o[1]), R.IJZER, 8)
			v.zet(int(o[0] + 0.6), int(o[1]) - 1, R.IJZER, 8)
	v.omlijn(6)
	if s in [0, 3]: for q: Array in [[-10, -7], [10, -8], [-6, -13], [8, -3], [13, -2]]: v.kleur(int(m.x) + q[0], int(m.y) + q[1], Color("#E8FAFF"))
	return v.plaat(Vector2i(m), licht)

## Een lantaarn op een paal, die nog brandt. Aan het eind van de stad.
static func paal(p := {}) -> Art.Plaat:
	var v := Vel.new(60, 130)
	var m := Vector2(30, 122)
	v.blok(m.x - 7, m.y - 6, m.x + 7, m.y, R.BLOK, 3, {"rond": 2.0})
	v.blok(m.x - 2.5, m.y - 78, m.x + 2.5, m.y - 5, R.TEAL, 5)
	v.blok(m.x - 9, m.y - 98, m.x + 9, m.y - 78, R.TEAL, 5, {"rond": 2.0})
	var aan: bool = p.get("aan", true)
	for y in range(int(m.y) - 95, int(m.y) - 80): for x in range(int(m.x) - 6, int(m.x) + 6): v.zet(x, y, R.GLAS if aan else R.VIS, (clampi(int(Vector2(x - m.x + 0.5, y - m.y + 87.0).length() / 2.2) - 1, -1, 4)) if aan else 3)
	v.vh([[m.x - 11, m.y - 97], [m.x + 11, m.y - 97], [m.x + 4, m.y - 104], [m.x - 4, m.y - 104]], R.TEAL, 4)
	v.ov(m.x, m.y - 105, 2.5, 2.5, R.TEAL, 3)
	v.omlijn(8)
	return v.plaat(Vector2i(m), licht)

## Slierten nevel, doorzichtig. laag: "ver" (voor de voet van de berg) of "water". stand: ze drijven langzaam opzij.
static func mist(p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 60, false, Image.FORMAT_RGBA8)
	var s: float = p.get("stand", 0) * 3.0
	var ver: bool = p.get("laag", "ver") == "ver"
	for y in 60: for x in 270:
		var t := Ruis.vlek((x + s + (0.0 if ver else 90.0)) * 0.42, y * 2.1, 15.0, 17 if ver else 31) * 0.65 + Ruis.vlek((x - s * 0.5) * 0.9, y * 3.0, 11.0, 23) * 0.35
		var rand := sin(clampf(y / 59.0, 0.0, 1.0) * PI)
		var a := t * rand
		var k := 0.0
		if a > 0.46: k = 0.62
		elif a > 0.38: k = 0.44
		elif a > 0.29: k = 0.24
		if k > 0.0: img.set_pixel(x, y, Color(1.0, 0.985, 0.95, k))
	return Art.Plaat.new(img, 0, 0)

## De berg roept terug: bogen van geluid die wegwaaien van de top. stand 0: niets.
static func echo(p := {}) -> Art.Plaat:
	var s: int = p.get("stand", 0)
	var img := Image.create_empty(120, 68, false, Image.FORMAT_RGBA8)
	if s > 0: for y in 68: for x in 120:
		var q := Vector2(x + 0.5, y + 0.5) - Vector2(60, 34)
		var af := q.length()
		for k in s:
			var straal := 30.0 + k * 10.0
			if absf(af - straal) < 1.3 and absf(q.y) < absf(q.x) * 0.55: img.set_pixel(x, y, Color(1.0, 0.99, 0.93, 0.95 - 0.22 * k))
	return Art.Plaat.new(img, -60, -50)
