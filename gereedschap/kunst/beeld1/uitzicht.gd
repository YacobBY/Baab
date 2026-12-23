# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat je door de open voordeur ziet: een pad tussen bloemen, een wit muurtje, en daarachter de zee met de vuurtoren, net als de zon opkomt.
##   Uitzicht.teken(d, waar, binnen)      d is een Doek; binnen(x, y) -> bool: hoort deze pixel bij de opening?
const Doek := preload("res://beeld1/doek.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const EINDER := 335
const PAD := 386                      ## hier begint het land
const LUCHT: Array = [Color("#A4BBF0"), Color("#BDC9F3"), Color("#D8D5F1"), Color("#F0DCE5"), Color("#FFE4D0"), Color("#FFEDBF"), Color("#FFF6CF")]
const ZEE: Array = [Color("#FFF0C4"), Color("#D9E0D4"), Color("#B4DBDB"), Color("#8FCFD8"), Color("#73BFD0"), Color("#5CAAC5")]
const ZON := Vector2(147, 318)

static func teken(d, waar: Rect2i, binnen: Callable) -> void:
	for y in range(waar.position.y, waar.end.y):
		for x in range(waar.position.x, waar.end.x):
			if binnen.call(x, y): d.kleur(x, y, _kleur(x, y))

static func _kleur(x: int, y: int) -> Color:
	var k := _pot(x - 171, y - 354)
	if k.a > 0.0: return k
	k = _toren(x - 168, y)
	if k.a > 0.0: return k
	if x in range(120, 129) and y in range(331, 340):
		var c: String = BOOT[y - 331][x - 120]
		if c != ".": return {"w": Color("#FFFDF6"), "z": Color("#F3DCD6"), "h": Palet.HOUT[4], "r": Palet.BLAUW[3], "R": Palet.BLAUW[4]}[c]
	if y >= PAD - 17: k = _voor(x, y)
	if k.a > 0.0: return k
	return _lucht(x, y) if y < EINDER else _zee(x, y)

static func _lucht(x: int, y: int) -> Color:
	var af := (Vector2(x + 0.5, y + 0.5) - ZON).length()
	if af < 7.6: return Color("#FFFDF0")
	var i := Doek.trap((y - 238) / 17.0, x, y) + (2 if af < 14.0 else 1 if af < 24.0 else 0)
	for w: Array in [[128, 268, 17], [163, 256, 12], [140, 291, 13]]:          # dunne wolkjes
		var q := Vector2((x + 0.5 - w[0]) / w[2], (y + 0.5 - w[1] - absf(x - w[0]) * 0.06) / 2.6)
		if q.length() < 1.0: return Color("#FFF9F2") if q.y < 0.1 else Color("#FCE3E0")
	return LUCHT[clampi(i, 0, LUCHT.size() - 1)]

static func _zee(x: int, y: int) -> Color:
	var diep := y - EINDER
	var i := 1 + int(diep / 10.0 + (Ruis.vlek(x, y * 5.0, 26.0, 3) - 0.5) * 1.2)
	var baan := absf(x + 0.5 - ZON.x) / (5.0 + diep * 0.32)                    # de zon glinstert in een baan die breder wordt
	var streep := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 9) / (3.0 + diep / 14.0)), y, 8)
	if baan < 1.0 and streep < 0.72 - baan * 0.5: return ZEE[0]
	if baan < 1.8 and streep < 0.20: return ZEE[1]
	if streep > 0.94: i -= 1
	return ZEE[clampi(i, 1, 5)]

const BOOT := ["....w....", "...ww....", "...wwz...", "..wwwz...", "..wwwzz..", ".wwwwzz..", "....h....", "rrrrrrrr.", ".RRRRRR.."]

## De vuurtoren op zijn rots; u is de afstand tot zijn hart.
static func _toren(u: int, y: int) -> Color:
	var w: Array = Palet.WITHOUT
	if y >= 330 and y < 344:
		var rots := 13.0 - absf(y - 341.0) * 0.5 - (Ruis.punt(u / 3, 1, 5) * 3.0)
		if absf(u + 0.5) < rots:
			var steen := Ruis.punt(floori((u + y * 0.6) / 5.0), y / 5, 9)
			return Palet.ROTS[4 if y > 341 else 2 if u > 1 and steen < 0.7 or steen < 0.25 else 3]
	if y >= 292 and y < 334:
		var half := lerpf(3.6, 5.6, (y - 292) / 42.0)
		if absf(u + 0.5) < half:
			var band := y in range(304, 312) or y in range(320, 328)
			var rij: Array = [Palet.DAKPAN[1], Palet.DAKPAN[2], Palet.DAKPAN[3]] if band else [w[0], w[1], w[3]]
			if u in [0, -1] and y in range(314, 318): return Palet.BLAUW[4]
			return rij[0] if u > 1 else rij[1] if u > -3 else rij[2]
	if y in [290, 291] and absf(u + 0.5) < 6.0: return Palet.BLAUW[4] if y == 291 else Palet.BLAUW[3]
	if y >= 282 and y < 290 and absf(u + 0.5) < 4.0: return Palet.BLAUW[4] if u in [-4, 3] else Color("#FFFBE0") if absi(y - 286) < 3 and absf(u + 0.5) < 2.0 else Color("#FFE58F")
	if y >= 276 and y < 282 and absf(u + 0.5) < (y - 275) * 0.9: return Palet.DAKPAN[2 if u > -2 else 3]
	return Color.TRANSPARENT

## Een bloempot op het muurtje.
static func _pot(u: int, v: int) -> Color:
	if absi(u) < 6 and v >= 0 and v < 8 and Vector2(u, (v - 5) * 1.1).length() < 5.8:
		var r := Ruis.punt(u / 2, v / 2, 12)
		return [Color("#FFCFD9"), Color("#F485AD"), Color("#E1659B")][int(r * 4.4)] if r < 0.66 else Palet.LOOF[3]
	if v >= 8 and v < 15 and absi(u) < 5 - (v - 8) / 4: return Palet.DAKPAN[1 if u > 0 else 2 if u > -3 else 3] if v > 9 else Palet.DAKPAN[0 if u > 0 else 1]
	return Color.TRANSPARENT

## Het land: een wit muurtje met een opening, en het pad ernaartoe, met bloemen aan de kant. De tegels lopen door in die van de straat.
static func _voor(x: int, y: int) -> Color:
	var u := absf(x + 0.5 - 135.0)
	if y < PAD:                                                     # het muurtje
		if u < 28.0: return Color.TRANSPARENT
		var j := y - PAD + 17
		return Palet.WITHOUT[0] if j < 2 else Palet.PLEISTER[3] if j == 2 else Palet.PLEISTER[0] if j < 14 else Palet.PLEISTER[1]
	var v := 112.5 / (y + 0.5 - EINDER)
	if u * v < 57.0 + (Ruis.punt(y / 2, 1, 3) - 0.5) * 3.0:
		if y == PAD: return Palet.WITHOUT[0]
		var tegel := func(px: int, py: int) -> Vector2i:
			var w := 112.5 / (py + 0.5 - EINDER)
			var rij := int(w / 0.17)
			return Vector2i(floori((px + 0.5 - 135.0) * w / 26.0 + (0.5 if rij % 2 else 0.0)), rij)
		var ik: Vector2i = tegel.call(x, y)
		if tegel.call(x + 1, y) != ik or (tegel.call(x, y + 1) as Vector2i).y != ik.y: return Color("#F6D9B4")
		return [Color("#FFF3D2"), Color("#FFEDC6"), Color("#FFF7DE")][Ruis.heel(ik.x, ik.y, 5) % 3]
	var r := Ruis.punt(x / 2, y / 2, 6)
	if r < 0.10: return [Color("#FFFDF6"), Color("#FBCBD5"), Color("#FFE58F"), Color("#F485AD")][Ruis.heel(x / 2, y / 2, 7) % 4]
	return Palet.GRAS[1] if r < 0.35 else Palet.GRAS[2] if r < 0.75 else Palet.GRAS[3]
